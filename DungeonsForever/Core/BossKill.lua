local _, ns = ...
if type(ns) ~= "table" then return end

local M = {}
ns.BossKill = M

local KEY = "bossKill"
local RUN_GAP = 1800
local KEEP = 86400
local REPEAT_WINDOW = 10
local LOGN = 60

local function now()
    if type(time) == "function" then return time() end
    return 0
end

local function dailyResetAt()
    local secs
    if C_DateAndTime and type(C_DateAndTime.GetSecondsUntilDailyReset) == "function" then
        local ok, v = pcall(C_DateAndTime.GetSecondsUntilDailyReset)
        if ok then secs = v end
    end
    if (not secs or secs <= 0) and type(GetQuestResetTime) == "function" then
        local ok, v = pcall(GetQuestResetTime)
        if ok then secs = v end
    end
    if not secs or secs <= 0 then secs = KEEP end
    return now() + secs - KEEP
end

local function isSecret(v)
    if type(issecretvalue) ~= "function" then return false end
    local ok, s = pcall(issecretvalue, v)
    return (ok and s) and true or false
end

local function plain(v)
    if type(v) ~= "string" then return nil end
    if isSecret(v) then return nil end
    return v
end

local function safeStr(v)
    if v == nil then return "nil" end
    local t = type(v)
    if t == "boolean" or t == "number" then return tostring(v) end
    if t ~= "string" then return "<" .. t .. ">" end
    if isSecret(v) then return "<secret>" end
    local ok, s = pcall(string.format, "%s", v)
    if not ok or type(s) ~= "string" then return "<unreadable>" end
    return s
end

local function store()
    local db = DungeonsForeverDB
    if type(db) ~= "table" then return nil end
    if type(db.dungeon) ~= "table" then db.dungeon = {} end
    local s = db.dungeon[KEY]
    if type(s) ~= "table" then
        s = {}
        db.dungeon[KEY] = s
    end
    return s
end

local function nkey(v)
    if type(v) ~= "string" then return nil end
    v = v:gsub("[%s'%-%.,:]", "")
    if v == "" then return nil end
    return v:lower()
end

local index

local function build()
    local t = {}
    local loot = ns.DungeonLoot
    if type(loot) == "table" then
        for slug, list in pairs(loot) do
            if type(list) == "table" then
                local names, all, bosses, seen = {}, {}, {}, {}
                for i = 1, #list do
                    local s = list[i]
                    if type(s) == "table" and not s.kind then
                        local key = ns.LootKey(s)
                        local a = nkey(s.en)
                        if a then
                            names[a] = key
                            all[#all + 1] = { a, key }
                        end
                        for _, nm in ipairs({ s.zh, ns.LootBossName(s) }) do
                            local b = nkey(nm)
                            if b and not names[b] then
                                names[b] = key
                                all[#all + 1] = { b, key }
                            end
                        end
                        if not seen[key] then
                            seen[key] = true
                            bosses[#bosses + 1] = { key = key, rare = s.rare == true }
                        end
                    end
                end
                t[slug] = { names = names, all = all, bosses = bosses }
            end
        end
    end
    index = t
    return t
end

function M.Rebuild()
    index = nil
    return build()
end

local function insideSlug()
    local dg = ns.DungeonDG or (ns.ProfHost and ns.ProfHost.DG)
    if type(dg) ~= "table" or type(dg.HereSlug) ~= "function" then return nil end
    local ok, v = pcall(dg.HereSlug)
    if ok and type(v) == "string" and v ~= "" then return v end
    return nil
end

local function inCombat()
    return type(InCombatLockdown) == "function" and InCombatLockdown() and true or false
end

local function fire(full)
    local mm = ns.MapModule
    if mm and mm.SyncPins then pcall(mm.SyncPins) end
    local mw = ns.MapWindowModule
    if mw then
        if mw.Sync then pcall(mw.Sync) end
        if mw.MiniPinsSync then
            pcall(mw.MiniPinsSync)
        elseif mw.MiniSync then
            pcall(mw.MiniSync, true)
        end
    end
    if full then
        local wm = ns.MapWorldModule
        if wm and wm.Sync then pcall(wm.Sync) end
    end
end

local function refresh()
    fire(not inCombat())
    if inCombat() then
        M.dirty = true
    else
        M.dirty = nil
    end
end

local function killedAt(slug, key)
    if not (slug and key) then return nil end
    local db = DungeonsForeverDB
    local d = type(db) == "table" and db.dungeon
    local s = type(d) == "table" and d[KEY]
    if type(s) ~= "table" then return nil end
    local row = s[slug]
    if type(row) ~= "table" or type(row.k) ~= "table" then return nil end
    local v = row.k[key]
    if v == nil or v == false then return nil end
    if type(v) == "number" then
        if v < dailyResetAt() then return nil end
        return v
    end
    return 0
end

function M.Killed(slug, key)
    return killedAt(slug, key) ~= nil
end

local function mark(slug, key)
    local s = store()
    if not s then return false end
    local row = s[slug]
    if type(row) ~= "table" or type(row.k) ~= "table" then
        row = { t = now(), k = {} }
        s[slug] = row
    end
    if row.k[key] ~= nil then return false end
    row.k[key] = now()
    row.t = now()
    return true
end

local function nameOf(slug, name)
    local ix = index or build()
    local row = ix[slug]
    if not row then return nil end
    local k = nkey(name)
    if not k then return nil end
    local key = row.names[k]
    if key then return key end
    if #k < 3 then return nil end
    local all = row.all
    for i = 1, #all do
        local a = all[i][1]
        if #a >= 3 and (a:find(k, 1, true) or k:find(a, 1, true)) then return all[i][2] end
    end
    return nil
end

function M.Name(slug, name)
    if not slug then return nil end
    return nameOf(slug, plain(name))
end

local function slugByName(name)
    local k = nkey(name)
    if not k then return nil end
    local ix = index or build()
    local hitSlug, hitKey
    for slug, row in pairs(ix) do
        local key = row.names[k]
        if key then return slug, key end
    end
    if #k < 3 then return nil end
    for slug, row in pairs(ix) do
        local all = row.all
        for i = 1, #all do
            local a = all[i][1]
            if #a >= 3 and (a:find(k, 1, true) or k:find(a, 1, true)) then
                if hitSlug and hitSlug ~= slug then return nil end
                hitSlug, hitKey = slug, all[i][2]
            end
        end
    end
    return hitSlug, hitKey
end

function M.SlugOf(name)
    return slugByName(plain(name))
end

local function fullClear(slug)
    local ix = index or build()
    local row = ix[slug]
    if not (row and row.bosses) then return false end
    local db = DungeonsForeverDB
    local d = type(db) == "table" and db.dungeon
    local s = type(d) == "table" and d[KEY]
    local e = type(s) == "table" and s[slug]
    local k = type(e) == "table" and e.k
    if type(k) ~= "table" then return false end
    local need = 0
    for i = 1, #row.bosses do
        local b = row.bosses[i]
        if not b.rare then
            need = need + 1
            if k[b.key] == nil then return false end
        end
    end
    return need > 0
end

function M.FullClear(slug)
    return fullClear(slug)
end

local function hit(name, id)
    local slug, key = ns.LootByEncounter(id)
    if key and not M.slug then M.slug = slug end
    name = plain(name)
    if not (key or name) then return nil end
    if not key then
        slug = M.slug
        if slug then key = nameOf(slug, name) end
    end
    if not key then
        local s2, k2 = slugByName(name)
        if s2 then
            slug, key = s2, k2
            if not M.slug then M.slug = s2 end
        end
    end
    if not (slug and key) then return nil end
    local at = killedAt(slug, key)
    if at and (now() - at) >= REPEAT_WINDOW then
        local s = store()
        if s then s[slug] = nil end
    end
    if mark(slug, key) then
        refresh()
        if not M.quiet then
            print("|cff46bf72DungeonsForever|r bossKill: " .. ns.BossName(slug, key))
        end
    end
    return key
end

function M.Hit(name, id)
    return hit(name, id)
end

local function started(name, id)
    local slug, key = ns.LootByEncounter(id)
    name = plain(name)
    if not (key or name) then return end
    if not key then
        slug = M.slug
        key = slug and nameOf(slug, name) or nil
    end
    if not key then
        local s2, k2 = slugByName(name)
        if s2 then
            slug, key = s2, k2
        end
    end
    if not (slug and key) then return end
    local at = killedAt(slug, key)
    if not at or (now() - at) < REPEAT_WINDOW then return end
    local s = store()
    if s and s[slug] then
        s[slug] = nil
        refresh()
    end
end

function M.Clear(slug)
    local s = store()
    if not s then return end
    if slug then
        s[slug] = nil
    else
        for k in pairs(s) do s[k] = nil end
    end
    refresh()
end

local function clearByText(txt)
    if type(txt) ~= "string" or #txt < 2 then return end
    local zone = txt:gsub("%s*[Hh]as been reset%.?%s*$", ""):gsub("%s*已重置.*$", "")
    zone = zone:gsub("^%s+", ""):gsub("%s+$", "")
    if #zone < 2 then return end
    local s = store()
    if not s then return end
    local list = ns.DungeonData and ns.DungeonData.dungeons
    local low = zone:lower()
    local n = 0
    for slug in pairs(s) do
        local hitOne = false
        if type(list) == "table" then
            for i = 1, #list do
                local d = list[i]
                if d.id == slug then
                    local nm = d.name
                    local en = d.nameEn
                    if type(nm) == "string" and nm ~= ""
                       and (txt:find(nm, 1, true) or nm:find(zone, 1, true)) then
                        hitOne = true
                    elseif type(en) == "string" and #en >= 3
                       and (low:find(en:lower(), 1, true) or en:lower():find(low, 1, true)) then
                        hitOne = true
                    end
                    break
                end
            end
        end
        if hitOne then
            s[slug] = nil
            n = n + 1
        end
    end
    if n > 0 then refresh() end
end

local buf, seq = {}, 0
local seen = { start = 0, enc = 0, kill = 0 }

local function logev(event, ...)
    seq = seq + 1
    local parts = { tostring(seq) .. " " .. event }
    for i = 1, 6 do
        local v = select(i, ...)
        if v == nil then break end
        parts[#parts + 1] = safeStr(v)
    end
    buf[((seq - 1) % LOGN) + 1] = table.concat(parts, " ")
end

M.buf = buf

function M.Dump()
    local s = store()
    local ix = index or build()
    print("|cff46bf72bossKill|r slug=" .. tostring(M.slug) .. " seq=" .. tostring(seq))
    print(string.format("  events: START=%d END=%d KILL=%d",
        seen.start, seen.enc, seen.kill))
    if type(s) ~= "table" then return end
    for slug, row in pairs(s) do
        local n = 0
        local list = {}
        if type(row) == "table" and type(row.k) == "table" then
            for key in pairs(row.k) do
                n = n + 1
                list[#list + 1] = ns.BossName(slug, key)
            end
        end
        table.sort(list)
        print(string.format("  %s t=%s n=%d known=%s %s", slug, tostring(row and row.t),
            n, tostring(ix[slug] and true or false), table.concat(list, ", ")))
    end
end

function M.DumpLog(n)
    n = tonumber(n) or 12
    local out = {}
    for i = 1, LOGN do
        local line = buf[i]
        if type(line) == "string" then out[#out + 1] = line end
    end
    table.sort(out, function(a, b)
        return (tonumber(a:match("^(%d+)")) or 0) < (tonumber(b:match("^(%d+)")) or 0)
    end)
    print("|cff46bf72bossKill|r log " .. #out .. " 条")
    local from = math.max(1, #out - n + 1)
    for i = from, #out do print("  " .. out[i]) end
end

SLASH_DUNGEONSFOREVERBOSSKILL1 = "/dfboss"
SlashCmdList["DUNGEONSFOREVERBOSSKILL"] = function(msg)
    msg = tostring(msg or ""):lower()
    if msg == "clear" then
        M.Clear()
        print("|cff46bf72bossKill|r cleared")
        return
    end
    if msg == "rebuild" then
        M.Rebuild()
        print("|cff46bf72bossKill|r index rebuilt")
        return
    end
    if msg == "log" then
        M.DumpLog(20)
        return
    end
    if msg == "quiet" then
        M.quiet = not M.quiet
        print("|cff46bf72bossKill|r quiet=" .. tostring(M.quiet))
        return
    end
    M.Dump()
end

local function hookReset()
    if M.resetHooked then return end
    if type(hooksecurefunc) ~= "function" or type(ResetInstances) ~= "function" then return end
    M.resetHooked = true
    pcall(hooksecurefunc, "ResetInstances", function()
        M.Clear()
    end)
end

local function instanceWings()
    if type(GetInstanceInfo) ~= "function" then return nil end
    local ok, _, itype, _, _, _, _, _, iid = pcall(GetInstanceInfo)
    if not ok then return nil end
    iid = tonumber(iid)
    local inside = (type(itype) == "string" and itype ~= "none") or (iid and iid > 0) or false
    if not inside then return nil end
    local set, list = {}, {}
    local IM = ns.InstanceMap
    local one = (iid and IM and type(IM.inst) == "table") and IM.inst[iid] or nil
    if type(one) == "string" and not set[one] then
        set[one] = true
        list[#list + 1] = one
    end
    local src = ns.SubzoneWing
    local row = (iid and type(src) == "table") and src[iid] or nil
    if type(row) == "table" then
        for _, wslug in pairs(row) do
            if type(wslug) == "string" and not set[wslug] then
                set[wslug] = true
                list[#list + 1] = wslug
            end
        end
    end
    if #list == 0 then return nil end
    return list
end

local function zone()
    local slug = insideSlug()
    local was = M.slug
    M.slug = slug
    local s = store()
    if type(s) == "table" then
        local t = now()
        local cut = dailyResetAt()
        for k, row in pairs(s) do
            local ts = type(row) == "table" and tonumber(row.t) or nil
            if (not ts) or ts < cut then s[k] = nil end
        end
        if was and not slug and s[was] and fullClear(was) then
            s[was] = nil
        end
        if slug and was ~= slug then
            local row = s[slug]
            local ts = type(row) == "table" and tonumber(row.t) or nil
            if ts and (t - ts > RUN_GAP) then s[slug] = nil end
        elseif not slug then
            local wings = instanceWings()
            if wings then
                for i = 1, #wings do
                    local w = wings[i]
                    local wrow = s[w]
                    local wts = type(wrow) == "table" and tonumber(wrow.t) or nil
                    if wts and (t - wts > RUN_GAP) then s[w] = nil end
                end
            end
        end
    end
    hookReset()
    refresh()
end

local f = CreateFrame("Frame")
M.frame = f
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("ZONE_CHANGED_NEW_AREA")
f:RegisterEvent("ZONE_CHANGED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("ENCOUNTER_END")
f:RegisterEvent("ENCOUNTER_START")
f:RegisterEvent("BOSS_KILL")
f:RegisterEvent("CHAT_MSG_SYSTEM")
f:RegisterEvent("PLAYER_REGEN_ENABLED")

f:SetScript("OnEvent", function(_, event, ...)
    if event == "PLAYER_REGEN_ENABLED" then
        if M.dirty then refresh() end
        return
    end
    if event == "ENCOUNTER_END" then
        seen.enc = seen.enc + 1
        logev(event, ...)
        local id, name, _, _, success = ...
        if success ~= false and success ~= 0 then hit(name, id) end
        return
    end
    if event == "BOSS_KILL" then
        seen.kill = seen.kill + 1
        logev(event, ...)
        local id, name = ...
        hit(name, id)
        return
    end
    if event == "ENCOUNTER_START" then
        seen.start = seen.start + 1
        logev(event, ...)
        local id, name = ...
        started(name, id)
        return
    end
    if event == "CHAT_MSG_SYSTEM" then
        local msg = plain((...))
        if msg then
            local low = msg:lower()
            if msg:find("已重置", 1, true) or low:find("has been reset", 1, true) then
                clearByText(msg)
            end
        end
        return
    end
    if event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" or event == "PLAYER_LOGIN" then
        zone()
        return
    end
    if event == "ZONE_CHANGED" then
        if insideSlug() ~= M.slug then zone() end
        return
    end
end)

ns.MapModule = ns.MapModule or {}
ns.MapModule.BossKilled = M.Killed
