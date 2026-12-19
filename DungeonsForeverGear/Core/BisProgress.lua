local ns = _G.DF_NS or {}
_G.DF_BisProgress = _G.DF_BisProgress or {}
local P = _G.DF_BisProgress

P.log = P.log or {}
P.lastT = nil
P.lastLabel = nil
P.hold = nil

function P.Show(pct, label)
    if P.lastT and P.lastLabel then
        local seg = (P.log[P.lastLabel] or 0) + (debugprofilestop() - P.lastT)
        P.log[P.lastLabel] = seg
    end
    P.lastT = debugprofilestop()
    P.lastLabel = label
    if not ns.ShowTopToast then return end
    pct = pct or 0
    if pct < 0 then pct = 0 end
    if pct > 1 then pct = 1 end
    P.hold = true
    if ns.SetTopToastHold then pcall(ns.SetTopToastHold, true) end
    local shown = label or "正在准备装备数据"
    local L = ns.L
    if L then shown = L[shown] or shown end
    ns.ShowTopToast(shown .. " · " .. math.floor(pct * 100 + 0.5) .. "%")
end

function P.Hide(force)
    if P.hold and not force then return end
    if P.lastT and P.lastLabel then
        P.log[P.lastLabel] = (P.log[P.lastLabel] or 0) + (debugprofilestop() - P.lastT)
        P.lastT = nil
        P.lastLabel = nil
    end
    P.hold = nil
    if ns.SetTopToastHold then pcall(ns.SetTopToastHold, false) end
    if ns.HideTopToast then ns.HideTopToast() end
end

function P.Release()
    P.hold = nil
    if P.lastT and P.lastLabel then
        P.log[P.lastLabel] = (P.log[P.lastLabel] or 0) + (debugprofilestop() - P.lastT)
        P.lastT = nil
        P.lastLabel = nil
    end
    if ns.SetTopToastHold then pcall(ns.SetTopToastHold, false) end
    if ns.HideTopToast then ns.HideTopToast() end
end

function P.Report()
    local t = {}
    for k, v in pairs(P.log) do t[#t + 1] = { k, v } end
    table.sort(t, function(a, b) return a[2] > b[2] end)
    local out = {}
    for i = 1, #t do out[#out + 1] = string.format("%s=%.1fms", t[i][1], t[i][2]) end
    return table.concat(out, " | ")
end
