local _, ns = ...

if not ns.IsTitan then return end

local L = ns.L
local skin = ns.ForeverSkin
local BuildKeybindRow

local W, H = 1000, 708

local DF_VERSION
do
    if type(C_AddOns) == "table" and type(C_AddOns.GetAddOnMetadata) == "function" then
        DF_VERSION = C_AddOns.GetAddOnMetadata("DungeonsForever", "Version")
    end
    if (DF_VERSION == nil or DF_VERSION == "") and type(GetAddOnMetadata) == "function" then
        DF_VERSION = GetAddOnMetadata("DungeonsForever", "Version")
    end
    if type(DF_VERSION) ~= "string" or DF_VERSION == "" then DF_VERSION = nil end
end

local f = CreateFrame("Frame", "DungeonsForever_MainFrame", UIParent, "BackdropTemplate")
f:SetSize(W, H)
f:SetFrameStrata("HIGH")
f:SetToplevel(true)
f:SetMovable(true)
f:SetClampedToScreen(true)
f:SetClampRectInsets(W / 2, -W / 2, -H / 2, H / 2)
f:EnableMouse(true)
f:RegisterForDrag("LeftButton")
f:SetPoint("CENTER")
f:Hide()

f:EnableKeyboard(true)
local propagateRestorePending = false
local function DFResetKeyboardPropagate()
    if not f then return end
    if type(InCombatLockdown) == "function" and InCombatLockdown() then
        propagateRestorePending = true
        return
    end
    propagateRestorePending = false
    if type(f.SetPropagateKeyboardInput) == "function" then
        pcall(f.SetPropagateKeyboardInput, f, true)
    end
end
DFResetKeyboardPropagate()
f:SetScript("OnKeyDown", function(self, key)
    local isCombat = type(InCombatLockdown) == "function" and InCombatLockdown()
    if key == "ESCAPE" and self:IsShown() then
        if not isCombat then
            propagateRestorePending = true
            self:SetPropagateKeyboardInput(false)
            if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
                C_Timer.After(0, DFResetKeyboardPropagate)
            end
        end
        local sw = ns.SettingsWindow
        if sw and type(sw.IsOpen) == "function" and sw.IsOpen() then
            if type(sw.Close) == "function" then pcall(sw.Close) else if sw.Hide then sw:Hide() end end
            return
        end
        local up = ns.UpdatePopup
        if up and up:IsShown() then
            if ns.UpdatePopupClose then
                ns.UpdatePopupClose()
            else
                up:Hide()
            end
            return
        end
        if not (ns.GearDismissPopups and ns.GearDismissPopups()) then
            self:Hide()
        end
        return
    end
    if not isCombat then
        propagateRestorePending = false
        self:SetPropagateKeyboardInput(true)
    end
end)
f:HookScript("OnShow", DFResetKeyboardPropagate)
f:RegisterEvent("PLAYER_REGEN_ENABLED")
f:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_ENABLED" and propagateRestorePending then
        DFResetKeyboardPropagate()
    end
end)

ns.MainFrame = f
ns.TalentSimFrame = f

do
    local toast
    local toastText
    local holdWanted
    local promo
    local promoText
    local promoButtons
    local promoHuiPieces
    local promoHuiBorder
    local promoHuiCovers
    local promoFallbackBackdrop
    local toastHuiPieces
    local toastHuiBorder
    local toastHuiCovers
    local toastFallbackBackdrop
    local PROMO_H = 40
    local PROMO_GAP = 8
    local TOAST_H = 40
    local PROMO_AMBER = { 0.30, 0.21, 0.06, 0.97 }

    local function PlaceToast()
        if not toast then return end
        local ty = ns.topToastOffset or 8
        if promo and promo:IsShown() then ty = ty + PROMO_H + PROMO_GAP end
        local native = skin and skin.IsActive and skin.IsActive()
        local inset = native and 3 or 0
        toast:ClearAllPoints()
        toast:SetPoint("BOTTOMLEFT", f, "TOPLEFT", inset, ty)
        toast:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", -inset, ty)
    end

    local function PlacePromo()
        if not promo then return end
        local ty = ns.topToastOffset or 8
        local native = skin and skin.IsActive and skin.IsActive()
        local inset = native and 3 or 0
        promo:ClearAllPoints()
        promo:SetPoint("BOTTOMLEFT", f, "TOPLEFT", inset, ty)
        promo:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", -inset, ty)
    end

    local function BuildPromo()
        if promo then return promo end
        promo = CreateFrame("Frame", nil, f, "BackdropTemplate")
        promo:SetHeight(PROMO_H)
        promo:SetFrameLevel(f:GetFrameLevel() + 200)
        promo:EnableMouse(true)
        if ns.hui and ns.hui.BuildRoundedBG then
            promoHuiPieces, promoHuiBorder, promoHuiCovers = ns.hui.BuildRoundedBG(promo, 8, PROMO_AMBER, "both", true)
        else
            promoFallbackBackdrop = true
            promo:SetBackdrop({
                bgFile = "Interface\\Buttons\\WHITE8x8",
                edgeFile = "Interface\\Buttons\\WHITE8x8",
                edgeSize = 1,
            })
        end
        if skin and skin.Register then skin.Register(promo, "hudWindow") end
        promoText = promo:CreateFontString(nil, "OVERLAY")
        promoText:SetFont(ns.FONT, 13, "")
        promoText:SetPoint("LEFT", promo, "LEFT", 16, 0)
        promoText:SetJustifyH("LEFT")
        promoText:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.90, 0.62))
        promoButtons = {}
        if ns.RefreshTopNoticeSkin then ns.RefreshTopNoticeSkin() end
        PlacePromo()
        promo:Hide()
        return promo
    end

    local function SetShownList(list, show)
        if type(list) ~= "table" then return end
        for _, t in ipairs(list) do
            if t and t.SetShown then t:SetShown(show) end
        end
    end

    function ns.RefreshTopNoticeSkin()
        if not promo or not promoText then return end
        local native = skin and skin.IsActive and skin.IsActive()
        SetShownList(promoHuiPieces, not native)
        SetShownList(promoHuiBorder, not native)
        SetShownList(promoHuiCovers, not native)
        if native then
            local font = ns.FONT
            if skin and skin.Font then
                local ok, got = pcall(skin.Font)
                if ok and type(got) == "string" and got ~= "" then font = got end
            end
            promoText:SetFont(font, 14, "")
            promoText:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0))
        else
            promoText:SetFont(ns.FONT, 13, "")
            promoText:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.90, 0.62))
        end
        promoText:SetShadowColor(0, 0, 0, 1)
        promoText:SetShadowOffset(1, -1)
        if promoFallbackBackdrop then
            if native then
                promo:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0, 0, 0, 0))
                promo:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(0, 0, 0, 0))
            else
                promo:SetBackdropColor(_G.DF_NS.VisualComp.RGB(PROMO_AMBER[1], PROMO_AMBER[2], PROMO_AMBER[3], PROMO_AMBER[4]))
                promo:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0.35, 0.9))
            end
        end
        PlacePromo()
        return native and true or false
    end

    function ns.RefreshTopToastSkin()
        if not toast or not toastText then return end
        local native = skin and skin.IsActive and skin.IsActive()
        SetShownList(toastHuiPieces, not native)
        SetShownList(toastHuiBorder, not native)
        SetShownList(toastHuiCovers, not native)
        if native then
            local font = ns.FONT
            if skin and skin.Font then
                local ok, got = pcall(skin.Font)
                if ok and type(got) == "string" and got ~= "" then font = got end
            end
            toastText:SetFont(font, 14, "")
            toastText:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0))
        else
            toastText:SetFont(ns.FONT, 13, "")
            toastText:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.90, 0.62))
        end
        toastText:SetShadowColor(0, 0, 0, 1)
        toastText:SetShadowOffset(1, -1)
        if toastFallbackBackdrop then
            if native then
                toast:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0, 0, 0, 0))
                toast:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(0, 0, 0, 0))
            else
                toast:SetBackdropColor(_G.DF_NS.VisualComp.RGB(PROMO_AMBER[1], PROMO_AMBER[2], PROMO_AMBER[3], PROMO_AMBER[4]))
                toast:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0.35, 0.9))
            end
        end
        PlaceToast()
        return native and true or false
    end

    if skin and skin.OnChange then
        skin.OnChange(function()
            ns.RefreshTopNoticeSkin()
            ns.RefreshTopToastSkin()
        end)
    end

    local function PromoButton(i)
        local btn = promoButtons[i]
        if btn then return btn end
        btn = ns.CreateButton(promo)
        btn:SetHeight(24)
        btn:SetPushedTextOffset(0, 0)
        promoButtons[i] = btn
        return btn
    end

    function ns.ShowTopToast(text)
        if not f then return end
        if type(text) ~= "string" or text == "" then return end
        if not toast then
            toast = CreateFrame("Frame", nil, f, "BackdropTemplate")
            toast:SetHeight(TOAST_H)
            toast:SetFrameLevel(f:GetFrameLevel() + 200)
            toast:EnableMouse(false)
            toast:SetAlpha(0)
            if ns.hui and ns.hui.BuildRoundedBG then
                toastHuiPieces, toastHuiBorder, toastHuiCovers = ns.hui.BuildRoundedBG(toast, 8, PROMO_AMBER, "both", true)
            else
                toastFallbackBackdrop = true
                toast:SetBackdrop({
                    bgFile = "Interface\\Buttons\\WHITE8x8",
                    edgeFile = "Interface\\Buttons\\WHITE8x8",
                    edgeSize = 1,
                })
            end
            if skin and skin.Register then skin.Register(toast, "hudWindow") end
            toastText = toast:CreateFontString(nil, "OVERLAY")
            toastText:SetFont(ns.FONT, 13, "")
            toastText:SetPoint("LEFT", toast, "LEFT", 16, 0)
            toastText:SetPoint("RIGHT", toast, "RIGHT", -16, 0)
            toastText:SetJustifyH("CENTER")
            toastText:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.90, 0.62))
            toast:SetScript("OnUpdate", function(self, elapsed)
                local target = (self.__fadingOut and 0) or 1
                local a = self:GetAlpha() or 0
                local d = elapsed / 0.28
                if a < target then
                    a = math.min(target, a + d)
                elseif a > target then
                    a = math.max(target, a - d)
                end
                self:SetAlpha(a)
            end)
            if ns.RefreshTopToastSkin then ns.RefreshTopToastSkin() end
        end
        if ns.RefreshTopToastSkin then ns.RefreshTopToastSkin() else PlaceToast() end
        toast.__ver = (toast.__ver or 0) + 1
        local ver = toast.__ver
        if holdWanted then toast.__hold = true end
        toastText:SetText(text)
        if toast.__hold then
            toast.__fadingOut = false
            if not toast:IsShown() then
                toast:SetAlpha(1)
                toast:Show()
            elseif (toast:GetAlpha() or 0) < 1 then
                toast:SetAlpha(1)
            end
            return
        end
        local wasVisible = toast:IsShown() and not toast.__fadingOut and (toast:GetAlpha() or 0) > 0.95
        toast.__fadingOut = false
        if not wasVisible then
            toast:SetAlpha(0)
            toast:Show()
        end
        C_Timer.After(5, function()
            if toast.__ver ~= ver then return end
            toast.__fadingOut = true
            C_Timer.After(0.4, function()
                if toast.__ver ~= ver then return end
                toast:Hide()
            end)
        end)
    end

    function ns.SetTopToastHold(on)
        holdWanted = on and true or nil
        if toast then toast.__hold = holdWanted end
    end

    function ns.HideTopToast()
        holdWanted = nil
        if not toast then return end
        toast.__ver = (toast.__ver or 0) + 1
        local ver = toast.__ver
        toast.__hold = nil
        toast.__fadingOut = true
        if type(C_Timer) == "table" and C_Timer.After then
            C_Timer.After(0.4, function()
                if toast.__ver ~= ver then return end
                toast:Hide()
            end)
        else
            toast:Hide()
        end
    end

    function ns.SetTopToastOffset(y)
        y = tonumber(y) or 8
        ns.topToastOffset = y
        PlaceToast()
        PlacePromo()
    end

    function ns.ShowTopNotice(text, buttons)
        if not f then return end
        if type(text) ~= "string" or text == "" then return end
        BuildPromo()
        promoText:SetText(text)
        local n = type(buttons) == "table" and #buttons or 0
        for i = 1, #promoButtons do promoButtons[i]:Hide() end
        local right = -16
        for i = n, 1, -1 do
            local spec = buttons[i]
            local btn = PromoButton(i)
            local label = tostring(spec.text or "")
            btn:SetText(label)
            local w = 0
            local fs = btn:GetFontString()
            if fs then
                local okw, got = pcall(fs.GetStringWidth, fs)
                if okw and type(got) == "number" and got > 0 then w = got end
            end
            if w <= 0 then w = #label * 14 end
            w = math.floor(w + 18)
            btn:SetWidth(w)
            btn:ClearAllPoints()
            btn:SetPoint("RIGHT", promo, "RIGHT", right, 0)
            right = right - (w + 8)
            btn.__action = spec.onClick
            btn:SetScript("OnClick", function(self)
                if ns.PlaySound then pcall(ns.PlaySound, 1) end
                if type(self.__action) == "function" then self.__action() end
            end)
            btn:Show()
        end
        promoText:ClearAllPoints()
        promoText:SetPoint("LEFT", promo, "LEFT", 16, 0)
        if n > 0 then
            promoText:SetPoint("RIGHT", promoButtons[1], "LEFT", -8, 0)
        else
            promoText:SetPoint("RIGHT", promo, "RIGHT", -16, 0)
        end
        promoText:SetWordWrap(false)
        promo:Show()
        if ns.RefreshTopNoticeSkin then ns.RefreshTopNoticeSkin() end
        PlacePromo()
        PlaceToast()
    end

    function ns.HideTopNotice()
        if promo then promo:Hide() end
        PlaceToast()
    end

    function ns.TopNoticeShown()
        return promo ~= nil and promo:IsShown()
    end
end

do
    local SKIN_PROMO_MIN = "2.2.91"

    local function VerNum(s)
        if type(s) ~= "string" then return nil end
        local a, b, c = s:match("^(%d+)%.(%d+)%.(%d+)")
        if not a then return nil end
        return tonumber(a) * 1000000 + tonumber(b) * 1000 + tonumber(c)
    end

    local function AddonVersion()
        local v
        if type(C_AddOns) == "table" and type(C_AddOns.GetAddOnMetadata) == "function" then
            local ok, got = pcall(C_AddOns.GetAddOnMetadata, "DungeonsForever", "Version")
            if ok then v = got end
        end
        if (type(v) ~= "string" or v == "") and type(GetAddOnMetadata) == "function" then
            local ok, got = pcall(GetAddOnMetadata, "DungeonsForever", "Version")
            if ok then v = got end
        end
        if type(v) ~= "string" or v == "" then return nil end
        return v
    end

    local function PromoDone()
        local ok, db = pcall(ns.DB)
        if not ok or type(db) ~= "table" then return false end
        local ui = db.ui
        return type(ui) == "table" and ui.skinPromoDone == true
    end

    local function FinishPromo()
        local ok, db = pcall(ns.DB)
        if not ok or type(db) ~= "table" then return end
        if type(db.ui) ~= "table" then db.ui = {} end
        db.ui.skinPromoDone = true
    end

    local function ShouldShowPromo()
        if PromoDone() then return false end
        local cur = VerNum(AddonVersion())
        local min = VerNum(SKIN_PROMO_MIN)
        if not (cur and min) then return false end
        return cur >= min
    end

    local previewRestoreWanted = false
    local previewRegen

    local function StopPreviewWatch()
        if not previewRegen then return end
        previewRegen:UnregisterEvent("PLAYER_REGEN_ENABLED")
        previewRegen = nil
    end

    local function EnsurePreviewWatch()
        if previewRegen then return end
        previewRegen = CreateFrame("Frame")
        previewRegen:RegisterEvent("PLAYER_REGEN_ENABLED")
        previewRegen:SetScript("OnEvent", function(self)
            self:UnregisterEvent("PLAYER_REGEN_ENABLED")
            previewRegen = nil
            if previewRestoreWanted and ns.RestoreSkinPromoPreview then
                pcall(ns.RestoreSkinPromoPreview)
            end
        end)
    end

    local function ClearPreview()
        previewRestoreWanted = false
        StopPreviewWatch()
        local ok, db = pcall(ns.DB)
        if not ok or type(db) ~= "table" or type(db.ui) ~= "table" then return end
        db.ui.skinPromoPreviewFrom = nil
    end

    function ns.RestoreSkinPromoPreview()
        local ok, db = pcall(ns.DB)
        if not ok or type(db) ~= "table" or type(db.ui) ~= "table" then return false end
        local from = db.ui.skinPromoPreviewFrom
        if from == nil then
            previewRestoreWanted = false
            return false
        end
        local skin = ns.ForeverSkin
        if not (skin and type(skin.SetActive) == "function" and type(skin.IsActive) == "function") then
            previewRestoreWanted = true
            EnsurePreviewWatch()
            return false
        end
        if skin.IsActive() == from then
            ClearPreview()
            return true
        end
        if type(InCombatLockdown) == "function" and InCombatLockdown() then
            previewRestoreWanted = true
            EnsurePreviewWatch()
            return false
        end
        if not skin.SetActive(from) then
            previewRestoreWanted = true
            EnsurePreviewWatch()
            return false
        end
        ClearPreview()
        return true
    end

    local function PreviewNativeSkin()
        local skin = ns.ForeverSkin
        if not (skin and type(skin.SetActive) == "function" and type(skin.IsActive) == "function") then return end
        if skin.IsActive() then return end
        if type(InCombatLockdown) == "function" and InCombatLockdown() then
            if ns.ShowTopToast then ns.ShowTopToast(L["战斗结束后再切换皮肤"]) end
            return
        end
        local before = skin.IsActive()
        if not skin.SetActive(true) then
            if ns.ShowTopToast then ns.ShowTopToast(L["未能切换皮肤，已保留原来的外观"]) end
            return
        end
        local ok, db = pcall(ns.DB)
        if not ok or type(db) ~= "table" then return end
        if type(db.ui) ~= "table" then db.ui = {} end
        db.ui.skinPromoPreviewFrom = before
    end

    local function ChooseSkin(native)
        local skin = ns.ForeverSkin
        if not skin or type(skin.SetActive) ~= "function" then return end
        if skin.IsActive() == native then
            ClearPreview()
            FinishPromo()
            if ns.HideTopNotice then ns.HideTopNotice() end
            return
        end
        if not skin.SetActive(native) then
            if type(InCombatLockdown) == "function" and InCombatLockdown() then
                if ns.ShowTopToast then ns.ShowTopToast(L["战斗结束后再切换皮肤"]) end
            elseif ns.ShowTopToast then
                ns.ShowTopToast(L["未能切换皮肤，已保留原来的外观"])
            end
            return
        end
        ClearPreview()
        FinishPromo()
        if ns.HideTopNotice then ns.HideTopNotice() end
    end

    function ns.CheckSkinPromo()
        if not ShouldShowPromo() then
            if ns.TopNoticeShown and ns.TopNoticeShown() and ns.HideTopNotice then ns.HideTopNotice() end
            return
        end
        if type(ns.ShowTopNotice) ~= "function" then return end
        if ns.TopNoticeShown and ns.TopNoticeShown() then return end
        if not (ns.ForeverSkin and type(ns.ForeverSkin.IsActive) == "function") then return end
        ns.ShowTopNotice(L["本次更新新增了「原生皮肤」，请选择要使用的界面皮肤："], {
            { text = L["预览原生皮肤"], onClick = function() PreviewNativeSkin() end },
            { text = L["使用原生皮肤"], onClick = function() ChooseSkin(true) end },
            { text = L["使用手册默认风格"], onClick = function() ChooseSkin(false) end },
            { text = L["不再提醒"], onClick = function()
                FinishPromo()
                if ns.HideTopNotice then ns.HideTopNotice() end
            end },
        })
    end

    ns.Init(function()
        ns.RestoreSkinPromoPreview()
        f:HookScript("OnShow", function()
            ns.RestoreSkinPromoPreview()
            ns.CheckSkinPromo()
        end)
        f:HookScript("OnHide", function()
            ns.RestoreSkinPromoPreview()
        end)
    end)
end

do
    if ns.hui and ns.hui.SkinPopup then
        ns.hui.SkinPopup(f, 8, nil, ns.hui.layer and ns.hui.layer.L0 or nil)
    else
        f:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        f:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0x10 / 255, 0x13 / 255, 0x1A / 255, 0.95))
        f:SetBackdropBorderColor(1, 1, 1, 0.10)
        _G.DF_NS.VisualComp.OnRefresh(function()
            f:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0x10 / 255, 0x13 / 255, 0x1A / 255, 0.95))
        end)
    end
end

local title = f:CreateFontString(nil, "OVERLAY")
title:SetFont(ns.FONT, 15, "")
title:SetPoint("TOPLEFT", f, "TOPLEFT", 18, -4)
title:SetText(L["无限副本手册"])
title:SetTextColor(_G.DF_NS.VisualComp.RGB(0.95, 0.96, 0.98))

local subtitle = f:CreateFontString(nil, "OVERLAY")
subtitle:SetFont(ns.FONT, 11, "")
subtitle:SetPoint("LEFT", title, "RIGHT", 10, 0)
subtitle:SetText("DungeonsForever" .. (DF_VERSION and (" v" .. DF_VERSION) or ""))
subtitle:SetTextColor(_G.DF_NS.VisualComp.RGB(0.55, 0.62, 0.70))
local function PaintHeaderText()
    if skin and skin.IsActive() then
        skin.Refresh(title)
        subtitle:SetTextColor(_G.DF_NS.VisualComp.RGB(0.71, 0.63, 0.51))
        return
    end
    title:SetTextColor(_G.DF_NS.VisualComp.RGB(0.95, 0.96, 0.98))
    subtitle:SetTextColor(_G.DF_NS.VisualComp.RGB(0.55, 0.62, 0.70))
end
_G.DF_NS.VisualComp.OnRefresh(PaintHeaderText)

local close = CreateFrame("Button", nil, f, "BackdropTemplate")
close:SetSize(32, 32)
close:SetFrameLevel(510)
close:SetPoint("TOPRIGHT", f, "TOPRIGHT", -4, -4)
close:SetHitRectInsets(-3, -3, -3, -3)
if ns.hui and ns.hui.SkinButton then ns.hui.SkinButton(close, { noFrame = true }) end
do
    local gray = 0xa0 / 255
    local it = close:CreateTexture(nil, "ARTWORK")
    it:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\textures\\YY_close")
    it:SetSize(20, 20)
    it:SetPoint("CENTER")
    it:SetVertexColor(_G.DF_NS.VisualComp.RGB(gray, gray, gray))
    _G.DF_NS.VisualComp.OnRefresh(function()
        it:SetVertexColor(_G.DF_NS.VisualComp.RGB(gray, gray, gray))
    end)
    close:HookScript("OnEnter", function() it:SetVertexColor(1, 1, 1) end)
    close:HookScript("OnLeave", function() it:SetVertexColor(_G.DF_NS.VisualComp.RGB(gray, gray, gray)) end)
    if skin then
        skin.Register(close, "close")
        skin.Suppress(close, it)
    end
end
close:SetScript("OnClick", function()
    ns.PlaySound(1)
    f:Hide()
end)

local aboutGlyph
local about
local aboutBuilt
local BuildAbout

local function SyncAboutGlyph()
    if not aboutGlyph then return end
    if about and about:IsShown() then
        aboutGlyph:SetVertexColor(1, 1, 1)
    elseif skin and skin.IsActive() then
        aboutGlyph:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.80, 0.69, 0.51))
    else
        aboutGlyph:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.56, 0.63, 0.72))
    end
end

function ns.ShowAbout()
    if not aboutBuilt then
        about:Show()
        BuildAbout()
        about:Hide()
    end
    about:SetShown(not about:IsShown())
    SyncAboutGlyph()
end

local aboutBtn = CreateFrame("Button", nil, f, "BackdropTemplate")
aboutBtn:SetSize(32, 32)
aboutBtn:SetFrameLevel(510)
aboutBtn:SetPoint("TOPRIGHT", f, "TOPRIGHT", -34, -4)
aboutBtn:SetHitRectInsets(-3, -3, -3, -3)
if ns.hui and ns.hui.SkinButton then ns.hui.SkinButton(aboutBtn, { noFrame = true }) end
do
    local q = aboutBtn:CreateTexture(nil, "ARTWORK")
    q:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Brand\\HelpIcon")
    q:SetSize(14, 14)
    q:SetPoint("CENTER")
    q:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.56, 0.63, 0.72))
    aboutGlyph = q
    _G.DF_NS.VisualComp.OnRefresh(function() SyncAboutGlyph() end)
end
aboutBtn:SetScript("OnEnter", function(self)
    aboutGlyph:SetVertexColor(1, 1, 1)
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    GameTooltip:ClearLines()
    GameTooltip:AddLine(L["关于"], 1, 1, 1, true)
    GameTooltip:Show()
end)
aboutBtn:SetScript("OnLeave", function()
    GameTooltip:Hide()
    SyncAboutGlyph()
end)
aboutBtn:SetScript("OnClick", function()
    ns.PlaySound(1)
    ns.ShowAbout()
end)

local aboutCopyPop

about = CreateFrame("Frame", nil, f, "BackdropTemplate")
about:SetFrameLevel(505)
about:SetAllPoints(f)
about:EnableMouse(true)
about:SetScript("OnMouseWheel", function() end)
about:SetScript("OnMouseUp", function()
    ns.PlaySound(1)
    if aboutCopyPop and aboutCopyPop:IsShown() then
        aboutCopyPop:Hide()
        return
    end
    about:Hide()
    SyncAboutGlyph()
end)
about:Hide()
if ns.hui and ns.hui.SkinPopup then
    ns.hui.SkinPopup(about, 8, nil, ns.hui.layer and ns.hui.layer.L0 or nil)
    if ns.hui.SkinShadow then ns.hui.SkinShadow(about) end
else
    about:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
    about:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0x0A / 255, 0x0C / 255, 0x10 / 255, 1))
    _G.DF_NS.VisualComp.OnRefresh(function()
        about:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0x0A / 255, 0x0C / 255, 0x10 / 255, 1))
    end)
end

local AB_EDGE_X = 32
local AB_EDGE_B = 28
local AB_TOP = 52
local AB_GAP = 8
local AB_PAD = 8
local AB_BAR = 8
local AB_CARD_W = (W - AB_EDGE_X * 2 - AB_GAP) / 2
local AB_RIGHT_X = AB_EDGE_X + AB_CARD_W + AB_GAP
local AB_CARD_FULL_W = W - AB_EDGE_X * 2
local AB_CARD_H = H - AB_TOP - AB_EDGE_B
local AB_INNER_W = AB_CARD_W - AB_PAD * 2
local AB_HDR_H = 24
local AB_COLS = 3
local AB_COL_GAP = 8
local AB_ROW_H = 26
local AB_AVAIL_W = AB_INNER_W - AB_BAR
local AB_COL_W = math.floor((AB_AVAIL_W - (AB_COLS - 1) * AB_COL_GAP) / AB_COLS)
local AB_DIV_Y = AB_PAD + AB_HDR_H + 10
local AB_GRID_TOP = AB_DIV_Y + 10
local AB_GRID_H = AB_CARD_H - AB_GRID_TOP - AB_PAD

local AB_LIFT = 94
local AB_HIS_TITLE_GAP = 22
local AB_HIS_BTN_GAP = 14
local AB_HIS_BTN_H = 24
local AB_HIS_BTN_MIN_W = 96
local AB_HIS_TITLE_H = 18
local AB_FOOT_COL_GAP = 16
local AB_ROW_BLANK = 20
local AB_LINK_GAP = 18

local C_AB_VAL = { 0.88, 0.90, 0.93 }
local C_AB_DIM = { 0.62, 0.62, 0.68 }
local C_AB_HEAD = { 0.95, 0.96, 0.98 }
local C_AB_KEYHEX = (_G.DF_NS.VisualComp.Code("8c9eb3"))
_G.DF_NS.VisualComp.OnRefresh(function()
    C_AB_KEYHEX = _G.DF_NS.VisualComp.Text(C_AB_KEYHEX)
end)

local function AbAccentHex()
    local a = (ns.hui and ns.hui.ACCENT) or { 0x46 / 255, 0xbf / 255, 0x72 / 255 }
    return _G.DF_NS.VisualComp.CodeRGB(a[1], a[2], a[3])
end

local function AbCharLen(s)
    local i, n, len = 1, 0, #s
    while i <= len do
        local b = s:byte(i)
        if b >= 240 then i = i + 4
        elseif b >= 224 then i = i + 3
        elseif b >= 192 then i = i + 2
        else i = i + 1 end
        n = n + 1
    end
    return n
end

local function AbCharCut(s, keep)
    local i, c, len = 1, 0, #s
    while i <= len and c < keep do
        local b = s:byte(i)
        if b >= 240 then i = i + 4
        elseif b >= 224 then i = i + 3
        elseif b >= 192 then i = i + 2
        else i = i + 1 end
        c = c + 1
    end
    return s:sub(1, i - 1)
end

local function AbFit(fs, text, maxW)
    fs:SetText(text)
    local w = fs:GetStringWidth()
    if type(w) ~= "number" or w <= maxW then return end
    local lo, hi, best = 1, AbCharLen(text), 0
    while lo <= hi do
        local mid = math.floor((lo + hi) / 2)
        fs:SetText(AbCharCut(text, mid) .. "…")
        local mw = fs:GetStringWidth()
        if type(mw) == "number" and mw <= maxW then
            best = mid
            lo = mid + 1
        else
            hi = mid - 1
        end
    end
    fs:SetText(AbCharCut(text, best) .. "…")
end

function BuildAbout()
    if aboutBuilt then return end
    aboutBuilt = true

    local hasSup = type(ns.BuildAboutSupport) == "function"
    local cardW = hasSup and AB_CARD_W or AB_CARD_FULL_W
    local innerW = cardW - AB_PAD * 2

    local left = CreateFrame("Frame", nil, about, "BackdropTemplate")
    left:SetSize(cardW, AB_CARD_H)
    left:SetPoint("TOPLEFT", about, "TOPLEFT", AB_EDGE_X, -AB_TOP)
    left:SetFrameLevel(about:GetFrameLevel() + 1)
    if left.SetBackdropColor then left:SetBackdropColor(0, 0, 0, 0) end
    if left.SetBackdropBorderColor then left:SetBackdropBorderColor(0, 0, 0, 0) end
    ns.hui.BuildRoundedBG(left, 8, ns.hui.layer.L1, "both", true)

    local icon = left:CreateTexture(nil, "ARTWORK")
    icon:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Brand\\DungeonsForever.blp")
    icon:SetSize(88, 88)
    icon:SetPoint("CENTER", left, "CENTER", 0, 146 + AB_LIFT)

    local brand = left:CreateFontString(nil, "OVERLAY")
    brand:SetFont(ns.FONT, 16, "")
    brand:SetText(L["无限副本手册"])
    brand:SetPoint("CENTER", left, "CENTER", 0, 72 + AB_LIFT)
    brand:SetTextColor(_G.DF_NS.VisualComp.RGB(C_AB_HEAD[1], C_AB_HEAD[2], C_AB_HEAD[3]))
    if skin then skin.Register(brand, "title") end

    local sub = left:CreateFontString(nil, "OVERLAY")
    sub:SetFont(ns.FONT, 14, "")
    sub:SetText("DungeonsForever" .. (DF_VERSION and (" · v" .. DF_VERSION) or ""))
    sub:SetPoint("CENTER", left, "CENTER", 0, 46 + AB_LIFT)
    sub:SetTextColor(_G.DF_NS.VisualComp.RGB(0.55, 0.62, 0.70))

    local studio = left:CreateFontString(nil, "OVERLAY")
    studio:SetFont(ns.FONT, 14, "")
    studio:SetText(L["黑科研研究所"])
    studio:SetPoint("CENTER", left, "CENTER", 0, 20 + AB_LIFT)
    studio:SetTextColor(_G.DF_NS.VisualComp.RGB(0.55, 0.62, 0.70))

    local QQ_NUM = "728916609"
    local KOOK_URL = "https://kook.vip/Imf23q"
    local linkIcons = {
        { file = "qq.tga", title = L["QQ群"], value = QQ_NUM, w = 34, h = 34 },
        { file = "kook.tga", title = L["KOOK"], value = KOOK_URL, w = 41, h = 41 },
    }
    local copyPops = {}
    local function ShowCopyPop(anchor, title, text)
        local p = copyPops[title]
        if not p then
            p = CreateFrame("Frame", nil, about, "BackdropTemplate")
            p:SetSize(248, 110)
            p:SetFrameLevel(about:GetFrameLevel() + 12)
            p:EnableMouse(true)
            if p.SetBackdropColor then p:SetBackdropColor(0, 0, 0, 0) end
            if p.SetBackdropBorderColor then p:SetBackdropBorderColor(0, 0, 0, 0) end
            ns.hui.BuildRoundedBG(p, 8, ns.hui.layer.L0, "both", true)
            if ns.hui.SkinShadow then ns.hui.SkinShadow(p) end

            local t = p:CreateFontString(nil, "OVERLAY")
            t:SetFont(ns.FONT, 14, "")
            t:SetText(title)
            t:SetTextColor(_G.DF_NS.VisualComp.RGB(C_AB_HEAD[1], C_AB_HEAD[2], C_AB_HEAD[3]))
            t:SetPoint("TOPLEFT", p, "TOPLEFT", 12, -12)

            local eb = CreateFrame("EditBox", nil, p, "BackdropTemplate")
            eb:SetSize(224, 26)
            eb:SetPoint("TOPLEFT", p, "TOPLEFT", 12, -36)
            eb:SetAutoFocus(false)
            eb:SetFont(ns.FONT, 14, "")
            eb:SetTextColor(1, 1, 1)
            eb:SetTextInsets(8, 8, 0, 0)
            eb:SetJustifyH("LEFT")
            eb:SetMaxLetters(64)
            if eb.SetBackdropColor then eb:SetBackdropColor(0, 0, 0, 0) end
            if eb.SetBackdropBorderColor then eb:SetBackdropBorderColor(0, 0, 0, 0) end
            ns.hui.BuildRoundedBG(eb, 6, ns.hui.layer.L2, "both", true)
            eb:SetScript("OnEscapePressed", function(self)
                self:ClearFocus()
                p:Hide()
            end)

            local tip = p:CreateFontString(nil, "OVERLAY")
            tip:SetFont(ns.FONT, 12, "")
            tip:SetText(L["全选后 Ctrl+C 复制，Esc 关闭"])
            tip:SetTextColor(_G.DF_NS.VisualComp.RGB(C_AB_DIM[1], C_AB_DIM[2], C_AB_DIM[3]))
            tip:SetPoint("TOPLEFT", p, "TOPLEFT", 12, -72)

            p:SetScript("OnMouseUp", function(self)
                eb:ClearFocus()
                self:Hide()
            end)
            p:SetScript("OnHide", function(self)
                if aboutCopyPop == self then aboutCopyPop = nil end
            end)
            p.eb = eb
            copyPops[title] = p
        end
        if aboutCopyPop == p and p:IsShown() then
            p:Hide()
            return
        end
        if aboutCopyPop then aboutCopyPop:Hide() end
        p:ClearAllPoints()
        p:SetPoint("BOTTOM", anchor, "TOP", 0, 10)
        p:Show()
        aboutCopyPop = p
        p.eb:SetText(text)
        p.eb:HighlightText()
        if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
            C_Timer.After(0, function()
                if p:IsShown() then
                    p.eb:SetFocus()
                    p.eb:HighlightText()
                end
            end)
        else
            p.eb:SetFocus()
        end
    end

    local rows = {
        { key = L["作者"], parts = { { t = L["圆圆"] } } },
        { key = L["制作团队"], parts = { { t = L["专业增强"] .. " wzk" } } },
        { key = L["鸣谢"], parts = { { t = L["黑科研 · 胡里胡涂"] } } },
        { key = L["指令"], parts = {
            { t = "/df", cmd = "/df" },
            { t = " · " },
            { t = "/fbsc", cmd = "/fbsc" },
            { t = " · " },
            { t = L["/副本手册"], cmd = L["/副本手册"] },
            { t = " — " .. L["开关窗口"] },
        } },
        { key = L["语言"], parts = {
            { t = "/dfcn", cmd = "/dfcn" },
            { t = " — " .. L["切换至中文"] },
        } },
        { key = L["页面"], parts = {
            { t = "/df fb", cmd = "/df fb" }, { t = " " .. L["副本"] }, { t = " · " },
            { t = "/df tb", cmd = "/df tb" }, { t = " " .. L["团本"] }, { t = " · " },
            { t = "/df zy", cmd = "/df zy" }, { t = " " .. L["专业"] }, { t = " · " },
            { t = "/df zn", cmd = "/df zn" }, { t = " " .. L["指南"] },
        } },
        { key = L["页面"], parts = {
            { t = "/df ts", cmd = "/df ts" }, { t = " " .. L["探索"] }, { t = " · " },
            { t = "/df hp", cmd = "/df hp" }, { t = " " .. L["藏品"] }, { t = " · " },
            { t = "/df wm", cmd = "/df wm" }, { t = " " .. L["声望"] }, { t = " · " },
            { t = "/df bis", cmd = "/df bis" }, { t = " " .. L["配装"] },
        } },
        { link = true },
    }

    local function BuildLine(row, hot)
        local out = C_AB_KEYHEX .. row.key .. "|r　"
        for pi = 1, #row.parts do
            local p = row.parts[pi]
            if p.cmd then
                out = out .. ((hot == pi) and (_G.DF_NS.VisualComp.Code("ffffff")) or AbAccentHex()) .. p.t .. "|r"
            else
                out = out .. p.t
            end
        end
        return out
    end

    local function SendCmd(cmd)
        if type(ChatFrame_OpenChat) == "function" then
            ChatFrame_OpenChat(cmd)
        end
    end

    local lines = {}
    local ly = -8 + AB_LIFT

    local function DrawLinkRow()
        local maxH = 0
        local totalW = 0
        for ii = 1, #linkIcons do
            local it = linkIcons[ii]
            if it.h > maxH then maxH = it.h end
            totalW = totalW + it.w
        end
        totalW = totalW + AB_LINK_GAP * (#linkIcons - 1)

        local strip = CreateFrame("Frame", nil, left)
        strip:SetSize(innerW, maxH)
        local ac = (ns.hui and ns.hui.ACCENT) or { 0x46 / 255, 0xbf / 255, 0x72 / 255 }
        local x = -totalW / 2
        for ii = 1, #linkIcons do
            local it = linkIcons[ii]
            local b = CreateFrame("Button", nil, strip)
            b:SetSize(it.w, it.h)
            b:SetPoint("CENTER", strip, "CENTER", x + it.w / 2, 0)
            x = x + it.w + AB_LINK_GAP
            b:SetFrameLevel(left:GetFrameLevel() + 2)
            b:EnableMouse(true)
            local tex = b:CreateTexture(nil, "ARTWORK")
            tex:SetAllPoints(b)
            tex:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\About\\" .. it.file)
            tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.90, 0.92, 0.96))
            b:SetScript("OnEnter", function(self)
                tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(ac[1], ac[2], ac[3]))
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:ClearLines()
                GameTooltip:AddLine(it.title, 1, 1, 1, true)
                if not it.act then
                    _G.DF_NS.VisualComp.AddLine(GameTooltip, it.value, ac[1], ac[2], ac[3], true)
                    _G.DF_NS.VisualComp.AddLine(GameTooltip, L["点击复制"], 0.78, 0.80, 0.84, true)
                end
                GameTooltip:Show()
            end)
            b:SetScript("OnLeave", function()
                tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.90, 0.92, 0.96))
                GameTooltip:Hide()
            end)
            b:SetScript("OnClick", function(self)
                ns.PlaySound(1)
                GameTooltip:Hide()
                ShowCopyPop(self, it.title, it.value)
            end)
            if b.SetCursor then b:SetCursor("Interface/Cursor/Point") end
        end
        return strip, maxH
    end

    local linkStrip, linkH
    for i = 1, #rows do
        local row = rows[i]
        if row.link then
            linkStrip, linkH = DrawLinkRow()
        else
            local ln = left:CreateFontString(nil, "OVERLAY")
            ln:SetFont(ns.FONT, 14, "")
            ln:SetJustifyH("CENTER")
            ln:SetWidth(innerW)
            ln:SetPoint("TOP", left, "CENTER", 0, ly)
            ln:SetTextColor(_G.DF_NS.VisualComp.RGB(C_AB_VAL[1], C_AB_VAL[2], C_AB_VAL[3]))

            ln:SetText(row.key)
            local keyW = ln:GetStringWidth() or 0
            ln:SetText(row.key .. "　")
            local headW = ln:GetStringWidth() or 0
            if headW < keyW then headW = keyW + 14 end

            local widths = {}
            local totalW = headW
            for pi = 1, #row.parts do
                ln:SetText(row.parts[pi].t)
                local w = ln:GetStringWidth() or 0
                widths[pi] = w
                totalW = totalW + w
            end

            ln:SetText(BuildLine(row, 0))

            local cursor = (innerW - totalW) / 2 + headW
            for pi = 1, #row.parts do
                local p = row.parts[pi]
                local w = widths[pi]
                if p.cmd then
                    local b = CreateFrame("Button", nil, left)
                    b:SetSize(w + 2, 20)
                    b:SetPoint("LEFT", ln, "LEFT", cursor - 1, 0)
                    b:SetFrameLevel(left:GetFrameLevel() + 2)
                    b:EnableMouse(true)
                    b:SetScript("OnClick", function() SendCmd(p.cmd) end)
                    b:SetScript("OnEnter", function() ln:SetText(BuildLine(row, pi)) end)
                    b:SetScript("OnLeave", function() ln:SetText(BuildLine(row, 0)) end)
                    if b.SetCursor then b:SetCursor("Interface/Cursor/Point") end
                end
                cursor = cursor + w
            end

            lines[#lines + 1] = { fs = ln, row = row }
            local vh = ln:GetStringHeight()
            if type(vh) ~= "number" or vh <= 0 then vh = 14 end
            ly = ly - math.max(28, vh + 10)
            if row.gapAfter then ly = ly - AB_ROW_BLANK end
        end
    end

    local footY = AB_PAD + AB_HIS_BTN_H + AB_HIS_BTN_GAP + AB_HIS_TITLE_H + AB_HIS_TITLE_GAP

    if linkStrip then
        local divY = -AB_CARD_H / 2 + footY
        linkStrip:SetPoint("TOP", left, "CENTER", 0, (ly + 10 + divY) / 2 + linkH / 2)
    end

    local histLine = left:CreateTexture(nil, "ARTWORK")
    histLine:SetTexture("Interface\\Buttons\\WHITE8x8")
    histLine:SetHeight(1)
    local hlv = ns.hui.layer.L3
    histLine:SetVertexColor(_G.DF_NS.VisualComp.RGB(hlv[1], hlv[2], hlv[3], 1))
    histLine:SetPoint("BOTTOMLEFT", left, "BOTTOMLEFT", -AB_PAD, footY)
    histLine:SetPoint("BOTTOMRIGHT", left, "BOTTOMRIGHT", AB_PAD, footY)

    local footHalf = math.floor((innerW - AB_FOOT_COL_GAP) / 2)
    local cxLeft = -math.floor((innerW - footHalf) / 2)
    local cxRight = math.floor((innerW - footHalf) / 2)
    local acc = (ns.hui and ns.hui.ACCENT) or { 0x46 / 255, 0xbf / 255, 0x72 / 255 }

    local histTitle = left:CreateFontString(nil, "OVERLAY")
    histTitle:SetFont(ns.FONT, 14, "")
    histTitle:SetText(L["更新记录"])
    histTitle:SetPoint("TOP", histLine, "BOTTOM", cxLeft, -AB_HIS_TITLE_GAP)
    histTitle:SetTextColor(_G.DF_NS.VisualComp.RGB(0.80, 0.82, 0.86))

    local histBtn = ns.CreateButton(left)
    histBtn:SetHeight(AB_HIS_BTN_H)
    histBtn:SetPoint("TOP", histTitle, "BOTTOM", 0, -AB_HIS_BTN_GAP)
    histBtn:SetFrameLevel(left:GetFrameLevel() + 2)
    histBtn:SetHitRectInsets(-2, -2, -2, -2)
    histBtn:SetPushedTextOffset(0, 0)
    histBtn:SetText("v" .. (ns.UpdateVer or DF_VERSION or ""))
    local histText = histBtn:GetFontString()
    local histW = 0
    if histText then
        histText:SetFont(ns.FONT, 14, "")
        local okw, vw = pcall(histText.GetStringWidth, histText)
        if okw and type(vw) == "number" and vw > 0 then histW = vw end
    end
    histBtn:SetWidth(math.max(AB_HIS_BTN_MIN_W, math.floor(histW + 18)))
    histBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        if ns.ShowUpdatePopup then ns.ShowUpdatePopup() end
    end)
    if histBtn.SetCursor then histBtn:SetCursor("Interface/Cursor/Point") end

    local FB_URL = "https://docs.qq.com/form/page/DR01ocU1CbHVza29K"
    local fbShade
    local fbBuilt

    local function BuildFeedback()
        if fbBuilt then return end
        fbBuilt = true

        local shade = CreateFrame("Button", "DungeonsForeverFeedback", about)
        shade:SetAllPoints(about)
        shade:SetFrameLevel(about:GetFrameLevel() + 20)
        local shBg = shade:CreateTexture(nil, "BACKGROUND")
        shBg:SetAllPoints()
        shBg:SetColorTexture(0, 0, 0, 0.52)
        shade:SetScript("OnClick", function() shade:Hide() end)
        shade:Hide()
        ns.RegisterSpecialFrame("DungeonsForeverFeedback")

        local pop = CreateFrame("Frame", nil, shade, "BackdropTemplate")
        pop:SetSize(352, 372)
        pop:SetPoint("CENTER", about, "CENTER", 0, 0)
        pop:SetFrameLevel(shade:GetFrameLevel() + 2)
        pop:SetClampedToScreen(true)
        pop:EnableMouse(true)
        if pop.SetBackdropColor then pop:SetBackdropColor(0, 0, 0, 0) end
        if pop.SetBackdropBorderColor then pop:SetBackdropBorderColor(0, 0, 0, 0) end
        if ns.hui.SkinPopup then ns.hui.SkinPopup(pop, 10, nil, ns.hui.layer.L0) end
        if ns.hui.SkinShadow then ns.hui.SkinShadow(pop) end

        local t = pop:CreateFontString(nil, "OVERLAY")
        t:SetFont(ns.FONT, 15, "")
        t:SetText(L["建议/问题反馈"])
        t:SetTextColor(_G.DF_NS.VisualComp.RGB(C_AB_HEAD[1], C_AB_HEAD[2], C_AB_HEAD[3]))
        t:SetPoint("TOP", pop, "TOP", 0, -14)

        local close = CreateFrame("Button", nil, pop)
        close:SetSize(24, 24)
        close:SetPoint("TOPRIGHT", pop, "TOPRIGHT", -8, -8)
        close:SetFrameLevel(pop:GetFrameLevel() + 3)
        close:SetHitRectInsets(-4, -4, -4, -4)
        local ci = close:CreateTexture(nil, "ARTWORK")
        ci:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\textures\\YY_close")
        ci:SetSize(14, 14)
        ci:SetPoint("CENTER")
        local cg = 0xa0 / 255
        ci:SetVertexColor(_G.DF_NS.VisualComp.RGB(cg, cg, cg))
        close:SetScript("OnEnter", function() ci:SetVertexColor(1, 1, 1) end)
        close:SetScript("OnLeave", function() ci:SetVertexColor(_G.DF_NS.VisualComp.RGB(cg, cg, cg)) end)
        if skin then
            skin.Register(t, "title")
            skin.Register(close, "close")
            skin.Suppress(close, ci)
        end
        close:SetScript("OnClick", function()
            ns.PlaySound(1)
            shade:Hide()
        end)

        local plate = CreateFrame("Frame", nil, pop, "BackdropTemplate")
        plate:SetSize(208, 208)
        plate:SetPoint("TOP", pop, "TOP", 0, -46)
        plate:SetFrameLevel(pop:GetFrameLevel() + 1)
        if plate.SetBackdropColor then plate:SetBackdropColor(0, 0, 0, 0) end
        if plate.SetBackdropBorderColor then plate:SetBackdropBorderColor(0, 0, 0, 0) end
        ns.hui.BuildRoundedBG(plate, 6, ns.hui.layer.L2, "both", false)

        local qr = plate:CreateTexture(nil, "ARTWORK")
        qr:SetAllPoints()
        qr:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\About\\feedback-qr.tga")

        local eb = CreateFrame("EditBox", nil, pop, "BackdropTemplate")
        eb:SetSize(320, 26)
        eb:SetPoint("TOP", pop, "TOP", 0, -288)
        eb:SetAutoFocus(false)
        eb:SetFont(ns.FONT, 11, "")
        eb:SetTextColor(1, 1, 1)
        eb:SetTextInsets(8, 8, 0, 0)
        eb:SetJustifyH("LEFT")
        eb:SetMaxLetters(96)
        if eb.SetBackdropColor then eb:SetBackdropColor(0, 0, 0, 0) end
        if eb.SetBackdropBorderColor then eb:SetBackdropBorderColor(0, 0, 0, 0) end
        ns.hui.BuildRoundedBG(eb, 6, ns.hui.layer.L2, "both", true)
        eb:SetText(FB_URL)
        eb:SetCursorPosition(0)
        eb:SetScript("OnEscapePressed", function(self)
            self:ClearFocus()
            shade:Hide()
        end)
        eb:SetScript("OnEditFocusGained", function(self)
            self:HighlightText()
        end)

        local hit = CreateFrame("Button", nil, pop)
        hit:SetAllPoints(eb)
        hit:SetFrameLevel(eb:GetFrameLevel() + 1)
        hit:SetScript("OnClick", function()
            ns.PlaySound(1)
            eb:SetFocus()
            eb:HighlightText()
        end)

        local link = CreateFrame("Button", nil, pop)
        link:SetSize(200, 20)
        link:SetPoint("TOP", pop, "TOP", 0, -262)
        local lt = link:CreateFontString(nil, "OVERLAY")
        lt:SetFont(ns.FONT, 13, "")
        lt:SetText(L["前往腾讯文档反馈 bug"])
        lt:SetTextColor(_G.DF_NS.VisualComp.RGB(acc[1], acc[2], acc[3]))
        lt:SetPoint("CENTER")
        link:SetScript("OnClick", function()
            ns.PlaySound(1)
            eb:SetText(FB_URL)
            eb:SetFocus()
            eb:HighlightText()
        end)
        link:SetScript("OnEnter", function() lt:SetTextColor(1, 1, 1) end)
        link:SetScript("OnLeave", function() lt:SetTextColor(_G.DF_NS.VisualComp.RGB(acc[1], acc[2], acc[3])) end)
        if link.SetCursor then link:SetCursor("Interface/Cursor/Point") end

        local tip = pop:CreateFontString(nil, "OVERLAY")
        tip:SetFont(ns.FONT, 12, "")
        tip:SetText(L["手机扫码填写 · 电脑点击复制链接"])
        tip:SetTextColor(_G.DF_NS.VisualComp.RGB(C_AB_DIM[1], C_AB_DIM[2], C_AB_DIM[3]))
        tip:SetPoint("TOP", pop, "TOP", 0, -320)

        local esc = pop:CreateFontString(nil, "OVERLAY")
        esc:SetFont(ns.FONT, 12, "")
        esc:SetText(L["点击空白处或按 Esc 关闭"])
        esc:SetTextColor(_G.DF_NS.VisualComp.RGB(C_AB_DIM[1], C_AB_DIM[2], C_AB_DIM[3]))
        esc:SetPoint("TOP", pop, "TOP", 0, -340)

        shade.eb = eb
        fbShade = shade
    end

    local fbTitle = left:CreateFontString(nil, "OVERLAY")
    fbTitle:SetFont(ns.FONT, 14, "")
    fbTitle:SetText(L["反馈"])
    fbTitle:SetPoint("TOP", histLine, "BOTTOM", cxRight, -AB_HIS_TITLE_GAP)
    fbTitle:SetTextColor(_G.DF_NS.VisualComp.RGB(0.80, 0.82, 0.86))

    local fbBtn = ns.CreateButton(left)
    fbBtn:SetHeight(AB_HIS_BTN_H)
    fbBtn:SetPoint("TOP", fbTitle, "BOTTOM", 0, -AB_HIS_BTN_GAP)
    fbBtn:SetFrameLevel(left:GetFrameLevel() + 2)
    fbBtn:SetHitRectInsets(-2, -2, -2, -2)
    fbBtn:SetPushedTextOffset(0, 0)
    fbBtn:SetText(L["建议/问题反馈"])
    fbBtn.__huiKeepTextColor = true
    local fbText = fbBtn:GetFontString()
    local fbW = 0
    if fbText then
        fbText:SetFont(ns.FONT, 14, "")
        fbText:SetTextColor(_G.DF_NS.VisualComp.RGB(acc[1], acc[2], acc[3]))
        local okw, vw = pcall(fbText.GetStringWidth, fbText)
        if okw and type(vw) == "number" and vw > 0 then fbW = vw end
    end
    fbBtn:SetWidth(math.max(AB_HIS_BTN_MIN_W, math.floor(fbW + 18)))
    fbBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        BuildFeedback()
        fbShade.eb:ClearFocus()
        fbShade.eb:SetText(FB_URL)
        fbShade.eb:SetCursorPosition(0)
        fbShade:Show()
    end)
    fbBtn:SetScript("OnEnter", function(self)
        if fbText then fbText:SetTextColor(1, 1, 1) end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(L["建议/问题反馈"], 1, 1, 1, true)
        _G.DF_NS.VisualComp.AddLine(GameTooltip, FB_URL, acc[1], acc[2], acc[3], true)
        GameTooltip:Show()
    end)
    fbBtn:SetScript("OnLeave", function()
        if fbText then fbText:SetTextColor(_G.DF_NS.VisualComp.RGB(acc[1], acc[2], acc[3])) end
        GameTooltip:Hide()
    end)
    if fbBtn.SetCursor then fbBtn:SetCursor("Interface/Cursor/Point") end
    about:HookScript("OnHide", function()
        if fbShade then fbShade:Hide() end
    end)

    if type(ns.BuildAboutSupport) == "function" then
        ns.BuildAboutSupport(about, {
            x = AB_RIGHT_X,
            top = AB_TOP,
            w = AB_CARD_W,
            h = AB_CARD_H,
            pad = AB_PAD,
            divY = AB_DIV_Y,
            gridTop = AB_GRID_TOP,
            gridH = AB_GRID_H,
            availW = AB_AVAIL_W,
            colW = AB_COL_W,
            cols = AB_COLS,
            colGap = AB_COL_GAP,
            rowH = AB_ROW_H,
            bar = AB_BAR,
            fit = AbFit,
            sync = SyncAboutGlyph,
            head = C_AB_HEAD,
            val = C_AB_VAL,
            dim = C_AB_DIM,
        })
    end

    ns.hui.AddRepaint(about, function()
        for i = 1, #lines do
            local r = lines[i]
            r.fs:SetText(BuildLine(r.row, 0))
        end
        local h2 = ns.hui.layer.L3
        histLine:SetVertexColor(_G.DF_NS.VisualComp.RGB(h2[1], h2[2], h2[3], 1))
    end)
end

local settingsGlyph
local settingsPop
local BuildTipCard
local BuildAppearanceCard
local BuildEnhCard
local appearanceCard
local appearanceBtn
local appearanceDot
local appearanceArrow
local appearanceRingBtn
local appearanceRingDot
local appearanceRingArrow
local THEME_CHOICES = {
    "green", "youfeng", "zhangliangying", "orange", "orangered",
    "red", "pink", "tonghang", "qq",
}
local C_THEME_FALLBACK = { 0x46 / 255, 0xbf / 255, 0x72 / 255 }
local C_RING_LINE = { 0.8, 0.8, 0.8 }
local C_RING_NONE = { 0.45, 0.45, 0.45 }

local function ThemeAccent(key)
    local pal = ns.hui and ns.hui.palette and ns.hui.palette[key]
    return (pal and pal.accent) or C_THEME_FALLBACK
end

local function ThemeName(key)
    local pal = ns.hui and ns.hui.palette and ns.hui.palette[key]
    return (pal and ns.TR(pal.name)) or key
end

local function CurTheme()
    local cur = DungeonsForeverDB.libHUI and DungeonsForeverDB.libHUI.colorTheme
    if not cur or not (ns.hui and ns.hui.palette and ns.hui.palette[cur]) then cur = "green" end
    return cur
end

local function PaintAppearance()
    local key = CurTheme()
    local native = skin and skin.IsActive()
    local ac = native and ns.hui.ACCENT or ThemeAccent(key)
    if appearanceDot then appearanceDot:SetVertexColor(_G.DF_NS.VisualComp.RGB(ac[1], ac[2], ac[3])) end
    if appearanceArrow then appearanceArrow:SetTextColor(_G.DF_NS.VisualComp.RGB(ac[1], ac[2], ac[3])) end
    if appearanceBtn then
        local fs = appearanceBtn:GetFontString()
        if fs then
            fs:SetText(native and L["原生风格（水果版）"] or ThemeName(key))
            fs:SetTextColor(1, 1, 1)
        end
        ns.hui.SetButtonSelected(appearanceBtn, true)
        if skin then
            appearanceArrow:SetShown(not native)
            appearanceBtn:SetEnabled(not native)
        end
    end
end

local function PaintRingMode()
    local mode = "glow"
    if ns.hui and ns.hui.RingMode then mode = ns.hui.RingMode() end
    local ac = (ns.hui and ns.hui.ACCENT) or C_THEME_FALLBACK
    local dc = ac
    if mode == "line" then dc = C_RING_LINE end
    if mode == "none" then dc = C_RING_NONE end
    if appearanceRingDot then appearanceRingDot:SetVertexColor(_G.DF_NS.VisualComp.RGB(dc[1], dc[2], dc[3])) end
    if appearanceRingArrow then appearanceRingArrow:SetTextColor(_G.DF_NS.VisualComp.RGB(dc[1], dc[2], dc[3])) end
    if appearanceRingBtn then
        local fs = appearanceRingBtn:GetFontString()
        if fs then
            fs:SetText(L["图标描边"])
            fs:SetTextColor(1, 1, 1)
        end
        if ns.hui and ns.hui.SetButtonSelected then ns.hui.SetButtonSelected(appearanceRingBtn, true) end
    end
end

local function SyncSettingsGlyph()
    if not settingsGlyph then return end
    if skin and skin.IsActive() and not (settingsPop and settingsPop:IsShown()) then
        settingsGlyph:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.80, 0.69, 0.51))
        return
    end
    local c = (settingsPop and settingsPop:IsShown()) and ns.SET_ICON_ON or ns.SET_ICON_IDLE
    settingsGlyph:SetVertexColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
end

local settingsBtn = CreateFrame("Button", nil, f, "BackdropTemplate")
settingsBtn:SetSize(32, 32)
settingsBtn:SetFrameLevel(510)
settingsBtn:SetPoint("TOPRIGHT", f, "TOPRIGHT", -66, -4)
settingsBtn:SetHitRectInsets(-3, -3, -3, -3)
if ns.hui and ns.hui.SkinButton then ns.hui.SkinButton(settingsBtn, { noFrame = true }) end
do
    local g = settingsBtn:CreateTexture(nil, "ARTWORK")
    g:SetTexture(ns.SET_ICON)
    g:SetSize(14, 14)
    g:SetPoint("CENTER")
    g:SetVertexColor(_G.DF_NS.VisualComp.RGB(ns.SET_ICON_IDLE[1], ns.SET_ICON_IDLE[2], ns.SET_ICON_IDLE[3]))
    settingsGlyph = g
    _G.DF_NS.VisualComp.OnRefresh(function() SyncSettingsGlyph() end)
end
if skin then
    skin.Register(f, "window")
    skin.Register(title, "title", {size = 14})
    skin.Register(settingsBtn, "icon")
    skin.Register(aboutBtn, "icon")
    local function PlaceHeaderButton(bt, native, x, oldX)
        local isClose = bt == close
        local size = native and (isClose and 28 or 20) or 32
        local hit = native and (isClose and 0 or -1) or -3
        bt:SetSize(size, size)
        bt:SetHitRectInsets(hit, hit, hit, hit)
        bt:ClearAllPoints()
        bt:SetPoint("TOPRIGHT", f, "TOPRIGHT", native and x or oldX, native and (isClose and 3 or -1) or -4)
    end
    local function PaintHeader()
        local native = skin.IsActive()
        title:ClearAllPoints()
        subtitle:ClearAllPoints()
        title:SetDrawLayer("OVERLAY", native and 4 or 0)
        subtitle:SetDrawLayer("OVERLAY", native and 4 or 0)
        about:ClearAllPoints()
        if native then
            title:SetPoint("TOP", f, "TOP", 0, -4)
            subtitle:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -5)
            about:SetPoint("TOPLEFT", f, "TOPLEFT", 6, -21)
            about:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -6, 5)
        else
            about:SetAllPoints(f)
            title:SetPoint("TOPLEFT", f, "TOPLEFT", 18, -4)
            subtitle:SetPoint("LEFT", title, "RIGHT", 10, 0)
        end
        PaintHeaderText()
        PlaceHeaderButton(close, native, 0, -4)
        PlaceHeaderButton(aboutBtn, native, -30, -34)
        PlaceHeaderButton(settingsBtn, native, -60, -66)
        SyncAboutGlyph()
        SyncSettingsGlyph()
        if appearanceCard then
            PaintAppearance()
            PaintRingMode()
        end
    end
    skin.OnChange(PaintHeader)
    if skin.IsActive() then PaintHeader() end
end
settingsBtn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    GameTooltip:ClearLines()
    GameTooltip:AddLine(L["设置"], 1, 1, 1, true)
    GameTooltip:Show()
end)
settingsBtn:SetScript("OnLeave", function()
    GameTooltip:Hide()
    SyncSettingsGlyph()
end)
settingsBtn:SetScript("OnClick", function()
    ns.PlaySound(1)
    if ns.SettingsWindow and ns.SettingsWindow.Toggle then ns.SettingsWindow.Toggle() return end
    local show = not settingsPop:IsShown()
    if show then
        about:Hide()
        SyncAboutGlyph()
        if ns.LootFilterUI and ns.LootFilterUI.CloseConfig then ns.LootFilterUI:CloseConfig() end
        if ns.CloseExploreMapSettings then ns.CloseExploreMapSettings() end
        if ns.CloseQuestPinSettings then ns.CloseQuestPinSettings() end
    end
    if show and ns.QuickBar then ns.QuickBar:SyncSettings() end
    if show then BuildTipCard() end
    if show then BuildAppearanceCard() end
    if show then BuildEnhCard() end
    if show then BuildKeybindRow() end
    settingsPop:SetShown(show)
    SyncSettingsGlyph()
end)

local ENH_CARD_H = 116

settingsPop = CreateFrame("Frame", nil, f, "BackdropTemplate")
settingsPop:SetFrameLevel(512)
settingsPop:SetPoint("TOPLEFT", f, "TOPRIGHT", 4, 0)
settingsPop:SetPoint("BOTTOMLEFT", f, "BOTTOMRIGHT", 4, 0)
settingsPop:SetWidth(220)
settingsPop:EnableMouse(true)
settingsPop:SetScript("OnMouseWheel", function() end)
settingsPop:Hide()
if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
    ns.hui.SkinPopup(settingsPop, 8, nil, ns.hui.layer.L0)
    if ns.hui.SkinShadow then ns.hui.SkinShadow(settingsPop) end
else
    settingsPop:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
    settingsPop:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0x0A / 255, 0x0C / 255, 0x10 / 255, 1))
    _G.DF_NS.VisualComp.OnRefresh(function()
        settingsPop:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0x0A / 255, 0x0C / 255, 0x10 / 255, 1))
    end)
end

ns.CloseSettings = function()
    if settingsPop then settingsPop:Hide() end
    SyncSettingsGlyph()
end

ns.SettingsPopup = settingsPop

local settingsTitle
do
    local title = settingsPop:CreateFontString(nil, "OVERLAY")
    title:SetFont(ns.FONT, 16, "")
    title:SetText(L["设置"])
    title:SetPoint("TOPLEFT", settingsPop, "TOPLEFT", 16, -14)
    title:SetTextColor(_G.DF_NS.VisualComp.RGB(0.95, 0.96, 0.98))
    settingsTitle = title
    _G.DF_NS.VisualComp.OnRefresh(function()
        title:SetTextColor(_G.DF_NS.VisualComp.RGB(0.95, 0.96, 0.98))
    end)
end

local TIP_CARD_H = 66
local SET_COL2_X = 106
local SET_COL3_X = 148
local C_TIP_TXT = { 0.88, 0.88, 0.88 }
local C_TIP_DIM = { 0.62, 0.62, 0.62 }
local tipCard
local tipPreviewBt
local tipPreviewOn = false

local function PaintTipPreview(on)
    if tipPreviewBt and tipPreviewBt.lab then
        if on then
            tipPreviewBt.lab:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0))
        else
            tipPreviewBt.lab:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TIP_TXT[1], C_TIP_TXT[2], C_TIP_TXT[3]))
        end
    end
end

function BuildAppearanceCard()
    if not (ns.hui and ns.hui.layer) then return end
    if appearanceCard then
        PaintAppearance()
        PaintRingMode()
        return
    end
    local card = CreateFrame("Frame", nil, settingsPop, "BackdropTemplate")
    if ns.hui.BuildRoundedBG then
        local base, border = ns.hui.BuildRoundedBG(card, 8, ns.hui.layer.L2, "both", true, 1)
        if skin then skin.Card(card, base, border, nil, true) end
    else
        card:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        card:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0x16 / 255, 0x1A / 255, 0x22 / 255, 1))
        card:SetBackdropBorderColor(1, 1, 1, 0.1)
    end
    if tipCard then
        card:SetPoint("TOPLEFT", tipCard, "BOTTOMLEFT", 0, -10)
        card:SetPoint("TOPRIGHT", tipCard, "BOTTOMRIGHT", 0, -10)
    else
        card:SetPoint("TOPLEFT", settingsPop, "TOPLEFT", 6, -38)
        card:SetPoint("TOPRIGHT", settingsPop, "TOPRIGHT", -6, -38)
    end
    card:SetHeight(94)
    appearanceCard = card

    local hd = card:CreateFontString(nil, "OVERLAY")
    hd:SetFont(ns.FONT, 16, "")
    hd:SetPoint("TOPLEFT", card, "TOPLEFT", 8, -8)
    hd:SetText(L["外观"])
    hd:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TIP_DIM[1], C_TIP_DIM[2], C_TIP_DIM[3]))
    if skin then skin.Register(hd, "title") end

    local bt = ns.CreateButton(card)
    bt:SetHeight(24)
    bt:SetPoint("TOPLEFT", card, "TOPLEFT", 8, -30)
    bt:SetPoint("TOPRIGHT", card, "TOPRIGHT", -8, -30)
    bt.__huiKeepTextColor = true
    local fs = bt:GetFontString()
    if fs then
        fs:ClearAllPoints()
        fs:SetPoint("LEFT", bt, "LEFT", 26, 0)
        fs:SetPoint("RIGHT", bt, "RIGHT", -26, 0)
        fs:SetJustifyH("LEFT")
    end
    local dot = bt:CreateTexture(nil, "ARTWORK")
    dot:SetSize(12, 12)
    dot:SetPoint("LEFT", bt, "LEFT", 9, 0)
    dot:SetTexture("Interface\\Buttons\\WHITE8x8")
    if ns.hui.RoundIcon then ns.hui.RoundIcon(dot) end
    local arrow = bt:CreateFontString(nil, "OVERLAY")
    arrow:SetFont(ns.FONT, 12, "")
    arrow:SetPoint("RIGHT", bt, "RIGHT", -8, 0)
    arrow:SetText("\226\150\188")
    bt:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        if not (ns.hui and ns.hui.ShowMenu) then return end
        local cur = CurTheme()
        local items = {}
        for _, key in ipairs(THEME_CHOICES) do
            local ac = ThemeAccent(key)
            items[#items + 1] = {
                text = ThemeName(key),
                swatch = ac,
                hlColor = ac,
                selected = (key == cur),
                func = function()
                    ns.hui.ApplyColorTheme(key)
                    PaintAppearance()
                    PaintRingMode()
                end,
            }
        end
        ns.hui.ShowMenu(items, { owner = self, anchor = self, up = true })
    end)
    appearanceBtn = bt
    appearanceDot = dot
    appearanceArrow = arrow

    local rb = ns.CreateButton(card)
    rb:SetHeight(24)
    rb:SetPoint("TOPLEFT", card, "TOPLEFT", 8, -58)
    rb:SetPoint("TOPRIGHT", card, "TOPRIGHT", -8, -58)
    rb.__huiKeepTextColor = true
    local rfs = rb:GetFontString()
    if rfs then
        rfs:ClearAllPoints()
        rfs:SetPoint("LEFT", rb, "LEFT", 26, 0)
        rfs:SetPoint("RIGHT", rb, "RIGHT", -26, 0)
        rfs:SetJustifyH("LEFT")
    end
    local rdot = rb:CreateTexture(nil, "ARTWORK")
    rdot:SetSize(12, 12)
    rdot:SetPoint("LEFT", rb, "LEFT", 9, 0)
    rdot:SetTexture("Interface\\Buttons\\WHITE8x8")
    if ns.hui.RoundIcon then ns.hui.RoundIcon(rdot) end
    local rarrow = rb:CreateFontString(nil, "OVERLAY")
    rarrow:SetFont(ns.FONT, 12, "")
    rarrow:SetPoint("RIGHT", rb, "RIGHT", -8, 0)
    rarrow:SetText("\226\150\188")
    rb:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        if not (ns.hui and ns.hui.ShowMenu) then return end
        local cur = "glow"
        if ns.hui.RingMode then cur = ns.hui.RingMode() end
        local ac = ns.hui.ACCENT or C_THEME_FALLBACK
        local items = {
            {
                text = L["柔光"],
                hlColor = ac,
                selected = (cur == "glow"),
                func = function()
                    if ns.hui.SetIconRingMode then ns.hui.SetIconRingMode("glow") end
                    PaintRingMode()
                end,
            },
            {
                text = L["实线"],
                hlColor = C_RING_LINE,
                selected = (cur == "line"),
                func = function()
                    if ns.hui.SetIconRingMode then ns.hui.SetIconRingMode("line") end
                    PaintRingMode()
                end,
            },
            {
                text = L["无描边"],
                hlColor = C_RING_NONE,
                selected = (cur == "none"),
                func = function()
                    if ns.hui.SetIconRingMode then ns.hui.SetIconRingMode("none") end
                    PaintRingMode()
                end,
            },
        }
        ns.hui.ShowMenu(items, { owner = self, anchor = self, up = true })
    end)
    appearanceRingBtn = rb
    appearanceRingDot = rdot
    appearanceRingArrow = rarrow
    PaintAppearance()
    PaintRingMode()
end
ns.BuildAppearanceCard = BuildAppearanceCard
ns.PaintAppearance = PaintAppearance

local enhCard
local spellToggle
local talentToggle
local legacyToggle
local bgArrowToggle
local bgArrowScope
local ahScanToggle

local function BagScopeShort()
    local s = ns.BagArrow and ns.BagArrow.Scope and ns.BagArrow.Scope() or nil
    if s == "all" then
        return L["任一专精"]
    elseif s == "manual" then
        return L["跟随选择"]
    end
    return L["当前天赋"]
end

local function SpellBlocked()
    return (ns.SpellTabsTaken and ns.SpellTabsTaken()) and true or false
end

local function SyncEnhCard()
    if spellToggle then
        spellToggle:SetChecked((ns.SpellEnhOn and ns.SpellEnhOn()) and true or false)
        local blocked = SpellBlocked()
        spellToggle:SetAlpha(blocked and 0.4 or 1)
        if blocked then
            spellToggle:Disable()
        else
            spellToggle:Enable()
        end
    end
    if talentToggle then
        talentToggle:SetChecked((ns.TalentEnhOn and ns.TalentEnhOn()) and true or false)
    end
    if legacyToggle then
        legacyToggle:SetChecked((ns.LegacyEnhOn and ns.LegacyEnhOn()) and true or false)
    end
    if bgArrowToggle then
        local on = (ns.BagArrow and ns.BagArrow.On and ns.BagArrow.On()) and true or false
        bgArrowToggle:SetChecked(on)
        if ns.BagArrow then
            bgArrowToggle:Enable()
            bgArrowToggle:SetAlpha(1)
        else
            bgArrowToggle:Disable()
            bgArrowToggle:SetAlpha(0.4)
        end
    end
    if bgArrowScope then
        if ns.BagArrow then
            bgArrowScope:Show()
        else
            bgArrowScope:Hide()
        end
        if bgArrowScope.lbl then bgArrowScope.lbl:SetText(BagScopeShort()) end
    end
    if ahScanToggle then
        ahScanToggle:SetChecked((ns.AHScanOn and ns.AHScanOn()) and true or false)
    end
end

local function AnchorEnhCard()
    if not enhCard then return end
    enhCard:ClearAllPoints()
    local up = appearanceCard or tipCard
    if up then
        enhCard:SetPoint("TOPLEFT", up, "BOTTOMLEFT", 0, -8)
        enhCard:SetPoint("TOPRIGHT", up, "BOTTOMRIGHT", 0, -8)
    else
        enhCard:SetPoint("TOPLEFT", settingsPop, "TOPLEFT", 6, -38)
        enhCard:SetPoint("TOPRIGHT", settingsPop, "TOPRIGHT", -6, -38)
    end
end

local function EnhCell(card, x, y, title, tip, noteFn)
    local tg = CreateFrame("CheckButton", nil, card)
    tg:SetSize(28, 16)
    tg:EnableMouse(true)
    if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(tg) end
    tg:SetPoint("TOPLEFT", card, "TOPLEFT", x, y)
    tg:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(title, 1, 1, 1, true)
        if noteFn then
            local lines = noteFn()
            if lines then
                for i = 1, #lines do
                    _G.DF_NS.VisualComp.AddLine(GameTooltip, lines[i], 1, 0.55, 0.35, true)
                end
            end
        end
        _G.DF_NS.VisualComp.AddLine(GameTooltip, tip, 0.78, 0.80, 0.84, true)
        GameTooltip:Show()
    end)
    tg:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    local lb = card:CreateFontString(nil, "OVERLAY")
    lb:SetFont(ns.FONT, 12, "")
    lb:SetPoint("LEFT", tg, "RIGHT", 3, 0)
    lb:SetJustifyH("LEFT")
    lb:SetText(title)
    lb:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TIP_TXT[1], C_TIP_TXT[2], C_TIP_TXT[3]))
    return tg
end

function BuildEnhCard()
    if enhCard then
        AnchorEnhCard()
        SyncEnhCard()
        return
    end
    local card = CreateFrame("Frame", nil, settingsPop, "BackdropTemplate")
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        local base, border = ns.hui.BuildRoundedBG(card, 8, ns.hui.layer.L2, "both", true, 1)
        if skin then skin.Card(card, base, border, nil, true) end
    else
        card:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        card:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0x16 / 255, 0x1A / 255, 0x22 / 255, 1))
        card:SetBackdropBorderColor(1, 1, 1, 0.1)
    end
    enhCard = card
    AnchorEnhCard()
    card:SetHeight(ENH_CARD_H)

    local hd = card:CreateFontString(nil, "OVERLAY")
    hd:SetFont(ns.FONT, 14, "")
    hd:SetPoint("TOPLEFT", card, "TOPLEFT", 8, -8)
    hd:SetText(L["原生界面增强"])
    hd:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TIP_DIM[1], C_TIP_DIM[2], C_TIP_DIM[3]))

    spellToggle = EnhCell(card, 2, -30, L["技能页增强"], L["在原生技能书里增加职业技能与训练师页"],
        function()
            if not SpellBlocked() then return nil end
            return { L["其它插件已占用技能书页签，本项暂不可用"],
                     L["两个插件不能同时往技能书里加页；关掉对方的技能页增强并重载后，这里会自动恢复。"] }
        end)
    talentToggle = EnhCell(card, 113, -30, L["天赋页增强"], L["在原生天赋界面增加天赋模拟页与加点序号"])
    legacyToggle = EnhCell(card, 2, -50, L["传承点增强"], L["在原生传承界面增加推荐加点卡片与方案页"])
    bgArrowToggle = EnhCell(card, 2, -70, L["背包提升箭头"], L["在背包/银行物品图标上显示相对当前配装的提升箭头"])
    bgArrowScope = ns.CreateButton(card)
    do
        local afs = bgArrowScope:GetFontString()
        if afs then afs:SetFont(ns.FONT, 14, "") end
    end
    bgArrowScope:SetSize(92, 24)
    bgArrowScope:SetPushedTextOffset(0, 0)
    bgArrowScope:SetPoint("TOPLEFT", card, "TOPLEFT", 113, -68)
    bgArrowScope.lbl = bgArrowScope:GetFontString()
    ahScanToggle = EnhCell(card, 2, -90, L["拍卖行扫描"], L["在原生拍卖行窗口显示「扫描行情」按钮与扫描提示条"])

    spellToggle:SetScript("OnClick", function(self)
        if SpellBlocked() then return end
        ns.PlaySound(1)
        local nv = not (ns.SpellEnhOn and ns.SpellEnhOn())
        self:SetChecked(nv)
        if ns.SetSpellEnh then ns.SetSpellEnh(nv) end
        SyncEnhCard()
    end)
    talentToggle:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        local nv = not (ns.TalentEnhOn and ns.TalentEnhOn())
        self:SetChecked(nv)
        if ns.SetTalentEnh then ns.SetTalentEnh(nv) end
        SyncEnhCard()
    end)
    legacyToggle:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        local nv = not (ns.LegacyEnhOn and ns.LegacyEnhOn())
        self:SetChecked(nv)
        if ns.SetLegacyEnh then ns.SetLegacyEnh(nv) end
        SyncEnhCard()
    end)
    bgArrowToggle:SetScript("OnClick", function(self)
        if not (ns.BagArrow and ns.BagArrow.SetOn and ns.BagArrow.On) then return end
        ns.PlaySound(1)
        local nv = not ns.BagArrow.On()
        self:SetChecked(nv)
        ns.BagArrow.SetOn(nv)
        SyncEnhCard()
    end)
    bgArrowScope:SetScript("OnClick", function()
        if not (ns.BagArrow and ns.BagArrow.CycleScope) then return end
        ns.PlaySound(1)
        ns.BagArrow.CycleScope()
        SyncEnhCard()
    end)
    bgArrowScope:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(L["作用范围"], 1, 1, 1, true)
        local full = (ns.BisModule and ns.BisModule.ArrowScopeText and ns.BisModule.ArrowScopeText()) or BagScopeShort()
        _G.DF_NS.VisualComp.AddLine(GameTooltip, full, 0.78, 0.80, 0.84, true)
        GameTooltip:Show()
    end)
    bgArrowScope:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    ahScanToggle:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        local nv = not (ns.AHScanOn and ns.AHScanOn())
        self:SetChecked(nv)
        if ns.SetAHScan then ns.SetAHScan(nv) end
        SyncEnhCard()
    end)
    SyncEnhCard()
end
ns.BuildEnhCard = BuildEnhCard

ns.SyncZoneHintCard = SyncEnhCard

local keybindBtn
local keybindReopen
local keybindWatchGen = 0

local function AnchorKeybindRow()
    if not keybindBtn then return end
    keybindBtn:ClearAllPoints()
    local up = enhCard or appearanceCard or tipCard
    if up then
        keybindBtn:SetPoint("TOPLEFT", up, "BOTTOMLEFT", 0, -8)
        keybindBtn:SetPoint("TOPRIGHT", up, "BOTTOMRIGHT", 0, -8)
    else
        keybindBtn:SetPoint("TOPLEFT", settingsPop, "TOPLEFT", 6, -38)
        keybindBtn:SetPoint("TOPRIGHT", settingsPop, "TOPRIGHT", -6, -38)
    end
end

local function JumpKeybinds()
    local cat = BINDING_HEADER_DUNGEONSFOREVER
    if not (cat and Settings and Settings.KEYBINDINGS_CATEGORY_ID and Settings.OpenToCategory) then
        if type(InCombatLockdown) == "function" and InCombatLockdown() then return end
        if KeyBindingFrame_LoadUI then KeyBindingFrame_LoadUI() end
        if KeyBindingFrame then ShowUIPanel(KeyBindingFrame) end
        return
    end
    local wasShown = f:IsShown()
    if wasShown then f:Hide() end
    local ok = pcall(Settings.OpenToCategory, Settings.KEYBINDINGS_CATEGORY_ID, cat)
    if not ok then
        if wasShown then f:Show() end
        return
    end
    local sb = SettingsPanel and SettingsPanel.Container and SettingsPanel.Container.SettingsList
        and SettingsPanel.Container.SettingsList.ScrollBox
    if sb then
        C_Timer.After(0, function()
            local _, frames = sb:EnumerateFrames()
            for _, fr in pairs(frames) do
                if fr.Button and fr.Button.Text and fr.Button.Text:GetText() == cat then
                    if fr.Controls and fr.Controls[1] and fr.Controls[1].IsShown and not fr.Controls[1]:IsShown() then
                        fr.Button:Click()
                        C_Timer.After(0, function() sb:ScrollIncrease(3) end)
                    end
                    break
                end
            end
        end)
    end
    local win = SettingsPanel or KeyBindingFrame
    if wasShown and win and win:IsShown() and C_Timer and C_Timer.After then
        keybindWatchGen = (keybindWatchGen or 0) + 1
        local gen = keybindWatchGen
        keybindReopen = true
        local elapsed = 0
        local function pollClose()
            if gen ~= keybindWatchGen or not keybindReopen then return end
            local ok, shown = pcall(win.IsShown, win)
            if not ok or shown ~= true then
                keybindReopen = false
                if f then ns.Open() end
                return
            end
            elapsed = elapsed + 0.2
            if elapsed >= 30 then
                keybindReopen = false
                return
            end
            C_Timer.After(0.2, pollClose)
        end
        C_Timer.After(0.2, pollClose)
    elseif wasShown then
        keybindReopen = false
        f:Show()
    end
end

ns.OpenKeybindSettings = JumpKeybinds

BuildKeybindRow = function()
    if keybindBtn then
        AnchorKeybindRow()
        return
    end
    local bt = ns.CreateButton(settingsPop)
    bt:SetHeight(24)
    bt.__huiKeepTextColor = true
    local fs = bt:GetFontString()
    if fs then
        fs:ClearAllPoints()
        fs:SetPoint("LEFT", bt, "LEFT", 10, 0)
        fs:SetPoint("RIGHT", bt, "RIGHT", -10, 0)
        fs:SetJustifyH("LEFT")
        fs:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TIP_TXT[1], C_TIP_TXT[2], C_TIP_TXT[3]))
        fs:SetText(L["开关插件快捷键设置"])
    end
    bt:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(L["开关插件快捷键设置"], 1, 1, 1, true)
        _G.DF_NS.VisualComp.AddLine(GameTooltip, L["打开按键设置并定位到本插件的绑定行，为主界面开关设置快捷键。"], 0.78, 0.80, 0.84, true)
        GameTooltip:Show()
    end)
    bt:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    bt:SetScript("OnClick", function()
        ns.PlaySound(1)
        JumpKeybinds()
    end)
    keybindBtn = bt
    AnchorKeybindRow()
end

local function AnchorTipCard(card)
    local qbCard = ns.QuickBar and ns.QuickBar.cardBg
    card:ClearAllPoints()
    if qbCard then
        card:SetPoint("TOPLEFT", qbCard, "BOTTOMLEFT", 0, -10)
        card:SetPoint("TOPRIGHT", qbCard, "BOTTOMRIGHT", 0, -10)
    else
        card:SetPoint("BOTTOMLEFT", settingsPop, "BOTTOMLEFT", 6, 12)
        card:SetPoint("BOTTOMRIGHT", settingsPop, "BOTTOMRIGHT", -6, 12)
    end
end

function BuildTipCard()
    if tipCard then
        AnchorTipCard(tipCard)
        return
    end
    if not ns.TipLines then return end
    local card = CreateFrame("Frame", nil, settingsPop, "BackdropTemplate")
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        local base, border = ns.hui.BuildRoundedBG(card, 8, ns.hui.layer.L2, "both", true, 1)
        if skin then skin.Card(card, base, border, nil, true) end
    else
        card:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        card:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0x16 / 255, 0x1A / 255, 0x22 / 255, 1))
        card:SetBackdropBorderColor(1, 1, 1, 0.1)
    end
    AnchorTipCard(card)
    card:SetHeight(TIP_CARD_H)

    local hd = card:CreateFontString(nil, "OVERLAY")
    hd:SetFont(ns.FONT, 16, "")
    hd:SetPoint("TOPLEFT", card, "TOPLEFT", 8, -10)
    hd:SetText(L["提示框内容"])
    hd:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TIP_DIM[1], C_TIP_DIM[2], C_TIP_DIM[3]))

    local dd
    local gsw = CreateFrame("CheckButton", nil, card)
    gsw:SetSize(36, 20)
    gsw:EnableMouse(true)
    if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(gsw) end
    gsw:SetPoint("TOPLEFT", card, "TOPLEFT", SET_COL2_X, -8)
    gsw:SetChecked(ns.TipCfg().global and true or false)
    gsw:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(L["游戏内物品提示框"], 1, 1, 1, true)
        GameTooltip:Show()
    end)
    gsw:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    local function SyncTipState()
        local on = ns.TipCfg().global and true or false
        gsw:SetChecked(on)
        if dd then dd:SetAlpha(on and 1 or 0.45) end
    end
    pcall(function() gsw:HookScript("OnShow", SyncTipState) end)
    gsw:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        local c = ns.TipCfg()
        c.global = not (c.global and true)
        SyncTipState()
        if ns.TipLines.RefreshPreview then ns.TipLines.RefreshPreview() end
        if ns.BagArrow and ns.BagArrow.Refresh then pcall(ns.BagArrow.Refresh) end
    end)

    local TIP_ITEMS = {
        { key = "src",      label = L["掉落来源"] },
        { key = "bis",      label = L["BIS 推荐"] },
        { key = "bisAllClass", label = L["显示全职业"], sub = true },
        { key = "bisScore", label = L["装备评分"] },
        { key = "bisScoreCurSpec", label = L["仅显示当前专精评分"] },
        { key = "bisScoreUsable", label = L["只显示可穿装备的评分"] },
        { key = "wish",     label = L["心愿标记"] },
        { key = "quest",    label = L["任务来源"] },
        { key = "ilvl",     label = L["物品等级"] },
        { key = "need",     label = L["材料用处"] },
        { key = "price",    label = L["板条箱"] .. " · " .. L["工匠文书"] .. " " .. L["价格"] },
        { key = "matPrice", label = L["配方"] .. " · " .. L["材料"] .. " " .. L["价格"] },
        { key = "prodPrice", label = L["产物"] .. " · " .. L["材料"] .. " " .. L["价格"], sub = true },
        { key = "vendorRec", label = L["推荐直接卖商人"] },
        { key = "disenchant", label = L["分解预测"] },
    }

    local TIP_PROD_ITEMS = {
        { key = "prodOwnOnly", label = L["只显示已学专业"] },
    }

    dd = ns.CreateButton(card)
    dd:SetHeight(24)
    dd:SetPoint("TOPLEFT", card, "TOPLEFT", 8, -34)
    dd:SetPoint("TOPRIGHT", card, "TOPRIGHT", -8, -34)
    dd.__huiKeepTextColor = true
    local ddfs = dd:GetFontString()
    if ddfs then
        ddfs:ClearAllPoints()
        ddfs:SetPoint("LEFT", dd, "LEFT", 10, 0)
        ddfs:SetPoint("RIGHT", dd, "RIGHT", -24, 0)
        ddfs:SetJustifyH("LEFT")
        ddfs:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TIP_TXT[1], C_TIP_TXT[2], C_TIP_TXT[3]))
        ddfs:SetText(L["鼠标提示框筛选"])
    end
    local ddar = dd:CreateFontString(nil, "OVERLAY")
    ddar:SetFont(ns.FONT, 12, "")
    ddar:SetPoint("RIGHT", dd, "RIGHT", -8, 0)
    ddar:SetText("\226\150\188")
    SyncTipState()

    local TipMenuItems, TipProdItems

    TipProdItems = function()
        local cfg = ns.TipCfg()
        local items = {}
        for _, it in ipairs(TIP_PROD_ITEMS) do
            items[#items + 1] = {
                text = it.label,
                checked = cfg[it.key] and true or false,
                func = function()
                    ns.PlaySound(1)
                    local c = ns.TipCfg()
                    c[it.key] = not (c[it.key] and true)
                    if ns.TipLines.RefreshPreview then ns.TipLines.RefreshPreview() end
                    ns.hui.ShowSubMenu(TipProdItems(), { owner = dd })
                end,
            }
        end
        items[#items + 1] = {
            text = L["返回"],
            func = function()
                ns.PlaySound(1)
                ns.hui.HideSubMenu()
            end,
        }
        return items
    end

    TipMenuItems = function()
        local cfg = ns.TipCfg()
        local items = {}
        for _, it in ipairs(TIP_ITEMS) do
            items[#items + 1] = {
                text = it.label,
                checked = cfg[it.key] and true or false,
                sub = it.sub and function()
                    ns.PlaySound(1)
                    ns.hui.ShowSubMenu(TipProdItems(), { owner = dd })
                end or nil,
                func = function()
                    ns.PlaySound(1)
                    local c = ns.TipCfg()
                    c[it.key] = not (c[it.key] and true)
                    if ns.TipLines.RefreshPreview then ns.TipLines.RefreshPreview() end
                    if it.key == "vendorRec" and ns.BagArrow and ns.BagArrow.Refresh then pcall(ns.BagArrow.Refresh) end
                    ns.hui.ShowMenu(TipMenuItems(), { owner = dd, anchor = dd })
                end,
            }
        end
        return items
    end

    dd:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        if not (ns.hui and ns.hui.ShowMenu) then return end
        ns.hui.ShowMenu(TipMenuItems(), { owner = self, anchor = self })
    end)

    local bt = CreateFrame("Button", nil, card, "BackdropTemplate")
    bt:SetSize(44, 24)
    bt:EnableMouse(true)
    bt:SetPoint("TOPLEFT", card, "TOPLEFT", SET_COL3_X, -6)
    local pfs = bt:CreateFontString(nil, "OVERLAY")
    pfs:SetFont(ns.FONT, 13, "")
    pfs:SetPoint("CENTER")
    pfs:SetText(L["预览"])
    pfs:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TIP_TXT[1], C_TIP_TXT[2], C_TIP_TXT[3]))
    bt:SetFontString(pfs)
    bt.lab = pfs
    bt.__huiKeepTextColor = true
    if ns.hui and ns.hui.SkinButton then ns.hui.SkinButton(bt) end
    pfs:SetFont(ns.FONT, 13, "")
    pfs:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TIP_TXT[1], C_TIP_TXT[2], C_TIP_TXT[3]))
    bt:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(tipPreviewOn and L["关闭提示框预览"] or L["打开提示框预览"], 1, 1, 1, true)
        GameTooltip:Show()
    end)
    bt:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
    end)
    bt:SetScript("OnClick", function()
        ns.PlaySound(1)
        tipPreviewOn = not tipPreviewOn
        PaintTipPreview(tipPreviewOn)
        if tipPreviewOn then
            if not (ns.TipLines.ShowPreview and ns.TipLines.ShowPreview(card)) then
                tipPreviewOn = false
                PaintTipPreview(false)
            end
        elseif ns.TipLines.HidePreview then
            ns.TipLines.HidePreview()
        end
    end)

    tipPreviewBt = bt
    tipCard = card
    settingsPop:HookScript("OnHide", function()
        tipPreviewOn = false
        PaintTipPreview(false)
        if ns.hui and ns.hui.HideDFMenu then ns.hui.HideDFMenu() end
        if ns.TipLines.HidePreview then ns.TipLines.HidePreview() end
    end)
end
ns.BuildTipCard = BuildTipCard

function ns.OpenTipSettings()
    if not f:IsShown() then ns.Open() else f:Raise() end
    if not settingsPop then return end
    if about then about:Hide() end
    SyncAboutGlyph()
    if ns.LootFilterUI and ns.LootFilterUI.CloseConfig then ns.LootFilterUI:CloseConfig() end
    if ns.CloseExploreMapSettings then ns.CloseExploreMapSettings() end
    if ns.CloseQuestPinSettings then ns.CloseQuestPinSettings() end
    if ns.QuickBar then ns.QuickBar:SyncSettings() end
    BuildTipCard()
    BuildAppearanceCard()
    BuildEnhCard()
    settingsPop:Show()
    SyncSettingsGlyph()
    if tipCard and ns.TipLines and ns.TipLines.ShowPreview then
        tipPreviewOn = true
        PaintTipPreview(true)
        if not ns.TipLines.ShowPreview(tipCard) then
            tipPreviewOn = false
            PaintTipPreview(false)
        end
    end
end

function ns.LayoutSettingsStack()
    if tipCard then
        AnchorTipCard(tipCard)
    end
    if appearanceCard then
        appearanceCard:ClearAllPoints()
        if tipCard then
            appearanceCard:SetPoint("TOPLEFT", tipCard, "BOTTOMLEFT", 0, -10)
            appearanceCard:SetPoint("TOPRIGHT", tipCard, "BOTTOMRIGHT", 0, -10)
        else
            appearanceCard:SetPoint("TOPLEFT", settingsPop, "TOPLEFT", 6, -38)
            appearanceCard:SetPoint("TOPRIGHT", settingsPop, "TOPRIGHT", -6, -38)
        end
    end
    AnchorEnhCard()
end

local SCALE_MIN, SCALE_MAX, SCALE_STEP = 60, 140, 5

local scaleTimer
local scaleReady = false
local scaleValue = 100
local scaleGroup
local scaleText

local function ApplyScale()
    local raw = scaleValue / 100
    local factor = raw
    local ok, pw, ph = pcall(GetPhysicalScreenSize)
    if ok and pw and ph and pw > 0 and ph > 0 then
        local es = 1
        if UIParent and UIParent.GetEffectiveScale then es = UIParent:GetEffectiveScale() or 1 end
        local availW = pw / es
        local availH = ph / es
        if availW > 0 and availH > 0 then
            local fit = math.min(raw, availW / W, availH / H)
            if fit > 0 then factor = fit end
        end
    end
    f:SetScale(factor)
    ns.DB().ui.scale = scaleValue
end

local function ScheduleScale()
    if scaleTimer and scaleTimer.Cancel then scaleTimer:Cancel() end
    if C_Timer and C_Timer.After then
        scaleTimer = C_Timer.After(0.5, function()
            scaleTimer = nil
            ApplyScale()
        end)
    else
        ApplyScale()
    end
end

local function SetScaleValue(v)
    v = math.floor(math.max(SCALE_MIN, math.min(SCALE_MAX, v)) + 0.5)
    if v == scaleValue then return end
    scaleValue = v
    scaleText.text:SetText(v .. "%")
    if scaleReady then ScheduleScale() end
end

local function ScaleTooltip(self, title)
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    GameTooltip:ClearLines()
    GameTooltip:AddLine(title, 1, 1, 1, true)
    _G.DF_NS.VisualComp.AddLine(GameTooltip, L["范围 60%–140%，停手 0.5 秒生效"], 0.7, 0.75, 0.8, true)
    GameTooltip:Show()
end

local C_PILL_ED = {0x55 / 255, 0x58 / 255, 0x5e / 255}
local C_GLYPH   = {0.67, 0.70, 0.73}
local C_NUM     = {0.91, 0.93, 0.94}
local PILL_H    = 24

scaleGroup = CreateFrame("Frame", nil, settingsPop, "BackdropTemplate")
scaleGroup:SetFrameLevel(520)
scaleGroup:SetSize(96, PILL_H)
scaleGroup:SetPoint("TOPRIGHT", settingsPop, "TOPRIGHT", -12, -11)
scaleGroup:SetBackdrop({ bgFile = "Interface/ChatFrame/ChatFrameBackground" })
do
    local c = ns.hui.layer.L2
    scaleGroup:SetBackdropColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3], 1))
    _G.DF_NS.VisualComp.OnRefresh(function()
        local cc = ns.hui.layer.L2
        scaleGroup:SetBackdropColor(_G.DF_NS.VisualComp.RGB(cc[1], cc[2], cc[3], 1))
    end)
end
do
    local border = CreateFrame("Frame", nil, scaleGroup)
    border:SetAllPoints()
    ns.hui.BuildRoundBorder(border, 12, C_PILL_ED)
end

local function MakeGlyphButton(width, label, anchor)
    local bt = CreateFrame("Button", nil, scaleGroup, "BackdropTemplate")
    bt:SetFrameLevel(521)
    bt:SetSize(width, PILL_H)
    local off = (anchor == "TOPLEFT") and 2 or -2
    bt:SetPoint(anchor, scaleGroup, anchor, off, 0)
    if ns.hui and ns.hui.BuildCapsule then
        bt.__hov = ns.hui.BuildCapsule(bt, 8, ns.hui.layer.L4, 1, 2)
        for _, hv in ipairs(bt.__hov) do hv:Hide() end
    end
    local t = bt:CreateFontString(nil, "OVERLAY")
    bt:SetFontString(t)
    t:SetFont(ns.FONT, 28, "")
    t:SetText(label)
    t:SetPoint("CENTER")
    t:SetTextColor(_G.DF_NS.VisualComp.RGB(C_GLYPH[1], C_GLYPH[2], C_GLYPH[3]))
    bt.__huiKeepTextColor = true
    if ns.hui and ns.hui.SkinButton then ns.hui.SkinButton(bt, { noFrame = true }) end
    t:SetFont(ns.FONT, 28, "")
    t:ClearAllPoints()
    t:SetPoint("CENTER", 0, 1)
    t:SetTextColor(_G.DF_NS.VisualComp.RGB(C_GLYPH[1], C_GLYPH[2], C_GLYPH[3]))
    return bt
end

local minusBtn = MakeGlyphButton(24, "-", "TOPLEFT")
local plusBtn  = MakeGlyphButton(24, "+", "TOPRIGHT")
scaleText = CreateFrame("Button", nil, scaleGroup, "BackdropTemplate")
scaleText:SetFrameLevel(521)
scaleText:SetSize(44, PILL_H)
scaleText:SetPoint("TOPLEFT", minusBtn, "TOPRIGHT")
if ns.hui and ns.hui.SkinButton then ns.hui.SkinButton(scaleText, { noFrame = true }) end
if ns.hui and ns.hui.BuildCapsule then
    scaleText.__hov = ns.hui.BuildCapsule(scaleText, 8, ns.hui.layer.L4, 1, 2)
    for _, hv in ipairs(scaleText.__hov) do hv:Hide() end
end
do
    local t = scaleText:CreateFontString(nil, "OVERLAY")
    t:SetFont(ns.FONT, 14, "")
    t:SetText("100%")
    t:SetPoint("CENTER")
    t:SetTextColor(_G.DF_NS.VisualComp.RGB(C_NUM[1], C_NUM[2], C_NUM[3]))
    scaleText.text = t
    _G.DF_NS.VisualComp.OnRefresh(function()
        t:SetTextColor(_G.DF_NS.VisualComp.RGB(C_NUM[1], C_NUM[2], C_NUM[3]))
    end)
end

local STRATA_DEF = "HIGH"
local STRATA_ORDER = { "LOW", "MEDIUM", "HIGH", "DIALOG" }
local STRATA_LABEL = {
    LOW = L["低层"],
    MEDIUM = L["中层"],
    HIGH = L["高层"],
    DIALOG = L["对话框层"],
}

local function StrataCfg()
    local db = ns.DB and ns.DB()
    if not db then return STRATA_DEF end
    local ui = db.ui
    if type(ui) ~= "table" then
        ui = {}
        db.ui = ui
    end
    local v = ui.strata
    for i = 1, #STRATA_ORDER do
        if STRATA_ORDER[i] == v then return v end
    end
    ui.strata = STRATA_DEF
    return STRATA_DEF
end

local function ApplyStrata(v)
    local t = StrataCfg()
    for i = 1, #STRATA_ORDER do
        if STRATA_ORDER[i] == v then t = v end
    end
    f:SetFrameStrata(t)
    local db = ns.DB and ns.DB()
    if db then
        if type(db.ui) ~= "table" then db.ui = {} end
        db.ui.strata = t
    end
end

local strataBtn
do
    local probe = settingsPop:CreateFontString(nil, "OVERLAY")
    probe:SetFont(ns.FONT, 14, "")
    probe:SetText(L["层级"])
    local bw = probe:GetStringWidth()
    if type(bw) ~= "number" or bw <= 0 then bw = 28 end
    bw = math.ceil(bw) + 18
    probe:SetText("")
    probe:Hide()

    strataBtn = ns.CreateButton(settingsPop)
    strataBtn:SetFrameLevel(520)
    strataBtn:SetSize(bw, PILL_H)
    strataBtn:SetPoint("TOPRIGHT", scaleGroup, "TOPLEFT", -8, 0)
    strataBtn:SetText(L["层级"])
    strataBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(L["主界面层级"], 1, 1, 1, true)
        _G.DF_NS.VisualComp.AddLine(GameTooltip, STRATA_LABEL[StrataCfg()] or "", 0.7, 0.75, 0.8, true)
        GameTooltip:Show()
    end)
    strataBtn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    strataBtn:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        if not (ns.hui and ns.hui.ShowMenu) then return end
        local cur = StrataCfg()
        local items = {}
        for i = 1, #STRATA_ORDER do
            local k = STRATA_ORDER[i]
            items[#items + 1] = {
                text = STRATA_LABEL[k],
                checked = (k == cur),
                func = function() ApplyStrata(k) end,
            }
        end
        ns.hui.ShowMenu(items, { owner = self, anchor = self })
    end)

    local needW = 16 + ((settingsTitle and settingsTitle:GetStringWidth()) or 32) + 8 + bw + 8 + 96 + 12
    if needW > 220 then settingsPop:SetWidth(math.ceil(needW)) end
end

local function HoverShow(bt)
    if bt.__hov then
        for _, hv in ipairs(bt.__hov) do hv:Show() end
    end
end
local function HoverHide(bt)
    if bt.__hov then
        for _, hv in ipairs(bt.__hov) do hv:Hide() end
    end
end

local function HoverOn(glyph)
    if glyph then glyph:SetTextColor(_G.DF_NS.VisualComp.RGB(ns.hui.ACCENT[1], ns.hui.ACCENT[2], ns.hui.ACCENT[3])) end
end
local function HoverOff(glyph)
    if glyph then glyph:SetTextColor(_G.DF_NS.VisualComp.RGB(C_GLYPH[1], C_GLYPH[2], C_GLYPH[3])) end
end

local function StopRepeat(bt)
    bt.__holding = nil
    if bt.__delay then bt.__delay:Cancel() bt.__delay = nil end
    if bt.__ticker then bt.__ticker:Cancel() bt.__ticker = nil end
end

local function StartRepeat(bt, dir)
    if not (C_Timer and C_Timer.After and C_Timer.NewTicker) then return end
    StopRepeat(bt)
    bt.__holding = true
    bt.__delay = C_Timer.After(0.4, function()
        bt.__delay = nil
        if not bt.__holding then return end
        bt.__ticker = C_Timer.NewTicker(0.12, function()
            if not bt.__holding or not bt:IsMouseOver() then
                StopRepeat(bt)
                return
            end
            SetScaleValue(scaleValue + dir * SCALE_STEP)
        end)
    end)
end

plusBtn:SetScript("OnMouseDown", function()
    SetScaleValue(scaleValue + SCALE_STEP)
    StartRepeat(plusBtn, 1)
end)
plusBtn:SetScript("OnMouseUp", function() StopRepeat(plusBtn) end)
minusBtn:SetScript("OnMouseDown", function()
    SetScaleValue(scaleValue - SCALE_STEP)
    StartRepeat(minusBtn, -1)
end)
minusBtn:SetScript("OnMouseUp", function() StopRepeat(minusBtn) end)

plusBtn:SetScript("OnEnter", function(self) HoverShow(self) HoverOn(self:GetFontString()) ScaleTooltip(self, L["放大界面"]) end)
plusBtn:SetScript("OnLeave", function(self) HoverHide(self) HoverOff(self:GetFontString()) GameTooltip:Hide() end)
minusBtn:SetScript("OnEnter", function(self) HoverShow(self) HoverOn(self:GetFontString()) ScaleTooltip(self, L["缩小界面"]) end)
minusBtn:SetScript("OnLeave", function(self) HoverHide(self) HoverOff(self:GetFontString()) GameTooltip:Hide() end)

scaleText:SetScript("OnEnter", function(self)
    HoverShow(self)
    HoverOn()
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    GameTooltip:ClearLines()
    GameTooltip:AddLine(L["界面大小"], 1, 1, 1, true)
    _G.DF_NS.VisualComp.AddLine(GameTooltip, L["点击复位 100%"], 0.7, 0.75, 0.8, true)
    GameTooltip:Show()
end)
scaleText:SetScript("OnLeave", function(self) HoverHide(self) HoverOff() GameTooltip:Hide() end)
scaleText:SetScript("OnClick", function()
    ns.PlaySound(1)
    SetScaleValue(100)
end)

f:HookScript("OnShow", function()
    about:Hide()
    SyncAboutGlyph()
    if settingsPop then settingsPop:Hide() end
    SyncSettingsGlyph()
    if ns.LootFilterUI then ns.LootFilterUI:CloseConfig() end
    if ns.QuickBar then ns.QuickBar:OnMainShow() end
end)

local function SavePosition()
    local db = ns.DB().ui
    local point, _, relPoint, x, y = f:GetPoint(1)
    db.window = { point = point, relPoint = relPoint, x = x, y = y }
end

f:SetScript("OnDragStart", function(self) self:StartMoving() end)
f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    SavePosition()
end)

ns.Init(function()
    local pos = ns.DB().ui.window
    if pos and pos.point then
        f:ClearAllPoints()
        f:SetPoint(pos.point, UIParent, pos.relPoint or pos.point, pos.x or 0, pos.y or 0)
    end
    local sc = ns.DB().ui.scale
    if sc then
        sc = math.max(60, math.min(140, sc))
        f:SetScale(sc / 100)
        scaleValue = sc
        scaleText.text:SetText(sc .. "%")
    end
    scaleReady = true
    ApplyStrata(StrataCfg())
end)

local reveal = { on = false, q = nil, total = 0, done = 0 }
local revealBar, revealFill, revealText

local function RevealNow()
    local fn = debugprofilestop
    if type(fn) == "function" then
        local ok, v = pcall(fn)
        if ok and type(v) == "number" then return v end
    end
    fn = GetTime
    if type(fn) == "function" then
        local ok, v = pcall(fn)
        if ok and type(v) == "number" then return v * 1000 end
    end
    return 0
end

local function RevealUI()
    if revealBar then return end
    revealBar = CreateFrame("Frame", nil, f)
    revealBar:SetFrameLevel(f:GetFrameLevel() + 80)
    revealBar:SetPoint("TOPLEFT", f, "TOPLEFT", 8, 0)
    revealBar:SetPoint("TOPRIGHT", f, "TOPRIGHT", -8, 0)
    revealBar:SetHeight(3)
    local bg = revealBar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    if ns.hui and ns.hui.layer then
        local c = ns.hui.layer.L1
        bg:SetColorTexture(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3], 0.9))
    else
        bg:SetColorTexture(0, 0, 0, 0.45)
    end
    revealFill = revealBar:CreateTexture(nil, "OVERLAY")
    revealFill:SetPoint("TOPLEFT", revealBar, "TOPLEFT", 0, 0)
    revealFill:SetPoint("BOTTOMLEFT", revealBar, "BOTTOMLEFT", 0, 0)
    revealFill:SetWidth(1)
    revealFill:SetColorTexture(_G.DF_NS.VisualComp.RGB(1, 0.82, 0, 1))
    revealText = revealBar:CreateFontString(nil, "OVERLAY")
    revealText:SetFont(ns.FONT, 11, "")
    revealText:SetPoint("TOP", f, "TOP", 0, -9)
    revealText:SetTextColor(_G.DF_NS.VisualComp.RGB(0.7, 0.76, 0.84))
    if skin then
        local function placeProgress(native)
            revealText:ClearAllPoints()
            if native then
                revealText:SetPoint("LEFT", subtitle, "RIGHT", 14, 0)
            else
                revealText:SetPoint("TOP", f, "TOP", 0, -9)
            end
            revealBar:SetPoint("TOPLEFT", f, "TOPLEFT", 8, native and -20 or 0)
            revealBar:SetPoint("TOPRIGHT", f, "TOPRIGHT", -8, native and -20 or 0)
            revealBar:SetHeight(native and 2 or 3)
        end
        skin.OnChange(placeProgress)
        if skin.IsActive() then placeProgress(true) end
    end
    revealBar:Hide()
end

local REVEAL_MAX = 120

local function RevealCollect(root)
    local order, queue = {}, { root }
    local i = 1
    while i <= #queue and #order < REVEAL_MAX do
        local fr = queue[i]
        i = i + 1
        if fr.GetChildren then
            local kids = { fr:GetChildren() }
            for _, c in ipairs(kids) do
                if #order >= REVEAL_MAX then break end
                if c.IsShown and c:IsShown() then
                    order[#order + 1] = c
                    queue[#queue + 1] = c
                end
            end
        end
    end
    return order
end

local function RevealPaint()
    if not revealBar then return end
    local pct = 0
    if reveal.total > 0 then pct = math.floor(reveal.done / reveal.total * 100 + 0.5) end
    if pct < 0 then pct = 0 elseif pct > 100 then pct = 100 end
    revealFill:SetWidth(math.max(1, math.floor((W - 16) * pct / 100)))
    revealText:SetText(L["正在载入…"] .. " " .. pct .. "%")
end

local function RevealFinishAll()
    local ghost = DungeonsForeverDB and DungeonsForeverDB.dfGhost
    reveal.on = false
    local q = reveal.q
    local i = reveal.i or 1
    if q and not ghost then
        for k = i, #q do
            local cfr = q[k]
            if cfr and cfr.Show then pcall(cfr.Show, cfr) end
        end
    end
    reveal.q = nil
    reveal.i = 1
    reveal.deadline = nil
    reveal.stallT = nil
    if DungeonsForeverDB then
        local ms = math.floor(RevealNow() - (reveal.t0 or RevealNow()))
        local tail = reveal.bg and " bg" or ""
        DungeonsForeverDB.dfRevealLog = string.format("%d/%d %dms%s", reveal.total or 0, reveal.done or 0, ms, tail)
    end
    reveal.t0 = nil
    reveal.bg = nil
    if reveal.heavy and DungeonsForeverDB then
        DungeonsForeverDB.dfRevealHeavy = table.concat(reveal.heavy, " ")
        reveal.heavy = nil
    end
    if revealBar then revealBar:Hide() end
end

local revealedOnce = false

local function RevealStart()
    if revealedOnce then return end
    local db = ns.DB and ns.DB().ui
    if db and db.reveal == false then return end
    RevealUI()
    if reveal.on then RevealFinishAll() end
    local order = RevealCollect(f)
    if #order < 20 then
        if DungeonsForeverDB then DungeonsForeverDB.dfRevealLog = "skip " .. tostring(#order) end
        return
    end
    local t0 = RevealNow()
    revealedOnce = true
    reveal.on = true
    reveal.q = order
    reveal.i = 1
    reveal.total = #order
    reveal.done = 0
    reveal.lastDone = 0
    reveal.t0 = t0
    reveal.deadline = t0 + 6000
    reveal.stallT = t0
    reveal.heavy = nil
    reveal.bg = nil
    for i = 1, #order do
        local cfr = order[i]
        if cfr and cfr.Hide then pcall(cfr.Hide, cfr) end
    end
    revealBar:Show()
    RevealPaint()
end

f:HookScript("OnUpdate", function()
    if not reveal.on then return end
    local now = RevealNow()
    local q = reveal.q
    local i = reveal.i or 1
    if not q or i > #q then
        RevealFinishAll()
        return
    end
    local over = now - (reveal.deadline or now)
    local budget = 2
    if reveal.bg then
        budget = 32
    elseif over > 6000 then
        budget = 32
    elseif over > 0 then
        budget = 8
    end
    local t0 = now
    local startI = i
    while i <= #q do
        local cfr = q[i]
        i = i + 1
        local c0 = RevealNow()
        if cfr and cfr.Show then pcall(cfr.Show, cfr) end
        local c1 = RevealNow()
        local cost = c1 - c0
        if cost > 30 then
            local nm = "?"
            if cfr and cfr.GetName then
                local gn = cfr:GetName()
                if type(gn) == "string" and gn ~= "" then nm = gn end
            end
            reveal.heavy = reveal.heavy or {}
            local h = reveal.heavy
            h[#h + 1] = string.format("%d%%:%s:%.0f", math.floor(reveal.done / math.max(1, reveal.total) * 100 + 0.5), nm, cost)
        end
        reveal.done = reveal.done + 1
        if c1 - t0 >= budget then break end
        if (i - startI) >= 64 then break end
    end
    reveal.i = i
    if not reveal.bg then RevealPaint() end
    if i > #q then
        RevealFinishAll()
        return
    end
    if reveal.done ~= reveal.lastDone then
        reveal.lastDone = reveal.done
        reveal.stallT = now
    elseif now - (reveal.stallT or now) > 4000 then
        reveal.bg = now
    end
end)

f:HookScript("OnHide", function()
    if not reveal.on then return end
    reveal.bg = RevealNow()
    if revealBar then revealBar:Hide() end
end)

function ns.Open()
    if not f:IsShown() then
        f:Show()
        if ns.RestoreSkinPromoPreview then ns.RestoreSkinPromoPreview() end
        if reveal.on and reveal.bg then
            reveal.bg = nil
            if revealBar then revealBar:Show() end
        end
        RevealStart()
    end
    if ns.CheckSkinPromo then ns.CheckSkinPromo() end
    f:Raise()
end

function ns.Toggle()
    if f:IsShown() then f:Hide() else ns.Open() end
end

ns.OpenDungeon = ns.Open

ns.Init(function()
    local LDB = LibStub("LibDataBroker-1.1", true)
    local LibDBIcon = LibStub("LibDBIcon-1.0", true)
    if not (LDB and LibDBIcon) then return end

    local db = ns.DB().ui
    if not db.minimap then db.minimap = { hide = false, minimapPos = 315 } end
    if db.minimap.minimapPos == nil then db.minimap.minimapPos = 315 end

    local launcher = LDB:NewDataObject("DungeonsForever", {
        type = "launcher",
        icon = "Interface\\AddOns\\DungeonsForever\\Media\\Brand\\DungeonsForever.blp",
        OnClick = function(_, button)
            if button == "LeftButton" then ns.Toggle() end
        end,
        OnTooltipShow = function(tt)
            tt:AddLine((_G.DF_NS.VisualComp.Code("46bf72")) .. L["无限副本手册"] .. "|r")
            tt:AddLine(L["左键：打开 / 关闭界面"], 1, 1, 1)
        end,
    })
    LibDBIcon:Register("DungeonsForever", launcher, db.minimap)
end)

SLASH_DUNGEONSFOREVER1 = "/df"
SLASH_DUNGEONSFOREVER2 = L["/副本手册"]
SLASH_DUNGEONSFOREVER3 = "/fbsc"

BINDING_HEADER_DUNGEONSFOREVER = L["无限副本手册"]
BINDING_NAME_DUNGEONSFOREVER_TOGGLE = L["显示/隐藏主界面"]
DUNGEONSFOREVER_TOGGLE = function() ns.Toggle() end

SLASH_DUNGEONSFOREVERLANG1 = "/dfcn"
SLASH_DUNGEONSFOREVERLANG2 = L["/df中文"]
SlashCmdList["DUNGEONSFOREVERLANG"] = function()
    if type(DF_REAL_LOCALE) ~= "function" then return end
    local tag = (_G.DF_NS.VisualComp.Code("46bf72") .. "[") .. L["无限副本手册"] .. "]|r "
    if DF_REAL_LOCALE() == "zhCN" then
        print(tag .. L["当前客户端已是简体中文，无需切换"])
        return
    end
    if not ns.AddonLoaded("DF_CNLocale") then
        print(tag .. L["语言开关插件未加载，请在插件列表中启用 DF_CNLocale 后重试"])
        return
    end
    local on = rawget(_G, "DF_CN_FORCE") ~= true
    DF_CN_FORCE = on
    if ns.ConfirmReload then
        ns.ConfirmReload(on and L["已切换为简体中文界面，重载界面后生效"]
            or L["已恢复跟随客户端语言，重载界面后生效"])
    end
end

ns.Init(function()
    local db = ns.DB()
    if type(db) ~= "table" or db.langCN ~= true then return end
    db.langCN = nil
    if type(DF_REAL_LOCALE) ~= "function" or DF_REAL_LOCALE() == "zhCN" then return end
    if not ns.AddonLoaded("DF_CNLocale") then return end
    if rawget(_G, "DF_CN_FORCE") == true then return end
    DF_CN_FORCE = true
    if ns.ConfirmReload then ns.ConfirmReload(L["已切换为简体中文界面，重载界面后生效"]) end
end)

local PAGE_ALIASES = {
    fb = "Dungeons",    ["副本"] = "Dungeons",
    tb = "Raids",       ["团本"] = "Raids", ["團本"] = "Raids",
    zy = "Professions", ["专业"] = "Professions", ["專業"] = "Professions",
    ts = "Explore",     ["探索"] = "Explore",
    hp = "Collections", ["藏品"] = "Collections", ["收藏"] = "Collections",
    wm = "Factions",    ["声望"] = "Factions", ["聲望"] = "Factions",
    bis = "Bis",        ["配装"] = "Bis", ["配裝"] = "Bis",
    zn = "Tier",        ["指南"] = "Tier",
}
local chipCalib
local chipCalibMain
local chipCalibChip
local chipCalibVal

local function ChipCalibLineH()
    return (ns.hui and ns.hui.ChipLineH and ns.hui.ChipLineH(14)) or 14
end

local function ChipCalibDy()
    local k = (ns.hui and ns.hui.ChipK and ns.hui.ChipK()) or 0
    return k * ChipCalibLineH()
end

local function ChipCalibRefresh()
    if chipCalibChip and chipCalibMain then
        chipCalibChip:ClearAllPoints()
        chipCalibChip:SetPoint("LEFT", chipCalibMain, "RIGHT", 6, ChipCalibDy())
        if ns.hui and ns.hui.PaintSolidChip then
            ns.hui.PaintSolidChip(chipCalibChip, L["可共享"], { 0.45, 0.86, 0.55 })
        end
    end
    if chipCalibVal then
        chipCalibVal:SetText(format(L["当前偏移 %+.2f"], ChipCalibDy()))
    end
end

local function ChipCalibStep(step)
    local k = (ns.hui and ns.hui.ChipK and ns.hui.ChipK()) or 0
    local lh = ChipCalibLineH()
    local dy = k * lh + step
    if ns.hui and ns.hui.SetChipK then ns.hui.SetChipK(dy / lh) end
    ChipCalibRefresh()
end

local function ChipCalibReset()
    if ns.hui and ns.hui.SetChipK then ns.hui.SetChipK(nil) end
    ChipCalibRefresh()
end

ns.ChipCalib = { step = ChipCalibStep, reset = ChipCalibReset, dy = ChipCalibDy, lineH = ChipCalibLineH }

function ns.OpenChipCalib()
    if not chipCalib then
        local p = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
        p:SetSize(420, 214)
        p:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
        p:SetFrameStrata("DIALOG")
        p:EnableMouse(true)
        p:SetMovable(true)
        p:RegisterForDrag("LeftButton")
        p:SetScript("OnDragStart", function(self) self:StartMoving() end)
        p:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
        if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
            ns.hui.SkinPopup(p, 8, nil, ns.hui.layer.L0)
            if ns.hui.SkinShadow then ns.hui.SkinShadow(p) end
        else
            p:SetBackdrop({
                bgFile = "Interface\\Buttons\\WHITE8x8",
                edgeFile = "Interface\\Buttons\\WHITE8x8",
                edgeSize = 1,
            })
            p:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0x0A / 255, 0x0C / 255, 0x10 / 255, 1))
            p:SetBackdropBorderColor(1, 1, 1, 0.12)
        end
        chipCalib = p
        pcall(p.SetFrameLevel, p, 200)

        local title = p:CreateFontString(nil, "OVERLAY")
        title:SetFont(ns.FONT, 16, "")
        title:SetText(L["卡片对齐校准"])
        title:SetPoint("TOPLEFT", p, "TOPLEFT", 16, -14)
        title:SetTextColor(_G.DF_NS.VisualComp.RGB(0.95, 0.96, 0.98))
        if skin then skin.Register(title, "title") end

        local desc = p:CreateFontString(nil, "OVERLAY")
        desc:SetFont(ns.FONT, 13, "")
        desc:SetText(L["对照下面这行，把卡片调到与文字上下齐平。"])
        desc:SetPoint("TOPLEFT", p, "TOPLEFT", 16, -40)
        desc:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TIP_DIM[1], C_TIP_DIM[2], C_TIP_DIM[3]))

        local host = CreateFrame("Frame", nil, p)
        host:SetSize(388, 34)
        host:SetPoint("TOPLEFT", p, "TOPLEFT", 16, -64)
        local main = host:CreateFontString(nil, "OVERLAY")
        main:SetFont(ns.FONT, 14, "")
        main:SetPoint("LEFT", host, "LEFT", 0, 0)
        main:SetText(L["寻找背包"])
        main:SetTextColor(_G.DF_NS.VisualComp.RGB(0.95, 0.96, 0.98))
        chipCalibMain = main
        if ns.hui and ns.hui.MakeSolidChip then
            chipCalibChip = ns.hui.MakeSolidChip(host, (host:GetFrameLevel() or 0) + 2,
                (ns.hui.ChipH and ns.hui.ChipH(14)) or 14)
        end

        local val = p:CreateFontString(nil, "OVERLAY")
        val:SetFont(ns.FONT, 13, "")
        val:SetPoint("TOPLEFT", p, "TOPLEFT", 16, -106)
        val:SetTextColor(_G.DF_NS.VisualComp.RGB(0.85, 0.93, 1.0))
        chipCalibVal = val

        local hint = p:CreateFontString(nil, "OVERLAY")
        hint:SetFont(ns.FONT, 12, "")
        hint:SetText(L["默认已对齐，一般不用动；只有换到字形差别很大的字体时才需微调。"])
        hint:SetPoint("TOPLEFT", p, "TOPLEFT", 16, -128)
        hint:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TIP_DIM[1], C_TIP_DIM[2], C_TIP_DIM[3]))

        local function mkBtn(text, x, y, wpx, fn)
            local bt = CreateFrame("Button", nil, p, "BackdropTemplate")
            bt:SetSize(wpx, 24)
            bt:SetPoint("BOTTOMLEFT", p, "BOTTOMLEFT", x, y)
            local bfs = bt:CreateFontString(nil, "OVERLAY")
            bfs:SetFont(ns.FONT, 13, "")
            bfs:SetPoint("CENTER")
            bfs:SetText(text)
            bt:SetFontString(bfs)
            bt.__huiKeepTextColor = true
            if ns.hui and ns.hui.SkinButton then ns.hui.SkinButton(bt) end
            bfs:SetFont(ns.FONT, 13, "")
            bfs:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TIP_TXT[1], C_TIP_TXT[2], C_TIP_TXT[3]))
            bt:SetScript("OnClick", function()
                if ns.PlaySound then ns.PlaySound(1) end
                fn()
            end)
            return bt
        end

        mkBtn(L["下移 0.5"], 16, 44, 88, function() ChipCalibStep(-0.5) end)
        mkBtn(L["下移 0.2"], 112, 44, 88, function() ChipCalibStep(-0.2) end)
        mkBtn(L["上移 0.2"], 208, 44, 88, function() ChipCalibStep(0.2) end)
        mkBtn(L["上移 0.5"], 304, 44, 88, function() ChipCalibStep(0.5) end)
        mkBtn(L["重置"], 16, 12, 88, function() ChipCalibReset() end)
        mkBtn(L["关闭"], 304, 12, 88, function() if chipCalib then chipCalib:Hide() end end)
    end
    ChipCalibRefresh()
    chipCalib:Show()
end

SlashCmdList["DUNGEONSFOREVER"] = function(msg)
    local cmd = strtrim(msg or "")
    if cmd == "" then
        ns.Toggle()
        return
    end
    if cmd == "对齐" or cmd == "對齊" or cmd == "卡片" or cmd:lower() == "chip" then
        ns.OpenChipCalib()
        return
    end
    if cmd == "rank" or cmd == "动作条" or cmd == "動作條" or cmd == "法術" then
        if ns.SpellRankUI then
            ns.SpellRankUI.Toggle()
        else
            print((_G.DF_NS.VisualComp.Code("46bf72") .. "[") .. L["无限副本手册"] .. "]|r " .. L["技能书模块未启用"])
        end
        return
    end
    if cmd == "rankcheck" then
        if ns.SpellRank and ns.SpellRank.ReportDiagnose then
            ns.SpellRank.ReportDiagnose()
        else
            print((_G.DF_NS.VisualComp.Code("46bf72") .. "[") .. L["无限副本手册"] .. "]|r " .. L["技能书模块未启用"])
        end
        return
    end
    if cmd == "rankdebug" then
        if ns.SpellRankUI and ns.SpellRankUI.Debug then
            ns.SpellRankUI.Debug()
        else
            print((_G.DF_NS.VisualComp.Code("46bf72") .. "[") .. L["无限副本手册"] .. "]|r " .. L["技能书模块未启用"])
        end
        return
    end
    if cmd == "hint" or cmd == "模拟" or cmd == "待办" or cmd == "模擬" or cmd == "待辦" or cmd:match("^hint%s") or cmd:match("^模拟%s") or cmd:match("^模擬%s") then
        if ns.ZoneHint and ns.ZoneHint.SimCommand then
            ns.ZoneHint.SimCommand(cmd:match("^%S+%s*(.*)$"))
        else
            print((_G.DF_NS.VisualComp.Code("46bf72") .. "[") .. L["无限副本手册"] .. "]|r " .. L["地图提醒模块未启用"])
        end
        return
    end
    local key = PAGE_ALIASES[cmd:lower()]
    if key then
        if not ns.IsForever and key ~= "Dungeons" and key ~= "Raids" then
            print((_G.DF_NS.VisualComp.Code("46bf72") .. "[") .. L["无限副本手册"] .. "]|r " .. L["该页面仅无限服可用，已为你打开副本页。"])
            key = "Dungeons"
        end
        ns.OpenPage(key)
        return
    end
    print((_G.DF_NS.VisualComp.Code("46bf72") .. "[") .. L["无限副本手册"] .. "]|r " .. L["用法：/df 或 /fbsc 打开或关闭界面。"])
    print(ns.TR("  /df fb|副本 · tb|团本 · zy|专业 · ts|探索 · hp|藏品 · wm|声望 · bis|配装 · zn|指南 · rank|动作条 — ") .. L["直达对应页"])
    print("  /dfspeed — " .. L["载入速度"]
          .. "（" .. L["省电"] .. " / " .. L["标准"] .. " / " .. L["激进"] .. "）")
    print("  /dfgate — " .. L["进度条"] .. "（demo / off）")
    print(ns.TR("  /df 对齐 — ") .. L["卡片与文字对齐校准"])
end
