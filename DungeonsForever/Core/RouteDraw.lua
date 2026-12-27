local _, ns = ...

local R = {}
ns.RouteDraw = R

local sqrt, floor, ceil, atan2, sin = math.sqrt, math.floor, math.ceil, math.atan2, math.sin

R.LINE_W = 3.2
R.LINE_EDGE_EXTRA = 3.0
R.LINE_EDGE_W = R.LINE_W + R.LINE_EDGE_EXTRA
R.LINE_EDGE_A = 0.7
R.LINE_STEP = 1.6
R.LINE_DASH_ON, R.LINE_DASH_OFF = 13, 9

R.DOT_SPACING = 4.0
R.DOT_SIZE = 2.6
R.DOT_EDGE_EXTRA = 2.0
R.DOT_EDGE_SIZE = R.DOT_SIZE + R.DOT_EDGE_EXTRA
R.DOT_EDGE_RGB = { 0.05, 0.04, 0.03, 1 }
R.DOT_CAP = 1400

R.SPARK_SPACING = 26
R.SPARK_MIN_STEP = 12
R.SPARK_SIZE = 15
R.SPARK_HALO = 1.9
R.SPARK_FADE = 0.45
R.SPARK_TWINKLE_K = 0.65
R.SPARK_MAX = 140

local WHITE = "Interface\\Buttons\\WHITE8X8"
local MEDIA = "Interface\\AddOns\\DungeonsForever\\Media\\textures\\"
R.TEX_DOT = MEDIA .. "route_dot"
R.TEX_SPARK = MEDIA .. "route_spark"
R.TEX_GLOW = MEDIA .. "route_glow"

local function pool(host)
    local p = host.__rdPool
    if not p then
        p = { list = {}, n = 0, host = host }
        host.__rdPool = p
    end
    return p
end

local function grab(p, host, sub)
    local i = p.n + 1
    p.n = i
    local t = p.list[i]
    if not t then
        t = host:CreateTexture(nil, "ARTWORK")
        p.list[i] = t
    end
    t:SetDrawLayer("ARTWORK", sub)
    return t
end

local function hideRest(p)
    for i = p.n + 1, #p.list do
        local t = p.list[i]
        if t:IsShown() then t:Hide() end
    end
end

function R.Clear(host)
    local p = host and host.__rdPool
    if not p then return end
    for i = 1, p.n do
        local t = p.list[i]
        if t:IsShown() then t:Hide() end
    end
    p.n = 0
end

local rotOk
local function canRotate(host)
    if rotOk == nil then
        local probe = host:CreateTexture(nil, "ARTWORK")
        rotOk = pcall(probe.SetRotation, probe, 0.1)
        probe:Hide()
    end
    return rotOk
end

R.HOVER_GAIN = 1.28
R.HOVER_ADD = 0.16
R.HOVER_ALPHA = 0.9
R.HOVER_LINE_K = 1.75
R.HOVER_DOT_K = 1.5
R.HOVER_SPARK_K = 1.55
R.HOVER_EDGE_K = R.HOVER_LINE_K
R.HOVER_EDGE_A = 0.7

local function hlColor(r, g, b)
    return math.min(1, (r or 0) * R.HOVER_GAIN + R.HOVER_ADD),
        math.min(1, (g or 0) * R.HOVER_GAIN + R.HOVER_ADD),
        math.min(1, (b or 0) * R.HOVER_GAIN + R.HOVER_ADD)
end

function R.SetHover(host, si, on)
    local p = host and host.__rdPool
    if not p or not si then return end
    local bySeg = p.bySeg and p.bySeg[si]
    if not bySeg then return end
    for i = 1, #bySeg do
        local e = p.list[bySeg[i]]
        if e then
            local kind = e.rdKind
            local r = e.rdR or 1
            local g = e.rdG or 1
            local b = e.rdB or 1
            if kind == "bar" then
                local w = e.rdW or 3.2
                local len = e.rdLen or 1
                if on then
                    e:SetSize(len, w * R.HOVER_LINE_K)
                    e:SetVertexColor(_G.DF_NS.VisualComp.RGB(hlColor(r, g, b)))
                    e:SetAlpha(1)
                else
                    e:SetSize(len, w)
                    e:SetVertexColor(_G.DF_NS.VisualComp.RGB(r, g, b))
                    e:SetAlpha(e.rdA or 1)
                end
            elseif kind == "disc" then
                local d = e.rdD or 0
                if on then
                    e:SetSize(d * R.HOVER_DOT_K, d * R.HOVER_DOT_K)
                    e:SetVertexColor(_G.DF_NS.VisualComp.RGB(hlColor(r, g, b)))
                    e:SetAlpha(1)
                else
                    e:SetSize(d, d)
                    e:SetVertexColor(_G.DF_NS.VisualComp.RGB(r, g, b))
                    e:SetAlpha(e.rdA or 1)
                end
            elseif kind == "edge" then
                local d = e.rdD or 0
                local len = e.rdLen or d
                if on then
                    e:SetSize(len, d * R.HOVER_EDGE_K)
                    e:SetAlpha(R.HOVER_EDGE_A)
                else
                    e:SetSize(len, d)
                    e:SetAlpha(e.rdA or 1)
                end
            elseif kind == "edgeDisc" then
                local d = e.rdD or 0
                if on then
                    e:SetSize(d * R.HOVER_EDGE_K, d * R.HOVER_EDGE_K)
                    e:SetAlpha(R.HOVER_EDGE_A)
                else
                    e:SetSize(d, d)
                    e:SetAlpha(e.rdA or 1)
                end
            elseif kind == "spark" then
                local d = e.rdD or 0
                local a0 = e.rdA or 1
                if on then
                    e:SetSize(d * R.HOVER_SPARK_K, d * R.HOVER_SPARK_K)
                    e:SetVertexColor(_G.DF_NS.VisualComp.RGB(hlColor(r, g, b)))
                    e:SetAlpha(math.min(1, a0 * R.HOVER_ALPHA + 0.15))
                else
                    e:SetSize(d, d)
                    e:SetVertexColor(_G.DF_NS.VisualComp.RGB(r, g, b))
                    e:SetAlpha(a0)
                end
            elseif kind == "glow" then
                local d = e.rdD or 0
                local a0 = e.rdA or 1
                if on then
                    e:SetSize(d * R.HOVER_SPARK_K, d * R.HOVER_SPARK_K)
                    e:SetAlpha(math.min(1, a0 * R.HOVER_ALPHA + 0.15))
                else
                    e:SetSize(d, d)
                    e:SetAlpha(a0)
                end
            end
        end
    end
    p.hoverSi = on and si or nil
end

function R.ClearHover(host)
    local p = host and host.__rdPool
    if p and p.hoverSi then R.SetHover(host, p.hoverSi, false) end
end

local function bar(t, host, x1, y1, x2, y2, w, r, g, b, a)
    local dx, dy = x2 - x1, y2 - y1
    local len = sqrt(dx * dx + dy * dy)
    t:SetTexture(WHITE)
    t:SetVertexColor(_G.DF_NS.VisualComp.RGB(r, g, b, a))
    t:ClearAllPoints()
    t:SetPoint("CENTER", host, "TOPLEFT", (x1 + x2) * 0.5, -(y1 + y2) * 0.5)
    t:SetSize(len, w)
    t:SetRotation(-atan2(dy, dx))
    t:Show()
end

local function disc(t, host, x, y, d, r, g, b, a)
    t:SetTexture(R.TEX_DOT)
    t:SetVertexColor(_G.DF_NS.VisualComp.RGB(r, g, b, a))
    t:ClearAllPoints()
    t:SetPoint("CENTER", host, "TOPLEFT", x, -y)
    t:SetSize(d, d)
    t:Show()
end

local function tex(t, host, x, y, d, r, g, b, a, path)
    t:SetTexture(path)
    t:SetVertexColor(_G.DF_NS.VisualComp.RGB(r, g, b, a))
    t:ClearAllPoints()
    t:SetPoint("CENTER", host, "TOPLEFT", x, -y)
    t:SetSize(d, d)
    t:Show()
end

local function prepRun(segs, hidden, cw, ch)
    local run, total = {}, 0
    local kx, ky = cw * 0.01, ch * 0.01
    for si = 1, #segs do
        local sg = segs[si]
        if sg and sg.pts and not (hidden and hidden[si]) then
            local src = sg.pts
            local pts = {}
            for i = 1, #src do
                local x, y = src[i][1] * kx, src[i][2] * ky
                local pr = pts[#pts]
                if not pr or (pr[1] - x) * (pr[1] - x) + (pr[2] - y) * (pr[2] - y) > 1e-4 then
                    pts[#pts + 1] = { x, y }
                end
            end
            if #pts >= 2 then
                local cum = { 0 }
                for i = 2, #pts do
                    local p, q = pts[i - 1], pts[i]
                    local dx, dy = q[1] - p[1], q[2] - p[2]
                    cum[i] = cum[i - 1] + sqrt(dx * dx + dy * dy)
                end
                local len = cum[#pts]
                total = total + len
                run[#run + 1] = { pts = pts, cum = cum, len = len, dash = sg.dash and true or false }
            end
        end
    end
    return run, total
end

function R.BuildRun(segs, hidden, cw, ch)
    return prepRun(segs, hidden, cw, ch)
end

local function locate(run, along)
    local pts, cum = run.pts, run.cum
    local lo, hi = 1, #pts
    while hi - lo > 1 do
        local mid = floor((lo + hi) / 2)
        if cum[mid] <= along then lo = mid else hi = mid end
    end
    local a, z = pts[lo], pts[hi]
    local seg = cum[hi] - cum[lo]
    local t = seg > 0 and (along - cum[lo]) / seg or 0
    return a[1] + (z[1] - a[1]) * t, a[2] + (z[2] - a[2]) * t
end

function R.Rebuild(host, cw, ch, segs, hidden, r, g, b, opts)
    local p = pool(host)
    p.n = 0
    p.bySeg = {}
    p.hoverSi = nil
    if not (host and segs and cw and ch and cw > 1 and ch > 1) then
        R.Clear(host)
        return 0
    end
    opts = opts or {}
    local style = opts.style or "line"
    if style ~= "line" and style ~= "sparkle" then style = "dots" end
    local sub = opts.base or 3
    local yieldFn = opts.yieldFn
    local doYield = yieldFn and coroutine and coroutine.running and coroutine.running() ~= nil
    local run, total = prepRun(segs, hidden, cw, ch)
    if #run == 0 or total <= 0 then
        R.Clear(host)
        return 0
    end
    r, g, b = r or 1, g or 1, b or 1
    local on, period = R.LINE_DASH_ON, R.LINE_DASH_ON + R.LINE_DASH_OFF
    local colorAt = opts.colorAt
    local function colAt(t)
        if colorAt then
            local cr, cg, cb = colorAt(t)
            if type(cr) == "number" then return cr, cg, cb end
        end
        return r, g, b
    end
    local function reg(si, kind, d, rr, gg, bb, a, len)
        local t = p.list[p.n]
        t.rdKind = kind
        t.rdD = d
        t.rdR = rr
        t.rdG = gg
        t.rdB = bb
        t.rdA = a or 1
        if len then t.rdLen = len end
        local by = p.bySeg[si]
        if not by then
            by = {}
            p.bySeg[si] = by
        end
        by[#by + 1] = p.n
    end

    if style == "line" then
        local ok = canRotate(host)
        local lw, ew = R.LINE_W, R.LINE_EDGE_W
        local er, eg, eb, ea = 0.05, 0.04, 0.03, R.LINE_EDGE_A
        local baseCum = 0
        for ri = 1, #run do
            local e = run[ri]
            local si = e.si or ri
            local pts, cum, dash = e.pts, e.cum, e.dash
            local function edgePart(ax, ay, bx, by)
                if ok then
                    local t = grab(p, host, sub)
                    bar(t, host, ax, ay, bx, by, ew, er, eg, eb, ea)
                    reg(si, "edge", ew, er, eg, eb, ea, sqrt((bx - ax) * (bx - ax) + (by - ay) * (by - ay)))
                else
                    local dx, dy = bx - ax, by - ay
                    local d = sqrt(dx * dx + dy * dy)
                    local n = math.max(1, ceil(d / R.LINE_STEP))
                    for j = 1, n do
                        local u = (j - 0.5) / n
                        local t = grab(p, host, sub)
                        disc(t, host, ax + dx * u, ay + dy * u, ew, er, eg, eb, ea)
                        reg(si, "edgeDisc", ew, er, eg, eb, ea)
                    end
                end
            end
            local function corePart(ax, ay, bx, by, cr, cg, cb)
                if ok then
                    local t = grab(p, host, sub + 2)
                    bar(t, host, ax, ay, bx, by, lw, cr, cg, cb, 1)
                    reg(si, "bar", lw, cr, cg, cb, 1, sqrt((bx - ax) * (bx - ax) + (by - ay) * (by - ay)))
                    t.rdW = lw
                else
                    local dx, dy = bx - ax, by - ay
                    local d = sqrt(dx * dx + dy * dy)
                    local n = math.max(1, ceil(d / R.LINE_STEP))
                    for j = 1, n do
                        local u = (j - 0.5) / n
                        local t = grab(p, host, sub + 2)
                        disc(t, host, ax + dx * u, ay + dy * u, lw, cr, cg, cb, 1)
                        reg(si, "disc", lw, cr, cg, cb, 1)
                    end
                end
            end
            for i = 2, #pts do
                local a, z = pts[i - 1], pts[i]
                local segLen = cum[i] - cum[i - 1]
                if dash then
                    local drawn = 0
                    local guard = 0
                    while drawn < segLen and guard < 400 do
                        guard = guard + 1
                        local cx = cum[i - 1] + drawn
                        local phase = cx % period
                        if phase < on then
                            local take = math.min(on - phase, segLen - drawn)
                            if take > 0.05 then
                                local t0, t1 = drawn / segLen, (drawn + take) / segLen
                                local ax, ay = a[1] + (z[1] - a[1]) * t0, a[2] + (z[2] - a[2]) * t0
                                local bx, by = a[1] + (z[1] - a[1]) * t1, a[2] + (z[2] - a[2]) * t1
                                local ct = total > 0 and ((baseCum + cum[i - 1] + drawn + take * 0.5) / total) or 0
                                local cr, cg, cb = colAt(ct)
                                edgePart(ax, ay, bx, by)
                                corePart(ax, ay, bx, by, cr, cg, cb)
                            end
                            if take <= 0 then break end
                            drawn = drawn + take
                        else
                            local skip = period - phase
                            if skip <= 0 then break end
                            drawn = drawn + skip
                        end
                    end
                else
                    local ct = total > 0 and ((baseCum + (cum[i - 1] + cum[i]) * 0.5) / total) or 0
                    local cr, cg, cb = colAt(ct)
                    edgePart(a[1], a[2], z[1], z[2])
                    corePart(a[1], a[2], z[1], z[2], cr, cg, cb)
                end
                if doYield and (i % 8 == 0) then yieldFn() end
            end
            local a, z = pts[1], pts[#pts]
            local ca, cg2, cb2 = colAt(total > 0 and (baseCum / total) or 0)
            local cz, cg3, cb3 = colAt(total > 0 and ((baseCum + e.len) / total) or 0)
            local t1 = grab(p, host, sub)
            disc(t1, host, a[1], a[2], ew, er, eg, eb, ea)
            reg(si, "edgeDisc", ew, er, eg, eb, ea)
            local t2 = grab(p, host, sub + 2)
            disc(t2, host, a[1], a[2], lw, ca, cg2, cb2, 1)
            reg(si, "disc", lw, ca, cg2, cb2, 1)
            local t3 = grab(p, host, sub)
            disc(t3, host, z[1], z[2], ew, er, eg, eb, ea)
            reg(si, "edgeDisc", ew, er, eg, eb, ea)
            local t4 = grab(p, host, sub + 2)
            disc(t4, host, z[1], z[2], lw, cz, cg3, cb3, 1)
            reg(si, "disc", lw, cz, cg3, cb3, 1)
            baseCum = baseCum + e.len
            if doYield then yieldFn() end
        end
        hideRest(p)
        return p.n
    end

    if style == "sparkle" then
        local sp = R.SPARK_SPACING
        local cap = R.SPARK_MAX * 0.8
        if total / sp > cap then sp = total / cap end
        if sp < R.SPARK_MIN_STEP then sp = R.SPARK_MIN_STEP end
        local size, halo = R.SPARK_SIZE, R.SPARK_SIZE * R.SPARK_HALO
        local fadeLen = sp * R.SPARK_FADE
        local baseCum = 0
        for ri = 1, #run do
            local e = run[ri]
            local si = e.si or ri
            local count = floor(e.len / sp)
            for j = 0, count do
                local along = j * sp
                if along <= e.len then
                    local x, y = locate(e, along)
                    local fade = 1
                    local startGap = baseCum + e.cum[1] + along
                    if startGap < fadeLen then fade = startGap / fadeLen end
                    local tail = total - (baseCum + e.cum[1] + along)
                    if tail < fadeLen then
                        local f2 = tail / fadeLen
                        if f2 < fade then fade = f2 end
                    end
                    if fade > 0.05 then
                        local k = ri * 131 + j * 17
                        local hv = sin(k * 0.37) * 0.5 + 0.5
                        local tw = 1 - R.SPARK_TWINKLE_K * (0.5 + 0.5 * sin(k * 0.81 + hv * 6.283))
                        local s = size * (0.58 + 0.42 * hv) * (0.78 + 0.22 * tw)
                        local cr, cg, cb = colAt(total > 0 and ((baseCum + e.cum[1] + along) / total) or 0)
                        local g1 = grab(p, host, sub)
                        tex(g1, host, x, y, halo, cr, cg, cb, 0.26 * fade, R.TEX_GLOW)
                        reg(si, "glow", halo, cr, cg, cb, 0.26 * fade)
                        local g2 = grab(p, host, sub + 2)
                        tex(g2, host, x, y, s, cr, cg, cb, fade * tw, R.TEX_SPARK)
                        reg(si, "spark", s, cr, cg, cb, fade * tw)
                    end
                end
                if doYield and (j % 8 == 0) then yieldFn() end
            end
            baseCum = baseCum + e.len
            if doYield then yieldFn() end
        end
        hideRest(p)
        return p.n
    end

    local edge, size = R.DOT_EDGE_SIZE, R.DOT_SIZE
    local er, eg, eb, ea = R.DOT_EDGE_RGB[1], R.DOT_EDGE_RGB[2], R.DOT_EDGE_RGB[3], R.DOT_EDGE_RGB[4]
    local dstep = R.DOT_SPACING
    if total / dstep > R.DOT_CAP then dstep = total / R.DOT_CAP end
    if dstep < 1.4 then dstep = 1.4 end
    local acc = 0
    for ri = 1, #run do
        local e = run[ri]
        local si = e.si or ri
        local count = ceil(e.len / dstep)
        for j = 0, count - 1 do
            local along = (j + 0.5) * dstep
            if along <= e.len and ((not e.dash) or ((acc + along) % period < on)) then
                local x, y = locate(e, along)
                local cr, cg, cb = colAt(total > 0 and ((acc + along) / total) or 0)
                local t1 = grab(p, host, sub)
                disc(t1, host, x, y, edge, er, eg, eb, ea)
                reg(si, "edge", edge, er, eg, eb, ea)
                local t2 = grab(p, host, sub + 2)
                disc(t2, host, x, y, size, cr, cg, cb, 1)
                reg(si, "disc", size, cr, cg, cb, 1)
            end
            if doYield and (j % 16 == 0) then yieldFn() end
        end
        acc = acc + e.len
        if doYield then yieldFn() end
    end
    hideRest(p)
    return p.n
end
