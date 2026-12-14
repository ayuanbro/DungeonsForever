local _, ns = ...

local data = ns.GroundData
local Ground = {}
ns.Ground = Ground

local byte, find, floor, ceil, abs, sqrt, min, max = string.byte, string.find, math.floor, math.ceil, math.abs,
    math.sqrt, math.min, math.max

local K = { STEP = 0.25, REACH = 4, CELLS = 30000, STRIDE = 2, PAD = 6, SAME = 0.5, LEVEL = 0.05, BAND = 3,
    EDGE = 0.75, MEET = 0.25 }

local worth = {}
do
    local value = 0
    for code = 35, 126 do
        if code ~= 92 then
            worth[code] = value
            value = value + 1
        end
    end
end

local held = 0
local corners = { { flags = {}, n = 0 }, { flags = {}, n = 0 }, { flags = {}, n = 0 }, { flags = {}, n = 0 } }
local shares = { 0, 0, 0, 0 }
local heights, insides, levels, sides = {}, {}, {}, {}
local line = {}

local function Index(text)
    local starts, at = {}, 1
    local length = #text
    while at <= length do
        starts[worth[byte(text, at)] * 91 + worth[byte(text, at + 1)]] = at + 2
        at = (find(text, "!", at, true) or length) + 1
    end
    return starts
end

local function Key(text)
    return string.lower(string.match(text, "^%s*(.-)%s*$"))
end

local function Open(map)
    local classes, widest = {}, 0
    for _, sheet in ipairs(map) do
        sheet.starts = Index(sheet.rows)
        local class
        for _, known in ipairs(classes) do
            if known.cell == sheet.cell then
                class = known
            end
        end
        if not class then
            class = { cell = sheet.cell, jump = sheet.cell / K.STEP, cache = {} }
            classes[#classes + 1] = class
        end
        class[#class + 1] = sheet
        widest = max(widest, sheet.cell)
    end
    local coarse = { { rows = map.blocks.low }, { rows = map.blocks.high }, cell = map.blocks.cell, cache = {} }
    coarse[1].starts, coarse[2].starts = Index(coarse[1].rows), Index(coarse[2].rows)
    local known = {}
    for index, name in ipairs(map.names) do
        name = name and Key(name)
        map.names[index] = name
        if name then
            known[name] = true
        end
    end
    map.classes, map.coarse, map.widest, map.known = classes, coarse, widest, known
    return classes
end

local function Forget()
    for _, map in pairs(data) do
        if map.classes then
            for _, class in ipairs(map.classes) do
                class.cache = {}
            end
            map.coarse.cache = {}
        end
    end
    held = 0
end

local function Rows(class, i)
    local rows = {}
    for index = 1, #class do
        local sheet = class[index]
        local at = sheet.starts[i]
        if at then
            local row = { sheet = sheet, hit = 1 }
            local text, n = sheet.rows, 0
            local code = byte(text, at)
            while code and code ~= 33 do
                local first, length = worth[code] * 91 + worth[byte(text, at + 1)], worth[byte(text, at + 2)]
                n = n + 1
                row[n] = { first = first, last = first + length - 1, at = at + 4 }
                at = at + 5 + length + 2 * worth[byte(text, at + 3)]
                code = byte(text, at)
            end
            row.n = n
            rows[#rows + 1] = row
        end
    end
    class.cache[i] = rows
    return rows
end

local function Cells(row, run)
    local text, at = row.sheet.rows, run.at
    local height = worth[byte(text, at)] * 91 + worth[byte(text, at + 1)]
    local cells = { height }
    at = at + 2
    for index = 2, run.last - run.first + 1 do
        local change = worth[byte(text, at)]
        if change == 90 then
            height = worth[byte(text, at + 1)] * 91 + worth[byte(text, at + 2)]
            at = at + 3
        else
            height = height + change - 45
            at = at + 1
        end
        cells[index] = height
    end
    run.cells = cells
    held = held + #cells
    return cells
end

local function Height(row, j)
    local run = row[row.hit]
    if j < run.first or j > run.last then
        run = nil
        for index = 1, row.n do
            local other = row[index]
            if j >= other.first and j <= other.last then
                run, row.hit = other, index
                break
            end
        end
        if not run then
            return
        end
    end
    return (run.cells or Cells(row, run))[j - run.first + 1]
end

local function Gather(rows, j, list)
    local count, flags = 0, list.flags
    for index = 1, #rows do
        local row = rows[index]
        local height = Height(row, j)
        if height then
            count = count + 1
            list[count], flags[count] = height, row.sheet.inside or false
        end
    end
    list.n = count
end

local function Around(map, class, x, y)
    local cell, cache = class.cell, class.cache
    local fi, fj = (map.x - x) / cell - 0.5, (map.y - y) / cell - 0.5
    local i, j = floor(fi), floor(fj)
    local a, b = fi - i, fj - j
    local north, south = cache[i] or Rows(class, i), cache[i + 1] or Rows(class, i + 1)
    Gather(north, j, corners[1])
    Gather(south, j, corners[2])
    Gather(north, j + 1, corners[3])
    Gather(south, j + 1, corners[4])
    shares[1], shares[2], shares[3], shares[4] = (1 - a) * (1 - b), a * (1 - b), (1 - a) * b, a * b
    return corners[1 + (a >= 0.5 and 1 or 0) + (b >= 0.5 and 2 or 0)]
end

local function Blend(height, jump)
    local total, weight = 0, 0
    for index = 1, 4 do
        local list, best, gap = corners[index], nil, jump
        for k = 1, list.n do
            local off = abs(list[k] - height)
            if off <= gap then
                best, gap = list[k], off
            end
        end
        if best then
            total, weight = total + best * shares[index], weight + shares[index]
        end
    end
    return total / weight
end

function Ground.Has(mapId)
    return data[mapId] ~= nil
end

function Ground.All(mapId, x, y, into, flags)
    local map = data[mapId]
    if not map then
        return 0
    end
    if held > K.CELLS then
        Forget()
    end
    local found = 0
    for _, class in ipairs(map.classes or Open(map)) do
        local list = Around(map, class, x, y)
        for k = 1, list.n do
            found = found + 1
            into[found], flags[found] = map.low + K.STEP * Blend(list[k], class.jump), list.flags[k]
        end
    end
    return found
end

function Ground.Kind(mapId, x, y, z, reach)
    local map = data[mapId]
    if not map then
        return
    end
    if held > K.CELLS then
        Forget()
    end
    local level, found = (z - map.low) / K.STEP, nil
    for _, class in ipairs(map.classes or Open(map)) do
        local cell, cache = class.cell, class.cache
        local wide = reach + K.EDGE * cell
        local first, last = floor((map.y - y - wide) / cell), floor((map.y - y + wide) / cell)
        for i = floor((map.x - x - wide) / cell), floor((map.x - x + wide) / cell) do
            local rows = cache[i] or Rows(class, i)
            local dx = map.x - (i + 0.5) * cell - x
            for index = 1, #rows do
                local row = rows[index]
                local sheet = row.sheet
                local inside = sheet.inside or false
                for j = first, last do
                    local height = Height(row, j)
                    if height then
                        local dy = map.y - (j + 0.5) * cell - y
                        local away = sqrt(dx * dx + dy * dy)
                        if away <= wide and abs(height - level) * K.STEP <= K.BAND + away then
                            if sheet.mixed or (found ~= nil and found ~= inside) then
                                return
                            end
                            found = inside
                        end
                    end
                end
            end
        end
    end
    return found
end

local function Label(sheet, i, j)
    local text = sheet.names
    if not text then
        return 0
    end
    local marks = sheet.marks
    if not marks then
        marks = {}
        sheet.marks = marks
        local at, length = 1, #text
        while at <= length do
            local first = worth[byte(text, at)] * 91 + worth[byte(text, at + 1)]
            for row = first, first + worth[byte(text, at + 2)] - 1 do
                marks[row] = at + 3
            end
            at = (find(text, "!", at, true) or length) + 1
        end
    end
    local at = marks[i]
    if not at then
        return 0
    end
    local name = worth[byte(text, at)]
    local code = byte(text, at + 1)
    while code and code ~= 33 and worth[code] * 91 + worth[byte(text, at + 2)] <= j do
        name = worth[byte(text, at + 3)]
        at = at + 3
        code = byte(text, at + 1)
    end
    return name
end

function Ground.Named(mapId, x, y, z, reach, text)
    local map = data[mapId]
    if not map then
        return
    end
    if held > K.CELLS then
        Forget()
    end
    local classes = map.classes or Open(map)
    local want = Key(text)
    if not map.known[want] then
        return
    end
    local level, names, other, bare = (z - map.low) / K.STEP, map.names, false, false
    for _, class in ipairs(classes) do
        local cell, cache = class.cell, class.cache
        local wide = reach + K.EDGE * cell
        local first, last = floor((map.y - y - wide) / cell), floor((map.y - y + wide) / cell)
        for i = floor((map.x - x - wide) / cell), floor((map.x - x + wide) / cell) do
            local rows = cache[i] or Rows(class, i)
            local dx = map.x - (i + 0.5) * cell - x
            for index = 1, #rows do
                local row = rows[index]
                for j = first, last do
                    local height = Height(row, j)
                    if height then
                        local dy = map.y - (j + 0.5) * cell - y
                        local away = sqrt(dx * dx + dy * dy)
                        if away <= wide and abs(height - level) * K.STEP <= K.BAND + away then
                            local name = names[Label(row.sheet, i, j)]
                            if name == want then
                                return true
                            end
                            if name then
                                other = true
                            else
                                bare = true
                            end
                        end
                    end
                end
            end
        end
    end
    if other and not bare then
        return false
    end
end

function Ground.Near(mapId, x, y, z)
    local best, inside
    for k = 1, Ground.All(mapId, x, y, heights, insides) do
        if not best or abs(heights[k] - z) < abs(best - z) then
            best, inside = heights[k], insides[k]
        end
    end
    return best, inside
end

function Ground.Along(mapId, x, y, z, toX, toY)
    local dx, dy = toX - x, toY - y
    local steps = max(1, ceil(sqrt(dx * dx + dy * dy) / K.STRIDE))
    for step = 1, steps do
        local height = Ground.Near(mapId, x + dx * step / steps, y + dy * step / steps, z)
        if not height or abs(height - z) > K.BAND then
            return
        end
        z = height
    end
    return z
end

local function Touches(map, x1, y1, x2, y2, lowest, highest)
    local coarse, edge = map.coarse, map.widest
    local size, cache = coarse.cell, coarse.cache
    lowest, highest = (lowest - map.low) / K.STEP, (highest - map.low) / K.STEP
    local first, last = floor((map.y - max(y1, y2) - edge) / size), floor((map.y - min(y1, y2) + edge) / size)
    for i = floor((map.x - max(x1, x2) - edge) / size), floor((map.x - min(x1, x2) + edge) / size) do
        local rows = cache[i] or Rows(coarse, i)
        if rows[1] then
            for j = first, last do
                local least = Height(rows[1], j)
                if least and least <= highest and Height(rows[2], j) >= lowest then
                    return true
                end
            end
        end
    end
    return false
end

local function Over(t, level)
    local height, inside = Ground.Near(line.map, line.x + t * line.dx, line.y + t * line.dy, level)
    if height and abs(height - level) <= K.REACH then
        return line.z + t * line.dz - height, inside
    end
end

local function Meets(t)
    local z = line.z + t * line.dz
    local height = Ground.Near(line.map, line.x + t * line.dx, line.y + t * line.dy, z)
    return height ~= nil and abs(z - height) <= K.MEET
end

local function Sweep(from, to, out, count)
    local mapId, x, y, z, dx, dy, dz = line.map, line.x, line.y, line.z, line.dx, line.dy, line.dz
    local steps = max(1, ceil((to - from) * line.flat / K.STRIDE))
    for step = 1, steps do
        local a, b = from + (to - from) * (step - 1) / steps, from + (to - from) * step / steps
        local middle = (a + b) / 2
        local lowest, highest = min(z + a * dz, z + b * dz) - K.PAD, max(z + a * dz, z + b * dz) + K.PAD
        local n = Ground.All(mapId, x + middle * dx, y + middle * dy, levels, sides)
        for k = 1, n do
            local level, inside = levels[k], sides[k]
            if level >= lowest and level <= highest then
                local t, slope
                local fa, fb = Over(a, level), Over(b, level)
                if fa and fb then
                    if fa * fb <= 0 and fa ~= fb then
                        slope = (fb - fa) / (b - a)
                        t = a - fa / slope
                        local f = Over(t, level)
                        if f then
                            t = t - f / slope
                        end
                    end
                else
                    local met = (level - z) / dz
                    local f = met >= a and met <= b and Over(met, level)
                    if f and abs(f) <= 1 then
                        t, slope = met - f / dz, dz
                    end
                end
                if t and Meets(t) then
                    local fresh = true
                    for index = 1, count do
                        if abs(out[index].t - t) < K.SAME then
                            fresh = false
                        end
                    end
                    if fresh then
                        count = count + 1
                        local hit = out[count] or {}
                        out[count] = hit
                        hit.t, hit.slope, hit.inside = t, slope, inside
                    end
                end
            end
        end
    end
    return count
end

function Ground.Cross(mapId, x, y, z, dx, dy, dz, from, to, out)
    local map = data[mapId]
    if not map or abs(dz) < K.LEVEL then
        return 0
    end
    local first, second = (map.low - z) / dz, (map.high - z) / dz
    from, to = max(from, min(first, second)), min(to, max(first, second))
    if from >= to then
        return 0
    end
    if not map.classes then
        Open(map)
    end

    line.map, line.x, line.y, line.z, line.dx, line.dy, line.dz = mapId, x, y, z, dx, dy, dz
    line.flat = sqrt(dx * dx + dy * dy)
    local count = 0
    local pieces = max(1, ceil((to - from) * line.flat / map.coarse.cell))
    for piece = 1, pieces do
        local a, b = from + (to - from) * (piece - 1) / pieces, from + (to - from) * piece / pieces
        if Touches(map, x + a * dx, y + a * dy, x + b * dx, y + b * dy, min(z + a * dz, z + b * dz) - K.PAD,
            max(z + a * dz, z + b * dz) + K.PAD) then
            count = Sweep(a, b, out, count)
        end
    end
    return count
end
