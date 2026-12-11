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

local function makeSearch(p, capDef)
    local ids, names = decode(p)
    if not ids then return nil end
    return function(q, cap)
        cap = cap or capDef or 8
        local ql = string.lower(tostring(q or ""))
        local out = {}
        if ql == "" then return out end
        for i = 1, #ids do
            local nm = names[i]
            if nm and nm ~= "" then
                local pos = string.find(string.lower(nm), ql, 1, true)
                if pos then
                    local sc
                    if pos == 1 then
                        if string.lower(nm) == ql then sc = 96 else sc = 86 end
                    else
                        sc = 58
                    end
                    out[#out + 1] = { id = ids[i], name = nm, score = sc }
                    if #out >= cap then break end
                end
            end
        end
        return out
    end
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
    local function slowSearch(q, cap)
        if not built then
            local sec = S[sKey]
            built = makeSearch(sec, sCap) or false
        end
        if not built then return {} end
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

local QA_PAGES = {
    reminders = { key = "reminders", target = L["设置·地图待办"] },
    globalsearch = { key = "globalsearch", target = L["设置·全局搜索"] },
}
local function openQAPage(targetKey)
    local SW = ns.SettingsWindow
    if not SW then return end
    if type(SW.Open) == "function" then pcall(SW.Open) end
    if type(SW.Select) == "function" then pcall(SW.Select, targetKey or "reminders") end
end

local QA = {
    { "如何打开悬浮窗", "reminders" },
    { "如何打开地图待办", "reminders" },
    { "如何打开小圆点", "reminders" },
    { "如何打开快捷图标", "reminders" },
    { "小圆点没了/地图待办没了/快捷图标没了", "reminders" },
    { "打开全局搜索/打开搜索/开启全局搜索/开启搜索/显示全局搜索/显示搜索条/搜索条怎么打开", "globalsearch" },
    { "搜索没了/搜索条没了/顶部搜索没了", "globalsearch" },
    { "关闭全局搜索/关闭搜索/关掉全局搜索/关掉搜索/隐藏全局搜索/隐藏搜索条/搜索条怎么关闭/不想显示搜索", "globalsearch" },
}
T.RegisterProvider({
    key = "qa",
    label = L["问答"],
    cap = 6,
    prio = 1,
    target = L["设置"],
    search = function(q, cap)
        local ql = string.lower(tostring(q or ""))
        local out = {}
        for i = 1, #QA do
            local nm = QA[i][1]
            local pos = string.find(string.lower(nm), ql, 1, true)
            if pos then
                local sc = (pos == 1) and ((string.lower(nm) == ql) and 100 or 90) or 60
                local page = QA[i][2]
                local tgt = (QA_PAGES[page] and QA_PAGES[page].target) or L["设置"]
                out[#out + 1] = { id = "qa:" .. i, name = nm, score = sc, target = tgt }
                if #out >= (cap or 6) then break end
            end
        end
        return out
    end,
    open = function(e)
        local idx = tonumber(string.match(tostring(e.id or ""), "^qa:(%d+)"))
        local page = idx and QA[idx] and QA[idx][2]
        openQAPage(page)
    end,
})

T.RegisterProvider({
    key = "settings",
    label = L["设置"],
    cap = 8,
    prio = 2,
    target = L["设置"],
    search = function(q, cap)
        local SW = ns.SettingsWindow
        if not (SW and type(SW.SearchSettings) == "function") then return {} end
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
            local nm = RAIDS[i]
            local pos = string.find(string.lower(nm), ql, 1, true)
            if pos then
                local sc = (pos == 1) and ((string.lower(nm) == ql) and 100 or 90) or 60
                out[#out + 1] = { id = "raid:" .. i, name = nm, score = sc }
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
            local nm = EXPLORE_NAV[i][1]
            local pos = string.find(string.lower(nm), ql, 1, true)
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

