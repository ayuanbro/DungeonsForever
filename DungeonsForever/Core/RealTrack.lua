local _, ns = ...
if type(ns) ~= "table" then return end

local M = {}
ns.RealTrack = M

local CUR = 3469
local FALLBACK_ICON = 133799
local KEY = "real"

local function nkey(v)
    if type(v) ~= "string" then return nil end
    v = v:gsub("[%s'%-%.,:]", "")
    if v == "" then return nil end
    return v:lower()
end

local DROP_NPC = {
    [9017]=true,[9056]=true,[9016]=true,[9033]=true,[8983]=true,[9537]=true,[9502]=true,[9156]=true,[9938]=true,[9019]=true,
    [9196]=true,[9236]=true,[9237]=true,[10596]=true,[10584]=true,[10220]=true,[10268]=true,[9568]=true,
    [9816]=true,[10429]=true,[10430]=true,[10363]=true,
    [10516]=true,[10808]=true,[11032]=true,[10997]=true,[10811]=true,[10813]=true,[11143]=true,[11058]=true,
    [10435]=true,[10436]=true,[10437]=true,[10438]=true,[10439]=true,[10440]=true,
    [11490]=true,[13280]=true,[14327]=true,[11492]=true,[14354]=true,
    [11489]=true,[11488]=true,[11487]=true,[11496]=true,[11486]=true,
    [11501]=true,
    [10506]=true,[10503]=true,[11622]=true,[10433]=true,[10432]=true,[10508]=true,[10505]=true,[11261]=true,[10901]=true,[10507]=true,[10504]=true,[10502]=true,[1853]=true,
    [247206]=true,[247198]=true,[247195]=true,[247209]=true,[247207]=true,[247231]=true,[247234]=true,
    [253201]=true,[261813]=true,[261812]=true,[262127]=true,[253218]=true,[261809]=true,[261974]=true,[262081]=true,[262297]=true,[272561]=true,
    [5721]=true,[5720]=true,[5710]=true,[5719]=true,[5722]=true,[5709]=true,[8443]=true,
}

local PAIR = { [5721] = "st1", [5720] = "st1", [5719] = "st2", [5722] = "st2" }

local DROP_NAMES = {
    "Lord Incendius","Fineous Darkvire","Bael'Gar","General Angerforge","Golem Lord Argelmach","Hurley Blackbreath","Phalanx","Ambassador Flamelash","Magmus","Emperor Dagran Thaurissan",
    "Highlord Omokk","Shadow Hunter Vosh'gajin","War Master Voone","Mother Smolderweb","Urok Doomhowl","Halycon","Gizrul the Slavener","Overlord Wyrmthalak",
    "Pyroguard Emberseer","Warchief Rend Blackhand","The Beast","General Drakkisath",
    "The Unforgiven","Timmy the Cruel","Malor the Zealous","Cannon Master Willey","Archivist Galford","Balnazzar","Postmaster Malown","Ezra Grimm",
    "Magistrate Barthilas","Baroness Anastari","Nerub'enkan","Maleki the Pallid","Ramstein the Gorger","Baron Rivendare",
    "Zevrim Thornhoof","Hydrospawn","Lethtendris","Alzzin the Wildshaper","Pusillin",
    "Tendris Warpwood","Illyanna Ravenoak","Magister Kalendris","Immol'thar","Prince Tortheldrin",
    "King Gordok",
    "Kirtonos the Herald","Jandice Barov","Rattlegore","Marduk Blackpool","Vectus","Ras Frostwhisper","Instructor Malicia","Doctor Theolen Krastinov","Lorekeeper Polkelt","The Ravenian","Lord Alexei Barov","Lady Illucia Barov","Darkmaster Gandling",
    "Impaan the Imprisoner","Bonesnout the Unbroken","Withermaw","Elder Shaman Bloodmane","Blackmaw Behemoth","Unbound Spirit","Varrox Bleakhoof",
    "Titanosaur","Venomridge","Thunderhoof","Direhorn Matriarch","Izha'Rel and Tor'Rel","Nanaya","Cinder","Snowtalon","Bolt","Vitrix",
    "Dreamscythe & Weaver","Dreamscythe","Weaver","Jammal'an the Prophet","Morphaz & Hazzas","Morphaz","Hazzas","Shade of Eranikus","Avatar of Hakkar",
}

local DROP_NAME = {}
for i = 1, #DROP_NAMES do
    local k = nkey(DROP_NAMES[i])
    if k then DROP_NAME[k] = true end
end

local function npcNum(b)
    local n = b and b.npc
    if type(n) == "number" then return n end
    if type(n) == "string" then return tonumber(n) end
    return nil
end

local function now()
    if type(time) == "function" then return time() end
    return 0
end

local function plain(v)
    if type(v) ~= "string" or v == "" then return nil end
    return v
end

local function charKey()
    local g
    if type(UnitGUID) == "function" then
        local ok, v = pcall(UnitGUID, "player")
        if ok then g = v end
    end
    if type(g) == "string" and g ~= "" then return g end
    return "player"
end

local function store()
    DungeonsForeverDB = DungeonsForeverDB or {}
    if type(DungeonsForeverDB.real) ~= "table" then DungeonsForeverDB.real = {} end
    local ck = charKey()
    local s = DungeonsForeverDB.real[ck]
    if type(s) ~= "table" then
        s = {}
        DungeonsForeverDB.real[ck] = s
    end
    return s
end

function M.NextReset()
    local secs
    if C_DateAndTime and type(C_DateAndTime.GetSecondsUntilDailyReset) == "function" then
        local ok, v = pcall(C_DateAndTime.GetSecondsUntilDailyReset)
        if ok then secs = v end
    end
    if (not secs or secs <= 0) and type(GetQuestResetTime) == "function" then
        local ok, v = pcall(GetQuestResetTime)
        if ok then secs = v end
    end
    if not secs or secs <= 0 then secs = 86400 end
    return now() + secs
end

function M.Currency()
    if not (C_CurrencyInfo and type(C_CurrencyInfo.GetCurrencyInfo) == "function") then return nil end
    local ok, info = pcall(C_CurrencyInfo.GetCurrencyInfo, CUR)
    if ok then return info end
    return nil
end

function M.CurName()
    local info = M.Currency()
    local nm = info and info.name
    if type(nm) == "string" and nm ~= "" then return nm end
    return ns.L["雷亚尔"]
end

function M.CurIcon()
    local info = M.Currency()
    local ic = info and info.iconFileID
    if type(ic) == "number" and ic > 0 then return ic end
    return FALLBACK_ICON
end

function M.CurQuantity()
    local info = M.Currency()
    return info and info.quantity or nil
end

function M.CurMax()
    local info = M.Currency()
    return info and info.maxQuantity or nil
end

local function clean()
    local s = store()
    local t = now()
    for slug, row in pairs(s) do
        if type(row) ~= "table" then
            s[slug] = nil
        else
            local empty = true
            for en, e in pairs(row) do
                local exp = type(e) == "table" and tonumber(e.t) or nil
                if not exp or exp <= t then
                    row[en] = nil
                else
                    empty = false
                end
            end
            if empty then s[slug] = nil end
        end
    end
end

function M.Claimed(slug, en)
    if not (slug and en) then return false end
    local s = store()
    local row = s[slug]
    if type(row) ~= "table" then return false end
    local e = row[en]
    return type(e) == "table" and (tonumber(e.t) or 0) > now()
end

function M.Mark(slug, en, qty)
    if not (slug and en) then return nil end
    local s = store()
    local row = s[slug]
    if type(row) ~= "table" then
        row = {}
        s[slug] = row
    end
    row[en] = { t = M.NextReset(), qty = tonumber(qty) or 1, at = now() }
    return true
end

function M.ClaimedSince(t0)
    local s = store()
    t0 = tonumber(t0) or 0
    local total = 0
    for _slug, row in pairs(s) do
        if type(row) == "table" then
            for _en, e in pairs(row) do
                if type(e) == "table" and (tonumber(e.at) or 0) >= t0 then
                    total = total + (tonumber(e.qty) or 0)
                end
            end
        end
    end
    return total
end

function M.Killed(slug, en)
    local bk = ns.BossKill
    return (bk and type(bk.Killed) == "function" and bk.Killed(slug, en)) and true or false
end

function M.Bosses(slug)
    local mm = ns.MapModule
    if mm and type(mm.BossesFor) == "function" then
        local ok, list = pcall(mm.BossesFor, slug)
        if ok and type(list) == "table" then return list end
    end
    return {}
end

function M.Drops(slug, b)
    if not b then return false end
    local k = nkey(b.en)
    if k and DROP_NAME[k] then return true end
    local n = npcNum(b)
    return (n ~= nil and DROP_NPC[n]) and true or false
end

local function groupOf(b)
    local n = npcNum(b)
    if n and PAIR[n] then return PAIR[n] end
    local k = nkey(b and b.en)
    return "e" .. tostring(k)
end

function M.Groups(slug)
    local bosses = M.Bosses(slug)
    local order, map = {}, {}
    for i = 1, #bosses do
        local b = bosses[i]
        if b and not b.rare and M.Drops(slug, b) then
            local gid = groupOf(b)
            local g = map[gid]
            if not g then
                g = { gid = gid, en = b.en, members = {} }
                map[gid] = g
                order[#order + 1] = g
            end
            g.members[#g.members + 1] = b
        end
    end
    for i = 1, #order do
        local g = order[i]
        local claimed, killed = false, false
        for j = 1, #g.members do
            local b = g.members[j]
            if M.Claimed(slug, b.en) then claimed = true end
            if M.Killed(slug, b.en) then killed = true end
        end
        g.claimed = claimed
        g.killed = killed
    end
    return order
end

function M.Counts(slug)
    local gs = M.Groups(slug)
    local done, todo, none = 0, 0, 0
    for i = 1, #gs do
        local g = gs[i]
        if g.claimed then
            done = done + 1
        elseif g.killed then
            todo = todo + 1
        else
            none = none + 1
        end
    end
    return done, todo, none, #gs
end

function M.IsDropBoss(slug, en)
    if not (slug and en) then return false end
    local bosses = M.Bosses(slug)
    for i = 1, #bosses do
        local b = bosses[i]
        if b and b.en == en then return M.Drops(slug, b) end
    end
    return false
end

function M.DungeonDropsReal(slug)
    if not slug then return false end
    local bosses = M.Bosses(slug)
    for i = 1, #bosses do
        if M.Drops(slug, bosses[i]) then return true end
    end
    return false
end

function M.ClearKill(slug)
    local db = DungeonsForeverDB
    local dg = type(db) == "table" and db.dungeon
    if type(dg) ~= "table" then return end
    local bk = dg.bossKill
    if type(bk) ~= "table" then return end
    if slug then
        bk[slug] = nil
    else
        for k in pairs(bk) do bk[k] = nil end
    end
end

function M.Demo(slug)
    if not slug then return false end
    local gs = M.Groups(slug)
    local n = #gs
    local s = store()
    s[slug] = nil
    DungeonsForeverDB = DungeonsForeverDB or {}
    local dg = DungeonsForeverDB.dungeon
    if type(dg) ~= "table" then
        dg = {}
        DungeonsForeverDB.dungeon = dg
    end
    local bk = dg.bossKill
    if type(bk) ~= "table" then
        bk = {}
        dg.bossKill = bk
    end
    bk[slug] = nil
    if n == 0 then return false end
    local row = { t = now(), k = {} }
    bk[slug] = row
    for i = 1, n do
        local frac = (i - 1) / n
        local en = gs[i].en
        if frac < 0.34 then
            M.Mark(slug, en, 1)
        elseif frac < 0.67 then
            row.k[en] = now()
        end
    end
    return n
end

function M.Refresh()
    local ui = ns.DungeonUI
    if ui and type(ui.RefreshReal) == "function" then
        pcall(function() ui:RefreshReal() end)
    end
end

local function identify(name)
    name = plain(name)
    if not name then return nil end
    local bk = ns.BossKill
    if not bk then return nil end
    local slug, en
    if bk.slug and type(bk.Name) == "function" then
        local ok, v = pcall(bk.Name, bk.slug, name)
        if ok and type(v) == "string" and v ~= "" then
            slug, en = bk.slug, v
        end
    end
    if not (slug and en) and type(bk.SlugOf) == "function" then
        local ok, s2, e2 = pcall(bk.SlugOf, name)
        if ok and type(s2) == "string" and type(e2) == "string" then
            slug, en = s2, e2
        end
    end
    if slug and en then return slug, en end
    return nil
end

local function inParty()
    if type(IsInInstance) ~= "function" then return false end
    local ok, inside, kind = pcall(IsInInstance)
    return ok and inside and kind == "party"
end

local function sayReal(kind, name, qty)
    local zo = ns.ZoneOrb
    if zo and type(zo.SayReal) == "function" then
        zo.SayReal(kind, name, qty)
    end
end

local function hideReal()
    local zo = ns.ZoneOrb
    if zo and type(zo.RealHide) == "function" then
        zo.RealHide()
    end
end

local pending = nil
local lootBoss = nil
local lastKey, lastAt = nil, 0

local function bossDied(name)
    if not inParty() then return end
    local slug, en = identify(name)
    if not (slug and en) then return end
    if not M.IsDropBoss(slug, en) then return end
    if M.Claimed(slug, en) then return end
    local k = tostring(slug) .. "|" .. tostring(en)
    local t = now()
    if k == lastKey and (t - lastAt) < 5 then return end
    lastKey, lastAt = k, t
    pending = { slug = slug, en = en, name = name }
    sayReal("todo", name)
    M.Refresh()
    local p = pending
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(45, function()
            if pending == p then
                pending = nil
                hideReal()
            end
        end)
    end
end

local function claim(qty)
    if not pending then return end
    M.Mark(pending.slug, pending.en, qty)
    sayReal("ok", pending.name, tonumber(qty) or 1)
    pending = nil
    M.Refresh()
end

local function canReadVal(v)
    if issecretvalue then
        local ok, s = pcall(issecretvalue, v)
        if ok and s then return false end
    end
    if canaccessvalue then
        local ok, c = pcall(canaccessvalue, v)
        if ok and c == false then return false end
    end
    return true
end
local function linkHasReal(link)
    if type(link) ~= "string" then return false end
    if not canReadVal(link) then return false end
    local ok, has = pcall(function() return link:find("currency:" .. CUR .. "[:|]") ~= nil end)
    return ok and has
end
local function parseCreatureNpc(v)
    if type(v) ~= "string" then return nil end
    if not canReadVal(v) then return nil end
    local ok, npc = pcall(function()
        return tonumber((v:gsub("^Creature%-%d+%-%d+%-%d+%-%d+%-", "")):match("^(%d+)"))
    end)
    if ok then return npc end
    return nil
end
local function lootHasReal()
    if type(GetNumLootItems) ~= "function" or type(GetLootSlotLink) ~= "function" then return false end
    local okn, n = pcall(GetNumLootItems)
    if not okn then return false end
    n = tonumber(n) or 0
    for slot = 1, n do
        local ok, link = pcall(GetLootSlotLink, slot)
        if ok and linkHasReal(link) then return true end
    end
    return false
end
local function scanLoot()
    if not pending then return end
    if lootHasReal() then pending.hasReal = true end
end
local function lootRealNpc()
    if type(GetNumLootItems) ~= "function" or type(GetLootSlotLink) ~= "function" then return nil end
    local okn, n = pcall(GetNumLootItems)
    if not okn then return nil end
    n = tonumber(n) or 0
    for slot = 1, n do
        local ok, link = pcall(GetLootSlotLink, slot)
        if ok and linkHasReal(link) then
            if type(GetLootSourceInfo) ~= "function" then return nil end
            local raw = { pcall(GetLootSourceInfo, slot) }
            if raw[1] then
                for i = 2, #raw do
                    local npc = parseCreatureNpc(raw[i])
                    if npc then return npc end
                end
            end
            return nil
        end
    end
    return nil
end
local function bossByNpc(npc)
    local bk = ns.BossKill
    local slug = bk and bk.slug
    if not (slug and npc) then return nil end
    local bs = M.Bosses(slug)
    for i = 1, #bs do
        local b = bs[i]
        if b and not b.rare and npcNum(b) == npc and M.Drops(slug, b) then return slug, b end
    end
    return nil
end

local f = CreateFrame("Frame")
M.frame = f
for _, ev in ipairs({
    "ENCOUNTER_END",
    "BOSS_KILL",
    "LOOT_OPENED",
    "LOOT_CLOSED",
    "CURRENCY_DISPLAY_UPDATE",
    "PLAYER_ENTERING_WORLD",
    "ZONE_CHANGED_NEW_AREA",
}) do
    pcall(f.RegisterEvent, f, ev)
end

f:SetScript("OnEvent", function(_, event, ...)
    if event == "ENCOUNTER_END" then
        local _, name, _, _, success = ...
        if success ~= false and success ~= 0 then bossDied(name) end
        return
    end
    if event == "BOSS_KILL" then
        local _, name = ...
        bossDied(name)
        return
    end
    if event == "LOOT_OPENED" then
        scanLoot()
        lootBoss = nil
        local okn, npc = pcall(lootRealNpc)
        if not okn then npc = nil end
        if npc then
            local slug, b = bossByNpc(npc)
            if slug and b then
                lootBoss = { slug = slug, en = b.en, name = (b.zh or b.en), real = true }
            end
        end
        return
    end
    if event == "LOOT_CLOSED" then
        if lootBoss and not lootBoss.real then lootBoss = nil end
        if pending and not pending.hasReal then
            pending = nil
            hideReal()
        elseif pending then
            pending.hasReal = nil
        end
        return
    end
    if event == "CURRENCY_DISPLAY_UPDATE" then
        local id, _, change = ...
        local q = tonumber(change) or 0
        if id == CUR and q > 0 then
            if lootBoss then
                M.Mark(lootBoss.slug, lootBoss.en, q)
                sayReal("ok", lootBoss.name, q)
                if pending and pending.slug == lootBoss.slug and pending.en == lootBoss.en then pending = nil end
                lootBoss = nil
                M.Refresh()
            elseif pending then
                claim(q)
            else
                sayReal("ok", nil, q)
            end
        end
        return
    end
    if event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then
        clean()
        pending = nil
        lootBoss = nil
        hideReal()
        M.Refresh()
    end
end)

SLASH_DUNGEONSFOREVERREAL1 = "/dfreal"
SlashCmdList["DUNGEONSFOREVERREAL"] = function(msg)
    msg = tostring(msg or ""):lower()
    local ui = ns.DungeonUI
    local d = ui and ui.dungeonDetailCur
    local slug = d and d.id
    if msg == "demo" then
        if not slug then
            print((_G.DF_NS.VisualComp.Code("46bf72") .. "DungeonsForever|r " .. ns.TR("先打开一个副本详情，再 /dfreal demo")))
            return
        end
        local n = M.Demo(slug)
        M.Refresh()
        print((_G.DF_NS.VisualComp.Code("46bf72") .. "DungeonsForever|r ") .. string.format(ns.TR("已为「%s」伪造 %s 个首领状态（1/3 已领取灰色、1/3 待拾取闪烁、剩余未击杀彩色）"), tostring(d.name), tostring(n or 0)))
        return
    end
    if msg == "clear" then
        local s = store()
        for k in pairs(s) do s[k] = nil end
        if slug then M.ClearKill(slug) end
        pending = nil
        hideReal()
        M.Refresh()
        print((_G.DF_NS.VisualComp.Code("46bf72") .. "DungeonsForever|r real cleared"))
        return
    end
    if msg == "toast" or msg == "pickup" then
        if ns.ZoneOrb and ns.ZoneOrb.SayReal then ns.ZoneOrb.SayReal("warn", ns.TR("示例首领"), nil) end
        print((_G.DF_NS.VisualComp.Code("46bf72") .. "DungeonsForever|r " .. ns.TR("拾取提示(待拾取/黄色) 已弹出")))
        return
    end
    if msg == "toastok" or msg == "picked" or msg == "plus" then
        if ns.ZoneOrb and ns.ZoneOrb.SayReal then ns.ZoneOrb.SayReal("ok", nil, 1) end
        print((_G.DF_NS.VisualComp.Code("46bf72") .. "DungeonsForever|r " .. ns.TR("拾取提示(已拾取/绿色 +1) 已弹出")))
        return
    end
    if msg == "newinst" then
        if ns.ZoneOrb and ns.ZoneOrb.ShowNewInstance then ns.ZoneOrb.ShowNewInstance({ name = ns.TR("测试副本"), hourIndex = 1 }) end
        print((_G.DF_NS.VisualComp.Code("46bf72") .. "DungeonsForever|r " .. ns.TR("新副本提示 已弹出")))
        return
    end
    local q = M.CurQuantity()
    print((_G.DF_NS.VisualComp.Code("46bf72") .. "DungeonsForever|r ") .. M.CurName() .. " x" .. tostring(q or "?"))
end
