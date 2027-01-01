local _, ns = ...
if type(ns) ~= "table" then return end

local M = {}
ns.RaidLockout = M

local ORDER = {
    barrow_deeps = { "Chillhowl", "Well of Sorrow", "Amethrax", "Khalith the Dreadspinner", "Elder Tangleclaw", "Ravus and Darlissa", "Del'lynar Songwood", "Sonya Darkhallow" },
    hyjal_summit = { "Bandalar", "Old Gloomlurker", "Time-Lost Battalion", "Sylvestris Dusksong", "Anara Chillwind", "Elder Minderel", "Tracker Stillwind", "Ancient of Decay", "Gharalis the Abyssal", "Kathris the Haunted", "Council of Thorns", "Nythus the Dreambound", "The Wild King" },
    onyxias_lair = { "Onyxia" },
}
local INST = { barrow_deeps = 3052, hyjal_summit = 2981, onyxias_lair = 249 }
local SLUG_BY_INST = { [3052] = "barrow_deeps", [2981] = "hyjal_summit", [249] = "onyxias_lair" }
local SIZE = { barrow_deeps = 10, hyjal_summit = 20, onyxias_lair = 40 }
local RAID_NAMES = {
    barrow_deeps = { "Barrow Deeps", "深穴", "地深獸穴", "獸深地穴" },
    hyjal_summit = { "Hyjal Summit", "海加尔峰", "海加爾山之巔" },
    onyxias_lair = { "Onyxia's Lair", "奥妮克希亚的巢穴", "奧妮克希亞的巢穴", "奧妮克希亞巢穴" },
}
local ALIAS = {
    barrow_deeps = {
        ["Torment of the Sayaad"] = "Ravus and Darlissa",
        ["萨亚德的折磨"] = "Ravus and Darlissa",
        ["薩亞德的折磨"] = "Ravus and Darlissa",
        ["薩亞德的苦痛"] = "Ravus and Darlissa",
    },
    hyjal_summit = {
        ["Sylvestris and Stormwraith"] = "Sylvestris Dusksong",
        ["Priestess of the Eclipse"] = "Anara Chillwind",
        ["The Restoration of Ala'ro"] = "Elder Minderel",
        ["席兒維絲翠與暴風怨靈"] = "Sylvestris Dusksong",
        ["月蝕女祭司"] = "Anara Chillwind",
        ["阿萊洛的恢復"] = "Elder Minderel",
    },
}

local function now()
    if type(time) == "function" then return time() end
    return 0
end

local function isSecret(v)
    if type(issecretvalue) ~= "function" then return false end
    local ok, s = pcall(issecretvalue, v)
    return (ok and s) and true or false
end

local function nkey(v)
    if type(v) ~= "string" or v == "" or isSecret(v) then return nil end
    v = ns.Dot(v):lower():gsub("[%s%p'’·]", "")
    if v == "" then return nil end
    return v
end

local function num(v)
    if v == nil or isSecret(v) then return nil end
    if type(v) == "number" then return v end
    if type(v) ~= "string" then return nil end
    local ok, n = pcall(tonumber, v)
    if ok then return n end
    return nil
end

local function bossRow(s)
    if type(s) ~= "table" then return false end
    local en = s[1]
    if type(en) ~= "string" or en == "" then return false end
    if en == "Trash mobs" or en == "Plans" or en == "Unattributed" then return false end
    local meta = type(s[3]) == "string" and s[3] or ""
    if meta:find("宝箱", 1, true) or meta:find("图纸", 1, true) or meta:find("任意敌人", 1, true) or meta:find("共享掉落", 1, true) then return false end
    return true
end

local cache = { src = nil, data = {} }

local function build()
    local loot = ns.DungeonLoot
    local data = {}
    if type(loot) == "table" then
        for slug, list in pairs(loot) do
            if type(list) == "table" then
                local row = { list = {}, map = {}, names = {}, total = 0 }
                for i = 1, #list do
                    local s = list[i]
                    if bossRow(s) then
                        local en = s[1]
                        local rec = { en = en, zh = type(s[2]) == "string" and s[2] or en }
                        row.list[#row.list + 1] = rec
                        local a = nkey(en)
                        if a then row.map[a] = en; row.names[a] = true end
                        local b = nkey(rec.zh)
                        if b then row.map[b] = en; row.names[b] = true end
                    end
                end
                row.total = #row.list
                local al = ALIAS[slug]
                if al then
                    for k, target in pairs(al) do
                        local kk = nkey(k)
                        local tk = nkey(target)
                        if kk and tk and row.names[tk] then row.map[kk] = target end
                    end
                end
                data[slug] = row
            end
        end
    end
    cache.src = loot
    cache.data = data
    return data
end

local function index()
    if cache.src ~= ns.DungeonLoot then return build() end
    return cache.data
end

function M.Rebuild()
    cache.src = nil
    return build()
end

local function weekSecs()
    if type(C_DateAndTime) == "table" and type(C_DateAndTime.GetSecondsUntilWeeklyReset) == "function" then
        local ok, v = pcall(C_DateAndTime.GetSecondsUntilWeeklyReset)
        if ok and type(v) == "number" and v > 0 then return v end
    end
    if type(GetSecondsUntilWeeklyReset) == "function" then
        local ok, v = pcall(GetSecondsUntilWeeklyReset)
        if ok and type(v) == "number" and v > 0 then return v end
    end
    return nil
end

function M.WeekResetAt()
    local secs = weekSecs()
    if secs then return now() + secs - 7 * 86400 end
    return now() - 7 * 86400
end

function M.IsRaid(slug)
    if type(slug) ~= "string" or slug == "" then return false end
    if ORDER[slug] or INST[slug] then return true end
    if type(ns.IsRaidMap) == "function" then
        local ok, v = pcall(ns.IsRaidMap, slug)
        if ok and v then return true end
    end
    return false
end

local function raidNameMap()
    local names = {}
    for slug, list in pairs(RAID_NAMES) do
        for i = 1, #list do
            local k = nkey(list[i])
            if k then names[k] = slug end
        end
    end
    local rd = ns.RaidModule and ns.RaidModule.DETAILS
    if type(rd) == "table" then
        for name, rec in pairs(rd) do
            if type(rec) == "table" and rec.id then
                local a = nkey(name)
                local b = nkey(rec.nameEn)
                if a then names[a] = rec.id end
                if b then names[b] = rec.id end
            end
        end
    end
    return names
end

local function matchName(map, raw)
    local k = nkey(raw)
    if not k then return nil end
    if map[k] then return map[k] end
    if #k < 4 then return nil end
    local hit
    for a, en in pairs(map) do
        if #a >= 4 and (a:find(k, 1, true) or k:find(a, 1, true)) then
            if hit and hit ~= en then return nil end
            hit = en
        end
    end
    return hit
end

local state = { api = false, bySlug = {}, at = 0 }
local lastAsk = 0
local listeners = {}

function M.AddListener(fn)
    if type(fn) == "function" then listeners[#listeners + 1] = fn end
end

local function notify()
    for i = 1, #listeners do
        pcall(listeners[i])
    end
end

function M.Request(force)
    if type(RequestRaidInfo) ~= "function" then return end
    local t = now()
    if not force and lastAsk > 0 and (t - lastAsk) < 10 then return end
    lastAsk = t
    pcall(RequestRaidInfo)
end

function M.Sync()
    local st = { api = false, bySlug = {}, at = now() }
    if type(GetNumSavedInstances) == "function" and type(GetSavedInstanceInfo) == "function" then
        local okN, count = pcall(GetNumSavedInstances)
        count = okN and num(count) or nil
        if count then
            st.api = true
            local idx = index()
            local nmap = raidNameMap()
            for i = 1, count do
                local pack = { pcall(GetSavedInstanceInfo, i) }
                if pack[1] then
                    local name = pack[2]
                    local reset = num(pack[4])
                    local size = num(pack[10])
                    local numEnc = num(pack[12])
                    local numKilled = num(pack[13])
                    local instID = num(pack[15])
                    local locked, isRaid = pack[6], pack[9]
                    local bad = isSecret(locked) or isSecret(isRaid)
                    if not bad then
                        local slug = instID and SLUG_BY_INST[instID] or nil
                        if not slug then
                            for j = 2, #pack do
                                local v = num(pack[j])
                                if v and SLUG_BY_INST[v] then
                                    slug = SLUG_BY_INST[v]
                                    break
                                end
                            end
                        end
                        if not slug then slug = nmap[nkey(name)] end
                        if slug and (isRaid == false or locked == false) then slug = nil end
                        if slug and reset and reset <= 0 then slug = nil end
                        if slug and SIZE[slug] and size and size ~= SIZE[slug] then slug = nil end
                        if slug then
                            local row = st.bySlug[slug]
                            if not row then
                                row = { k = {}, n = 0, e = 0, resetAt = nil }
                                st.bySlug[slug] = row
                            end
                            if reset and reset > 0 then
                                local resetAt = st.at + reset
                                if not row.resetAt or resetAt < row.resetAt then row.resetAt = resetAt end
                            end
                            if (numKilled or 0) > row.n then row.n = numKilled end
                            if (numEnc or 0) > row.e then row.e = numEnc end
                            local order = ORDER[slug]
                            local byPos = (order and numEnc == #order) or false
                            local rowIndex = idx[slug]
                            local emap = rowIndex and rowIndex.map or nil
                            if type(GetSavedInstanceEncounterInfo) == "function" and (numEnc or 0) > 0 then
                                for j = 1, numEnc do
                                    local ep = { pcall(GetSavedInstanceEncounterInfo, i, j) }
                                    if ep[1] then
                                        local killed = ep[4]
                                        if isSecret(killed) then killed = nil end
                                        local en = emap and matchName(emap, ep[2]) or nil
                                        if not en and byPos then en = order[j] end
                                        if killed and type(en) == "string" then row.k[en] = true end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    state = st
    notify()
    return st
end

local function fresh(slug)
    local e = state.bySlug and state.bySlug[slug]
    if not e then return nil end
    if e.resetAt and e.resetAt > 0 and now() >= e.resetAt then return nil end
    return e
end

function M.Killed(slug, en)
    if type(slug) ~= "string" or type(en) ~= "string" then return nil end
    if not state.api then return nil end
    local e = fresh(slug)
    if not e then return false end
    return e.k[en] == true
end

function M.Progress(slug)
    local row = index()[slug]
    local total = row and row.total or 0
    if total <= 0 then return 0, 0 end
    local e = fresh(slug)
    if not e then return 0, total end
    local n = 0
    for _ in pairs(e.k) do n = n + 1 end
    if e.n and e.n > n then n = math.min(e.n, total) end
    if n > total then n = total end
    return n, total
end

function M.Bosses(slug)
    local row = index()[slug]
    local out = {}
    if row then
        for i = 1, #row.list do out[i] = row.list[i].en end
    end
    return out
end

function M.Total(slug)
    local row = index()[slug]
    return row and row.total or 0
end

local function delayedRequest()
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(2, function() M.Request(true) end)
    else
        M.Request(true)
    end
end

local f = CreateFrame("Frame")
M.frame = f
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("UPDATE_INSTANCE_INFO")
pcall(f.RegisterEvent, f, "BOSS_KILL")
pcall(f.RegisterEvent, f, "ENCOUNTER_END")
f:SetScript("OnEvent", function(_, event, ...)
    if event == "UPDATE_INSTANCE_INFO" then
        M.Sync()
    elseif event == "BOSS_KILL" then
        delayedRequest()
    elseif event == "ENCOUNTER_END" then
        local _, _, _, _, success = ...
        if success ~= false and success ~= 0 then delayedRequest() end
    else
        M.Request(true)
        M.Sync()
    end
end)
