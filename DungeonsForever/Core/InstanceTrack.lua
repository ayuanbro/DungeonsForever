local _, ns = ...
if type(ns) ~= "table" then return end

local M = {}
ns.InstanceTrack = M

local HOUR = 3600
local DAY = 86400
local KEEP = 90000
local KEY = "instanceTrack"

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
    local mm = ns.MapUI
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
        local v = list[i]
        if type(v) ~= "number" or v < t - KEEP then
            table.remove(list, i)
        else
            i = i + 1
        end
    end
end

local function finalize(s)
    local c = s.cur
    if type(c) ~= "table" then return end
    local t = now()
    local secs = t - (tonumber(c.enteredAt) or t)
    if secs < 0 then secs = 0 end
    local money = 0
    if type(GetMoney) == "function" then
        local ok, m = pcall(GetMoney)
        if ok then money = (tonumber(m) or 0) - (tonumber(c.baseMoney) or 0) end
    end
    if money < 0 then money = 0 end
    s.last = {
        name = c.name,
        diffLabel = c.diffLabel,
        seconds = secs,
        kills = math.max(tonumber(c.kills) or 0, tonumber(c.pkills) or 0),
        xp = tonumber(c.xp) or 0,
        money = money,
        bossKills = tonumber(c.bossKills) or 0,
        bossTotal = tonumber(c.bossTotal) or 0,
        enteredAt = c.enteredAt,
        endedAt = t,
    }
    s.cur = nil
end

local function startRun(name, diffID, itype)
    local s = store()
    if not s then return nil end
    if type(s.cur) == "table" then finalize(s) end
    local t = now()
    local lvl = (type(UnitLevel) == "function") and (UnitLevel("player") or 0) or 0
    local xp = (type(UnitXP) == "function") and (UnitXP("player") or 0) or 0
    local money = (type(GetMoney) == "function") and (GetMoney() or 0) or 0
    s.cur = {
        name = name,
        diffID = diffID,
        diffLabel = diffLabel(diffID),
        itype = itype,
        enteredAt = t,
        baseLevel = lvl,
        baseMoney = money,
        lastXP = xp,
        kills = 0,
        pkills = 0,
        xp = 0,
        bossKills = 0,
        bossTotal = 0,
        sig = name .. "#" .. tostring(diffID),
    }
    s.enter[#s.enter + 1] = t
    prune(s)
    return s.cur
end

local function lockInfo(s, t, limit, firstFree)
    local list = s.enter or {}
    local today = dayKey(t)
    local freeT
    for i = 1, #list do
        if dayKey(list[i]) == today then
            freeT = list[i]
            break
        end
    end
    local cnt, oldest = 0, nil
    for i = 1, #list do
        local e = list[i]
        if e > t - HOUR then
            if not (firstFree and e == freeT) then
                cnt = cnt + 1
                if not oldest or e < oldest then oldest = e end
            end
        end
    end
    local count24 = 0
    for i = 1, #list do
        if list[i] > t - DAY then count24 = count24 + 1 end
    end
    local nextAvail = 0
    if cnt >= limit and oldest then
        nextAvail = oldest + HOUR - t
        if nextAvail < 0 then nextAvail = 0 end
    end
    return { count = cnt, nextAvail = nextAvail, day24 = count24, freeUsed = (freeT ~= nil) }
end

local function notifyNew(s)
    if type(s.cur) ~= "table" then return end
    local t = now()
    local hourIndex = 0
    for i = 1, #(s.enter or {}) do
        if s.enter[i] > t - HOUR then hourIndex = hourIndex + 1 end
    end
    s.pending = {
        name = s.cur.name,
        diffLabel = s.cur.diffLabel,
        hourIndex = hourIndex,
        at = t,
        sig = s.cur.sig,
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
    startRun(name, diffID, itype)
    notifyNew(s)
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

function M.Withdraw()
    local s = store()
    if not s then return end
    local p = s.pending
    local n = #(s.enter or {})
    if type(p) == "table" and type(s.cur) == "table" and s.cur.sig == p.sig then
        if n > 0 and ((not p.at) or s.enter[n] == p.at) then
            table.remove(s.enter, n)
        end
        s.cur = nil
    elseif type(s.cur) == "table" then
        if n > 0 then table.remove(s.enter, n) end
        s.cur = nil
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
        local money = 0
        if type(GetMoney) == "function" then
            local ok, m = pcall(GetMoney)
            if ok then money = (tonumber(m) or 0) - (tonumber(cur.baseMoney) or 0) end
        end
        if money < 0 then money = 0 end
        src = {
            active = true,
            name = cur.name,
            diffLabel = cur.diffLabel,
            seconds = t - (tonumber(cur.enteredAt) or t),
            kills = math.max(tonumber(cur.kills) or 0, tonumber(cur.pkills) or 0),
            xp = tonumber(cur.xp) or 0,
            money = money,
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
            diffLabel = s.last.diffLabel,
            seconds = tonumber(s.last.seconds) or 0,
            kills = tonumber(s.last.kills) or 0,
            xp = tonumber(s.last.xp) or 0,
            money = tonumber(s.last.money) or 0,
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
