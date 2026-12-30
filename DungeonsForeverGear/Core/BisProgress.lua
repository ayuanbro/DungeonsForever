local ns = _G.DF_NS or {}
_G.DF_BisProgress = _G.DF_BisProgress or {}
local P = _G.DF_BisProgress

P.log = P.log or {}
P.lastT = nil
P.lastLabel = nil
P.hold = nil
P.bar = nil

local function LOf(k)
    local l = ns.L
    if l and type(k) == "string" then return l[k] or k end
    return k
end

local function ClockMs()
    if type(debugprofilestop) == "function" then return debugprofilestop() end
    if type(GetTime) == "function" then return GetTime() * 1000 end
    return 0
end

local function FindToastFrame(host)
    if P.toastF and P.toastF.GetHeight then return P.toastF end
    if not host or not host.GetChildren then return nil end
    local kids = { host:GetChildren() }
    for i = 1, #kids do
        local k = kids[i]
        if k and k.GetHeight and math.abs((k:GetHeight() or 0) - 40) < 1 and k.IsMouseEnabled then
            local okm, m = pcall(k.IsMouseEnabled, k)
            if okm and not m then
                P.toastF = k
                return k
            end
        end
    end
    return nil
end

function P.Disarm()
    if P.drv and P.drv.SetScript then P.drv:SetScript("OnUpdate", nil) end
    P.__armed = nil
end

function P.HealNow()
    if not P.hold then return end
    if P.owner == "bis" and ns.SetTopToastHold then pcall(ns.SetTopToastHold, true) end
    local tf = P.toastF or FindToastFrame(ns.MainFrame or _G.UIParent)
    if tf then
        local shown = true
        if tf.IsShown then
            local oks, s = pcall(tf.IsShown, tf)
            if oks then shown = s and true or false end
        end
        local alpha = 1
        if tf.GetAlpha then
            local oka, a = pcall(tf.GetAlpha, tf)
            if oka and type(a) == "number" then alpha = a end
        end
        if not shown or alpha < 0.995 then
            P.Show(P.pct or 0, P.label or LOf("准备中"), P.owner, true)
        end
    elseif ns.ShowTopToast and P.__lastToastTxt then
        P.Show(P.pct or 0, P.label or LOf("准备中"), P.owner, true)
    end
end

function P.Arm()
    if type(CreateFrame) ~= "function" then return end
    local drv = P.drv
    if not drv then
        drv = CreateFrame("Frame", nil, UIParent)
        P.drv = drv
    end
    if not P.__armed then
        P.__armed = true
        P.__acc = 0
        drv:SetScript("OnUpdate", function(_, dt)
            if not P.hold then P.Disarm(); return end
            P.__acc = (P.__acc or 0) + (type(dt) == "number" and dt or 0)
            if P.__acc < 0.08 then return end
            P.__acc = 0
            if not P.hold then P.Disarm(); return end
            if P.owner == "bis" and P.__holdSince and (ClockMs() - P.__holdSince) > 15000 then
                local BG = ns.BisModule
                if BG then BG.__progActive = nil; BG.__progDoneSince = nil end
                P.Release("bis")
                return
            end
            if P.owner == "bis" then
                local BG = ns.BisModule
                if BG and type(BG.UpdateProgress) == "function" then
                    local ok, err = pcall(BG.UpdateProgress, false)
                    if not ok then P.__lastTickErr = tostring(err) end
                end
            end
            if P.hold then P.HealNow() else P.Disarm() end
        end)
    end
end

function P.Show(pct, label, owner, forceToast)
    if P.bar and P.bar.f and P.bar.f.Hide then P.bar.f:Hide() end
    local cm = ClockMs
    if P.lastT and P.lastLabel then
        local seg = (P.log[P.lastLabel] or 0) + (cm() - P.lastT)
        P.log[P.lastLabel] = seg
    end
    P.lastT = cm()
    pct = tonumber(pct) or 0
    if pct < 0 then pct = 0 end
    if pct > 1 then pct = 1 end
    local lbl = tostring(label or "正在准备装备数据")
    P.lastLabel = lbl
    P.pct = pct
    P.label = lbl
    if owner ~= nil then P.owner = owner end
    local BG = ns.BisModule
    if BG and (P.owner == "bis" or BG.building) and (BG.building or not BG.built) then
        BG.__buildPct = pct
    end
    if not P.hold or (owner ~= nil and P.owner ~= owner) then P.__holdSince = ClockMs() end
    P.hold = true
    if ns.SetTopToastHold then pcall(ns.SetTopToastHold, true) end
    local pstr = tostring(math.floor(pct * 100 + 0.5)) .. "%"
    local dlbl = LOf(lbl)
    local ttxt = dlbl .. " · " .. pstr
    local needShow = (forceToast or ttxt ~= P.__lastToastTxt)
    if not needShow and P.toastF and P.toastF.GetAlpha and P.toastF.IsShown then
        if (not P.toastF:IsShown()) or (P.toastF:GetAlpha() or 1) < 0.99 then needShow = true end
    end
    if needShow or not ns.ShowTopToast then
        P.__lastToastTxt = ttxt
        if ns.ShowTopToast then pcall(ns.ShowTopToast, ttxt) end
    end
    local tf0 = P.toastF or FindToastFrame(ns.MainFrame or _G.UIParent)
    if tf0 and tf0.SetAlpha then
        tf0.__fadingOut = false
        pcall(tf0.SetAlpha, tf0, 1)
    end
    P.Arm()
end

function P.Hide(force)
    if P.hold and not force then
        P.Arm()
        return
    end
    P.Release(nil)
end

function P.Release(owner)
    if owner ~= nil and P.owner ~= nil and P.owner ~= owner then return false end
    local cm = ClockMs
    if P.lastT and P.lastLabel then
        P.log[P.lastLabel] = (P.log[P.lastLabel] or 0) + (cm() - P.lastT)
        P.lastT = nil
        P.lastLabel = nil
    end
    P.hold = nil
    P.__holdSince = nil
    P.owner = nil
    P.pct = nil
    P.label = nil
    P.__lastToastTxt = nil
    if ns.SetTopToastHold then pcall(ns.SetTopToastHold, false) end
    if ns.HideTopToast then pcall(ns.HideTopToast) end
    if P.bar and P.bar.f and P.bar.f.Hide then P.bar.f:Hide() end
    P.Disarm()
    return true
end

function P.Report()
    local t = {}
    for k, v in pairs(P.log) do t[#t + 1] = { k, v } end
    table.sort(t, function(a, b) return a[2] > b[2] end)
    local out = {}
    for i = 1, #t do out[#out + 1] = string.format("%s=%.1fms", t[i][1], t[i][2]) end
    return table.concat(out, " | ")
end
