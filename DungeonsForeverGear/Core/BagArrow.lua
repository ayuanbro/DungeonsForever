local ns = _G.DF_NS or {}

if not ns.LoadForeverPages then return end

local L = ns.L

local A = {}
ns.BagArrow = A

local cache, queued = {}, {}
local pumping = false
local cooling = false
local cacheGen = nil
local Pump
local YuiRefresh
local yuiRefreshing = false
local yuiRefreshPending = false
local yuiView, yuiWrapper
local nativeRefreshing = false

local function DB()
    local db = ns.GearDB()
    local s = db.gear
    if type(s) ~= "table" then
        s = {}
        db.gear = s
    end
    local a = s.arrow
    if type(a) ~= "table" then
        a = {}
        s.arrow = a
    end
    return a
end

local function MinPct()
    local v = tonumber(DB().min)
    if not v or v < 0 or v > 999 then v = 1 end
    return v
end

function A.On()
    return DB().on ~= false
end

function A.YuiOn()
    return DB().yui == true
end

function A.Scope()
    local s = DB().scope
    if s == "all" or s == "manual" then return s end
    return "spec"
end

local function YuiView()
    local Y = _G.YUI
    if type(Y) ~= "table" then return nil end
    local YB = Y.YBags
    if type(YB) ~= "table" then return nil end
    local V = YB.View
    if type(V) ~= "table" then return nil end
    return V, YB
end

function A.YuiBagOn()
    local V, YB = YuiView()
    if not V or not YB then return false end
    if YB.active == true or YB.pendingEnable then return true end
    if YB.conflict then return false end
    if YB.active ~= nil then return YB.active == true end
    if type(YB.IsEnabled) == "function" then
        local ok, v = pcall(YB.IsEnabled, YB)
        if ok then return v == true end
    end
    return false
end

local function NativeFrames()
    local out = {}
    local EF = _G.ContainerFrameUtil_EnumerateContainerFrames
    if type(EF) == "function" then
        pcall(function()
            for _, f in EF() do
                if type(f) == "table" then out[#out + 1] = f end
            end
        end)
        if #out > 0 then return out end
    end
    for _, nm in ipairs({ "ContainerFrameCombinedBags", "ContainerFrame1", "ContainerFrame2", "ContainerFrame3", "ContainerFrame4", "ContainerFrame5", "ContainerFrame6", "ContainerFrame7" }) do
        local f = _G[nm]
        if type(f) == "table" then out[#out + 1] = f end
    end
    return out
end

local function NativeOpen()
    for _, f in ipairs(NativeFrames()) do
        if type(f.IsShown) == "function" then
            local ok, shown = pcall(f.IsShown, f)
            if ok and shown then return true end
        end
    end
    return false
end

local nativeShown = setmetatable({}, { __mode = "k" })
local nativeArrows = setmetatable({}, { __mode = "k" })
local nativeHookedFrames = setmetatable({}, { __mode = "k" })

local function NativeLink(bag, slot)
    if not bag or not slot then return nil end
    local C = _G.C_Container
    if type(C) ~= "table" then return nil end
    if type(C.GetContainerItemLink) == "function" then
        local ok, l = pcall(C.GetContainerItemLink, bag, slot)
        if ok and type(l) == "string" and l ~= "" then return l end
    end
    if type(C.GetContainerItemInfo) == "function" then
        local ok, info = pcall(C.GetContainerItemInfo, bag, slot)
        if ok and type(info) == "table" and type(info.hyperlink) == "string" and info.hyperlink ~= "" then return info.hyperlink end
    end
    return nil
end

local function NativeArrow(button)
    local f = nativeArrows[button]
    if f then return f end
    if type(button) ~= "table" or type(CreateFrame) ~= "function" then return nil end
    local ok, frame = pcall(CreateFrame, "Frame", nil, button)
    if not ok or type(frame) ~= "table" then return nil end
    if type(frame.SetFrameLevel) == "function" and type(button.GetFrameLevel) == "function" then
        local okl, lv = pcall(button.GetFrameLevel, button)
        if okl then
            local okn, n = pcall(function() return lv + 2 end)
            if okn and type(n) == "number" then pcall(frame.SetFrameLevel, frame, n) end
        end
    end
    if type(frame.EnableMouse) == "function" then pcall(frame.EnableMouse, frame, false) end
    if type(frame.SetPoint) == "function" then
        pcall(frame.SetPoint, frame, "BOTTOMLEFT", button, "CENTER", 2, 2)
        pcall(frame.SetPoint, frame, "TOPRIGHT", button, "TOPRIGHT", -2, -2)
    end
    local okt, tex = pcall(frame.CreateTexture, frame, nil, "OVERLAY")
    if okt and type(tex) == "table" then
        pcall(tex.SetTexture, tex, "Interface\\AddOns\\DungeonsForever\\Media\\Common\\ArrowUp")
        if type(tex.SetAllPoints) == "function" then pcall(tex.SetAllPoints, tex) end
    end
    if type(frame.Hide) == "function" then pcall(frame.Hide, frame) end
    nativeArrows[button] = frame
    return frame
end

local function NativeUpdate(button)
    local s = nativeShown[button]
    if not s then return end
    local link = s.link
    local id = type(link) == "string" and tonumber(string.match(link, "item:(%d+)")) or nil
    local up = false
    if id and A.On() then
        local ok, v = pcall(A.Want, id, link)
        up = ok and v == true
    end
    local f = nativeArrows[button]
    if not up and not f then return end
    if not f then
        f = NativeArrow(button)
        if not f then return end
    end
    if up then f:Show() else f:Hide() end
end

local function NativePaint(button, link)
    if type(button) ~= "table" then return end
    local s = nativeShown[button]
    if not s then
        s = {}
        nativeShown[button] = s
    end
    s.link = link
    NativeUpdate(button)
end

local function NativePaintFrame(frame)
    if type(frame) ~= "table" then return end
    local function One(btn)
        if type(btn) ~= "table" then return end
        local bag, slot
        if type(btn.GetBagID) == "function" then
            local ok, v = pcall(btn.GetBagID, btn)
            if ok then bag = v end
        end
        if not bag and type(btn.GetParent) == "function" then
            local ok, p = pcall(btn.GetParent, btn)
            if ok and type(p) == "table" and type(p.GetID) == "function" then
                local ok2, v = pcall(p.GetID, p)
                if ok2 then bag = v end
            end
        end
        if type(btn.GetID) == "function" then
            local ok, v = pcall(btn.GetID, btn)
            if ok then slot = v end
        end
        NativePaint(btn, NativeLink(bag, slot))
    end
    if type(frame.EnumerateValidItems) == "function" then
        pcall(function()
            for _, btn in frame:EnumerateValidItems() do One(btn) end
        end)
        return
    end
    local items = type(frame.Items) == "table" and frame.Items or {}
    for _, btn in ipairs(items) do
        if type(btn) == "table" then One(btn) end
    end
end

local function NativeScan()
    for _, f in ipairs(NativeFrames()) do
        if type(f.IsShown) == "function" then
            local ok, shown = pcall(f.IsShown, f)
            if ok and shown then NativePaintFrame(f) end
        end
    end
end

local function NativeRepaint()
    for btn in pairs(nativeShown) do NativeUpdate(btn) end
end

local function NativeRefresh()
    if nativeRefreshing then return end
    nativeRefreshing = true
    pcall(NativeScan)
    pcall(NativeRepaint)
    nativeRefreshing = false
end

local function HookNativeFrame(frame)
    if type(frame) ~= "table" then return false end
    if nativeHookedFrames[frame] then return true end
    if type(frame.UpdateItems) ~= "function" or type(hooksecurefunc) ~= "function" then return false end
    local ok = pcall(hooksecurefunc, frame, "UpdateItems", function(self)
        if self ~= nil then NativePaintFrame(self) end
    end)
    if ok then nativeHookedFrames[frame] = true end
    return ok
end

function A.HookNative()
    local any = false
    if HookNativeFrame(_G.ContainerFrameCombinedBags) then any = true end
    local i = 1
    while _G["ContainerFrame" .. i] do
        if HookNativeFrame(_G["ContainerFrame" .. i]) then any = true end
        i = i + 1
    end
    return any
end

local function CacheGen()
    local BG = ns.BisModule
    local specKey = ""
    if BG and BG.DetectSpec then
        local ok, s = pcall(BG.DetectSpec)
        if ok and s ~= nil then specKey = tostring(s) end
    end
    local lv = 0
    if type(UnitLevel) == "function" then
        local ok, v = pcall(UnitLevel, "player")
        if ok and type(v) == "number" then lv = v end
    end
    return table.concat({
        A.Scope(),
        tostring(BG and BG.cls or ""),
        tostring(BG and BG.tspec or ""),
        tostring(BG and BG.spec or ""),
        tostring(BG and BG.wGen or 0),
        specKey,
        tostring(lv),
        tostring(A.On()),
    }, "|")
end

local function ResetCache()
    cache = {}
    queued = {}
    cacheGen = nil
end

local function IsBagOpen()
    local V, YB = YuiView()
    if V then
        if YB.bankOpen or YB.guildOpen then return true end
        if type(V.windows) == "table" then
            for _, w in pairs(V.windows) do
                if type(w) == "table" and type(w.root) == "table" and type(w.root.IsShown) == "function" then
                    local ok, shown = pcall(w.root.IsShown, w.root)
                    if ok and shown then return true end
                end
            end
        end
    end
    if NativeOpen() then return true end
    local B = _G.Baganator
    local api = type(B) == "table" and B.API or nil
    if type(api) == "table" and type(api.GetAllFrames) == "function" then
        local ok, frames = pcall(api.GetAllFrames)
        if ok and type(frames) == "table" then
            for _, f in pairs(frames) do
                if type(f) == "table" and f.IsShown and f:IsShown() then return true end
            end
        end
    end
    for _, nm in ipairs({ "BaganatorPanel", "Baganator_BagsPanel", "ContainerFrameCombinedBags" }) do
        local f = _G[nm]
        if type(f) == "table" and f.IsShown and f:IsShown() then return true end
    end
    return false
end

local function BtnRefresh()
    local B = _G.Baganator
    if type(B) ~= "table" or type(B.API) ~= "table" then return end
    local fn = B.API.RequestItemButtonsRefresh
    if type(fn) ~= "function" then return end
    local R = B.Constants and B.Constants.RefreshReason
    local reason = R and R.ItemWidgets
    pcall(fn, reason and { reason } or nil)
end

function A.Refresh()
    ResetCache()
    A.HookYui()
    A.HookNative()
    local ok, open = pcall(IsBagOpen)
    if ok and open then
        NativeRefresh()
        BtnRefresh()
        YuiRefresh()
        if Pump then Pump() end
    end
end

function A.Revalidate()
    if cooling then return end
    cooling = true
    if C_Timer and C_Timer.After then
        C_Timer.After(0.2, function()
            cooling = false
            local gen = CacheGen()
            if gen ~= cacheGen then ResetCache(); cacheGen = gen end
            A.HookYui()
            A.HookNative()
            local ok, open = pcall(IsBagOpen)
            if ok and open then
                NativeRefresh()
                BtnRefresh()
                YuiRefresh()
                if Pump then Pump() end
            end
        end)
    else
        cooling = false
        local gen = CacheGen()
        if gen ~= cacheGen then ResetCache(); cacheGen = gen end
        A.HookYui()
        A.HookNative()
        local ok, open = pcall(IsBagOpen)
        if ok and open then
            NativeRefresh()
            BtnRefresh()
            YuiRefresh()
            if Pump then Pump() end
        end
    end
end

function A.SetOn(v)
    DB().on = v and true or false
    A.Refresh()
end

function A.SetYui(v)
    DB().yui = v and true or false
    A.HookYui()
    A.Refresh()
    if not A.YuiOn() then YuiRefresh(true) end
end

function A.CycleScope()
    local s = A.Scope()
    DB().scope = (s == "spec" and "manual") or (s == "manual" and "all") or "spec"
    A.Refresh()
    return DB().scope
end

function A.Decide(id, link)
    local BG = ns.BisModule
    if not (BG and BG.ScoreVsBisAll) then return nil end
    if BG.CanEquip and not BG.CanEquip(id) then return false end
    local rows = BG.ScoreVsBisAll(id, link)
    if type(rows) ~= "table" or #rows == 0 then return false end
    local scope = A.Scope()
    local pick
    if scope == "all" then
        for i = 1, #rows do
            local r = rows[i]
            if type(r.pct) == "number" and not r.low and (not pick or r.pct > pick.pct) then pick = r end
        end
    else
        local want
        if scope == "manual" then
            want = BG.tspec
        else
            want = BG.DetectSpec and BG.DetectSpec() or nil
        end
        if want then
            for i = 1, #rows do
                if rows[i].key == want then pick = rows[i] break end
            end
        end
        if not pick then return false end
    end
    if not pick or pick.low or type(pick.pct) ~= "number" then return false end
    return pick.pct >= MinPct()
end

local function KeyOf(id, link)
    if type(link) == "string" and link ~= "" then return link end
    if type(id) == "number" then return "item:" .. tostring(id) end
    if type(id) == "string" then
        local n = tonumber(id)
        if n then return "item:" .. tostring(n) end
        if id ~= "" then return id end
    end
    return nil
end

local function Eval(key)
    local id = tonumber(string.match(key or "", "item:(%d+)"))
    if not id then return false end
    local link = key
    if type(key) == "string" and key:match("^item:%d+$") then link = nil end
    local inst = C_Item and C_Item.GetItemInfoInstant
    if type(inst) == "function" then
        local ok, _, _, _, _, _, clsID = pcall(inst, id)
        if ok and type(clsID) == "number" and clsID ~= 2 and clsID ~= 4 then return false end
    end
    local BG = ns.BisModule
    if not (BG and BG.ScoreVsBisAll) then return false end
    local prev = BG.scanBudget
    BG.scanBudget = 2
    local ok, res = pcall(A.Decide, id, link)
    BG.scanBudget = prev
    if not ok then return false end
    return res and true or false
end

Pump = function()
    if pumping then return end
    pumping = true
    local function step()
        local n = 0
        for key in pairs(queued) do
            queued[key] = nil
            local ok, v = pcall(Eval, key)
            cache[key] = (ok and v) and true or false
            n = n + 1
            if n >= 20 then break end
        end
        if next(queued) then
            if C_Timer and C_Timer.After then
                C_Timer.After(0, step)
            else
                step()
            end
        else
            pumping = false
            NativeRefresh()
            BtnRefresh()
            YuiRefresh()
        end
    end
    if C_Timer and C_Timer.After then
        C_Timer.After(0, step)
    else
        step()
    end
end

function A.Want(id, link)
    if not A.On() then return false end
    local key = KeyOf(id, link)
    if not key then return false end
    local v = cache[key]
    if v ~= nil then return v end
    if not queued[key] then
        queued[key] = true
        if Pump then Pump() end
        v = cache[key]
        if v ~= nil then return v end
    end
    return false
end

local function Should(_, details)
    if not A.On() then return false end
    local link = type(details) == "table" and details.itemLink or nil
    if type(link) ~= "string" then return false end
    return A.Want(nil, link)
end

local function YuiStrip(text)
    if type(text) ~= "string" then return "" end
    return (text:gsub("|A:bags%-greenarrow:[^|]*|a", ""))
end

local function YuiText(style, base, arrowBudget)
    local badges = type(style) == "table" and style.badges or nil
    local levelStyle = badges and badges.level
    local upgradeStyle = badges and badges.upgrade
    if (levelStyle and levelStyle.enabled == false) or upgradeStyle then
        return base, true
    end
    local budget = tonumber(arrowBudget)
    if budget then
        local Y = _G.YUI
        local YB = type(Y) == "table" and Y.YBags or nil
        local App = type(YB) == "table" and YB.Appearance or nil
        local width = 0
        if type(App) == "table" and type(App.TextWidth) == "function" then
            local ok, v = pcall(App.TextWidth, App, base, "level", style)
            if ok and type(v) == "number" then width = v end
        end
        local maxSize = type(style) == "table" and tonumber(style.arrow) or 12
        local size = math.min(maxSize, math.floor(budget - 2 - width))
        if size >= 6 then
            return base .. string.format("|A:bags-greenarrow:%d:%d:0:1|a", size, size), false
        end
        return base, false
    end
    return "|A:bags-greenarrow:0:0:2:2|a" .. base, false
end

local function YuiCombat()
    local Y = _G.YUI
    local api = type(Y) == "table" and Y.API and Y.API.Bags
    if type(api) == "table" and type(api.InCombat) == "function" then
        local ok, v = pcall(api.InCombat)
        if ok then return v == true end
    end
    return type(InCombatLockdown) == "function" and InCombatLockdown() == true
end

local function YuiBadge(self, orig, button, w, data, item, slotSize)
    if type(data) ~= "table" then return orig(self, button, w, data, item, slotSize) end
    local on = A.YuiOn() and A.On()
    local prev = data.__dfYuiMode
    if on then
        if prev ~= 1 then
            data.levelText = nil
            data.__dfYuiMode = 1
        end
    elseif prev == 1 then
        data.levelText = nil
        data.__dfYuiMode = nil
    end
    local text = orig(self, button, w, data, item, slotSize)
    if not on then return text end
    local base = YuiStrip(text)
    local id = type(item) == "table" and tonumber(item.itemID) or nil
    local link = type(item) == "table" and type(item.link) == "string" and item.link ~= "" and item.link or nil
    if not id and link then id = tonumber(string.match(link, "item:(%d+)")) end
    local up = false
    if data.upgradeSlot and id then
        local ok, v = pcall(A.Want, id, link)
        up = ok and v == true
    end
    local show = false
    local out = base
    if up then
        local ok, t, s = pcall(YuiText, data.textStyle, base, data.arrowBudget)
        if ok then
            out = t
            show = s == true
        end
    end
    data.showUpgrade = show
    data.levelText = out
    if show and YuiCombat() then yuiRefreshPending = true end
    return out
end

function A.HookYui()
    local V = YuiView()
    if not V then return false end
    if yuiView == V and yuiWrapper and V.ItemBadgeText == yuiWrapper then return true end
    local orig = V.ItemBadgeText
    if type(orig) ~= "function" then return false end
    if orig == yuiWrapper then
        yuiView = V
        return true
    end
    yuiView = V
    yuiWrapper = function(self, button, w, data, item, slotSize)
        return YuiBadge(self, orig, button, w, data, item, slotSize)
    end
    V.ItemBadgeText = yuiWrapper
    return true
end

YuiRefresh = function(force)
    if not force and not A.YuiOn() then return end
    if yuiRefreshing then return end
    if YuiCombat() then
        yuiRefreshPending = true
        return
    end
    local V = yuiView
    if not V then return end
    local fn = V.RefreshItemText
    if type(fn) ~= "function" then return end
    yuiRefreshing = true
    pcall(fn, V)
    yuiRefreshing = false
end

function A.Register()
    if A.registered then return true end
    local B = _G.Baganator
    if type(B) ~= "table" or type(B.API) ~= "table" then return false end
    local fn = B.API.RegisterCornerWidget
    if type(fn) ~= "function" then return false end
    local ok = pcall(fn, L["背包提升箭头"], "dfbis", Should, function(itemButton)
        local tex = itemButton:CreateTexture(nil, "OVERLAY")
        tex:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\ArrowUp")
        tex:SetSize(16, 16)
        return tex
    end, { corner = "top_right", priority = 1 })
    if ok then A.registered = true end
    return ok
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("BAG_UPDATE_DELAYED")
ev:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
ev:RegisterEvent("PLAYER_LEVEL_UP")
ev:RegisterEvent("TRAIT_CONFIG_UPDATED")
ev:RegisterEvent("TRAIT_CONFIG_CREATED")
ev:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
ev:RegisterEvent("PLAYER_TALENT_UPDATE")
ev:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
ev:RegisterEvent("CHARACTER_POINTS_CHANGED")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        A.HookYui()
        A.HookNative()
        return
    end
    if event == "PLAYER_REGEN_ENABLED" then
        if yuiRefreshPending then
            yuiRefreshPending = false
            YuiRefresh(true)
        end
        return
    end
    if event ~= "BAG_UPDATE_DELAYED" and event ~= "PLAYER_EQUIPMENT_CHANGED" then
        local BG = ns.BisModule
        if BG and BG.InvalidateSpec then BG.InvalidateSpec() end
    end
    A.Revalidate()
end)

local boot = CreateFrame("Frame")
boot:RegisterEvent("PLAYER_LOGIN")
boot:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    local hooked = A.HookYui()
    local native = A.HookNative()
    if A.Register() or hooked or native then
        A.Refresh()
    elseif C_Timer and C_Timer.After then
        C_Timer.After(5, function()
            local again = A.HookYui()
            local againNative = A.HookNative()
            if A.Register() or again or againNative then A.Refresh() end
        end)
    end
end)

local hooked = A.HookYui()
local native = A.HookNative()
if A.Register() or hooked or native then A.Revalidate() end

if ns.OnItemData then
    ns.OnItemData(function() A.Revalidate() end)
end
