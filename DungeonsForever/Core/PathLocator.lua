local _, ns = ...

ns.PathAnchors = {
  zbox = {
    [2981] = { z = 751.75, tall = 799.05 },
    [3052] = { z = 439.35, tall = 375.65 },
    [249]  = { z = -48.2, tall = 76.3 },
  },
}

local K = {
    TRACK = Enum.SuperTrackingType,
    MARKER_ALPHA = { Occluded = 0.6, InRange = 1 },

    KEEP_AWAY = 900,
    SECTORS = 16, RING = 20,
    FRAME_WAIT = 3, WATCH = 1,
    ROUNDS = 1.25, WINDOW_MIN = 0.3, WINDOW_MAX = 2,
    SHORT = 0.15, RECENT = 0.2, TAIL_MOST = 11, TAIL_LEAST = 8, TAIL_GOOD = 0.1,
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
    SEARCH_GAP = 0.5, SEARCH_GAP_MAX = 1, BUDGET = 4, BEHIND = 0.1,
    EYE = 2, FLOOR_TALL = 1.5, FLOOR_OPEN = 0.5, FLOOR_NEAR = 6, FLOOR_GATE = 3, FLOOR_LEVEL = 0.05,
    FLOOR_SURE = 10, FLOOR_KIND = 2.5, FLOOR_SIDE = 2, FLOOR_BESIDE = 30, WARM_NEAR = 2, WARM_WALK = 1.5,
    WARM_STILL = 3,
    ZOOM_LAG = 0.12,
    PACE = 7, PACE_BACK = 4.5, DRIFT_GUESSED = 0.3, DRIFT_TURN = 0.06,
    LINE_TURN = math.rad(3), LINE_STRIKES = 3, LINE_OUT = 3, LINE_SURE = 2,
    EASE = 0.15, EASE_TURN = 0.05, EASE_HOLD = 0.3, EASE_FAR = 2, EASE_OFF = 20, EASE_GAP = 0.5,
    STALL_WAY = 2, STALL_SHOWN = 1.2, STALL_MOVED = 0.75, STALL_QUIET = 0.4, STALL_CREEP = 0.2, STALL_ZOOM = 0.5,
    STALL_TURN = math.rad(0.1), STALL_STEADY = 0.05,
    REST_AFTER = 2, REST_GAP = 0.25, REST_DRIFT = 2,
    OTHER_HOLD = 0.25, OTHER_GAP = 1.5, OTHER_CALLS = 3, OTHER_AFTER = 3, OTHER_AGAIN = 5,
    RISE_ERR = 0.25, RISE_SLOPE = 2.5, RISE_SIDE = 2, RISE_FLAT = 0.05, RISE_TILT = 0.1, RISE_TALL = 0.3,
    RISE_STOOD = 1.5, RISE_GAP = 1, RISE_APART = 2, RISE_TURNED = math.rad(10), RISE_MOST = 24, RISE_LEAST = 4,
    RISE_WIDE = 0.3, RISE_LOW = 0.5, RISE_HIGH = 6, RISE_SHARP = 1, RISE_ABOVE = 2, RISE_SAVE = 8, RISE_RATE = 0.01,
    RISE_SPAN = 20, RISE_DOUBT = 0.4,
    HOLD_LOOSE = 0.5, HOLD_MOST = 0.3, HOLD_BLIND = 1.5, WALK_SAME = 1, WALK_OTHER = 3, WALK_FAR = 60,
    HEAD_HELD = 0.4, HEAD_REST = 0.0002, HEAD_WALK = 10, HEAD_TURN = math.rad(60), HEAD_OUT = 4, HEAD_FALSE = 0.01,
    HEAD_ODDS = 3, HEAD_FALL = 10, HEAD_LAG = 0.04, HEAD_CLIMB = 0.5, HOLD_WALK = 0.001, HOLD_TURN = 1,
    GAP_LONG = 2, GAP_WIDE = 9, GAP_FADE = 3,
    FREE_SURE = 0.05, HEAD_SPREAD = 0.1, CUT_DOUBT = 0.7,
    GHOST_AFTER = 0.5, GHOST_USE = 3, GHOST_N = 64, GHOST_TICK = 0.1, GHOST_START = 1, GHOST_HEAD = 0.25,
    GHOST_MOUSE = 0.3, GHOST_STILL = 0.02, GHOST_PACE = 0.08, GHOST_BEND = 0.4, GHOST_DOOR = 3,
    GHOST_FLOOR = 0.02, GHOST_JITTER = 0.3,
    HOLD_GIVE = 0.5, HOLD_SWAP = 0.01, HOLD_CROSS = 0.5, HEAD_LEAST = 0.35, HOLD_FRESH = 0.25, READ_SETTLE = 0.5,
    SLIDE_CELL = 4, SLIDE_REACH = 300, SLIDE_AFTER = 0.5,
    CAM_FRESH = 0.5,
    PACE_RING = 12, PACE_SPAN = 0.5, PACE_WALK = 2, PACE_LOW = 0.1, PACE_MOST = 1.3, PACE_LEAST = 0.05,
    PACE_DRIFT = 0.2, PACE_VAR = 0.25, PACE_BACKTO = 4, PACE_HELD = 0.2,
    FREE = 1, TOP = 2, LOW = 3, SIDE = 4,
}

local sqrt, abs, sin, cos, atan2, asin, pi = math.sqrt, math.abs, math.sin, math.cos, math.atan2, math.asin, math.pi
local min, max = math.min, math.max

local Locator = {}
ns.PathLocator = Locator

local nodes = {}
for name, list in pairs(ns.DnAnchors) do
    local kind = Enum.SuperTrackingMapPinType[name]
    nodes[kind] = list
    for id, node in pairs(list) do
        node.id, node.kind = id, kind
    end
end

local driver = CreateFrame("Frame")
driver:Hide()

local running, runningMap = false, nil
local runningFloor
local measured = false
local sized = { w = 0, h = 0, scale = 0, fov = "", from = 0, watch = 0, frame = CreateFrame("Frame") }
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
local prior = { x = 0, y = 0, z = 0, flat = 0, tall = 0, sharp = 1 }
local est
local known
local pulled = { x = 0, y = 0, z = 0, unsure = 0, doubt = 0,
    k = { on = false, chance = 0, lag = 0, give = 0, odd = 0, free = {}, held = {}, fresh = {}, other = {},
        mix = {}, gain = {}, out = {}, kept = { on = false } } }
local eased = { x = 0, y = 0, z = 0, turn = 0, hold = 0, free = 0, spin = 0 }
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
local going, pace = 0, K.PACE
local stall = { on = false, open = false, saidX = 0, saidY = 0, fit = {}, since = 0 }
local lens = { zoom = 0, before = 0, pace = 1, paceVar = 0.25, ring = {}, count = 0, usedAt = 0, toward = 0 }
local trackX, trackY, beforeX, beforeY = 0, 0, 0, 0
local way, beforeWay, lead = 0, 0, 0
local driftFlat = 0
local adrift = false
local swerve = false
local keys = { ahead = false, back = false, left = false, right = false, turnLeft = false, turnRight = false,
    steered = 0, settled = true }
local blockedUntil = 0
local saved
local pressed
local stats = { start = 0, readings = 0, switches = 0, refused = 0, fits = 0, rough = 0, failed = 0, searches = 0,
    found = 0, lost = 0, cost = 0, valid = 0, invalid = 0 }
local last = { rms = nil, used = 0, kinds = { 0, 0, 0, 0 }, side = 0, sideKept = 0, assumed = false }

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
    if frame:IsAnchoringRestricted() then
        return false
    end
    local width = frame:GetSize()
    if issecretvalue(width) then
        return false
    end

    local scale = WorldFrame:GetEffectiveScale() / frame:GetEffectiveScale()
    local fov = C_CVar.GetCVar("cameraFov")
    sized.w, sized.h, sized.scale, sized.fov = WorldFrame:GetWidth(), WorldFrame:GetHeight(), scale, fov
    screenW, screenH = sized.w * scale, sized.h * scale
    halfW, halfH = screenW / 2, screenH / 2
    local angle = math.rad(tonumber(fov) or 90)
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

function sized.Changed()
    local frame = C_Navigation.GetFrame()
    if not frame or frame:IsAnchoringRestricted() then
        return false
    end
    return WorldFrame:GetWidth() ~= sized.w or WorldFrame:GetHeight() ~= sized.h
        or WorldFrame:GetEffectiveScale() / frame:GetEffectiveScale() ~= sized.scale
        or C_CVar.GetCVar("cameraFov") ~= sized.fov
end

function sized.Again(now)
    measured, sized.from = false, now
    samples, used, current, lastX, fresh = {}, 0, nil, nil, 0
end

sized.frame:SetScript("OnEvent", function(_, event, name)
    if event ~= "CVAR_UPDATE" or name:lower() == "camerafov" then
        sized.Again(GetTime())
    end
end)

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
        local node, zoom, weight = sample.node, sample.reach, sample.weight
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
        local node, zoom, weight = sample.node, sample.reach, sample.weight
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
            line[k] = (from[k] - spring) * sharper + (heightKnown and k == 3 and spring * prior.sharp or 0) + 1e-9
            change[k] = k == unknown and 1 or 0
        end
        if not SolveLinear(damped, change, n) then
            found[heightKnown and 13 or 4] = math.huge
            return math.huge, math.huge
        end
        found[unknown] = change[unknown] > 0 and change[unknown] or math.huge
        local at = (heightKnown and 9 or 0) + 3 * unknown
        found[at + 1], found[at + 2], found[at + 3] = change[1], change[2], change[3]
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
    prior.x, prior.y, prior.z, prior.flat, prior.tall, prior.sharp = x, y, z, 1 / flat, 1 / tall, 1
end

function prior.Open(q)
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

prior.hits = {}
function prior.Step(q, n, sharper, zoom, flat)
    local dx, dy, dz, along = prior.Open(q)
    if abs(dz) < K.FLOOR_LEVEL or IsSwimming() then
        return
    end
    local reach = min(K.FLOOR_NEAR / abs(dz), K.REACH)
    local move, tall
    local kept, wide = prior.Kept(q[1], q[2], q[3], zoom, flat)
    if kept and kept > K.LINE_SURE * wide and not along then
        local aside = dx * (prior.hx + trackX - prior.tx - q[1]) + dy * (prior.hy + trackY - prior.ty - q[2])
            + dz * (prior.hz - q[3])
        if abs(aside) <= reach then
            move, tall = aside, K.FLOOR_TALL
        end
    end
    if not move then
        local hits, best = prior.hits, nil
        for index = 1, ns.Ground.Cross(runningMap, q[1], q[2], q[3] - K.EYE, dx, dy, dz, -reach, reach, hits) do
            if not best or abs(hits[index].t) < abs(best.t) then
                best = hits[index]
            end
        end
        if not best then
            return
        end
        move, tall = best.t, K.FLOOR_TALL * abs(dz / best.slope)
    end
    q[1], q[2], q[3] = q[1] + move * dx, q[2] + move * dy, q[3] + move * dz
    SetPrior(prior.x, prior.y, q[3], 1 / prior.flat, tall * sqrt(sharper))
    prior.sharp = sharper
    Fit(q, n, 4)
    prior.stood, prior.free = true, nil
    return tall
end

function prior.Judge(hit, q, n, sharper, x, y, z, dx, dy, dz, gate)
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
        local kind = ns.Ground.Kind(runningMap, try[1], try[2], try[3] - K.EYE, slack)
        if kind ~= nil and kind ~= IsIndoors() then
            return
        end
        if ns.Ground.Named(runningMap, try[1], try[2], try[3] - K.EYE, slack, GetMinimapZoneText()) == false then
            return
        end
    end
    hit.miss = rms
    local was = home.known
    if was then
        local walk = home.near + K.WARM_WALK * way
        local off, rise = sqrt((try[1] - was.x) ^ 2 + (try[2] - was.y) ^ 2), try[3] - was.z
        if off <= min(walk, K.FLOOR_BESIDE) + slack then
            local level = ns.Ground.Along(runningMap, was.x, was.y, was.z - K.EYE, hit.x, hit.y)
            hit.close = level ~= nil and abs(level - hit.z) <= K.FLOOR_TALL
        end
        hit.loose = not hit.close and max(off - slack, 0) ^ 2 + rise * rise <= walk * walk
    end
end

prior.sides = {}
function prior.Beside(count, side, q, n, sharper, dx, dy, dz, from, to, gate)
    local hits, sides, x, y, z = prior.hits, prior.sides, q[1], q[2], q[3]
    local flat = sqrt(dx * dx + dy * dy)
    local wide, ax, ay = (3 * side + 4) ^ 2, 1, 0
    if flat > 1e-3 then
        ax, ay = dx / flat, dy / flat
    end
    for probe = 1, side < 2 * K.FLOOR_SIDE and 4 or 8 do
        local away = probe > 4 and side / 2 or side
        local px, py = x + away * ax, y + away * ay
        for index = 1, ns.Ground.Cross(runningMap, px, py, z - K.EYE, dx, dy, dz, from, to, sides) do
            local hit = sides[index]
            local sx, sy, sz = px + hit.t * dx, py + hit.t * dy, z - K.EYE + hit.t * dz
            local same = false
            for other = 1, count do
                local old = hits[other]
                if not same and (old.x - sx) ^ 2 + (old.y - sy) ^ 2 <= wide then
                    local level = ns.Ground.Along(runningMap, old.x, old.y, old.z, sx, sy)
                    same = level ~= nil and abs(level - sz) <= K.FLOOR_TALL
                end
            end
            if not same then
                count = count + 1
                hits[count], sides[index] = hit, hits[count]
                prior.Judge(hit, q, n, sharper, px, py, z, dx, dy, dz, gate)
            end
        end
        ax, ay = -ay, ax
        if probe == 4 then
            ax, ay = (ax - ay) * sqrt(0.5), (ax + ay) * sqrt(0.5)
        end
    end
    return count
end

function prior.Tally(count)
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

function prior.Stand(q, n, sharper)
    local dx, dy, dz = prior.Open(q)
    if abs(dz) < K.FLOOR_LEVEL or IsSwimming() or IsFalling() then
        return math.huge, math.huge
    end

    local x, y, z, hits = q[1], q[2], q[3], prior.hits
    local reach = (seeking.flat + K.OUTSIDE) / max(sqrt(dx * dx + dy * dy), 1e-3)
    local gate = seeking.gate or seeking.tall + K.OUTSIDE
    local from, to = (seeking.z - gate - z) / dz, (seeking.z + gate - z) / dz
    from, to = max(min(from, to), -reach), min(max(from, to), reach)
    local count = ns.Ground.Cross(runningMap, x, y, z - K.EYE, dx, dy, dz, from, to, hits)
    for index = 1, count do
        prior.Judge(hits[index], q, n, sharper, x, y, z, dx, dy, dz, gate)
    end
    local best, fair, nearest, close, loose, side = prior.Tally(count)
    local was = home.known
    local walk = was and home.near + K.WARM_WALK * way
    if was and walk <= K.FLOOR_BESIDE then
        local along = (was.x - x) * dx + (was.y - y) * dy + (was.z - z) * dz
        local wide = walk + K.FLOOR_KIND * K.FLOOR_SURE
        count = prior.Beside(count, fair > 0 and side or K.SURE, q, n, sharper, dx, dy, dz, max(from, along - wide),
            min(to, along + wide), gate)
        best, fair, nearest, close, loose, side = prior.Tally(count)
    end
    local sure = K.FLOOR_SURE
    if close == 1 and not loose then
        best = nearest
    else
        sure = K.SURE
        if fair == 1 then
            count = prior.Beside(count, side, q, n, sharper, dx, dy, dz, max(from, best.t - K.FLOOR_BESIDE),
                min(to, best.t + K.FLOOR_BESIDE), gate)
            best, fair = prior.Tally(count)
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
    local held, newest = samples[1] and pulled.held, samples[#samples]
    local over = held and newest.zoom - min(newest.zoom, held)
    for _, sample in ipairs(samples) do
        sample.ox, sample.oy, sample.age = sample.trackX - trackX, sample.trackY - trackY, sample.time - now
        sample.walked = way - sample.way
        sample.reach = held and min(sample.zoom, held) + over or sample.zoom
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

local function View(zoom)
    local cy, sy, cp, sp = cos(est.yaw), sin(est.yaw), cos(est.pitch), sin(est.pitch)
    local fx, fy, fz = cp * cy, cp * sy, -sp
    return est.x - fx * zoom, est.y - fy * zoom, est.z - fz * zoom, fx, fy, fz
end

prior.gaps, prior.spots, prior.cuts = {}, {}, {}

function prior.Fresh()
    prior.count, prior.at, prior.rise, prior.learnt, prior.above, prior.floated, prior.sure = 0, 0, nil, nil, 0, 0, nil
end

prior.Fresh()

prior.watch = CreateFrame("Frame")
prior.watch:RegisterEvent("PLAYER_MOUNT_DISPLAY_CHANGED")
prior.watch:RegisterUnitEvent("UNIT_MODEL_CHANGED", "player")
prior.watch:SetScript("OnEvent", prior.Fresh)

function prior.Known()
    local form = GetShapeshiftFormID()
    if IsMounted() or issecretvalue(form) then
        return
    end
    DungeonsForeverDB = DungeonsForeverDB or {}
    DungeonsForeverDB.rises = DungeonsForeverDB.rises or {}
    return DungeonsForeverDB.rises[form or 0], DungeonsForeverDB.rises, form or 0
end

function prior.Slope(x, y, level)
    local steep, tiltX, tiltY, countX, countY = 0, 0, 0, 0, 0
    for turn = 0, 3 do
        local side = turn < 2 and K.RISE_SIDE or -K.RISE_SIDE
        local there = ns.Ground.Near(runningMap, x + (turn % 2 == 0 and side or 0),
            y + (turn % 2 == 1 and side or 0), level)
        if there and abs(there - level) <= K.FLOOR_GATE then
            local tilt = (there - level) / side
            steep = max(steep, abs(tilt))
            if turn % 2 == 0 then
                tiltX, countX = tiltX + tilt, countX + 1
            else
                tiltY, countY = tiltY + tilt, countY + 1
            end
        end
    end
    return steep, countX > 0 and tiltX / countX or 0, countY > 0 and tiltY / countY or 0
end

function prior.Learn(gap, level, q, zoom, now)
    local was = prior.learnt
    if was and (now - was.time < K.RISE_GAP or (q[1] - was.x) ^ 2 + (q[2] - was.y) ^ 2 < K.RISE_APART ^ 2
        and abs(Turn(q[4] - was.yaw)) < K.RISE_TURNED and abs(q[5] - was.pitch) < K.RISE_TURNED) then
        return
    end
    if ns.Ground.Cross(runningMap, q[1], q[2], level + K.RISE_WIDE, prior.fx, prior.fy, prior.fz, -zoom, 0,
        prior.cuts) > 0 then
        return
    end
    was = was or {}
    prior.learnt = was
    was.time, was.x, was.y, was.yaw, was.pitch = now, q[1], q[2], q[4], q[5]
    local gaps = prior.gaps
    prior.at = prior.at % K.RISE_MOST + 1
    prior.count = min(prior.count + 1, K.RISE_MOST)
    gaps[prior.at] = gap
    prior.spots[2 * prior.at - 1], prior.spots[2 * prior.at] = q[1], q[2]
    local known, saved, shape = prior.Known()
    if known and abs(gap - known) <= K.RISE_WIDE then
        prior.above, prior.sure = 0, true
    end
    local count, rise, most, best = prior.count, nil, 0, 1
    for index = 1, count do
        local near, total = 0, 0
        for other = 1, count do
            if abs(gaps[other] - gaps[index]) <= K.RISE_WIDE then
                near, total = near + 1, total + gaps[other]
            end
        end
        if near > most or near == most and total > near * rise then
            rise, most, best = total / near, near, index
        end
    end
    if most < K.RISE_LEAST then
        rise, most = nil, 0
    end
    prior.rise = rise
    if saved and most >= K.RISE_SAVE then
        local spots, west, east, south, north = prior.spots, math.huge, -math.huge, math.huge, -math.huge
        for index = 1, count do
            if abs(gaps[index] - gaps[best]) <= K.RISE_WIDE then
                west, east = min(west, spots[2 * index - 1]), max(east, spots[2 * index - 1])
                south, north = min(south, spots[2 * index]), max(north, spots[2 * index])
            end
        end
        if (east - west) ^ 2 + (north - south) ^ 2 >= K.RISE_SPAN ^ 2 then
            saved[shape], prior.above, prior.sure = math.floor(rise * 100 + 0.5) / 100, 0, true
        end
    end
end

function prior.Walked(x, y, level)
    if not prior.sx or (x - prior.sx) ^ 2 + (y - prior.sy) ^ 2 > K.WALK_FAR ^ 2 then
        return
    end
    local walked = ns.Ground.Along(runningMap, prior.sx, prior.sy, prior.sz, x, y)
    if not walked then
        return
    end
    local gap = abs(walked - level)
    if gap <= K.WALK_SAME then
        return true
    elseif gap > K.WALK_OTHER then
        return false
    end
end

function prior.Cut(x, y, z, zoom, hint, wide)
    local fx, fy, fz, rise, cuts = prior.fx, prior.fy, prior.fz, prior.trust, prior.cuts
    local clear = 0
    for index = 1, ns.Ground.Cross(runningMap, x, y, z, fx, fy, fz, -zoom, 0, cuts) do
        clear = min(clear, cuts[index].t)
    end
    local best, fair, walked, same = nil, 0, nil, 0
    for index = 1, ns.Ground.Cross(runningMap, x, y, z - rise, fx, fy, fz, -zoom, 0, cuts) do
        local cut = cuts[index]
        local on = prior.Walked(x + cut.t * fx, y + cut.t * fy, z - rise + cut.t * fz)
        if cut.t >= clear then
            if on then
                walked, same = cut, same + 1
            end
        elseif on ~= false then
            fair = fair + 1
            if not hint or abs(cut.t + hint) <= K.LINE_OUT * wide
                and not (best and abs(best.t + hint) <= abs(cut.t + hint)) then
                best = cut
            end
        end
    end
    if fair == 0 and same == 1 and (not hint or abs(walked.t + hint) <= K.LINE_OUT * wide) then
        best, fair = walked, 1
    end
    if not best and hint and -hint < clear then
        x, y, z = x - hint * fx, y - hint * fy, z - rise - hint * fz
        local level = ns.Ground.Near(runningMap, x, y, z)
        if level and abs(z - level) <= K.LINE_SURE * sqrt(K.RISE_ERR ^ 2
            + (K.RISE_SLOPE * prior.Slope(x, y, level)) ^ 2 + prior.own ^ 2) then
            return hint, math.huge
        end
    end
    if not best or not hint and fair ~= 1 then
        return
    end
    x, y, z = x + best.t * fx, y + best.t * fy, z - rise + best.t * fz
    local slack = K.FLOOR_KIND * prior.wide
    local kind = ns.Ground.Kind(runningMap, x, y, z, slack)
    if kind ~= nil and kind ~= IsIndoors()
        or ns.Ground.Named(runningMap, x, y, z, slack, GetMinimapZoneText()) == false then
        return
    end
    return -best.t, sqrt(K.RISE_ERR ^ 2 + (K.RISE_SLOPE * prior.Slope(x, y, z)) ^ 2 + prior.own ^ 2) / abs(best.slope)
end

function prior.Kept(x, y, z, zoom, flat)
    local k = pulled.k
    local held = k.held
    if not k.on or k.chance < 0.5 then
        return
    end
    local hx, hy, hz = held[1] + trackX - k.trackX, held[2] + trackY - k.trackY, held[3]
    prior.hx, prior.hy, prior.hz, prior.tx, prior.ty = hx, hy, hz, trackX, trackY
    local fx, fy, fz = prior.fx, prior.fy, prior.fz
    local kept = fx * (x - hx) + fy * (y - hy) + fz * (z - hz)
    local wide = fx * (fx * held[5] + fy * held[6] + fz * held[7]) + fy * (fx * held[9] + fy * held[10] + fz * held[11])
        + fz * (fx * held[13] + fy * held[14] + fz * held[15])
    local drift = driftFlat - k.drift
    return min(max(kept, 0), zoom), sqrt(max(wide, 0) + flat * flat + drift * drift)
end

function prior.Reach(q, zoom, flat, tall, now)
    prior.free, prior.cut = nil, nil
    local cp = cos(q[5])
    local fx, fy, fz = cp * cos(q[4]), cp * sin(q[4]), -sin(q[5])
    prior.fx, prior.fy, prior.fz = fx, fy, fz
    if IsFalling() then
        prior.sx = nil
    end
    if tall > K.RISE_STOOD or abs(fz) < K.RISE_TILT or not ns.Ground.Has(runningMap) or IsSwimming()
        or IsFalling() then
        return
    end
    for index = 1, used do
        local sample = use[index]
        if sample.weight > 0 and abs(sample.zoom - zoom) > K.STALL_ZOOM then
            return
        end
    end
    local x, y, z = q[1], q[2], q[3]
    local level = ns.Ground.Near(runningMap, x, y, z - (prior.rise or K.EYE))
    if not level then
        return
    end
    prior.wide, prior.own = flat, tall
    local gap, steep, tiltX, tiltY = z - level, prior.Slope(x, y, level)
    if fz < 0 and tall <= K.RISE_TALL and steep <= K.RISE_FLAT and gap > K.RISE_LOW and gap < K.RISE_HIGH
        and not prior.lined then
        prior.Learn(gap, level, q, zoom, now)
    end
    local wobble = sqrt(K.RISE_ERR ^ 2 + (K.RISE_SLOPE * steep) ^ 2 + tall * tall)
    local rise, known = prior.rise, prior.Known()
    if known and fz < 0 and tall <= K.RISE_TALL and gap - known > max(K.RISE_WIDE, K.LINE_SURE * wobble)
        and now - prior.floated >= K.RISE_GAP
        and ns.Ground.Cross(runningMap, x, y, z - known, fx, fy, fz, -zoom, 0, prior.cuts) == 0 then
        prior.floated, prior.above = now, prior.above + 1
    end
    if known and prior.above < K.RISE_ABOVE and not (prior.rise and abs(prior.rise - known) > K.RISE_WIDE) then
        rise = known
        if not prior.sure then
            prior.own = sqrt(tall * tall + K.RISE_DOUBT ^ 2)
            wobble = sqrt(wobble * wobble + K.RISE_DOUBT ^ 2)
        end
    end
    prior.doubted = known ~= nil and rise == known and not prior.sure
    prior.trust = rise
    if not rise then
        return
    end
    local under = fz < 0 and rise - gap or gap - rise
    local kept, wide = prior.Kept(x, y, z, zoom, flat)
    local told = kept ~= nil and kept > K.LINE_SURE * wide
    prior.free = abs(under) <= K.LINE_SURE * wobble
    if prior.free then
        local rate = max(abs(fz - tiltX * fx - tiltY * fy), K.RISE_RATE)
        prior.near, prior.loose = max(under, 0) / rate, wobble / rate
    else
        prior.cut, prior.vague = prior.Cut(x, y, z, zoom)
    end
    if not prior.cut and told then
        prior.cut, prior.vague = prior.Cut(x, y, z, zoom, kept, wide)
    end
    if not prior.cut then
        if prior.free then
            if tall <= K.RISE_TALL then
                prior.sx, prior.sy, prior.sz = x, y, level
            end
        end
        return
    end
    return told or prior.cut > K.LINE_SURE * prior.vague
end

function pulled.Reset()
    local k = pulled.k
    local out = k.out
    k.on, k.kept.on = false, false
    pulled.x, pulled.y, pulled.z, pulled.unsure, pulled.held = 0, 0, 0, 0, nil
    out[1], out[2], out[3], out[4], out[6], out[8], out[9], out[10] = 0, 0, 0, 0, false, 0, 0, 0
end

function pulled.Tail(x)
    local z = abs(x) * 0.7071067811865476
    local t = 1 / (1 + 0.5 * z)
    local tail = 0.5 * t * math.exp(-z * z - 1.26551223 + t * (1.00002368 + t * (0.37409196 + t * (0.09678418
        + t * (-0.18628806 + t * (0.27886807 + t * (-1.13520398 + t * (1.48851587 + t * (-0.82215223
        + t * 0.17087277)))))))))
    return x < 0 and tail or 1 - tail
end

function pulled.Mass(mean, var, top)
    local wide = sqrt(max(var, 1e-12))
    local low, high = -mean / wide, (top - mean) / wide
    if low > 6 then
        return 1e-9, 0, wide / low
    elseif high < -6 then
        return 1e-9, top, -wide / high
    end
    local mass = low > 0 and pulled.Tail(-low) - pulled.Tail(-high) or pulled.Tail(high) - pulled.Tail(low)
    mass = max(mass, 1e-9)
    local a, b = 0.3989422804014327 * math.exp(-low * low / 2), 0.3989422804014327 * math.exp(-high * high / 2)
    local lean = (a - b) / mass
    return mass, min(max(mean + wide * lean, 0), top),
        wide * sqrt(max(1 + (low * a - high * b) / mass - lean * lean, 0))
end

function pulled.Blend(into, a, b, share)
    for i = 1, 4 do
        into[i] = a[i] + share * (b[i] - a[i])
    end
    for i = 1, 4 do
        local ai, bi = a[i] - into[i], b[i] - into[i]
        for j = i, 4 do
            local at = 4 * i + j
            local mixed = (1 - share) * (a[at] + ai * (a[j] - into[j])) + share * (b[at] + bi * (b[j] - into[j]))
            into[at], into[4 * j + i] = mixed, mixed
        end
    end
end

function pulled.Hold(s, hold, var)
    s[4], s[8], s[12], s[16], s[17], s[18], s[19], s[20] = hold, 0, 0, 0, 0, 0, 0, var
end

function pulled.Weigh(s, x, y, z, from, fx, fy, fz)
    for a = 1, 4 do
        local at, hold = 4 * a, s[4 * a + 4]
        s[18 + 3 * a], s[19 + 3 * a] = s[at + 1] + hold * fx, s[at + 2] + hold * fy
        s[20 + 3 * a] = s[at + 3] + hold * fz
    end
    local exact, lag, wide = K.EXACT * K.EXACT, pulled.k.lag, pulled.k.wide or 1
    local s11 = s[21] + fx * s[30] + found[from + 1] * wide + exact + lag * fx * fx
    local s12 = s[22] + fx * s[31] + (found[from + 4] + found[from + 2]) / 2 * wide + lag * fx * fy
    local s13 = s[23] + fx * s[32] + (found[from + 7] + found[from + 3]) / 2 * wide + lag * fx * fz
    local s22 = s[25] + fy * s[31] + found[from + 5] * wide + exact + lag * fy * fy
    local s23 = s[26] + fy * s[32] + (found[from + 8] + found[from + 6]) / 2 * wide + lag * fy * fz
    local s33 = s[29] + fz * s[32] + found[from + 9] * wide + exact + lag * fz * fz
    local c11, c12, c13 = s22 * s33 - s23 * s23, s13 * s23 - s12 * s33, s12 * s23 - s13 * s22
    local det = s11 * c11 + s12 * c12 + s13 * c13
    if not (det > 0) then
        return
    end
    s[33], s[34], s[35] = c11 / det, c12 / det, c13 / det
    s[36], s[37], s[38] = s[34], (s11 * s33 - s13 * s13) / det, (s12 * s13 - s11 * s23) / det
    s[39], s[40], s[41] = s[35], s[38], (s11 * s22 - s12 * s12) / det
    local ox, oy, oz = x - s[1] - s[4] * fx, y - s[2] - s[4] * fy, z - s[3] - s[4] * fz
    s[42], s[43], s[44] = ox, oy, oz
    return ox * (s[33] * ox + s[34] * oy + s[35] * oz) + oy * (s[36] * ox + s[37] * oy + s[38] * oz)
        + oz * (s[39] * ox + s[40] * oy + s[41] * oz), math.log(det)
end

function pulled.Fits(s, off, zoom)
    if off > K.HEAD_OUT * K.HEAD_OUT then
        return false
    end
    local g1 = s[30] * s[33] + s[31] * s[36] + s[32] * s[39]
    local g2 = s[30] * s[34] + s[31] * s[37] + s[32] * s[40]
    local g3 = s[30] * s[35] + s[31] * s[38] + s[32] * s[41]
    local hold = s[4] + g1 * s[42] + g2 * s[43] + g3 * s[44]
    local wide = K.LINE_OUT * sqrt(max(s[20] - g1 * s[30] - g2 * s[31] - g3 * s[32], 0))
    return hold + wide >= 0 and hold - wide <= zoom
end

function pulled.Take(s)
    local gain = pulled.k.gain
    for a = 1, 4 do
        local at = 17 + 3 * a
        for j = 1, 3 do
            gain[3 * a + j] = s[at + 1] * s[32 + j] + s[at + 2] * s[35 + j] + s[at + 3] * s[38 + j]
        end
        s[a] = s[a] + gain[3 * a + 1] * s[42] + gain[3 * a + 2] * s[43] + gain[3 * a + 3] * s[44]
    end
    for a = 1, 4 do
        for c = a, 4 do
            local left = s[4 * a + c] - gain[3 * a + 1] * s[18 + 3 * c] - gain[3 * a + 2] * s[19 + 3 * c]
                - gain[3 * a + 3] * s[20 + 3 * c]
            s[4 * a + c], s[4 * c + a] = left, left
        end
    end
end

function pulled.Hear(s, hold, var, sharp, fx, fy, fz, zoom)
    local gain = pulled.k.gain
    local off = hold - s[4]
    if sharp and off * off > K.LINE_OUT * K.LINE_OUT * (s[20] + var) then
        gain[1], gain[2], gain[3], gain[4] = -fx, -fy, -fz, 1
        for a = 1, 4 do
            for c = 1, 4 do
                s[4 * a + c] = s[4 * a + c] + zoom * zoom * gain[a] * gain[c]
            end
        end
    end
    local all = s[20] + var
    for a = 1, 4 do
        gain[a] = s[4 * a + 4] / all
    end
    for a = 1, 4 do
        s[a] = s[a] + gain[a] * off
        for c = a, 4 do
            local left = s[4 * a + c] - gain[a] * gain[c] * all
            s[4 * a + c], s[4 * c + a] = left, left
        end
    end
    return -(off * off / all + math.log(6.283185307179586 * all)) / 2
end

function pulled.Read(zoom, x, y)
    local k = pulled.k
    local held, out, chance, fx, fy, fz = k.held, k.out, k.chance, k.fx, k.fy, k.fz
    local _, back, unsure = pulled.Mass(held[4], held[20], zoom)
    local odd, sure = K.HEAD_ODDS * (1 - chance), K.LINE_SURE
        * (prior.doubted and max(unsure, K.RISE_DOUBT / max(abs(fz), K.RISE_TILT)) or unsure)
    local c4, b4 = chance * chance * chance * chance, back * back * back * back
    local model, size = c4 / (c4 + odd * odd * odd * odd), b4 > 0 and b4 / (b4 + sure * sure * sure * sure) or 0
    local pull = model * size
    local level, far, blind = fx * fx + fy * fy, pull * back, min(K.HOLD_BLIND, K.HOLD_MOST * zoom)
    local open = unsure * unsure + (back - far) * (back - far)
    local doubt = sqrt(((1 - chance) * far * far + chance * min(open, blind * blind / K.HEAD_HELD)) * level)
    local known = min(K.HOLD_LOOSE * unsure, blind)
    doubt = max(doubt, sqrt((pull * unsure * unsure + (1 - pull) * (pull * back * back + known * known)) * level))
    if k.fell then
        doubt = max(doubt, K.HOLD_MOST * zoom * sqrt(level))
    end
    local lean = held[20] > 1e-9 and (size * back - held[4]) / held[20] or 0
    local hx, hy = held[1] + held[8] * lean - x, held[2] + held[12] * lean - y
    if going == 0 and GetTime() - stillSince >= K.READ_SETTLE or stall.on then
        local free, wide = k.free, max(held[20], 1e-9)
        out[1], out[2] = (1 - model) * (free[1] - x) + model * hx, (1 - model) * (free[2] - y) + model * hy
        local heads = (1 - model) * (free[5] + free[10]) / 2
            + model * (held[5] - held[8] * held[8] / wide + held[10] - held[12] * held[12] / wide) / 2
        doubt = sqrt(doubt * doubt + max(heads, 0))
    else
        out[1], out[2] = -far * fx, -far * fy
    end
    out[3], out[4], out[5], out[6], out[7] = -far * fz, pull * unsure, doubt, pull >= 0.5 and zoom - back, chance
    out[8], out[9], out[10], out[11], out[12], out[13] = -far * fx, -far * fy, -far * fz, back, unsure, pull
    out[14] = sqrt(((1 - chance) * far * far + chance * open) * level)
    out[15], out[16], out[17], out[18], out[19] = k.free[1] - x, k.free[2] - y, model, hx, hy
end

function pulled.Give(s, along, fx, fy, fz)
    local g1 = fx * s[33] + fy * s[36] + fz * s[39]
    local g2 = fx * s[34] + fy * s[37] + fz * s[40]
    local g3 = fx * s[35] + fy * s[38] + fz * s[41]
    return 2 * along * (g1 * s[42] + g2 * s[43] + g3 * s[44]) + along * along * (g1 * fx + g2 * fy + g3 * fz)
end

function pulled.Step(zoom, x, y, z, now)
    local k = pulled.k
    local free, held, fresh, other, mix = k.free, k.held, k.fresh, k.other, k.mix
    if not (found[4] + found[8] + found[12] < 1e6 and found[13] < math.huge) then
        return
    end
    local cp = cos(est.pitch)
    local fx, fy, fz = cp * cos(est.yaw), cp * sin(est.yaw), -sin(est.pitch)
    local falling, share, leave, hit, along, freed, ranS, ranG = IsFalling(), K.HEAD_HELD, 0, 0, 0, 0, 0, 0
    k.lag = 0
    if k.on then
        local dx, dy, spent = trackX - k.trackX, trackY - k.trackY, now - k.at
        k.wide = spent > K.GAP_LONG and K.GAP_WIDE or max(1, (k.wide or 1) / K.GAP_FADE)
        free[1], free[2], held[1], held[2] = free[1] + dx, free[2] + dy, held[1] + dx, held[2] + dy
        local walked, lens, level = abs(way - k.way), zoom - k.zoom, fx * fx + fy * fy
        local flat = max(driftFlat - k.drift, 0) + K.DRIFT_STILL * spent
        local tall = K.HEAD_CLIMB * walked + ((falling or k.fell) and K.HEAD_FALL * min(spent, 1) or 0)
        local slide = stall.on and (K.DRIFT_STEERED * going * spent) ^ 2 / max(level, 0.01) or 0
        local sx, sy, sxy = flat * flat + slide * fy * fy, flat * flat + slide * fx * fx, slide * fx * fy
        tall = tall * tall
        free[5], free[10], free[15] = free[5] + sx, free[10] + sy, free[15] + tall
        held[5], held[10], held[15] = held[5] + sx, held[10] + sy, held[15] + tall
        local least = K.HEAD_LEAST * K.HEAD_LEAST
        free[5], free[10], held[5], held[10] = free[5] + least, free[10] + least, held[5] + least,
            held[10] + least
        free[6], free[9], held[6], held[9] = free[6] - sxy, free[9] - sxy, held[6] - sxy, held[9] - sxy
        local turn = math.acos(min(max(fx * k.fx + fy * k.fy + fz * k.fz, -1), 1))
        if level > 0.01 then
            along = (dx * fx + dy * fy) / level
        end
        k.give = k.give + K.HOLD_SWAP * (1 - 2 * k.give)
        leave = K.HEAD_REST + walked / K.HEAD_WALK + turn / K.HEAD_TURN
        leave, hit = 1 - math.exp(-leave), 1 - math.exp(-leave - max(lens, 0) / K.HEAD_WALK)
        local less = max(along, 0) - lens
        if less > 0 and less - held[4] > -5 * sqrt(max(held[20], 1e-12)) then
            local all = pulled.Mass(held[4], held[20], k.zoom)
            local out, at, loose = pulled.Mass(held[4], held[20], less)
            out = min(out / all, 0.999)
            if along > 0 then
                ranG = out
                ranS = lens < 0 and min(pulled.Mass(held[4], held[20], -lens) / all, 0.999) or 0
            else
                ranS = out
                ranG = along - lens > 0 and min(pulled.Mass(held[4], held[20], along - lens) / all, 0.999) or 0
            end
            freed = k.chance * (1 - leave) * ((1 - k.give) * ranS + k.give * ranG)
            if freed > 0 then
                local lean = held[20] > 1e-9 and (at - held[4]) / held[20] or 0
                local thin = held[20] > 1e-9 and (1 - loose * loose / held[20]) / held[20] or 0
                for a = 1, 3 do
                    mix[a] = held[a] + held[4 * a + 4] * lean
                    for c = 1, 3 do
                        mix[4 * a + c] = held[4 * a + c] - held[4 * a + 4] * held[4 * c + 4] * thin
                    end
                    mix[4 * a + 4], mix[16 + a] = 0, 0
                end
                mix[4], mix[20] = 0, 0
                pulled.Blend(fresh, free, mix, freed / ((1 - k.chance) * (1 - hit * share) + freed))
                for i = 1, 20 do
                    free[i] = fresh[i]
                end
            end
        end
        held[4] = held[4] + lens
        k.lens = lens
        k.grown = (k.grown or 0) + max(lens, 0)
        k.room = lens > K.STALL_ZOOM and k.grown + max(-along, 0) or zoom
        held[20] = held[20] + K.HOLD_WALK * walked + K.HOLD_TURN * turn
        local low, high = zoom, zoom
        for index = 1, used do
            local sample = use[index]
            if sample.weight > 0 then
                low, high = min(low, sample.zoom), max(high, sample.zoom)
            end
        end
        k.lag = (K.HEAD_SPREAD * (high - low)) ^ 2
        if spent > 0 then
            k.lag = max(k.lag, (K.HEAD_LAG * lens / spent) ^ 2)
        end
    else
        local far = K.REACH * K.REACH
        for i = 1, 20 do
            free[i], held[i] = 0, 0
        end
        free[1], free[2], free[3] = x, y, z
        held[1], held[2], held[3] = x - fx * zoom / 2, y - fy * zoom / 2, z - fz * zoom / 2
        free[5], free[10], free[15], held[5], held[10], held[15] = far, far, far, far, far, far
        pulled.Hold(held, zoom / 2, zoom * zoom / 3)
        k.chance, k.give, k.odd, k.on = share, K.HOLD_GIVE, 0, true
        k.lens = 0
        k.room, k.grown = zoom, 0
    end
    for i = 1, 20 do
        fresh[i], other[i] = free[i], held[i]
    end
    local room = min(zoom, max(k.room, K.HOLD_FRESH * zoom))
    pulled.Hold(fresh, room / 2, room * room / 3)
    pulled.Hold(other, zoom / 2, zoom * zoom / 3)
    k.trackX, k.trackY, k.drift, k.way, k.at = trackX, trackY, driftFlat, way, now
    k.fx, k.fy, k.fz, k.zoom, k.fell = fx, fy, fz, zoom, falling

    local chance, before = k.chance, pulled.Mass(held[4], held[20], zoom)
    local offFree, sizeFree = pulled.Weigh(free, x, y, z, 3, fx, fy, fz)
    local offHeld, sizeHeld = pulled.Weigh(held, x, y, z, 3, fx, fy, fz)
    local offNew, sizeNew = pulled.Weigh(fresh, x, y, z, 3, fx, fy, fz)
    local offOther, sizeOther = pulled.Weigh(other, x, y, z, 3, fx, fy, fz)
    if not (offFree and offHeld and offNew and offOther) then
        return
    end
    local more = pulled.Give(held, along, fx, fy, fz)
    local word, var, sharp
    if prior.free ~= nil and prior.cut and prior.vague < math.huge then
        word, var, sharp = prior.cut, (K.HOLD_CROSS * prior.vague) ^ 2, not prior.doubted
        if prior.doubted then
            var = var + (K.CUT_DOUBT * K.RISE_DOUBT / max(abs(fz), K.RISE_TILT)) ^ 2
        end
    elseif prior.free and not prior.cut then
        word, var, sharp = prior.near, prior.loose * prior.loose, prior.loose <= K.RISE_SHARP
    end
    if word and prior.doubted then
        k.heardN = (k.heardN or 0) + 1
        var = var * sqrt(k.heardN)
    elseif not prior.doubted then
        k.heardN = 0
    end
    if offFree > K.HEAD_OUT * K.HEAD_OUT and not pulled.Fits(held, offHeld + min(more, 0), zoom)
        and not pulled.Fits(fresh, offNew, zoom) and not pulled.Fits(other, offOther, zoom) then
        k.odd = k.odd + 1
        if sharp or k.odd >= K.LINE_STRIKES then
            k.on = false
            return pulled.Step(zoom, x, y, z, now)
        end
        k.chance = max(k.chance - freed, 1e-4)
        return pulled.Read(zoom, est.x, est.y)
    end
    k.odd = 0
    local least = min(more, 0)
    local stays = (1 - k.give) * (1 - ranS) * math.exp(least / 2)
    local gives = k.give * (1 - ranG) * math.exp((least - more) / 2)
    local give = gives / (stays + gives)
    if along ~= 0 then
        before = before + give * (pulled.Mass(held[4] - along, held[20], zoom) - before)
    end
    local asFree = math.log((1 - chance) * (1 - hit * share) + freed) - (offFree + sizeFree) / 2
    local asHeld = math.log(chance * (1 - leave) * (stays + gives)) - (offHeld + least + sizeHeld) / 2
    local asNew = math.log((1 - chance) * hit * share) - (offNew + sizeNew) / 2
    local asOther = math.log(chance * leave) - (offOther + sizeOther) / 2
    pulled.Take(held)
    if along ~= 0 then
        local gain, wide = k.gain, give * (1 - give) * along * along
        for a = 1, 4 do
            mix[a] = gain[3 * a + 1] * fx + gain[3 * a + 2] * fy + gain[3 * a + 3] * fz
        end
        mix[4] = mix[4] - 1
        for a = 1, 4 do
            held[a] = held[a] + give * along * mix[a]
            for c = 1, 4 do
                held[4 * a + c] = held[4 * a + c] + wide * mix[a] * mix[c]
            end
        end
    end
    pulled.Take(fresh)
    pulled.Take(other)
    if not prior.stood or pulled.Weigh(free, est.x, est.y, est.z, 12, fx, fy, fz) then
        local bx, by, bz = free[1], free[2], free[3]
        pulled.Take(free)
        if abs(k.lens) > K.STALL_ZOOM then
            local d = (free[1] - bx) * fx + (free[2] - by) * fy + (free[3] - bz) * fz
            free[1], free[2], free[3] = free[1] - d * fx, free[2] - d * fy, free[3] - d * fz
        end
    end
    if word and prior.cut and not prior.doubted then
        asFree = asFree + math.log(K.HEAD_FALSE / zoom)
    elseif word then
        asFree = asFree - (word * word / var + math.log(6.283185307179586 * var)) / 2
    end
    if word then
        asHeld = asHeld + pulled.Hear(held, word, var, sharp, fx, fy, fz, zoom)
        asNew = asNew + pulled.Hear(fresh, word, var, sharp, fx, fy, fz, zoom)
        asOther = asOther + pulled.Hear(other, word, var, sharp, fx, fy, fz, zoom)
    end
    asHeld = asHeld + math.log(pulled.Mass(held[4], held[20], zoom) / max(before, 1e-3))
    asNew = asNew + math.log(pulled.Mass(fresh[4], fresh[20], zoom) / 0.6135)
    asOther = asOther + math.log(pulled.Mass(other[4], other[20], zoom) / 0.6135)
    local top = max(asFree, asHeld, asNew, asOther)
    asFree, asHeld = math.exp(asFree - top), math.exp(asHeld - top)
    asNew, asOther = math.exp(asNew - top), math.exp(asOther - top)
    local anew = asNew + asOther
    local kept = asHeld + anew > 0 and asHeld / (asHeld + anew) or 1
    k.chance = min(max((asHeld + anew) / (asFree + asHeld + anew), 1e-4), 1 - 1e-4)
    if k.chance < K.FREE_SURE then
        k.grown = 0
    end
    pulled.Blend(mix, fresh, other, anew > 0 and asOther / anew or 0)
    pulled.Blend(fresh, mix, held, kept)
    for i = 1, 20 do
        held[i] = fresh[i]
    end
    k.give = K.HOLD_GIVE + kept * (give - K.HOLD_GIVE)
    pulled.Read(zoom, est.x, est.y)
    if going == 0 then
        pulled.Mark()
    end
end

function pulled.Mark()
    local k = pulled.k
    local kept, free, held = k.kept, k.free, k.held
    kept.on = k.on
    if k.on then
        for i = 4, 20 do
            kept[i], kept[20 + i] = free[i], held[i]
        end
        kept[1], kept[2] = k.chance, k.give
    end
end

function pulled.Stalled(x, y, z)
    local k = pulled.k
    local kept, free, held = k.kept, k.free, k.held
    if not (k.on and kept.on) then
        return pulled.Reset()
    end
    for i = 4, 20 do
        free[i], held[i] = kept[i], kept[20 + i]
    end
    free[1], free[2], free[3] = x, y, z
    held[1], held[2], held[3] = x - held[4] * k.fx, y - held[4] * k.fy, z - held[4] * k.fz
    k.chance, k.give = kept[1], kept[2]
    k.trackX, k.trackY, k.way, k.drift = trackX, trackY, way, driftFlat
    pulled.Read(k.zoom, x, y)
end

function pulled.Credit(dx, dy)
    local k = pulled.k
    if k.on then
        k.drift = k.drift - sqrt(dx * dx + dy * dy)
    end
end

local function Pull(zoom)
    local k = pulled.k
    local out = k.out
    if k.on then
        pulled.x, pulled.y, pulled.z, pulled.unsure, pulled.doubt = out[1], out[2], out[3], out[4], out[5]
        pulled.held = out[6] or nil
    else
        pulled.x, pulled.y, pulled.z, pulled.unsure, pulled.held = 0, 0, 0, 0, nil
        pulled.doubt = (IsFalling() and K.HOLD_MOST * zoom or min(K.HOLD_BLIND, K.HOLD_MOST * zoom))
            * abs(cos(est.pitch))
    end
    prior.lined = pulled.held ~= nil and not prior.doubted
end

function stall.Judge(zoom)
    if going == 0 then
        return
    end
    if used < #samples then
        return
    end
    local low, high, aimX, aimY, count = zoom, zoom, 0, 0, 0
    for index = 1, used do
        local sample = use[index]
        if sample.weight > 0 then
            low, high = min(low, sample.zoom), max(high, sample.zoom)
            aimX, aimY, count = aimX + sample.trackX, aimY + sample.trackY, count + 1
        end
    end
    aimX, aimY = aimX / count, aimY / count
    if abs(est.rate) > K.STILL or stall.open and (abs(Turn(est.yaw - stall.yaw)) > K.STALL_TURN
        or abs(est.pitch - stall.pitch) > K.STALL_TURN) then
        stall.open, stall.since, stall.face, stall.faced, stall.sure = false, est.seen, nil, nil, false
    end
    local mixed = high - low > K.STALL_ZOOM
    if use[1].time <= stall.since or mixed and not stall.on then
        return
    end
    local wasOpen = stall.open
    local steady = wasOpen and not mixed and abs(zoom - stall.zoom) <= K.STALL_STEADY
    local saidX, saidY, said = 0, 0, 0
    if steady then
        saidX, saidY = stall.saidX - stall.fromX, stall.saidY - stall.fromY
        said = saidX * saidX + saidY * saidY
        if not stall.on then
            if said < K.STALL_WAY ^ 2 then
                return
            end
            saidX, saidY = aimX - stall.aimX, aimY - stall.aimY
            said = saidX * saidX + saidY * saidY
        end
    end
    local x, y, z = est.x, est.y, est.z
    if not stall.on then
        local q = stall.fit
        for index = 1, used do
            local sample = use[index]
            sample.ox, sample.oy = 0, 0
        end
        q[1], q[2], q[3], q[4], q[5] = x, y, z, est.yaw, est.pitch
        Weigh(q, 5, K.CUT)
        Fit(q, 5, 5)
        Weigh(q, 5, K.CUT)
        Fit(q, 5, 4)
        x, y, z = q[1], q[2], q[3]
    end
    local _, _, _, fx, fy, fz = View(zoom)
    local flat = fx * fx + fy * fy
    local kept, credit, stood, dx, dy, moved = false, false, false, 0, 0, 0
    if steady then
        local along = (saidX * fx + saidY * fy) / sqrt(flat)
        local across = max(said - along * along, 0)
        local least = across + along * along * fz * fz / flat
        local dz = z - stall.z
        dx, dy = x - stall.x, y - stall.y
        moved = dx * dx + dy * dy
        local gone = moved >= max(across / 4, K.STALL_MOVED ^ 2)
        local quiet = not gone and moved + dz * dz < max(least / 4, K.STALL_QUIET ^ 2)
        stall.guess = stall.guess and not gone
        if stall.on then
            if gone and not stall.sure then
                stall.sure = true
                return
            elseif gone then
                stall.on, credit = false, true
                if sqrt(pulled.x * pulled.x + pulled.y * pulled.y + pulled.z * pulled.z)
                    > stall.stood + max(zoom - stall.stoodZoom, 0) + K.STALL_WAY then
                    pulled.Reset()
                end
            elseif said < K.STALL_WAY ^ 2 then
                return
            else
                credit, kept, stood = quiet, quiet and moved < K.STALL_CREEP ^ 2, quiet
            end
        elseif quiet then
            if least < K.STALL_SHOWN ^ 2
                and abs(along) < (along > 0 and stall.back or zoom - stall.back) + K.STALL_WAY then
                return
            elseif not stall.sure then
                stall.sure = true
                return
            end
            stall.on, credit, kept, stood = true, true, moved < K.STALL_CREEP ^ 2, true
            local backX, backY = trackX - stall.trackX, trackY - stall.trackY
            trackX, trackY, way = stall.trackX, stall.trackY, stall.way
            beforeX, beforeY, beforeWay = trackX, trackY, way
            driftFlat = stall.driftFlat
            for _, sample in ipairs(samples) do
                sample.trackX, sample.trackY, sample.way = trackX, trackY, way
            end
            pulled.Stalled(x, y, z)
            est.x, est.y, est.z = x, y, z
            if eased.at then
                eased.trackX, eased.trackY = eased.trackX - backX, eased.trackY - backY
            end
            est.markX, est.markY, est.slipX, est.slipY = trackX, trackY, 0, 0
            if stall.guess then
                est.face = est.yaw
            elseif not IsMouselooking() then
                est.face = stall.faced or stall.face
            end
            stall.heading = est.face + lead
            aimX, aimY = trackX, trackY
            prior.free = nil
            Pull(zoom)
        end
    elseif stall.on and wasOpen then
        local side = ((y - stall.y) * fx - (x - stall.x) * fy) / flat
        dx, dy = -fy * side, fx * side
        moved = dx * dx + dy * dy
        credit = moved >= K.STALL_CREEP ^ 2
    end
    if credit and not kept then
        trackX, trackY, way = trackX + dx, trackY + dy, way + sqrt(moved)
        pulled.Credit(dx, dy)
        if not stall.on then
            driftFlat = driftFlat + K.DRIFT_MOVING * sqrt(moved)
        end
        for _, sample in ipairs(samples) do
            sample.trackX, sample.trackY = sample.trackX + dx, sample.trackY + dy
        end
        if eased.at then
            eased.trackX, eased.trackY = eased.trackX + dx, eased.trackY + dy
        end
        est.markX, est.markY, est.slipX, est.slipY = trackX, trackY, 0, 0
        aimX, aimY = aimX + dx, aimY + dy
    end
    if not kept then
        stall.x, stall.y, stall.z, stall.yaw, stall.pitch, stall.zoom = x, y, z, est.yaw, est.pitch, zoom
        stall.aimX, stall.aimY = aimX, aimY
    end
    stall.open, stall.fromX, stall.fromY, stall.sure = true, stall.saidX, stall.saidY, false
    stall.trackX, stall.trackY, stall.way = trackX, trackY, way
    stall.driftFlat = driftFlat
    pulled.Mark()
    stall.faced, stall.face = stall.face or est.face, est.face
    stall.back = sqrt(pulled.x * pulled.x + pulled.y * pulled.y + pulled.z * pulled.z)
    if stood then
        stall.stood, stall.stoodZoom = stall.back, zoom
    end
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
            if abs(mx) > reachX then
                return nil, true
            end
            a, b, c = focal, -mx * cp, -mx * rise * sp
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
                fits = around <= frontEnd and abs(atan2(my, focal) - atan2(up, ahead)) < K.PITCH_STEP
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
    local gate
    if est and est.spread <= K.GRID then
        local half = max(2 * est.spread, 60)
        x, y, z, halfX, halfY, flat, tall = est.x, est.y, est.z, half, half, half, max(est.tall, 40)
        gate = max(K.FLOOR_GATE * est.tall, K.FLOOR_NEAR)
    elseif home.parts then
        if not since then
            home.turn = home.turn % #home.parts + 1
            home.ringFor = home.parts[home.turn % #home.parts + 1]
        end
        local area = home.parts[home.turn]
        x, y, z, halfX, halfY, flat = area.x, area.y, area.z or home.z, area.halfX, area.halfY, area.flat
    end
    local countX, countY = max(1, math.ceil(2 * halfX / K.GRID)), max(1, math.ceil(2 * halfY / K.GRID))
    return { picks = picks, countX = countX, countY = countY, cell = 0, cells = countX * countY, tries = {}, at = 1,
        share = max(1, math.floor(K.TRIES / (countX * countY))),
        heard = { score = {}, yaw = {}, pitch = {}, rate = {}, middle = {} },
        since = since, stamp = now, x = x, y = y, z = z, halfX = halfX, halfY = halfY, flat = flat, tall = tall,
        gate = gate }
end

local bearings, rises = {}, {}
local function Survey(began)
    local scan = seeking
    local picks, tries, heard = scan.picks, scan.tries, scan.heard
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
        local count = 0
        for pitch = K.PITCH_FROM, K.PITCH_TO + 1e-6, K.PITCH_STEP do
            count = count + 1
            heard.pitch[count] = pitch
            heard.score[count], heard.yaw[count], heard.rate[count], heard.middle[count] = Agree(picks, bearings,
                rises, pitch)
        end
        for _ = 1, scan.share do
            local best
            for index = 1, count do
                local score = heard.score[index]
                if score and (not best or score < heard.score[best]) then
                    best = index
                end
            end
            if not best then
                break
            end
            local score = heard.score[best]
            heard.score[best] = nil
            local at = #tries + 1
            for k = 1, #tries do
                if score < tries[k].score then
                    at = k
                    break
                end
            end
            if at <= K.TRIES then
                table.insert(tries, at, { score = score, x = cx, y = cy, yaw = heard.yaw[best],
                    pitch = heard.pitch[best], rate = heard.rate[best], middle = heard.middle[best] })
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
    local sure = K.SURE
    if fair and (flat > sure or upright > sure) and ns.Ground.Has(runningMap) then
        local level, tall = prior.Stand(q, n, sharper)
        if flat > sure then
            flat, upright, sure = level, tall, K.FLOOR_SURE
        elseif level < math.huge then
            flat, upright = min(flat, level), tall
        end
    end
    if not (fair and flat <= sure) then
        return false
    end
    Accept(q, n, rms, count, now, flat, upright)
    pulled.Reset()
    prior.sx = nil
    stall.on, stall.open, stall.guess, stall.face, stall.faced = false, false, n > 7, nil, nil
    est.face = Turn(q[n > 7 and 8 or 4])
    est.markX, est.markY, est.slipX, est.slipY = trackX, trackY, 0, 0
    Retrace(q, n)
    stats.within = stats.within or flat
    return true
end

local function Try(now, began)
    local x, y, z, tall, since, zoom = seeking.x, seeking.y, seeking.z, seeking.tall, seeking.since, lens.zoom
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

function lens.Pace(now, sure)
    if speed or going == 0 or stall.on or IsFalling()
        or pulled.k.on and pulled.k.chance > K.PACE_HELD and pulled.k.give > K.HOLD_GIVE then
        return
    end
    local ring = lens.ring
    lens.count = lens.count % K.PACE_RING + 1
    local entry = ring[lens.count] or {}
    ring[lens.count] = entry
    entry.t, entry.x, entry.y, entry.tx, entry.ty, entry.way, entry.sure = now, est.x, est.y, trackX, trackY,
        way, sure
    local best
    for index = 1, K.PACE_RING do
        local old = ring[index]
        if old and old ~= entry and old.t >= lens.usedAt and now - old.t >= K.PACE_SPAN
            and now - old.t <= 2 * K.PACE_SPAN and old.way <= way and (not best or old.t < best.t) then
            best = old
        end
    end
    if not best then
        return
    end
    local walked, dx, dy = way - best.way, trackX - best.tx, trackY - best.ty
    local span = sqrt(dx * dx + dy * dy)
    if walked < K.PACE_WALK or span < 0.8 * walked then
        return
    end
    local along = ((est.x - best.x) * dx + (est.y - best.y) * dy) / span
    local seen = lens.pace * min(max(along / span, 0), K.PACE_MOST)
    local noise = (sure * sure + best.sure * best.sure) / (span * span) * lens.pace * lens.pace
        + K.PACE_LEAST * K.PACE_LEAST
    local gain = lens.paceVar / (lens.paceVar + noise)
    lens.pace = min(max(lens.pace + gain * (seen - lens.pace), K.PACE_LOW), K.PACE_MOST)
    lens.paceVar, lens.usedAt = (1 - gain) * lens.paceVar, now
end

function lens.Build(text, t)
    if type(text) ~= "string" then
        return false
    end
    local det, cell = t[1] * t[5] - t[2] * t[4], K.SLIDE_CELL
    local cells, ax, ay, bx, by, n = {}, {}, {}, {}, {}, 0
    for part in text:gmatch("[^;]+") do
        local xs, ys = {}, {}
        for px, py in part:gmatch("(%-?%d+),(%-?%d+)") do
            px, py = tonumber(px), tonumber(py)
            xs[#xs + 1] = (t[5] * (px - t[3]) - t[2] * (py - t[6])) / det
            ys[#ys + 1] = (t[1] * (py - t[6]) - t[4] * (px - t[3])) / det
        end
        local count = #xs
        for i = 1, count do
            local j = i % count + 1
            n = n + 1
            ax[n], ay[n], bx[n], by[n] = xs[i], ys[i], xs[j], ys[j]
            for cx = math.floor(min(xs[i], xs[j]) / cell), math.floor(max(xs[i], xs[j]) / cell) do
                for cy = math.floor(min(ys[i], ys[j]) / cell), math.floor(max(ys[i], ys[j]) / cell) do
                    local key = cx * 100000 + cy
                    local list = cells[key] or {}
                    cells[key] = list
                    list[#list + 1] = n
                end
            end
        end
    end
    return { cells = cells, ax = ax, ay = ay, bx = bx, by = by }
end

function lens.Walls()
    local map = runningMap and ns.DnMap[runningMap]
    local data = map and map.walls
    if not (data and est) then
        return
    end
    if not (ns.DnLensOk and ns.DnLensOk[runningMap]) then
        return
    end
    local z, level = est.z + pulled.z - (prior.trust or K.EYE), 1
    for _, cut in ipairs(map.cuts or {}) do
        if z > cut then
            level = level + 1
        end
    end
    if not data[level] then
        level = 0
    end
    lens.level = level
    local built = lens.built
    if not built or built.map ~= runningMap then
        built = { map = runningMap }
        lens.built = built
    end
    if built[level] == nil then
        built[level] = lens.Build(data[level], map.w2p)
    end
    return built[level] or nil
end

function lens.Cross(walls, x, y, ex, ey)
    local cell, cells, dx, dy, best, edge = K.SLIDE_CELL, walls.cells, ex - x, ey - y, nil, nil
    for cx = math.floor(min(x, ex) / cell), math.floor(max(x, ex) / cell) do
        for cy = math.floor(min(y, ey) / cell), math.floor(max(y, ey) / cell) do
            for _, index in ipairs(cells[cx * 100000 + cy] or {}) do
                local ax, ay = walls.ax[index], walls.ay[index]
                local sx, sy = walls.bx[index] - ax, walls.by[index] - ay
                local den = dx * sy - dy * sx
                if den ~= 0 then
                    local s, u = ((ax - x) * sy - (ay - y) * sx) / den, ((ax - x) * dy - (ay - y) * dx) / den
                    if s >= 0 and s <= 1 and u >= 0 and u <= 1 and (not best or s < best) then
                        best, edge = s, index
                    end
                end
            end
        end
    end
    return edge
end

function lens.Inside(walls, x, y)
    local cell, cells, count, seen = K.SLIDE_CELL, walls.cells, 0, {}
    local cx, cy = math.floor(x / cell), math.floor(y / cell)
    for step = 0, K.SLIDE_REACH do
        for _, index in ipairs(cells[(cx + step) * 100000 + cy] or {}) do
            if not seen[index] then
                seen[index] = true
                local ax, ay, bx, by = walls.ax[index], walls.ay[index], walls.bx[index], walls.by[index]
                if (ay > y) ~= (by > y) and x < (bx - ax) * (y - ay) / (by - ay) + ax then
                    count = count + 1
                end
            end
        end
    end
    return count % 2 == 1
end

function lens.Slide(dx, dy)
    local walls = lens.Walls()
    if not walls then
        return dx, dy
    end
    local x, y = est.x + pulled.x, est.y + pulled.y
    local edge = lens.Cross(walls, x, y, x + dx, y + dy)
    if not edge or lens.Inside(walls, x, y) then
        return dx, dy
    end
    local sx, sy = walls.bx[edge] - walls.ax[edge], walls.by[edge] - walls.ay[edge]
    local length = sqrt(sx * sx + sy * sy)
    if length == 0 then
        return 0, 0
    end
    local along = (dx * sx + dy * sy) / length
    dx, dy = along * sx / length, along * sy / length
    if lens.Cross(walls, x, y, x + dx, y + dy) then
        return 0, 0
    end
    return dx, dy
end

function lens.Normal()
    return sqrt(-2 * math.log(1 - math.random())) * cos(2 * pi * math.random())
end

function lens.Doors()
    local map, built, level = ns.DnMap[runningMap], lens.built, lens.level
    if not (map and map.doors and built and level) then
        return
    end
    if not (ns.DnLensOk and ns.DnLensOk[runningMap]) then
        return
    end
    local doors = built["doors" .. level]
    if not doors then
        local t = map.w2p
        local det = t[1] * t[5] - t[2] * t[4]
        doors = {}
        for _, door in ipairs(map.doors) do
            if level == 0 or door[1] == level then
                local ends = {}
                for k = 0, 1 do
                    local px, py = door[2 + 2 * k], door[3 + 2 * k]
                    ends[2 * k + 1] = (t[5] * (px - t[3]) - t[2] * (py - t[6])) / det
                    ends[2 * k + 2] = (t[1] * (py - t[6]) - t[4] * (px - t[3])) / det
                end
                doors[#doors + 1] = ends
            end
        end
        built["doors" .. level] = doors
    end
    return doors
end

function lens.Settle(ghost)
    local n, total, square = ghost.n, 0, 0
    for i = 1, n do
        total = total + ghost.w[i]
    end
    for i = 1, n do
        ghost.w[i] = total > 0 and ghost.w[i] / total or 1 / n
        square = square + ghost.w[i] * ghost.w[i]
    end
    if square * n <= 2 then
        return
    end
    local x, y, h, at, edge, from = {}, {}, {}, 1, ghost.w[1], math.random() / n
    for i = 1, n do
        while edge < from + (i - 1) / n and at < n do
            at = at + 1
            edge = edge + ghost.w[at]
        end
        x[i], y[i] = ghost.x[at] + K.GHOST_JITTER * lens.Normal(), ghost.y[at] + K.GHOST_JITTER * lens.Normal()
        h[i] = ghost.h[at] + 0.05 * lens.Normal()
    end
    for i = 1, n do
        ghost.x[i], ghost.y[i], ghost.h[i], ghost.w[i] = x[i], y[i], h[i], 1 / n
    end
end

function lens.Door()
    local ghost, doors = lens.ghost, lens.Doors()
    if not (ghost and doors and #doors > 0) then
        return
    end
    local far = 2 * K.GHOST_DOOR * K.GHOST_DOOR
    for i = 1, ghost.n do
        local x, y, best = ghost.x[i], ghost.y[i], math.huge
        for _, door in ipairs(doors) do
            local ex, ey = door[3] - door[1], door[4] - door[2]
            local length = ex * ex + ey * ey
            local u = length > 0 and min(max(((x - door[1]) * ex + (y - door[2]) * ey) / length, 0), 1) or 0
            local gx, gy = door[1] + u * ex - x, door[2] + u * ey - y
            best = min(best, gx * gx + gy * gy)
        end
        ghost.w[i] = ghost.w[i] * (K.GHOST_FLOOR + math.exp(-best / far))
    end
    lens.Settle(ghost)
end

function lens.Step(ghost, walls, spent)
    local said, face = ghost.said, ghost.face + ghost.spin + lead
    local turn = (ghost.look and K.GHOST_MOUSE or K.GHOST_STILL) * sqrt(spent)
    for i = 1, ghost.n do
        local h = ghost.h[i] + turn * lens.Normal()
        ghost.h[i] = h
        if said > 0 then
            local x, y = ghost.x[i], ghost.y[i]
            local step, sign = said * (1 + K.GHOST_PACE * lens.Normal()), math.random() < 0.5 and 1 or -1
            for k = 0, 6 do
                local bend = math.floor((k + 1) / 2) * (k % 2 == 1 and sign or -sign) * K.GHOST_BEND
                local ex, ey = x + cos(face + h + bend) * step, y + sin(face + h + bend) * step
                if not lens.Cross(walls, x, y, ex, ey) then
                    ghost.x[i], ghost.y[i], ghost.h[i] = ex, ey, h + bend
                    break
                end
            end
        end
    end
end

function lens.Haunt(now, elapsed, said, dx, dy)
    if now - est.seen <= K.GHOST_AFTER then
        lens.ghost = nil
        return dx, dy
    end
    local walls = lens.Walls()
    if not walls then
        return dx, dy
    end
    local ghost = lens.ghost
    if not ghost or ghost.seen ~= est.seen then
        local x, y, n = est.x + pulled.x, est.y + pulled.y, K.GHOST_N
        ghost = { seen = est.seen, face = est.face, spin = 0, n = n, said = 0, at = now }
        ghost.x, ghost.y, ghost.h, ghost.w = {}, {}, {}, {}
        for i = 1, n do
            ghost.x[i], ghost.y[i] = x + K.GHOST_START * lens.Normal(), y + K.GHOST_START * lens.Normal()
            ghost.h[i], ghost.w[i] = K.GHOST_HEAD * lens.Normal(), 1 / n
        end
        lens.ghost = ghost
    end
    if IsMouselooking() then
        ghost.look = true
    elseif keys.turnLeft ~= keys.turnRight then
        ghost.spin = ghost.spin + (keys.turnLeft and pi or -pi) * elapsed
    end
    ghost.said = ghost.said + said
    if now - ghost.at >= K.GHOST_TICK then
        lens.Step(ghost, walls, now - ghost.at)
        ghost.at, ghost.said, ghost.look = now, 0, false
    end
    if now - est.seen <= K.GHOST_USE then
        return dx, dy
    end
    local mx, my = 0, 0
    for i = 1, ghost.n do
        mx, my = mx + ghost.w[i] * ghost.x[i], my + ghost.w[i] * ghost.y[i]
    end
    return mx - est.x - pulled.x, my - est.y - pulled.y
end

lens.door = CreateFrame("Frame")
lens.door:RegisterEvent("NEW_WMO_CHUNK")
lens.door:SetScript("OnEvent", function()
    lens.Door()
end)

local function Follow(now)
    Date(now)
    local q = { est.x, est.y, est.z, est.yaw, est.pitch }
    local knownFlat, knownTall = est.spread, est.tall
    SetPrior(est.x, est.y, est.z, math.max(knownFlat, K.STIFF_FLAT), math.max(knownTall, K.STIFF_TALL))
    last.rms, last.used = nil, 0
    local function Keep(unknowns, n, rms, count, sharper)
        prior.stood = false
        local flat, tall = Sureness(n, sharper)
        local zoom = use[used].zoom
        local caught = prior.Reach(unknowns, zoom, min(flat, est.spread), tall, now)
        local rawX, rawY, rawZ = unknowns[1], unknowns[2], unknowns[3]
        if tall > K.FLOOR_OPEN and not caught then
            local stood = prior.Step(unknowns, n, sharper, zoom, min(flat, est.spread))
            if stood then
                tall = 1 / sqrt(1 / (tall * tall) + 1 / (stood * stood))
            end
        end
        local held = Sureness(n, sharper, true)
        local cy, sy = cos(unknowns[4]), sin(unknowns[4])
        local across = (unknowns[2] - est.y) * cy - (unknowns[1] - est.x) * sy
        est.slipX, est.slipY = est.slipX - across * sy, est.slipY + across * cy
        local wentX, wentY = trackX - est.markX, trackY - est.markY
        local went = sqrt(wentX * wentX + wentY * wentY)
        if went >= K.STRIDE and went >= 3 * held then
            if not IsMouselooking() then
                local off = Turn(atan2(wentY + est.slipY, wentX + est.slipX) - atan2(wentY, wentX))
                est.face = Turn(est.face + K.FACE_GAIN * off)
            end
            est.markX, est.markY, est.slipX, est.slipY = trackX, trackY, 0, 0
        end
        if not keys.settled then
            est.face, keys.settled = Turn(est.face + Turn(unknowns[4] - est.yaw)), use[1].time > keys.steered
        end
        Accept(unknowns, n, rms, count, now, math.min(held, knownFlat), math.min(tall, knownTall))
        lens.Pace(now, held)
        lens.toward = 0
        pulled.Step(zoom, rawX, rawY, rawZ, now)
        Pull(zoom)
        stall.Judge(zoom)
    end
    if Take() >= K.MIN_READ then
        local fits, rms, count, sharper = Explain(q, 5, 5)
        if fits then
            Keep(q, 5, rms, count, sharper)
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

    local function Rested(size)
        local first = samples[#samples - size + 1]
        if first then
            Take(first.time)
            local tail = { est.x, est.y, est.z, yaw, est.pitch }
            local fits, rms, count, sharper = Explain(tail, 5, 5)
            if fits and rms <= K.TAIL_GOOD then
                return tail, rms, count, sharper
            end
        end
    end
    if Rested(K.TAIL_LEAST) then
        for size = K.TAIL_MOST, K.TAIL_LEAST, -1 do
            local tail, rms, count, sharper = Rested(size)
            if tail and rms * K.MIN_TOLD <= K.TAIL_GOOD * (count - 5) then
                Keep(tail, 5, rms, count, sharper)
                return "good"
            end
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
    if not keys.settled then
        est.face = Turn(est.face + Turn(yaw - est.yaw))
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
    if est and IsMouselooking() then
        est.face = est.yaw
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

driver.other = { at = -10, burst = 0, time = -1, stepped = -1, forgave = -10, own = false, epoch = 0, open = true }

function driver.other.Theirs(kind, id, maybe)
    local other = driver.other
    return kind ~= nil and kind == other.kind and id == other.id and not other.ours and other.free ~= id
        and (other.known == id or other.burst >= K.OTHER_CALLS or maybe == true and other.maybe ~= nil)
end

function driver.other.Forgive(x, y, gap)
    local other, now = driver.other, GetTime()
    if #ring >= 8 or now - other.forgave < gap then
        return
    end
    other.forgave = now
    for _, node in ipairs(candidates) do
        node.refusals, node.refused = nil, nil
    end
    BuildRing(x, y)
end

local function Mine(kind, id)
    local node = nodes[kind] and nodes[kind][id]
    return node ~= nil and node.mine == true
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
    local other = driver.other
    local theirs = other.Theirs(kind, id, true)
    if theirs and other.wish and other.wishAt == other.epoch then
        state.entries[#state.entries + 1] = other.wish
    elseif kind ~= nil and id ~= nil and not Mine(kind, id) and not other.Theirs(kind, id) then
        local node = nodes[kind] and nodes[kind][id]
        local doubt = theirs and other.maybe or nil
        local epoch = other.epoch
        if not doubt then
            if other.picked then
                other.picked.kept = nil
            end
            other.picked = node
            if node then
                node.kept = true
            end
        end
        keep(K.TRACK.MapPin, function()
            local nowKind, nowId = track.GetSuperTrackedMapPin()
            return nowKind == kind and nowId == id or doubt ~= nil and (doubt == other.rival or epoch ~= other.epoch)
        end, function()
            other.own = true
            track.SetSuperTrackedMapPin(kind, id)
            other.own = false
        end)
    end
    return state
end

local function Restore(state)
    local other = driver.other
    local kind, id = C_SuperTrack.GetSuperTrackedMapPin()
    local theirs = other.Theirs(kind, id)
    local given = theirs and other.given
    local wish = given and not state and (other.wishAt == other.epoch - 1 and other.wish or other.back)
    if given or not theirs and Mine(kind, id) then
        other.own = true
        C_SuperTrack.ClearSuperTrackedMapPin()
        other.own = false
        if wish and not wish.isSet() then
            wish.set()
        end
    end
    for _, list in pairs(nodes) do
        for _, node in pairs(list) do
            node.mine = nil
        end
    end
    if not state then
        return
    end

    local onTop
    other.wish, other.back = nil, nil
    for _, entry in ipairs(state.entries) do
        if entry.kind == K.TRACK.MapPin and other.open then
            other.back, other.backAt = entry, GetTime()
        elseif entry.kind == K.TRACK.MapPin then
            other.wish, other.wishAt = entry, other.epoch
        end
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
    local kind, id = C_SuperTrack.GetSuperTrackedMapPin()
    local top = C_SuperTrack.GetHighestPrioritySuperTrackingType()
    if (Mine(kind, id) or driver.other.Theirs(kind, id, true)) and (top == nil or top == K.TRACK.MapPin) then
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
    local over, window = GetMouseFoci()[1], _G.DungeonsForeverMapWindow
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

function driver.other.Heard(kind, id)
    local other, now = driver.other, GetTime()
    if id == nil then
        kind = nil
    end
    if now ~= other.time then
        other.time = now
        other.wasKind, other.wasId, other.wasOurs, other.wasFrame = other.kind, other.id, other.ours, other.frame
    end
    other.kind, other.id, other.ours = kind, id, other.own
    other.given, other.known, other.maybe, other.free = false, nil, nil, nil
    other.frame = now == other.stepped and frames or frames + 1
    if other.own then
        return
    end

    local node, from = nodes[kind] and nodes[kind][id], nil
    for name in debugstack(2, 12, 0):gmatch("AddOns[/\\]([^/\\]+)[/\\]") do
        if name ~= "DungeonsForever" and name:sub(1, 9) ~= "Blizzard_" then
            from = name
            break
        end
    end
    if not from then
        other.free, other.wish, other.back = id, nil, nil
        if other.picked then
            other.picked.kept = nil
        end
        other.picked = node
        if node then
            node.kept, node.mine = true, nil
        end
        return
    end

    other.burst = now - other.at <= K.OTHER_GAP and other.burst + 1 or 1
    other.at = now
    if other.burst == K.OTHER_CALLS then
        other.rival, other.name = from, C_AddOns.GetAddOnMetadata(from, "Title") or from
    end
    if kind == nil then
        other.cleared, other.open, other.epoch = now, true, other.epoch + 1
    elseif other.cleared ~= now then
        if other.open and other.back and now - other.backAt <= K.OTHER_GAP then
            other.wish, other.wishAt = other.back, other.epoch
        end
        other.open, other.maybe, other.back = false, from, nil
        other.known = from == other.rival and id or nil
    elseif node and node.lent == other.epoch - 1 and not node.kept then
        other.given, other.known, node.lent = true, id, other.epoch
        if not running and not restorer:IsShown() then
            Restore()
        end
    else
        other.free = id
        if node then
            node.mine = nil
        end
    end
end

hooksecurefunc(C_SuperTrack, "SetSuperTrackedMapPin", driver.other.Heard)
hooksecurefunc(C_SuperTrack, "ClearSuperTrackedMapPin", driver.other.Heard)
hooksecurefunc(C_SuperTrack, "ClearAllSuperTracked", driver.other.Heard)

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
        if key == "turnLeft" or key == "turnRight" then
            keys.steered, keys.settled = GetTime(), false
        end
    end)
    hooksecurefunc(name .. "Stop", function()
        keys[key] = false
    end)
end

local function Walk(now, elapsed)
    local value = GetUnitSpeed("player")
    local backward = keys.back and not keys.ahead
    if issecretvalue(value) then
        speed = nil
        going = IsPlayerMoving() and (backward and K.PACE_BACK or pace) * lens.pace or 0
    else
        speed, going = value, value
        lens.pace, lens.paceVar = 1, K.PACE_VAR
        if value > 0 and not backward then
            pace = value
        end
    end
    lens.pace = 1 + (lens.pace - 1) * math.exp(-elapsed / K.PACE_BACKTO)
    lens.paceVar = min(lens.paceVar + K.PACE_DRIFT * elapsed, K.PACE_VAR)
    if going ~= 0 then
        stillSince = now
    else
        stall.on, stall.open, stall.guess, stall.face, stall.faced = false, false, false, nil, nil
    end
    if stall.on and abs(Turn(est.face + lead - stall.heading)) > K.LINE_TURN then
        stall.on, stall.open, stall.face, stall.faced = false, false, nil, nil
        est.markX, est.markY, est.slipX, est.slipY = trackX, trackY, 0, 0
    end
    local step = stall.on and 0 or going * elapsed
    beforeX, beforeY, beforeWay, lens.before = trackX, trackY, way, lens.zoom
    lens.zoom = lens.zoom + (GetCameraZoom() - lens.zoom) * (1 - math.exp(-elapsed / K.ZOOM_LAG))
    lead = MoveTurn()
    way = way + step
    if IsMouselooking() or keys.turnLeft ~= keys.turnRight then
        keys.steered, keys.settled = now, false
    end
    if not est then
        return
    end

    local turned = est.rate * elapsed
    est.yaw = Turn(est.yaw + turned)
    if IsMouselooking() then
        est.face, eased.spin = est.yaw, eased.spin + turned
    elseif not keys.settled then
        est.face, eased.spin = Turn(est.face + turned), eased.spin + turned
    end
    if going > 0 then
        local along, said = est.face + lead, going * elapsed
        local dx, dy = cos(along) * said, sin(along) * said
        stall.saidX, stall.saidY = stall.saidX + dx, stall.saidY + dy
        if not stall.on then
            local cp = cos(est.pitch)
            if pulled.held and cp > 0.1 and now - est.seen <= K.CAM_FRESH then
                local fx, fy = cos(est.yaw), sin(est.yaw)
                local toward = -(dx * fx + dy * fy)
                if toward > 0 then
                    local cut = max(toward - max(pulled.held * cp - lens.toward, 0), 0)
                    dx, dy, lens.toward = dx + cut * fx, dy + cut * fy, lens.toward + toward - cut
                end
            end
            if now - est.seen > K.SLIDE_AFTER then
                dx, dy = lens.Slide(dx, dy)
            end
            dx, dy = lens.Haunt(now, elapsed, said, dx, dy)
            trackX, trackY = trackX + dx, trackY + dy
            est.x, est.y = est.x + dx, est.y + dy
        end
    elseif lens.ghost then
        local dx, dy = lens.Haunt(now, elapsed, 0, 0, 0)
        trackX, trackY = trackX + dx, trackY + dy
        est.x, est.y = est.x + dx, est.y + dy
    end
    local grown = (step == 0 and K.DRIFT_STILL or K.DRIFT) * elapsed
    local level = (IsMouselooking() and K.DRIFT_STEERED or K.DRIFT_MOVING) + (speed and 0 or K.DRIFT_GUESSED)
    est.spread = est.spread + grown + level * step
    est.tall = est.tall + grown + K.DRIFT_CLIMB * step
    driftFlat = driftFlat + (level + K.DRIFT_TURN * abs(est.rate)) * step
end

local function Span()
    return math.min(K.WINDOW_MAX, math.max(K.WINDOW_MIN, K.ROUNDS * #ring * hold * frameTime))
end

local function Read()
    local frame = C_Navigation.GetFrame()
    if not frame then
        return
    end
    if frame:IsAnchoringRestricted() then
        return nil, nil, true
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
    local sample = { node = node, time = when, x = x, y = y, zoom = lens.before, trackX = beforeX,
        trackY = beforeY, way = beforeWay, ox = 0, oy = 0, walked = 0, age = 0, weight = 1 / K.NOISE }
    Classify(sample)
    samples[#samples + 1] = sample
    node.read = when
    fresh = fresh + 1
    stats.readings = stats.readings + 1
end

local function Switch(node)
    Learn()
    node.mine = true
    if driver.other.open then
        node.lent = driver.other.epoch
    end
    driver.other.own = true
    C_SuperTrack.SetSuperTrackedMapPin(node.kind, node.id)
    driver.other.own = false
    current = { node = node, frame = frames, ours = true }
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
        driver.other.Forgive(ringX, ringY, K.OTHER_AGAIN)
    end
end

local function Watch(now)
    local other = driver.other
    local kind, id, ours, since = other.kind, other.id, other.ours, other.frame
    if other.time == now then
        kind, id, ours, since = other.wasKind, other.wasId, other.wasOurs, other.wasFrame
    else
        local nowKind, nowId = C_SuperTrack.GetSuperTrackedMapPin()
        if nowKind ~= kind or nowId ~= id then
            local mine = Mine(nowKind, nowId)
            other.kind, other.id, other.ours, other.frame = nowKind, nowId, mine, frames
            if ours and current and current.ours and (nowKind == nil or mine) then
                Refuse(current.node)
                kind = nil
            else
                if nowKind ~= nil and not mine then
                    other.burst = now - other.at <= K.OTHER_GAP and other.burst + 1 or 1
                    other.at = now
                end
                kind, id, ours, since = nowKind, nowId, mine, frames
            end
        end
    end

    local node = kind and nodes[kind] and nodes[kind][id]
    if node and not node.far then
        node = nil
    end
    local top = node and C_SuperTrack.GetHighestPrioritySuperTrackingType()
    if top ~= nil and top ~= K.TRACK.MapPin then
        stats.outranked = top
        if current and current.ours then
            switchAfter = now + 1
        end
        node = nil
    end
    local same = current and current.node == node and current.frame == since
    if not node or (ours and not same) then
        current = nil
    elseif not same then
        current = { node = node, frame = since, ours = false }
    end
end

local function Resting(now)
    return est ~= nil and est.sure and not searching and going == 0 and now - stillSince >= K.REST_AFTER
        and est.spread <= K.STIFF_FLAT
end

local function Step(now, elapsed)
    frames = frames + 1
    driver.other.stepped = now
    frameTime = frameTime + 0.1 * (math.min(elapsed, 0.2) - frameTime)
    Walk(now, elapsed)

    if measured and now >= sized.watch then
        sized.watch = now + K.WATCH
        if sized.Changed() then
            sized.Again(now)
        end
    end

    if not measured then
        local done = Measure()
        if done == false or (done == nil and now - sized.from > K.FRAME_WAIT) then
            Locator.Stop()
            return
        end
    end

    Watch(now)
    if current and measured then
        local age, wait = frames - current.frame, current.ours and hold or 1
        local x, y, secret = Read()
        if secret then
            Locator.Stop()
            return
        elseif x then
            if age < wait then
                current.first = x
            elseif age == wait then
                if wait == 2 then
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

    local span = Span()
    while samples[1] and now - samples[1].time > span do
        table.remove(samples, 1)
    end

    local resting = Resting(now)
    if resting then
        est.seen = now
    end
    local waits = now - driver.other.at <= K.OTHER_HOLD
        or (resting and current ~= nil and not current.ours and current.x ~= nil)
    if (not current or frames - current.frame >= hold) and now >= switchAfter and not Pressed() and not waits then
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
    if home.ringFor then
        BuildRing(home.ringFor.x, home.ringFor.y)
        home.ringFor = nil
    end
end

driver:SetScript("OnUpdate", function(_, elapsed)
    local now = GetTime()
    if now < blockedUntil then
        return
    end
    local ok, problem = pcall(Step, now, elapsed)
    if not ok then
        blockedUntil = now + 1
        if not driver.reported then
            driver.reported = true
            geterrorhandler()(problem)
        end
    end
end)

local function Begin(mapId, start)
    candidates = {}
    local pieces = start.pieces or { start }
    for _, list in pairs(nodes) do
        for _, node in pairs(list) do
            node.far = nil
            local far = true
            for _, area in ipairs(pieces) do
                local dx = math.max(area.minX - node[1], 0, node[1] - area.maxX)
                local dy = math.max(area.minY - node[2], 0, node[2] - area.maxY)
                far = far and dx * dx + dy * dy >= K.KEEP_AWAY * K.KEEP_AWAY
            end
            if far then
                candidates[#candidates + 1] = node
                node.far = true
            end
        end
    end
    home = start
    BuildRing(start.x, start.y)
    driver.other.Forgive(start.x, start.y, 0)
    if #ring < 8 then
        return false
    end

    if saved then
        restorer:Hide()
    else
        saved = Remember()
    end
    ShowMarker(false)
    driver.other.frame, driver.other.time = frames - 2, -1
    pressed = nil
    press:RegisterEvent("GLOBAL_MOUSE_DOWN")
    sized.frame:RegisterEvent("DISPLAY_SIZE_CHANGED")
    sized.frame:RegisterEvent("UI_SCALE_CHANGED")
    sized.frame:RegisterEvent("CVAR_UPDATE")

    local now = GetTime()
    running, runningMap, measured, sized.from, sized.watch = true, mapId, false, now, 0
    samples, used, est = {}, 0, nil
    pulled.Reset()
    prior.sx = nil
    searching, searchAt, searchGap, lostSince, seeking = true, 0, K.SEARCH_GAP, nil, nil
    current, lastX = nil, nil
    hold, agree, differ = proven and 1 or 2, 0, 0
    switchAfter, solveAt, fresh, blockedUntil = 0, 0, 0, 0
    trackX, trackY, beforeX, beforeY, stillSince = 0, 0, 0, 0, now
    speed, going, lens.zoom, lens.before, eased.at = nil, 0, GetCameraZoom(), GetCameraZoom(), nil
    stall.on, stall.open, stall.saidX, stall.saidY, stall.since = false, false, 0, 0, now
    way, beforeWay, lead, adrift, swerve = 0, 0, 0, false, false
    driftFlat = 0
    stats = { start = now, readings = 0, switches = 0, refused = 0, fits = 0, rough = 0, failed = 0, searches = 0,
        found = 0, lost = 0, cost = 0, valid = 0, invalid = 0 }
    last.rms, last.used, last.side, last.sideKept = nil, 0, 0, 0
    driver:Show()
    return true
end

local function upLocator()
    local L = rawget(_G, "DungeonNavLocator")
    if type(L) == "table" and type(L.IsRunning) == "function" and L.IsRunning() then
        return L
    end
end

function Locator.IsRunning()
    return running or upLocator() ~= nil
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
    return C_SuperTrack ~= nil and C_Navigation ~= nil and ns.DnAnchors ~= nil
end

function Locator.Other()
    local other, now = driver.other, GetTime()
    if other.burst < K.OTHER_CALLS or now - other.at > K.OTHER_GAP then
        return
    end
    local name = other.name or true
    if not running or now - stats.start < K.OTHER_AFTER or (est and est.sure and now - est.seen < K.OTHER_AFTER) then
        return nil, name
    end
    return name, name
end

function Locator.Behind()
    if not running or (est and est.sure) or #samples < 2 * K.MIN_PINS or searchGap < K.SEARCH_GAP_MAX then
        return false
    end
    local front = 0
    for _, sample in ipairs(samples) do
        if sample.kind == K.FREE or sample.kind == K.TOP then
            front = front + 1
        end
    end
    return front <= K.BEHIND * #samples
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
            floor = -1 }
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
            time = GetTime(), spread = max(est.spread, est.tall / 3, pulled.unsure), still = going == 0, floor = runningFloor }
    end
    running, runningMap = false, nil
    driver:Hide()
    press:UnregisterEvent("GLOBAL_MOUSE_DOWN")
    sized.frame:UnregisterAllEvents()
    stats.stop = GetTime()
    restorer:Show()
end

function Locator.Shown()
    if not running or not est or not est.sure then
        eased.at = nil
        return
    end
    local now = GetTime()
    local x, y, z, face = est.x + pulled.x, est.y + pulled.y, est.z + pulled.z, est.face
    if eased.at and now - eased.at <= K.EASE_GAP then
        if now >= eased.hold then
            local left = math.exp((eased.at - now) / K.EASE)
            eased.x, eased.y, eased.z = eased.x * left, eased.y * left, eased.z * left
        end
        local dx, dy = x - eased.wasX - trackX + eased.trackX, y - eased.wasY - trackY + eased.trackY
        eased.x, eased.y, eased.z = eased.x + dx, eased.y + dy, eased.z + z - eased.wasZ
        eased.turn = Turn(eased.turn * math.exp((eased.at - now) / K.EASE_TURN)
            + Turn(face - eased.wasFace - eased.spin + eased.wasSpin))
        if eased.x * eased.x + eased.y * eased.y > K.EASE_OFF * K.EASE_OFF then
            eased.x, eased.y, eased.z, eased.turn, eased.hold = 0, 0, 0, 0, 0
        elseif dx * dx + dy * dy > K.EASE_FAR * K.EASE_FAR and now >= eased.free then
            eased.hold, eased.free = now + K.EASE_HOLD, now + 2 * K.EASE_HOLD
        end
    else
        eased.x, eased.y, eased.z, eased.turn, eased.hold, eased.free = 0, 0, 0, 0, 0, 0
    end
    eased.at, eased.wasX, eased.wasY, eased.wasZ, eased.wasFace = now, x, y, z, face
    eased.trackX, eased.trackY, eased.wasSpin = trackX, trackY, eased.spin
    return x - eased.x, y - eased.y, z - eased.z - K.EYE, Turn(face - eased.turn), now - est.seen, going,
        max(est.spread, est.tall / 3, pulled.unsure), max(est.spread, est.tall / 3, pulled.doubt)
end

if WorldMapFrame and type(hooksecurefunc) == "function" then
    pcall(hooksecurefunc, WorldMapFrame, "Show", function()
        Locator.Stop()
    end)
end

function Locator.Get()
    local ux, uy, uz = UnitPosition("player")
    if type(ux) == "number" and type(uy) == "number" then
        if type(_G.issecretvalue) ~= "function" or not _G.issecretvalue(ux) then
            return ux, uy, uz or 0, GetPlayerFacing(), 0,
                GetUnitSpeed and (select(1, GetUnitSpeed("player")) or 0) or 0, 2
        end
    end
    local L = upLocator()
    if L and type(L.Get) == "function" then
        local ok, x, y, z, yaw, age, sp, spread = pcall(L.Get)
        if ok and type(x) == "number" then
            return x, y, z, yaw, age, sp, spread
        end
    end
    if not running or not est or not est.sure then
        return
    end
    return est.x + pulled.x, est.y + pulled.y, est.z + pulled.z - K.EYE, est.yaw, GetTime() - est.seen, speed or 0,
        max(est.spread, est.tall / 3, pulled.unsure)
end

function Locator.Diag()
    local e = est
    return { running = running, map = runningMap, sure = e and e.sure or nil,
        x = e and e.x or nil, y = e and e.y or nil, z = e and e.z or nil,
        spread = e and e.spread or nil, tall = e and e.tall or nil, seen = e and e.seen or nil,
        samples = #samples, searching = searching, searchGap = searchGap,
        blocked = blockedUntil, frames = frames, hold = hold, proven = proven,
        stats = stats, measured = measured, now = GetTime(),
        home = home and { home.x, home.y, home.z, home.halfX, home.halfY, home.tall } or nil }
end
