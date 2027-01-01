local _, ns = ...

local tinsert = table.insert
local format = format
local wipe = wipe

ns.hui = ns.hui or {}
local skin = ns.ForeverSkin

local function HCharStep(text, i)
    local b = text:byte(i)
    local step = 1
    if b >= 0xF0 then step = 4
    elseif b >= 0xE0 then step = 3
    elseif b >= 0xC0 then step = 2 end
    return text:sub(i, i + step - 1), step, ((b >= 0x80) and 1 or 0.55)
end

local function HTokenize(text)
    local toks, pos = {}, 1
    while true do
        local s, e = string.find(text, "|T.-|t", pos)
        if not s then
            if pos <= #text then toks[#toks + 1] = { t = string.sub(text, pos) } end
            break
        end
        if s > pos then toks[#toks + 1] = { t = string.sub(text, pos, s - 1) } end
        toks[#toks + 1] = { t = string.sub(text, s, e), icon = true }
        pos = e + 1
    end
    return toks
end

function ns.hui.TextW(text, fs)
    if type(text) ~= "string" then return 0 end
    local w = 0
    for _, tk in ipairs(HTokenize(text)) do
        if tk.icon then
            w = w + fs + 2
        else
            local i, n = 1, #tk.t
            while i <= n do
                local _, step, k = HCharStep(tk.t, i)
                w = w + k * fs
                i = i + step
            end
        end
    end
    return w
end

function ns.hui.Fit(text, fs, width)
    if type(text) ~= "string" then return "" end
    if ns.hui.TextW(text, fs) <= width then return text end
    local out, w = "", 0
    for _, tk in ipairs(HTokenize(text)) do
        if tk.icon then
            local cw = fs + 2
            if w + cw > width - fs then break end
            out = out .. tk.t
            w = w + cw
        else
            local i, n = 1, #tk.t
            local stop = false
            while i <= n do
                local ch, step, k = HCharStep(tk.t, i)
                local cw = k * fs
                if w + cw > width - fs then stop = true break end
                out = out .. ch
                w = w + cw
                i = i + step
            end
            if stop then break end
        end
    end
    return out .. "…"
end

ns.hui.CharStep = HCharStep

do
    local HUI_L1 = {0x10 / 255, 0x13 / 255, 0x1A / 255, 0.95}
    local HUI_ACCENT = {0x46 / 255, 0xbf / 255, 0x72 / 255, 0.95}
    local ACCENT_GREEN = {0x46 / 255, 0xbf / 255, 0x72 / 255}
    local HUI_CORNER_TL = "Interface/AddOns/DungeonsForever/Media/LibHUI/HUIRoundCornerFill"
    local HUI_CORNER_TR = "Interface/AddOns/DungeonsForever/Media/LibHUI/HUIRoundCornerFillTR"
    local HUI_CORNER_BL = "Interface/AddOns/DungeonsForever/Media/LibHUI/HUIRoundCornerFillBL"
    local HUI_CORNER_BR = "Interface/AddOns/DungeonsForever/Media/LibHUI/HUIRoundCornerFillBR"
    local GLASS_FILL_TEX = "Interface/AddOns/DungeonsForever/Media/LibHUI/HUIGlassFill"
    local GLASS_RING_TEX = "Interface/AddOns/DungeonsForever/Media/LibHUI/HUIGlassRing"
    local function SnapCornerR(r)
        if r <= 5 then return 4
        elseif r <= 7 then return 6
        elseif r <= 9 then return 8
        elseif r <= 11 then return 10
        else return 12 end
    end
    local function CornerQuadUV(point, snap)
        local c = snap / 32
        local l = point:find("LEFT") and 0 or (1 - c)
        local t = point:find("TOP") and 0 or (1 - c)
        return l, t, l, t + c, l + c, t, l + c, t + c
    end
    local HUI_CIRCLE = "Interface/AddOns/DungeonsForever/Media/LibHUI/HUICircle"
    local C_TRACKOFF = {0x33 / 255, 0x3A / 255, 0x49 / 255}
    local C_CTRL_BORDER = {0x4A / 255, 0x52 / 255, 0x63 / 255}
    local HUI_PILL_L = "Interface/AddOns/DungeonsForever/Media/LibHUI/HUIPillL"
    local HUI_PILL_R = "Interface/AddOns/DungeonsForever/Media/LibHUI/HUIPillR"
    local HUI_CORNER = "Interface/AddOns/DungeonsForever/Media/LibHUI/HUIRoundCornerFill"
    local C_GRAY = {0.63, 0.63, 0.63}
    local C_RED = {0xf2 / 255, 0x53 / 255, 0x4e / 255}
    local C_CARD_BORDER = {1, 1, 1, 0.10}

    ns.hui.palette = {
        default        = { name = "灰",      deep = {0.63, 0.63, 0.63}, hue = 0,   sat = 0,    gray = true, order = 0 },
        green          = { name = "绿",      deep = {0x46 / 255, 0xbf / 255, 0x72 / 255}, hue = 149, sat = 0.47, accent = {0x46 / 255, 0xbf / 255, 0x72 / 255}, order = 0.5 },
        pink           = { name = "暗粉",       deep = {0xDC / 255, 0xBC / 255, 0xC8 / 255}, hue = 338, sat = 0.38, lum = 1.5,  accent = {0xF0 / 255, 0xA8 / 255, 0xBC / 255}, order = 1 },
        orange         = { name = "橙",         deep = {0xDE / 255, 0xCB / 255, 0xBA / 255}, hue = 28,  sat = 0.42, lum = 1.3,  accent = {0xEE / 255, 0xA4 / 255, 0x63 / 255}, order = 2 },
        orangered      = { name = "橙红",       deep = {0xDD / 255, 0xC3 / 255, 0xBB / 255}, hue = 14,  sat = 0.40, lum = 1.3,  accent = {0xE9 / 255, 0x7E / 255, 0x5D / 255}, order = 3 },
        red            = { name = "红",         deep = {0xDC / 255, 0xBD / 255, 0xBC / 255}, hue = 2,   sat = 0.38, lum = 1.3,  accent = {0xE4 / 255, 0x5D / 255, 0x58 / 255}, order = 4 },
        qq             = { name = "湖蓝",       deep = {0xB1 / 255, 0xDA / 255, 0xF6 / 255}, hue = 204, sat = 0.34, accent = {0x71 / 255, 0xB3 / 255, 0xE0 / 255}, order = 5 },
        qqbright       = { name = "湖蓝亮",     deep = {0xC6 / 255, 0xE6 / 255, 0xF9 / 255}, hue = 204, sat = 0.30, lum = 1.35, accent = {0x8C / 255, 0xC6 / 255, 0xEC / 255}, order = 6 },
        zhangliangying = { name = "金棕",       deep = {0xD6 / 255, 0xB6 / 255, 0x65 / 255}, hue = 43,  sat = 0.42, accent = {0xE2 / 255, 0xBB / 255, 0x5A / 255}, order = 7 },
        graybright     = { name = "亮灰",       deep = {0.78, 0.78, 0.78}, hue = 0, sat = 0, lum = 1.5, order = 8 },
        youfeng        = { name = "青绿",       deep = {0xC3 / 255, 0xDC / 255, 0xC6 / 255}, hue = 135, sat = 0.22, accent = {0x61 / 255, 0xD1 / 255, 0x7D / 255}, order = 9 },
        tonghang       = { name = "青蓝",       deep = {0xB8 / 255, 0xE0 / 255, 0xE8 / 255}, hue = 190, sat = 0.30, accent = {0x70 / 255, 0xC9 / 255, 0xDB / 255}, order = 10 },
        youfengbright  = { name = "青绿亮",     deep = {0xD8 / 255, 0xEC / 255, 0xDA / 255}, hue = 135, sat = 0.18, lum = 1.35, accent = {0x86 / 255, 0xE0 / 255, 0x9C / 255}, order = 11 },
        tonghangbright = { name = "青蓝亮",     deep = {0xD2 / 255, 0xEE / 255, 0xF3 / 255}, hue = 190, sat = 0.26, lum = 1.35, accent = {0x97 / 255, 0xDC / 255, 0xEA / 255}, order = 12 },
        lianyi         = { name = "水蓝",       deep = {0xA1 / 255, 0xC3 / 255, 0xF6 / 255}, hue = 216, sat = 0.36, accent = {0x7F / 255, 0xA6 / 255, 0xE1 / 255}, order = 13 },
        lianyibright   = { name = "水蓝亮",     deep = {0xC0 / 255, 0xDC / 255, 0xF8 / 255}, hue = 216, sat = 0.32, lum = 1.35, accent = {0x9C / 255, 0xC0 / 255, 0xEC / 255}, order = 14 },
        black          = { name = "黑", deep = {0x46 / 255, 0xbf / 255, 0x72 / 255}, hue = 0, sat = 0, accent = {0x46 / 255, 0xbf / 255, 0x72 / 255}, order = 15,
                            blackBase = { L0 = 0x0A / 255, L1 = 0x12 / 255, L2 = 0x1A / 255, L3 = 0x24 / 255, DIV = 0x20 / 255, L4 = 0x2E / 255, L5 = 0x38 / 255 } },
    }
    local L0_GRAY = {0x0A / 255, 0x0C / 255, 0x10 / 255, 0.95}
    local L1_GRAY = {0x10 / 255, 0x13 / 255, 0x1A / 255, 0.95}
    local L2_GRAY = {0x16 / 255, 0x1A / 255, 0x22 / 255, 1}
    local L2_GRAY095 = {0x16 / 255, 0x1A / 255, 0x22 / 255, 0.95}
    local L3_GRAY = {0x20 / 255, 0x25 / 255, 0x32 / 255, 0.95}
    local DIV_GRAY = {0x1B / 255, 0x20 / 255, 0x29 / 255, 1}
    local L4_GRAY = {0x2B / 255, 0x31 / 255, 0x40 / 255, 0.95}
    local L5_GRAY = {0x38 / 255, 0x40 / 255, 0x4F / 255, 0.95}
    local LV = { L0 = 0x16 / 255, L1 = 0x2b / 255, L2 = 0x36 / 255, L3 = 0x40 / 255, DIV = 0x3a / 255, L4 = 0x4a / 255, L5 = 0x54 / 255 }
    ns.hui.layer = {
        L0 = {L0_GRAY[1], L0_GRAY[2], L0_GRAY[3], L0_GRAY[4]},
        L1 = {L1_GRAY[1], L1_GRAY[2], L1_GRAY[3], L1_GRAY[4]},
        L2 = {L2_GRAY[1], L2_GRAY[2], L2_GRAY[3], L2_GRAY[4]},
        L3 = {L3_GRAY[1], L3_GRAY[2], L3_GRAY[3], L3_GRAY[4]},
        L4 = {L4_GRAY[1], L4_GRAY[2], L4_GRAY[3], L4_GRAY[4]},
        L5 = {L5_GRAY[1], L5_GRAY[2], L5_GRAY[3], L5_GRAY[4]},
        DIV = {DIV_GRAY[1], DIV_GRAY[2], DIV_GRAY[3], DIV_GRAY[4]},
        ACCENT = {0x46 / 255, 0xbf / 255, 0x72 / 255},
    }
    ns.hui.L1_GRAY, ns.hui.L2_GRAY, ns.hui.L2_GRAY095 = L1_GRAY, L2_GRAY, L2_GRAY095
    local function hsl2rgb(h, s, l)
        h = h / 360
        local r, g, b
        if s <= 0 then
            r, g, b = l, l, l
        else
            local q = l < 0.5 and l * (1 + s) or l + s - l * s
            local p = 2 * l - q
            local function hue2rgb(t)
                if t < 0 then t = t + 1 elseif t > 1 then t = t - 1 end
                if t < 1 / 6 then return p + (q - p) * 6 * t
                elseif t < 1 / 2 then return q
                elseif t < 2 / 3 then return p + (q - p) * (2 / 3 - t) * 6
                else return p end
            end
            r = hue2rgb(h + 1 / 3); g = hue2rgb(h); b = hue2rgb(h - 1 / 3)
        end
        return r, g, b
    end
    local function sameGray(c, g)
        if not c or not g then return false end
        local tol = 0.004
        return math.abs((c[1] or 0) - g[1]) < tol and math.abs((c[2] or 0) - g[2]) < tol and math.abs((c[3] or 0) - g[3]) < tol
    end
    function ns.hui.FullTintOn()
        local v = ns.options and ns.options.fullTint
        return v == 1 or v == true
    end
    local function DeriveLayerColors(key)
        local p = key and ns.hui.palette[key]
        local out = {}
        local function emit(name, rgb)
            local dst = ns.hui.layer and ns.hui.layer[name]
            out[name] = { rgb[1], rgb[2], rgb[3], dst and dst[4] or 1 }
        end
        if not p or not ns.hui.FullTintOn() then
            emit("L0", L0_GRAY)
            emit("L1", L1_GRAY)
            emit("L2", L2_GRAY)
            emit("L3", L3_GRAY)
            emit("L4", L4_GRAY)
            emit("L5", L5_GRAY)
            emit("DIV", DIV_GRAY)
        else
            local hue, sat = p.hue, p.sat
            local function tint(lvKey, lv)
                if p.blackBase then
                    local v = p.blackBase[lvKey]
                    if v then return { v, v, v } end
                end
                local r, g, b = hsl2rgb(hue, sat, math.min(1, lv * (p.lum or 1)))
                return { r, g, b }
            end
            emit("L0", tint("L0", LV.L0)); emit("L1", tint("L1", LV.L1))
            emit("L2", tint("L2", LV.L2)); emit("L3", tint("L3", LV.L3))
            emit("L4", tint("L4", LV.L4)); emit("L5", tint("L5", LV.L5))
            emit("DIV", tint("DIV", LV.DIV))
        end
        local ac = (p and p.accent) or ACCENT_GREEN
        out.ACCENT = { ac[1], ac[2], ac[3] }
        return out
    end
    local function ApplyLayerTheme(key)
        local snap = DeriveLayerColors(key)
        if skin and skin.IsActive() then skin.Palette(snap) end
        for _, name in ipairs({ "L0", "L1", "L2", "L3", "L4", "L5", "DIV", "ACCENT" }) do
            local dst = ns.hui.layer[name]
            local v = snap[name]
            dst[1], dst[2], dst[3] = v[1], v[2], v[3]
        end
        local ac = snap.ACCENT
        ns.hui.ACCENT[1], ns.hui.ACCENT[2], ns.hui.ACCENT[3] = ac[1], ac[2], ac[3]
        ns.hui.layer.ACCENT[1], ns.hui.layer.ACCENT[2], ns.hui.layer.ACCENT[3] = ac[1], ac[2], ac[3]
        HUI_ACCENT[1], HUI_ACCENT[2], HUI_ACCENT[3] = ac[1], ac[2], ac[3]
    end
    ns.Init(function()
        local key = DungeonsForeverDB and DungeonsForeverDB.libHUI and DungeonsForeverDB.libHUI.colorTheme
        if not (key and ns.hui.palette[key]) then key = "green" end
        ApplyLayerTheme(key)
        if DungeonsForeverDB then
            DungeonsForeverDB.libHUI = DungeonsForeverDB.libHUI or {}
            DungeonsForeverDB.libHUI.colorTheme = key
        end
        if skin then skin.Load() end
        if ns.hui.RefreshSkin and not (skin and skin.IsActive()) then pcall(ns.hui.RefreshSkin) end
        if ns.VisualComp and ns.VisualComp.RunRefresh then pcall(ns.VisualComp.RunRefresh) end
    end)
    local __layerSnapshots = {}
    function ns.hui.LayerSnapshotOf(key)
        local ck = key or "_default"
        local snap = __layerSnapshots[ck]
        if not snap then
            snap = DeriveLayerColors(key)
            __layerSnapshots[ck] = snap
        end
        return snap
    end
    local function ScopeKeyForScope(scope)
        if not (ns.options and ns.options.perWindowColorTheme == 1) then return nil end
        if ns.GetWindowTheme and ns.GetWindowTheme(scope) ~= "hui" then return nil end
        local gk = DungeonsForeverDB.libHUI and DungeonsForeverDB.libHUI.colorTheme or nil
        local key = ns.GetWindowColorTheme and ns.GetWindowColorTheme(scope) or nil
        if key == nil or key == gk then return nil end
        if not (ns.hui.palette and ns.hui.palette[key]) then return nil end
        return key
    end
    function ns.hui.ScopeLayerForScope(scope)
        local key = ScopeKeyForScope(scope)
        return key and ns.hui.LayerSnapshotOf(key) or nil
    end
    function ns.hui.ScopeAccentRGBForScope(scope)
        local key = ScopeKeyForScope(scope)
        if not key then return nil end
        local p = key and ns.hui.palette and ns.hui.palette[key]
        local ac = (p and p.accent) or ACCENT_GREEN
        return { ac[1], ac[2], ac[3] }
    end

    ns.hui.__themeCleanup = ns.hui.__themeCleanup or {}

    function ns.hui.AddThemeCleanup(fn)
        if type(fn) ~= "function" then return end
        ns.hui.__themeCleanup = ns.hui.__themeCleanup or {}
        tinsert(ns.hui.__themeCleanup, fn)
    end

    local function RunThemeHooks(list)
        for _, fn in ipairs(list or {}) do pcall(fn) end
    end

    if skin then
        function ns.hui.RefreshWindowSkin()
            local db = DungeonsForeverDB.libHUI
            ApplyLayerTheme(db and db.colorTheme)
            RunThemeHooks(ns.hui.__themeCleanup)
            ns.hui.RefreshSkin()
            ns.hui.RefreshFontObjects()
            RunThemeHooks(ns.hui.__themeListeners)
        end
    end

    function ns.hui.ApplyColorTheme(key)
        if skin and skin.IsActive() then return false end
        if ns.hui.__themeSwitching then return false end
        local prevKey = DungeonsForeverDB.libHUI and DungeonsForeverDB.libHUI.colorTheme or nil
        local prevAccentHex = ns.hui.TextHex(ns.g1 or "00FF00", "accent")
        local prevR, prevG, prevB = ns.hui.ACCENT[1], ns.hui.ACCENT[2], ns.hui.ACCENT[3]
        ns.hui.__themeSwitching = true
        local ok, err = pcall(function()
            ApplyLayerTheme(key)
            if DungeonsForeverDB.libHUI then DungeonsForeverDB.libHUI.colorTheme = key end
            RunThemeHooks(ns.hui.__themeCleanup)
            ns.hui.RefreshSkin()
            if ns.hui.RefreshFontObjects then ns.hui.RefreshFontObjects() end
            RunThemeHooks(ns.hui.__themeListeners)
            local newAccentHex = ns.hui.TextHex(ns.g1 or "00FF00", "accent")
            ns.hui.RecolorAllThemeText(prevAccentHex, newAccentHex, prevR, prevG, prevB)
        end)
        if not ok then
            pcall(function()
                ApplyLayerTheme(prevKey)
                if DungeonsForeverDB.libHUI then DungeonsForeverDB.libHUI.colorTheme = prevKey end
                RunThemeHooks(ns.hui.__themeCleanup)
                ns.hui.RefreshSkin()
                if ns.hui.RefreshFontObjects then ns.hui.RefreshFontObjects() end
                RunThemeHooks(ns.hui.__themeListeners)
            end)
            print((_G.DF_NS.VisualComp.Code("ff6b6b") .. "DungeonsForever|r " .. ns.TR("主题切换失败，已还原：")) .. tostring(err))
        end
        ns.hui.__themeSwitching = nil
        return ok
    end

    ns.hui.__scopeAccentHex = ns.hui.__scopeAccentHex or {}
    ns.hui.__scopeAccentRGB = ns.hui.__scopeAccentRGB or {}
    local function ScopeAccentOf(key)
        local p = key and ns.hui.palette and ns.hui.palette[key]
        local ac = (p and p.accent) or ACCENT_GREEN
        local rgb = { _G.DF_NS.VisualComp.RGB(ac[1], ac[2], ac[3]) }
        return _G.DF_NS.VisualComp.Hex6(ac[1], ac[2], ac[3]), rgb
    end
    local function CollectSkinFrames(root, out)
        if not root or not root.GetChildren then return end
        if root.__huiRepaints or root.__huiRepaint then out[#out + 1] = root end
        local children = { root:GetChildren() }
        for i = 1, #children do CollectSkinFrames(children[i], out) end
    end
    local function InFrameTree(f, root)
        while f do
            if f == root then return true end
            f = f.GetParent and f:GetParent() or nil
        end
        return false
    end
    local function RecolorTextUnder(root, prevList, prevRGBs, newHex)
        if not root or not root.GetRegions then return end
        local function walk(f)
            if not f or not f.GetRegions then return end
            local regions = { f:GetRegions() }
            for i = 1, #regions do
                local r = regions[i]
                if r and r.GetObjectType and r:GetObjectType() == "FontString" then
                    local t = r:GetText()
                    if t then
                        local changed
                        for _, prevHex in ipairs(prevList) do
                            if prevHex ~= newHex and t:lower():find("|cff" .. prevHex, 1, true) then
                                local hexClass = ""
                                for j = 1, #prevHex do
                                    local ch = prevHex:sub(j, j)
                                    hexClass = hexClass .. "[" .. ch:upper() .. ch:lower() .. "]"
                                end
                                t = t:gsub("%|c[fF][fF]" .. hexClass, "|cff" .. newHex)
                                changed = true
                            end
                        end
                        if changed then r:SetText(t) end
                    end
                    if prevRGBs then
                        local cr, cg, cb = r:GetTextColor()
                        if cr then
                            for _, pc in ipairs(prevRGBs) do
                                local near = math.abs(cr - pc[1]) < 0.02
                                    and math.abs(cg - pc[2]) < 0.02 and math.abs(cb - pc[3]) < 0.02
                                if pc and near then
                                    r:SetTextColor(_G.DF_NS.VisualComp.RGB(ns.hui.ACCENT[1], ns.hui.ACCENT[2], ns.hui.ACCENT[3]))
                                    break
                                end
                            end
                        end
                    end
                end
            end
            local children = { f:GetChildren() }
            for i = 1, #children do walk(children[i]) end
        end
        walk(root)
    end

    function ns.WithColorThemeScope(scope, fn, ...)
        local global = DungeonsForeverDB.libHUI and DungeonsForeverDB.libHUI.colorTheme or nil
        local key = ns.GetWindowColorTheme and ns.GetWindowColorTheme(scope) or global
        if key == global then return fn(...) end
        if key ~= nil and not (ns.hui.palette and ns.hui.palette[key]) then return fn(...) end
        if ns.GetWindowTheme and ns.GetWindowTheme(scope) ~= "hui" then return fn(...) end
        local saved = {}
        for k, v in pairs(ns.hui.layer) do
            saved[k] = { v[1], v[2], v[3], v[4] }
        end
        local savedAccent = { ns.hui.ACCENT[1], ns.hui.ACCENT[2], ns.hui.ACCENT[3] }
        local savedHuiAccent = { HUI_ACCENT[1], HUI_ACCENT[2], HUI_ACCENT[3] }
        local savedKey = DungeonsForeverDB.libHUI and DungeonsForeverDB.libHUI.colorTheme or nil
        if DungeonsForeverDB.libHUI then DungeonsForeverDB.libHUI.colorTheme = key end
        ApplyLayerTheme(key)
        local scopeHex, scopeRGB = ScopeAccentOf(key)
        ns.hui.__scopeAccentHex[scope] = scopeHex
        ns.hui.__scopeAccentRGB[scope] = scopeRGB
        local ok, result = pcall(fn, ...)
        for k, v in pairs(saved) do
            local dst = ns.hui.layer[k]
            dst[1], dst[2], dst[3], dst[4] = v[1], v[2], v[3], v[4]
        end
        ns.hui.ACCENT[1], ns.hui.ACCENT[2], ns.hui.ACCENT[3] = savedAccent[1], savedAccent[2], savedAccent[3]
        HUI_ACCENT[1], HUI_ACCENT[2], HUI_ACCENT[3] = savedHuiAccent[1], savedHuiAccent[2], savedHuiAccent[3]
        if DungeonsForeverDB.libHUI then DungeonsForeverDB.libHUI.colorTheme = savedKey end
        if not ok then
            error(result, 0)
        end
        return result
    end

    function ns.hui.RefreshColorThemeScope(scope, ...)
        local roots = {}
        for i = 1, select("#", ...) do
            local r = select(i, ...)
            if r and r.GetChildren then roots[#roots + 1] = r end
        end
        if #roots == 0 then return end
        if not ns.GetWindowColorTheme then return end
        if ns.GetWindowTheme and ns.GetWindowTheme(scope) ~= "hui" then return end
        local globalKey = DungeonsForeverDB.libHUI and DungeonsForeverDB.libHUI.colorTheme or nil
        local key = ns.GetWindowColorTheme(scope)
        if key ~= nil and not (ns.hui.palette and ns.hui.palette[key]) then return end
        local prevGlobalHex, prevGlobalRGB = ScopeAccentOf(globalKey)
        local prevScopeHex, prevScopeRGB = ns.hui.__scopeAccentHex[scope], ns.hui.__scopeAccentRGB[scope]
        local needSwap = key ~= globalKey
        local saved, savedAccent, savedHuiAccent, savedKey
        if needSwap then
            saved = {}
            for k, v in pairs(ns.hui.layer) do
                saved[k] = { v[1], v[2], v[3], v[4] }
            end
            savedAccent = { ns.hui.ACCENT[1], ns.hui.ACCENT[2], ns.hui.ACCENT[3] }
            savedHuiAccent = { HUI_ACCENT[1], HUI_ACCENT[2], HUI_ACCENT[3] }
            savedKey = DungeonsForeverDB.libHUI and DungeonsForeverDB.libHUI.colorTheme or nil
            if DungeonsForeverDB.libHUI then DungeonsForeverDB.libHUI.colorTheme = key end
            ApplyLayerTheme(key)
        end
        for _, root in ipairs(roots) do
            local frames = {}
            CollectSkinFrames(root, frames)
            for _, f in ipairs(frames) do
                if f.__huiRepaints then
                    for _, fn in ipairs(f.__huiRepaints) do pcall(fn) end
                elseif f.__huiRepaint then
                    pcall(f.__huiRepaint, f)
                end
            end
            for fs, list in pairs(ns.hui.__textRepaints) do
                if fs and InFrameTree(fs, root) then
                    for _, apply in ipairs(list) do pcall(apply) end
                end
            end
        end
        if needSwap then
            for k, v in pairs(saved) do
                local dst = ns.hui.layer[k]
                dst[1], dst[2], dst[3], dst[4] = v[1], v[2], v[3], v[4]
            end
            ns.hui.ACCENT[1], ns.hui.ACCENT[2], ns.hui.ACCENT[3] = savedAccent[1], savedAccent[2], savedAccent[3]
            HUI_ACCENT[1], HUI_ACCENT[2], HUI_ACCENT[3] = savedHuiAccent[1], savedHuiAccent[2], savedHuiAccent[3]
            if DungeonsForeverDB.libHUI then DungeonsForeverDB.libHUI.colorTheme = savedKey end
        end
        local newHex, newRGB = ScopeAccentOf(key)
        local prevList = { prevGlobalHex }
        local prevRGBs = { prevGlobalRGB }
        if prevScopeHex and prevScopeHex ~= prevGlobalHex then
            prevList[#prevList + 1] = prevScopeHex
            prevRGBs[#prevRGBs + 1] = prevScopeRGB
        end
        for _, root in ipairs(roots) do
            RecolorTextUnder(root, prevList, prevRGBs, newHex)
        end
        ns.hui.__scopeAccentHex[scope] = newHex
        ns.hui.__scopeAccentRGB[scope] = newRGB
    end
    ns.hui.__skinRegistry = ns.hui.__skinRegistry or setmetatable({}, { __mode = "k" })
    function ns.hui.AddRepaint(f, fn)
        if not f then return end
        f.__huiRepaints = f.__huiRepaints or {}
        tinsert(f.__huiRepaints, fn)
        ns.hui.__skinRegistry[f] = true
    end
    function ns.hui.RefreshSkin()
        for f in pairs(ns.hui.__skinRegistry) do
            local reps = f.__huiRepaints
            if reps then
                local alive = true
                for _, fn in ipairs(reps) do
                    local ok, _ = pcall(fn)
                    if not ok then alive = false; break end
                end
                if not alive then ns.hui.__skinRegistry[f] = nil end
            elseif f.__huiRepaint then
                local ok, _ = pcall(f.__huiRepaint, f)
                if not ok then ns.hui.__skinRegistry[f] = nil end
            end
        end
        for fs, list in pairs(ns.hui.__textRepaints) do
            for _, apply in ipairs(list) do pcall(apply) end
        end
    end

    ns.hui.__textRepaints = ns.hui.__textRepaints or setmetatable({}, { __mode = "k" })
    local function themeTextRegister(fs, apply)
        apply()
        local list = ns.hui.__textRepaints[fs] or {}
        list[#list + 1] = apply
        ns.hui.__textRepaints[fs] = list
    end
    function ns.hui.SetThemeText(fs, fn)
        if not fs then return end
        themeTextRegister(fs, function() fs:SetText(fn()) end)
    end
    function ns.hui.SetThemeTextColor(fs, level)
        if not fs then return end
        themeTextRegister(fs, function()
            local c = (level == "accent") and ns.hui.ACCENT or ns.hui.TEXT[level or 1]
            fs:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
        end)
    end

    ns.hui.__themeRecolorRoots = ns.hui.__themeRecolorRoots or {}
    function ns.hui.AddRecolorRoot(f)
        if f then ns.hui.__themeRecolorRoots[f] = true end
    end
    function ns.hui.RecolorAllThemeText(prevHex, newHex, prevR, prevG, prevB)
        if not prevHex or not newHex or prevHex == newHex then return end
        prevHex = prevHex:lower()
        local hexClass = ""
        for i = 1, #prevHex do
            local ch = prevHex:sub(i, i)
            hexClass = hexClass .. "[" .. ch:upper() .. ch:lower() .. "]"
        end
        local ph = "%|c[fF][fF]" .. hexClass
        local pr, pg, pb
        if prevR then pr, pg, pb = _G.DF_NS.VisualComp.RGB(prevR, prevG, prevB) end
        local function walk(f)
            if not f or not f.GetRegions then return end
            local regions = { f:GetRegions() }
            for i = 1, #regions do
                local r = regions[i]
                if r and r.GetObjectType and r:GetObjectType() == "FontString" then
                    local t = r:GetText()
                    if t and t:lower():find("|cff" .. prevHex, 1, true) then
                        r:SetText(t:gsub(ph, "|cff" .. newHex))
                    end
                    if pr then
                        local cr, cg, cb = r:GetTextColor()
                        if cr and math.abs(cr - pr) < 0.02 and math.abs(cg - pg) < 0.02 and math.abs(cb - pb) < 0.02 then
                            r:SetTextColor(_G.DF_NS.VisualComp.RGB(ns.hui.ACCENT[1], ns.hui.ACCENT[2], ns.hui.ACCENT[3]))
                        end
                    end
                end
            end
            local children = { f:GetChildren() }
            for i = 1, #children do walk(children[i]) end
        end
        local roots = {}
        if ns.MainFrame then roots[#roots + 1] = ns.MainFrame end
        if ns.FBMainFrame and ns.FBMainFrame ~= ns.MainFrame then roots[#roots + 1] = ns.FBMainFrame end
        for f in pairs(ns.hui.__themeRecolorRoots) do roots[#roots + 1] = f end
        for i = 1, #roots do walk(roots[i]) end
    end

    ns.hui.__themeListeners = ns.hui.__themeListeners or {}
    function ns.hui.OnThemeChange(fn)
        if type(fn) == "function" then tinsert(ns.hui.__themeListeners, fn) end
    end

    local function Paint(tex, color)
        tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3]))
        tex:SetAlpha(color[4] or 1)
    end

    local function Mul(c, k)
        return { math.min(1, c[1] * k), math.min(1, c[2] * k), math.min(1, c[3] * k), 1 }
    end

    local function Blend(a, b, t)
        return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t, 1 }
    end

    local function GradCapsule(pieces, gradFn, base)
        if not pieces or not gradFn then return end
        local top, bot = gradFn(base or pieces.__huiBaseCap)
        if not top or not bot then return end
        local f = pieces.__huiFrame
        local cs = pieces.__huiCorner or 6
        local h = (f and f.GetHeight and f:GetHeight()) or 0
        local k = (h > cs * 2) and (cs / h) or 0.25
        for i = 1, 7 do
            local tex = pieces[i]
            if tex then
                local y0, y1
                if i == 3 or i == 4 or i == 6 then
                    y0, y1 = 1 - k, 1
                elseif i == 7 then
                    y0, y1 = k, 1 - k
                else
                    y0, y1 = 0, k
                end
                local c0 = Blend(top, bot, y0)
                local c1 = Blend(top, bot, y1)
                tex:SetGradient("VERTICAL", CreateColor(_G.DF_NS.VisualComp.RGB(c1[1], c1[2], c1[3])), CreateColor(_G.DF_NS.VisualComp.RGB(c0[1], c0[2], c0[3])))
                tex:SetAlpha(1)
            end
        end
    end

    local function GradNorm(base)
        return Mul(base, 1.18), Mul(base, 0.77)
    end

    local function GradHover(base)
        local c = ns.hui.layer.L4 or base
        return Mul(c, 1.16), Mul(c, 0.79)
    end

    local function GradPress(base)
        local c = ns.hui.layer.L5 or base
        return Mul(c, 0.84), Mul(c, 0.57)
    end

    local function GradSel()
        local mix = Blend(ns.hui.layer.L2, ns.hui.layer.ACCENT, 0.28)
        return Mul(mix, 1.17), Mul(mix, 0.86)
    end

    local function ButtonBase(bt)
        return ns.hui.layer[bt.__huiBaseLv or "L2"] or ns.hui.layer.L2
    end

    local function SetRing(bt, k)
        local ring = bt.__ring
        local cov = bt.__ringCover
        if not ring and not cov then return end
        local c = type(k) == "table" and k or Mul(C_CTRL_BORDER, k)
        if ring then
            for _, tex in ipairs(ring) do
                tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
            end
        end
        if cov then
            for _, tex in ipairs(cov) do
                tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
            end
        end
    end

    local function SetVeil(bt, on)
        local veil = bt.__huiVeil
        if not veil then return end
        for _, tex in ipairs(veil) do tex:SetShown(on) end
    end

    local function ShiftContent(bt, dy)
        if dy < 0 then
            if bt.__huiPressShift then return end
            local snap = {}
            bt.__huiPressShift = snap
            for _, r in ipairs({ bt:GetRegions() }) do
                if not r.__huiPiece and not r.__huiCap and not r.__huiBorderStrip then
                    local n = r:GetNumPoints() or 0
                    if n > 0 and n < 2 and (r.GetObjectType and r:GetObjectType() ~= "FontString") then
                        local p, rel, rp, x, y = r:GetPoint(1)
                        snap[r] = { p, rel, rp, x, y }
                        r:ClearAllPoints()
                        r:SetPoint(p, rel, rp, x, y + dy)
                    end
                end
            end
        else
            local snap = bt.__huiPressShift
            if not snap then return end
            for r, q in pairs(snap) do
                r:ClearAllPoints()
                r:SetPoint(q[1], q[2], q[3], q[4], q[5])
            end
            bt.__huiPressShift = nil
        end
    end

    local function PaintState(bt)
        if skin and bt and bt.__dfLook then
            skin.Refresh(bt)
            if skin.IsActive() and bt.__dfLook.applied then return end
        end
        if not bt or not bt.__huiAction or not bt.__huiCap or bt.__huiFrameless then return end
        if not bt:IsEnabled() then
            GradCapsule(bt.__huiCap, GradNorm, ButtonBase(bt))
            SetRing(bt, 1.00)
            SetVeil(bt, false)
            return
        end
        if bt.__huiPress then
            GradCapsule(bt.__huiCap, GradPress, ButtonBase(bt))
            SetRing(bt, 1.50)
            SetVeil(bt, true)
            return
        end
        SetVeil(bt, false)
        if bt.__huiSelected then
            if bt.__huiKind == "ghost" then
                GradCapsule(bt.__huiCap, GradNorm, ButtonBase(bt))
                SetRing(bt, 1.25)
            elseif bt.__huiKind == "tab" then
                GradCapsule(bt.__huiCap, GradSel, ButtonBase(bt))
                SetRing(bt, ns.hui.ACCENT)
            else
                GradCapsule(bt.__huiCap, GradSel, ButtonBase(bt))
                SetRing(bt, ns.hui.ACCENT)
            end
            return
        end
        if bt.__huiHover then
            GradCapsule(bt.__huiCap, GradHover, ButtonBase(bt))
            SetRing(bt, 1.25)
            return
        end
        GradCapsule(bt.__huiCap, GradNorm, ButtonBase(bt))
        SetRing(bt, 1.00)
    end

    local function BuildCapsule(f, cornerSize, color, inset, sub, gradFn)
        local ins = inset or 0
        local sl = sub or 0

        local snapR = SnapCornerR(cornerSize)
        local cornerTex = GLASS_FILL_TEX .. snapR
        local tl = f:CreateTexture(nil, "BACKGROUND", nil, sl)
        tl:SetTexture(cornerTex)
        tl:SetTexCoord(CornerQuadUV("TOPLEFT", snapR))
        tl:SetSize(cornerSize, cornerSize)
        tl:SetPoint("TOPLEFT", f, "TOPLEFT", ins, -ins)
        Paint(tl, color)

        local tr = f:CreateTexture(nil, "BACKGROUND", nil, sl)
        tr:SetTexture(cornerTex)
        tr:SetTexCoord(CornerQuadUV("TOPRIGHT", snapR))
        tr:SetSize(cornerSize, cornerSize)
        tr:SetPoint("TOPRIGHT", f, "TOPRIGHT", -ins, -ins)
        Paint(tr, color)

        local bl = f:CreateTexture(nil, "BACKGROUND", nil, sl)
        bl:SetTexture(cornerTex)
        bl:SetTexCoord(CornerQuadUV("BOTTOMLEFT", snapR))
        bl:SetSize(cornerSize, cornerSize)
        bl:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", ins, ins)
        Paint(bl, color)

        local br = f:CreateTexture(nil, "BACKGROUND", nil, sl)
        br:SetTexture(cornerTex)
        br:SetTexCoord(CornerQuadUV("BOTTOMRIGHT", snapR))
        br:SetSize(cornerSize, cornerSize)
        br:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -ins, ins)
        Paint(br, color)

        local top = f:CreateTexture(nil, "BACKGROUND", nil, sl)
        top:SetTexture("Interface/Buttons/WHITE8X8")
        Paint(top, color)
        top:SetPoint("TOPLEFT", f, "TOPLEFT", cornerSize + ins, -ins)
        top:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", -cornerSize - ins, -cornerSize - ins)
        local bottom = f:CreateTexture(nil, "BACKGROUND", nil, sl)
        bottom:SetTexture("Interface/Buttons/WHITE8X8")
        Paint(bottom, color)
        bottom:SetPoint("TOPLEFT", f, "BOTTOMLEFT", cornerSize + ins, cornerSize + ins)
        bottom:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -cornerSize - ins, ins)
        local mid = f:CreateTexture(nil, "BACKGROUND", nil, sl)
        mid:SetTexture("Interface/Buttons/WHITE8X8")
        Paint(mid, color)
        mid:SetPoint("TOPLEFT", f, "TOPLEFT", ins, -cornerSize - ins)
        mid:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -ins, cornerSize + ins)

        local pieces = {tl, tr, bl, br, top, bottom, mid}
        for _, t in ipairs(pieces) do t.__huiPiece = true end
        if gradFn then
            mid.__huiCap = true
            pieces.__huiBaseCap = color
            pieces.__huiGrad = gradFn
            pieces.__huiFrame = f
            pieces.__huiCorner = cornerSize
            GradCapsule(pieces, gradFn)
        end
        ns.hui.AddRepaint(f, function()
            if pieces.__huiRepaint then
                pieces.__huiRepaint()
                return
            end
            if pieces.__huiGrad then
                GradCapsule(pieces, pieces.__huiGrad)
            else
                for _, tex in ipairs(pieces) do
                    tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3]))
                    tex:SetAlpha(color[4] or 1)
                end
            end
        end)
        return pieces
    end

    local pixelStrips = setmetatable({}, { __mode = "k" })
    local pixelShowHooks = setmetatable({}, { __mode = "k" })
    local stripRepN, stripRepMs, stripScanN, stripRegN = 0, 0, 0, 0
    ns.hui.__stripStat = function() return stripRepN, stripRepMs, stripScanN, stripRegN end
    local function huiNow()
        if type(debugprofilestop) == "function" then return debugprofilestop() end
        if type(GetTime) == "function" then return GetTime() * 1000 end
        return 0
    end
    local function PixelStripSize(f)
        local ok, _, h = pcall(GetPhysicalScreenSize)
        if not ok or not h or h <= 0 then return 1 end
        local k = (f and f.GetEffectiveScale and f:GetEffectiveScale() or 1) * h / 768
        if not k or k <= 0 then return 1 end
        return math.max(1, math.floor(k + 0.5)) / k
    end
    local stripsApplying = false
    local function ResizeStrip(tex,s)
        if tex.__huiStripAxis == "h" then tex:SetHeight(s)
        elseif tex.__huiStripAxis == "line" then tex:SetThickness(s)
        else tex:SetWidth(s) end
    end
    local function ReapplyStripPixelsBody(frame)
        if frame then
            local list = frame.__huiStrips
            if list then
                local s, n = PixelStripSize(frame), #list
                stripScanN = stripScanN + n
                for i = 1, n do
                    local tex = list[i]
                    if tex:GetParent() == frame then
                        ResizeStrip(tex,s)
                    end
                end
                return
            end
        end
        local cnt = 0
        for tex in pairs(pixelStrips) do
            cnt = cnt + 1
            local p = tex:GetParent()
            if p and (not frame or p == frame) then
                local s = PixelStripSize(p)
                ResizeStrip(tex,s)
            end
        end
        stripScanN = stripScanN + cnt
    end
    local function ReapplyStripPixels(frame)
        if stripsApplying then return end
        stripsApplying = true
        local t0 = huiNow()
        pcall(ReapplyStripPixelsBody, frame)
        stripRepMs = stripRepMs + (huiNow() - t0)
        stripRepN = stripRepN + 1
        stripsApplying = false
    end
    local function RegisterPixelStrip(tex, axis)
        tex.__huiStripAxis = axis
        pixelStrips[tex] = true
        stripRegN = stripRegN + 1
        local p = tex:GetParent()
        if p then
            local list = p.__huiStrips
            if not list then list = {}; p.__huiStrips = list end
            list[#list + 1] = tex
            local s = PixelStripSize(p)
            ResizeStrip(tex,s)
            if not pixelShowHooks[p] then
                pixelShowHooks[p] = true
                p:HookScript("OnShow", function(self) ReapplyStripPixels(self) end)
            end
        end
    end
    do
        local ev = CreateFrame("Frame")
        ev:RegisterEvent("PLAYER_LOGIN")
        ev:SetScript("OnEvent", function()
            C_Timer.After(0, function() ReapplyStripPixels(nil) end)
        end)
        pcall(function() ev:RegisterEvent("UI_SCALE_CHANGED") end)
    end
    local BORDER_UV = {
        TOPLEFT     = { 0, 0,  0, 1,  1, 0,  1, 1 },
        TOPRIGHT    = { 1, 0,  1, 1,  0, 0,  0, 1 },
        BOTTOMLEFT  = { 0, 1,  0, 0,  1, 1,  1, 0 },
        BOTTOMRIGHT = { 1, 1,  1, 0,  0, 1,  0, 0 },
    }
    local function DrawRoundBorder(f, r, color, owner, layer, rounding, thickness, fillColor, outside, outExtra, expand)
        local ex = expand or 0
        local p = owner or f
        local alpha = color[4] or 1
        local thick = thickness or 1
        local ext = thick + (outside and (outExtra or 0) or 0)
        local shift = (outside and ext or 0) + ex
        local snapR = SnapCornerR(r)
        local pieces = {}
        local covers = {}
        local sL = not rounding or rounding == "both" or rounding == "left"
        local sR = not rounding or rounding == "both" or rounding == "right"
        local sT = rounding == "top"
        local sB = rounding == "bottom"
        local arcTL = sL or sT
        local arcTR = sR or sT
        local arcBL = sL or sB
        local arcBR = sR or sB
        local function tint(t)
            t:SetVertexColor(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3]))
            t:SetAlpha(alpha)
            pieces[#pieces + 1] = t
            return t
        end
        if thick <= 1 then
            local file = GLASS_RING_TEX .. snapR
            local q = snapR / 32
            local function corner(point)
                local t = p:CreateTexture(nil, layer or "BORDER")
                t:SetTexture(file)
                t:SetTexCoord(CornerQuadUV(point, snapR))
                t:SetSize(r, r)
                t:SetPoint(point, f, point,
                        (point:find("LEFT") and -1 or 1) * shift,
                        (point:find("TOP") and 1 or -1) * shift)
                return tint(t)
            end
            local cTL = arcTL and corner("TOPLEFT") or nil
            local cTR = arcTR and corner("TOPRIGHT") or nil
            local cBL = arcBL and corner("BOTTOMLEFT") or nil
            local cBR = arcBR and corner("BOTTOMRIGHT") or nil
            local function edgeH(top)
                local t = p:CreateTexture(nil, layer or "BORDER")
                t:SetTexture(file)
                t:SetHeight(r)
                local vp = top and "TOP" or "BOTTOM"
                local v0 = top and 0 or (1 - q)
                t:SetTexCoord(q, v0, q, v0 + q, 1 - q, v0, 1 - q, v0 + q)
                local hasL = top and arcTL or arcBL
                local hasR = top and arcTR or arcBR
                local cl = top and cTL or cBL
                local cr = top and cTR or cBR
                if hasL and cl then
                    t:SetPoint(vp .. "LEFT", cl, vp .. "RIGHT", 0, 0)
                else
                    t:SetPoint(vp .. "LEFT", f, vp .. "LEFT", 0, (top and 1 or -1) * shift)
                end
                if hasR and cr then
                    t:SetPoint(vp .. "RIGHT", cr, vp .. "LEFT", 0, 0)
                else
                    t:SetPoint(vp .. "RIGHT", f, vp .. "RIGHT", 0, (top and 1 or -1) * shift)
                end
                return tint(t)
            end
            local function edgeV(left)
                local t = p:CreateTexture(nil, layer or "BORDER")
                t:SetTexture(file)
                t:SetWidth(r)
                local hp = left and "LEFT" or "RIGHT"
                local u0 = left and 0 or (1 - q)
                t:SetTexCoord(u0, q, u0, 1 - q, u0 + q, q, u0 + q, 1 - q)
                local hasT = left and arcTL or arcTR
                local hasB = left and arcBL or arcBR
                local ct = left and cTL or cTR
                local cb = left and cBL or cBR
                if hasT and ct then
                    t:SetPoint("TOP" .. hp, ct, "BOTTOM" .. hp, 0, 0)
                else
                    t:SetPoint("TOP" .. hp, f, "TOP" .. hp, (left and -1 or 1) * shift, 0)
                end
                if hasB and cb then
                    t:SetPoint("BOTTOM" .. hp, cb, "TOP" .. hp, 0, 0)
                else
                    t:SetPoint("BOTTOM" .. hp, f, "BOTTOM" .. hp, (left and -1 or 1) * shift, 0)
                end
                return tint(t)
            end
            edgeH(true)
            edgeH(false)
            if sL or arcTL or arcBL then edgeV(true) end
            if sR or arcTR or arcBR then edgeV(false) end
            return pieces, covers
        end
        local function cornerThick(point)
            local insetSide = point:find("LEFT") and 1 or -1
            local insetVert = point:find("TOP") and -1 or 1
            local ox = -shift * insetSide
            local oy = -shift * insetVert
            local tex = GLASS_FILL_TEX .. snapR
            local outer = p:CreateTexture(nil, layer or "BORDER")
            outer:SetTexture(tex)
            outer:SetSize(r, r)
            outer:SetPoint(point, f, point, ox, oy)
            outer:SetTexCoord(CornerQuadUV(point, snapR))
            outer:SetVertexColor(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3]))
            outer:SetAlpha(alpha)
            pieces[#pieces + 1] = outer
            if r > thick then
                local inner = p:CreateTexture(nil, layer or "BORDER")
                inner:SetTexture(tex)
                inner:SetSize(r - thick, r - thick)
                inner:SetPoint(point, f, point, ox, oy)
                inner:SetTexCoord(CornerQuadUV(point, snapR))
                local fc = fillColor or color
                inner:SetVertexColor(_G.DF_NS.VisualComp.RGB(fc[1], fc[2], fc[3]))
                inner:SetAlpha(fc[4] or 1)
                covers[#covers + 1] = inner
            end
        end
        local arcInset = r - thick - (outside and (outExtra or 0) or 0) - ex
        local function hstrip(top)
            local t = p:CreateTexture(nil, layer or "BORDER")
            t:SetColorTexture(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3], 1))
            t:SetAlpha(alpha)
            t.__huiBorderStrip = true
            local vp = top and "TOP" or "BOTTOM"
            local oy = (top and 1 or -1) * shift
            t:SetPoint(vp .. "LEFT", f, vp .. "LEFT", (top and arcTL or arcBL) and arcInset or 0, oy)
            t:SetPoint(vp .. "RIGHT", f, vp .. "RIGHT", (top and arcTR or arcBR) and -arcInset or 0, oy)
            t:SetHeight(thick)
            pieces[#pieces + 1] = t
        end
        local function vstrip(left)
            local t = p:CreateTexture(nil, layer or "BORDER")
            t:SetColorTexture(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3], 1))
            t:SetAlpha(alpha)
            t.__huiBorderStrip = true
            local hp = left and "LEFT" or "RIGHT"
            local ox = (left and -1 or 1) * shift
            t:SetPoint("TOP" .. hp, f, "TOP" .. hp, ox, (left and arcTL or arcTR) and -arcInset or 0)
            t:SetPoint("BOTTOM" .. hp, f, "BOTTOM" .. hp, ox, (left and arcBL or arcBR) and arcInset or 0)
            t:SetWidth(thick)
            pieces[#pieces + 1] = t
        end
        if arcTL then cornerThick("TOPLEFT") end
        if arcTR then cornerThick("TOPRIGHT") end
        if arcBL then cornerThick("BOTTOMLEFT") end
        if arcBR then cornerThick("BOTTOMRIGHT") end
        hstrip(true)
        hstrip(false)
        if sL or arcTL or arcBL then vstrip(true) end
        if sR or arcTR or arcBR then vstrip(false) end
        return pieces, covers
    end

    local GLASS_SHADOW_TEX = "Interface/AddOns/DungeonsForever/Media/LibHUI/HUIBoxShadow"

    local function GlassZoneColor(c, zone)
        local a = c[4] or 1
        local r, g, b = c[1], c[2], c[3]
        local lum = (r + g + b) / 3
        if lum >= 0.85 and a < 0.9 then
            local ka = zone == "top" and 1.7 or zone == "bot" and 0.55 or 1.15
            return r, g, b, math.min(1, a * ka)
        end
        if skin and skin.IsActive() then return r, g, b, a end
        local k = zone == "top" and 0.05 or zone == "bot" and 0.012 or 0.028
        return r + (1 - r) * k, g + (1 - g) * k, b + (1 - b) * k, a
    end

    local function GlassPaint(tex)
        local g = tex.__huiGlass
        if not g then return end
        local c, zone = g.c, g.zone
        if zone == "grad" then
            tex:SetGradient("VERTICAL",
                CreateColor(_G.DF_NS.VisualComp.RGB(GlassZoneColor(c, "bot"))),
                CreateColor(_G.DF_NS.VisualComp.RGB(GlassZoneColor(c, "top"))))
            tex:SetAlpha(1)
        else
            local r, gg, b, a = GlassZoneColor(c, zone)
            tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(r, gg, b))
            tex:SetAlpha(a)
        end
    end

    function ns.hui.GlassPlate(f, color, zone)
        if not f or not f.CreateTexture then return nil end
        local tex = f:CreateTexture(nil, "BACKGROUND", nil, 1)
        tex:SetTexture("Interface/Buttons/WHITE8X8")
        tex:SetAllPoints()
        tex.__huiGlass = { c = color or ns.hui.layer.L2, zone = zone or "mid" }
        GlassPaint(tex)
        if ns.hui.AddRepaint then
            ns.hui.AddRepaint(f, function() GlassPaint(tex) end)
        end
        if ns.huiTheme == "hui" and ns.hui.IsMainUIFrame and ns.hui.IsMainUIFrame(f)
           and ns.hui.RegisterMainAlphaSurface then
            ns.hui.RegisterMainAlphaSurface(f, { tex })
        end
        return tex
    end

    local function BuildCardShadow(f, spread, alpha, sub, cr)
        if not f or not f.CreateTexture then return nil end
        spread = spread or 16
        cr = cr or 8
        local corner = spread + cr
        local fw, fh = f:GetWidth() or 0, f:GetHeight() or 0
        if (fw > 0 and fw < corner * 2) or (fh > 0 and fh < corner * 2) then return {} end
        local cUV = 0.375
        local coords = {
            { 0, cUV, 0, cUV }, { cUV, 1 - cUV, 0, cUV }, { 1 - cUV, 1, 0, cUV },
            { 0, cUV, cUV, 1 - cUV }, { cUV, 1 - cUV, cUV, 1 - cUV }, { 1 - cUV, 1, cUV, 1 - cUV },
            { 0, cUV, 1 - cUV, 1 }, { cUV, 1 - cUV, 1 - cUV, 1 }, { 1 - cUV, 1, 1 - cUV, 1 },
        }
        local pieces = {}
        for i = 1, 9 do
            local t = f:CreateTexture(nil, "BACKGROUND", nil, sub or -8)
            t:SetTexture(GLASS_SHADOW_TEX)
            t:SetTexCoord(unpack(coords[i]))
            t:SetVertexColor(0, 0, 0, 1)
            t:SetAlpha(alpha or 0.75)
            pieces[#pieces + 1] = t
        end
        local p = pieces
        p[1]:SetPoint("TOPLEFT", f, "TOPLEFT", -spread, spread)
        p[3]:SetPoint("TOPRIGHT", f, "TOPRIGHT", spread, spread)
        p[7]:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", -spread, -spread)
        p[9]:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", spread, -spread)
        for _, i in ipairs({ 1, 3, 7, 9 }) do p[i]:SetSize(corner, corner) end
        p[2]:SetPoint("TOPLEFT", p[1], "TOPRIGHT")
        p[2]:SetPoint("BOTTOMRIGHT", p[3], "BOTTOMLEFT")
        p[8]:SetPoint("TOPLEFT", p[7], "TOPRIGHT")
        p[8]:SetPoint("BOTTOMRIGHT", p[9], "BOTTOMLEFT")
        p[4]:SetPoint("TOPLEFT", p[1], "BOTTOMLEFT")
        p[4]:SetPoint("BOTTOMRIGHT", p[7], "TOPRIGHT")
        p[6]:SetPoint("TOPLEFT", p[3], "BOTTOMLEFT")
        p[6]:SetPoint("BOTTOMRIGHT", p[9], "TOPRIGHT")
        p[5]:SetPoint("TOPLEFT", p[1], "BOTTOMRIGHT")
        p[5]:SetPoint("BOTTOMRIGHT", p[9], "TOPLEFT")
        return pieces
    end

    local function BuildRoundedBG(f, cr, color, rounding, withBorder, borderThickness, noRepaint, borderOutside, borderOutExtra, expand)
        local e = expand or 0
        if color == nil then color = ns.hui.layer.L1
        elseif sameGray(color, L0_GRAY) then color = ns.hui.layer.L0
        elseif sameGray(color, L1_GRAY) then color = ns.hui.layer.L1
        elseif sameGray(color, L2_GRAY) or sameGray(color, L2_GRAY095) then color = ns.hui.layer.L2
        elseif sameGray(color, L3_GRAY) then color = ns.hui.layer.L3 end
        local sL = not rounding or rounding == "both" or rounding == "left"
        local sR = not rounding or rounding == "both" or rounding == "right"
        local sT = rounding == "top"
        local sB = rounding == "bottom"
        local arcTL = sL or sT
        local arcTR = sR or sT
        local arcBL = sL or sB
        local arcBR = sR or sB
        local pieces = {}
        local function add(texPath, w, h, zone)
            local tex = f:CreateTexture(nil, "BACKGROUND", nil, 1)
            tex:SetTexture(texPath)
            tex:SetSize(w or cr, h or cr)
            tex.__huiGlass = { c = color, zone = zone or "mid" }
            GlassPaint(tex)
            pieces[#pieces + 1] = tex
            return tex
        end
        local snapR = SnapCornerR(cr)
        local function addCorner(point, zone)
            local tex = add(GLASS_FILL_TEX .. snapR, nil, nil, zone)
            tex:SetTexCoord(CornerQuadUV(point, snapR))
            return tex
        end
        if arcTL then addCorner("TOPLEFT", "top"):SetPoint("TOPLEFT", f, "TOPLEFT", -e, e) end
        if arcTR then addCorner("TOPRIGHT", "top"):SetPoint("TOPRIGHT", f, "TOPRIGHT", e, e) end
        if arcBL then addCorner("BOTTOMLEFT", "bot"):SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", -e, -e) end
        if arcBR then addCorner("BOTTOMRIGHT", "bot"):SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", e, -e) end
        if arcTL or arcTR then
            local ts = add("Interface/Buttons/WHITE8X8", nil, nil, "top")
            ts:SetPoint("TOPLEFT", f, "TOPLEFT", (arcTL and cr or 0) - e, e)
            ts:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", (arcTR and -cr or 0) + e, -cr + e)
        end
        if arcBL or arcBR then
            local bs = add("Interface/Buttons/WHITE8X8", nil, nil, "bot")
            bs:SetPoint("TOPLEFT", f, "BOTTOMLEFT", (arcBL and cr or 0) - e, cr - e)
            bs:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", (arcBR and -cr or 0) + e, -e)
        end
        if arcTL or arcBL then
            local ls = add("Interface/Buttons/WHITE8X8", nil, nil, "grad")
            ls:SetPoint("TOPLEFT", f, "TOPLEFT", -e, (arcTL and -cr or 0) + e)
            ls:SetPoint("BOTTOMRIGHT", f, "BOTTOMLEFT", cr - e, (arcBL and cr or 0) - e)
        end
        if arcTR or arcBR then
            local rs = add("Interface/Buttons/WHITE8X8", nil, nil, "grad")
            rs:SetPoint("TOPRIGHT", f, "TOPRIGHT", e, (arcTR and -cr or 0) + e)
            rs:SetPoint("BOTTOMLEFT", f, "BOTTOMRIGHT", -cr + e, (arcBR and cr or 0) - e)
        end
        local insetL = (arcTL or arcBL) and cr or 0
        local insetR = (arcTR or arcBR) and cr or 0
        local insetT = (arcTL or arcTR) and cr or 0
        local insetB = (arcBL or arcBR) and cr or 0
        local rect = add("Interface/Buttons/WHITE8X8", nil, nil, "grad")
        rect:SetPoint("TOPLEFT", f, "TOPLEFT", insetL - e, -insetT + e)
        rect:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -insetR + e, insetB - e)
        if not noRepaint then
            ns.hui.AddRepaint(f, function()
                for _, tex in ipairs(pieces) do
                    GlassPaint(tex)
                end
            end)
        end
        if not noRepaint and ns.huiTheme == "hui" and ns.hui.RegisterMainAlphaSurface and ns.hui.IsMainUIFrame(f) then
            ns.hui.RegisterMainAlphaSurface(f, pieces)
        end
        if withBorder then
            local border, covers = DrawRoundBorder(f, cr, C_CARD_BORDER, f, "BORDER", rounding, borderThickness, color, borderOutside, borderOutExtra, expand)
            if skin and not noRepaint and color == ns.hui.layer.L2 then f.__dfFieldBorder = border end
            return pieces, border, covers
        end
        return pieces
    end
    ns.hui.BuildRoundedBG = BuildRoundedBG
    ns.hui.GlassZoneColor = GlassZoneColor
    ns.hui.BuildCardShadow = BuildCardShadow
    ns.hui.BuildCapsule = BuildCapsule
    ns.hui.GlassPaint = GlassPaint

    local ROW_SEL_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\DF_RowSelGrad"

    function ns.hui.PaintRowSelect(f, on, tex)
        if not f or not f.__huiCard then return false end
        local t = f.__huiRowSelTex
        if not t then
            t = f:CreateTexture(nil, "BACKGROUND", nil, 7)
            t:SetAllPoints()
            t:Hide()
            f.__huiRowSelTex = t
        end
        if not f.__huiRowSelRepaint then
            f.__huiRowSelRepaint = true
            ns.hui.AddRepaint(f, function()
                local tx = f.__huiRowSelTex
                local sel = tx and tx:IsShown()
                local ac = ns.hui.ACCENT
                if not sel and tx and tx.__dfRow and skin and not skin.IsActive() then skin.RowSelection(tx) end
                if sel and tx and not (skin and skin.RowSelection(tx)) then
                    tx:SetVertexColor(_G.DF_NS.VisualComp.RGB(ac[1], ac[2], ac[3], 1))
                end
                local bpl = f.__huiCard
                if bpl and bpl.border then
                    local col = sel and ac or C_CARD_BORDER
                    local al = sel and 0.95 or (C_CARD_BORDER[4] or 1)
                    for _, btx in ipairs(bpl.border) do
                        btx:SetVertexColor(_G.DF_NS.VisualComp.RGB(col[1], col[2], col[3]))
                        btx:SetAlpha(al)
                    end
                end
            end)
        end
        local key = tex or ROW_SEL_TEX
        if t.__texKey ~= key then
            if not t.__dfRow then t:SetTexture(key) end
            t.__texKey = key
        end
        on = on and true or false
        t:SetShown(on)
        if on and not (skin and skin.RowSelection(t)) then
            local ac = ns.hui.ACCENT
            t:SetVertexColor(_G.DF_NS.VisualComp.RGB(ac[1], ac[2], ac[3], 1))
        end
        local bp = f.__huiCard
        if bp.border then
            local c = on and ns.hui.ACCENT or C_CARD_BORDER
            local a = on and 0.95 or (C_CARD_BORDER[4] or 1)
            for _, tex in ipairs(bp.border) do
                tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
                tex:SetAlpha(a)
            end
        end
        return true
    end

    function ns.hui.GetMainAlpha()
        local v = tonumber(ns.options and ns.options.huiAlpha)
        if not v or v < 0 or v > 1 then v = 0.95 end
        return v
    end

    function ns.hui.MainAlphaK()
        if ns.huiTheme ~= "hui" then return 1 end
        return ns.hui.GetMainAlpha() / 0.95
    end

    local mainAlphaSurfaces = {}
    if skin then
        function ns.hui.ReleaseSkinFrame(f)
            if f.__huiStrips then
                for _,t in ipairs(f.__huiStrips) do pixelStrips[t] = nil end
                f.__huiStrips = nil
            end
            mainAlphaSurfaces[f] = nil
            ns.hui.__skinRegistry[f] = nil
        end
    end

    function ns.hui.IsMainUIFrame(f)
        if not f then return false end
        local main = ns.MainFrame
        if not main then return false end
        local cur = f
        while cur do
            if cur == main then return true end
            if cur == ns.auctionLogFrame or cur == ns.itemGuoQiFrame then return true end
            cur = cur:GetParent()
        end
        return false
    end

    function ns.hui.ApplyMainAlpha()
        local k = ns.hui.GetMainAlpha() / 0.95
        for _, entry in pairs(mainAlphaSurfaces) do
            for _, pieces in ipairs(entry.pieces) do
                for _, tex in ipairs(pieces) do
                    tex:SetAlpha((tex.__huiMainBaseA or 1) * k)
                end
            end
            for _, fn in ipairs(entry.multipliers or {}) do
                fn(k)
            end
        end
    end

    function ns.hui.RegisterMainAlphaSurface(frame, pieces)
        if not frame or not pieces or not ns.hui.AddRepaint then return end
        local entry = mainAlphaSurfaces[frame]
        if not entry then
            entry = { pieces = {}, multipliers = {} }
            mainAlphaSurfaces[frame] = entry
            function entry.Reassert()
                local k = ns.hui.GetMainAlpha() / 0.95
                for _, pl in ipairs(entry.pieces) do
                    for _, tex in ipairs(pl) do
                        tex:SetAlpha((tex.__huiMainBaseA or 1) * k)
                    end
                end
                for _, fn in ipairs(entry.multipliers) do
                    fn(k)
                end
            end
            ns.hui.AddRepaint(frame, entry.Reassert)
            frame:HookScript("OnShow", entry.Reassert)
        end
        entry.pieces[#entry.pieces + 1] = pieces
        for _, tex in ipairs(pieces) do
            if not tex.__huiMainBaseA then
                tex.__huiMainBaseA = tex:GetAlpha() or 1
            end
        end
        entry.Reassert()
    end

    function ns.hui.RegisterMainAlphaMultiplier(frame, fn)
        if not frame or not fn then return end
        local entry = mainAlphaSurfaces[frame]
        if not entry then
            entry = { pieces = {}, multipliers = {} }
            mainAlphaSurfaces[frame] = entry
            function entry.Reassert()
                local k = ns.hui.GetMainAlpha() / 0.95
                for _, pl in ipairs(entry.pieces) do
                    for _, tex in ipairs(pl) do
                        tex:SetAlpha((tex.__huiMainBaseA or 1) * k)
                    end
                end
                for _, f2 in ipairs(entry.multipliers) do
                    f2(k)
                end
            end
            ns.hui.AddRepaint(frame, entry.Reassert)
            frame:HookScript("OnShow", entry.Reassert)
        end
        entry.multipliers[#entry.multipliers + 1] = fn
        entry.Reassert()
    end

    function ns.hui.SkinShadow(f, spread, alpha, cr)
        if not f or not f.CreateTexture then return nil end
        if f.__huiShadow then return f.__huiShadow end
        local pieces = BuildCardShadow(f, spread or 16, alpha or 0.65, -8, cr or 8)
        if not pieces then return nil end
        f.__huiShadow = pieces
        if ns.hui.RegisterMainAlphaSurface and ns.hui.IsMainUIFrame(f) then
            ns.hui.RegisterMainAlphaSurface(f, pieces)
        end
        return pieces
    end

    function ns.hui.SkinPopup(f, cr, rounding, color, borderThickness, noBorder, borderOutside, borderOutExtra, expand, noAlpha)
        if ns.huiTheme ~= "hui" or not f then return end
        color = color or ns.hui.layer.L1
        if sameGray(color, L1_GRAY) then color = ns.hui.layer.L1
        elseif sameGray(color, L2_GRAY) or sameGray(color, L2_GRAY095) then color = ns.hui.layer.L2
        elseif sameGray(color, L3_GRAY) then color = ns.hui.layer.L3 end
        if f.SetBackdropColor then
            f:SetBackdropColor(0, 0, 0, 0)
        end
        if f.SetBackdropBorderColor then
            f:SetBackdropBorderColor(0, 0, 0, 0)
        end
        local pieces, borderPieces, coverPieces = BuildRoundedBG(f, cr or 8, color, rounding or "both", not noBorder, borderThickness, nil, borderOutside, borderOutExtra, expand)
        f.__huiBorderPieces = borderPieces
        local shadowPieces
        if f:GetParent() == UIParent then
            shadowPieces = ns.hui.SkinShadow(f, nil, nil, cr or 8)
        end
        local function repaintFill()
            local look = f.__dfLook
            local masked = look and look.applied and (look.role == "window" or look.role == "hudWindow" or look.role == "menu")
            for _, tex in ipairs(pieces) do
                if not masked then tex:Show() end
                GlassPaint(tex)
            end
            for _, tex in ipairs(coverPieces or {}) do
                if not (f.__dfLook and f.__dfLook.applied) then tex:Show() end
                tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3]))
                tex:SetAlpha(color[4])
            end
        end
        local function repaintBorder()
            if not borderPieces then return end
            for _, tex in ipairs(borderPieces) do
                if not (f.__dfLook and f.__dfLook.applied) then tex:Show() end
                tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(C_CARD_BORDER[1], C_CARD_BORDER[2], C_CARD_BORDER[3]))
                tex:SetAlpha(C_CARD_BORDER[4])
            end
        end
        ns.hui.AddRepaint(f, repaintFill)
        ns.hui.AddRepaint(f, repaintBorder)
        f:HookScript("OnShow", function(frame)
            repaintFill()
            repaintBorder()
        end)
        if skin and not noBorder then
            if f:GetParent() == UIParent then f.__dfWindowFill = pieces end
            skin.Register(f, "panel")
            skin.Suppress(f, borderPieces, coverPieces)
        end
        if not noAlpha and ns.hui.RegisterMainAlphaSurface then
            local reg = { unpack(pieces) }
            for _, tex in ipairs(coverPieces or {}) do
                reg[#reg + 1] = tex
            end
            for _, tex in ipairs(shadowPieces or {}) do
                reg[#reg + 1] = tex
            end
            ns.hui.RegisterMainAlphaSurface(f, reg)
            local entry = mainAlphaSurfaces[f]
            if entry then
                tinsert(f.__huiRepaints, entry.Reassert)
                f:HookScript("OnShow", entry.Reassert)
            end
        end
        return pieces
    end

    local menuPopup = nil
    local menuOwner = nil
    local subPopup = nil
    local subOwner = nil

    local function closeMenuTip(popup)
        local row = popup.__dfTipRow
        if not row then return end
        local tip = _G.GameTooltip
        if tip:GetOwner() == row then tip:Hide() end
        popup.__dfTipRow = nil
    end

    local function fitMenu(popup, native)
        if not (popup and popup.__dfFits) then return end
        closeMenuTip(popup)
        for _,v in ipairs(popup.__dfFits) do
            v.row:SetPoint("TOPLEFT", popup, "TOPLEFT", native and v.left or v.x, v.y)
            v.row:SetWidth(native and v.width or v.orig)
            if native then
                skin.FitLabel(v.fs, v.width - v.inset, v.size, 11)
            else
                v.fs:SetWidth(0)
                v.fs:SetWordWrap(true)
                v.fs:SetFont(ns.FONT, v.size, "")
            end
        end
    end

    if skin then
        skin.OnChange(function(native)
            fitMenu(menuPopup, native)
            fitMenu(subPopup, native)
        end)
    end

    local function HideSubDFMenu()
        if subPopup then
            closeMenuTip(subPopup)
            if skin then skin.DetachTree(subPopup) end
            subPopup:Hide()
            subPopup:SetParent(nil)
        end
        subPopup = nil
        subOwner = nil
    end

    local function HideDFMenu()
        HideSubDFMenu()
        if menuPopup then
            closeMenuTip(menuPopup)
            if skin then skin.MenuOpen(menuOwner,false); skin.DetachTree(menuPopup) end
            menuPopup:Hide()
            menuPopup:SetParent(nil)
        end
        menuPopup = nil
        menuOwner = nil
    end

    function ns.hui.HideHandbookMenu(root)
        if skin and skin.IsActive() and menuPopup and skin.InHandbook(menuOwner,root) then HideDFMenu() end
    end

    local function MenuParseColor(c)
        if type(c) == "table" and c[1] then
            return c[1], c[2], c[3], c[4] or 1
        end
        if type(c) == "string" and #c >= 10 and c:sub(1, 2) == "|c" then
            local r = tonumber(c:sub(5, 6), 16)
            local g = tonumber(c:sub(7, 8), 16)
            local b = tonumber(c:sub(9, 10), 16)
            if r and g and b then
                return r / 255, g / 255, b / 255, 1
            end
        end
        return nil
    end

    local MENU_EV = CreateFrame("Frame", nil, UIParent)
    MENU_EV:Hide()
    MENU_EV:RegisterEvent("GLOBAL_MOUSE_DOWN")
    MENU_EV:SetScript("OnEvent", function()
        if not (menuPopup and menuPopup:IsShown()) then return end
        if menuPopup:IsMouseOver() then return end
        if subPopup and subPopup:IsShown() and subPopup:IsMouseOver() then return end
        if menuOwner and menuOwner.IsMouseOver and menuOwner:IsMouseOver() then return end
        HideDFMenu()
    end)

    function ns.hui.HideDFMenu()
        HideDFMenu()
    end

    local function BuildMenu(items, opts)
        local popup = CreateFrame("Frame", nil, UIParent)
        popup:SetFrameStrata("FULLSCREEN_DIALOG")
        popup:SetToplevel(true)
        popup:SetClampedToScreen(true)
        popup:EnableMouse(true)

        local rowH = 24
        local owner = opts.owner or opts.anchor
        local themed = skin and (skin.InHandbook(owner) or (skin.settings and skin.InHandbook(owner,skin.settings)))
        if skin and opts.rightOf and opts.rightOf.__dfLook and opts.rightOf.__dfLook.role=="menu" then themed = true end
        local fsSz = tonumber(opts.fs) or 14
        if fsSz < 14 then fsSz = 14 end
        local padX = 12
        local iconSz = 18
        local iconGap = 6
        local chkSz = 16
        local chkGap = 7
        local starW = 20
        local columns = tonumber(opts.columns) or 1
        if columns < 1 then columns = 1 end
        if columns > #items then columns = math.max(1, #items) end
        local measure = popup:CreateFontString(nil, "OVERLAY")
        measure:SetFont(ns.FONT, fsSz, "")
        local widths = {}
        for i = 1, #items do
            local it = items[i]
            measure:SetText(it.text or "")
            local mw = measure:GetStringWidth()
            if type(mw) ~= "number" then mw = 0 end
            local w = mw + padX * 2
            if it.swatch then w = w + 14 + 7 end
            if it.icon then w = w + (it.iconSize or iconSz) + iconGap end
            if it.checked ~= nil then w = w + chkSz + chkGap end
            if it.sub then w = w + 24 end
            if it.star then w = w + starW end
            widths[i] = w
        end
        local rowsPerCol = math.ceil(#items / columns)
        local colW = {}
        for c = 1, columns do colW[c] = 0 end
        for i = 1, #items do
            local c = math.floor((i - 1) / rowsPerCol) + 1
            if c > columns then c = columns end
            if widths[i] > colW[c] then colW[c] = widths[i] end
        end
        local colGap = 14
        local totalW = 0
        for c = 1, columns do
            totalW = totalW + colW[c]
            if c > 1 then totalW = totalW + colGap end
        end
        local widthCap = tonumber(opts.maxWidth) or (columns > 1 and 760 or 360)
        local fitted, left
        if themed and totalW + 6 > math.max(120, widthCap) then
            local available = math.max(120, widthCap) - 6 - colGap * (columns - 1)
            fitted, left = {}, {}
            local sorted = {unpack(colW)}
            table.sort(sorted)
            local limit = 0
            for c,w in ipairs(sorted) do
                limit = math.floor(available / (columns - c + 1))
                if w >= limit then break end
                available = available - w
            end
            local x = 1
            for c,w in ipairs(colW) do
                fitted[c], left[c] = math.min(w, limit), x
                x = x + fitted[c] + colGap
            end
            popup.__dfFits = {}
        end
        totalW = math.max(120, math.min(totalW + 6, widthCap))
        if columns == 1 then colW[1] = totalW end
        popup:SetSize(totalW, rowsPerCol * rowH + 2)

        local L5 = ns.hui.layer.L5
        local function colRowOf(i)
            local c = math.floor((i - 1) / rowsPerCol) + 1
            if c > columns then c = columns end
            return c, (i - 1) % rowsPerCol
        end
        local function colX(c)
            local x = 1
            for k = 1, c - 1 do x = x + colW[k] + colGap end
            return x
        end
        for i = 1, #items do
            local it = items[i]
            local c, r = colRowOf(i)
            local row = CreateFrame("Button", nil, popup)
            row:SetSize(colW[c] - 2, rowH)
            row:SetPoint("TOPLEFT", popup, "TOPLEFT", colX(c), -1 - r * rowH)
            local hl = row:CreateTexture(nil, "BACKGROUND")
            hl:SetAllPoints()
            hl:SetColorTexture(0, 0, 0, 0)
            local hlCol = it.hlColor
            local selected = it.selected and true or false
            local function PaintHl(hot)
                if fitted and row.__dfLook and skin.IsActive() then
                    local label = row.__dfLook.caption
                    if hot and label:IsTruncated() then
                        popup.__dfTipRow = row
                        local tip = _G.GameTooltip
                        tip:SetOwner(row, "ANCHOR_RIGHT")
                        tip:SetText(label:GetText(), 1, 1, 1, nil, true)
                        tip:Show()
                    elseif popup.__dfTipRow == row then
                        closeMenuTip(popup)
                    end
                end
                if hlCol then
                    if hot then
                        hl:SetColorTexture(_G.DF_NS.VisualComp.RGB(hlCol[1], hlCol[2], hlCol[3], selected and 0.34 or 0.22))
                    elseif selected then
                        hl:SetColorTexture(_G.DF_NS.VisualComp.RGB(hlCol[1], hlCol[2], hlCol[3], 0.16))
                    else
                        hl:SetColorTexture(0, 0, 0, 0)
                    end
                elseif hot then
                    hl:SetColorTexture(_G.DF_NS.VisualComp.RGB(L5[1], L5[2], L5[3], 1))
                else
                    hl:SetColorTexture(0, 0, 0, 0)
                end
            end
            PaintHl(false)
            row:SetScript("OnEnter", function() PaintHl(true) end)
            row:SetScript("OnLeave", function() PaintHl(false) end)
            local tx = padX
            local checkBox, checkDisc, checkTick
            if it.checked ~= nil then
                local on = it.checked and true or false
                local ring = row:CreateTexture(nil, "ARTWORK")
                ring:SetSize(chkSz, chkSz)
                ring:SetPoint("LEFT", row, "LEFT", padX, 0)
                ring:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckRing")
                local disc = row:CreateTexture(nil, "ARTWORK")
                disc:SetSize(chkSz, chkSz)
                disc:SetPoint("LEFT", row, "LEFT", padX, 0)
                disc:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
                local tick = row:CreateTexture(nil, "OVERLAY")
                tick:SetSize(chkSz, chkSz)
                tick:SetPoint("LEFT", row, "LEFT", padX, 0)
                tick:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark")
                checkBox, checkDisc, checkTick = ring, disc, tick
                ring:SetShown(not on)
                disc:SetShown(on)
                tick:SetShown(on)
                if on then
                    local ac = ns.hui.ACCENT
                    disc:SetVertexColor(_G.DF_NS.VisualComp.RGB(ac[1], ac[2], ac[3]))
                    tick:SetVertexColor(1, 1, 1, 1)
                else
                    ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.42, 0.41, 0.38, 0.9))
                end
                tx = padX + chkSz + chkGap
            end
            if it.swatch then
                local sw = row:CreateTexture(nil, "ARTWORK")
                sw:SetSize(14, 14)
                sw:SetPoint("LEFT", row, "LEFT", padX, 0)
                sw:SetTexture("Interface\\Buttons\\White8x8")
                sw:SetVertexColor(_G.DF_NS.VisualComp.RGB(it.swatch[1], it.swatch[2], it.swatch[3]))
                if ns.hui.RoundIcon then ns.hui.RoundIcon(sw) end
                tx = padX + 14 + 7
            end
            if it.icon then
                local size = it.iconSize or iconSz
                local ic = row:CreateTexture(nil, "ARTWORK")
                ic:SetSize(size, size)
                ic:SetPoint("LEFT", row, "LEFT", padX, 0)
                ic:SetTexture(it.icon)
                tx = padX + size + iconGap
            end
            local fs = row:CreateFontString(nil, "OVERLAY")
            fs:SetPoint("LEFT", row, "LEFT", tx, 0)
            fs:SetFont(ns.FONT, fsSz, "")
            fs:SetJustifyH("LEFT")
            fs:SetText(it.text or "")
            local cr, cg, cb, ca = MenuParseColor(it.color)
            if not cr then
                cr, cg, cb = ns.hui.TextColor(nil, 1)
                ca = 1
            end
            if it.checked == false then
                cr, cg, cb, ca = 0.55, 0.58, 0.65, 1
            end
            fs:SetTextColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb, ca))
            if themed then
                if fitted then
                    local inset = tx + padX + (it.sub and 24 or 0) + (it.star and starW or 0)
                    popup.__dfFits[i] = {row=row, fs=fs, size=fsSz, inset=inset, orig=colW[c]-2,
                        x=colX(c), y=-1-r*rowH, left=left[c], width=fitted[c]-2}
                end
                skin.MenuRow(row,hl,fs,it.checked,checkBox)
                skin.Select(row,selected or it.checked or it.nativeSelected)
                skin.Suppress(row,checkBox,checkDisc,checkTick)
            end
            local fn = it.func
            row:SetScript("OnClick", function()
                local keepOpen = it.keepOpen == true
                if not keepOpen then HideDFMenu() end
                if type(fn) == "function" then fn() end
                if keepOpen and it.checked ~= nil then
                    local on = it.checked and true or false
                    if checkBox then
                        checkBox:SetShown(not on)
                        checkDisc:SetShown(on)
                        checkTick:SetShown(on)
                        if on then
                            local ac = ns.hui.ACCENT
                            checkDisc:SetVertexColor(_G.DF_NS.VisualComp.RGB(ac[1], ac[2], ac[3]))
                            checkTick:SetVertexColor(1, 1, 1, 1)
                        else
                            checkBox:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.42, 0.41, 0.38, 0.9))
                        end
                    end
                    local cr, cg, cb, ca = MenuParseColor(it.color)
                    if not cr then
                        cr, cg, cb = ns.hui.TextColor(nil, 1)
                        ca = 1
                    end
                    if not on then
                        cr, cg, cb, ca = 0.55, 0.58, 0.65, 1
                    end
                    fs:SetTextColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb, ca))
                    if type(row.__dfLook) == "table" then
                        row.__dfLook.checked = on
                        if skin and skin.Refresh then skin.Refresh(row) end
                    end
                end
            end)
            if it.sub then
                local more = CreateFrame("Button", nil, row)
                more:SetSize(24, rowH)
                more:SetPoint("RIGHT", row, "RIGHT", -1, 0)
                local mfs = more:CreateFontString(nil, "OVERLAY")
                mfs:SetFont(ns.FONT, fsSz + 5, "")
                mfs:SetPoint("CENTER", more, "CENTER", 0, 1)
                mfs:SetText(ns.TR("›"))
                mfs:SetTextColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb, ca))
                local sub = it.sub
                more:SetScript("OnClick", function()
                    if type(sub) == "function" then sub() end
                end)
                local mh = more:CreateTexture(nil, "BACKGROUND")
                mh:SetAllPoints()
                mh:SetColorTexture(0, 0, 0, 0)
                more:SetScript("OnEnter", function() mh:SetColorTexture(_G.DF_NS.VisualComp.RGB(L5[1], L5[2], L5[3], 1)) end)
                more:SetScript("OnLeave", function() mh:SetColorTexture(0, 0, 0, 0) end)
            end
            if it.star then
                local sb = CreateFrame("Button", nil, row)
                sb:SetSize(starW, rowH)
                sb:SetPoint("RIGHT", row, "RIGHT", -1, 0)
                local sfg = sb:CreateFontString(nil, "OVERLAY")
                sfg:SetFont(ns.FONT, fsSz + 3, "")
                sfg:SetPoint("CENTER", sb, "CENTER", 0, 0)
                local starOn = it.star.on and true or false
                sfg:SetText(starOn and "★" or "☆")
                if starOn then
                    sfg:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0.15, 1))
                else
                    sfg:SetTextColor(_G.DF_NS.VisualComp.RGB(0.5, 0.5, 0.55, 1))
                end
                local shl = sb:CreateTexture(nil, "BACKGROUND")
                shl:SetAllPoints()
                shl:SetColorTexture(0, 0, 0, 0)
                sb:SetScript("OnEnter", function() shl:SetColorTexture(_G.DF_NS.VisualComp.RGB(L5[1], L5[2], L5[3], 0.8)) end)
                sb:SetScript("OnLeave", function() shl:SetColorTexture(0, 0, 0, 0) end)
                local sfn = it.star.func
                sb:SetScript("OnClick", function()
                    if type(sfn) == "function" then sfn() end
                end)
            end
        end

        if fitted and skin.IsActive() then fitMenu(popup, true) end
        if themed then skin.Register(popup,"menu") end
        ns.hui.SkinPopup(popup, 8, "both", ns.hui.layer.L0)
        if themed then skin.Suppress(popup,popup.__dfWindowFill) end

        local scale = UIParent:GetEffectiveScale()
        if opts.rightOf and opts.rightOf.IsObjectType and opts.rightOf:IsObjectType("Frame") then
            popup:ClearAllPoints()
            popup:SetPoint("TOPLEFT", opts.rightOf, "TOPRIGHT", 4, 0)
        elseif opts.anchor and opts.anchor.IsObjectType and opts.anchor:IsObjectType("Frame") then
            popup:ClearAllPoints()
            if opts.up then
                popup:SetPoint("BOTTOMLEFT", opts.anchor, "TOPLEFT", 0, 4)
            else
                popup:SetPoint("TOPLEFT", opts.anchor, "BOTTOMLEFT", 0, -4)
            end
        else
            local cx, cy = GetCursorPosition()
            popup:ClearAllPoints()
            popup:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", cx / scale + 2, cy / scale - 4)
        end
        popup:Show()
        return popup
    end

    function ns.hui.ShowMenu(items, opts)
        if type(items) ~= "table" or #items == 0 then return end
        opts = opts or {}
        if menuPopup and menuPopup:IsShown() and opts.owner and opts.owner == menuOwner then
            HideDFMenu()
            return
        end
        HideDFMenu()
        menuOwner = opts.owner
        menuPopup = BuildMenu(items, opts)
        if skin then skin.MenuOpen(menuOwner,true) end
    end

    function ns.hui.ShowSubMenu(items, opts)
        if type(items) ~= "table" or #items == 0 then return end
        opts = opts or {}
        if subPopup and subPopup:IsShown() and opts.owner and opts.owner == subOwner then
            HideSubDFMenu()
            return
        end
        HideSubDFMenu()
        subOwner = opts.owner
        local keep = opts
        keep.rightOf = menuPopup
        subPopup = BuildMenu(items, keep)
    end

    function ns.hui.HideSubMenu()
        HideSubDFMenu()
    end

    function ns.hui.AttachContentPanel(page, anchor, topInset, bottomInset, sideInset)
        if not page or not anchor then return end
        local s = sideInset or 6
        local t = topInset or 32
        local b = bottomInset or 26
        local cr = 8
        local L1 = ns.hui.layer.L1
        local function tex(path)
            local x = page:CreateTexture(nil, "BACKGROUND", nil, -8)
            x:SetTexture(path)
            x:SetSize(cr, cr)
            return x
        end
        local tl = tex(HUI_CORNER_TL)
        tl:SetPoint("TOPLEFT", anchor, "TOPLEFT", s, -t)
        local tr = tex(HUI_CORNER_TR)
        tr:SetPoint("TOPRIGHT", anchor, "TOPRIGHT", -s, -t)
        local bl = tex(HUI_CORNER_BL)
        bl:SetPoint("BOTTOMLEFT", anchor, "BOTTOMLEFT", s, b)
        local br = tex(HUI_CORNER_BR)
        br:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", -s, b)
        local ls = tex("Interface/Buttons/WHITE8X8")
        ls:SetPoint("TOPLEFT", anchor, "TOPLEFT", s, -t - cr)
        ls:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMLEFT", s + cr, b + cr)
        local rs = tex("Interface/Buttons/WHITE8X8")
        rs:SetPoint("TOPRIGHT", anchor, "TOPRIGHT", -s, -t - cr)
        rs:SetPoint("BOTTOMLEFT", anchor, "BOTTOMRIGHT", -s - cr, b + cr)
        local mid = tex("Interface/Buttons/WHITE8X8")
        mid:SetPoint("TOPLEFT", anchor, "TOPLEFT", s + cr, -t)
        mid:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", -s - cr, b)
        Paint(tl, L1)
        Paint(tr, L1)
        Paint(bl, L1)
        Paint(br, L1)
        Paint(ls, L1)
        Paint(rs, L1)
        Paint(mid, L1)

        local l1texs = {tl, tr, bl, br, ls, rs, mid}
        ns.hui.AddRepaint(page, function()
            for _, tex in ipairs(l1texs) do Paint(tex, ns.hui.layer.L1) end
        end)

        ns.hui.RegisterMainAlphaSurface(page, l1texs)

        local BC = "Interface/AddOns/DungeonsForever/Media/LibHUI/HUIRoundCorner"
        local function btex(path, w, h)
            local x = page:CreateTexture(nil, "BORDER", nil, -8)
            x:SetTexture(path)
            if w then x:SetSize(w, h) end
            x:SetVertexColor(_G.DF_NS.VisualComp.RGB(C_CARD_BORDER[1], C_CARD_BORDER[2], C_CARD_BORDER[3]))
            x:SetAlpha(C_CARD_BORDER[4])
            return x
        end
        local bcorners = {
            { "TOPLEFT",     s, -t },
            { "TOPRIGHT",   -s, -t },
            { "BOTTOMLEFT",  s,  b },
            { "BOTTOMRIGHT", -s,  b },
        }
        for _, c in ipairs(bcorners) do
            local x = btex(BC, cr, cr)
            x:SetPoint(c[1], anchor, c[1], c[2], c[3])
            local uv = BORDER_UV[c[1]]
            x:SetTexCoord(uv[1], uv[2], uv[3], uv[4], uv[5], uv[6], uv[7], uv[8])
        end
        local x = btex("Interface/Buttons/WHITE8X8")
        x:SetPoint("TOPLEFT", anchor, "TOPLEFT", s + cr - 1, -t)
        x:SetPoint("TOPRIGHT", anchor, "TOPRIGHT", -s - cr + 1, -t)
        RegisterPixelStrip(x, "h")
        x = btex("Interface/Buttons/WHITE8X8")
        x:SetPoint("BOTTOMLEFT", anchor, "BOTTOMLEFT", s + cr - 1, b)
        x:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", -s - cr + 1, b)
        RegisterPixelStrip(x, "h")
        x = btex("Interface/Buttons/WHITE8X8")
        x:SetPoint("TOPLEFT", anchor, "TOPLEFT", s, -t - cr + 1)
        x:SetPoint("BOTTOMLEFT", anchor, "BOTTOMLEFT", s, b + cr - 1)
        RegisterPixelStrip(x, "w")
        x = btex("Interface/Buttons/WHITE8X8")
        x:SetPoint("TOPRIGHT", anchor, "TOPRIGHT", -s, -t - cr + 1)
        x:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", -s, b + cr - 1)
        RegisterPixelStrip(x, "w")
    end

    function ns.hui.AttachBossCard(page, tlWidget, brWidget, l, t, r, b, cr, color, bottomWidget, topWidget)
        cr = cr or 6
        local L2 = color or ns.hui.layer.L2
        local bb = bottomWidget or brWidget
        local tt = topWidget or tlWidget
        local cardTexs = {}
        local x = page:CreateTexture(nil, "BACKGROUND", nil, -8)
        x:SetTexture(HUI_CORNER_TL)
        x:SetSize(cr, cr)
        x:SetPoint("LEFT", tlWidget, "LEFT", l, 0)
        x:SetPoint("TOP", tt, "TOP", 0, t)
        Paint(x, L2); cardTexs[#cardTexs + 1] = x
        x = page:CreateTexture(nil, "BACKGROUND", nil, -8)
        x:SetTexture(HUI_CORNER_TR)
        x:SetSize(cr, cr)
        x:SetPoint("RIGHT", brWidget, "RIGHT", r, 0)
        x:SetPoint("TOP", tt, "TOP", 0, t)
        Paint(x, L2); cardTexs[#cardTexs + 1] = x
        x = page:CreateTexture(nil, "BACKGROUND", nil, -8)
        x:SetTexture(HUI_CORNER_BL)
        x:SetSize(cr, cr)
        x:SetPoint("LEFT", tlWidget, "LEFT", l, 0)
        x:SetPoint("BOTTOM", bb, "BOTTOM", 0, b)
        Paint(x, L2); cardTexs[#cardTexs + 1] = x
        x = page:CreateTexture(nil, "BACKGROUND", nil, -8)
        x:SetTexture(HUI_CORNER_BR)
        x:SetSize(cr, cr)
        x:SetPoint("RIGHT", brWidget, "RIGHT", r, 0)
        x:SetPoint("BOTTOM", bb, "BOTTOM", 0, b)
        Paint(x, L2); cardTexs[#cardTexs + 1] = x
        x = page:CreateTexture(nil, "BACKGROUND", nil, -8)
        x:SetTexture("Interface/Buttons/WHITE8X8")
        x:SetPoint("LEFT", tlWidget, "LEFT", l, 0)
        x:SetPoint("TOP", tt, "TOP", 0, t - cr)
        x:SetPoint("BOTTOM", bb, "BOTTOM", 0, b + cr)
        Paint(x, L2); cardTexs[#cardTexs + 1] = x
        x = page:CreateTexture(nil, "BACKGROUND", nil, -8)
        x:SetTexture("Interface/Buttons/WHITE8X8")
        x:SetPoint("RIGHT", brWidget, "RIGHT", r, 0)
        x:SetPoint("TOP", tt, "TOP", 0, t - cr)
        x:SetPoint("BOTTOM", bb, "BOTTOM", 0, b + cr)
        Paint(x, L2); cardTexs[#cardTexs + 1] = x
        x = page:CreateTexture(nil, "BACKGROUND", nil, -8)
        x:SetTexture("Interface/Buttons/WHITE8X8")
        x:SetPoint("LEFT", tlWidget, "LEFT", l + cr, 0)
        x:SetPoint("RIGHT", brWidget, "RIGHT", r - cr, 0)
        x:SetPoint("TOP", tt, "TOP", 0, t)
        x:SetPoint("BOTTOM", bb, "BOTTOM", 0, b)
        Paint(x, L2); cardTexs[#cardTexs + 1] = x

        ns.hui.AddRepaint(page, function()
            for _, tex in ipairs(cardTexs) do Paint(tex, ns.hui.layer.L2) end
        end)

        ns.hui.RegisterMainAlphaSurface(page, cardTexs)

        local function btex(path)
            local bx = page:CreateTexture(nil, "BORDER", nil, -8)
            bx:SetTexture(path)
            bx:SetVertexColor(_G.DF_NS.VisualComp.RGB(C_CARD_BORDER[1], C_CARD_BORDER[2], C_CARD_BORDER[3]))
            bx:SetAlpha(C_CARD_BORDER[4])
            return bx
        end
        local bcorners = {
            { "TOPLEFT",     { "LEFT", tlWidget, "LEFT", l, 0 },  { "TOP", tt, "TOP", 0, t } },
            { "TOPRIGHT",    { "RIGHT", brWidget, "RIGHT", r, 0 }, { "TOP", tt, "TOP", 0, t } },
            { "BOTTOMLEFT",  { "LEFT", tlWidget, "LEFT", l, 0 },  { "BOTTOM", bb, "BOTTOM", 0, b } },
            { "BOTTOMRIGHT", { "RIGHT", brWidget, "RIGHT", r, 0 }, { "BOTTOM", bb, "BOTTOM", 0, b } },
        }
        for _, c in ipairs(bcorners) do
            local bx = btex("Interface/AddOns/DungeonsForever/Media/LibHUI/HUIRoundCorner")
            bx:SetSize(cr, cr)
            bx:SetPoint(unpack(c[2]))
            bx:SetPoint(unpack(c[3]))
            local uv = BORDER_UV[c[1]]
            bx:SetTexCoord(uv[1], uv[2], uv[3], uv[4], uv[5], uv[6], uv[7], uv[8])
        end
        local bx = btex("Interface/Buttons/WHITE8X8")
        bx:SetPoint("LEFT", tlWidget, "LEFT", l, 0)
        bx:SetPoint("TOP", tt, "TOP", 0, t - cr + 1)
        bx:SetPoint("BOTTOM", bb, "BOTTOM", 0, b + cr - 1)
        RegisterPixelStrip(bx, "w")
        bx = btex("Interface/Buttons/WHITE8X8")
        bx:SetPoint("RIGHT", brWidget, "RIGHT", r, 0)
        bx:SetPoint("TOP", tt, "TOP", 0, t - cr + 1)
        bx:SetPoint("BOTTOM", bb, "BOTTOM", 0, b + cr - 1)
        RegisterPixelStrip(bx, "w")
        bx = btex("Interface/Buttons/WHITE8X8")
        bx:SetPoint("LEFT", tlWidget, "LEFT", l + cr - 1, 0)
        bx:SetPoint("RIGHT", brWidget, "RIGHT", r - cr + 1, 0)
        bx:SetPoint("TOP", tt, "TOP", 0, t)
        RegisterPixelStrip(bx, "h")
        bx = btex("Interface/Buttons/WHITE8X8")
        bx:SetPoint("LEFT", tlWidget, "LEFT", l + cr - 1, 0)
        bx:SetPoint("RIGHT", brWidget, "RIGHT", r - cr + 1, 0)
        bx:SetPoint("BOTTOM", bb, "BOTTOM", 0, b)
        RegisterPixelStrip(bx, "h")
    end

    local SEG_PILL_L = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\DF_SegPillL"
    local SEG_PILL_M = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\DF_SegPillM"
    local SEG_PILL_R = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\DF_SegPillR"
    local PILL_SH_L = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\DF_PillShadowL"
    local PILL_SH_M = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\DF_PillShadowM"
    local PILL_SH_R = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\DF_PillShadowR"

    function ns.hui.CreateSegmentedControl(host)
        local padX, padY = 3, 2
        local trackH = host:GetHeight() + padY * 2
        local parent = host:GetParent()
        local baseLv = host:GetFrameLevel()
        if parent then baseLv = math.max(baseLv, parent:GetFrameLevel()) end
        host:SetFrameLevel(baseLv + 20)

        local track = CreateFrame("Frame", nil, host)
        track:SetPoint("TOPLEFT", host, "TOPLEFT", -padX, padY)
        track:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", padX, -padY)
        local trackPieces = BuildCapsule(track, trackH / 2, ns.hui.layer.L1, nil, nil, GradNorm)
        if ns.hui.BuildRoundBorder then
            ns.hui.BuildRoundBorder(track, trackH / 2, {1, 1, 1, 0.07})
        end
        if ns.hui.RegisterMainAlphaSurface and ns.hui.IsMainUIFrame(host) then
            ns.hui.RegisterMainAlphaSurface(track, trackPieces)
        end

        local sliderH = host:GetHeight() + 2
        local sliderY = (sliderH - host:GetHeight()) / 2
        local shadow = CreateFrame("Frame", nil, host)
        shadow:SetHeight(sliderH + 6)
        shadow:SetFrameLevel(host:GetFrameLevel() + 1)
        local shCapW = sliderH / 2 + 3
        local shL = shadow:CreateTexture(nil, "BACKGROUND")
        shL:SetTexture(PILL_SH_L)
        shL:SetWidth(shCapW)
        shL:SetHeight(sliderH + 6)
        shL:SetPoint("TOPLEFT", shadow, "TOPLEFT", 0, 0)
        local shM = shadow:CreateTexture(nil, "BACKGROUND")
        shM:SetTexture(PILL_SH_M)
        shM:SetPoint("TOPLEFT", shL, "TOPRIGHT", 0, 0)
        shM:SetPoint("BOTTOMRIGHT", shadow, "BOTTOMRIGHT", -shCapW, 0)
        local shR = shadow:CreateTexture(nil, "BACKGROUND")
        shR:SetTexture(PILL_SH_R)
        shR:SetWidth(shCapW)
        shR:SetHeight(sliderH + 6)
        shR:SetPoint("TOPRIGHT", shadow, "TOPRIGHT", 0, 0)
        shadow:Hide()
        local slider = CreateFrame("Frame", nil, host)
        slider:SetHeight(sliderH)
        slider:SetFrameLevel(host:GetFrameLevel() + 2)
        local capW = sliderH / 2
        local capL = slider:CreateTexture(nil, "BORDER")
        capL:SetTexture(SEG_PILL_L)
        capL:SetWidth(capW)
        capL:SetPoint("TOPLEFT")
        capL:SetPoint("BOTTOMLEFT")
        local capR = slider:CreateTexture(nil, "BORDER")
        capR:SetTexture(SEG_PILL_R)
        capR:SetWidth(capW)
        capR:SetPoint("TOPRIGHT")
        capR:SetPoint("BOTTOMRIGHT")
        local mid = slider:CreateTexture(nil, "BORDER")
        mid:SetTexture(SEG_PILL_M, true)
        mid:SetPoint("TOPLEFT", capL, "TOPRIGHT", 0, 0)
        mid:SetPoint("BOTTOMRIGHT", capR, "BOTTOMLEFT", 0, 0)
        slider:Hide()

        local pillTint = { capL, capR, mid }
        local function PaintPill()
            local ac = ns.hui.ACCENT
            for i = 1, 3 do pillTint[i]:SetVertexColor(_G.DF_NS.VisualComp.RGB(ac[1], ac[2], ac[3])) end
        end
        PaintPill()
        ns.hui.AddRepaint(host, function()
            if slider and slider:IsShown() then PaintPill() end
        end)
        host.__huiPillRepaint = PaintPill

        local ctrl = {buttons = {}, offsets = {}, slider = slider, shadow = shadow}
        if skin then
            local function showTrack(native)
                track:SetShown(not native)
                slider:SetShown(not native and ctrl.current ~= nil)
                shadow:SetShown(not native and ctrl.current ~= nil)
                if native then slider:SetScript("OnUpdate", nil)
                else
                    PaintPill()
                    if ctrl.current then ctrl:SetSelected(ctrl.current, false) end
                end
            end
            skin.OnChange(showTrack)
            if skin.IsActive() then showTrack(true) end
        end

        function ctrl:AttachButtons(buttons)
            ctrl.buttonList = buttons
            local acc = 0
            local textLv = slider:GetFrameLevel() + 1
            for _, bt in ipairs(buttons) do
                ctrl.buttons[bt] = true
                ctrl.offsets[bt] = acc
                acc = acc + bt:GetWidth()
                if bt.SetFrameLevel then bt:SetFrameLevel(textLv) end
            end
        end

        local DURATION = 0.25
        local function ApplyThumb(x, w)
            slider:ClearAllPoints()
            slider:SetPoint("TOPLEFT", host, "TOPLEFT", x, sliderY)
            slider:SetWidth(w)
            shadow:ClearAllPoints()
            shadow:SetPoint("TOPLEFT", host, "TOPLEFT", x - 3, sliderY + 2)
            shadow:SetWidth(w + 6)
        end

        function ctrl:SetSelected(bt, animate)
            local toX = ctrl.offsets[bt]
            if not toX then return end
            local toW = bt:GetWidth()
            local fromX = ctrl.vx or toX
            local fromW = ctrl.vw or toW
            ctrl.x = toX
            ctrl.current = bt
            if skin and skin.IsActive() then return end
            slider:Show()
            shadow:Show()
            if animate and (fromX ~= toX or fromW ~= toW) then
                ctrl.animFromX, ctrl.animFromW = fromX, fromW
                ctrl.animToX, ctrl.animToW = toX, toW
                ctrl.animT = 0
                slider:SetScript("OnUpdate", function(s, elapsed)
                    ctrl.animT = ctrl.animT + elapsed
                    local p = ctrl.animT / DURATION
                    if p >= 1 then
                        s:SetScript("OnUpdate", nil)
                        ctrl.vx, ctrl.vw = ctrl.animToX, ctrl.animToW
                        ApplyThumb(ctrl.vx, ctrl.vw)
                        return
                    end
                    local e = 1 - (1 - p) * (1 - p)
                    ctrl.vx = ctrl.animFromX + (ctrl.animToX - ctrl.animFromX) * e
                    ctrl.vw = ctrl.animFromW + (ctrl.animToW - ctrl.animFromW) * e
                    ApplyThumb(ctrl.vx, ctrl.vw)
                end)
            else
                slider:SetScript("OnUpdate", nil)
                ctrl.vx, ctrl.vw = toX, toW
                ApplyThumb(toX, toW)
            end
        end

        function ctrl:HasButton(bt)
            return ctrl.buttons[bt] == true
        end

        function ctrl:ClearSelection()
            ctrl.current = nil
            ctrl.x = nil
            ctrl.vx, ctrl.vw = nil, nil
            slider:SetScript("OnUpdate", nil)
            slider:Hide()
            shadow:Hide()
        end

        return ctrl
    end

    function ns.hui.BuildRoundBorder(f, r, color, owner, layer, rounding, thickness, fillColor, outside, outExtra, expand)
        return DrawRoundBorder(f, r, color, owner, layer, rounding, thickness, fillColor, outside, outExtra, expand)
    end
    ns.hui.PixelStripSize = PixelStripSize
    if skin then skin.RegisterStrip = RegisterPixelStrip end

    ns.hui.CHIP_S_H = 13.7
    ns.hui.CHIP_S_H13 = 13.2
    ns.hui.CHIP_S_FS = 11
    ns.hui.CHIP_S_R = 6
    ns.hui.CHIP_S_PAD = 5
    ns.hui.CHIP_S_MIN_W = 24
    ns.hui.CHIP_S_MIX = 0.5
    ns.hui.CHIP_S_TOP = 1.12
    ns.hui.CHIP_S_BOT = 0.86

    ns.hui.CHIP_LIFT = 1.0
    ns.hui.CHIP_LABEL_RATIO = -0.771

    local fhCache = {}

    function ns.hui.ChipLineH(size)
        size = tonumber(size) or 14
        local cached = fhCache[size]
        if cached then return cached end
        if not ns.hui.__metricFs then
            local host = CreateFrame("Frame", nil, UIParent)
            host:Hide()
            ns.hui.__metricFs = host:CreateFontString(nil, "OVERLAY")
        end
        local probe = ns.hui.__metricFs
        probe:SetFont(ns.FONT, size, "")
        probe:SetText("\228\184\128\229\155\189")
        local h = probe:GetStringHeight()
        if type(h) ~= "number" or h <= 0 then h = size end
        fhCache[size] = h
        return h
    end

    function ns.hui.ChipFontKey()
        return tostring(ns.FONT)
    end

    function ns.hui.ChipCalibTable()
        local db = DungeonsForeverDB
        if type(db) ~= "table" then return nil end
        if type(db.chipCalib) ~= "table" then db.chipCalib = {} end
        return db.chipCalib
    end

    function ns.hui.ChipK()
        local t = ns.hui.ChipCalibTable()
        if t then
            local key = ns.hui.ChipFontKey()
            local k = t[key]
            if type(k) == "number" then return k end
            local pre = key .. "|"
            for kk, vv in pairs(t) do
                if type(kk) == "string" and type(vv) == "number" and string.sub(kk, 1, #pre) == pre then
                    t[key] = vv
                    t[kk] = nil
                    return vv
                end
            end
        end
        local lh = ns.hui.ChipLineH(14)
        if lh <= 0 then lh = 14 end
        return ns.hui.CHIP_LIFT / lh
    end

    function ns.hui.SetChipK(k)
        local t = ns.hui.ChipCalibTable()
        if not t then return false end
        local key = ns.hui.ChipFontKey()
        if type(k) == "number" then
            t[key] = k
        else
            t[key] = nil
        end
        return true
    end

    function ns.hui.ChipDY(size)
        return ns.hui.ChipK() * ns.hui.ChipLineH(size)
    end

    function ns.hui.ChipLabelDY(size)
        return ns.hui.ChipK() * ns.hui.CHIP_LABEL_RATIO * ns.hui.ChipLineH(size)
    end

    local function ChipGrad(base)
        return Mul(base, ns.hui.CHIP_S_TOP), Mul(base, ns.hui.CHIP_S_BOT)
    end

    function ns.hui.ChipH(fs)
        return ns.hui.ChipLineH(tonumber(fs) or 14)
    end

    function ns.hui.ChipSolidBase(ink)
        local l2 = ns.hui.layer.L2
        local k = ns.hui.CHIP_S_MIX
        local m = 1 - k
        return { ink[1] * k + l2[1] * m,
                 ink[2] * k + l2[2] * m,
                 ink[3] * k + l2[3] * m }
    end

    function ns.hui.PaintSolidFill(pieces, base)
        if not (pieces and base) then return end
        pieces.__huiBaseCap = base
        if pieces.__huiGrad and GradCapsule then
            GradCapsule(pieces, pieces.__huiGrad, base)
            return
        end
        for i = 1, #pieces do
            local tex = pieces[i]
            if tex then
                tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(base[1], base[2], base[3]))
                tex:SetAlpha(1)
            end
        end
    end

    function ns.hui.BuildSolidFill(f, rad, base)
        local pieces = BuildCapsule(f, rad, base, 0, 0, ChipGrad)
        ns.hui.PaintSolidFill(pieces, base)
        return pieces
    end

    function ns.hui.MakeSolidChip(parent, lvl, h)
        local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
        f:SetHeight(h or ns.hui.CHIP_S_H)
        if f.SetBackdropColor then f:SetBackdropColor(0, 0, 0, 0) end
        if f.SetBackdropBorderColor then f:SetBackdropBorderColor(0, 0, 0, 0) end
        f.__chipFill = ns.hui.BuildSolidFill(f, ns.hui.CHIP_S_R, ns.hui.layer.L2)
        f.__chipBorder = ns.hui.BuildRoundBorder(f, ns.hui.CHIP_S_R, { 1, 1, 1, 1 }, nil, "BORDER", "both", 1)
        f.t = f:CreateFontString(nil, "OVERLAY")
        f.t:SetFont(ns.FONT, ns.hui.CHIP_S_FS, "")
        f.t.__chipLy = ns.hui.ChipLabelDY(ns.hui.CHIP_S_FS)
        f.t:SetPoint("CENTER", f, "CENTER", 0, f.t.__chipLy)
        f.t:SetWordWrap(false)
        f.t:SetTextColor(1, 1, 1)
        f.lab = f.t
        if lvl then f:SetFrameLevel(lvl) end
        f:Hide()
        return f
    end

    function ns.hui.PaintSolidChip(f, text, ink, width, fs)
        if not (f and f.t) then return end
        local inkArg = ink
        if not text or text == "" then
            f:Hide()
            return
        end
        ink = ink or ns.hui.layer.L2
        fs = tonumber(fs) or ns.hui.CHIP_S_FS
        if f.t.__chipFs ~= fs then
            f.t.__chipFs = fs
            f.t:SetFont(ns.FONT, fs, "")
        end
        f.t:SetText(text)
        f.t:SetTextColor(1, 1, 1)
        local ly = ns.hui.ChipLabelDY(fs)
        if f.t.__chipLy ~= ly then
            f.t.__chipLy = ly
            f.t:ClearAllPoints()
            f.t:SetPoint("CENTER", f, "CENTER", 0, ly)
        end
        ns.hui.PaintSolidFill(f.__chipFill, ns.hui.ChipSolidBase(ink))
        if f.__chipBorder then
            for _, tex in ipairs(f.__chipBorder) do
                tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(ink[1], ink[2], ink[3]))
                tex:SetAlpha(1)
            end
        end
        local w = width
        if not w then
            local tw = f.t:GetStringWidth()
            if type(tw) ~= "number" or tw <= 0 then tw = #text * ns.hui.CHIP_S_FS end
            w = tw + ns.hui.CHIP_S_PAD * 2
        end
        f:SetSize(math.max(w, ns.hui.CHIP_S_MIN_W), f:GetHeight() or ns.hui.CHIP_S_H)
        f:Show()
        _G.DF_NS.VisualComp.OnRefresh(function()
            ns.hui.PaintSolidChip(f, text, inkArg, width, fs)
        end)
    end

    local C_TEXT = {
        [1] = {0.95, 0.96, 0.98},
        [2] = {0xd4 / 255, 0xd4 / 255, 0xd4 / 255},
        [3] = {0xa0 / 255, 0xa0 / 255, 0xa0 / 255},
        [4] = {0x88 / 255, 0x88 / 255, 0x88 / 255},
    }
    local C_ACCENT = {0x46 / 255, 0xbf / 255, 0x72 / 255, 1}
    ns.hui.TEXT = C_TEXT
    ns.hui.ACCENT = C_ACCENT
    ns.hui.CARD_BORDER = C_CARD_BORDER
    ns.hui.CTRL_BORDER = C_CTRL_BORDER

    function ns.hui.GetThemeBorderColor()
        if not ns.hui.FullTintOn() then return C_CARD_BORDER end
        local key = DungeonsForeverDB.libHUI and DungeonsForeverDB.libHUI.colorTheme
        local p = key and ns.hui.palette and ns.hui.palette[key]
        if p and p.deep then
            return { p.deep[1], p.deep[2], p.deep[3], 1 }
        end
        return C_CARD_BORDER
    end

    function ns.hui.TextColor(classic, level)
        if ns.huiTheme == "hui" then
            local c = (level == "accent") and ns.hui.ACCENT or C_TEXT[level or 1]
            return c[1], c[2], c[3]
        end
        if type(classic) == "table" then
            return classic[1], classic[2], classic[3]
        end
        return tonumber(classic:sub(1, 2), 16) / 255, tonumber(classic:sub(3, 4), 16) / 255, tonumber(classic:sub(5, 6), 16) / 255
    end

    function ns.hui.TextHex(classic, level)
        if ns.huiTheme ~= "hui" then return classic end
        local c = (level == "accent") and ns.hui.ACCENT or C_TEXT[level or 1]
        return _G.DF_NS.VisualComp.Hex6(c[1], c[2], c[3])
    end

    function ns.hui.FontFlags(classic)
        if ns.huiTheme == "hui" then return "" end
        return classic or "OUTLINE"
    end

    function ns.hui.BidOutlineFlags(classic, key)
        local flags = classic or "OUTLINE"
        if ns.huiTheme ~= "hui" then
            return flags
        end
        local v = ns.options and ns.options[key]
        if v == nil then
            v = 1
        end
        if v == 1 then
            return flags
        end
        return ""
    end

    function ns.hui.CountFlags(fallback, key)
        key = key or "itemCountOutline"
        if ns.options and ns.options[key] == 0 then
            return ns.hui.FontFlags(fallback)
        end
        return "OUTLINE"
    end

    local countFontRefresh = {}
    function ns.hui.RegisterItemCountFontRefresh(key, fn)
        if type(fn) == "function" then
            countFontRefresh[key or "itemCountOutline"] = fn
        end
    end
    function ns.hui.RefreshItemCountFonts(key)
        key = key or "itemCountOutline"
        local fn = countFontRefresh[key]
        if fn then pcall(fn) end
    end

    local huiFontObjs = {}
    function ns.hui.FontObject(level, size)
        local key = level .. "_" .. size
        if not huiFontObjs[key] then
            local c = (level == "accent") and ns.hui.ACCENT or C_TEXT[level]
            local f = CreateFont("ns.hui.FontText_" .. key)
            f:SetFont(ns.FONT, size, "")
            f:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
            f.__huiLevel = level
            huiFontObjs[key] = f
        end
        return huiFontObjs[key]
    end
    function ns.hui.RefreshFontObjects()
        for _, f in pairs(huiFontObjs) do
            local level = f.__huiLevel
            if level then
                local c = (level == "accent") and ns.hui.ACCENT or C_TEXT[level]
                f:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
            end
        end
    end

    local HUI_EDIT_BORDER_NORMAL = {0.30, 0.30, 0.28, 0.85}
    function ns.hui.SetEditBorder(edit, r, g, b, a)
        if not edit then return end
        if edit.HUIEdgeTop then
            for _, key in ipairs({ "HUIEdgeTop", "HUIEdgeBottom", "HUIEdgeLeft", "HUIEdgeRight",
                "HUICornerTL", "HUICornerTR", "HUICornerBL", "HUICornerBR" }) do
                local tex = edit[key]
                if tex then
                    if r == 1 and g == 1 and b == 1 then
                        tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(HUI_EDIT_BORDER_NORMAL[1], HUI_EDIT_BORDER_NORMAL[2], HUI_EDIT_BORDER_NORMAL[3]))
                        tex:SetAlpha(HUI_EDIT_BORDER_NORMAL[4])
                    else
                        tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(r, g, b))
                        tex:SetAlpha(a or 1)
                    end
                end
            end
        elseif edit.Left then
            edit.Left:SetVertexColor(_G.DF_NS.VisualComp.RGB(r, g, b, a or 1))
            edit.Right:SetVertexColor(_G.DF_NS.VisualComp.RGB(r, g, b, a or 1))
            edit.Middle:SetVertexColor(_G.DF_NS.VisualComp.RGB(r, g, b, a or 1))
        end
    end

    function ns.hui.SkinDropDown(dd)
        if not dd or dd.__huiDropDown or ns.huiTheme ~= "hui" then return end
        dd.__huiDropDown = true
        dd:EnableMouse(true)
        dd.__huiDDH = dd:GetHeight()

        for _, key in ipairs({ "Left", "Middle", "Right" }) do
            local tex = dd[key]
            if tex then tex:Hide() end
        end

        local ARROW_GRAY = { 0.62, 0.64, 0.67 }
        local btn = dd.Button
        if btn then
            btn:ClearAllPoints()
            btn:SetPoint("RIGHT", dd, "RIGHT", -2, 0)
            btn:SetSize(18, 18)
            local function HideNativeArrow()
                for _, reg in ipairs({ btn:GetRegions() }) do
                    if reg:GetObjectType() == "Texture" then
                        reg:SetAlpha(0)
                        reg:Hide()
                    end
                end
            end
            HideNativeArrow()
            for _, m in ipairs({ "Enable", "Disable", "SetEnabled" }) do
                hooksecurefunc(btn, m, HideNativeArrow)
            end
            dd:HookScript("OnShow", HideNativeArrow)
        end

        local arrow = dd.__huiArrow
        if not arrow then
            arrow = dd:CreateTexture(nil, "OVERLAY")
            arrow:SetSize(14, 14)
            arrow:SetPoint("RIGHT", dd, "RIGHT", -8, 0)
            arrow:SetTexture("Interface/AddOns/DungeonsForever/Media/textures/arrow.tga")
            arrow:SetRotation(math.pi)
            arrow:SetVertexColor(_G.DF_NS.VisualComp.RGB(ARROW_GRAY[1], ARROW_GRAY[2], ARROW_GRAY[3]))
            dd.__huiArrow = arrow
        end

        local text = dd.Text
        if text then
            text:ClearAllPoints()
            text:SetPoint("LEFT", dd, "LEFT", 10, 0)
            text:SetPoint("RIGHT", dd, "RIGHT", -22, 0)
            text:SetJustifyH("CENTER")
            text:SetFont(ns.FONT, 13, "")
            text:SetTextColor(_G.DF_NS.VisualComp.RGB(0.92, 0.93, 0.95))
        end

        local fill = ns.hui.BuildRoundedBG(dd, 6, { 0x16 / 255, 0x1A / 255, 0x22 / 255, 0.5 }, "both")
        local NORMAL = { 0x4A / 255, 0x52 / 255, 0x63 / 255 }
        local border = ns.hui.BuildRoundBorder(dd, 6, NORMAL, dd, "OVERLAY", "both", 1) or {}
        local function Paint(c)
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
        for _, tex in ipairs(border) do tex:SetShown(true) end
        dd:HookScript("OnEnter", function() Paint(ns.hui.ACCENT) end)
        dd:HookScript("OnLeave", function() Paint(NORMAL) end)
        if skin then
            skin.Dropdown(dd,arrow,{fill,border},text)
        end
    end

    local function keepCaption(bt)
        return bt.__huiKeepTextColor or (skin and skin.IsActive() and bt.__dfLook and bt.__dfLook.caption)
    end

    function ns.hui.SkinButton(bt, opts)
        if not bt or bt.__huiAction or not bt.SetBackdropBorderColor then return end
        if ns.huiTheme ~= "hui" then return end
        bt.__huiAction = true
        local noFrame = (opts == true) or (type(opts) == "table" and opts.noFrame == true) or bt.__huiNoFrame == true
        if noFrame then bt.__huiNoFrame = true end
        local C_BORDER = C_CTRL_BORDER
        local C_BG = {0x16 / 255, 0x1A / 255, 0x22 / 255}
        bt:SetBackdrop({
            bgFile = "Interface/ChatFrame/ChatFrameBackground",
            edgeFile = "Interface/ChatFrame/ChatFrameBackground",
            edgeSize = 1,
        })
        local bodyK = 1
        local function ApplyBody(base)
            bt:SetBackdropColor(_G.DF_NS.VisualComp.RGB(C_BG[1], C_BG[2], C_BG[3], base * bodyK))
        end
        ApplyBody(0)
        bt:SetBackdropBorderColor(0, 0, 0, 0)
        if bt.bg then bt.bg:SetColorTexture(0, 0, 0, 0) end
        local fs = bt:GetFontString()
        if fs then
            fs:ClearAllPoints()
            fs:SetPoint("CENTER", 0, -1)
            fs:SetJustifyH("CENTER")
            fs:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TEXT[3][1], C_TEXT[3][2], C_TEXT[3][3]))
            fs:SetFont(ns.FONT, 14, "")
        end

        if skin and not noFrame then skin.Register(bt, "button") end
        local borderFrame
        local function BuildBorderFrame()
            if noFrame then return end
            ns.hui.__skinBuilds = (ns.hui.__skinBuilds or 0) + 1
            if borderFrame then borderFrame:Hide(); borderFrame:SetParent(nil) end
            borderFrame = CreateFrame("Frame", nil, bt)
            borderFrame:SetAllPoints()
            local ring, covers = ns.hui.BuildRoundBorder(borderFrame, 6, C_BORDER)
            bt.__ring = ring
            bt.__ringCover = covers
            if bt.__huiVeil then
                for _, tex in ipairs(bt.__huiVeil) do tex:Hide() end
            end
            bt.__huiVeil = BuildCapsule(borderFrame, 6, {0, 0, 0, 0.28}, 0, 0)
            for _, tex in ipairs(bt.__huiVeil) do tex:Hide() end
        end
        local function BuildCapFrame()
            if noFrame or bt.__huiCap then return end
            local w, h = bt:GetWidth() or 0, bt:GetHeight() or 0
            if w > 0 and h > 0 then
                bt.__huiCap = BuildCapsule(bt, 6, ButtonBase(bt), 0, 4, GradNorm)
                if bt.__huiCap then
                    bt.__huiCap.__huiRepaint = function() PaintState(bt) end
                end
            end
        end
        local function TryBuild()
            ns.hui.__tryBuilds = (ns.hui.__tryBuilds or 0) + 1
            if noFrame then return end
            if borderFrame and bt.__huiCap then return end
            local w, h = bt:GetWidth() or 0, bt:GetHeight() or 0
            if w > 0 and h > 0 then
                if not borderFrame then BuildBorderFrame() end
                BuildCapFrame()
                if skin then skin.Suppress(bt, bt.__huiCap, borderFrame) end
                PaintState(bt)
            end
        end
        TryBuild()
        if not noFrame and not (borderFrame and bt.__huiCap) then
            local function tryBuildOnce()
                if not (borderFrame and bt.__huiCap) then TryBuild() end
            end
            bt:HookScript("OnSizeChanged", tryBuildOnce)
            hooksecurefunc(bt, "SetSize", tryBuildOnce)
            hooksecurefunc(bt, "SetWidth", tryBuildOnce)
            hooksecurefunc(bt, "SetHeight", tryBuildOnce)
        end

        local function huiOnEnter()
            if not bt:IsEnabled() then return end
            bt.__huiHover = true
            if fs and not keepCaption(bt) and not bt.__huiSelected then
                fs:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TEXT[1][1], C_TEXT[1][2], C_TEXT[1][3]))
            end
            PaintState(bt)
        end
        local function huiOnLeave()
            bt.__huiHover = nil
            ShiftContent(bt, 1)
            bt.__huiPress = nil
            if fs and bt:IsEnabled() and not keepCaption(bt) then
                if bt.__huiSelected then
                    fs:SetTextColor(1, 1, 1)
                else
                    fs:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TEXT[3][1], C_TEXT[3][2], C_TEXT[3][3]))
                end
            end
            PaintState(bt)
        end
        local function pressOn()
            if not bt:IsEnabled() then return end
            if bt.__huiPress then return end
            bt.__huiPress = true
            ShiftContent(bt, -1)
            PaintState(bt)
        end
        local function pressOff()
            if not bt.__huiPress then return end
            bt.__huiPress = nil
            ShiftContent(bt, 1)
            PaintState(bt)
        end
        hooksecurefunc(bt, "SetScript", function(_, scriptType, ...)
            if scriptType == "OnEnter" then bt:HookScript("OnEnter", huiOnEnter) end
            if scriptType == "OnLeave" then bt:HookScript("OnLeave", huiOnLeave) end
        end)
        bt:HookScript("OnEnter", huiOnEnter)
        bt:HookScript("OnLeave", huiOnLeave)
        bt:HookScript("OnMouseDown", pressOn)
        bt:HookScript("OnMouseUp", pressOff)
        bt:HookScript("OnHide", function()
            if skin and skin.IsActive() and bt.__dfLook and bt.__huiHover then huiOnLeave() end
            pressOff()
        end)
        hooksecurefunc(bt, "SetEnabled", function(_, enabled)
            if not enabled then pressOff() end
            if fs then
                if enabled then
                    if not bt.__huiKeepTextColor then
                        if bt.__huiSelected then
                            fs:SetTextColor(1, 1, 1)
                        else
                            fs:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TEXT[3][1], C_TEXT[3][2], C_TEXT[3][3]))
                        end
                    end
                else
                    fs:SetTextColor(_G.DF_NS.VisualComp.RGB(0.5, 0.5, 0.5))
                end
            end
            PaintState(bt)
        end)
        if ns.hui.IsMainUIFrame(bt) then
            ns.hui.RegisterMainAlphaMultiplier(bt, function(k)
                bodyK = k
                ApplyBody(0)
            end)
        end
        ns.hui.AddRepaint(bt, function()
            PaintState(bt)
        end)
    end

    function ns.hui.SetTabUnderline(bt, on)
        if not bt or not bt.CreateTexture then return end
        if not bt.__huiTabLine then
            local ln = bt:CreateTexture(nil, "OVERLAY")
            ln:SetColorTexture(_G.DF_NS.VisualComp.RGB(ns.hui.ACCENT[1], ns.hui.ACCENT[2], ns.hui.ACCENT[3], 1))
            ln:SetHeight(2)
            ln:SetPoint("BOTTOMLEFT", bt, "BOTTOMLEFT", 3, 1)
            ln:SetPoint("BOTTOMRIGHT", bt, "BOTTOMRIGHT", -3, 1)
            ln:Hide()
            bt.__huiTabLine = ln
        end
        bt.__huiTabLine:SetShown(on and true or false)
    end

    ns.hui.GradNorm = GradNorm

    function ns.hui.SetButtonFrameless(bt, on)
        if not bt or not bt.__huiAction then return end
        local onv = on and true or false
        if bt.__huiFrameless == onv then return end
        bt.__huiFrameless = onv
        bt.__huiNoFrame = onv
        local function apply(pieces, show)
            if not pieces then return end
            for i = 1, #pieces do
                local tex = pieces[i]
                if tex and tex.SetShown then tex:SetShown(show) end
            end
        end
        if skin and onv then skin.Refresh(bt) end
        if not (bt.__dfLook and bt.__dfLook.applied) then
            apply(bt.__ring, not onv)
            apply(bt.__ringCover, not onv)
            apply(bt.__huiCap, not onv)
        end
        if not onv then PaintState(bt) end
    end

    function ns.hui.SetButtonSelected(bt, on, kind, idleText)
        if not bt then return end
        local onv = on and true or false
        local kv = kind or "main"
        if bt.__huiSelected == onv and bt.__huiKind == kv then return end
        bt.__huiSelected = onv
        bt.__huiKind = kv
        if skin and bt.__dfLook then bt.__dfLook.selected = onv end
        if idleText ~= nil then bt.__huiIdleText = idleText end
        local fs = bt.GetFontString and bt:GetFontString()
        if fs and not bt.__huiKeepTextColor then
            if onv then
                fs:SetTextColor(1, 1, 1)
            else
                if bt.__huiIdleText then fs:SetText(bt.__huiIdleText) end
                fs:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TEXT[3][1], C_TEXT[3][2], C_TEXT[3][3]))
            end
        end
        if bt.__huiTabLine then bt.__huiTabLine:Hide() end
        PaintState(bt)
    end

    function ns.hui.MakeDangerButton(bt)
        if not bt or bt.__huiDanger or not bt.SetBackdropBorderColor then return end
        if ns.huiTheme ~= "hui" then return end
        ns.hui.SkinButton(bt)
        bt.__huiDanger = true
        local texs = BuildCapsule(bt, 6, C_RED)
        for _, tex in ipairs(texs) do
            tex:SetDrawLayer("BACKGROUND", 5)
        end
        local capsuleK = 1
        local function ApplyCapsule(base)
            for _, tex in ipairs(texs) do
                tex:SetAlpha(base * capsuleK)
            end
        end
        hooksecurefunc(bt, "SetEnabled", function(_, enabled)
            ApplyCapsule(enabled and 1 or 0.25)
        end)
        if ns.hui.IsMainUIFrame(bt) then
            ns.hui.RegisterMainAlphaMultiplier(bt, function(k)
                capsuleK = k
                ApplyCapsule(bt:IsEnabled() and 1 or 0.25)
            end)
        end
    end

    function ns.hui.MakeAccentButton(bt)
        if not bt or bt.__huiAccent or not bt.SetBackdropBorderColor then return end
        if ns.huiTheme ~= "hui" then return end
        ns.hui.SkinButton(bt)
        bt.__huiAccent = true
        local texs = BuildCapsule(bt, 6, ns.hui.ACCENT)
        for _, tex in ipairs(texs) do
            tex:SetDrawLayer("BACKGROUND", 5)
        end
        local capsuleK = 1
        local function ApplyCapsule(base)
            for _, tex in ipairs(texs) do
                tex:SetAlpha(base * capsuleK)
            end
        end
        bt:HookScript("OnEnter", function()
            if bt:IsEnabled() then
                local h1 = math.min(ns.hui.ACCENT[1] + 0.10, 1)
                local h2 = math.min(ns.hui.ACCENT[2] + 0.10, 1)
                local h3 = math.min(ns.hui.ACCENT[3] + 0.10, 1)
                for _, tex in ipairs(texs) do
                    tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(h1, h2, h3))
                end
            end
        end)
        bt:HookScript("OnLeave", function()
            for _, tex in ipairs(texs) do
                tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(ns.hui.ACCENT[1], ns.hui.ACCENT[2], ns.hui.ACCENT[3]))
            end
        end)
        hooksecurefunc(bt, "SetEnabled", function(_, enabled)
            ApplyCapsule(enabled and 1 or 0.25)
        end)
        if ns.hui.IsMainUIFrame(bt) then
            ns.hui.RegisterMainAlphaMultiplier(bt, function(k)
                capsuleK = k
                ApplyCapsule(bt:IsEnabled() and 1 or 0.25)
            end)
        end
        ns.hui.AddRepaint(bt, function()
            for _, tex in ipairs(texs) do
                tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(ns.hui.ACCENT[1], ns.hui.ACCENT[2], ns.hui.ACCENT[3]))
            end
        end)
    end

    local function ToggleKnobX(on, bt)
        local W = (bt and bt.__huiW) or 36
        local K = (bt and bt.__huiKnob) or 14
        return on and (W - K - 3) or 3
    end

    local TOGGLE_ON_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\DF_ToggleOn"
    local TOGGLE_OFF_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\DF_ToggleOff"
    local KNOB_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\DF_Knob"

    local function ApplyToggleState(bt, texs, knob, animate)
        animate = animate and true or false
        local on = bt.__huiOn
        if on == nil then on = bt:GetChecked() and true or false end
        bt.__huiOn = on
        if skin and bt.__dfLook and skin.IsActive() then
            bt.__huiAnim = false
            skin.Refresh(bt)
            return
        end
        local toX = ToggleKnobX(on, bt)
        if bt.__huiTrackTex then
            bt.__huiTrackTex:SetTexture(on and TOGGLE_ON_TEX or TOGGLE_OFF_TEX)
            local ta = ns.hui.ACCENT
            if on then
                bt.__huiTrackTex:SetVertexColor(_G.DF_NS.VisualComp.RGB(ta[1], ta[2], ta[3]))
            else
                bt.__huiTrackTex:SetVertexColor(1, 1, 1)
            end
        end
        if bt.__huiKnobTex then
            local ka = ns.hui.ACCENT
            if on then
                bt.__huiKnobTex:SetVertexColor(_G.DF_NS.VisualComp.RGB(ka[1], ka[2], ka[3]))
            else
                bt.__huiKnobTex:SetVertexColor(_G.DF_NS.VisualComp.RGB(0xC6/255, 0xCB/255, 0xD4/255))
            end
        end
        bt.__huiAnim = false
        if not animate then
            local ks = (bt.__huiKnob or 14) + 6
            knob:ClearAllPoints()
            knob:SetPoint("LEFT", bt, "LEFT", toX - 3, 0)
            knob:SetSize(ks, ks)
            bt.__huiKnobX = toX
            return
        end
        bt.__huiAnimFromX = bt.__huiKnobX or toX
        bt.__huiAnimToX = toX
        bt.__huiAnimEl = 0
        bt.__huiAnimDur = 0.14
        bt.__huiAnim = true
    end

    function ns.hui.ReskinToggle(bt, w, h, opts)
        if bt.__huiToggle then return end
        local TW, TH = w or 36, h or 20
        local keepPill = type(opts) == "table" and opts.keepPill
        local KNOB = TH - 6
        bt.__huiW, bt.__huiKnob = TW, KNOB
        bt.__huiToggle = true
        local ours = {}
        local track = CreateFrame("Frame", nil, bt)
        track:SetAllPoints(bt)
        local trackTex = track:CreateTexture(nil, "BORDER")
        trackTex:SetTexture(TOGGLE_OFF_TEX)
        trackTex:SetAllPoints(track)
        ours[trackTex] = true
        ours[track] = true
        bt.__huiTrackTex = trackTex
        local knob = CreateFrame("Frame", nil, bt)
        knob:SetSize(KNOB + 6, KNOB + 6)
        local knobTex = knob:CreateTexture(nil, "ARTWORK")
        knobTex:SetTexture(KNOB_TEX)
        knobTex:SetAllPoints()
        knobTex:SetVertexColor(_G.DF_NS.VisualComp.RGB(0xC6 / 255, 0xCB / 255, 0xD4 / 255))
        bt.__huiKnobTex = knobTex
        ours[knobTex] = true
        ours[knob] = true
        ns.hui.__skinRegistry[track] = nil
        track.__huiRepaints = nil
        ns.hui.AddRepaint(bt, function()
            ApplyToggleState(bt, nil, knob, false)
        end)
        local TEX_SETTERS = {
            "SetNormalTexture", "SetPushedTexture", "SetCheckedTexture",
            "SetHighlightTexture", "SetDisabledTexture",
        }
        local purging = false
        local function PurgeNative()
            if purging then return end
            purging = true
            for _, m in ipairs(TEX_SETTERS) do
                if bt[m] then
                    if not pcall(bt[m], bt, "") then
                        local getter = m:gsub("^Set", "Get")
                        if bt[getter] then
                            local ok, tex = pcall(bt[getter], bt)
                            if ok and tex then
                                tex:SetAlpha(0)
                                tex:Hide()
                            end
                        end
                    end
                end
            end
            if bt.SetBackdrop then
                pcall(bt.SetBackdrop, bt, nil)
            end
            for _, reg in ipairs({ bt:GetRegions() }) do
                if reg:GetObjectType() == "Texture" and not ours[reg] then
                    reg:SetAlpha(0)
                    reg:Hide()
                end
            end
            for _, ch in ipairs({ bt:GetChildren() }) do
                if not ours[ch] and not ch.__huiToggleKeep then
                    ch:Hide()
                end
            end
            purging = false
        end
        local function SafePurge()
            pcall(PurgeNative)
        end
        PurgeNative()
        for _, m in ipairs(TEX_SETTERS) do
            if bt[m] then
                hooksecurefunc(bt, m, SafePurge)
            end
        end
        if bt.SetBackdrop then
            hooksecurefunc(bt, "SetBackdrop", SafePurge)
        end
        bt:SetSize(TW, TH)
        if type(bt.Text) == "table" then
            bt.Text:ClearAllPoints()
            bt.Text:SetPoint("LEFT", bt, "LEFT", TW + 2, 0)
            bt:SetHitRectInsets(0, -(bt.Text:GetWidth() or 60), 0, 0)
        end
        local origSetChecked = bt.SetChecked
        bt.SetChecked = function(self, v)
            self.__huiOn = not not v
            origSetChecked(self, v)
            SafePurge()
            ApplyToggleState(self, nil, knob, false)
        end
        local function ToggleOnUpdate(_, d)
            if not bt.__huiAnim then return end
            bt.__huiAnimEl = bt.__huiAnimEl + d
            local t = bt.__huiAnimEl >= bt.__huiAnimDur and 1 or bt.__huiAnimEl / bt.__huiAnimDur
            local e = 1 - (1 - t) * (1 - t)
            local x = bt.__huiAnimFromX + (bt.__huiAnimToX - bt.__huiAnimFromX) * e
            knob:ClearAllPoints()
            knob:SetPoint("LEFT", bt, "LEFT", x - 3, 0)
            knob:SetSize(KNOB + 6, KNOB + 6)
            if t >= 1 then
                bt.__huiAnim = false
                bt.__huiKnobX = bt.__huiAnimToX
            end
        end
        bt:HookScript("OnUpdate", ToggleOnUpdate)
        bt:HookScript("OnClick", function()
            SafePurge()
            bt.__huiOn = bt:GetChecked() and true or false
            ApplyToggleState(bt, nil, knob, true)
            if bt.__huiClickTimer then
                pcall(bt.__huiClickTimer.Cancel, bt.__huiClickTimer)
            end
            bt.__huiClickTimer = ns.After(0.16, function()
                bt.__huiClickTimer = nil
                if not bt:IsShown() then return end
                bt.__huiOn = bt:GetChecked() and true or false
                ApplyToggleState(bt, nil, knob, false)
            end)
        end)
        bt:HookScript("OnEnter", function()
            if not bt:IsEnabled() then return end
            bt.__huiAnim = false
            local c = bt.__huiOn and ns.hui.ACCENT or ns.hui.layer.L5
            local k = bt.__huiOn and 0.10 or 0
            if bt.__huiTrackTex then
                bt.__huiTrackTex:SetVertexColor(_G.DF_NS.VisualComp.RGB(
                    math.min(1,c[1]+k), math.min(1,c[2]+k), math.min(1,c[3]+k)))
            end
            bt.__huiColor = c
        end)
        bt:HookScript("OnLeave", function()
            if bt.__huiTrackTex then
                bt.__huiTrackTex:SetVertexColor(1, 1, 1)
            end
            ApplyToggleState(bt, nil, knob, true)
        end)
        local function SyncOnShow()
            SafePurge()
            bt.__huiOn = bt:GetChecked() and true or false
            if bt.__huiTrackTex then
                bt.__huiTrackTex:SetVertexColor(1, 1, 1)
            end
            ApplyToggleState(bt, nil, knob, false)
        end
        bt:HookScript("OnShow", SyncOnShow)
        bt:HookScript("OnEnable", SyncOnShow)
        bt:HookScript("OnDisable", SyncOnShow)
        SafePurge()
        if skin and not keepPill then
            skin.Register(bt, "check", {host = track})
            skin.Suppress(bt, trackTex, knob)
        end
        ApplyToggleState(bt, nil, knob, false)
    end

    function ns.hui.ReskinSlider(s, noWheel)
        if not s or s.__huiSlider then return end
        if ns.huiTheme ~= "hui" then return end
        s.__huiSlider = true
        for _, reg in ipairs({ s:GetRegions() }) do
            if reg:GetObjectType() == "Texture" then
                reg:Hide()
            end
        end
        if s.SetBackdrop then
            pcall(function() s:SetBackdrop(nil) end)
        end
        local function HideForeign()
            for _, ch in ipairs({ s:GetChildren() }) do
                if ch ~= s.edit and ch ~= s.button then
                    ch:Hide()
                end
            end
        end
        HideForeign()
        s:HookScript("OnShow", function()
            if s.SetBackdrop then pcall(function() s:SetBackdrop(nil) end) end
            HideForeign()
        end)
        s:SetThumbTexture(HUI_CIRCLE)
        local thumb = s:GetThumbTexture()
        if thumb then
            thumb:SetTexture(HUI_CIRCLE)
            thumb:SetSize(16, 16)
            thumb:SetVertexColor(1, 1, 1)
            thumb:Show()
        end
        local trackBg = s:CreateTexture(nil, "BACKGROUND")
        trackBg:SetColorTexture(_G.DF_NS.VisualComp.RGB(ns.hui.layer.L1[1], ns.hui.layer.L1[2], ns.hui.layer.L1[3], 1))
        trackBg:SetPoint("LEFT", 6, 0)
        trackBg:SetPoint("RIGHT", -6, 0)
        trackBg:SetHeight(6)
        ns.hui.AddRepaint(s, function()
            trackBg:SetColorTexture(_G.DF_NS.VisualComp.RGB(ns.hui.layer.L1[1], ns.hui.layer.L1[2], ns.hui.layer.L1[3], 1))
        end)
        local trackFill = s:CreateTexture(nil, "BORDER")
        trackFill:SetColorTexture(_G.DF_NS.VisualComp.RGB(HUI_ACCENT[1], HUI_ACCENT[2], HUI_ACCENT[3], 1))
        trackFill:SetPoint("LEFT", 6, 0)
        trackFill:SetHeight(6)
        local function UpdateFill()
            local mn, mx = s:GetMinMaxValues()
            local v = s:GetValue()
            local ratio = 0
            if mx and mn and mx > mn then
                ratio = (v - mn) / (mx - mn)
            end
            trackFill:SetWidth((s:GetWidth() - 12) * ratio)
        end
        s:HookScript("OnValueChanged", UpdateFill)
        s:HookScript("OnSizeChanged", UpdateFill)
        if not noWheel then
            s:EnableMouseWheel(true)
            s:HookScript("OnMouseWheel", function(self, delta)
                local step = self:GetValueStep() or 1
                self:SetValue(self:GetValue() + (delta > 0 and step or -step))
            end)
        end
        if s.Text and type(s.Text) ~= "function" then s.Text:SetTextColor(1, 1, 1) end
        if s.Low and type(s.Low) ~= "function" then s.Low:SetTextColor(_G.DF_NS.VisualComp.RGB(C_GRAY[1], C_GRAY[2], C_GRAY[3])) end
        if s.High and type(s.High) ~= "function" then s.High:SetTextColor(_G.DF_NS.VisualComp.RGB(C_GRAY[1], C_GRAY[2], C_GRAY[3])) end
        UpdateFill()
        if skin then
            skin.Register(s, "slider")
            skin.Suppress(s, trackBg, trackFill)
        end
        ns.hui.AddRepaint(s, function()
            trackFill:SetColorTexture(_G.DF_NS.VisualComp.RGB(HUI_ACCENT[1], HUI_ACCENT[2], HUI_ACCENT[3], 1))
        end)
    end

    local RING_DIR = "Interface/AddOns/DungeonsForever/Media/LibHUI/"
    local RING_TEX = RING_DIR .. "HUIRoundRectRing"
    local RING_TEX_GLOW = RING_DIR .. "HUIRoundRectRingGlow"

    local function NormRingMode(mode)
        if mode == "line" then return "line" end
        if mode == "none" then return "none" end
        if mode == "off" then return "none" end
        return "glow"
    end

    ns.hui.iconRingMode = "glow"
    ns.hui.__ringReg = setmetatable({}, { __mode = "k" })

    ns.Init(function()
        local db = DungeonsForeverDB and DungeonsForeverDB.iconRingMode
        local m = NormRingMode(db)
        ns.hui.iconRingMode = m
        if DungeonsForeverDB then DungeonsForeverDB.iconRingMode = m end
    end)

    function ns.hui.RingMode()
        return NormRingMode(ns.hui.iconRingMode)
    end

    function ns.hui.IconRing(tex)
        if not tex then return nil end
        local ring = tex.__ring
        if ring then return ring end
        local f = tex:GetParent()
        if not f then return nil end
        ring = f:CreateTexture(nil, "BORDER")
        ring:Hide()
        tex.__ring = ring
        ns.hui.__ringReg[tex] = true
        return ring
    end

    function ns.hui.QColor(q)
        q = tonumber(q) or 1
        local t = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
        if t and t.r then return t.r, t.g, t.b end
        local d = ({ { 0.62, 0.62, 0.62 }, { 1, 1, 1 }, { 0.12, 1, 0 }, { 0, 0.44, 0.87 },
            { 0.64, 0.21, 0.93 }, { 1, 0.5, 0 }, { 0.9, 0.8, 0.5 }, { 0, 0.8, 1 } })[q + 1]
        if d then return d[1], d[2], d[3] end
        return 1, 1, 1
    end

    function ns.hui.SetIconRing(tex, color)
        if not tex then return end
        if not color then
            if tex.__ring then tex.__ring:Hide() end
            tex.__ringColor = nil
            return
        end
        local ta = 1
        if tex.GetAlpha then
            local a = tex:GetAlpha()
            if type(a) == "number" then ta = a end
        end
        local des = false
        if tex.GetDesaturated then des = tex:GetDesaturated() and true or false end
        local ca = color[4] or 1
        local mode = ns.hui.RingMode()
        local ring = tex.__ring
        if mode == "none" then
            if ring then ring:Hide() end
            tex.__ringColor = color
            return
        end
        if not ring then ring = ns.hui.IconRing(tex) end
        if not ring then return end
        local glow = (mode == "glow")
        local pad = glow and 2 or 1
        if ring.__pad ~= pad then
            ring.__pad = pad
            ring:ClearAllPoints()
            ring:SetPoint("TOPLEFT", tex, "TOPLEFT", -pad, pad)
            ring:SetPoint("BOTTOMRIGHT", tex, "BOTTOMRIGHT", pad, -pad)
        end
        if ring.__texKind ~= mode then
            ring.__texKind = mode
            ring:SetTexture(glow and RING_TEX_GLOW or RING_TEX)
        end
        ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3], ca))
        ring:SetAlpha(ta)
        if ring.SetDesaturated then ring:SetDesaturated(des) end
        ring:Show()
        tex.__ringColor = color
    end

    function ns.hui.SetIconRingMode(mode)
        mode = NormRingMode(mode)
        ns.hui.iconRingMode = mode
        if DungeonsForeverDB then DungeonsForeverDB.iconRingMode = mode end
        local reg = ns.hui.__ringReg
        if reg then
            for tex in pairs(reg) do
                local c = tex.__ringColor
                if c then ns.hui.SetIconRing(tex, c) end
            end
        end
        return mode
    end

    function ns.hui.RoundIcon(tex)
        if not tex or tex.__huiRounded then return end
        if ns.huiTheme ~= "hui" then return end
        if not tex.AddMaskTexture then return end
        local f = tex:GetParent()
        if not f then return end
        tex.__huiRounded = true
        local mask = f:CreateMaskTexture(nil, "OVERLAY")
        mask:SetAllPoints(tex)
        mask:SetTexture("Interface/AddOns/DungeonsForever/Media/LibHUI/HUIRoundRectMask",
            "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        tex:AddMaskTexture(mask)
    end

    function ns.hui.RoundImage(tex, radiusFrac)
        if not tex or tex.__huiRoundImage then return end
        if ns.huiTheme ~= "hui" then return end
        if not tex.AddMaskTexture then return end
        local f = tex:GetParent()
        if not f then return end
        tex.__huiRoundImage = true
        radiusFrac = radiusFrac or 0.02
        local mask = f:CreateMaskTexture(nil, "OVERLAY")
        mask:SetAllPoints(f)
        mask:SetTexture("Interface/AddOns/DungeonsForever/Media/LibHUI/HUIRoundImageMask",
            "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        tex:AddMaskTexture(mask)
        local border = nil
        local function RebuildBorder()
            if border then
                for _, t in ipairs(border) do t:Hide() end
            end
            local w = f:GetWidth()
            if w and w > 0 then
                border = ns.hui.BuildRoundBorder(f, w * radiusFrac, ns.hui.CARD_BORDER, nil, "OVERLAY")
                for _, t in ipairs(border) do t:SetShown(true) end
            end
        end
        RebuildBorder()
        f:HookScript("OnSizeChanged", RebuildBorder)
        return mask
    end

end
