-- 副本内自身定位 · 来源声明
-- 本文件的测距反解（三角/多边定位）算法与各副本锚点数据（出租车节点 / 世界坐标）
-- 使用/改编自 DungeonNav（Dungeon Maps Navigation）v1.9.0，版权归原作者所有。
-- 本插件仅作功能集成并在此致谢；原作者若对署名或许可有异议，请联系维护者调整。

local _, ns = ...

ns.PathAnchors = {
  nodes = {
    [2] = { -8832.77, 478.623, 109.616 },
    [4] = { -10628.89, 1036.68, 34.06 },
    [6] = { -4821.78, -1155.44, 502.21 },
    [8] = { -5421.91, -2930.01, 347.25 },
    [10] = { 478.86, 1536.59, 131.32 },
    [11] = { 1568.62, 267.97, -43.1 },
    [13] = { -0.06, -859.91, 58.83 },
    [14] = { -711.48, -515.48, 26.11 },
    [18] = { -14444.29, 509.62, 26.2 },
    [19] = { -14473.05, 464.15, 36.43 },
    [20] = { -12414.18, 146.29, 3.28 },
    [21] = { -6633.99, -2180.05, 244.14 },
    [22] = { -1197.21, 29.71, 176.95 },
    [23] = { 1677.59, -4315.71, 61.17 },
    [25] = { -441.8, -2596.08, 96.06 },
    [26] = { 6341.38, 557.68, 16.29 },
    [27] = { 8643.59, 841.05, 23.3 },
    [28] = { 2827.34, -289.24, 107.16 },
    [31] = { -4491.88, -775.89, -39.52 },
    [32] = { -3825.37, -4516.58, 10.44 },
    [33] = { 2681.13, 1461.68, 232.88 },
    [37] = { 139.24, 1325.82, 193.5 },
    [38] = { -1767.64, 3263.89, 4.94 },
    [40] = { -7048.89, -3780.36, 10.19 },
    [41] = { -4373.8, 3338.65, 12.27 },
    [44] = { 3661.52, -4390.38, 113.05 },
    [45] = { -11112.25, -3435.74, 79.09 },
    [48] = { 5068.4, -337.22, 367.41 },
    [55] = { -3147.39, -2842.18, 34.61 },
    [56] = { -10456.97, -3279.25, 21.35 },
    [58] = { 3374.71, 996.97, 5.19 },
    [61] = { 2302.39, -2524.55, 104.4 },
    [62] = { 7793.61, -2403.47, 489.32 },
    [63] = { 7787.72, -2404.1, 489.56 },
    [64] = { 2721.99, -3880.64, 100.87 },
    [66] = { 931.32, -1430.11, 64.67 },
    [67] = { 2271.09, -5340.8, 87.11 },
    [68] = { 2327.41, -5286.89, 81.78 },
    [72] = { -6811.39, 836.74, 49.81 },
    [74] = { -6552.59, -1168.27, 309.31 },
    [75] = { -6554.93, -1100.05, 309.57 },
    [76] = { -635.26, -4720.5, 5.38 },
    [77] = { -2380.67, -1882.67, 95.85 },
    [79] = { -6113.82, -1142.7, -187.63 },
    [80] = { -894.59, -3773.01, 11.48 },
    [84] = { 2998.71, -3050.1, 117.19 },
    [85] = { 3109.31, -4285.13, 109.45 },
    [86] = { 2499.23, -4742.85, 93.5 },
    [559] = { 5283.19, -3306.7, 1658.93 },
    [3203] = { -7923.74, -4782.96, 21.582 },
    [3208] = { -894.59, -3773.01, 11.48 },
    [3242] = { 4393.52, -2836.35, 1108.13 },
    [3276] = { -9104.1, -4830.47, 23.19 },
    [3] = { 16391.81, 16341.21, 69.44 },
    [42] = { -4419.86, 199.31, 25.06 },
    [46] = { -986.43, -547.86, -3.86 },
    [54] = { -4203.87, 3284, -12.86 },
    [57] = { 8701.51, 991.37, 14.21 },
    [73] = { -6761.83, 772.03, 88.91 },
    [87] = { 1857.56, -3658.47, 143.73 },
    [3205] = { -4375.7, 864.778, 32.679 },
    [3361] = { 3014.21, 134.713, 1161.36 },
  },
  fallback = { 13, 10, 11, 559, 40, 79, 19, 37, 3276, 67, 6, 3242 },
  maps = {
    [33] = { 13, 11, 559, 21, 68, 75, 19, 45, 67, 86, 26, 80 },
    [34] = { 10, 11, 559, 77, 44, 22, 19, 45, 67, 80, 6, 37 },
    [36] = { 11, 559, 18, 76, 38, 75, 19, 45, 80, 41, 6, 3208 },
    [43] = { 10, 11, 559, 72, 76, 75, 19, 45, 67, 80, 6, 3208 },
    [47] = { 13, 10, 559, 63, 44, 75, 19, 45, 85, 64, 26, 67 },
    [48] = { 10, 11, 559, 38, 77, 44, 19, 45, 80, 67, 6, 3208 },
    [70] = { 10, 11, 559, 77, 38, 44, 19, 45, 67, 80, 6, 3208 },
    [90] = { 10, 11, 559, 38, 77, 75, 19, 45, 80, 67, 6, 3208 },
    [109] = { 10, 11, 559, 38, 77, 44, 19, 45, 80, 67, 6, 37 },
    [129] = { 13, 10, 559, 44, 84, 75, 19, 64, 6, 85, 3242, 26 },
    [189] = { 559, 18, 20, 23, 76, 58, 19, 45, 67, 86, 26, 80 },
    [209] = { 13, 559, 18, 76, 38, 75, 19, 45, 67, 86, 6, 80 },
    [229] = { 10, 11, 559, 22, 80, 61, 19, 6, 67, 37, 66, 3242 },
    [230] = { 10, 559, 18, 23, 58, 80, 19, 85, 6, 37, 14, 28 },
    [249] = { 10, 11, 559, 38, 55, 22, 19, 45, 67, 80, 6, 37 },
    [289] = { 559, 18, 20, 76, 23, 58, 19, 45, 67, 80, 6, 86 },
    [329] = { 13, 10, 11, 559, 3203, 48, 19, 4, 33, 26, 28, 8 },
    [349] = { 10, 559, 18, 23, 58, 25, 19, 45, 67, 80, 6, 37 },
    [389] = { 10, 11, 559, 38, 77, 44, 19, 45, 67, 80, 6, 37 },
    [429] = { 559, 18, 20, 76, 23, 58, 19, 45, 67, 80, 6, 86 },
    [2959] = { 40, 79, 32, 55, 72, 23 },
    [2970] = { 13, 10, 11, 559, 56, 79, 27, 45, 3276, 3242, 26, 6 },
    [2974] = { 13, 10, 11, 559, 63, 44, 19, 45, 85, 64, 26, 67 },
    [2994] = { 13, 10, 11, 559, 3203, 79, 27, 2, 45, 6, 31, 32 },
    [2998] = { 13, 10, 11, 559, 68, 72, 27, 62, 41, 80, 74, 79 },
    [2999] = { 13, 559, 18, 68, 44, 21, 19, 45, 86, 67, 6, 64 },
    [3001] = { 2, 6, 45, 11, 18 },
    [3039] = { 40, 79, 32, 55, 72, 23 },
    [3065] = { 10, 559, 18, 23, 58, 55, 19, 45, 67, 80, 6, 86 },
  },
  zbox = {
    [2981] = { z = 751.75, tall = 799.05 },
    [3052] = { z = 439.35, tall = 375.65 },
    [249]  = { z = -48.2, tall = 76.3 },
  },
  raidOnly = { [3] = true, [42] = true, [46] = true, [54] = true, [57] = true, [73] = true, [87] = true,
    [3205] = true, [3361] = true },
}

local K = {
    PIN_TYPE = Enum.SuperTrackingMapPinType.TaxiNode,
    TRACK = Enum.SuperTrackingType,
    MARKER_ALPHA = { Occluded = 0.6, InRange = 1 },

    KEEP_AWAY = 900,
    SECTORS = 16, RING = 20,
    FRAME_WAIT = 3,
    ROUNDS = 1.25, WINDOW_MIN = 0.3, WINDOW_MAX = 2,
    SHORT = 0.15, RECENT = 0.2,
    SOLVE_GAP = 0.1,
    EDGE = 0.75,
    PULL = math.rad(20), BLEND = math.rad(5),
    NOISE = 0.5, EXACT = 0.05,
    GOOD = 1.5, ROUGH = 40,
    CUT = 5, FAR = 3, KEEP = 0.75,
    MIN_READ = 6, MIN_PINS = 5, MIN_TOLD = 3, FIRST_TOLD = 3,
    RATE_WEIGHT = 0.02, CONVERGED = 1e-4,
    STRIDE = 0.5, FACE_WEIGHT = 0.5, FACE_GAIN = 0.5,
    SCATTER = math.rad(6),
    STILL = math.rad(1),
    STEEP = math.rad(85),
    STIFF_FLAT = 2, STIFF_TALL = 4,
    DRIFT_STILL = 0.02, DRIFT = 0.2, DRIFT_MOVING = 0.5, DRIFT_STEERED = 0.1, DRIFT_CLIMB = 0.2,
    LOST_AFTER = 1.5,
    SURE = 4, REACH = 25, UNSURE = 60,
    GRID = 150,
    PITCH_FROM = math.rad(-10), PITCH_TO = math.rad(70), PITCH_STEP = math.rad(10),
    GATES = { math.rad(15), math.rad(8), math.rad(4) },
    TRIES = 6,
    CUTS = { 300, 80, 20, 5 },
    ROUGHLY = 60, OUTSIDE = 300,
    FLOOR_TALL = 1.5, FLOOR_OPEN = 0.5, FLOOR_NEAR = 6, FLOOR_GATE = 3, FLOOR_LEVEL = 0.05,
    FLOOR_SURE = 10, FLOOR_KIND = 2.5, FLOOR_SIDE = 2, FLOOR_BESIDE = 30, WARM_NEAR = 2, WARM_WALK = 1.5,
    WARM_STILL = 3,
    SEARCH_GAP = 0.5, SEARCH_GAP_MAX = 1, BUDGET = 4,
    EYE = 2,
    LINE_AGE = 30, LINE_WAY = 10, LINE_TURN = math.rad(3),
    LINE_LEAST = 0.5, LINE_PRIOR = 0.01, LINE_OUT = 3, LINE_SURE = 2,
    REST_AFTER = 2, REST_GAP = 0.25, REST_DRIFT = 2,
    FREE = 1, TOP = 2, LOW = 3, SIDE = 4,
}

local sqrt, abs, sin, cos, atan2, asin, pi = math.sqrt, math.abs, math.sin, math.cos, math.atan2, math.asin, math.pi
local min, max = math.min, math.max

local Locator = {}
ns.PathLocator = Locator

local nodes = ns.PathAnchors.nodes
for id, node in pairs(nodes) do
    node.id = id
end

local driver = CreateFrame("Frame")
driver:Hide()

local running, runningMap = false, nil
local runningFloor
local measured = false
local edge = { least = math.huge, pins = {}, count = 0, done = false }
local screenW, screenH, halfW, halfH, markW, markH = 0, 0, 0, 0, 0, 0
local tanV, front, frontEnd, back, slope, reachX = 0, 0, 0, 0, 0, 0
local focal, halfMarkW, halfMarkH, rightLine, topLine, topMost = 0, 0, 0, 0, 0, 0
local sideSpan, blendStart, blendSpan = 0, 0, 0
local PULL, BLEND = K.PULL, K.BLEND
local home
local candidates, ring = {}, {}
local ringX, ringY = 0, 0
local samples = {}
local use, used = {}, 0
local prior = { x = 0, y = 0, z = 0, flat = 0, tall = 0, hits = {}, sides = {} }
local Ground = ns.Ground
local est
local known
local lines = {}
local meet = { ok = false }
local pulled = { x = 0, y = 0, z = 0, unsure = 0 }
local searching, searchAt, searchGap = true, 0, K.SEARCH_GAP
local seeking
local lostSince
local frames, frameTime = 0, 1 / 60
local current
local lastX
local hold, agree, differ, proven = 2, 0, 0, false
local switchAfter = 0
local solveAt, fresh = 0, 0
local speed, stillSince = nil, 0
local trackX, trackY, beforeX, beforeY = 0, 0, 0, 0
local way, beforeWay, lead = 0, 0, 0
local driftFlat, driftTall = 0, 0
local adrift = false
local swerve = false
local keys = { ahead = false, back = false, left = false, right = false, turnLeft = false, turnRight = false }
local blockedUntil = 0
local lastWorld = { x = nil, y = nil, z = nil, time = 0 }
local saved
local pressed
local stats = { start = 0, readings = 0, switches = 0, refused = 0, fits = 0, rough = 0, failed = 0, searches = 0,
    found = 0, lost = 0, cost = 0, valid = 0, invalid = 0 }
local last = { rms = nil, used = 0, kinds = { 0, 0, 0, 0 }, side = 0, sideKept = 0, assumed = false }

local worldCache = CreateFrame("Frame")
worldCache:SetScript("OnUpdate", function(self, el)
    self.t = (self.t or 0) + el
    if self.t < 0.5 then return end
    self.t = 0
    if running then return end
    if type(IsInInstance) == "function" and IsInInstance() then return end
    local ux, uy, uz = UnitPosition("player")
    if type(ux) ~= "number" or type(uy) ~= "number" then return end
    if _G.issecretvalue and (_G.issecretvalue(ux) or _G.issecretvalue(uy)) then return end
    lastWorld.x, lastWorld.y, lastWorld.z, lastWorld.time = ux, uy, uz or 0, GetTime()
end)

local function Size(size)
    markW, markH = size, size
    halfMarkW, halfMarkH = size / 2, size / 2
    rightLine, topLine, topMost = screenW - size / 2, screenH - size / 2, screenH - size
    slope = (screenW - markW) / 2 / (pi - back + BLEND)
end

local function Measure()
    local frame = C_Navigation.GetFrame()
    if not frame then
        return nil
    end
    local width = frame:GetSize()
    if issecretvalue(width) then
        return false
    end

    local scale = WorldFrame:GetEffectiveScale() / frame:GetEffectiveScale()
    screenW, screenH = WorldFrame:GetWidth() * scale, WorldFrame:GetHeight() * scale
    halfW, halfH = screenW / 2, screenH / 2
    local angle = math.rad(tonumber(C_CVar.GetCVar("cameraFov")) or 90)
    tanV = math.tan(0.3 * angle)
    focal = halfH / tanV
    local spread = 0.3 * angle * screenW / screenH
    front = spread - math.rad(10)
    back = math.rad(160) - spread
    frontEnd = min(front, back - BLEND)
    sideSpan, blendStart = back - front, back - BLEND
    blendSpan = pi - blendStart
    reachX = frontEnd < math.rad(89) and halfH * math.tan(frontEnd) / tanV or math.huge
    last.assumed, last.learned = width <= 0, false
    Size((last.assumed and 16 or width) * scale)
    edge.least, edge.pins, edge.count, edge.done = math.huge, {}, 0, false
    measured = true
    return true
end

local function Kind(x, y)
    if x <= markW / 2 + K.EDGE or x >= screenW - markW / 2 - K.EDGE then
        return K.SIDE
    elseif y >= screenH - markH / 2 - K.EDGE then
        return K.TOP
    elseif y <= markH / 2 + K.EDGE then
        return K.LOW
    end
    return K.FREE
end

local function Turn(angle)
    return (angle + pi) % (2 * pi) - pi
end

local function Mark(dx, dy, dz, cy, sy, cp, sp)
    local level = dx * cy + dy * sy
    local right = dx * sy - dy * cy
    local up = level * sp + dz * cp
    local ahead = level * cp - dz * sp
    local depth = ahead < 0 and -ahead or ahead
    if depth < 1e-6 then
        depth = 1e-6
    end
    local scale = focal / depth
    local px, py = halfW + right * scale, halfH + up * scale
    if py < halfMarkH then
        px, py = px + (halfW - px) * (halfMarkH - py) / (halfH + halfMarkH - py), halfMarkH
    elseif py > topLine then
        px, py = px + (halfW - px) * (topLine - py) / (halfH - halfMarkH - py), topLine
    end
    if px < halfMarkW then
        px = halfMarkW
    elseif px > rightLine then
        px = rightLine
    end

    local side, across = 1, right
    if right < 0 then
        side, across = -1, -right
    end
    local round = atan2(across, ahead)
    if round > front then
        local edgeX = halfW + side * (halfW - halfMarkW)
        if round < back then
            local beyond = round - front
            local level2 = cos(beyond) * level + side * sin(beyond) * right
            local a2 = level2 * cp - dz * sp
            local depth2 = a2 < 0 and -a2 or a2
            local top = topMost
            if depth2 > 1e-6 then
                local seen = halfH + (level2 * sp + dz * cp) * focal / depth2 + halfMarkH
                if seen < top then
                    top = seen
                end
            end
            if top < markH then
                top = markH
            end
            local frac = beyond / sideSpan
            top = top - (top - markH) * (frac < 1 and frac or 1)
            local pull = beyond / PULL
            if pull > 1 then
                pull = 1
            end
            px, py = px + (edgeX - px) * pull, py + (top - halfMarkH - py) * pull
        else
            px, py = edgeX, halfMarkH
        end
    end
    if round > blendStart then
        local target = halfMarkW + ((1 - (round - blendStart) / blendSpan) * side + 1) / 2 * (screenW - markW)
        local pull = round < back and (round - blendStart) / BLEND or 1
        px, py = px + (target - px) * pull, py + (halfMarkH - py) * pull * pull
    end
    return px, py
end

local function MarkSlope(dx, dy, dz, cy, sy, cp, sp)
    local level = dx * cy + dy * sy
    local right = dx * sy - dy * cy
    local up = level * sp + dz * cp
    local ahead = level * cp - dz * sp
    local upX, upY, upT = cy * sp, sy * sp, ahead
    local aheadX, aheadY, aheadT = cy * cp, sy * cp, -up
    local depth, dX, dY, dZ, dT = ahead, aheadX, aheadY, -sp, aheadT
    if ahead < 0 then
        depth, dX, dY, dZ, dT = -ahead, -aheadX, -aheadY, sp, -aheadT
    end
    if depth < 1e-6 then
        depth, dX, dY, dZ, dT = 1e-6, 0, 0, 0, 0
    end
    local scale = focal / depth
    local px, py = halfW + right * scale, halfH + up * scale
    local rd, ud = right / depth, up / depth
    local xX, xY, xZ, xT = scale * (sy - rd * dX), scale * (-cy - rd * dY), -scale * rd * dZ, -scale * rd * dT
    local yX, yY, yZ, yT = scale * (upX - ud * dX), scale * (upY - ud * dY), scale * (cp - ud * dZ),
        scale * (upT - ud * dT)

    if py < halfMarkH or py > topLine then
        local d, g, k
        if py < halfMarkH then
            d = halfH + halfMarkH - py
            g, k = (halfMarkH - py) / d, -halfH / (d * d)
            py = halfMarkH
        else
            d = halfH - halfMarkH - py
            g, k = (screenH - halfMarkH - py) / d, halfH / (d * d)
            py = topLine
        end
        local w, keep = (halfW - px) * k, 1 - g
        xX, xY, xZ, xT = xX * keep + w * yX, xY * keep + w * yY, xZ * keep + w * yZ, xT * keep + w * yT
        px = px + (halfW - px) * g
        yX, yY, yZ, yT = 0, 0, 0, 0
    end
    if px < halfMarkW then
        px, xX, xY, xZ, xT = halfMarkW, 0, 0, 0, 0
    elseif px > rightLine then
        px, xX, xY, xZ, xT = rightLine, 0, 0, 0, 0
    end

    local side, across = 1, right
    if right < 0 then
        side, across = -1, -right
    end
    local round = atan2(across, ahead)
    if round > front or round > blendStart then
        local r2 = right * right + ahead * ahead
        local p, m = ahead * side / r2, -across / r2
        local rX, rY, rZ, rT = p * sy + m * aheadX, -p * cy + m * aheadY, -m * sp, m * aheadT
        if round > front then
            local edgeX = halfW + side * (halfW - halfMarkW)
            if round < back then
                local beyond = round - front
                local cb, sb = cos(beyond), sin(beyond)
                local level2 = cb * level + side * sb * right
                local turnBy = side * cb * right - sb * level
                local lX, lY = cb * cy + side * sb * sy + turnBy * rX, cb * sy - side * sb * cy + turnBy * rY
                local lZ, lT = turnBy * rZ, turnBy * rT
                local top, tX, tY, tZ, tT = topMost, 0, 0, 0, 0
                local a2 = level2 * cp - dz * sp
                local depth2, s2 = a2, 1
                if a2 < 0 then
                    depth2, s2 = -a2, -1
                end
                if depth2 > 1e-6 then
                    local u2 = level2 * sp + dz * cp
                    local scale2 = focal / depth2
                    local seen = halfH + u2 * scale2 + halfMarkH
                    if seen < top then
                        local aX, aY, aZ, aT = cp * lX, cp * lY, cp * lZ - sp, cp * lT - level2 * sp - dz * cp
                        local uX, uY, uZ, uT = sp * lX, sp * lY, sp * lZ + cp, sp * lT + level2 * cp - dz * sp
                        local k = s2 * u2 / depth2
                        top, tX, tY, tZ, tT = seen, scale2 * (uX - k * aX), scale2 * (uY - k * aY),
                            scale2 * (uZ - k * aZ), scale2 * (uT - k * aT)
                    end
                end
                if top < markH then
                    top, tX, tY, tZ, tT = markH, 0, 0, 0, 0
                end
                local frac, fK = beyond / sideSpan, 1 / sideSpan
                if frac >= 1 then
                    frac, fK = 1, 0
                end
                local lift = (top - markH) * fK
                local bX, bY = tX * (1 - frac) - lift * rX, tY * (1 - frac) - lift * rY
                local bZ, bT = tZ * (1 - frac) - lift * rZ, tT * (1 - frac) - lift * rT
                top = top - (top - markH) * frac
                local pull, pK = beyond / PULL, 1 / PULL
                if pull >= 1 then
                    pull, pK = 1, 0
                end
                local w, h, keep = edgeX - px, top - halfMarkH - py, 1 - pull
                local wK, hK = w * pK, h * pK
                xX, xY, xZ, xT = xX * keep + wK * rX, xY * keep + wK * rY, xZ * keep + wK * rZ, xT * keep + wK * rT
                yX, yY = yX * keep + bX * pull + hK * rX, yY * keep + bY * pull + hK * rY
                yZ, yT = yZ * keep + bZ * pull + hK * rZ, yT * keep + bT * pull + hK * rT
                px, py = px + w * pull, py + h * pull
            else
                px, py, xX, xY, xZ, xT, yX, yY, yZ, yT = edgeX, halfMarkH, 0, 0, 0, 0, 0, 0, 0, 0
            end
        end
        if round > blendStart then
            local target = halfMarkW + ((1 - (round - blendStart) / blendSpan) * side + 1) / 2 * (screenW - markW)
            local gK = -side / blendSpan / 2 * (screenW - markW)
            local pull, pK = 1, 0
            if round < back then
                pull, pK = (round - blendStart) / BLEND, 1 / BLEND
            end
            local w, h = target - px, halfMarkH - py
            local keepX, keepY, wK, hK = 1 - pull, 1 - pull * pull, gK * pull + w * pK, 2 * h * pull * pK
            xX, xY, xZ, xT = xX * keepX + wK * rX, xY * keepX + wK * rY, xZ * keepX + wK * rZ, xT * keepX + wK * rT
            yX, yY, yZ, yT = yX * keepY + hK * rX, yY * keepY + hK * rY, yZ * keepY + hK * rZ, yT * keepY + hK * rT
            px, py = px + w * pull, py + h * pull * pull
        end
    end
    return px, py, xX, xY, xZ, xX * dy - xY * dx, xT, yX, yY, yZ, yX * dy - yY * dx, yT
end

local function SolveLinear(a, b, n)
    for column = 1, n do
        local pivot, best = column, abs(a[column][column])
        for row = column + 1, n do
            local value = abs(a[row][column])
            if value > best then
                pivot, best = row, value
            end
        end
        if best < 1e-14 then
            return false
        end
        if pivot ~= column then
            a[column], a[pivot] = a[pivot], a[column]
            b[column], b[pivot] = b[pivot], b[column]
        end
        local top = a[column]
        for row = column + 1, n do
            local line = a[row]
            local factor = line[column] / top[column]
            if factor ~= 0 then
                for k = column, n do
                    line[k] = line[k] - factor * top[k]
                end
                b[row] = b[row] - factor * b[column]
            end
        end
    end
    for row = n, 1, -1 do
        local line, sum = a[row], b[row]
        for k = row + 1, n do
            sum = sum - line[k] * b[k]
        end
        b[row] = sum / line[row]
    end
    return true
end

local base, trial = {}, {}
local columns, normal, damped = {}, {}, {}
for k = 1, 8 do
    columns[k], normal[k], damped[k] = {}, {}, {}
end
local gradient, change, guess = {}, {}, {}

local function Residuals(q, n, out)
    local x, y, z, yaw, pitch = q[1], q[2], q[3], q[4], q[5]
    local turning = n > 5
    local yawRate, pitchRate = turning and q[6] or 0, turning and q[7] or 0
    local facing, swing = n > 7 and q[8] or yaw, swerve and yawRate or 0
    local cy, sy, cp, sp = cos(yaw), sin(yaw), cos(pitch), sin(pitch)
    for index = 1, used do
        local sample = use[index]
        if turning then
            local age = sample.age
            local turned, tilted = yaw + yawRate * age, pitch + pitchRate * age
            cy, sy, cp, sp = cos(turned), sin(turned), cos(tilted), sin(tilted)
        end
        local ox, oy = sample.ox, sample.oy
        if adrift then
            local along = facing + swing * sample.age / 2 + lead
            ox, oy = -sample.walked * cos(along), -sample.walked * sin(along)
        end
        local node, zoom, weight = sample.node, sample.zoom, sample.weight
        local px, py = Mark(node[1] - (x + ox - cp * cy * zoom), node[2] - (y + oy - cp * sy * zoom),
            node[3] - (z + sp * zoom), cy, sy, cp, sp)
        out[2 * index - 1], out[2 * index] = (px - sample.x) * weight, (py - sample.y) * weight
    end
    local count = 2 * used
    out[count + 1] = (x - prior.x) * prior.flat
    out[count + 2] = (y - prior.y) * prior.flat
    out[count + 3] = (z - prior.z) * prior.tall
    count = count + 3
    if turning then
        out[count + 1], out[count + 2] = yawRate * K.RATE_WEIGHT, pitchRate * K.RATE_WEIGHT
        count = count + 2
    end
    if n > 7 then
        out[count + 1] = ((facing - yaw + pi) % (2 * pi) - pi) * K.FACE_WEIGHT
        count = count + 1
    end
    return count
end

local function Jacobian(q, n)
    local x, y, z, yaw, pitch = q[1], q[2], q[3], q[4], q[5]
    local turning = n > 5
    local yawRate, pitchRate = turning and q[6] or 0, turning and q[7] or 0
    local facing, swing = n > 7 and q[8] or yaw, swerve and yawRate or 0
    local cy, sy, cp, sp = cos(yaw), sin(yaw), cos(pitch), sin(pitch)
    local c1, c2, c3, c4, c5, c6, c7, c8 = columns[1], columns[2], columns[3], columns[4], columns[5], columns[6],
        columns[7], columns[8]
    for index = 1, used do
        local sample = use[index]
        local age = sample.age
        if turning then
            local turned, tilted = yaw + yawRate * age, pitch + pitchRate * age
            cy, sy, cp, sp = cos(turned), sin(turned), cos(tilted), sin(tilted)
        end
        local ox, oy, walked, alongC, alongS = sample.ox, sample.oy, 0, 0, 0
        if adrift then
            walked = sample.walked
            local along = facing + swing * age / 2 + lead
            alongC, alongS = cos(along), sin(along)
            ox, oy = -walked * alongC, -walked * alongS
        end
        local node, zoom, weight = sample.node, sample.zoom, sample.weight
        local dx, dy = node[1] - (x + ox - cp * cy * zoom), node[2] - (y + oy - cp * sy * zoom)
        local px, py, xX, xY, xZ, xTurn, xTilt, yX, yY, yZ, yTurn, yTilt = MarkSlope(dx, dy,
            node[3] - (z + sp * zoom), cy, sy, cp, sp)
        local across, upright = 2 * index - 1, 2 * index
        base[across], base[upright] = (px - sample.x) * weight, (py - sample.y) * weight
        c1[across], c1[upright] = -xX * weight, -yX * weight
        c2[across], c2[upright] = -xY * weight, -yY * weight
        c3[across], c3[upright] = -xZ * weight, -yZ * weight
        local turnX = (xTurn + cp * zoom * (xY * cy - xX * sy)) * weight
        local turnY = (yTurn + cp * zoom * (yY * cy - yX * sy)) * weight
        local tiltX = (xTilt - zoom * (sp * (xX * cy + xY * sy) + cp * xZ)) * weight
        local tiltY = (yTilt - zoom * (sp * (yX * cy + yY * sy) + cp * yZ)) * weight
        local walkX, walkY = 0, 0
        if adrift then
            walkX = walked * (xY * alongC - xX * alongS) * weight
            walkY = walked * (yY * alongC - yX * alongS) * weight
        end
        if n > 7 then
            c4[across], c4[upright] = turnX, turnY
            c8[across], c8[upright] = walkX, walkY
        else
            c4[across], c4[upright] = turnX + walkX, turnY + walkY
        end
        c5[across], c5[upright] = tiltX, tiltY
        if turning then
            local half = swerve and age / 2 or 0
            c6[across], c6[upright] = age * turnX + half * walkX, age * turnY + half * walkY
            c7[across], c7[upright] = age * tiltX, age * tiltY
        end
    end

    local count = 2 * used
    local extra = 3 + (turning and 2 or 0) + (n > 7 and 1 or 0)
    for k = 1, n do
        local column = columns[k]
        for row = count + 1, count + extra do
            column[row] = 0
        end
    end
    base[count + 1], c1[count + 1] = (x - prior.x) * prior.flat, prior.flat
    base[count + 2], c2[count + 2] = (y - prior.y) * prior.flat, prior.flat
    base[count + 3], c3[count + 3] = (z - prior.z) * prior.tall, prior.tall
    count = count + 3
    if turning then
        base[count + 1], c6[count + 1] = yawRate * K.RATE_WEIGHT, K.RATE_WEIGHT
        base[count + 2], c7[count + 2] = pitchRate * K.RATE_WEIGHT, K.RATE_WEIGHT
        count = count + 2
    end
    if n > 7 then
        base[count + 1] = ((facing - yaw + pi) % (2 * pi) - pi) * K.FACE_WEIGHT
        c4[count + 1], c8[count + 1] = -K.FACE_WEIGHT, K.FACE_WEIGHT
        count = count + 1
    end
    return count
end

local function SquareFive(count)
    local c1, c2, c3, c4, c5 = columns[1], columns[2], columns[3], columns[4], columns[5]
    local g1, g2, g3, g4, g5 = 0, 0, 0, 0, 0
    local n11, n12, n13, n14, n15, n22, n23, n24, n25 = 0, 0, 0, 0, 0, 0, 0, 0, 0
    local n33, n34, n35, n44, n45, n55 = 0, 0, 0, 0, 0, 0
    for i = 1, count do
        local a1, a2, a3, a4, a5, b = c1[i], c2[i], c3[i], c4[i], c5[i], base[i]
        g1 = g1 + a1 * b
        g2 = g2 + a2 * b
        g3 = g3 + a3 * b
        g4 = g4 + a4 * b
        g5 = g5 + a5 * b
        n11 = n11 + a1 * a1
        n12 = n12 + a1 * a2
        n13 = n13 + a1 * a3
        n14 = n14 + a1 * a4
        n15 = n15 + a1 * a5
        n22 = n22 + a2 * a2
        n23 = n23 + a2 * a3
        n24 = n24 + a2 * a4
        n25 = n25 + a2 * a5
        n33 = n33 + a3 * a3
        n34 = n34 + a3 * a4
        n35 = n35 + a3 * a5
        n44 = n44 + a4 * a4
        n45 = n45 + a4 * a5
        n55 = n55 + a5 * a5
    end
    gradient[1], gradient[2], gradient[3], gradient[4], gradient[5] = g1, g2, g3, g4, g5
    local line1 = normal[1]
    line1[1], line1[2], line1[3], line1[4], line1[5] = n11, n12, n13, n14, n15
    local line2 = normal[2]
    line2[1], line2[2], line2[3], line2[4], line2[5] = n12, n22, n23, n24, n25
    local line3 = normal[3]
    line3[1], line3[2], line3[3], line3[4], line3[5] = n13, n23, n33, n34, n35
    local line4 = normal[4]
    line4[1], line4[2], line4[3], line4[4], line4[5] = n14, n24, n34, n44, n45
    local line5 = normal[5]
    line5[1], line5[2], line5[3], line5[4], line5[5] = n15, n25, n35, n45, n55
end

local function SquareSeven(count)
    local c1, c2, c3, c4, c5, c6, c7 = columns[1], columns[2], columns[3], columns[4], columns[5], columns[6],
        columns[7]
    local g1, g2, g3, g4, g5, g6, g7 = 0, 0, 0, 0, 0, 0, 0
    local n11, n12, n13, n14, n15, n16, n17, n22, n23 = 0, 0, 0, 0, 0, 0, 0, 0, 0
    local n24, n25, n26, n27, n33, n34, n35, n36, n37 = 0, 0, 0, 0, 0, 0, 0, 0, 0
    local n44, n45, n46, n47, n55, n56, n57, n66, n67 = 0, 0, 0, 0, 0, 0, 0, 0, 0
    local n77 = 0
    for i = 1, count do
        local a1, a2, a3, a4, a5, a6, a7, b = c1[i], c2[i], c3[i], c4[i], c5[i], c6[i], c7[i], base[i]
        g1 = g1 + a1 * b
        g2 = g2 + a2 * b
        g3 = g3 + a3 * b
        g4 = g4 + a4 * b
        g5 = g5 + a5 * b
        g6 = g6 + a6 * b
        g7 = g7 + a7 * b
        n11 = n11 + a1 * a1
        n12 = n12 + a1 * a2
        n13 = n13 + a1 * a3
        n14 = n14 + a1 * a4
        n15 = n15 + a1 * a5
        n16 = n16 + a1 * a6
        n17 = n17 + a1 * a7
        n22 = n22 + a2 * a2
        n23 = n23 + a2 * a3
        n24 = n24 + a2 * a4
        n25 = n25 + a2 * a5
        n26 = n26 + a2 * a6
        n27 = n27 + a2 * a7
        n33 = n33 + a3 * a3
        n34 = n34 + a3 * a4
        n35 = n35 + a3 * a5
        n36 = n36 + a3 * a6
        n37 = n37 + a3 * a7
        n44 = n44 + a4 * a4
        n45 = n45 + a4 * a5
        n46 = n46 + a4 * a6
        n47 = n47 + a4 * a7
        n55 = n55 + a5 * a5
        n56 = n56 + a5 * a6
        n57 = n57 + a5 * a7
        n66 = n66 + a6 * a6
        n67 = n67 + a6 * a7
        n77 = n77 + a7 * a7
    end
    gradient[1], gradient[2], gradient[3], gradient[4], gradient[5], gradient[6], gradient[7] = g1, g2, g3, g4, g5,
        g6, g7
    local line1 = normal[1]
    line1[1], line1[2], line1[3], line1[4], line1[5], line1[6], line1[7] = n11, n12, n13, n14, n15, n16, n17
    local line2 = normal[2]
    line2[1], line2[2], line2[3], line2[4], line2[5], line2[6], line2[7] = n12, n22, n23, n24, n25, n26, n27
    local line3 = normal[3]
    line3[1], line3[2], line3[3], line3[4], line3[5], line3[6], line3[7] = n13, n23, n33, n34, n35, n36, n37
    local line4 = normal[4]
    line4[1], line4[2], line4[3], line4[4], line4[5], line4[6], line4[7] = n14, n24, n34, n44, n45, n46, n47
    local line5 = normal[5]
    line5[1], line5[2], line5[3], line5[4], line5[5], line5[6], line5[7] = n15, n25, n35, n45, n55, n56, n57
    local line6 = normal[6]
    line6[1], line6[2], line6[3], line6[4], line6[5], line6[6], line6[7] = n16, n26, n36, n46, n56, n66, n67
    local line7 = normal[7]
    line7[1], line7[2], line7[3], line7[4], line7[5], line7[6], line7[7] = n17, n27, n37, n47, n57, n67, n77
end

local function Square(n, count)
    if n == 5 then
        return SquareFive(count)
    elseif n == 7 then
        return SquareSeven(count)
    end
    for k = 1, n do
        local first = columns[k]
        local sum = 0
        for index = 1, count do
            sum = sum + first[index] * base[index]
        end
        gradient[k] = sum
        for l = k, n do
            local second = columns[l]
            local dot = 0
            for index = 1, count do
                dot = dot + first[index] * second[index]
            end
            normal[k][l], normal[l][k] = dot, dot
        end
    end
end

local function Fit(q, n, rounds)
    local count = Jacobian(q, n)
    local cost = 0
    for index = 1, count do
        cost = cost + base[index] * base[index]
    end
    local damping = 1e-3
    for round = 1, rounds do
        if round > 1 then
            Jacobian(q, n)
        end
        Square(n, count)

        local gained
        for _ = 1, 5 do
            for k = 1, n do
                local line, from = damped[k], normal[k]
                for l = 1, n do
                    line[l] = from[l]
                end
                line[k] = from[k] * (1 + damping) + 1e-12
                change[k] = -gradient[k]
            end
            if SolveLinear(damped, change, n) then
                local gain = 0
                for k = 1, n do
                    local line, sum = normal[k], 2 * gradient[k]
                    for l = 1, n do
                        sum = sum + line[l] * change[l]
                    end
                    gain = gain - change[k] * sum
                end
                if damping < 1 and gain < K.CONVERGED * (1 + cost) then
                    return cost
                end
                for k = 1, n do
                    guess[k] = q[k] + change[k]
                end
                Residuals(guess, n, trial)
                local now = 0
                for index = 1, count do
                    now = now + trial[index] * trial[index]
                end
                if now < cost then
                    for k = 1, n do
                        q[k] = guess[k]
                    end
                    gained = cost - now
                    base, trial, cost = trial, base, now
                    damping = damping / 5
                    break
                end
            end
            damping = damping * 6
        end
        if not gained or gained < K.CONVERGED * (1 + cost) then
            break
        end
    end
    return cost
end

local function Miss()
    local sum, count, told = 0, 0, 0
    for index = 1, used do
        local weight = use[index].weight
        if weight > 0 then
            local across, upright = 2 * index - 1, 2 * index
            local mx, my = base[across] / weight, base[upright] / weight
            sum, count = sum + mx * mx + my * my, count + 1
            if abs(columns[4][across]) + abs(columns[5][across]) > weight then
                told = told + 1
            end
            if abs(columns[4][upright]) + abs(columns[5][upright]) > weight then
                told = told + 1
            end
        end
    end
    return count > 0 and sqrt(sum / count) or math.huge, count, told
end

local function Worth(rms, count)
    return math.max(rms * sqrt(count), K.EXACT)
end

local found = {}
local function Sureness(n, sharper, heightKnown)
    for unknown = 1, 3 do
        for k = 1, n do
            local line, from = damped[k], normal[k]
            for l = 1, n do
                line[l] = from[l] * sharper
            end
            local spring = (k <= 2 and prior.flat ^ 2) or (k == 3 and prior.tall ^ 2) or 0
            line[k] = (from[k] - spring) * sharper + (heightKnown and k == 3 and spring or 0) + 1e-9
            change[k] = k == unknown and 1 or 0
        end
        if not SolveLinear(damped, change, n) then
            return math.huge, math.huge
        end
        found[unknown] = change[unknown] > 0 and change[unknown] or math.huge
    end
    return sqrt(found[1] + found[2]), sqrt(found[3])
end

local spare, ways, spreads = {}, { {}, {}, {} }, { {}, {}, {} }
local function Hold(q, n, sharper)
    local cy, sy, cp, sp = cos(q[4]), sin(q[4]), cos(q[5]), sin(q[5])
    ways[1][1], ways[1][2], ways[1][3] = sy, -cy, 0
    ways[2][1], ways[2][2], ways[2][3] = cp * cy, cp * sy, -sp
    ways[3][1], ways[3][2], ways[3][3] = sp * cy, sp * sy, cp
    local count = Jacobian(q, n)
    local x, y, z, reach = q[1], q[2], q[3], K.REACH
    for k = 1, 3 do
        local way, column = ways[k], columns[k]
        q[1], q[2], q[3] = x + way[1] * reach, y + way[2] * reach, z + way[3] * reach
        Residuals(q, n, trial)
        q[1], q[2], q[3] = x - way[1] * reach, y - way[2] * reach, z - way[3] * reach
        Residuals(q, n, spare)
        for index = 1, count do
            local onward, backward = trial[index] - base[index], base[index] - spare[index]
            if onward * backward > 0 then
                column[index] = (abs(onward) < abs(backward) and onward or backward) / reach
            else
                column[index] = 0
            end
        end
    end
    q[1], q[2], q[3] = x, y, z
    Square(n, count)
    if n > 7 then
        local tie = K.FACE_WEIGHT * K.FACE_WEIGHT
        normal[4][4], normal[8][8] = normal[4][4] - tie, normal[8][8] - tie
        normal[4][8], normal[8][4] = normal[4][8] + tie, normal[8][4] + tie
    end

    for way = 1, 3 do
        for k = 1, n do
            local line, from = damped[k], normal[k]
            for l = 1, n do
                line[l] = from[l] * sharper
            end
            line[k] = line[k] + 1e-9
            change[k] = k == way and 1 or 0
        end
        if not SolveLinear(damped, change, n) or change[way] <= 0 then
            return math.huge, math.huge
        end
        local spread = spreads[way]
        spread[1], spread[2], spread[3] = change[1], change[2], change[3]
    end
    local flat, tall = 0, 0
    for a = 1, 3 do
        for b = 1, 3 do
            local spread = spreads[a][b]
            flat = flat + (ways[a][1] * ways[b][1] + ways[a][2] * ways[b][2]) * spread
            tall = tall + ways[a][3] * ways[b][3] * spread
        end
    end
    return sqrt(math.max(flat, 0)), sqrt(math.max(tall, 0))
end

local function SetPrior(x, y, z, flat, tall)
    prior.x, prior.y, prior.z, prior.flat, prior.tall = x, y, z, 1 / flat, 1 / tall
end

local function PriorOpen(q)
    local low, top = 0, 0
    for index = 1, used do
        local sample = use[index]
        if sample.weight > 0 then
            low, top = low + (sample.kind == K.LOW and 1 or 0), top + (sample.kind == K.TOP and 1 or 0)
        end
    end
    local cy, sy, cp, sp = cos(q[4]), sin(q[4]), cos(q[5]), sin(q[5])
    if top > low then
        return cp * cy, cp * sy, -sp, true
    end
    return sp * cy, sp * sy, cp
end

local function PriorJudge(hit, q, n, sharper, x, y, z, dx, dy, dz, gate)
    local try = hit.q or {}
    hit.q = try
    for k = 1, 8 do
        try[k] = q[k]
    end
    try[1], try[2], try[3] = x + hit.t * dx, y + hit.t * dy, z + hit.t * dz
    hit.x, hit.y, hit.z = try[1], try[2], try[3] - K.EYE
    SetPrior(try[1], try[2], try[3], math.huge, K.FLOOR_TALL * abs(dz / hit.slope) * sqrt(sharper))
    Fit(try, n, 4)
    local rms = Miss()
    hit.flat, hit.tall = Hold(try, n, sharper)
    hit.miss, hit.close, hit.loose = math.huge, false, false
    if rms > K.GOOD or abs(try[5]) >= K.STEEP or abs(try[1] - seeking.x) > seeking.halfX + K.OUTSIDE
        or abs(try[2] - seeking.y) > seeking.halfY + K.OUTSIDE or abs(try[3] - seeking.z) > gate then
        return
    end
    local slack = K.FLOOR_KIND * min(hit.flat, K.FLOOR_SURE)
    if hit.flat <= K.FLOOR_SURE then
        local kind = Ground.Kind(runningMap, try[1], try[2], try[3] - K.EYE, slack)
        if kind ~= nil and kind ~= IsIndoors() then
            return
        end
        if Ground.Named(runningMap, try[1], try[2], try[3] - K.EYE, slack, GetMinimapZoneText()) == false then
            return
        end
    end
    hit.miss = rms
    local was = home.known
    if was then
        local walk = home.near + K.WARM_WALK * way
        local off, rise = sqrt((try[1] - was.x) ^ 2 + (try[2] - was.y) ^ 2), try[3] - was.z
        if off <= min(walk, K.FLOOR_BESIDE) + slack then
            local level = Ground.Along(runningMap, was.x, was.y, was.z - K.EYE, hit.x, hit.y)
            hit.close = level ~= nil and abs(level - hit.z) <= K.FLOOR_TALL
        end
        hit.loose = not hit.close and max(off - slack, 0) ^ 2 + rise * rise <= walk * walk
    end
end

local function PriorBeside(count, side, q, n, sharper, dx, dy, dz, from, to, gate)
    local hits, sides, x, y, z = prior.hits, prior.sides, q[1], q[2], q[3]
    local flat = sqrt(dx * dx + dy * dy)
    local wide, ax, ay = (3 * side + 4) ^ 2, 1, 0
    if flat > 1e-3 then
        ax, ay = dx / flat, dy / flat
    end
    for probe = 1, side < 2 * K.FLOOR_SIDE and 4 or 8 do
        local away = probe > 4 and side / 2 or side
        local px, py = x + away * ax, y + away * ay
        for index = 1, Ground.Cross(runningMap, px, py, z - K.EYE, dx, dy, dz, from, to, sides) do
            local hit = sides[index]
            local sx, sy, sz = px + hit.t * dx, py + hit.t * dy, z - K.EYE + hit.t * dz
            local same = false
            for other = 1, count do
                local old = hits[other]
                if not same and (old.x - sx) ^ 2 + (old.y - sy) ^ 2 <= wide then
                    local level = Ground.Along(runningMap, old.x, old.y, old.z, sx, sy)
                    same = level ~= nil and abs(level - sz) <= K.FLOOR_TALL
                end
            end
            if not same then
                count = count + 1
                hits[count], sides[index] = hit, hits[count]
                PriorJudge(hit, q, n, sharper, px, py, z, dx, dy, dz, gate)
            end
        end
        ax, ay = -ay, ax
        if probe == 4 then
            ax, ay = (ax - ay) * sqrt(0.5), (ax + ay) * sqrt(0.5)
        end
    end
    return count
end

local function PriorTally(count)
    local hits, least = prior.hits, math.huge
    for index = 1, count do
        least = min(least, hits[index].miss)
    end
    local most = sqrt(least * least + K.NOISE * K.NOISE)
    local best, fair, nearest, close, loose, side = nil, 0, nil, 0, false, K.FLOOR_SIDE
    for index = 1, count do
        local hit = hits[index]
        if hit.miss <= most and hit.miss < math.huge then
            best, fair, loose, side = hit, fair + 1, loose or hit.loose, max(side, min(hit.flat, K.FLOOR_SURE))
            if hit.close then
                nearest, close = hit, close + 1
            end
        end
    end
    return best, fair, nearest, close, loose, side
end

local function PriorStand(q, n, sharper)
    local dx, dy, dz = PriorOpen(q)
    if abs(dz) < K.FLOOR_LEVEL or IsSwimming() or IsFalling() then
        return math.huge, math.huge
    end

    local x, y, z, hits = q[1], q[2], q[3], prior.hits
    local reach = (seeking.flat + K.OUTSIDE) / max(sqrt(dx * dx + dy * dy), 1e-3)
    local gate = seeking.gate or seeking.tall + K.OUTSIDE
    local from, to = (seeking.z - gate - z) / dz, (seeking.z + gate - z) / dz
    from, to = max(min(from, to), -reach), min(max(from, to), reach)
    local count = Ground.Cross(runningMap, x, y, z - K.EYE, dx, dy, dz, from, to, hits)
    for index = 1, count do
        PriorJudge(hits[index], q, n, sharper, x, y, z, dx, dy, dz, gate)
    end
    local best, fair, nearest, close, loose, side = PriorTally(count)
    local was = home.known
    local walk = was and home.near + K.WARM_WALK * way
    if was and walk <= K.FLOOR_BESIDE then
        local along = (was.x - x) * dx + (was.y - y) * dy + (was.z - z) * dz
        local wide = walk + K.FLOOR_KIND * K.FLOOR_SURE
        count = PriorBeside(count, fair > 0 and side or K.SURE, q, n, sharper, dx, dy, dz, max(from, along - wide),
            min(to, along + wide), gate)
        best, fair, nearest, close, loose, side = PriorTally(count)
    end
    local sure = K.FLOOR_SURE
    if close == 1 and not loose then
        best = nearest
    else
        sure = K.SURE
        if fair == 1 then
            count = PriorBeside(count, side, q, n, sharper, dx, dy, dz, max(from, best.t - K.FLOOR_BESIDE),
                min(to, best.t + K.FLOOR_BESIDE), gate)
            best, fair = PriorTally(count)
        end
        if fair ~= 1 then
            return math.huge, math.huge
        end
    end
    if best.flat > sure then
        return math.huge, math.huge
    end
    for k = 1, 8 do
        q[k] = best.q[k]
    end
    return best.flat, best.tall
end

local function Date(now)
    for _, sample in ipairs(samples) do
        sample.ox, sample.oy, sample.age = sample.trackX - trackX, sample.trackY - trackY, sample.time - now
        sample.walked = way - sample.way
    end
end

local function Retrace(q, n)
    local facing, swing = n > 7 and q[8] or q[4], swerve and q[6] or 0
    for _, sample in ipairs(samples) do
        local along = facing + swing * sample.age / 2 + lead
        sample.trackX, sample.trackY = trackX - sample.walked * cos(along), trackY - sample.walked * sin(along)
    end
end

local function Take(since)
    used = 0
    for _, sample in ipairs(samples) do
        if not since or sample.time >= since then
            used = used + 1
            use[used] = sample
            sample.weight = 1 / K.NOISE
        end
    end
    for index = used + 1, #use do
        use[index] = nil
    end
    return used
end

local function Weigh(q, n, cut)
    for index = 1, used do
        use[index].weight = 1 / K.NOISE
    end
    Residuals(q, n, base)
    local softened = 0
    for index = 1, used do
        local worst = max(abs(base[2 * index - 1]), abs(base[2 * index])) * K.NOISE
        if worst > cut then
            use[index].weight = sqrt(cut / worst) / K.NOISE
            softened = softened + 1
        end
    end
    return softened
end

local sifts = 0
local function Sift(q, n, far, counted)
    sifts = sifts + 1
    if not counted then
        for index = 1, used do
            use[index].weight = 1 / K.NOISE
        end
        Residuals(q, n, base)
    end
    local kept, pins, coreKept, core = 0, 0, 0, 0
    for index = 1, used do
        local sample = use[index]
        local fits = max(abs(base[2 * index - 1]), abs(base[2 * index])) * K.NOISE <= far
        if sample.kind ~= K.SIDE then
            core, coreKept = core + 1, coreKept + (fits and 1 or 0)
        end
        if fits then
            kept = kept + 1
            local node = sample.node
            if node.sift ~= sifts then
                node.sift, pins = sifts, pins + 1
            end
        else
            sample.weight = 0
        end
    end
    return kept, pins, coreKept, core
end

local function Explains(kept, pins, coreKept, core)
    last.side, last.sideKept = used - core, kept - coreKept
    return pins >= K.MIN_PINS and (kept >= K.KEEP * used or coreKept >= K.KEEP * core and coreKept >= K.MIN_READ)
end

local function ForgetLines()
    for index = #lines, 1, -1 do
        lines[index] = nil
    end
    meet.ok = false
    pulled.x, pulled.y, pulled.z, pulled.unsure = 0, 0, 0, 0
end

local function View(zoom)
    local cy, sy, cp, sp = cos(est.yaw), sin(est.yaw), cos(est.pitch), sin(est.pitch)
    local fx, fy, fz = cp * cy, cp * sy, -sp
    return est.x - fx * zoom, est.y - fy * zoom, est.z - fz * zoom, fx, fy, fz
end

local function AddLine(now, zoom)
    local kept = 0
    for index = 1, #lines do
        local line = lines[index]
        if now - line.time <= K.LINE_AGE and way - line.way <= K.LINE_WAY then
            kept = kept + 1
            lines[kept] = line
        end
    end
    for index = kept + 1, #lines do
        lines[index] = nil
    end
    local x, y, z, fx, fy, fz = View(zoom)
    local line = lines[kept]
    if not (line and line.fx * fx + line.fy * fy + line.fz * fz > cos(K.LINE_TURN)) then
        line = {}
        lines[kept + 1] = line
    end
    line.x, line.y, line.z, line.fx, line.fy, line.fz, line.zoom = x, y, z, fx, fy, fz, zoom
    line.trackX, line.trackY, line.way, line.time = trackX, trackY, way, now
    line.driftFlat, line.driftTall = driftFlat, driftTall
    line.flat, line.tall = max(est.spread, K.LINE_LEAST), max(est.tall, K.LINE_LEAST)
end

local function Meet()
    meet.ok = false
    local share = K.LINE_PRIOR / (1 + K.LINE_PRIOR)
    for _ = 1, 3 do
        local count = #lines
        if count < 2 then
            return
        end
        for index = 1, count do
            local line = lines[index]
            local level = 1 / (line.flat + driftFlat - line.driftFlat) ^ 2
            local upright = 1 / (line.tall + driftTall - line.driftTall) ^ 2
            line.level, line.upright = level, upright
            line.bx, line.by, line.bz = line.x + trackX - line.trackX, line.y + trackY - line.trackY, line.z
            line.ax, line.ay, line.az = level * line.fx, level * line.fy, upright * line.fz
            line.s = (line.ax * line.fx + line.ay * line.fy + line.az * line.fz) * (1 + K.LINE_PRIOR)
            line.held = nil
        end
        local hx, hy, hz, i11, i12, i13, i22, i23, i33
        for _ = 1, 4 do
            local n11, n12, n13, n22, n23, n33, rx, ry, rz = 0, 0, 0, 0, 0, 0, 0, 0, 0
            for index = 1, count do
                local line = lines[index]
                local level, upright, bx, by, bz = line.level, line.upright, line.bx, line.by, line.bz
                if line.held then
                    local r = line.held
                    n11, n22, n33 = n11 + level, n22 + level, n33 + upright
                    rx, ry = rx + level * (bx + r * line.fx), ry + level * (by + r * line.fy)
                    rz = rz + upright * (bz + r * line.fz)
                else
                    local ax, ay, az, s = line.ax, line.ay, line.az, line.s
                    local a11, a12, a13 = level - ax * ax / s, -ax * ay / s, -ax * az / s
                    local a22, a23, a33 = level - ay * ay / s, -ay * az / s, upright - az * az / s
                    n11, n12, n13, n22, n23, n33 = n11 + a11, n12 + a12, n13 + a13, n22 + a22, n23 + a23, n33 + a33
                    local held = share * line.zoom
                    rx = rx + a11 * bx + a12 * by + a13 * bz + ax * held
                    ry = ry + a12 * bx + a22 * by + a23 * bz + ay * held
                    rz = rz + a13 * bx + a23 * by + a33 * bz + az * held
                end
            end
            local c11, c12, c13 = n22 * n33 - n23 * n23, n13 * n23 - n12 * n33, n12 * n23 - n13 * n22
            local det = n11 * c11 + n12 * c12 + n13 * c13
            if not (det > 1e-12) then
                return
            end
            i11, i12, i13 = c11 / det, c12 / det, c13 / det
            i22, i23 = (n11 * n33 - n13 * n13) / det, (n12 * n13 - n11 * n23) / det
            i33 = (n11 * n22 - n12 * n12) / det
            hx = i11 * rx + i12 * ry + i13 * rz
            hy = i12 * rx + i22 * ry + i23 * rz
            hz = i13 * rx + i23 * ry + i33 * rz
            local changed = false
            for index = 1, count do
                local line = lines[index]
                local r = (line.ax * (hx - line.bx) + line.ay * (hy - line.by) + line.az * (hz - line.bz)) / line.s
                    + share * line.zoom
                local held = (r > line.zoom and line.zoom) or (r < 0 and 0) or nil
                line.r = held or r
                if held ~= line.held then
                    line.held, changed = held, true
                end
            end
            if not changed then
                break
            end
        end
        local worst, at = 0, nil
        for index = 1, count do
            local line = lines[index]
            local r = line.r
            local dx, dy, dz = hx - line.bx - r * line.fx, hy - line.by - r * line.fy, hz - line.bz - r * line.fz
            local off = line.level * (dx * dx + dy * dy) + line.upright * dz * dz
            if off > worst then
                worst, at = off, index
            end
        end
        if count < 3 or worst <= K.LINE_OUT * K.LINE_OUT then
            meet.ok, meet.x, meet.y, meet.z = true, hx, hy, hz
            meet.trackX, meet.trackY, meet.way, meet.drift = trackX, trackY, way, driftFlat
            meet.i11, meet.i12, meet.i13, meet.i22, meet.i23, meet.i33 = i11, i12, i13, i22, i23, i33
            return
        end
        table.remove(lines, at)
    end
end

local function Pull(zoom)
    pulled.x, pulled.y, pulled.z, pulled.unsure = 0, 0, 0, 0
    if not meet.ok then
        return
    elseif way - meet.way > K.LINE_WAY then
        ForgetLines()
        return
    end
    local _, _, _, fx, fy, fz = View(zoom)
    local hx, hy, hz = meet.x + trackX - meet.trackX, meet.y + trackY - meet.trackY, meet.z
    local reach = zoom + fx * (hx - est.x) + fy * (hy - est.y) + fz * (hz - est.z)
    local back = zoom - min(max(reach, 0), zoom)
    if back <= 0 then
        return
    end
    local along = fx * fx * meet.i11 + fy * fy * meet.i22 + fz * fz * meet.i33
        + 2 * (fx * fy * meet.i12 + fx * fz * meet.i13 + fy * fz * meet.i23)
    local drift = driftFlat - meet.drift
    local unsure = sqrt(max(along, 0) + est.spread * est.spread + drift * drift)
    local doubt = K.LINE_SURE * unsure
    back = back * back * back / (back * back + doubt * doubt)
    pulled.x, pulled.y, pulled.z, pulled.unsure = -back * fx, -back * fy, -back * fz, unsure
end

local function Bearing(sample, cx, cy, cz)
    local node = sample.node
    local dx, dy = node[1] - cx - sample.ox, node[2] - cy - sample.oy
    return atan2(dy, dx), (node[3] - cz) / sqrt(dx * dx + dy * dy)
end

local function TurnOf(sample, bearing, rise, sp, cp)
    local kind = sample.kind
    local mx, my = sample.x - halfW, sample.y - halfH
    local a, b, c, lift, round = 1, 0, 0, 0, 0
    local side = mx > 0 and 1 or -1
    local top = screenH - markH
    for _ = 1, 3 do
        if kind == K.LOW then
            local t = sample.tan
            b, c = t * cp, t * rise * sp
        elseif kind == K.TOP then
            local t = sample.tan
            lift = sample.delta * tanV
            b, c = -t * (sp + lift * cp), t * rise * (cp - lift * sp)
        elseif kind == K.SIDE then
            if top - markH < 1 then
                return nil, true
            end
            round = front + (top - sample.y - markH / 2) / (top - markH) * (back - front)
            if round < front + K.PULL or round > back - K.BLEND then
                return nil, true
            end
            a, b, c = side * cos(round), -sin(round) * cp, -sin(round) * rise * sp
        else
            if mx * mx + my * my < 900 or abs(mx) > reachX then
                return nil, true
            end
            a, b, c = my, -mx * sp, mx * rise * cp
        end
        local reach = sqrt(a * a + b * b)
        if reach < 1e-9 or abs(c) > reach then
            return
        end

        local swing, lean = asin(c / reach), atan2(b, a)
        local u, turn = swing - lean, nil
        for _ = 1, 2 do
            local su, cu = sin(u), cos(u)
            local ahead, up = cu * cp - rise * sp, cu * sp + rise * cp
            local around = atan2(abs(su), ahead)
            local fits
            if kind == K.LOW then
                fits = around >= back
            elseif kind == K.TOP then
                fits = around <= frontEnd and up + lift * ahead > 0.3 * tanV * ahead
            elseif kind == K.SIDE then
                fits = su * side > 0 and abs(around - round) < 1e-3
            else
                fits = around <= frontEnd and mx * su + my * up > 0
            end
            if fits then
                turn = u
                break
            end
            u = pi - swing - lean
        end
        if not turn then
            return
        elseif kind ~= K.SIDE then
            return bearing + turn
        end

        local beyond = round - front
        local level = cos(beyond) * cos(turn) + side * sin(beyond) * sin(turn)
        local depth = abs(level * cp - rise * sp)
        local seen = screenH - markH
        if depth > 1e-6 then
            seen = math.min(halfH + halfH * (level * sp + rise * cp) / (depth * tanV) + markH / 2, seen)
        end
        if seen < markH then
            seen = markH
        end
        if abs(seen - top) < 0.5 then
            return bearing + turn
        end
        top = seen
    end
    return nil, true
end

local turns, stamps = {}, {}
local function Agree(picks, bearings, rises, pitch)
    local sp, cp = sin(pitch), cos(pitch)
    local count, against, sumS, sumC, middle = 0, 0, 0, 0, 0
    for index = 1, #picks do
        local sample = picks[index]
        local yaw, mute = TurnOf(sample, bearings[index], rises[index], sp, cp)
        if yaw then
            count = count + 1
            turns[count], stamps[count] = yaw, sample.age
            sumS, sumC, middle = sumS + sin(yaw), sumC + cos(yaw), middle + sample.age
        elseif not mute then
            against = against + 1
        end
    end
    if count < K.MIN_PINS then
        return
    end

    local mean = atan2(sumS, sumC)
    middle = middle / count
    for index = 1, count do
        turns[index], stamps[index] = Turn(turns[index] - mean), stamps[index] - middle
    end
    local level, rate, gate = 0, 0, 0
    for step = 1, #K.GATES do
        gate = K.GATES[step]
        local inside, sumT, sumO, sumTT, sumTO = 0, 0, 0, 0, 0
        for index = 1, count do
            local t, off = stamps[index], turns[index]
            if abs(off - level - rate * t) < gate then
                inside, sumT, sumO, sumTT, sumTO = inside + 1, sumT + t, sumO + off, sumTT + t * t, sumTO + t * off
            end
        end
        if inside < 4 then
            return
        end
        local spread = inside * sumTT - sumT * sumT
        if inside >= 6 and spread > 1e-4 * inside * inside then
            rate = (inside * sumTO - sumT * sumO) / spread
            level = (sumO - rate * sumT) / inside
        else
            level, rate = sumO / inside, 0
        end
    end
    local total = against * gate * gate
    for index = 1, count do
        local off = turns[index] - level - rate * stamps[index]
        total = total + math.min(off * off, gate * gate)
    end
    return total / (count + against), mean + level, rate, middle
end

local offs, ages = {}, {}
local function TurnLine(now, span)
    local zoom = GetCameraZoom()
    local cy, sy, cp, sp = cos(est.yaw), sin(est.yaw), cos(est.pitch), sin(est.pitch)
    local camX, camY, camZ = est.x - cp * cy * zoom, est.y - cp * sy * zoom, est.z + sp * zoom
    local count = 0
    for index = #samples, 1, -1 do
        local sample = samples[index]
        if now - sample.time > span then
            break
        end
        local bearing, rise = Bearing(sample, camX, camY, camZ)
        local yaw = TurnOf(sample, bearing, rise, sp, cp)
        if yaw then
            count = count + 1
            offs[count], ages[count] = Turn(yaw - est.yaw), sample.age
        end
    end

    local level, rate, scatter
    for _ = 1, 2 do
        if count < 4 then
            return
        end
        local sumT, sumO, sumTT, sumTO = 0, 0, 0, 0
        for index = 1, count do
            local t, off = ages[index], offs[index]
            sumT, sumO, sumTT, sumTO = sumT + t, sumO + off, sumTT + t * t, sumTO + t * off
        end
        local spread = count * sumTT - sumT * sumT
        rate = spread > 1e-9 and (count * sumTO - sumT * sumO) / spread or 0
        level = (sumO - rate * sumT) / count

        local sum, worst = 0, 0
        for index = 1, count do
            local off = offs[index] - level - rate * ages[index]
            sum, worst = sum + off * off, math.max(worst, abs(off))
        end
        scatter = sqrt(sum / count)
        local limit = math.max(2.5 * scatter, math.rad(2))
        if worst <= limit then
            break
        end
        local kept = 0
        for index = 1, count do
            if abs(offs[index] - level - rate * ages[index]) <= limit then
                kept = kept + 1
                offs[kept], ages[kept] = offs[index], ages[index]
            end
        end
        count = kept
    end
    return est.yaw + level, rate, scatter
end

local function Kinds()
    local kinds = last.kinds
    kinds[K.FREE], kinds[K.TOP], kinds[K.LOW], kinds[K.SIDE] = 0, 0, 0, 0
    for _, sample in ipairs(samples) do
        kinds[sample.kind] = kinds[sample.kind] + 1
    end
end

local function Accept(q, n, rms, count, now, flat, tall)
    est = est or {}
    est.x, est.y, est.z, est.yaw, est.pitch, est.rate = q[1], q[2], q[3], Turn(q[4]), q[5], n > 5 and q[6] or 0
    est.spread, est.tall, est.seen, est.sure = flat, tall, now, true
    last.rms, last.used = rms, count
end

local function Scan(now, since)
    local picks, seen = {}, {}
    for index = #samples, 1, -1 do
        local sample = samples[index]
        if since and sample.time < since then
            break
        end
        if not seen[sample.node] then
            seen[sample.node] = true
            picks[#picks + 1] = { node = sample.node, kind = sample.kind, x = sample.x, y = sample.y,
                tan = sample.tan, delta = sample.delta, ox = sample.ox, oy = sample.oy, age = sample.age }
        end
    end
    if #picks < K.MIN_PINS + 1 then
        return
    end

    local x, y, z, halfX, halfY, flat, tall = home.x, home.y, home.z, home.halfX, home.halfY, home.flat, home.tall
    if est and est.spread <= K.GRID then
        local half = max(2 * est.spread, 60)
        x, y, z, halfX, halfY, flat, tall = est.x, est.y, est.z, half, half, half, max(est.tall, 40)
    end
    local countX, countY = max(1, math.ceil(2 * halfX / K.GRID)), max(1, math.ceil(2 * halfY / K.GRID))
    return { picks = picks, countX = countX, countY = countY, cell = 0, cells = countX * countY, tries = {}, at = 1,
        since = since, stamp = now, x = x, y = y, z = z, halfX = halfX, halfY = halfY, flat = flat, tall = tall }
end

local bearings, rises = {}, {}
local function Survey(began)
    local scan = seeking
    local picks, tries = scan.picks, scan.tries
    while scan.cell < scan.cells do
        if debugprofilestop() - began > K.BUDGET then
            return false
        end
        local cell = scan.cell
        scan.cell = cell + 1
        local i, j = math.floor(cell / scan.countY) + 1, cell % scan.countY + 1
        local cx = scan.x + scan.halfX * ((2 * i - 1) / scan.countX - 1)
        local cy = scan.y + scan.halfY * ((2 * j - 1) / scan.countY - 1)
        for index = 1, #picks do
            bearings[index], rises[index] = Bearing(picks[index], cx, cy, scan.z)
        end
        local best, bestYaw, bestPitch, bestRate, bestMiddle
        for pitch = K.PITCH_FROM, K.PITCH_TO + 1e-6, K.PITCH_STEP do
            local score, yaw, rate, middle = Agree(picks, bearings, rises, pitch)
            if score and (not best or score < best) then
                best, bestYaw, bestPitch, bestRate, bestMiddle = score, yaw, pitch, rate, middle
            end
        end
        if best then
            local at = #tries + 1
            for k = 1, #tries do
                if best < tries[k].score then
                    at = k
                    break
                end
            end
            if at <= K.TRIES then
                table.insert(tries, at, { score = best, x = cx, y = cy, yaw = bestYaw, pitch = bestPitch,
                    rate = bestRate, middle = bestMiddle })
                tries[K.TRIES + 1] = nil
            end
        end
    end
    return true
end

local function Settle(q, n, now, exact)
    local x, y, z = seeking.x, seeking.y, seeking.z
    if not Explains(Sift(q, n, K.FAR)) then
        return false
    end
    SetPrior(x, y, z, math.huge, math.huge)
    Fit(q, n, 12)
    if not Explains(Sift(q, n, K.FAR)) then
        return false
    end
    Fit(q, n, 4)
    local rms, count, told = Miss()
    local inside = abs(q[1] - x) <= seeking.halfX + K.OUTSIDE and abs(q[2] - y) <= seeking.halfY + K.OUTSIDE
        and abs(q[3] - z) <= seeking.tall + K.OUTSIDE
    local sharper = (K.NOISE / Worth(rms, count)) ^ 2
    if not exact or abs(q[6]) > K.STILL or abs(q[7]) > K.STILL then
        sharper = math.min(sharper, 1)
    end
    local flat, upright = Hold(q, n, sharper)
    if not last.rms or rms < last.rms then
        last.rms, last.used, last.told, last.within, last.inside = rms, count, told, flat, inside
    end
    local fair = rms <= K.GOOD and told >= K.FIRST_TOLD * n and inside and abs(q[5]) < K.STEEP
    local dbg = ns.__locDbg
    if not dbg or rms < dbg.rms then
        ns.__locDbg = { rms = rms, told = told, inside = inside, fair = fair, flat = flat, upright = upright,
            qx = q[1], qy = q[2], qz = q[3], sz = seeking.z, sx = seeking.x, sy = seeking.y,
            shx = seeking.halfX, shy = seeking.halfY, st = seeking.tall, n = n, q5 = q[5],
            sharper = sharper, stp = K.STEEP }
    end
    local sure = K.SURE
    if fair and (flat > sure or upright > sure) and Ground.Has(runningMap) then
        ns.__locFloorBranch = (ns.__locFloorBranch or 0) + 1
        local level, tall = PriorStand(q, n, sharper)
        if flat > sure then
            flat, upright, sure = level, tall, K.FLOOR_SURE
            ns.__locFloorUsed = (ns.__locFloorUsed or 0) + 1
        elseif level < math.huge then
            flat, upright = min(flat, level), tall
        end
    end
    if not (fair and flat <= sure) then
        return false
    end
    Accept(q, n, rms, count, now, flat, upright)
    ForgetLines()
    est.face = Turn(q[n > 7 and 8 or 4])
    est.markX, est.markY, est.slipX, est.slipY = trackX, trackY, 0, 0
    Retrace(q, n)
    stats.within = stats.within or flat
    return true
end

local function Try(now, began)
    local x, y, z, tall, since, zoom = seeking.x, seeking.y, seeking.z, seeking.tall, seeking.since, GetCameraZoom()
    local steered = IsMouselooking()
    swerve = steered or keys.turnLeft ~= keys.turnRight
    while seeking.at <= #seeking.tries and debugprofilestop() - began <= K.BUDGET do
        local try = seeking.tries[seeking.at]
        seeking.at = seeking.at + 1
        local cp, sp = cos(try.pitch), sin(try.pitch)
        local turned = try.yaw + try.rate * (now - seeking.stamp - try.middle)
        local q = { try.x + cp * cos(try.yaw) * zoom, try.y + cp * sin(try.yaw) * zoom, z - sp * zoom, turned,
            try.pitch, try.rate, 0, turned }
        SetPrior(x, y, z, seeking.flat, tall)
        local walked = Take(since) > 0 and use[1].walked > K.STRIDE
        local near = true
        for step, cut in ipairs(K.CUTS) do
            Weigh(q, 7, cut)
            Fit(q, 7, 6)
            if step == 2 and Sift(q, 7, K.ROUGHLY) < 0.5 * used then
                near = false
                break
            end
        end
        q[8] = q[4]
        if near and Settle(q, (walked and not steered) and 8 or 7, now, steered or not walked) then
            return true
        end
    end
    return false
end

local function Search(now)
    local began = debugprofilestop()
    Date(now)
    if not seeking then
        stats.searches = stats.searches + 1
        last.rms, last.used = nil, 0
        seeking = Scan(now)
        if not seeking then
            return false, false
        end
    end
    if not Survey(began) then
        return false, true
    end
    adrift = true
    local found = Try(now, began)
    adrift = false
    if found then
        seeking = nil
        return true
    elseif seeking.at <= #seeking.tries then
        return false, true
    elseif not seeking.since and samples[1] then
        seeking = Scan(now, now - 0.5 * (now - samples[1].time))
        if seeking then
            return false, true
        end
    end
    seeking = nil
    return false, false
end

local function Explain(q, n, rounds)
    local softened = Weigh(q, n, K.CUT)
    Fit(q, n, rounds)
    local kept, pins, coreKept, core = Sift(q, n, K.FAR, softened == 0)
    if not Explains(kept, pins, coreKept, core) then
        return false
    end
    if softened > 0 or kept < used then
        Fit(q, n, 4)
    end
    local rms, count, told = Miss()
    last.rms, last.used = rms, count
    if not (rms <= K.GOOD and told >= n + K.MIN_TOLD and abs(q[5]) < K.STEEP) then
        return false
    end
    local worth = Worth(rms, count)
    if worth <= K.NOISE then
        return true, rms, count, (K.NOISE / worth) ^ 2
    end
    for index = 1, used do
        local sample = use[index]
        if sample.weight > 0 then
            sample.weight = 1 / worth
        end
    end
    Fit(q, n, 4)
    return true, rms, count, 1
end

local function Follow(now)
    Date(now)
    local q = { est.x, est.y, est.z, est.yaw, est.pitch }
    local knownFlat, knownTall = est.spread, est.tall
    SetPrior(est.x, est.y, est.z, math.max(knownFlat, K.STIFF_FLAT), math.max(knownTall, K.STIFF_TALL))
    last.rms, last.used = nil, 0
    local function Keep(unknowns, n, rms, count, sharper, rested)
        local _, tall = Sureness(n, sharper)
        local held = Sureness(n, sharper, true)
        est.slipX, est.slipY = est.slipX + unknowns[1] - est.x, est.slipY + unknowns[2] - est.y
        local wentX, wentY = trackX - est.markX, trackY - est.markY
        local went = sqrt(wentX * wentX + wentY * wentY)
        if went >= K.STRIDE and went >= 3 * held then
            if not IsMouselooking() then
                local off = Turn(atan2(wentY + est.slipY, wentX + est.slipX) - atan2(wentY, wentX))
                est.face = Turn(est.face + K.FACE_GAIN * off)
            end
            est.markX, est.markY, est.slipX, est.slipY = trackX, trackY, 0, 0
        end
        Accept(unknowns, n, rms, count, now, math.min(held, knownFlat), math.min(tall, knownTall))
        local zoom = use[used].zoom
        if rested and speed == 0 and use[1].time >= stillSince then
            AddLine(now, zoom)
            Meet()
        end
        Pull(zoom)
    end
    if Take() >= K.MIN_READ then
        local fits, rms, count, sharper = Explain(q, 5, 5)
        if fits then
            Keep(q, 5, rms, count, sharper, true)
            return "good"
        end
    end

    local short = math.max(K.SHORT, 8 * hold * frameTime)
    local yaw, rate, scatter = TurnLine(now, short)
    if not yaw or scatter > K.SCATTER then
        return #samples >= #ring and "bad" or "few"
    end

    local turning = { est.x, est.y, est.z, yaw, est.pitch, rate, 0 }
    if Take() >= K.MIN_READ + 2 then
        local fits, rms, count, sharper = Explain(turning, 7, 6)
        if fits then
            Keep(turning, 7, rms, count, sharper)
            return "good"
        end
    end

    local rested = { est.x, est.y, est.z, yaw, est.pitch }
    if Take(now - math.max(K.RECENT, 12 * hold * frameTime)) >= K.MIN_READ then
        local fits, rms, count, sharper = Explain(rested, 5, 5)
        if fits then
            Keep(rested, 5, rms, count, sharper)
            return "good"
        end
    end

    SetPrior(est.x, est.y, est.z, 0.05, 0.05)
    local held = { est.x, est.y, est.z, yaw, est.pitch, rate, 0 }
    if Take(now - short) >= 4 then
        Weigh(held, 7, K.CUT)
        Fit(held, 7, 6)
        if Miss() <= K.ROUGH and abs(held[5]) < K.STEEP then
            yaw, est.pitch = held[4], held[5]
        end
    end
    est.yaw, est.rate, est.seen = Turn(yaw), rate, now
    return "rough"
end

local function Seek(now)
    local found, more = Search(now)
    if found then
        searching, lostSince = false, nil
        stats.found = stats.found + 1
        stats.first = stats.first or now - stats.start
    elseif not more then
        searchAt, searchGap = now + searchGap, min(searchGap * 1.5, K.SEARCH_GAP_MAX)
    end
end

local function Solve(now)
    local began = debugprofilestop()
    adrift = false
    if est then
        local outcome = Follow(now)
        if outcome == "good" then
            stats.fits = stats.fits + 1
            lostSince = nil
        elseif outcome == "rough" then
            stats.rough = stats.rough + 1
            lostSince = nil
        elseif outcome == "bad" then
            stats.failed = stats.failed + 1
            lostSince = lostSince or now
        end
        if est.spread > K.UNSURE then
            est.sure = false
        end
    end

    local lost = not est or not est.sure or (lostSince ~= nil and now - lostSince >= K.LOST_AFTER)
    if lost and not searching then
        searching, searchAt, searchGap = true, now, K.SEARCH_GAP
        stats.lost = stats.lost + 1
    elseif not lost then
        searching = false
    end
    if not searching then
        seeking = nil
    elseif seeking or now >= searchAt then
        Seek(now)
    end
    Kinds()
    stats.cost = stats.cost + (debugprofilestop() - began)
end

local function curFloorNum()
    local M = ns.MapModule
    local curId = M and M.curId
    if not (curId and curId ~= "") then return nil end
    local floor = M.CurFloorNum and M.CurFloorNum()
    if floor then return floor end
    local mwm = ns.MapWindowModule
    if mwm and mwm.curLayer and M.FloorNumAt then
        return M.FloorNumAt(curId, mwm.curLayer)
    end
end

local function PlanBox(mapId)
    local calib = ns.MapCalib and ns.MapCalib.Get
    local aff
    if calib then
        local M = ns.MapModule
        local curId = M and M.curId
        if curId and curId ~= "" then
            local floor = M.CurFloorNum and M.CurFloorNum()
            if not floor then
                local mwm = ns.MapWindowModule
                if mwm and mwm.curLayer and M.FloorNumAt then
                    floor = M.FloorNumAt(curId, mwm.curLayer)
                end
            end
            if floor then
                aff = calib(curId, floor)
                if not (aff and aff.a) then aff = nil end
            end
            if not aff then
                for f = 1, 9 do
                    aff = calib(curId, f)
                    if aff and aff.a then break end
                    aff = nil
                end
            end
        end
        if not aff then
            local slug = ns.InstanceMap and ns.InstanceMap.inst and ns.InstanceMap.inst[mapId]
            if slug then
                for floor = 1, 4 do
                    aff = calib(slug, floor)
                    if aff and aff.a then break end
                    aff = nil
                end
            end
        end
    end
    if aff then
        local A, B, C, D, E, F = aff.a, aff.b, aff.c, aff.d, aff.e, aff.f
        local det = A * E - B * D
        if det ~= 0 then
            local function world(mx, my)
                return (E * (mx - C) - B * (my - F)) / det, (-D * (mx - C) + A * (my - F)) / det
            end
            local x0, y0 = world(0, 0)
            local x1, y1 = world(1, 1)
            local x01, y01 = world(0, 1)
            local x10, y10 = world(1, 0)
            local minX = math.min(x0, x1, x01, x10)
            local maxX = math.max(x0, x1, x01, x10)
            local minY = math.min(y0, y1, y01, y10)
            local maxY = math.max(y0, y1, y01, y10)
            local box = { minX = minX, maxX = maxX, minY = minY, maxY = maxY }
            box.x, box.y = (minX + maxX) / 2, (minY + maxY) / 2
            box.halfX, box.halfY = (maxX - minX) / 2 + 50, (maxY - minY) / 2 + 50
            box.flat = sqrt(box.halfX ^ 2 + box.halfY ^ 2)
            box.z, box.tall = K.EYE, 180
            local zb = ns.PathAnchors and ns.PathAnchors.zbox and ns.PathAnchors.zbox[mapId]
            if zb then
                box.z, box.tall = zb.z, zb.tall
            end
            return box
        end
    end
    return nil
end

local function Coprime(a, b)
    while b ~= 0 do
        a, b = b, a % b
    end
    return a == 1
end

local function BuildRing(x, y)
    for _, node in ipairs(candidates) do
        node.range = sqrt((node[1] - x) ^ 2 + (node[2] - y) ^ 2)
        node.bearing = atan2(node[2] - y, node[1] - x)
    end
    table.sort(candidates, function(a, b)
        return a.range < b.range
    end)

    local taken, sectors, chosen = {}, {}, {}
    for _, node in ipairs(candidates) do
        if not node.refused then
            local sector = math.floor((node.bearing + pi) / (2 * pi) * K.SECTORS) % K.SECTORS
            if not sectors[sector] then
                sectors[sector], taken[node] = true, true
                chosen[#chosen + 1] = node
            end
        end
    end
    for _, node in ipairs(candidates) do
        if #chosen >= K.RING then
            break
        end
        if not node.refused and not taken[node] then
            chosen[#chosen + 1] = node
        end
    end
    table.sort(chosen, function(a, b)
        return a.bearing < b.bearing
    end)

    ring = {}
    local stride = math.max(1, math.floor(#chosen * 0.45 + 0.5))
    while not Coprime(stride, #chosen) do
        stride = stride + 1
    end
    for index = 1, #chosen do
        local node = chosen[(index * stride) % #chosen + 1]
        node.read = nil
        ring[index] = node
    end
    ringX, ringY = x, y
    ns.__locRing = {}
    for index = 1, #ring do
        ns.__locRing[index] = ring[index].id
    end
end

local function NextPin()
    local best, bestKey
    for _, node in ipairs(ring) do
        if not (current and current.node == node) then
            local key = node.read or 0
            if not best or key < bestKey then
                best, bestKey = node, key
            end
        end
    end
    return best
end

local function ShowMarker(shown)
    for name, alpha in pairs(K.MARKER_ALPHA) do
        SuperTrackedFrame:SetTargetAlphaForState(Enum.NavigationState[name], shown and alpha or 0)
    end
end

local function Mine(kind, id)
    return kind == K.PIN_TYPE and nodes[id] ~= nil
end

local function Remember()
    local track = C_SuperTrack
    local state = { entries = {}, active = track.GetHighestPrioritySuperTrackingType() }
    local function keep(kind, isSet, set)
        state.entries[#state.entries + 1] = { kind = kind, isSet = isSet, set = set }
    end

    local quest = track.GetSuperTrackedQuestID()
    if quest and quest ~= 0 then
        keep(K.TRACK.Quest, function()
            return track.GetSuperTrackedQuestID() == quest
        end, function()
            track.SetSuperTrackedQuestID(quest)
        end)
    end
    if track.IsSuperTrackingUserWaypoint() then
        keep(K.TRACK.UserWaypoint, track.IsSuperTrackingUserWaypoint, function()
            track.SetSuperTrackedUserWaypoint(true)
        end)
    end
    local contentType, contentId = track.GetSuperTrackedContent()
    if contentType ~= nil and contentId ~= nil then
        keep(K.TRACK.Content, function()
            local nowType, nowId = track.GetSuperTrackedContent()
            return nowType == contentType and nowId == contentId
        end, function()
            track.SetSuperTrackedContent(contentType, contentId)
        end)
    end
    local vignette = track.GetSuperTrackedVignette()
    if vignette then
        keep(K.TRACK.Vignette, function()
            return track.GetSuperTrackedVignette() == vignette
        end, function()
            track.SetSuperTrackedVignette(vignette)
        end)
    end
    local kind, id = track.GetSuperTrackedMapPin()
    if kind ~= nil and id ~= nil and not Mine(kind, id) then
        keep(K.TRACK.MapPin, function()
            local nowKind, nowId = track.GetSuperTrackedMapPin()
            return nowKind == kind and nowId == id
        end, function()
            track.SetSuperTrackedMapPin(kind, id)
        end)
    end
    return state
end

local function Restore(state)
    local kind, id = C_SuperTrack.GetSuperTrackedMapPin()
    if Mine(kind, id) then
        C_SuperTrack.ClearSuperTrackedMapPin()
    end
    if not state then
        return
    end

    local onTop
    for _, entry in ipairs(state.entries) do
        if entry.kind == state.active then
            onTop = entry
        elseif not entry.isSet() then
            entry.set()
        end
    end
    if onTop and not onTop.isSet() then
        onTop.set()
    end
end

local function Learn()
    local kind = C_SuperTrack.GetSuperTrackedMapPin()
    local top = C_SuperTrack.GetHighestPrioritySuperTrackingType()
    if kind == K.PIN_TYPE and (top == nil or top == K.TRACK.MapPin) then
        return
    end

    local state = Remember()
    if #state.entries > 0 then
        saved = state
    end
end

local function Pressed()
    if pressed and not IsMouseButtonDown(pressed) then
        pressed = nil
    end
    return pressed ~= nil
end

local press = CreateFrame("Frame")
press:SetScript("OnEvent", function(_, _, button)
    local over, window = GetMouseFoci()[1], WorldMapFrame
    pressed = over ~= nil and over ~= WorldFrame and not (window and window:IsMouseOver()) and button or nil
end)

local restorer = CreateFrame("Frame")
restorer:Hide()

local function GiveBack()
    restorer:Hide()
    Learn()
    Restore(saved)
    saved = nil
    ShowMarker(true)
end

restorer:SetScript("OnUpdate", function()
    if not QuestMapFrame.DetailsFrame:IsShown() then
        GiveBack()
    end
end)
restorer:RegisterEvent("PLAYER_LOGOUT")
restorer:SetScript("OnEvent", function(self)
    Locator.Stop()
    if self:IsShown() then
        GiveBack()
    end
end)

local function MoveTurn()
    local steering = IsMouselooking()
    local ahead = (keys.ahead and 1 or 0) - (keys.back and 1 or 0)
    local side = ((keys.left or steering and keys.turnLeft) and 1 or 0)
        - ((keys.right or steering and keys.turnRight) and 1 or 0)
    if ahead == 0 and side == 0 then
        return 0
    end
    return atan2(side, ahead)
end

for name, key in pairs({ MoveForward = "ahead", MoveBackward = "back", StrafeLeft = "left", StrafeRight = "right",
    TurnLeft = "turnLeft", TurnRight = "turnRight" }) do
    hooksecurefunc(name .. "Start", function()
        keys[key] = true
    end)
    hooksecurefunc(name .. "Stop", function()
        keys[key] = false
    end)
end

local function Walk(now, elapsed)
    local value = GetUnitSpeed("player")
    speed = not issecretvalue(value) and value or nil
    if not speed and lines[1] then
        ForgetLines()
    end
    if speed ~= 0 then
        stillSince = now
    end
    beforeX, beforeY, beforeWay = trackX, trackY, way
    lead = MoveTurn()
    if speed then
        way = way + speed * elapsed
    end
    if not est then
        return
    end

    est.yaw = Turn(est.yaw + est.rate * elapsed)
    if IsMouselooking() then
        est.face = est.yaw
    elseif keys.turnLeft ~= keys.turnRight then
        est.face = Turn(est.face + est.rate * elapsed)
    end
    local step = (speed or 8) * elapsed
    if speed and speed > 0 then
        local along = est.face + lead
        local dx, dy = cos(along) * step, sin(along) * step
        trackX, trackY = trackX + dx, trackY + dy
        est.x, est.y = est.x + dx, est.y + dy
    end
    local grown = (speed == 0 and K.DRIFT_STILL or K.DRIFT) * elapsed
    local level = IsMouselooking() and K.DRIFT_STEERED or K.DRIFT_MOVING
    est.spread = est.spread + grown + (speed and level * step or step)
    est.tall = est.tall + grown + (speed and K.DRIFT_CLIMB * step or step)
    if speed then
        driftFlat, driftTall = driftFlat + level * step, driftTall + K.DRIFT_CLIMB * step
    end
end

local function Span()
    return math.min(K.WINDOW_MAX, math.max(K.WINDOW_MIN, K.ROUNDS * #ring * hold * frameTime))
end

local function Tracked(node)
    local kind, id = C_SuperTrack.GetSuperTrackedMapPin()
    if kind ~= K.PIN_TYPE or id ~= node.id then
        return false
    end
    local top = C_SuperTrack.GetHighestPrioritySuperTrackingType()
    return top == nil or top == K.TRACK.MapPin, top
end

local function Read()
    local frame = C_Navigation.GetFrame()
    if not frame then
        return
    end
    local x, y = frame:GetCenter()
    if x == nil then
        return
    end
    if issecretvalue(x) then
        return nil, nil, true
    end
    if C_Navigation.HasValidScreenPosition() then
        stats.valid = stats.valid + 1
    else
        stats.invalid = stats.invalid + 1
        if stats.valid > 0 then
            return
        end
    end
    return x, y
end

local function Classify(sample)
    local x, y = sample.x, sample.y
    sample.kind, sample.delta, sample.tan = Kind(x, y), nil, nil
    if sample.kind == K.TOP then
        sample.delta = 2 * (screenH - y) / screenH
        sample.tan = (x - halfW) / halfH
    elseif sample.kind == K.LOW then
        sample.delta = 2 * y / screenH
        sample.tan = math.tan((x - halfW) / slope)
    end
end

local function Edge(node, x, y)
    if edge.done or not C_Navigation.WasClampedToScreen() then
        return
    end
    local away = math.min(x, screenW - x, y, screenH - y)
    if away < edge.least - 0.01 then
        edge.least, edge.pins, edge.count = away, {}, 0
    elseif away > edge.least + 0.01 then
        return
    end
    if not edge.pins[node] then
        edge.pins[node], edge.count = true, edge.count + 1
    end
    if edge.count < 3 then
        return
    end
    edge.done = true
    if abs(2 * edge.least - markW) > 0.5 then
        Size(2 * edge.least)
        last.learned = true
        for _, sample in ipairs(samples) do
            Classify(sample)
        end
    end
end

local function Record(node, x, y, when)
    Edge(node, x, y)
    local sample = { node = node, time = when, x = x, y = y, zoom = GetCameraZoom(), trackX = beforeX,
        trackY = beforeY, way = beforeWay, ox = 0, oy = 0, walked = 0, age = 0, weight = 1 / K.NOISE }
    Classify(sample)
    samples[#samples + 1] = sample
    node.read = when
    fresh = fresh + 1
    stats.readings = stats.readings + 1
end

local function Switch(node)
    Learn()
    C_SuperTrack.SetSuperTrackedMapPin(K.PIN_TYPE, node.id)
    current = { node = node, frame = frames }
    stats.switches = stats.switches + 1
end

local function Compare(first, second, before)
    if not (first and before) or abs(second - before) < 5 then
        return
    end
    if abs(first - second) < 0.25 * abs(second - before) then
        agree = agree + 1
    elseif abs(first - before) < 0.25 * abs(second - before) then
        differ = differ + 1
    end
    if agree >= 8 and agree >= 4 * differ then
        hold, proven = 1, true
    end
end

local function Refuse(node)
    node.refusals = (node.refusals or 0) + 1
    if node.refusals >= 3 then
        node.refused = true
        stats.refused = stats.refused + 1
        BuildRing(ringX, ringY)
    end
end

local function Resting(now)
    return est ~= nil and est.sure and not searching and speed == 0 and now - stillSince >= K.REST_AFTER
        and est.spread <= K.STIFF_FLAT
end

local function Step(now, elapsed)
    frames = frames + 1
    frameTime = frameTime + 0.1 * (math.min(elapsed, 0.2) - frameTime)
    Walk(now, elapsed)

    if not measured then
        local done = Measure()
        if done == false then
            Locator.Stop()
            print(ns.L["[DF] 定位：游戏在此处隐藏了导航标记的尺寸，无法确定你的位置。"])
            return
        elseif done == nil and now - stats.start > K.FRAME_WAIT then
            Locator.Stop()
            print(string.format(ns.L["[DF] 定位：游戏未在 %d 秒内为 %d 个飞行点生成导航标记，无法确定你的位置。"],
                K.FRAME_WAIT, stats.switches))
            return
        end
    end

    if current and measured then
        local age = frames - current.frame
        local ours, top = Tracked(current.node)
        if not ours then
            if top ~= nil then
                stats.outranked = top
                switchAfter = now + 1
            else
                Refuse(current.node)
            end
            current = nil
        else
            local x, y, secret = Read()
            if secret then
                Locator.Stop()
                print(ns.L["[DF] 定位：游戏在此处隐藏了导航标记的位置，无法确定你的位置。"])
                return
            elseif x then
                if age < hold then
                    current.first = x
                elseif age == hold then
                    if hold == 2 then
                        Compare(current.first, x, lastX)
                    end
                    current.x, current.y = x, y
                    lastX = x
                    Record(current.node, x, y, now - elapsed)
                elseif current.x and (abs(x - current.x) > K.REST_DRIFT or abs(y - current.y) > K.REST_DRIFT) then
                    stillSince = now
                end
            end
        end
    end

    local span = Span()
    while samples[1] and now - samples[1].time > span do
        table.remove(samples, 1)
    end

    local resting = Resting(now)
    if resting then
        est.seen = now
    end
    if (not current or frames - current.frame >= hold) and now >= switchAfter and not Pressed() then
        switchAfter = resting and now + K.REST_GAP or now
        local node = NextPin()
        if node then
            Switch(node)
        end
    end

    if not resting and now >= solveAt and (fresh >= 3 or searching) then
        solveAt, fresh = now + K.SOLVE_GAP, 0
        Solve(now)
        if est and est.sure and (est.x - ringX) ^ 2 + (est.y - ringY) ^ 2 > 150 * 150 then
            BuildRing(est.x, est.y)
        end
    elseif seeking then
        local began = debugprofilestop()
        Seek(now)
        stats.cost = stats.cost + (debugprofilestop() - began)
    end
end

local reported = false

driver:SetScript("OnUpdate", function(_, elapsed)
    local now = GetTime()
    if now < blockedUntil then
        return
    end
    local ok, problem = pcall(Step, now, elapsed)
    if not ok then
        blockedUntil = now + 1
        if not reported then
            reported = true
            geterrorhandler()(problem)
        end
    end
end)

local function Begin(mapId, start)
    candidates = {}
    local raidOnly = ns.PathAnchors.raidOnly
    local isRaid = ns.PathAnchors.zbox and ns.PathAnchors.zbox[mapId] ~= nil
    for _, node in pairs(nodes) do
        local dx = math.max(start.minX - node[1], 0, node[1] - start.maxX)
        local dy = math.max(start.minY - node[2], 0, node[2] - start.maxY)
        if dx * dx + dy * dy >= K.KEEP_AWAY * K.KEEP_AWAY
            and (isRaid or not (raidOnly and raidOnly[node.id])) then
            candidates[#candidates + 1] = node
        end
    end
    home = start
    BuildRing(start.x, start.y)
    if #ring < 8 then
        return false
    end

    if saved then
        restorer:Hide()
    else
        saved = Remember()
    end
    ShowMarker(false)
    pressed = nil
    press:RegisterEvent("GLOBAL_MOUSE_DOWN")

    local now = GetTime()
    running, runningMap, measured = true, mapId, false
    samples, used, est = {}, 0, nil
    ForgetLines()
    searching, searchAt, searchGap, lostSince, seeking = true, 0, K.SEARCH_GAP, nil, nil
    current, lastX = nil, nil
    hold, agree, differ = proven and 1 or 2, 0, 0
    switchAfter, solveAt, fresh, blockedUntil = 0, 0, 0, 0
    trackX, trackY, beforeX, beforeY, stillSince = 0, 0, 0, 0, now
    way, beforeWay, lead, adrift, swerve = 0, 0, 0, false, false
    driftFlat, driftTall = 0, 0
    stats = { start = now, readings = 0, switches = 0, refused = 0, fits = 0, rough = 0, failed = 0, searches = 0,
        found = 0, lost = 0, cost = 0, valid = 0, invalid = 0 }
    last.rms, last.used, last.side, last.sideKept = nil, 0, 0, 0
    driver:Show()
    return true
end

function Locator.IsRunning()
    return running
end

function Locator.InBox(mapId, x, y)
    local b = PlanBox(mapId)
    if not b then return false end
    return x >= b.minX and x <= b.maxX and y >= b.minY and y <= b.maxY
end

function Locator.Enabled()
    return true
end

function Locator.Available()
    return C_SuperTrack ~= nil and C_Navigation ~= nil and ns.PathAnchors ~= nil
end

function Locator.Start(mapId)
    if WorldMapFrame:IsShown() then
        return false
    end
    if running and runningMap == mapId then
        return true
    end
    if running then
        Locator.Stop()
    end

    local floorNow = curFloorNum()
    runningFloor = floorNow
    if lastWorld.x and GetTime() - lastWorld.time < 240 and not (known and known.map == mapId) then
        known = { map = mapId, x = lastWorld.x, y = lastWorld.y, z = lastWorld.z, time = lastWorld.time,
            floor = floorNow }
    end
    local start = PlanBox(mapId)
    if not start then
        return false
    end
    local knownOk = known and known.map == mapId
        and (known.floor == floorNow
            or (known.x >= (start.minX or 1e18) - 400 and known.x <= (start.maxX or -1e18) + 400
                and known.y >= (start.minY or 1e18) - 400 and known.y <= (start.maxY or -1e18) + 400))
    if knownOk then
        start.known, start.near = known, K.WARM_NEAR + (known.spread or 2)
            + K.WARM_WALK * math.max(0, GetTime() - known.time)
        local reach = 40 + 12 * (GetTime() - known.time)
        if reach < start.flat then
            start.x, start.y = known.x, known.y
            local zb = ns.PathAnchors and ns.PathAnchors.zbox and ns.PathAnchors.zbox[mapId]
            if zb then
                start.z, start.tall = zb.z, zb.tall
            end
            start.halfX, start.halfY, start.flat = reach, reach, reach
        end
    end
    ns.__locStart = { x = start.x, y = start.y, z = start.z, halfX = start.halfX, halfY = start.halfY,
        tall = start.tall, flat = start.flat, known = known and { x = known.x, y = known.y, time = known.time } or nil }
    return Begin(mapId, start)
end

function Locator.Stop()
    if not running then
        return
    end

    if est and est.sure then
        known = { map = runningMap, x = est.x + pulled.x, y = est.y + pulled.y, z = est.z + pulled.z,
            time = GetTime(), spread = est.spread or 2, floor = runningFloor }
    end
    running, runningMap = false, nil
    driver:Hide()
    press:UnregisterEvent("GLOBAL_MOUSE_DOWN")
    stats.stop = GetTime()
    restorer:Show()
end

WorldMapFrame:HookScript("OnShow", function()
    Locator.Stop()
end)

function Locator.Get()
    local ux, uy, uz = UnitPosition("player")
    if type(ux) == "number" and type(uy) == "number" then
        if type(_G.issecretvalue) ~= "function" or not _G.issecretvalue(ux) then
            return ux, uy, uz or 0, GetPlayerFacing(), 0, GetUnitSpeed and (select(1, GetUnitSpeed("player")) or 0) or 0, 2
        end
    end
    if not running or not est or not est.sure then
        return
    end
    return est.x + pulled.x, est.y + pulled.y, est.z + pulled.z - K.EYE, est.yaw, GetTime() - est.seen, speed or 0,
        max(est.spread, est.tall / 3, pulled.unsure)
end
