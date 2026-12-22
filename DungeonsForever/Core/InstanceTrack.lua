local _, ns = ...
if type(ns) ~= "table" then return end

local M = {}
ns.InstanceTrack = M

local HOUR = 3600
local DAY = 86400
local KEEP = 90000
local KEY = "instanceTrack"
local EMPTY_SEC = 10
local REUSE_SEC = 10

local HEROIC = { [174]=true, [2]=true, [5]=true, [6]=true, [11]=true, [15]=true, [39]=true, [149]=true, [237]=true }
local MYTHIC = { [8]=true, [16]=true, [23]=true, [40]=true }

local function now()
    if type(time) == "function" then
        local ok, v = pcall(time)
        if ok then return tonumber(v) or 0 end
    end
    return 0
end

local function dayKey(t)
    if type(date) ~= "function" then return "" end
    local ok, v = pcall(date, "%Y%m%d", t)
    if ok then return tostring(v) end
    return ""
end

local function eTime(e)
    if type(e) == "number" then return e end
    if type(e) == "table" then return tonumber(e.t) or 0 end
    return 0
end

local function eName(e)
    if type(e) == "table" then return e.name, e.diffLabel end
    return nil, nil
end

local function store()
    local db = ns.DB and ns.DB()
    if type(db) ~= "table" then return nil end
    if type(db.dungeon) ~= "table" then db.dungeon = {} end
    local s = db.dungeon[KEY]
    if type(s) ~= "table" then
        s = {}
        db.dungeon[KEY] = s
    end
    if type(s.enter) ~= "table" then s.enter = {} end
    return s
end

local function cfg()
    local z = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
    if type(z) ~= "table" then z = {} end
    local limit = tonumber(z.instHourLimit)
    if not limit or limit < 1 then
        limit = (ns.IsForever and 1) or 5
    end
    local firstFree = z.instFirstFree
    if firstFree == nil then firstFree = (ns.IsForever and true) or false end
    return math.floor(limit), (firstFree ~= false)
end

local function realSince(t0)
    local rt = ns.RealTrack
    if rt and type(rt.ClaimedSince) == "function" then
        local ok, v = pcall(rt.ClaimedSince, tonumber(t0) or 0)
        if ok and tonumber(v) then return tonumber(v) end
    end
    return 0
end

local function realQty()
    local rt = ns.RealTrack
    if rt and type(rt.CurQuantity) == "function" then
        local ok, v = pcall(rt.CurQuantity)
        if ok and tonumber(v) then return tonumber(v) end
    end
    return nil
end

local function realRun(cur)
    if type(cur) ~= "table" then return 0 end
    local q = realQty()
    if q and type(cur.baseReal) == "number" then
        local d = q - cur.baseReal
        if d < 0 then d = 0 end
        return d
    end
    return realSince(cur.enteredAt)
end

local function diffLabel(id)
    id = tonumber(id) or 0
    if MYTHIC[id] then return "M" end
    if HEROIC[id] then return "H" end
    return ""
end

local function instInfo()
    if type(GetInstanceInfo) ~= "function" then return nil end
    local ok, name, itype, diffID = pcall(GetInstanceInfo)
    if not ok then return nil end
    if type(name) ~= "string" or name == "" then return nil end
    if itype == "party" or itype == "raid" then
        return name, tonumber(diffID) or 0, itype
    end
    return nil
end

local function currentSlug()
    local b = ns.BossKill
    if b and type(b.slug) == "string" and b.slug ~= "" then return b.slug end
    if ns.ZoneOrb and ns.ZoneOrb.CurDungeonId then
        local ok, v = pcall(ns.ZoneOrb.CurDungeonId)
        if ok and type(v) == "string" and v ~= "" then return v end
    end
    return nil
end

local function bossNow(slug)
    local kills, total = 0, 0
    local db = ns.DB and ns.DB()
    local d = db and db.dungeon
    local bk = d and d.bossKill
    local row = bk and slug and bk[slug]
    if type(row) == "table" and type(row.k) == "table" then
        for _ in pairs(row.k) do kills = kills + 1 end
    end
    local mm = ns.MapModule
    if mm and type(mm.BossesFor) == "function" then
        local ok, list = pcall(mm.BossesFor, slug)
        if ok and type(list) == "table" then total = #list end
    end
    return kills, total
end

local function captureBoss(c)
    if type(c) ~= "table" then return end
    local slug = currentSlug()
    if not slug then return end
    local k, total = bossNow(slug)
    c.bossKills = k
    c.bossTotal = total
end

local function prune(s)
    local t = now()
    local list = s.enter
    local i = 1
    while i <= #list do
        local v = eTime(list[i])
        if v <= 0 or v < t - KEEP then
            table.remove(list, i)
        else
            i = i + 1
        end
    end
end

local function moneyDelta(cur)
    if type(cur) ~= "table" then return 0 end
    if type(GetMoney) ~= "function" then return 0 end
    local base = tonumber(cur.baseMoney)
    if not base or base <= 0 then return 0 end
    local ok, m = pcall(GetMoney)
    if not ok then return 0 end
    local d = (tonumber(m) or 0) - base
    if d < 0 then d = 0 end
    return d
end

local function fixBaseMoney(cur)
    if type(cur) ~= "table" then return end
    local base = tonumber(cur.baseMoney)
    if base and base > 0 then return end
    if type(GetMoney) ~= "function" then return end
    local ok, m = pcall(GetMoney)
    m = ok and tonumber(m) or 0
    if m > 0 then cur.baseMoney = m end
end

local function finalize(s)
    local c = s.cur
    if type(c) ~= "table" then return nil end
    local t = now()
    local secs = t - (tonumber(c.enteredAt) or t)
    if secs < 0 then secs = 0 end
    local money = moneyDelta(c)
    local real = realRun(c)
    local kills = math.max(tonumber(c.kills) or 0, tonumber(c.pkills) or 0)
    local xp = tonumber(c.xp) or 0
    if secs <= EMPTY_SEC and kills == 0 and xp == 0 and money <= 0 and (tonumber(real) or 0) <= 0 then
        local tts = tonumber(c.enteredAt) or 0
        local list = type(s.enter) == "table" and s.enter or {}
        for i = #list, 1, -1 do
            if eTime(list[i]) == tts then
                table.remove(list, i)
                break
            end
        end
        if type(s.pending) == "table" and (tonumber(s.pending.at) or -1) == tts then
            s.pending = nil
            M.pending = nil
        end
        s.cur = nil
        s.last = nil
        return nil
    end
    s.last = {
        name = c.name,
        slug = c.slug,
        diffLabel = c.diffLabel,
        seconds = secs,
        kills = kills,
        xp = xp,
        money = money,
        real = real,
        bossKills = tonumber(c.bossKills) or 0,
        bossTotal = tonumber(c.bossTotal) or 0,
        enteredAt = c.enteredAt,
        endedAt = t,
    }
    s.log = s.log or {}
    table.insert(s.log, 1, {
        name = s.last.name,
        slug = s.last.slug,
        diffLabel = s.last.diffLabel,
        seconds = s.last.seconds,
        kills = s.last.kills,
        xp = s.last.xp,
        money = s.last.money,
        real = s.last.real,
        bossKills = s.last.bossKills,
        bossTotal = s.last.bossTotal,
        enteredAt = s.last.enteredAt,
        endedAt = s.last.endedAt,
    })
    local cap = 100
    local zc = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
    if zc and tonumber(zc.instLogCap) then cap = tonumber(zc.instLogCap) end
    if cap < 10 then cap = 10 end
    while #s.log > cap do table.remove(s.log) end
    local prev = {
        name = c.name,
        slug = c.slug,
        diffID = c.diffID,
        diffLabel = c.diffLabel,
        itype = c.itype,
        enteredAt = c.enteredAt,
        baseLevel = c.baseLevel,
        baseMoney = c.baseMoney,
        baseReal = c.baseReal,
        lastXP = c.lastXP,
        kills = tonumber(c.kills) or 0,
        pkills = tonumber(c.pkills) or 0,
        xp = xp,
        bossKills = tonumber(c.bossKills) or 0,
        bossTotal = tonumber(c.bossTotal) or 0,
        sig = c.sig,
        endedAt = t,
    }
    s.cur = nil
    return prev
end

local function sanitize(s)
    if type(s) ~= "table" then return end
    if type(s.log) ~= "table" then s.log = {} end
    local log = s.log
    if type(log) == "table" then
        for i = #log, 1, -1 do
            local e = log[i]
            if type(e) == "table" then
                local secs = tonumber(e.seconds) or 0
                local kills = tonumber(e.kills) or 0
                local xp = tonumber(e.xp) or 0
                local money = tonumber(e.money) or 0
                local real = tonumber(e.real) or 0
                if secs <= EMPTY_SEC and kills == 0 and xp == 0 and money <= 0 and real <= 0 then
                    table.remove(log, i)
                end
            end
        end
    end
    local enter = s.enter
    if type(enter) == "table" then
        local lastT = {}
        local dup = {}
        for i = 1, #enter do
            local e = enter[i]
            if type(e) == "table" and type(e.name) == "string" then
                local et = eTime(e)
                local pt = lastT[e.name]
                if pt and et > pt and (et - pt) <= 3 then
                    dup[i] = true
                else
                    lastT[e.name] = et
                end
            end
        end
        for i = #enter, 1, -1 do
            if dup[i] then table.remove(enter, i) end
        end
    end
end

local function startRun(name, diffID, itype)
    local s = store()
    if not s then return nil, false end
    local t = now()
    local prevc = s.cur
    if type(prevc) == "table" and prevc.name == name then
        local age = t - (tonumber(prevc.enteredAt) or t)
        local prog = (tonumber(prevc.kills) or 0) + (tonumber(prevc.pkills) or 0) + (tonumber(prevc.xp) or 0)
        if age >= 0 and age <= REUSE_SEC and prog == 0 then
            prevc.diffID = diffID
            prevc.diffLabel = diffLabel(diffID)
            prevc.itype = itype
            prevc.sig = name .. "#" .. tostring(diffID)
            s.__prevFinal = nil
            return prevc, false
        end
    end
    local prev = nil
    if type(prevc) == "table" then prev = finalize(s) end
    local lvl = (type(UnitLevel) == "function") and (UnitLevel("player") or 0) or 0
    local xp = (type(UnitXP) == "function") and (UnitXP("player") or 0) or 0
    local money = (type(GetMoney) == "function") and (GetMoney() or 0) or 0
    s.cur = {
        name = name,
        slug = currentSlug(),
        diffID = diffID,
        diffLabel = diffLabel(diffID),
        itype = itype,
        enteredAt = t,
        baseLevel = lvl,
        baseMoney = money,
        baseReal = realQty() or 0,
        lastXP = xp,
        kills = 0,
        pkills = 0,
        xp = 0,
        bossKills = 0,
        bossTotal = 0,
        sig = name .. "#" .. tostring(diffID),
    }
    s.enter[#s.enter + 1] = { t = t, name = name, diffLabel = diffLabel(diffID) }
    prune(s)
    s.__prevFinal = prev
    return s.cur, true, prev
end

local function lockInfo(s, t, limit, firstFree)
    local list = s.enter or {}
    local today = dayKey(t)
    local freeT
    for i = 1, #list do
        local et = eTime(list[i])
        if dayKey(et) == today then
            freeT = et
            break
        end
    end
    local cnt, oldest = 0, nil
    for i = 1, #list do
        local et = eTime(list[i])
        if et > t - HOUR then
            if not (firstFree and et == freeT) then
                cnt = cnt + 1
                if not oldest or et < oldest then oldest = et end
            end
        end
    end
    local count24 = 0
    for i = 1, #list do
        if eTime(list[i]) > t - DAY then count24 = count24 + 1 end
    end
    local nextAvail = 0
    if cnt >= limit and oldest then
        nextAvail = oldest + HOUR - t
        if nextAvail < 0 then nextAvail = 0 end
    end
    return { count = cnt, nextAvail = nextAvail, day24 = count24, freeUsed = (freeT ~= nil) }
end

local function notifyNew(s, prev)
    if type(s.cur) ~= "table" then return end
    if type(s.pending) == "table" and s.pending.sig == s.cur.sig and s.pending.at == s.cur.enteredAt then return end
    if s.declinedSig and s.declinedSig == s.cur.sig and (now() - (tonumber(s.declinedAt) or 0)) < 21600 then return end
    local t = now()
    local hourIndex = 0
    for i = 1, #(s.enter or {}) do
        if eTime(s.enter[i]) > t - HOUR then hourIndex = hourIndex + 1 end
    end
    s.pending = {
        name = s.cur.name,
        slug = s.cur.slug,
        diffLabel = s.cur.diffLabel,
        hourIndex = hourIndex,
        at = s.cur.enteredAt or t,
        sig = s.cur.sig,
        prev = prev or s.__prevFinal or nil,
    }
    M.pending = s.pending
    if type(M.OnNew) == "function" then
        pcall(M.OnNew, s.pending)
    end
end

local function detect()
    local name, diffID, itype = instInfo()
    local s = store()
    if not s then return end
    if not name then
        local okin, inside = pcall(IsInInstance)
        if okin and inside then return end
        s.declinedSig = nil
        if type(s.cur) == "table" then
            captureBoss(s.cur)
            finalize(s)
        end
        return
    end
    local sig = name .. "#" .. tostring(diffID)
    if type(s.cur) == "table" and s.cur.sig == sig and (now() - (tonumber(s.cur.enteredAt) or 0) < 21600) then
        return
    end
    local _, fresh, prev = startRun(name, diffID, itype)
    if fresh then notifyNew(s, prev) end
end

function M.Ensure()
    local name, diffID = instInfo()
    if not name then return end
    local s = store()
    if not s then return end
    local sig = name .. "#" .. tostring(diffID)
    if type(s.cur) == "table" and s.cur.sig == sig and (now() - (tonumber(s.cur.enteredAt) or 0) < 21600) then return end
    local n = #(s.enter or {})
    local _, fresh, prev = startRun(name, diffID, "party")
    while #(s.enter or {}) > n do table.remove(s.enter) end
    s.pending = nil
    M.pending = nil
    if fresh then notifyNew(s, prev) end
end

local function onXP()
    local s = store()
    local c = s and s.cur
    if type(c) ~= "table" then return end
    if type(UnitXP) ~= "function" then return end
    local ok, p = pcall(UnitXP, "player")
    if not ok then return end
    p = tonumber(p) or 0
    local lv = (type(UnitLevel) == "function") and (UnitLevel("player") or c.baseLevel) or c.baseLevel
    if lv == c.baseLevel then
        local last = tonumber(c.lastXP) or p
        if p >= last then
            c.xp = (tonumber(c.xp) or 0) + (p - last)
        end
        c.lastXP = p
    else
        c.baseLevel = lv
        c.lastXP = p
    end
end

local function onUnitDied()
    local s = store()
    local c = s and s.cur
    if type(c) ~= "table" then return end
    c.kills = (tonumber(c.kills) or 0) + 1
end

local function onPartyKill()
    local s = store()
    local c = s and s.cur
    if type(c) ~= "table" then return end
    c.pkills = (tonumber(c.pkills) or 0) + 1
end

function M.Log()
    local s = store()
    if not s or type(s.log) ~= "table" then return {} end
    return s.log
end

function M.ClearLog()
    local s = store()
    if s then s.log = {} end
end

function M.TrimCap()
    local s = store()
    if not s or type(s.log) ~= "table" then return end
    local cap = 100
    local zc = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
    if zc and tonumber(zc.instLogCap) then cap = tonumber(zc.instLogCap) end
    if cap < 10 then cap = 10 end
    while #s.log > cap do table.remove(s.log) end
end

function M.RemoveEntry(ts)
    local s = store()
    if not s then return end
    ts = tonumber(ts)
    local list = s.enter or {}
    for i = #list, 1, -1 do
        if eTime(list[i]) == ts then
            table.remove(list, i)
            break
        end
    end
    if type(s.cur) == "table" and (tonumber(s.cur.enteredAt) or -1) == ts then s.cur = nil end
    if type(s.pending) == "table" and (tonumber(s.pending.at) or -1) == ts then
        s.pending = nil
        M.pending = nil
    end
end

function M.RemoveLog(endedAt)
    local s = store()
    if not s or type(s.log) ~= "table" then return end
    endedAt = tonumber(endedAt)
    for i = #s.log, 1, -1 do
        if tonumber(s.log[i] and s.log[i].endedAt) == endedAt then
            table.remove(s.log, i)
            break
        end
    end
end

function M.Current()
    local s = store()
    local cur = s and s.cur
    if type(cur) ~= "table" then return nil end
    local name, diffID = instInfo()
    if not (name and (name .. "#" .. tostring(diffID)) == cur.sig) then return nil end
    fixBaseMoney(cur)
    local money = moneyDelta(cur)
    local real = realRun(cur)
    return {
        name = cur.name,
        slug = cur.slug,
        diffLabel = cur.diffLabel,
        seconds = now() - (tonumber(cur.enteredAt) or now()),
        kills = math.max(tonumber(cur.kills) or 0, tonumber(cur.pkills) or 0),
        xp = tonumber(cur.xp) or 0,
        money = money,
        real = real,
        bossKills = tonumber(cur.bossKills) or 0,
        bossTotal = tonumber(cur.bossTotal) or 0,
        active = true,
    }
end

function M.Lockout()
    local s = store()
    if not s then return nil end
    local limit, firstFree = cfg()
    local t = now()
    local lo = lockInfo(s, t, limit, firstFree)
    local list = s.enter or {}
    local rows = {}
    local hourAll = 0
    for i = #list, 1, -1 do
        local et = eTime(list[i])
        if et > t - HOUR then
            hourAll = hourAll + 1
            local nm, dl = eName(list[i])
            rows[#rows + 1] = { name = nm or "?", diffLabel = dl or "", remain = et + HOUR - t, t = et }
        end
    end
    return { hourAll = hourAll, day24 = lo.day24, nextAvail = lo.nextAvail, freeUsed = lo.freeUsed, limit = limit, entries = rows }
end

function M.Withdraw()
    local s = store()
    if not s then return end
    local p = s.pending
    local n = #(s.enter or {})
    local prev = (type(p) == "table") and p.prev or nil
    local curSig = (type(s.cur) == "table") and s.cur.sig or nil
    if type(p) == "table" and type(s.cur) == "table" and s.cur.sig == p.sig then
        if n > 0 and ((not p.at) or eTime(s.enter[n]) == p.at) then
            table.remove(s.enter, n)
        end
        s.cur = nil
    elseif type(s.cur) == "table" then
        if n > 0 then table.remove(s.enter, n) end
        s.cur = nil
    end
    if type(prev) ~= "table" and type(s.log) == "table" and #s.log > 0 then
        local e = s.log[1]
        local name = instInfo()
        if type(e) == "table" and type(e.name) == "string" and e.enteredAt ~= nil and name == e.name then
            prev = e
        end
    end
    if type(prev) == "table" and type(prev.name) == "string" then
        local hit = nil
        if type(s.log) == "table" then
            for i = #s.log, 1, -1 do
                local e = s.log[i]
                if type(e) == "table" and e.enteredAt ~= nil and e.enteredAt == prev.enteredAt and e.name == prev.name then
                    hit = i
                    break
                end
            end
            if not hit and prev.endedAt ~= nil then
                for i = #s.log, 1, -1 do
                    local e = s.log[i]
                    if type(e) == "table" and e.name == prev.name and e.endedAt == prev.endedAt then
                        hit = i
                        break
                    end
                end
            end
            if hit then table.remove(s.log, hit) end
        end
        local name, diffID = instInfo()
        local sig = prev.sig or (name and (name .. "#" .. tostring(diffID)) or nil)
        local lvl = (type(UnitLevel) == "function") and (UnitLevel("player") or 0) or 0
        local xp = (type(UnitXP) == "function") and (UnitXP("player") or 0) or 0
        local money = (type(GetMoney) == "function") and (GetMoney() or 0) or 0
        s.cur = {
            name = prev.name,
            slug = prev.slug,
            diffID = prev.diffID or (diffID or 0),
            diffLabel = prev.diffLabel,
            itype = prev.itype,
            enteredAt = prev.enteredAt,
            baseLevel = prev.baseLevel or lvl,
            baseMoney = prev.baseMoney or money,
            baseReal = prev.baseReal or (realQty() or 0),
            lastXP = prev.lastXP or xp,
            kills = prev.kills or 0,
            pkills = prev.pkills or 0,
            xp = prev.xp or 0,
            bossKills = prev.bossKills or 0,
            bossTotal = prev.bossTotal or 0,
            sig = sig,
        }
    end
    s.__prevFinal = nil
    local nm, df = instInfo()
    local hereSig = nm and (nm .. "#" .. tostring(df)) or nil
    if hereSig then
        s.declinedSig = hereSig
        s.declinedAt = now()
    end
    s.pending = nil
    M.pending = nil
end

function M.Snapshot()
    local s = store()
    if not s then return nil end
    if (not M.pending) and type(s.pending) == "table" then M.pending = s.pending end
    local limit, firstFree = cfg()
    local t = now()
    local src
    local cur = s.cur
    local active = false
    if type(cur) == "table" and cur.sig then
        local name, diffID = instInfo()
        if name and (name .. "#" .. tostring(diffID)) == cur.sig then active = true end
    end
    if active then
        captureBoss(cur)
        fixBaseMoney(cur)
        local money = moneyDelta(cur)
        local real = realRun(cur)
        src = {
            active = true,
            name = cur.name,
            slug = cur.slug,
            diffLabel = cur.diffLabel,
            seconds = t - (tonumber(cur.enteredAt) or t),
            kills = math.max(tonumber(cur.kills) or 0, tonumber(cur.pkills) or 0),
            xp = tonumber(cur.xp) or 0,
            money = money,
            real = real,
            bossKills = tonumber(cur.bossKills) or 0,
            bossTotal = tonumber(cur.bossTotal) or 0,
        }
        local mx = (type(UnitXPMax) == "function") and (UnitXPMax("player") or 0) or 0
        local lv = (type(UnitLevel) == "function") and (UnitLevel("player") or 0) or 0
        if mx > 0 and lv == (tonumber(cur.baseLevel) or lv) and src.xp > 0 then
            src.xpPct = src.xp / mx * 100
        end
    elseif type(s.last) == "table" then
        src = {
            active = false,
            name = s.last.name,
            slug = s.last.slug,
            diffLabel = s.last.diffLabel,
            seconds = tonumber(s.last.seconds) or 0,
            kills = tonumber(s.last.kills) or 0,
            xp = tonumber(s.last.xp) or 0,
            money = tonumber(s.last.money) or 0,
            real = tonumber(s.last.real) or 0,
            bossKills = tonumber(s.last.bossKills) or 0,
            bossTotal = tonumber(s.last.bossTotal) or 0,
        }
    else
        return { has = false, canWithdraw = (s.pending ~= nil) }
    end
    local lo = lockInfo(s, t, limit, firstFree)
    src.has = true
    src.hourCount = lo.count
    src.hourLimit = limit
    src.freeUsed = lo.freeUsed
    src.firstFree = firstFree
    src.nextAvail = lo.nextAvail
    src.day24 = lo.day24
    src.canEnter = (lo.nextAvail <= 0)
    src.canWithdraw = (s.pending ~= nil)
    return src
end

local frame
function M.Init()
    if frame then return end
    local s0 = store()
    if s0 then sanitize(s0) end
    frame = CreateFrame("Frame")
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    frame:RegisterEvent("PLAYER_XP_UPDATE")
    frame:RegisterEvent("UNIT_DIED")
    frame:RegisterEvent("PARTY_KILL")
    frame:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_XP_UPDATE" then
            onXP()
        elseif event == "UNIT_DIED" then
            onUnitDied()
        elseif event == "PARTY_KILL" then
            onPartyKill()
        else
            detect()
        end
    end)
    detect()
end
