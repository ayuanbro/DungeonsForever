local ns = _G.DF_NS or {}
local T = ns.TopSearch
local S = ns.SearchIndex
if not T or not S then return end

local L = ns.L

local function decode(p)
    if type(p) ~= "table" then return nil end
    local ids, names = {}, {}
    for w in string.gmatch(p.ids or "", "%S+") do ids[#ids + 1] = w end
    local blob = (p.blob or "") .. "\n"
    for line in string.gmatch(blob, "(.-)\n") do names[#names + 1] = line end
    return ids, names
end

local buildJobs = {}
local buildScheduled = false

local function nowMs()
    return debugprofilestop and debugprofilestop() or 0
end

local function pumpBuilds()
    if buildScheduled then return end
    buildScheduled = true
    local function run()
        buildScheduled = false
        local t0 = nowMs()
        local cap = 1.0
        while #buildJobs > 0 do
            local job = buildJobs[1]
            local done = job.step(nowMs() + cap)
            if not done then
                buildScheduled = true
                if C_Timer and C_Timer.After then C_Timer.After(0, run) end
                return
            end
            table.remove(buildJobs, 1)
            if job.onDone then pcall(job.onDone, job.closure) end
            if nowMs() - t0 >= cap then break end
        end
        if #buildJobs > 0 then
            buildScheduled = true
            if C_Timer and C_Timer.After then C_Timer.After(0, run) end
        end
    end
    if C_Timer and C_Timer.After then
        C_Timer.After(0, run)
    else
        run()
    end
end

local searchClosure

local function buildSearchChunked(p, capDef, onDone)
    if type(p) ~= "table" then return false end
    local ids, names = {}, {}
    local idsStr = p.ids or ""
    local blobSrc = p.blob or ""
    local blob = blobSrc .. "\n"
    local iPos, bPos = 1, 1
    local starts, ends = {}, {}
    local blobLower
    local nNames = 0
    local sPos, sIdx = 1, 1
    local phase = 1
    local job = { onDone = onDone }
    job.step = function(deadline)
        if phase == 1 then
            while true do
                local s1, e1 = string.find(idsStr, "%S+", iPos)
                if not s1 then phase = 2 break end
                ids[#ids + 1] = string.sub(idsStr, s1, e1)
                iPos = e1 + 1
                if nowMs() >= deadline then return false end
            end
        end
        if phase == 2 then
            while true do
                local nl = string.find(blob, "\n", bPos, true)
                if not nl then
                    names[#names + 1] = string.sub(blob, bPos)
                    phase = 3
                    break
                end
                names[#names + 1] = string.sub(blob, bPos, nl - 1)
                bPos = nl + 1
                if nowMs() >= deadline then return false end
            end
        end
        if phase == 3 then
            local n = #names
            while sIdx <= n do
                local nm = names[sIdx]
                local L = #nm
                starts[sIdx] = sPos
                ends[sIdx] = sPos + L - 1
                sPos = sPos + L + 1
                sIdx = sIdx + 1
                if nowMs() >= deadline then return false end
            end
            nNames = n
            phase = 4
        end
        if phase == 4 then
            blobLower = string.lower(blobSrc)
            phase = 5
        end
        job.closure = searchClosure(ids, names, starts, ends, nNames, blobLower, capDef)
        return true
    end
    buildJobs[#buildJobs + 1] = job
    pumpBuilds()
    return true
end

searchClosure = function(ids, names, starts, ends, nNames, blobLower, capDef)
    return function(q, cap)
    cap = cap or capDef or 8
    local ql = string.lower(tostring(q or ""))
    local out = {}
    if ql == "" then return out end
    local hitAt = string.find(blobLower, ql, 1, true)
    local lo, hi = 1, nNames
    while hitAt do
        local hitIdx
        while lo <= hi do
            local mid = math.floor((lo + hi) / 2)
            if ends[mid] < hitAt then
                lo = mid + 1
            elseif starts[mid] > hitAt then
                hi = mid - 1
            else
                hitIdx = mid
                break
            end
        end
        local idx = hitIdx
        if idx then
            local nm = names[idx]
            if nm and nm ~= "" then
                local pos = hitAt - starts[idx] + 1
                local sc
                if pos == 1 then
                    if #nm == #ql then sc = 96 else sc = 86 end
                else
                    sc = 58
                end
                out[#out + 1] = { id = ids[idx], name = nm, score = sc }
                if #out >= cap then return out end
            end
            hitAt = string.find(blobLower, ql, (ends[idx] + 2), true)
            lo, hi = 1, nNames
        else
            hitAt = string.find(blobLower, ql, (hitAt + 1), true)
        end
    end
    return out
end
end

local function makeSearch(p, capDef)
    local ids, names = decode(p)
    if not ids then return nil end
    local blob = (p.blob or "")
    local blobLower = string.lower(blob)
    local starts, ends = {}, {}
    do
        local pos = 1
        for i = 1, #names do
            local L = #names[i]
            starts[i] = pos
            ends[i] = pos + L - 1
            pos = pos + L + 1
        end
    end
    return searchClosure(ids, names, starts, ends, #names, blobLower, capDef)
end

local function openGear(e)
    if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Gear") end
    local G = ns.GearModule
    if G and G.searchEb then pcall(function() G.searchEb:SetText(e.name) end) end
end

local function openFaction(e)
    if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Factions") end
    local FV = ns.FactionModule
    if FV then
        if type(FV.Open) == "function" then pcall(FV.Open, FV) end
        if type(FV.SelectFaction) == "function" then pcall(FV.SelectFaction, FV, tonumber(e.id) or e.id) end
    end
end

local function openProfession(e)
    if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Professions") end
    local PD = ns.ProfModule
    if PD and type(PD.Show) == "function" then pcall(PD.Show, e.id, "overview") end
end

local function openRecipe(e)
    local slug = string.match(tostring(e.id or ""), "^(.-)|")
    local nm = tostring(e.name or "")
    if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Professions") end
    local function go(n)
        local P = ns.ProfModule
        if not P then
            if n < 120 and C_Timer and C_Timer.After then
                C_Timer.After(0.25, function() go(n + 1) end)
            end
            return
        end
        if type(P.SearchRecipe) == "function" then pcall(P.SearchRecipe, slug, nm) end
    end
    go(0)
end

local function openClassSpec(e)
    if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Tier") end
    local cls, spec = string.match(tostring(e.id), "^(.-)|(.+)$")
    local TT = ns.TierModule
    if TT and cls and spec and type(TT.OpenSpec) == "function" then pcall(TT.OpenSpec, cls, spec) end
end

local function openClassQuest(e)
    if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Tier") end
end

local function openBis(e)
    if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Gear") end
    local BG = ns.BisModule
    if not BG then return end
    if type(BG.Open) == "function" then pcall(BG.Open) end
    BG.search = string.lower(tostring(e.name or ""))
    if type(BG.RequestRender) == "function" then pcall(BG.RequestRender) end
end

local function openExplore(e)
    local kind, id = string.match(tostring(e.id or ""), "^(.-)|(%d+)$")
    if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Explore") end
    local sub = (kind == "toy") and "torch" or (kind == "pet" and "pets" or "books")
    local function go(n)
        local EG = ns.ExploreModule
        if EG and EG.built then
            if kind == "pet" and type(EG.FocusPet) == "function" then
                pcall(EG.FocusPet, tonumber(id))
            elseif type(EG.ShowSub) == "function" then
                pcall(EG.ShowSub, sub)
            end
            return
        end
        if n < 40 and C_Timer and C_Timer.After then
            C_Timer.After(0.25, function() go(n + 1) end)
        end
    end
    go(0)
end

local function openCollection(e)
    local kind = string.match(tostring(e.id or ""), "^(.-)|")
    if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Explore") end
    local CG = ns.CollectionModule
    if not CG then return end
    if type(CG.Open) == "function" then pcall(CG.Open) end
    if type(CG.ShowSub) == "function" then pcall(CG.ShowSub, kind == "mount" and "mount" or "pet") end
    CG.search = string.lower(tostring(e.name or ""))
    if type(CG.Refresh) == "function" then pcall(CG.Refresh) end
end

local P = {
    { key = "gear", label = L["装备"], cap = 8, prio = 5, target = L["装备库"] },
    { key = "faction", label = L["声望"], cap = 6, prio = 6, target = L["声望"] },
    { key = "profession", label = L["专业"], cap = 4, prio = 6, target = L["专业"] },
    { key = "recipe", label = L["配方"], cap = 8, prio = 4, target = L["专业·配方"] },
    { key = "bis", label = L["BIS"], cap = 6, prio = 5, target = L["BIS配装"] },
    { key = "explore", label = L["探索"], cap = 6, prio = 6, target = L["探索"] },
    { key = "classspec", label = L["指南"], cap = 5, prio = 6, target = L["职业指南"] },
    { key = "classquest", label = L["指南"], cap = 5, prio = 6, target = L["职业指南"] },
}
local OPENS = {
    gear = openGear,
    faction = openFaction,
    profession = openProfession,
    recipe = openRecipe,
    bis = openBis,
    explore = openExplore,
    classspec = openClassSpec,
    classquest = openClassQuest,
}
for _, src in ipairs(P) do
    local sKey, sCap = src.key, src.cap
    local built
    local building = false
    local function slowSearch(q, cap)
        if not built then
            if not building then
                building = true
                local sec = S[sKey]
                local ok = pcall(buildSearchChunked, sec, sCap, function(closure)
                    built = closure or false
                    if ns.__SearchRequery then pcall(ns.__SearchRequery) end
                end)
                if not ok then
                    built = makeSearch(sec, sCap) or false
                end
            end
            return {}
        end
        return built(q, cap)
    end
    T.RegisterProvider({
        key = src.key,
        label = src.label,
        cap = src.cap,
        prio = src.prio,
        target = src.target,
        search = slowSearch,
        open = OPENS[src.key],
    })
end

if type(ns.__settingsIndexDone) ~= "function" then
    ns.__settingsIndexDone = function()
        if ns.__SearchRequery then pcall(ns.__SearchRequery) end
    end
end



T.RegisterProvider({
    key = "settings",
    label = L["设置"],
    cap = 8,
    prio = 2,
    target = L["设置"],
    search = function(q, cap)
        local SW = ns.SettingsWindow
        if not (SW and type(SW.SearchSettings) == "function") then return {} end
        if type(SW.IsIndexReady) == "function" and not SW.IsIndexReady() then
            return {}
        end
        local ok, matches = pcall(SW.SearchSettings, q)
        if not ok or type(matches) ~= "table" then return {} end
        local out = {}
        for i = 1, math.min(#matches, cap or 8) do
            local rec = matches[i] and matches[i].rec
            if rec and rec.label then
                local page = rec.pageTitle or L["设置"]
                out[#out + 1] = {
                    id = "set:" .. tostring(i),
                    name = rec.label,
                    score = 85,
                    target = L["设置·"] .. page,
                    open = function() pcall(SW.Open); pcall(SW.JumpSetting, rec) end,
                }
            end
        end
        return out
    end,
    open = function() end,
})

local function applyTierLookNav()
    if type(ns.ClassDB) ~= "function" then return end
    local okdb, db = pcall(ns.ClassDB)
    if not okdb or type(db) ~= "table" then return end
    local t = db.tier
    if type(t) ~= "table" then t = {}; db.tier = t end
    t.nav = "look"
end

local function openTierLook()
    if type(ns.EnsureModuleLoaded) == "function" then pcall(ns.EnsureModuleLoaded, "Tier") end
    local tries = 0
    local function tick()
        tries = tries + 1
        applyTierLookNav()
        if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Tier") end
        local TT = ns.TierModule
        if TT and TT.built then
            applyTierLookNav()
            if type(TT.RequestRender) == "function" then pcall(TT.RequestRender) end
            if C_Timer and C_Timer.After then
                C_Timer.After(0.3, function()
                    applyTierLookNav()
                    local T2 = ns.TierModule
                    if T2 and T2.built and type(T2.RequestRender) == "function" then pcall(T2.RequestRender) end
                end)
            end
            return
        end
        if tries < 60 and C_Timer and C_Timer.After then
            C_Timer.After(0.25, tick)
        end
    end
    tick()
end

local T1_CACHE = nil
local function t1IndexOf()
    if T1_CACHE then return T1_CACHE end
    local D = ns.QST1Set
    local idx = {}
    if type(D) == "table" then
        local SLOT = {
            head = L["头部"], shoulder = L["肩部"], chest = L["胸甲"],
            hand = L["手部"], legs = L["腿部"], feet = L["鞋子"],
        }
        idx[#idx + 1] = { name = L["T1 套装"] }
        local seen = {}
        local toks = D.tokens or {}
        for i = 1, #toks do
            local t = toks[i]
            local nm
            if C_Item and type(C_Item.GetItemNameByID) == "function" then
                local ok, v = pcall(C_Item.GetItemNameByID, t.id)
                if ok and type(v) == "string" and v ~= "" then nm = v end
            end
            local slot = SLOT[t.slot] or t.slot or ""
            if nm and not seen[nm] then
                seen[nm] = true
                idx[#idx + 1] = { name = nm }
            end
            local alias = L["T1 套装"] .. " · " .. slot
            if slot ~= "" and not seen[alias] then
                seen[alias] = true
                idx[#idx + 1] = { name = alias }
            end
        end
        local qs = D.quests or {}
        for i = 1, #qs do
            local q = qs[i]
            if type(q.name) == "string" and q.name ~= "" and not seen[q.name] then
                seen[q.name] = true
                idx[#idx + 1] = { name = q.name }
            end
        end
        if type(D.npc) == "table" and type(D.npc.name) == "string" and D.npc.name ~= "" and not seen[D.npc.name] then
            seen[D.npc.name] = true
            idx[#idx + 1] = { name = D.npc.name }
        end
    end
    T1_CACHE = idx
    return idx
end

T.RegisterProvider({
    key = "tier",
    label = L["指南"],
    cap = 8,
    prio = 3,
    target = L["指南"],
    search = function(q, cap)
        local ql = string.lower(tostring(q or ""))
        if ql == "" then return {} end
        local idx = t1IndexOf()
        local out = {}
        local tgt = L["指南"] .. "·" .. L["T1 套装"]
        for i = 1, #idx do
            local nm = idx[i].name
            local pos = string.find(string.lower(nm), ql, 1, true)
            if pos then
                local sc = (pos == 1) and ((string.lower(nm) == ql) and 100 or 90) or 60
                out[#out + 1] = { id = "t1:" .. i, name = nm, score = sc, target = tgt, open = function() openTierLook() end }
                if #out >= (cap or 8) then break end
            end
        end
        return out
    end,
    open = function() end,
})

local function openRaid(e)
    local U = ns.ProfHost and ns.ProfHost.U
    if U and type(U.SwitchSub) == "function" then pcall(U.SwitchSub, U, "Raids") end
    local RU = ns.RaidModule
    if RU and type(RU.OpenDetail) == "function" then pcall(RU.OpenDetail, e.name) end
end

local RAIDS = {}
if ns.RaidModule and ns.RaidModule.DETAILS then
    for name in pairs(ns.RaidModule.DETAILS) do
        RAIDS[#RAIDS + 1] = name
    end
end
T.RegisterProvider({
    key = "raid",
    label = L["团本"],
    cap = 8,
    prio = 1,
    target = L["团本"],
    search = function(q, cap)
        local ql = string.lower(tostring(q or ""))
        local out = {}
        for i = 1, #RAIDS do
            -- 显示译名，打开时仍用原名；两种写法都能搜到
            local key = RAIDS[i]
            local nm = ns.TR(key)
            local pos = string.find(string.lower(nm), ql, 1, true) or string.find(string.lower(key), ql, 1, true)
            if pos then
                local sc = (pos == 1) and ((string.lower(nm) == ql) and 100 or 90) or 60
                out[#out + 1] = { id = "raid:" .. i, name = nm, score = sc, open = function() openRaid({ name = key }) end }
                if #out >= (cap or 8) then break end
            end
        end
        return out
    end,
    open = openRaid,
})

local function openBoss(e)
    local kind, key = string.match(tostring(e.id or ""), "^(%a+)|([^|]+)|")
    if kind == "dg" then
        if type(ns.ShowDungeonDetail) == "function" then pcall(ns.ShowDungeonDetail, key) end
        local function sel()
            local U = ns.ProfHost and ns.ProfHost.U
            if U and type(U.SetLootBoss) == "function" then pcall(U.SetLootBoss, U, e.name) end
        end
        if C_Timer and C_Timer.After then
            C_Timer.After(0.3, sel)
            C_Timer.After(0.9, sel)
            C_Timer.After(1.6, sel)
        else
            sel()
        end
    elseif kind == "raid" then
        local U = ns.ProfHost and ns.ProfHost.U
        if U and type(U.SwitchSub) == "function" then pcall(U.SwitchSub, U, "Raids") end
        local RU = ns.RaidModule
        if RU and type(RU.OpenDetail) == "function" then pcall(RU.OpenDetail, key) end
    end
end

local BOSS = {}
do
    local raidSlug = {}
    local RU = ns.RaidModule
    if RU and RU.DETAILS then
        for name, d in pairs(RU.DETAILS) do
            if type(d) == "table" and d.id then raidSlug[d.id] = name end
        end
    end
    local DL = ns.DungeonLoot
    if type(DL) == "table" then
        for slug, list in pairs(DL) do
            if type(list) == "table" then
                local rn = raidSlug[slug]
                for i = 1, #list do
                    local s = list[i]
                    local cn = s and s[2]
                    local en = s and s[1]
                    if type(cn) == "string" and cn ~= "" and type(en) == "string" and en ~= "" then
                        if rn then
                            BOSS[#BOSS + 1] = { id = "raid|" .. rn .. "|" .. en, name = cn }
                        else
                            BOSS[#BOSS + 1] = { id = "dg|" .. slug .. "|" .. en, name = cn }
                        end
                    end
                end
            end
        end
    end
end
T.RegisterProvider({
    key = "boss",
    label = L["掉落"],
    cap = 6,
    prio = 1,
    target = L["掉落"],
    search = function(q, cap)
        local ql = string.lower(tostring(q or ""))
        local out = {}
        for i = 1, #BOSS do
            local nm = BOSS[i].name
            local pos = string.find(string.lower(nm), ql, 1, true)
            if pos then
                local sc = (pos == 1) and ((string.lower(nm) == ql) and 100 or 90) or 60
                out[#out + 1] = { id = BOSS[i].id, name = nm, score = sc }
                if #out >= (cap or 6) then break end
            end
        end
        return out
    end,
    open = openBoss,
})

local OVR = ns.NameOverrides
local DGx = ns.ProfHost and ns.ProfHost.DG
local function resolveItemName(id)
    if DGx and type(DGx.ItemName) == "function" then
        local nm, got = DGx.ItemName(id)
        if got and type(nm) == "string" and nm ~= "" then return nm end
    end
    if OVR and OVR.item and OVR.item[id] then return OVR.item[id] end
    return nil
end
local function resolveSpellName(id)
    if OVR and OVR.spell and OVR.spell[id] then return OVR.spell[id] end
    local ok, nm = pcall(GetSpellInfo, id)
    if ok and type(nm) == "string" and nm ~= "" then return nm end
    return nil
end
local function scanNameList(list, q, cap)
    local ql = string.lower(tostring(q or ""))
    local out = {}
    for i = 1, #list do
        local nm = list[i].name
        local pos = string.find(string.lower(nm), ql, 1, true)
        if pos then
            local sc = (pos == 1) and ((string.lower(nm) == ql) and 100 or 90) or 60
            out[#out + 1] = { id = list[i].id, name = nm, score = sc }
            if #out >= (cap or 6) then break end
        end
    end
    return out
end
local mountCache, petCache
local function buildMounts()
    if mountCache then return mountCache end
    mountCache = {}
    local t = ns.CollectionMounts
    if type(t) == "table" then
        for i = 1, #t do
            local r = t[i]
            local id = r[1]
            local nm = (r[2] == "spell") and resolveSpellName(id) or resolveItemName(id)
            if nm then mountCache[#mountCache + 1] = { id = "mount|" .. tostring(id), name = nm } end
        end
    end
    return mountCache
end
local function buildPets()
    if petCache then return petCache end
    petCache = {}
    local t = ns.CollectionPets
    if type(t) == "table" then
        for i = 1, #t do
            local r = t[i]
            local nm = resolveItemName(r[1])
            if nm then petCache[#petCache + 1] = { id = "pet|" .. tostring(r[1]), name = nm } end
        end
    end
    return petCache
end
local function openCollSub(kind, e)
    local U = ns.ProfHost and ns.ProfHost.U
    if U and type(U.SwitchSub) == "function" then
        pcall(U.SwitchSub, U, "Collections")
    elseif type(ns.OpenPage) == "function" then
        pcall(ns.OpenPage, "Explore")
    end
    local nm = tostring(e.name or "")
    local function try(n)
        local CG = ns.CollectionModule
        if CG then
            if type(CG.Open) == "function" then pcall(CG.Open) end
            if CG.built then
                if type(CG.ShowSub) == "function" then pcall(CG.ShowSub, kind) end
                CG.search = string.lower(nm)
                if CG.searchBox and CG.searchBox.SetText then pcall(function() CG.searchBox:SetText(nm) end) end
                if type(CG.Refresh) == "function" then pcall(CG.Refresh) end
                if CG.sub == kind then return end
            end
        end
        if n < 40 and C_Timer and C_Timer.After then
            C_Timer.After(0.25, function() try(n + 1) end)
        end
    end
    try(0)
end
T.RegisterProvider({
    key = "mount", label = L["坐骑"], cap = 6, prio = 6, target = L["藏品"],
    search = function(q, cap) return scanNameList(buildMounts(), q, cap) end,
    open = function(e) openCollSub("mount", e) end,
})
T.RegisterProvider({
    key = "pet", label = L["宠物"], cap = 6, prio = 6, target = L["藏品"],
    search = function(q, cap) return scanNameList(buildPets(), q, cap) end,
    open = function(e) openCollSub("pet", e) end,
})

local EXPLORE_NAV = {
    { "睡袋", "bag" }, { "书籍", "books" }, { "小宠物", "pets" }, { "玩具", "torch" },
    { "守夜人火炬", "torch" }, { "血色旗帜", "banner" }, { "路线", "routes" },
    { "太阳眼镜", "sg" }, { "暗月马戏团", "dm" },
}
T.RegisterProvider({
    key = "explorenav", label = L["探索"], cap = 4, prio = 6, target = L["探索"],
    search = function(q, cap)
        local ql = string.lower(tostring(q or ""))
        local out = {}
        for i = 1, #EXPLORE_NAV do
            local key = EXPLORE_NAV[i][1]
            local nm = ns.TR(key)
            local pos = string.find(string.lower(nm), ql, 1, true) or string.find(string.lower(key), ql, 1, true)
            if pos then
                out[#out + 1] = { id = "enav:" .. i, name = nm, score = (pos == 1) and 90 or 60 }
                if #out >= (cap or 4) then break end
            end
        end
        return out
    end,
    open = function(e)
        local idx = tonumber(string.match(tostring(e.id or ""), "^enav:(%d+)"))
        local sub = idx and EXPLORE_NAV[idx] and EXPLORE_NAV[idx][2]
        if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Explore") end
        local function go(n)
            local EG = ns.ExploreModule
            if EG and EG.built then
                if sub and type(EG.ShowSub) == "function" then pcall(EG.ShowSub, sub) end
                return
            end
            if n < 40 and C_Timer and C_Timer.After then
                C_Timer.After(0.25, function() go(n + 1) end)
            end
        end
        go(0)
    end,
})

local function openItemSearch(itemID, itemName)
    if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "QuestSearch") end
    local tries = 0
    local function tick()
        tries = tries + 1
        local QS = ns.QuestSearchModule
        if QS and QS.page and type(QS.OpenAt) == "function" then
            pcall(QS.OpenAt, itemID, "item", itemName)
            return
        end
        if tries < 60 and C_Timer and type(C_Timer.After) == "function" then
            C_Timer.After(0.25, tick)
        end
    end
    tick()
end

local function vendorRows(itemID)
    local LDB = ns.LocalQuestDB
    if type(LDB) ~= "table" then return nil end
    local vendors = LDB.QueryItemSingle(itemID, "vendors")
    if type(vendors) ~= "table" or #vendors == 0 then return nil end
    local rows = {}
    for i = 1, #vendors do
        local vid = tonumber(vendors[i])
        if vid then
            local vname = LDB.QueryNPCSingle(vid, "name")
            local sp = LDB.QueryNPCSingle(vid, "spawns")
            local zone, vx, vy
            if type(sp) == "table" then
                for z, pts in pairs(sp) do
                    zone = tonumber(z)
                    local p = type(pts) == "table" and pts[1] or nil
                    if p then vx, vy = p[1], p[2] end
                    break
                end
            end
            if type(vname) == "string" and vname ~= "" and zone and vx and vy then
                rows[#rows + 1] = { id = vid, name = vname, zone = zone, x = vx, y = vy }
            end
        end
    end
    if #rows == 0 then return nil end
    return rows
end

T.RegisterProvider({
    key = "vendorsell",
    label = L["商人"],
    cap = 4,
    prio = 2,
    target = L["物品"],
    search = function(q, cap)
        local qs = tostring(q or "")
        local geo = ns.DFGeo
        local LDB = ns.LocalQuestDB
        if qs == "" or type(geo) ~= "table" or type(LDB) ~= "table" or type(LDB.ScanKind) ~= "function" then
            return {}
        end
        local items = LDB.ScanKind("item", qs, 6)
        if type(items) ~= "table" or #items == 0 then return {} end
        local ctx = type(geo.GeoPlayer) == "function" and geo.GeoPlayer() or nil
        local out, seen = {}, {}
        local want = tonumber(cap) or 4
        local used = 0
        for i = 1, #items do
            if used >= 2 then break end
            local it = items[i]
            local iid = type(it) == "table" and tonumber(it.id) or nil
            local inm = type(it) == "table" and tostring(it.name or "") or ""
            if iid and inm ~= "" then
                local rows = vendorRows(iid)
                if rows then
                    used = used + 1
                    if type(geo.VendorOrder) == "function" then pcall(geo.VendorOrder, rows, ctx) end
                    local take = math.min(#rows, 2)
                    for j = 1, take do
                        local r = rows[j]
                        local key = tostring(iid) .. "|" .. tostring(r.id)
                        if not seen[key] then
                            seen[key] = true
                            local zn = type(geo.AreaName) == "function" and geo.AreaName(r.zone) or nil
                            local dist
                            if type(geo.GeoDistText) == "function" then
                                local okd, dtxt = pcall(geo.GeoDistText, r.geoDist)
                                if okd and dtxt then dist = tostring(dtxt) end
                            end
                            local openID, openName = iid, inm
                            out[#out + 1] = {
                                id = key,
                                name = inm .. " · " .. tostring(r.name),
                                dist = dist,
                                score = ((string.lower(inm) == string.lower(qs)) and 96 or 90) - (j - 1),
                                target = zn or L["物品"],
                                open = function() openItemSearch(openID, openName) end,
                            }
                        end
                    end
                end
            end
        end
        local res = {}
        for i = 1, math.min(#out, want) do res[i] = out[i] end
        return res
    end,
})

local function openNpcSearch(npcID, npcName)
    if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "QuestSearch") end
    local tries = 0
    local function tick()
        tries = tries + 1
        local QS = ns.QuestSearchModule
        if QS and QS.page and type(QS.OpenAt) == "function" then
            pcall(QS.OpenAt, npcID, "npc", npcName)
            return
        end
        if tries < 60 and C_Timer and type(C_Timer.After) == "function" then
            C_Timer.After(0.25, tick)
        end
    end
    tick()
end

local function itemNameOf(itemID)
    local LDB = ns.LocalQuestDB
    if type(LDB) ~= "table" then return nil end
    local ok, nm = pcall(LDB.QueryItemSingle, itemID, "name")
    if ok and type(nm) == "string" and nm ~= "" then return nm end
    return nil
end

local function openZoneSearch(zoneKey, zoneName)
    if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "QuestSearch") end
    local tries = 0
    local function tick()
        tries = tries + 1
        local QS = ns.QuestSearchModule
        if QS and QS.page and type(QS.OpenAt) == "function" then
            pcall(QS.OpenAt, zoneKey, "zone", zoneName)
            return
        end
        if tries < 60 and C_Timer and type(C_Timer.After) == "function" then
            C_Timer.After(0.25, tick)
        end
    end
    tick()
end

T.RegisterProvider({
    key = "zone",
    label = L["区域"],
    cap = 4,
    prio = 1,
    target = L["搜索页"],
    search = function(q, cap)
        local QS = ns.QuestSearchModule
        local MRX = ns.DFGeo
        if not (QS and type(QS.ZoneAllKeys) == "function") then return {} end
        if not (MRX and type(MRX.ZoneName) == "function" and type(MRX.ZoneDecode) == "function") then return {} end
        local ql = string.lower(tostring(q or ""))
        if ql == "" then return {} end
        local keys = QS.ZoneAllKeys()
        local seen, hits = {}, {}
        for i = 1, #keys do
            local key = keys[i]
            local zk = MRX.ZoneDecode(key)
            if zk ~= "inst" then
                local nm = MRX.ZoneName(key)
                if type(nm) == "string" and nm ~= "" and not seen[nm] then
                    local ln = string.lower(nm)
                    local pos = string.find(ln, ql, 1, true)
                    if pos then
                        seen[nm] = true
                        local sc
                        if ln == ql then
                            sc = 99
                        elseif pos == 1 then
                            sc = 96
                        else
                            sc = 72
                        end
                        hits[#hits + 1] = { key = key, name = nm, score = sc }
                    end
                end
            end
        end
        table.sort(hits, function(a, b)
            if a.score ~= b.score then return a.score > b.score end
            if #a.name ~= #b.name then return #a.name < #b.name end
            return a.name < b.name
        end)
        local out = {}
        for i = 1, math.min(#hits, tonumber(cap) or 4) do
            local r = hits[i]
            out[#out + 1] = {
                id = r.key, name = r.name, score = r.score, sub = L["区域"], target = L["搜索页"],
                open = function() openZoneSearch(r.key, r.name) end,
            }
        end
        return out
    end,
})

T.RegisterProvider({
    key = "classtrainer",
    label = L["职业训练师"],
    cap = 6,
    prio = 2,
    target = L["NPC"],
    search = function(q, cap)
        local QS = ns.QuestSearchModule
        if not (QS and type(QS.TrainerQuery) == "function") then return {} end
        local cls = QS.TrainerQuery(q)
        if not cls then return {} end
        local rows = QS.ClassTrainerRows(cls)
        if type(rows) ~= "table" or #rows == 0 then return {} end
        local geo = ns.DFGeo
        local label
        if type(QS.ClassDisplayName) == "function" then
            local cn = QS.ClassDisplayName(cls)
            if cn then label = string.format(L["%s训练师"], cn) end
        end
        local out = {}
        for i = 1, math.min(#rows, tonumber(cap) or 6) do
            local r = rows[i]
            local zn = (type(geo) == "table" and type(geo.AreaName) == "function") and geo.AreaName(r.zone) or nil
            local dist
            if type(geo) == "table" and type(geo.GeoDistText) == "function" then
                local okd, dtxt = pcall(geo.GeoDistText, r.geoDist)
                if okd and dtxt then dist = tostring(dtxt) end
            end
            out[#out + 1] = {
                id = r.id, name = tostring(r.name), dist = dist, sub = label, score = 97 - (i - 1), target = zn or L["NPC"],
                open = function() openNpcSearch(r.id, r.name) end,
            }
        end
        return out
    end,
})

T.RegisterProvider({
    key = "proftrainer",
    label = L["专业训练师"],
    cap = 6,
    prio = 2,
    target = L["NPC"],
    search = function(q, cap)
        local QS = ns.QuestSearchModule
        if not (QS and type(QS.ProfTrainerQuery) == "function") then return {} end
        local slugs = QS.ProfTrainerQuery(q)
        if not slugs then return {} end
        local rows = QS.ProfTrainerRows(slugs)
        if type(rows) ~= "table" or #rows == 0 then return {} end
        local geo = ns.DFGeo
        local DS = ns.ProfDataStore
        local out = {}
        for i = 1, math.min(#rows, tonumber(cap) or 6) do
            local r = rows[i]
            local zn = (type(geo) == "table" and type(geo.AreaName) == "function") and geo.AreaName(r.zone) or nil
            local dist
            if type(geo) == "table" and type(geo.GeoDistText) == "function" then
                local okd, dtxt = pcall(geo.GeoDistText, r.geoDist)
                if okd and dtxt then dist = tostring(dtxt) end
            end
            local label = L["专业训练师"]
            if type(DS) == "table" and type(DS.ProfessionName) == "function" and r.slug then
                local okn, pnm = pcall(DS.ProfessionName, r.slug)
                if okn and type(pnm) == "string" and pnm ~= "" then
                    label = string.format(L["%s训练师"], pnm)
                end
            end
            out[#out + 1] = {
                id = r.id, name = tostring(r.name), dist = dist, sub = label, score = 96 - (i - 1), target = zn or L["NPC"],
                open = function() openNpcSearch(r.id, r.name) end,
            }
        end
        return out
    end,
})

T.RegisterProvider({
    key = "classmat",
    label = L["施法材料"],
    cap = 4,
    prio = 2,
    target = L["物品"],
    search = function(q, cap)
        local qs = string.lower(tostring(q or ""))
        if qs == "" then return {} end
        local hit = string.find(qs, "施法材料", 1, true) or qs == "材料"
            or string.find(qs, "法术材料", 1, true) or qs == "本职业材料"
            or string.find(qs, ns.TR("法术材料"), 1, true) or qs == ns.TR("本职业材料")
        if not hit then return {} end
        local QS = ns.QuestSearchModule
        if not (QS and type(QS.MaterialInfo) == "function") then return {} end
        local info = QS.MaterialInfo()
        local out = {}
        for i = 1, #info.rows do
            local r = info.rows[i]
            local nm = itemNameOf(r.id)
            if nm then
                out[#out + 1] = {
                    id = r.id, name = nm, score = 98, target = L["物品"],
                    open = function() openItemSearch(r.id, nm) end,
                }
            end
        end
        local res = {}
        for i = 1, math.min(#out, tonumber(cap) or 4) do res[i] = out[i] end
        return res
    end,
})

T.RegisterProvider({
    key = "matvendor",
    label = L["材料商人"],
    cap = 4,
    prio = 3,
    target = L["NPC"],
    search = function(q, cap)
        local qs = string.lower(tostring(q or ""))
        if qs == "" or not string.find(qs, "材料", 1, true) then return {} end
        local QS = ns.QuestSearchModule
        if not (QS and type(QS.MatVendorRows) == "function") then return {} end
        local geo = ns.DFGeo
        local rows = QS.MatVendorRows()
        if type(rows) ~= "table" or #rows == 0 then return {} end
        local out = {}
        for i = 1, math.min(#rows, tonumber(cap) or 4) do
            local r = rows[i]
            local zn = (type(geo) == "table" and type(geo.AreaName) == "function") and geo.AreaName(r.zone) or nil
            local dist
            if type(geo) == "table" and type(geo.GeoDistText) == "function" then
                local okd, dtxt = pcall(geo.GeoDistText, r.geoDist)
                if okd and dtxt then dist = tostring(dtxt) end
            end
            out[#out + 1] = {
                id = r.id, name = tostring(r.name), dist = dist, score = 96 - (i - 1), target = zn or L["NPC"],
                open = function() openNpcSearch(r.id, r.name) end,
            }
        end
        return out
    end,
})

