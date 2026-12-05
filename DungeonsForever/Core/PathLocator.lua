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
}

local function __LoadPathLocator()
local PIN_TYPE = Enum and Enum.SuperTrackingMapPinType and Enum.SuperTrackingMapPinType.TaxiNode or 2
local TRACK = Enum and Enum.SuperTrackingType or {}
local TRACK_QUEST, TRACK_WAYPOINT = TRACK.Quest or 0, TRACK.UserWaypoint or 1
local TRACK_CONTENT, TRACK_PIN, TRACK_VIGNETTE = TRACK.Content or 4, TRACK.MapPin or 6, TRACK.Vignette or 7
local MARKER_ALPHA = { Occluded = 0.6, InRange = 1 }
local ACTIVE_ANCHORS = 6
local FIRST_ANCHORS = 4
local SETTLE, SETTLE_MAX = 0.3, 1.0
local MOVING_GAP, IDLE_GAP = 0.05, 0.15
local MAX_AGE = 1.5
local RATE_SPAN = 2
local TIMEOUT = 0.4
local GATE_MIN, GATE_MAX = 6, 80
local HEIGHT_SLACK = 60
local ACQUIRE_SLACK = 0.6
local UNSURE = 40
local RESIDUAL_GOOD, RESIDUAL_LIMIT = 1.5, 15
local REJECTS_TO_LOSE, MISSES_TO_LOSE = 4, 3
local SAME_READING, SAME_DRIFT, SAME_WINDOW = 3, 8, 6
local PIN_CHECK = 0.1
local CONFIRM_WAIT = 2
local MAX_SPEED = 45
local MIN_SPEED = 0.4
local HEADING_SPEED = 1.5
local HEIGHT_SAMPLES = 5
local EXTRAPOLATE = 0.3
local AGE_WEIGHT = 3

local Locator = {}
ns.PathLocator = Locator

local ENABLED = false

function Locator.Enabled()
    return ENABLED
end

local driver = CreateFrame("Frame")
driver:Hide()

local running, runningMap = false, nil
local acquiring, acquireStart, acquiredAt, acquireFrom = true, 0, 0, 0
local anchors, ours, pool, deaf, candidates = {}, {}, {}, {}, {}
local rotated, reorderDue = false, false
local current, previous = 1, nil
local pinChecked, pinRefused = false, false
local lastValue, lastValueAt, lastValueAnchor
local confirmed = false
local interval = 0
local outranked
local switchedAt, lastSwitch = 0, 0
local pending, switchAfter = false, 0
local settle = SETTLE
local fix
local velocityX, velocityY = 0, 0
local heading
local unsure = 0
local heights = {}
local misses, rejects, lastSuccess = 0, 0, 0
local moving, motionSince = false, 0
local saved
local blockedUntil = 0

local function Range(anchor, x, y, z)
    local dx, dy, dz = x - anchor.x, y - anchor.y, z - anchor.z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function Solve3(a11, a12, a13, a21, a22, a23, a31, a32, a33, b1, b2, b3)
    local c11 = a22 * a33 - a23 * a32
    local c12 = a21 * a33 - a23 * a31
    local c13 = a21 * a32 - a22 * a31
    local det = a11 * c11 - a12 * c12 + a13 * c13
    if det == 0 or det ~= det then
        return
    end

    local x = (b1 * c11 - a12 * (b2 * a33 - a23 * b3) + a13 * (b2 * a32 - a22 * b3)) / det
    local y = (a11 * (b2 * a33 - a23 * b3) - b1 * c12 + a13 * (a21 * b3 - b2 * a31)) / det
    local z = (a11 * (a22 * b3 - b2 * a32) - a12 * (a21 * b3 - b2 * a31) + b1 * c13) / det
    return x, y, z
end

local function Estimate(now)
    local ahead = math.min(now - fix.time, EXTRAPOLATE)
    return fix.x + velocityX * ahead, fix.y + velocityY * ahead, fix.z
end

local function Predict(anchor, now)
    return Range(anchor, Estimate(now))
end

local function ForgetMotion(now)
    velocityX, velocityY = 0, 0
    motionSince = now
end

local function Round()
    return interval * #anchors
end

local function UpdateVelocity(now)
    if not fix then
        return
    end

    local s11, s12, s22, t1, t2, used = 0, 0, 0, 0, 0, 0
    for _, anchor in ipairs(anchors) do
        local earlier = anchor.earlierTime
        if not anchor.bad and anchor.time and earlier and earlier >= motionSince
            and now - anchor.time <= math.max(MAX_AGE, 1.3 * Round())
            and anchor.time - earlier <= math.max(RATE_SPAN, 1.5 * Round()) and anchor.time > earlier then
            local range = Range(anchor, fix.x, fix.y, fix.z)
            if range > 0 then
                local ux, uy = (fix.x - anchor.x) / range, (fix.y - anchor.y) / range
                local rate = (anchor.distance - anchor.earlier) / (anchor.time - earlier)
                s11, s12, s22 = s11 + ux * ux, s12 + ux * uy, s22 + uy * uy
                t1, t2 = t1 + ux * rate, t2 + uy * rate
                used = used + 1
            end
        end
    end
    local det = s11 * s22 - s12 * s12
    if used < 3 or det < 1e-6 then
        return
    end

    local vx, vy = (t1 * s22 - t2 * s12) / det, (s11 * t2 - s12 * t1) / det
    local speed = math.sqrt(vx * vx + vy * vy)
    if speed > MAX_SPEED or speed < MIN_SPEED then
        velocityX, velocityY = 0, 0
        return
    end
    velocityX, velocityY = vx, vy
    if speed >= HEADING_SPEED then
        heading = math.atan2(vy, vx)
    end
end

local function Prepare(list, now, adjust)
    for _, anchor in ipairs(list) do
        local distance, age = anchor.distance, now - anchor.time
        if adjust and fix and (velocityX ~= 0 or velocityY ~= 0) then
            local range = Range(anchor, fix.x, fix.y, fix.z)
            if range > 0 then
                distance = distance + ((fix.x - anchor.x) * velocityX + (fix.y - anchor.y) * velocityY) / range * age
            end
        end
        anchor.use = distance
        anchor.weight = adjust and 1 / (1 + AGE_WEIGHT * age) or 1
    end
end

local function LinearFix(list)
    local first = list[1]
    local base = first.x * first.x + first.y * first.y + first.z * first.z - first.use * first.use
    local s11, s12, s13, s22, s23, s33, t1, t2, t3 = 0, 0, 0, 0, 0, 0, 0, 0, 0
    for index = 2, #list do
        local anchor = list[index]
        local ax, ay, az = 2 * (anchor.x - first.x), 2 * (anchor.y - first.y), 2 * (anchor.z - first.z)
        local b = anchor.x * anchor.x + anchor.y * anchor.y + anchor.z * anchor.z - anchor.use * anchor.use - base
        s11, s12, s13 = s11 + ax * ax, s12 + ax * ay, s13 + ax * az
        s22, s23, s33 = s22 + ay * ay, s23 + ay * az, s33 + az * az
        t1, t2, t3 = t1 + ax * b, t2 + ay * b, t3 + az * b
    end
    return Solve3(s11, s12, s13, s12, s22, s23, s13, s23, s33, t1, t2, t3)
end

local function Residual(x, y, z, list)
    local sum, weights = 0, 0
    for _, anchor in ipairs(list) do
        local miss = Range(anchor, x, y, z) - anchor.use
        sum, weights = sum + anchor.weight * miss * miss, weights + anchor.weight
    end
    return math.sqrt(sum / weights)
end

local function Refine(x, y, z, list)
    for _ = 1, 3 do
        local s11, s12, s13, s22, s23, s33, t1, t2, t3 = 0, 0, 0, 0, 0, 0, 0, 0, 0
        for _, anchor in ipairs(list) do
            local dx, dy, dz = x - anchor.x, y - anchor.y, z - anchor.z
            local range = math.sqrt(dx * dx + dy * dy + dz * dz)
            if range > 0 then
                local weight = anchor.weight
                local ux, uy, uz = dx / range, dy / range, dz / range
                local miss = range - anchor.use
                s11, s12, s13 = s11 + weight * ux * ux, s12 + weight * ux * uy, s13 + weight * ux * uz
                s22, s23, s33 = s22 + weight * uy * uy, s23 + weight * uy * uz, s33 + weight * uz * uz
                t1, t2, t3 = t1 - weight * ux * miss, t2 - weight * uy * miss, t3 - weight * uz * miss
            end
        end
        local stepX, stepY, stepZ = Solve3(s11, s12, s13, s12, s22, s23, s13, s23, s33, t1, t2, t3)
        if not stepX then
            break
        end
        x, y, z = x + stepX, y + stepY, z + stepZ
    end
    return x, y, z, Residual(x, y, z, list)
end

local function Median(values)
    local sorted = {}
    for index, value in ipairs(values) do
        sorted[index] = value
    end
    table.sort(sorted)
    return sorted[math.ceil(#sorted / 2)]
end

local function Accept(x, y, z, residual, count, now)
    heights[#heights + 1] = z
    if #heights > HEIGHT_SAMPLES then
        table.remove(heights, 1)
    end

    fix = { x = x, y = y, z = z, height = Median(heights), time = now, residual = residual, count = count }
    rejects = 0
    if count > 4 and residual < RESIDUAL_GOOD then
        unsure = unsure > 1 and unsure * 0.5 or 0
        confirmed = true
    elseif now - acquiredAt > CONFIRM_WAIT then
        confirmed = true
    end
end

local function Gather(now, maxAge, since)
    local list = {}
    for _, anchor in ipairs(anchors) do
        if not anchor.bad and anchor.time and now - anchor.time <= maxAge and anchor.time >= since then
            list[#list + 1] = anchor
        end
    end
    return list
end

local function Solve(now)
    if acquiring then
        local list = Gather(now, FIRST_ANCHORS * settle + ACQUIRE_SLACK, acquireStart)
        if #list < FIRST_ANCHORS then
            return
        end
        Prepare(list, now, false)
        local x, y, z = LinearFix(list)
        if not x then
            return
        end
        if #list > 4 then
            x, y, z = Refine(x, y, z, list)
        end
        for index = #heights, 1, -1 do
            heights[index] = nil
        end
        ForgetMotion(now)
        acquiring, acquiredAt, unsure, confirmed = false, now, UNSURE, false
        reorderDue = rotated
        Accept(x, y, z, Residual(x, y, z, list), #list, now)
        return
    end

    local list = Gather(now, math.max(MAX_AGE, 1.3 * Round()), 0)
    if #list < 4 then
        return
    end
    UpdateVelocity(now)
    Prepare(list, now, true)
    local startX, startY, startZ = Estimate(now)
    local x, y, z, residual = Refine(startX, startY, startZ, list)
    if residual <= RESIDUAL_LIMIT + unsure * 0.5 then
        Accept(x, y, z, residual, #list, now)
    else
        rejects = rejects + 1
    end
end

local function GoodAnchors()
    local count = 0
    for _, anchor in ipairs(anchors) do
        if not anchor.bad then
            count = count + 1
        end
    end
    return count
end

local function InFirstRound(index)
    local seen = 0
    for offset = 0, #anchors - 1 do
        local candidate = (acquireFrom + offset) % #anchors + 1
        if not anchors[candidate].bad then
            seen = seen + 1
            if candidate == index then
                return seen <= FIRST_ANCHORS
            end
        end
    end
    return false
end

local function NextAnchor()
    local index = current
    for _ = 1, #anchors do
        index = index % #anchors + 1
        if not anchors[index].bad and (not acquiring or InFirstRound(index)) then
            return index
        end
    end
    return current
end

local function NewAnchor(id)
    local node = ns.PathAnchors.nodes[id]
    return { id = id, x = node[1], y = node[2], z = node[3], misses = 0 }
end

local function Replace(index, alone)
    if #pool == 0 then
        return false
    end

    local old = anchors[index]
    anchors[index] = NewAnchor(table.remove(pool, 1))
    if alone then
        deaf[old.id] = true
    else
        pool[#pool + 1] = old.id
        rotated = true
    end
    if previous == old then
        previous = nil
    end
    return true
end

local function Reorder()
    local kept, list = {}, {}
    for _, anchor in ipairs(anchors) do
        kept[anchor.id] = anchor
    end
    for _, id in ipairs(candidates) do
        if not deaf[id] then
            list[#list + 1] = id
        end
    end
    for _, id in ipairs(candidates) do
        if deaf[id] then
            list[#list + 1] = id
        end
    end

    local was = anchors[current].id
    anchors, pool, current = {}, {}, 0
    for index, id in ipairs(list) do
        if index <= ACTIVE_ANCHORS then
            anchors[index] = kept[id] or NewAnchor(id)
            if id == was then
                current = index
            end
        else
            pool[#pool + 1] = id
        end
    end
    rotated, reorderDue = false, false
end

local function PinRefused(anchor)
    local kind, id = C_SuperTrack.GetSuperTrackedMapPin()
    if id ~= nil and not (kind == PIN_TYPE and id == anchor.id) then
        return true
    end

    local top = C_SuperTrack.GetHighestPrioritySuperTrackingType and C_SuperTrack.GetHighestPrioritySuperTrackingType()
    outranked = top ~= nil and top ~= TRACK_PIN and top or nil
    return outranked ~= nil
end

local function Switch(index, now)
    previous = anchors[current]
    current = index
    pending, pinChecked, pinRefused = false, false, false
    if not pcall(C_SuperTrack.SetSuperTrackedMapPin, PIN_TYPE, anchors[index].id) then
        blockedUntil = now + 2
    end
    switchedAt, lastSwitch = now, now
end

local function Lose(now)
    if now - acquiredAt < 2 then
        settle = math.min(settle * 1.5, SETTLE_MAX)
        acquireFrom = (acquireFrom + 1) % #anchors
    else
        settle = SETTLE
    end
    acquiring, acquireStart, confirmed = true, now, false
    misses, rejects = 0, 0
    ForgetMotion(now)
end

local function Store(anchor, distance, now)
    if anchor.time and anchor.time >= motionSince then
        anchor.earlier, anchor.earlierTime = anchor.distance, anchor.time
    else
        anchor.earlier, anchor.earlierTime = nil, nil
    end
    anchor.distance, anchor.time, anchor.misses = distance, now, 0
    if lastValueAt and now - lastValueAt < 1 then
        interval = interval > 0 and interval + 0.25 * (now - lastValueAt - interval) or now - lastValueAt
    end
    lastValue, lastValueAt, lastValueAnchor = distance, now, anchor
    misses, lastSuccess = 0, now
end

local function Missed(anchor, now)
    if anchor.misses == 0 then
        anchor.missedAt = now
    end
    anchor.misses = anchor.misses + 1
    misses = misses + 1
    if anchor.misses >= 2 then
        local alone = lastSuccess > anchor.missedAt
        if alone or acquiring then
            if Replace(current, alone) then
                misses = 0
                return
            elseif alone and GoodAnchors() > 4 then
                anchor.bad = true
                misses = 0
                return
            end
            anchor.misses = 0
        end
    end
    if not acquiring and misses >= MISSES_TO_LOSE then
        Lose(now)
    end
end

local function Step(now)
    if pending then
        if now >= switchAfter then
            Switch(NextAnchor(), now)
        end
        return
    end

    local anchor = anchors[current]
    local distance = C_Navigation.GetDistance()
    if issecretvalue and issecretvalue(distance) then
        blockedUntil = now + 2
        return
    end
    if type(distance) ~= "number" then
        distance = 0
    end

    local waited = now - switchedAt
    local other = previous ~= anchor and previous or nil
    local outcome
    if not pinChecked and waited >= PIN_CHECK and C_SuperTrack.GetSuperTrackedMapPin then
        pinChecked, pinRefused = true, PinRefused(anchor)
    end
    if pinRefused then
        outcome = "miss"
        if outranked then
            blockedUntil = now + 1
        end
    elseif acquiring or not fix then
        if distance > 0 and waited >= settle then
            local since = lastValueAt and now - lastValueAt
            if since and since < SAME_WINDOW and lastValueAnchor ~= anchor
                and math.abs(distance - lastValue) <= SAME_READING + SAME_DRIFT * since then
                outcome = waited >= settle + TIMEOUT and "miss" or nil
            else
                outcome = "reading"
            end
        elseif waited >= settle + TIMEOUT then
            outcome = "miss"
        end
    else
        local expected = Predict(anchor, now)
        local gate = math.min(GATE_MAX, GATE_MIN + unsure + 3 * fix.residual + 15 * (now - fix.time))
            + HEIGHT_SLACK * math.abs(fix.z - anchor.z) / expected
        local elsewhere = other and Predict(other, now)
        if distance > 0 and math.abs(distance - expected) <= gate then
            if not elsewhere or math.abs(elsewhere - expected) > 2 * gate or waited >= settle then
                outcome = "reading"
            end
        elseif distance > 0 and waited >= settle and not (elsewhere and math.abs(distance - elsewhere) <= gate) then
            Lose(now)
            lastValueAt = nil
            outcome = "lost"
        elseif waited >= TIMEOUT then
            outcome = "miss"
        end
    end
    if not outcome then
        return
    end

    if outcome == "reading" then
        Store(anchor, distance, now)
        Solve(now)
        if not acquiring and rejects >= REJECTS_TO_LOSE then
            Lose(now)
        end
        if reorderDue and not acquiring then
            Reorder()
        end
    elseif outcome == "miss" then
        Missed(anchor, now)
    end

    pending = true
    local busy = moving or acquiring or velocityX ~= 0 or velocityY ~= 0
    switchAfter = math.max(now, lastSwitch + (busy and MOVING_GAP or IDLE_GAP))
    if now >= switchAfter then
        Switch(NextAnchor(), now)
    end
end

local function NativeQuestDetailOpen()
    local qf = QuestMapFrame
    return (qf and qf.DetailsFrame and qf.DetailsFrame.IsShown and qf.DetailsFrame:IsShown()) and true or false
end

driver:SetScript("OnUpdate", function()
    if NativeQuestDetailOpen() then
        return
    end
    local now = GetTime()
    if now < blockedUntil then
        return
    end
    if not pcall(Step, now) then
        blockedUntil = now + 1
    end
end)

local motion = CreateFrame("Frame")
motion:RegisterEvent("PLAYER_STARTED_MOVING")
motion:RegisterEvent("PLAYER_STOPPED_MOVING")
motion:SetScript("OnEvent", function(_, event)
    moving = event == "PLAYER_STARTED_MOVING"
    ForgetMotion(GetTime())
end)

local function ShowMarker(shown)
    local marker, states = SuperTrackedFrame, Enum and Enum.NavigationState
    if type(marker) ~= "table" or not marker.SetTargetAlphaForState or not states then
        return
    end
    for name, alpha in pairs(MARKER_ALPHA) do
        if states[name] ~= nil then
            pcall(marker.SetTargetAlphaForState, marker, states[name], shown and alpha or 0)
        end
    end
end

local function Remember()
    local track = C_SuperTrack
    local state = { entries = {} }
    local function keep(kind, isSet, set)
        state.entries[#state.entries + 1] = { kind = kind, isSet = isSet, set = set }
    end

    pcall(function()
        local quest = track.GetSuperTrackedQuestID()
        if quest and quest ~= 0 then
            keep(TRACK_QUEST, function()
                return track.GetSuperTrackedQuestID() == quest
            end, function()
                track.SetSuperTrackedQuestID(quest)
            end)
        end
    end)
    pcall(function()
        if track.IsSuperTrackingUserWaypoint() then
            keep(TRACK_WAYPOINT, track.IsSuperTrackingUserWaypoint, function()
                track.SetSuperTrackedUserWaypoint(true)
            end)
        end
    end)
    pcall(function()
        local contentType, contentId = track.GetSuperTrackedContent()
        if contentType ~= nil and contentId ~= nil then
            keep(TRACK_CONTENT, function()
                local nowType, nowId = track.GetSuperTrackedContent()
                return nowType == contentType and nowId == contentId
            end, function()
                track.SetSuperTrackedContent(contentType, contentId)
            end)
        end
    end)
    pcall(function()
        local vignette = track.GetSuperTrackedVignette()
        if vignette then
            keep(TRACK_VIGNETTE, function()
                return track.GetSuperTrackedVignette() == vignette
            end, function()
                track.SetSuperTrackedVignette(vignette)
            end)
        end
    end)
    pcall(function()
        local kind, id = track.GetSuperTrackedMapPin()
        if kind ~= nil and id ~= nil and not (kind == PIN_TYPE and ours[id]) then
            keep(TRACK_PIN, function()
                local nowKind, nowId = track.GetSuperTrackedMapPin()
                return nowKind == kind and nowId == id
            end, function()
                track.SetSuperTrackedMapPin(kind, id)
            end)
        end
    end)
    pcall(function()
        state.active = track.GetHighestPrioritySuperTrackingType()
    end)
    return state
end

local function Restore(state)
    local track = C_SuperTrack
    pcall(function()
        local kind, id = track.GetSuperTrackedMapPin()
        if kind == PIN_TYPE and ours[id] then
            track.ClearSuperTrackedMapPin()
        end
    end)
    if not state then
        return
    end

    local last
    for _, entry in ipairs(state.entries) do
        if entry.kind == state.active then
            last = entry
        else
            pcall(function()
                if not entry.isSet() then
                    entry.set()
                end
            end)
        end
    end
    if last then
        pcall(function()
            if not last.isSet() then
                last.set()
            end
        end)
    end
end

function Locator.Available()
    if not ENABLED then
        return false
    end
    return C_SuperTrack ~= nil and C_SuperTrack.SetSuperTrackedMapPin ~= nil and C_Navigation ~= nil
        and C_Navigation.GetDistance ~= nil and ns.PathAnchors ~= nil
end

function Locator.IsRunning()
    return running
end

function Locator.Start(mapId)
    if not Locator.Available() then
        return false
    end
    if running and runningMap == mapId then
        return true
    end
    if running then
        Locator.Stop()
    end

    local nodes = ns.PathAnchors.nodes
    local order, late = {}, {}
    for _, id in ipairs(ns.PathAnchors.maps[mapId] or ns.PathAnchors.fallback) do
        if nodes[id] then
            if deaf[id] then
                late[#late + 1] = id
            else
                order[#order + 1] = id
            end
        end
    end
    for _, id in ipairs(late) do
        order[#order + 1] = id
    end
    if #order < 4 then
        return false
    end

    anchors, ours, pool, candidates = {}, {}, {}, order
    rotated, reorderDue, confirmed, lastValueAt, interval, outranked = false, false, false, nil, 0, nil
    for index, id in ipairs(order) do
        ours[id] = true
        if index <= ACTIVE_ANCHORS then
            anchors[index] = NewAnchor(id)
        else
            pool[#pool + 1] = id
        end
    end
    saved = Remember()
    ShowMarker(false)

    local now = GetTime()
    running, runningMap = true, mapId
    acquiring, acquireStart, acquiredAt, acquireFrom, settle = true, now, 0, 0, SETTLE
    fix, heading, unsure, pending, blockedUntil = nil, nil, 0, false, 0
    misses, rejects, lastSuccess = 0, 0, 0
    ForgetMotion(now)
    for index = #heights, 1, -1 do
        heights[index] = nil
    end
    current, previous = 1, nil
    Switch(1, now)
    driver:Show()
    return true
end

function Locator.Stop()
    if not running then
        return
    end

    running, runningMap = false, nil
    driver:Hide()
    fix = nil
    Restore(saved)
    saved = nil
    ShowMarker(true)
end

function Locator.Get()
    if not running or not fix or not confirmed then
        return
    end

    local now = GetTime()
    local x, y = Estimate(now)
    return x, y, fix.height, heading, now - fix.time, math.sqrt(velocityX * velocityX + velocityY * velocityY), fix.residual
end

end

__LoadPathLocator()
