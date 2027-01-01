local addonName, ns = ...

local ver = select(4, GetBuildInfo())
ns.version = ver
local function IsSupportedClient(v)
    if v >= 38000 and v < 40000 then return true end
    if v >= 16000 and v < 17000 then return true end
    if v >= 120000 and v < 130000 then return true end
    return false
end
ns.IsTitan = IsSupportedClient(ver)
ns.IsSupportedClient = IsSupportedClient
ns.IsForever = (ver >= 16000 and ver < 17000)
ns.IsRetail = (ver >= 120000 and ver < 130000)
ns.LoadForeverPages = ns.IsForever or ns.IsRetail
_G.DF_NS = ns

local escPending, escPendingSeen = {}, {}
local escFlushFrame
local function FlushPendingSpecialFrames()
    if type(UISpecialFrames) ~= "table" then return end
    if type(InCombatLockdown) == "function" and InCombatLockdown() then return end
    if escFlushFrame then escFlushFrame:UnregisterEvent("PLAYER_REGEN_ENABLED") end
    local names = escPending
    escPending, escPendingSeen = {}, {}
    for i = 1, #names do
        local name = names[i]
        local exists = false
        for j = 1, #UISpecialFrames do
            if UISpecialFrames[j] == name then exists = true break end
        end
        if not exists then table.insert(UISpecialFrames, name) end
    end
end

function ns.RegisterSpecialFrame(name)
    if type(name) ~= "string" or type(UISpecialFrames) ~= "table" then return end
    if type(InCombatLockdown) == "function" and InCombatLockdown() then
        if not escPendingSeen[name] then
            escPendingSeen[name] = true
            escPending[#escPending + 1] = name
        end
        if not escFlushFrame then
            escFlushFrame = CreateFrame("Frame")
            escFlushFrame:SetScript("OnEvent", FlushPendingSpecialFrames)
        end
        escFlushFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    for i = 1, #UISpecialFrames do
        if UISpecialFrames[i] == name then return end
    end
    table.insert(UISpecialFrames, name)
end

function ns.OpenWorldMapSafe(mapID)
    if mapID == nil then return false end
    local function OpenNow(id)
        if type(C_Map) == "table" and type(C_Map.OpenWorldMap) == "function" then
            pcall(C_Map.OpenWorldMap, id)
            return true
        end
        if type(OpenWorldMap) == "function" then
            pcall(OpenWorldMap, id)
            return true
        end
        return false
    end
    if type(InCombatLockdown) == "function" and InCombatLockdown() then
        local state = ns.__openMapState
        if not state then
            state = { frame = CreateFrame("Frame") }
            ns.__openMapState = state
            state.frame:SetScript("OnEvent", function(self)
                self:UnregisterEvent("PLAYER_REGEN_ENABLED")
                if type(InCombatLockdown) == "function" and InCombatLockdown() then
                    self:RegisterEvent("PLAYER_REGEN_ENABLED")
                    return
                end
                local id = state.pending
                state.pending = nil
                if id ~= nil and state.open then state.open(id) end
            end)
        end
        state.open = OpenNow
        state.pending = mapID
        state.frame:RegisterEvent("PLAYER_REGEN_ENABLED")
        return false
    end
    return OpenNow(mapID)
end

ns.VisualComp = ns.VisualComp or {}
ns.VisualComp.DEFAULTS = { gamma = 1.0, brightness = 50, contrast = 50 }
ns.VisualComp.K_SCALE = 0.0045
ns.VisualComp.active = false
ns.VisualComp.enabled = false
ns.VisualComp.gamma = 1.0
ns.VisualComp.brightness = 50
ns.VisualComp.contrast = 50
ns.VisualComp.g = 1.0
ns.VisualComp.b = 0
ns.VisualComp.k = 1
ns.VisualComp.warned = false
ns.VisualComp.localeApplied = false
ns.VisualComp.ready = false
ns.VisualComp.refreshFails = 0
ns.VisualComp.__refresh = ns.VisualComp.__refresh or {}

function ns.VisualComp.ReadCvar(name, def)
    local fn = _G.GetCVar or (C_CVar and C_CVar.GetCVar)
    if type(fn) == "function" then
        local ok, v = pcall(fn, name)
        if ok and v ~= nil then
            local n = tonumber(v)
            if n then return n end
        end
    end
    return def
end

function ns.VisualComp.Recalc()
    local VC = ns.VisualComp
    local d = VC.DEFAULTS
    local gamma = VC.ReadCvar("gamma", d.gamma)
    local brightness = VC.ReadCvar("brightness", d.brightness)
    local contrast = VC.ReadCvar("contrast", d.contrast)
    if gamma < 0.3 then gamma = 0.3 elseif gamma > 2.8 then gamma = 2.8 end
    if brightness < 0 then brightness = 0 elseif brightness > 100 then brightness = 100 end
    if contrast < 0 then contrast = 0 elseif contrast > 100 then contrast = 100 end
    VC.gamma, VC.brightness, VC.contrast = gamma, brightness, contrast
    VC.g = gamma
    VC.b = (brightness - 50) / 200
    VC.k = 1 + (contrast - 50) * VC.K_SCALE
    VC.active = VC.enabled and (math.abs(gamma - 1.0) > 0.0005 or math.abs(brightness - 50) > 0.0005 or math.abs(contrast - 50) > 0.0005)
    return VC.active
end

function ns.VisualComp.Changed()
    local VC = ns.VisualComp
    local d = VC.DEFAULTS
    local gamma = VC.ReadCvar("gamma", d.gamma)
    local brightness = VC.ReadCvar("brightness", d.brightness)
    local contrast = VC.ReadCvar("contrast", d.contrast)
    return math.abs(gamma - VC.gamma) > 0.0005 or math.abs(brightness - VC.brightness) > 0.0005 or math.abs(contrast - VC.contrast) > 0.0005
end

function ns.VisualComp.Channel(v)
    local VC = ns.VisualComp
    if not VC.active then return v end
    if type(v) ~= "number" then return v end
    if v <= 0 then return 0 end
    if v >= 1 then return 1 end
    local y = v ^ VC.g
    local x = (y - 0.5 - VC.b) / VC.k + 0.5
    if x < 0 then return 0 end
    if x > 1 then return 1 end
    return x
end

function ns.VisualComp.RGB(r, g, b, a)
    local VC = ns.VisualComp
    if not VC.active then
        if a ~= nil then return r, g, b, a end
        return r, g, b
    end
    local r2, g2, b2 = VC.Channel(r), VC.Channel(g), VC.Channel(b)
    if a ~= nil then return r2, g2, b2, a end
    return r2, g2, b2
end

function ns.VisualComp.AddLine(tip, text, r, g, b, wrap)
    local VC = ns.VisualComp
    local cr, cg, cb = VC.RGB(r, g, b)
    return tip.AddLine(tip, text, cr, cg, cb, wrap)
end

function ns.VisualComp.AddDoubleLine(tip, left, right, r1, g1, b1, r2, g2, b2)
    local VC = ns.VisualComp
    local ar, ag, ab = VC.RGB(r1, g1, b1)
    local br, bg, bb = VC.RGB(r2, g2, b2)
    return tip.AddDoubleLine(tip, left, right, ar, ag, ab, br, bg, bb)
end

function ns.VisualComp.Hex6(r, g, b)
    local VC = ns.VisualComp
    local rr, gg, bb = r, g, b
    if VC.active then rr, gg, bb = VC.Channel(r), VC.Channel(g), VC.Channel(b) end
    local function h(v)
        local n = math.floor((tonumber(v) or 0) * 255 + 0.5)
        if n < 0 then n = 0 elseif n > 255 then n = 255 end
        return string.format("%02x", n)
    end
    return h(rr) .. h(gg) .. h(bb)
end

function ns.VisualComp.Code(hex)
    local VC = ns.VisualComp
    if type(hex) ~= "string" then return "|cff" .. tostring(hex) end
    if not VC.active then return "|cff" .. hex end
    local r = tonumber(hex:sub(1, 2), 16)
    local g = tonumber(hex:sub(3, 4), 16)
    local b = tonumber(hex:sub(5, 6), 16)
    if not (r and g and b) then return "|cff" .. hex end
    return "|cff" .. VC.Hex6(r / 255, g / 255, b / 255)
end

function ns.VisualComp.CodeRGB(r, g, b)
    return "|cff" .. ns.VisualComp.Hex6(r, g, b)
end

function ns.VisualComp.HexFromHex(hex)
    if type(hex) ~= "string" then return hex end
    local r = tonumber(hex:sub(1, 2), 16)
    local g = tonumber(hex:sub(3, 4), 16)
    local b = tonumber(hex:sub(5, 6), 16)
    if not (r and g and b) then return hex end
    return ns.VisualComp.Hex6(r / 255, g / 255, b / 255)
end

function ns.VisualComp.Text(s)
    if type(s) ~= "string" or not ns.VisualComp.active then return s end
    if not s:find("|c", 1, true) then return s end
    return (s:gsub("|[cC][fF][fF](%x%x%x%x%x%x)", function(h) return ns.VisualComp.Code(h) end))
end

function ns.VisualComp.SettingOn()
    local db = DungeonsForeverDB
    return type(db) == "table" and type(db.libHUI) == "table" and db.libHUI.colorComp == true
end

function ns.VisualComp.OnRefresh(fn)
    if type(fn) ~= "function" or ns.VisualComp.ready then return end
    local list = ns.VisualComp.__refresh
    list[#list + 1] = fn
end

function ns.VisualComp.ApplyLocale()
    local VC = ns.VisualComp
    if VC.localeApplied or not VC.active then return end
    VC.localeApplied = true
    if type(ns.L) ~= "table" then return end
    for k, v in pairs(ns.L) do
        if type(v) == "string" then
            local nv = VC.Text(v)
            if nv ~= v then ns.L[k] = nv end
        end
    end
end

function ns.VisualComp.ApplyEnabled()
    local VC = ns.VisualComp
    VC.enabled = VC.SettingOn()
    VC.Recalc()
    VC.ApplyLocale()
    VC.warned = false
    return VC.active
end

function ns.VisualComp.RunRefresh()
    local VC = ns.VisualComp
    if VC.ready then return end
    VC.ready = true
    local list = VC.__refresh
    local fails, firstErr = 0, nil
    for i = 1, #list do
        local ok, err = pcall(list[i])
        if not ok then
            fails = fails + 1
            if not firstErr then firstErr = tostring(err) end
        end
    end
    VC.refreshFails = fails
    VC.refreshErr = firstErr
end

ns.VisualComp.Recalc()
ns.VisualComp.ApplyLocale()

do
    local ev = CreateFrame("Frame")
    ev:RegisterEvent("CVAR_UPDATE")
    ev:SetScript("OnEvent", function(_, _, name)
        if name ~= "gamma" and name ~= "brightness" and name ~= "contrast" then return end
        if ns.VisualComp.enabled and ns.VisualComp.Changed() and not ns.VisualComp.warned then
            ns.VisualComp.warned = true
            local msg = ns.TR("DungeonsForever: 画面设置已变化，输入 /reload 后插件将按设计原色显示。")
            if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
                DEFAULT_CHAT_FRAME:AddMessage(msg)
            elseif type(print) == "function" then
                print(msg)
            end
        end
    end)
end

ns.huiTheme = "hui"

ns.CONTENT_TOP = 46
ns.UpdateVer = "2.1.90"

ns.SET_ICON = "Interface\\AddOns\\DungeonsForever\\Media\\textures\\DF_Settings"
ns.SET_ICON_IDLE = { 0.55, 0.62, 0.70 }
ns.SET_ICON_ON = { 1, 1, 1 }
ns.SET_ICON_ACT = { 1, 0.84, 0 }
ns.SORT_UP = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\NAV\\SortUp"
ns.SORT_DN = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\NAV\\SortDown"
ns.SORT_RATIO = 1.3
ns.SORT_DIM = { 0.34, 0.36, 0.40 }

function ns.SortArrowAccent()
    local a = ns.hui and ns.hui.ACCENT
    if a then return a[1], a[2], a[3] end
    return 0x46 / 255, 0xbf / 255, 0x72 / 255
end

ns.EvtPool = ns.EvtPool or {}

ns.MODULES = {
    { key = "Professions", addon = "DungeonsForeverProf",    sv = "DungeonsForeverProfDB",    legacy = { "prof", "profAudit" }, movedKey = "profMoved", label = "专业", probe = "ProfModule" },
    { key = "Gear",        addon = "DungeonsForeverGear",    sv = "DungeonsForeverGearDB",    legacy = { "gear", "bis", "wishlist" }, label = "装备库", tabs = { "Gear", "Bis" }, probe = "GearModule" },
    { key = "Tier",        addon = "DungeonsForeverClass",   sv = "DungeonsForeverClassDB",   legacy = { "tier", "talent", "talentSim" }, label = "职业指南", probe = "TierModule" },
    { key = "Explore",     addon = "DungeonsForeverExplore", sv = "DungeonsForeverExploreDB", legacy = { "explore" }, label = "探索", tabs = { "Explore", "Collections" }, probe = "ExploreModule" },
    { key = "Factions",    addon = "DungeonsForeverFaction", sv = "DungeonsForeverFactionDB", legacy = { "factions" }, label = "声望", probe = "FactionModule" },
    { key = "PvP",         addon = "DungeonsForeverPvP",     sv = nil, legacy = nil, label = "PvP", probe = "PvPModule" },
    { key = "Spell",       addon = "DungeonsForeverSpell",   sv = "DungeonsForeverSpellDB", legacy = nil, label = "技能书", probe = "NativeSpellBook" },
    { key = "QuestSearch", addon = "DungeonsForeverSearch",  sv = nil, legacy = nil, label = "搜索", probe = "QuestSearchModule" },
}

ns.MODULE_BY_TAB = {}
ns.MODULE_BY_ADDON = {}
for _, m in ipairs(ns.MODULES) do
    m.tabs = m.tabs or { m.key }
    for _, t in ipairs(m.tabs) do ns.MODULE_BY_TAB[t] = m end
    ns.MODULE_BY_ADDON[m.addon] = m
end

function ns.AddonLoaded(name)
    if type(C_AddOns) == "table" and C_AddOns.IsAddOnLoaded then
        return C_AddOns.IsAddOnLoaded(name) and true or false
    end
    if type(IsAddOnLoaded) == "function" then
        local ok, a = pcall(IsAddOnLoaded, name)
        if ok then return a == true or a == 1 end
    end
    return false
end

function ns.QuestieOn()
    if not (ns.AddonLoaded("Questie") and ns.AddonLoaded("QuestieDB")) then return false end
    local ql = _G.QuestieLoader
    local m = type(ql) == "table" and ql._modules
    return type(m) == "table" and type(m.QuestieDB) == "table"
end

function ns.ModuleGateOK(tabKey)
    local m = ns.MODULE_BY_TAB[tabKey]
    if not m or not m.gate then return true end
    if m.gate == "questie" then return ns.QuestieOn() end
    return true
end

function ns.ModuleOn(tabKey)
    local m = ns.MODULE_BY_TAB[tabKey]
    if not m then return true end
    if not ns.ModuleGateOK(tabKey) then return false end
    if m.probe and ns[m.probe] ~= nil then return true end
    return ns.AddonLoaded(m.addon)
end

function ns.QuestSearchDownText()
    local L = ns.L
    if not ns.AddonLoaded("DungeonsForeverSearch") then
        return L["无法跳转到搜索：搜索模块（DungeonsForeverSearch）未启用，请在插件列表中启用后再试"]
    end
    return L["搜索模块未启用，暂时无法跳转"]
end

function ns.NotifySearchDown()
    local t = ns.QuestSearchDownText()
    if ns.ShowTopToast then ns.ShowTopToast(t) end
    return t
end

function ns.ModuleDesc(tabKey)
    return ns.MODULE_BY_TAB[tabKey]
end

function ns.ModuleWant(m)
    if type(m) ~= "table" then return false end
    if m.key == "Spell" then
        local ui = ns.DB and ns.DB().ui
        return not (ui and ui.spellEnh == false)
    end
    local tabs = ns.QuickCfg().tabs
    for _, t in ipairs(m.tabs) do
        if tabs[t] ~= false then return true end
    end
    return false
end

local function DB()
    DungeonsForeverDB = DungeonsForeverDB or {}
    DungeonsForeverDB.ui = DungeonsForeverDB.ui or {}
    local db = DungeonsForeverDB
    if db.svVersion ~= 3 then
        db.openPerf = nil
        db.memProbe = nil
        db.memMarks = nil
        local prof = db.prof
        if type(prof) == "table" then
            prof.planSnap = nil
            prof.planPrev = nil
            local track = prof.track
            if type(track) == "table" then
                for _, c in pairs(track) do
                    if type(c) == "table" then
                        c.seen = nil
                        c.order = nil
                    end
                end
            end
        end
        db.svVersion = 3
    end
    for _, m in ipairs(ns.MODULES) do
        if m.sv and m.legacy then
            local mk = m.movedKey or (m.sv .. "Moved")
            local newdb = _G[m.sv]
            if db[mk] and ns.ModuleDBKeys and ns.ModuleDBKeys(m.sv, m.legacy) and type(newdb) == "table" then
                local safe = true
                for i = 1, #m.legacy do
                    local lk = m.legacy[i]
                    local old = db[lk]
                    if old ~= nil then
                        local nw = newdb[lk]
                        if type(old) == "table" then
                            if type(nw) ~= "table" then safe = false break end
                            for sub in pairs(old) do
                                if nw[sub] == nil then safe = false break end
                            end
                        elseif nw == nil then
                            safe = false
                        end
                    end
                    if not safe then break end
                end
                if safe then
                    for i = 1, #m.legacy do db[m.legacy[i]] = nil end
                end
            end
        end
    end
    return db
end
ns.DB = DB

ns.options = ns.options or {}
if ns.options.buttonSound == nil then ns.options.buttonSound = true end

ns.QUICK_VER = 1
ns.QUICK_GROUPS = { "raid", "dungeon", "prof", "explore", "tier" }
ns.QUICK_EXPLORE = { "books", "bag" }
ns.QUICK_TIER = { "class", "bis", "prep", "look", "raidcons" }
ns.QUICK_RAID = { "深穴", "海加尔峰", "奥妮克希亚的巢穴" }
ns.QUICK_TABS = { "Dungeons", "Raids", "Professions", "Explore", "Collections", "Factions", "Bis", "Tier", "PvP", "Gear", "QuestSearch" }

local QUICK_EXPLORE_SET = {}
for _, k in ipairs(ns.QUICK_EXPLORE) do QUICK_EXPLORE_SET[k] = true end
local QUICK_TIER_SET = {}
for _, k in ipairs(ns.QUICK_TIER) do QUICK_TIER_SET[k] = true end
local QUICK_RAID_SET = {}
for _, k in ipairs(ns.QUICK_RAID) do QUICK_RAID_SET[k] = true end

function ns.IsRaidMap(id)
    if type(id) ~= "string" then return false end
    local e = ns.DungeonEntry and ns.DungeonEntry[id]
    if type(e) == "table" and e[5] == true then return true end
    local rd = ns.RaidModule and ns.RaidModule.DETAILS
    if type(rd) == "table" then
        for _, rec in pairs(rd) do
            if type(rec) == "table" and rec.id == id then return true end
        end
    end
    return false
end

function ns.WorldEntryPoints(id)
    local e = ns.DungeonEntry and ns.DungeonEntry[id]
    if type(e) ~= "table" or type(e[1]) ~= "number" or type(e[2]) ~= "number" or type(e[3]) ~= "number" then return nil end
    local raid = (e[5] == true) or ns.IsRaidMap(id)
    local out = { { e[1], e[2], e[3], e[4], raid } }
    local route = ns.DungeonEntryRoute and ns.DungeonEntryRoute[id]
    if type(route) == "table" then
        for i = 1, #route do
            local p = route[i]
            if type(p) == "table" and p[6] == true and type(p[1]) == "number"
                and type(p[2]) == "number" and type(p[3]) == "number" then
                out[#out + 1] = { p[1], p[2], p[3], p[4], raid }
            end
        end
    end
    return out
end

function ns.QuickCfg()
    local ui = DB().ui
    local q = ui.quick
    if type(q) ~= "table" or q.ver ~= ns.QUICK_VER then
        q = { ver = ns.QUICK_VER }
        ui.quick = q
    end
    if q.on == nil then q.on = true end
    if type(q.groups) ~= "table" then q.groups = {} end
    for _, k in ipairs(ns.QUICK_GROUPS) do
        if q.groups[k] == nil then q.groups[k] = (k ~= "explore") end
    end
    if q.exploreDefaultFixed ~= true then
        if type(q.groups) ~= "table" then q.groups = {} end
        q.groups.explore = false
        q.exploreDefaultFixed = true
    end
    if q.profMode ~= "all" then q.profMode = "learned" end
    if q.profCrate == nil then q.profCrate = true end
    if type(q.expl) ~= "table" then q.expl = {} end
    for _, k in ipairs(ns.QUICK_EXPLORE) do
        if q.expl[k] == nil then q.expl[k] = true end
    end
    for k in pairs(q.expl) do
        if not QUICK_EXPLORE_SET[k] then q.expl[k] = nil end
    end
    if type(q.tier) ~= "table" then q.tier = {} end
    for _, k in ipairs(ns.QUICK_TIER) do
        if q.tier[k] == nil then q.tier[k] = true end
    end
    for k in pairs(q.tier) do
        if not QUICK_TIER_SET[k] then q.tier[k] = nil end
    end
    if type(q.tabs) ~= "table" then q.tabs = {} end
    for _, k in ipairs(ns.QUICK_TABS) do
        if q.tabs[k] == nil then q.tabs[k] = true end
    end
    if type(q.raid) ~= "table" then q.raid = {} end
    for _, k in ipairs(ns.QUICK_RAID) do
        if q.raid[k] == nil then q.raid[k] = true end
    end
    for k in pairs(q.raid) do
        if not QUICK_RAID_SET[k] then q.raid[k] = nil end
    end
    return q
end

function ns.RaidCustom()
    local q = ns.QuickCfg()
    q.raidCustomList = q.raidCustomList or {}
    return q.raidCustomList
end

function ns.RaidCustomSet(name, on)
    local list = ns.RaidCustom()
    for i = #list, 1, -1 do
        if list[i] == name then table.remove(list, i) end
    end
    if on then list[#list + 1] = name end
end

function ns.SpellTabsTaken()
    local NB = ns.NativeSpellBook
    if NB and NB.OthersOccupied then
        return NB.OthersOccupied() and true or false
    end
    return false
end

function ns.SpellEnhOn()
    if ns.SpellTabsTaken() then return false end
    local v = DB().ui.spellEnh
    if v == nil then return true end
    return v == true
end

function ns.ProfModuleOn()
    return ns.QuickCfg().tabs.Professions ~= false
end

function ns.SetProfModule(on)
    ns.QuickCfg().tabs.Professions = on and true or false
end

local initsDrained = false

function ns.EnsureProfAPI(noLoad)
    if type(ns.ProfAPI) == "table" then return ns.ProfAPI end
    if noLoad then return nil end
    if ns.AddonLoaded and ns.AddonLoaded("DungeonsForeverProf") then
        return type(ns.ProfAPI) == "table" and ns.ProfAPI or nil
    end
    local m = ns.MODULE_BY_ADDON and ns.MODULE_BY_ADDON["DungeonsForeverProf"]
    if m and type(ns.ModuleWant) == "function" and not ns.ModuleWant(m) then
        return nil
    end
    if type(C_AddOns) == "table" and C_AddOns.GetAddOnEnableState then
        local ok, state = pcall(C_AddOns.GetAddOnEnableState, "DungeonsForeverProf")
        if ok and state == 0 then return nil end
    end
    local sink, prevSink
    if initsDrained then
        sink = {}
        prevSink = rawget(ns, "__inits")
        ns.__inits = sink
    end
    if type(C_AddOns) == "table" and C_AddOns.LoadAddOn then
        pcall(C_AddOns.LoadAddOn, "DungeonsForeverProf")
    elseif type(LoadAddOn) == "function" then
        pcall(LoadAddOn, "DungeonsForeverProf")
    end
    if sink then
        ns.__inits = prevSink
        for _, fn in ipairs(sink) do
            local ok, err = xpcall(fn, function(e)
                return tostring(e) .. "\n" .. (debugstack and debugstack(2) or "")
            end)
            if not ok then
                print((_G.DF_NS.VisualComp.Code("ff5040") .. ns.TR("[无限副本手册] 专业模块懒加载初始化出错（已跳过）：|r\n")) .. tostring(err))
            end
        end
    end
    return type(ns.ProfAPI) == "table" and ns.ProfAPI or nil
end

function ns.TalentEnhOn()
    local v = DB().ui.talentEnh
    if v == nil then return true end
    return v == true
end

function ns.SetTalentEnh(on)
    DB().ui.talentEnh = on and true or false
    if ns.ConfirmReload and ns.AddonLoaded and ns.AddonLoaded("DungeonsForeverClass") then
        ns.ConfirmReload(on and ns.L["「天赋页增强」已开启，重载界面后生效"]
            or ns.L["「天赋页增强」已关闭，重载后生效"])
    end
end

function ns.LegacyEnhOn()
    local v = DB().ui.legacyEnh
    if v == nil then return true end
    return v == true
end

function ns.SetLegacyEnh(on)
    DB().ui.legacyEnh = on and true or false
    local LP = ns.LegacyPage
    if LP and LP.ApplyToggle then LP.ApplyToggle(on and true or false) end
    if ns.ConfirmReload and ns.AddonLoaded and ns.AddonLoaded("DungeonsForeverClass") then
        ns.ConfirmReload(on and ns.L["「传承点增强」已开启，重载界面后生效"]
            or ns.L["「传承点增强」已关闭，重载后生效"])
    end
end

function ns.ConfirmReload(msg)
    if not StaticPopupDialogs["DF_RELOAD_REQUIRED"] then
        StaticPopupDialogs["DF_RELOAD_REQUIRED"] = {
            text = "%s",
            button1 = ns.L["立即重载"],
            button2 = ns.L["稍后"],
            OnAccept = function()
                if ReloadUI then pcall(ReloadUI) end
            end,
            timeout = 0,
            whileDead = true,
            hideOnEscape = true,
            preferredIndex = 3,
        }
    end
    StaticPopup_Show("DF_RELOAD_REQUIRED", msg)
    for i = 1, 4 do
        local f = _G["StaticPopup" .. i]
        if f and f:IsShown() and f.which == "DF_RELOAD_REQUIRED" then
            f:SetFrameStrata("FULLSCREEN_DIALOG")
            f:ClearAllPoints()
            f:SetPoint("CENTER", UIParent, "CENTER", 0, 60)
        end
    end
end

function ns.SetSpellEnh(on)
    if on and ns.SpellTabsTaken() then on = false end
    DB().ui.spellEnh = on and true or false
    if ns.NativeSpellBook and ns.NativeSpellBook.SetEnabled then
        ns.NativeSpellBook.SetEnabled(on and true or false)
    end
end

function ns.MapEntryOn()
    local v = DB().ui.mapEntry
    if v == nil then return true end
    return v == true
end

function ns.SetMapEntry(on)
    DB().ui.mapEntry = on and true or false
    local W = ns.MapWorldModule
    if W and W.ApplyEntryToggle then W.ApplyEntryToggle() end
    if on and ns.WarnGamepadMap then pcall(ns.WarnGamepadMap) end
end

function ns.MapEntrySize()
    local v = tonumber(DB().ui.mapEntrySize)
    if not v then v = 22 end
    v = math.floor(v + 0.5)
    if v < 12 then v = 12 end
    if v > 48 then v = 48 end
    return v
end

function ns.SetMapEntrySize(v)
    v = tonumber(v)
    if not v then v = 22 end
    v = math.floor(v + 0.5)
    if v < 12 then v = 12 end
    if v > 48 then v = 48 end
    DB().ui.mapEntrySize = (v == 22) and nil or v
    local W = ns.MapWorldModule
    if W and W.ResetPins then pcall(W.ResetPins) end
end

function ns.InstanceMapOn()
    local v = DB().ui.instanceMap
    if v == nil then return true end
    return v == true
end

function ns.SetInstanceMap(on)
    DB().ui.instanceMap = on and true or false
    local W = ns.MapWorldModule
    if W and W.ApplyEntryToggle then W.ApplyEntryToggle() end
end

function ns.AHScanOn()
    local v = DB().ui.ahScan
    if v == nil then return true end
    return v == true
end

function ns.SetAHScan(on)
    DB().ui.ahScan = on and true or false
    local S = ns.ProfAuctionScanner
    if type(S) == "table" and type(S.ApplyScanEnabled) == "function" then
        pcall(S.ApplyScanEnabled)
    end
end

function ns.TradePriceOn()
    local v = DB().ui.tradePriceCard
    if v == nil then return false end
    return v == true
end

function ns.SetTradePrice(on)
    DB().ui.tradePriceCard = on and true or false
    local T = ns.ProfTradePrice
    if type(T) == "table" and type(T.ApplyEnabled) == "function" then
        pcall(T.ApplyEnabled)
    end
end

function ns.TradeMatPriceOn()
    local v = DB().ui.tradeMatPrice
    if v == nil then return false end
    return v == true
end

function ns.SetTradeMatPrice(on)
    DB().ui.tradeMatPrice = on and true or false
    local T = ns.ProfTradePrice
    if type(T) == "table" and type(T.ApplyEnabled) == "function" then
        pcall(T.ApplyEnabled)
    end
end

function ns.CraftTimeOn()
    local v = DB().ui.craftTimeHint
    if v == nil then return true end
    return v == true
end

function ns.SetCraftTime(on)
    DB().ui.craftTimeHint = on and true or false
    local T = ns.ProfTradePrice
    if type(T) == "table" and type(T.ApplyEnabled) == "function" then
        pcall(T.ApplyEnabled)
    end
end

local gpWarnFrame

local function BuildGpWarn()
    if gpWarnFrame then return gpWarnFrame end
    local shade = CreateFrame("Button", "DungeonsForeverGamepadWarn", UIParent)
    shade:SetAllPoints(UIParent)
    shade:SetFrameStrata("FULLSCREEN_DIALOG")
    shade:EnableMouse(true)
    local dim = shade:CreateTexture(nil, "BACKGROUND")
    dim:SetAllPoints()
    dim:SetColorTexture(0, 0, 0, 0.55)

    local card = CreateFrame("Frame", nil, shade, "BackdropTemplate")
    card:SetSize(340, 190)
    card:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
    card:SetFrameLevel(shade:GetFrameLevel() + 2)
    card:EnableMouse(true)
    if ns.hui and ns.hui.SkinPopup then
        pcall(ns.hui.SkinPopup, card, 10, nil, ns.hui.layer and ns.hui.layer.L0)
    else
        card:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        card:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0x0A / 255, 0x0C / 255, 0x10 / 255, 1))
    end
    if ns.hui and ns.hui.SkinShadow then pcall(ns.hui.SkinShadow, card) end

    local title = card:CreateFontString(nil, "OVERLAY")
    title:SetFont(ns.FONT, 15, "")
    title:SetPoint("TOPLEFT", card, "TOPLEFT", 16, -14)
    title:SetText(ns.L["手柄模式提醒"])
    title:SetTextColor(_G.DF_NS.VisualComp.RGB(0.95, 0.96, 0.98))

    local body = card:CreateFontString(nil, "OVERLAY")
    body:SetFont(ns.FONT, 12, "")
    body:SetPoint("TOPLEFT", card, "TOPLEFT", 16, -40)
    body:SetPoint("TOPRIGHT", card, "TOPRIGHT", -16, -40)
    body:SetJustifyH("LEFT")
    body:SetText(ns.L["检测到手柄模式，而「启用副本入口图钉」正开着。它会在世界地图上接管地图与任务面板，手柄操作可能失灵，建议关闭。"])
    body:SetTextColor(_G.DF_NS.VisualComp.RGB(0.80, 0.82, 0.86))

    local function Close()
        shade:Hide()
    end

    local bt1 = ns.CreateButton(card)
    bt1:SetSize(140, 26)
    bt1:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 16, 38)
    bt1:SetText(ns.L["关闭副本入口图钉"])
    bt1:SetScript("OnClick", function()
        ns.PlaySound(1)
        Close()
        ns.SetMapEntry(false)
        if ns.SyncZoneHintCard then pcall(ns.SyncZoneHintCard) end
    end)

    local bt2 = ns.CreateButton(card)
    bt2:SetSize(140, 26)
    bt2:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -16, 38)
    bt2:SetText(ns.L["本次保留"])
    bt2:SetScript("OnClick", function()
        ns.PlaySound(1)
        Close()
    end)

    local link = card:CreateFontString(nil, "OVERLAY")
    link:SetFont(ns.FONT, 11, "")
    link:SetPoint("BOTTOM", card, "BOTTOM", 0, 14)
    link:SetText(ns.L["以后不再提示"])
    link:SetTextColor(_G.DF_NS.VisualComp.RGB(0.48, 0.50, 0.54))
    link:SetJustifyH("CENTER")

    local linkBtn = CreateFrame("Button", nil, card)
    linkBtn:SetAllPoints(link)
    linkBtn:SetFrameLevel(card:GetFrameLevel() + 3)
    linkBtn:SetScript("OnEnter", function() link:SetTextColor(_G.DF_NS.VisualComp.RGB(0.85, 0.86, 0.90)) end)
    linkBtn:SetScript("OnLeave", function() link:SetTextColor(_G.DF_NS.VisualComp.RGB(0.48, 0.50, 0.54)) end)
    linkBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        DB().ui.gpWarnOff = true
        Close()
    end)

    shade:SetScript("OnClick", Close)
    shade:Hide()
    ns.RegisterSpecialFrame("DungeonsForeverGamepadWarn")
    gpWarnFrame = shade
    return shade
end

function ns.WarnGamepadMap()
    if ns.__gpWarned then return end
    if DB().ui.gpWarnOff then return end
    if not (ns.MapEntryOn and ns.MapEntryOn()) then return end
    if not (InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled()) then return end
    ns.__gpWarned = true
    C_Timer.After(2, function()
        if DB().ui.gpWarnOff then return end
        if not (InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled()) then return end
        if not (ns.MapEntryOn and ns.MapEntryOn()) then return end
        local f = BuildGpWarn()
        if f then f:Show() end
    end)
end

do
    local candidates = {}
    if DF_Locale() == "zhCN" then
        candidates[#candidates + 1] = "ARHei.ttf"
    end
    for _, name in ipairs({
        "ARKai_T.ttf", "ARHei.ttf", "ARKai_C.ttf",
        "bLEI00D.TTF", "bHEI00M.TTF", "bKAI00M.TTF", "arheiuhk_bd.TTF",
    }) do
        candidates[#candidates + 1] = name
    end
    local probe = UIParent:CreateFontString()
    probe:Hide()
    for _, name in ipairs(candidates) do
        local path = format("Fonts\\%s", name)
        if pcall(probe.SetFont, probe, path, 15, "OUTLINE") and probe:GetFont() then
            ns.FONT = path
            break
        end
    end
    local game = _G.GameFontNormal
    if not ns.FONT and type(game) == "table" and type(game.GetFont) == "function" then
        local ok, p = pcall(game.GetFont, game)
        if ok and type(p) == "string" then ns.FONT = p end
    end
    if not ns.FONT and type(STANDARD_TEXT_FONT) == "string" then
        ns.FONT = STANDARD_TEXT_FONT
    end
    ns.FONT = ns.FONT or "Fonts\\FRIZQT__.TTF"
end

do
    local hit
    function ns.NDuiB()
        if hit then return hit end
        local nd = _G.NDui
        local B = type(nd) == "table" and nd[1]
        if type(B) ~= "table" or type(B.Reskin) ~= "function" then return nil end
        local C = nd[2]
        local skins = type(C) == "table" and C.db and C.db["Skins"]
        if type(skins) == "table" and skins["BlizzardSkins"] == false then return nil end
        hit = B
        return B
    end

    function ns.NDuiOn()
        return ns.NDuiB() ~= nil
    end

    function ns.NDuiReskin(frame)
        if not frame or frame.__dfNd then return frame end
        local B = ns.NDuiB()
        if not B then return frame end
        if pcall(B.Reskin, frame) then frame.__dfNd = true end
        return frame
    end

    function ns.NDuiNavButton(frame)
        if not frame or frame.__dfNav then return frame end
        local B = ns.NDuiB()
        if not B then return frame end
        if not pcall(B.Reskin, frame) then return frame end
        frame.__dfNav = true
        frame.__dfNd = true
        local names = { "arrowUp", "arrowDown" }
        for i = 1, #names do
            local tex = frame[names[i]]
            if type(tex) == "table" and tex.SetAlpha then pcall(tex.SetAlpha, tex, 0) end
        end
        local nd = _G.NDui
        local DB = type(nd) == "table" and nd[4]
        local r = (DB and DB.r) or 0.3
        local g = (DB and DB.g) or 0.3
        local b = (DB and DB.b) or 0.3
        local sel = frame.selected
        if type(sel) == "table" then
            pcall(sel.SetDrawLayer, sel, "BACKGROUND", 1)
            pcall(sel.SetColorTexture, sel,_G.DF_NS.VisualComp.RGB( r, g, b, 0.25))
            if frame.__bg then pcall(sel.SetInside, sel, frame.__bg) end
        end
        return frame
    end

    local thinFonts, thinSeq = {}, 0
    function ns.ThinFont(fs)
        if not fs or not fs.GetFont or not fs.SetFontObject then return end
        local ok, fn, size, flags = pcall(fs.GetFont, fs)
        if not ok or type(fn) ~= "string" or not size then return end
        if type(flags) == "string" and flags == "" then return end
        local px = math.floor(size + 0.5)
        local key = fn .. "#" .. px
        local font = thinFonts[key]
        if not font then
            thinSeq = thinSeq + 1
            font = CreateFont("DungeonsForeverThinFont_" .. thinSeq)
            font:SetFont(fn, px, "")
            thinFonts[key] = font
        end
        pcall(fs.SetFontObject, fs, font)
    end
end

do
    local queue, reg, fac = {}, false, nil
    local MAXQ = 96

    local function Apply(S, it)
        if not (S and it and it.f) then return end
        if it.k == "page" then
            pcall(S.PageButton, it.f, it.c or ">")
        elseif it.k == "font" then
            pcall(S.Font, it.f)
        else
            pcall(S.Button, it.f)
        end
    end

    local function Drain()
        if not fac then return end
        for i = 1, #queue do Apply(fac, queue[i]) end
        queue = {}
    end

    local function Wait()
        if reg then return fac ~= nil end
        local E = _G.EllesmereUI
        if not (E and E.RegisterSkin) then return false end
        reg = true
        E.RegisterSkin("DungeonsForeverButtons", function(S)
            fac = S
            Drain()
        end)
        return fac ~= nil
    end

    function ns.EUISkin(frame, kind, ch)
        if not frame then return frame end
        if fac then
            Apply(fac, { f = frame, k = kind, c = ch })
            return frame
        end
        if #queue < MAXQ then queue[#queue + 1] = { f = frame, k = kind, c = ch } end
        Wait()
        return frame
    end

    function ns.SkinBtn(frame)
        if not frame then return frame end
        if ns.NDuiOn() then return ns.NDuiReskin(frame) end
        return ns.EUISkin(frame, "button")
    end

    function ns.SkinPageBtn(frame, ch)
        if not frame then return frame end
        if ns.NDuiOn() then return ns.NDuiReskin(frame) end
        return ns.EUISkin(frame, "page", ch)
    end

    local wait = CreateFrame("Frame")
    wait:RegisterEvent("PLAYER_LOGIN")
    wait:SetScript("OnEvent", function(self)
        self:UnregisterEvent("PLAYER_LOGIN")
        Wait()
        Drain()
    end)
end

local loadedFuncs = {}
local boot = CreateFrame("Frame")
boot:RegisterEvent("ADDON_LOADED")
boot:SetScript("OnEvent", function(self, event, name)
    C_Timer.After(0, function()
    if name ~= addonName then return end
    self:UnregisterEvent("ADDON_LOADED")
    DB()
    initsDrained = true
    local idx = 1
    local function step()
        local fn = loadedFuncs[idx]
        if not fn then return end
        idx = idx + 1
        local ok, err = xpcall(fn, function(e)
            return tostring(e) .. "\n" .. debugstack(2)
        end)
        if not ok then
            print((_G.DF_NS.VisualComp.Code("ff5040") .. ns.TR("[无限副本手册] 初始化回调出错（已跳过，不影响后续模块）：|r\n")) .. tostring(err))
        end
        C_Timer.After(0, step)
    end
    step()
    end)
end)

do
    local function UnregisterForbidden()
        if UIParent and UIParent.UnregisterEvent then
            pcall(UIParent.UnregisterEvent, UIParent, "ADDON_ACTION_FORBIDDEN")
        end
        if GameEvent and GameEvent.UnregisterInternalEvent then
            pcall(GameEvent.UnregisterInternalEvent, "ADDON_ACTION_FORBIDDEN")
        end
    end

    local function GamepadUIEnabled()
        local ok, enabled = pcall(function()
            return InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled()
        end)
        return (ok and enabled) and true or false
    end

    local function TrySilence()
        if not GamepadUIEnabled() then return false end
        UnregisterForbidden()
        return true
    end

    local guard = CreateFrame("Frame")
    local ticker

    local function Stop()
        if ticker then
            ticker:Cancel()
            ticker = nil
        end
    end

    local function Try()
        if not TrySilence() then return end
        Stop()
        if ns.WarnGamepadMap then pcall(ns.WarnGamepadMap) end
    end

    guard:RegisterEvent("PLAYER_LOGIN")
    guard:RegisterEvent("PLAYER_ENTERING_WORLD")
    guard:RegisterEvent("GAME_PAD_CONNECTED")
    guard:RegisterEvent("INPUT_DEVICE_INTERFACE_TRANSITION")
    guard:SetScript("OnEvent", function(self, event)
        if event == "PLAYER_LOGIN" then self:UnregisterEvent("PLAYER_LOGIN") end
        if event == "PLAYER_ENTERING_WORLD" then self:UnregisterEvent("PLAYER_ENTERING_WORLD") end
        if C_Timer and C_Timer.After then C_Timer.After(0, Try) end
        if event == "GAME_PAD_CONNECTED" and not ticker and C_Timer and C_Timer.NewTicker then
            ticker = C_Timer.NewTicker(5, Try)
        end
    end)
end

function ns.Init(fn)
    local sink = rawget(ns, "__inits")
    if sink then
        sink[#sink + 1] = fn
        return
    end
    if initsDrained then
        local ok, err = xpcall(fn, function(e)
            return tostring(e) .. "\n" .. debugstack(2)
        end)
        if not ok then
            print((_G.DF_NS.VisualComp.Code("ff5040") .. ns.TR("[无限副本手册] 初始化回调出错（已跳过，不影响后续模块）：|r\n")) .. tostring(err))
        end
        return
    end
    loadedFuncs[#loadedFuncs + 1] = fn
end

ns.Init(function() ns.VisualComp.ApplyEnabled() end)

function ns.PlaySound(id)
    if type(id) ~= "number" or ns.options.buttonSound == false then return end
    local kit = SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON
    if kit then
        PlaySound(kit)
    else
        PlaySound(856)
    end
end

function ns.CreateButton(parent)
    local bt = CreateFrame("Button", nil, parent, "BackdropTemplate")
    bt:SetBackdrop({
        edgeFile = "Interface/ChatFrame/ChatFrameBackground",
        edgeSize = 1,
    })
    bt:SetBackdropBorderColor(0, 0, 0, 1)
    local t = bt:CreateFontString()
    t:SetAllPoints()
    t:SetTextColor(_G.DF_NS.VisualComp.RGB(0xa0 / 255, 0xa0 / 255, 0xa0 / 255))
    t:SetFont(ns.FONT, 15, "OUTLINE")
    bt:SetFontString(t)
    ns.hui.SkinButton(bt)
    function bt:Disable() self:SetEnabled(false) end
    function bt:Enable() self:SetEnabled(true) end
    bt:SetScript("OnEnter", nil)
    bt:SetScript("OnLeave", nil)
    return bt
end

local EDIT_BG = { 0x0a / 255, 0x0a / 255, 0x0d / 255, 0.55 }
local EDIT_BORDER = { 0.30, 0.30, 0.28, 0.85 }
local EDIT_BORDER_FOCUS = { 0x46 / 255, 0xbf / 255, 0x72 / 255, 1 }
local CORNER_FILL = "Interface/AddOns/DungeonsForever/Media/LibHUI/HUIRoundCornerFill"
local CORNER_INSET = 8

function ns.CreateEditBox(parent, size)
    local eb = CreateFrame("EditBox", nil, parent)
    eb:SetSize(size or 140, 22)
    eb:SetTextInsets(5, 5, 0, 0)
    eb:SetAutoFocus(false)
    eb:SetFont(ns.FONT, 12, "")

    if ns.hui and ns.hui.BuildRoundedBG then
        ns.hui.BuildRoundedBG(eb, CORNER_INSET, EDIT_BG, "both", false)
    else
        local bg = eb:CreateTexture(nil, "BACKGROUND")
        bg:SetColorTexture(_G.DF_NS.VisualComp.RGB(EDIT_BG[1], EDIT_BG[2], EDIT_BG[3], EDIT_BG[4]))
        bg:SetPoint("TOPLEFT", eb, "TOPLEFT", CORNER_INSET, -CORNER_INSET)
        bg:SetPoint("BOTTOMRIGHT", eb, "BOTTOMRIGHT", -CORNER_INSET, CORNER_INSET)

        local edges = {
            { "TOPLEFT", CORNER_INSET, 0, "TOPRIGHT", -CORNER_INSET, 0, nil, CORNER_INSET },
            { "BOTTOMLEFT", CORNER_INSET, 0, "BOTTOMRIGHT", -CORNER_INSET, 0, nil, CORNER_INSET },
            { "TOPLEFT", 0, -CORNER_INSET, "BOTTOMLEFT", 0, CORNER_INSET, CORNER_INSET, nil },
            { "TOPRIGHT", 0, -CORNER_INSET, "BOTTOMRIGHT", 0, CORNER_INSET, CORNER_INSET, nil },
        }
        for _, e in ipairs(edges) do
            local tex = eb:CreateTexture(nil, "BACKGROUND")
            tex:SetColorTexture(_G.DF_NS.VisualComp.RGB(EDIT_BG[1], EDIT_BG[2], EDIT_BG[3], EDIT_BG[4]))
            tex:SetPoint(e[1], eb, e[1], e[2], e[3])
            tex:SetPoint(e[4], eb, e[4], e[5], e[6])
            if e[7] then tex:SetWidth(e[7]) end
            if e[8] then tex:SetHeight(e[8]) end
        end
        for _, point in ipairs({ "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT" }) do
            local corner = eb:CreateTexture(nil, "BACKGROUND")
            corner:SetTexture(CORNER_FILL)
            corner:SetSize(CORNER_INSET, CORNER_INSET)
            corner:SetPoint(point, eb, point, 0, 0)
            corner:SetVertexColor(_G.DF_NS.VisualComp.RGB(EDIT_BG[1], EDIT_BG[2], EDIT_BG[3]))
            corner:SetAlpha(EDIT_BG[4])
        end
    end

    local border = ns.hui.BuildRoundBorder(eb, CORNER_INSET, EDIT_BORDER, nil, "OVERLAY", "both", 1) or {}
    for _, tex in ipairs(border) do tex:SetShown(true) end
    local function Paint(color)
        for _, tex in ipairs(border) do
            if tex.__huiBorderStrip then
                tex:SetColorTexture(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3], 1))
                tex:SetAlpha(color[4] or 1)
            else
                tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3]))
                tex:SetAlpha(color[4] or 1)
            end
        end
    end
    eb:HookScript("OnEditFocusGained", function()
        local ac = (ns.hui and ns.hui.ACCENT) or EDIT_BORDER_FOCUS
        Paint({ ac[1], ac[2], ac[3], 1 })
    end)
    eb:HookScript("OnEditFocusLost", function() Paint(EDIT_BORDER) end)
    eb.RestoreBorder = function() Paint(EDIT_BORDER) end
    eb:HookScript("OnEscapePressed", function(self) self:ClearFocus() end)
    eb:HookScript("OnEnterPressed", function(self) self:ClearFocus() end)
    if ns.ForeverSkin then
        ns.ForeverSkin.Register(eb, "search")
        ns.ForeverSkin.Suppress(eb, border)
    end
    return eb
end

function ns.FocusEdit(e)
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(0, function()
            if e:IsShown() then e:SetFocus() end
        end)
    else
        e:SetFocus()
    end
end

function ns.SkinPopupFont(p)
    if not (p and ns.FONT) then return end
    local function fixFS(fs)
        if not (fs and fs.GetFont and fs.SetFont) then return end
        local path, size, flags = fs:GetFont()
        if path and path ~= ns.FONT then
            pcall(fs.SetFont, fs, ns.FONT, size or 12, flags or "")
        end
    end
    local function walk(f, depth)
        if not (f and depth <= 4) then return end
        fixFS(f)
        for _, r in ipairs({ f:GetRegions() }) do fixFS(r) end
        for _, c in ipairs({ f:GetChildren() }) do walk(c, depth + 1) end
    end
    walk(p, 0)
end

function ns.GetWindowColorTheme() return nil end
function ns.WithColorThemeScope(_, fn) if fn then return fn() end end
function ns.WithThemeScope(_, fn) if fn then return fn() end end
function ns.After(_, fn) if fn then fn() end end
function ns.UpdateItemLib() end
function ns.PageVisible(page)
    if not page or not page.IsShown or not page:IsShown() then return false end
    local mf = _G.DungeonsForever_MainFrame
    if mf and mf.IsShown then return mf:IsShown() end
    return true
end

do
    local gcGuard = CreateFrame("Frame")
    gcGuard:RegisterEvent("PLAYER_LOGIN")
    gcGuard:SetScript("OnEvent", function(self)
        C_Timer.After(0, function()
        self:UnregisterEvent("PLAYER_LOGIN")
        local run = function()
            local J = ns.IdleJobs
            if J then
                J.StepGC(90, 512)
                J.StepGC(90, 512)
            else
                collectgarbage("step", 512)
            end
        end
        if C_Timer and C_Timer.After then
            C_Timer.After(5, run)
        else
            run()
        end
                if C_Timer and C_Timer.After then
                    C_Timer.After(0.3, function()
                        local J = ns.IdleJobs
                        if not J then return end
                        local tabs = (type(ns.QuickCfg) == "function") and ns.QuickCfg().tabs or {}
                        local wantProf = tabs["Professions"] ~= false
                        local wantBis = tabs["Bis"] ~= false
                        local wantGear = tabs["Gear"] ~= false
                local profApi = ns.EnsureProfAPI and ns.EnsureProfAPI() or nil
                local profKeys = nil
                if not wantProf and wantBis then
                    profKeys = { "enchanting", "leatherworking" }
                end
                if type(profApi) == "table" and type(profApi.EnsureRecipes) == "function" and (wantProf or wantBis) then
                    J.Add(function()
                        local mf = _G.DungeonsForever_MainFrame
                        if mf and mf.IsShown and mf:IsShown() then return false end
                        if profKeys == nil then
                            local learned = type(profApi.ProfLearned) == "function" and profApi.ProfLearned() or nil
                            local keys = {}
                            if type(learned) == "table" then
                                for slug in pairs(learned) do keys[#keys + 1] = slug end
                            end
                            profKeys = keys
                        end
                        profApi.EnsureRecipes(profKeys)
                        if DungeonsForeverDB and DungeonsForeverDB.dfMemProbe then
                            ns.MemMark("profData")
                        end
                        return true
                    end)
                end
                local UD = ns.DungeonUI
                if UD and type(UD.EnsureBuilt) == "function"
                   and type(C_Timer) == "table" and C_Timer.After then
                    local pages = { "Raids", "Professions", "Explore",
                        "Collections", "Factions", "Bis", "Tier", "PvP" }
                    C_Timer.After(0.6, function()
                        pcall(function()
                            local mf0 = _G.DungeonsForever_MainFrame
                            if not UD.built and type(UD.Build) == "function"
                               and mf0 and mf0.IsShown and mf0:IsShown() then
                                UD:Build()
                            end
                        end)
                        if not (DungeonsForeverDB and DungeonsForeverDB.dfPrebuild) then return end
                        local probeUD = DungeonsForeverDB and DungeonsForeverDB.dfMemProbe
                        local pb = { pages = {} }
                        local i = 0
                        local function step()
                            local mf = _G.DungeonsForever_MainFrame
                            if mf and mf.IsShown and mf:IsShown() then
                                C_Timer.After(0.5, step)
                                return
                            end
                            i = i + 1
                            local k = pages[i]
                            if not k then
                                if DungeonsForeverDB then
                                    DungeonsForeverDB.dfPbLog = table.concat(pb.pages, " ")
                                end
                                return
                            end
                            pcall(UD.EnsureBuilt, UD, k)
                            if probeUD then ns.MemMark("pb_" .. k) end
                            pb.pages[#pb.pages + 1] = k .. ":" .. tostring(UD.subBuilt and UD.subBuilt[k] == true and 1 or 0)
                            if ns.IdleJobs then ns.IdleJobs.Urgent(step) end
                        end
                        if ns.IdleJobs then ns.IdleJobs.Urgent(step) end
                    end)
                end
            end)
        end
        if _G.DF_DEV_AUTOTEST == true and DungeonsForeverDB and DungeonsForeverDB.dfAutoTest
           and C_Timer and C_Timer.After then
            DungeonsForeverDB.dfAutoTest = nil
            pcall(function()
                if io and io.open then
                    local f = io.open("DF_AUTOTEST_RESULT.txt", "w")
                    if f then f:write("running") f:close() end
                end
            end)
            C_Timer.After(1, function()
                local f = CreateFrame("Frame")
                f.samples = {}
                f.last = debugprofilestop()
                f:SetScript("OnUpdate", function(self)
                    local now = debugprofilestop()
                    local d = now - self.last
                    self.last = now
                    if d > 0 and d < 5000 then
                        self.samples[#self.samples + 1] = d
                    end
                end)
                local wlog = {}
                local cfOrig = CreateFrame
                local cfN, cfT, cfMax = 0, 0, 0
                CreateFrame = function(...)
                    local s = debugprofilestop()
                    local r = cfOrig(...)
                    local d = debugprofilestop() - s
                    cfT = cfT + d
                    if d > cfMax then cfMax = d end
                    cfN = cfN + 1
                    return r
                end
                local function wrapw(tbl, fn, label)
                    local orig = tbl[fn]
                    if type(orig) ~= "function" then return end
                    tbl[fn] = function(...)
                        local s = debugprofilestop()
                        local r1, r2, r3, r4 = orig(...)
                        wlog[#wlog + 1] = string.format("%.2fs %s %.0fms",
                            (debugprofilestop() - f.last0) / 1000, label, debugprofilestop() - s)
                        return r1, r2, r3, r4
                    end
                end
                C_Timer.After(DungeonsForeverDB.dfAutoTestDelay or 0.5, function()
                    f.samples = {}
                    f.last = debugprofilestop()
                    f.last0 = debugprofilestop()
                    local mf = _G.DungeonsForever_MainFrame
                    if ns.GearModule then wrapw(ns.GearModule, "Refresh", "GRefresh") end
                    if ns.GearModule then wrapw(ns.GearModule, "BuildCatalog", "BuildCatalog") end
                    wrapw(ns, "EnsureGearData", "GearEnsure")
                    if type(ns.ProfAPI) == "table" then wrapw(ns.ProfAPI, "EnsureRecipes", "ProfEnsure") end
                    local preCatalog = (ns.GearModule and ns.GearModule.catalog ~= nil) or false
                    local white
                    if DungeonsForeverDB.dfWhite then
                        white = CreateFrame("Frame", nil, UIParent)
                        white:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
                        white:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.06, 0.07, 0.10, 0.95))
                        if mf and mf.GetWidth and mf:GetWidth() > 0 then
                            white:SetSize(mf:GetWidth(), mf:GetHeight())
                        else
                            white:SetSize(900, 560)
                        end
                        white:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
                        white:SetFrameStrata("HIGH")
                    end
                    local t0 = debugprofilestop()
                    if white then
                        white:Show()
                    elseif ns.Open then ns.Open() elseif mf then mf:Show() end
                    if not white and ns.DungeonUI then ns.DungeonUI:SwitchSub("Gear") end
                    local openMs = debugprofilestop() - t0
                    wlog[#wlog + 1] = string.format("%.2fs icons %s/%s",
                        (debugprofilestop() - f.last0) / 1000,
                        tostring(ns.GearModule and ns.GearModule.__iconWarmN or "?"),
                        tostring(ns.GearModule and ns.GearModule.__iconWarmTotal or "?"))
                    C_Timer.After(5, function()
                        local n1 = #f.samples
                        local t1 = debugprofilestop()
                        if white then white:Hide() elseif mf then mf:Hide() end
                        local closeMs = debugprofilestop() - t1
                        C_Timer.After(0.5, function()
                            local n2 = #f.samples
                            local t2 = debugprofilestop()
                            if white then
                                white:Show()
                            elseif ns.Open then ns.Open() elseif mf then mf:Show() end
                            if not white and ns.DungeonUI then ns.DungeonUI:SwitchSub("Gear") end
                            local reopenMs = debugprofilestop() - t2
                            C_Timer.After(4, function()
                                f:SetScript("OnUpdate", nil)
                                if white then white:Hide() end
                                CreateFrame = cfOrig
                                wlog[#wlog + 1] = string.format("cf=%d %.0fms max%.1f", cfN, cfT, cfMax)
                                local function seg(a, b)
                                    local mx, c40 = 0, 0
                                    local top = {}
                                    for i = a, b do
                                        local v = f.samples[i]
                                        if v then
                                            if v > mx then mx = v end
                                            if v > 40 and #top < 24 then
                                                c40 = c40 + 1
                                                top[#top + 1] = string.format("%.2fs:%.0f", (i - a) * 0.0167, v)
                                            end
                                        end
                                    end
                                    return mx, c40, table.concat(top, " ")
                                end
                                local m1, c1, s1 = seg(1, n1)
                                local m2, c2, s2 = seg(n1 + 1, n2)
                                local m3, c3, s3 = seg(n2 + 1, #f.samples)
                                DungeonsForeverDB.dfAutoTestResult = {
                                    t = type(date) == "function" and date("%H:%M:%S") or "",
                                    prime = "none",
                                    openMs = openMs, closeMs = closeMs, reopenMs = reopenMs,
                                    preCatalog = preCatalog,
                                    segOpen = { max = m1, c40 = c1, spikes = s1 },
                                    segClosed = { max = m2, c40 = c2, spikes = s2 },
                                    segReopen = { max = m3, c40 = c3, spikes = s3 },
                                    paintMs = (ns.GearModule and ns.GearModule.__paintMs) or "",
                                    diag = table.concat(wlog, " | "),
                                }
                                pcall(function()
                                    if not (io and io.open) then return end
                                    local r = DungeonsForeverDB.dfAutoTestResult
                                    local fh = io.open("DF_AUTOTEST_RESULT.txt", "w")
                                    if not fh then return end
                                    fh:write(string.format(
                                        "t=%s prime=%s openMs=%.1f closeMs=%.1f reopenMs=%.1f Omax=%.1f Oc40=%d Ospk=[%s] Cmax=%.1f Cc40=%d Rmax=%.1f Rc40=%d Rspk=[%s] diag=%s",
                                        r.t or "", r.prime or "none",
                                        r.openMs or 0, r.closeMs or 0, r.reopenMs or 0,
                                        r.segOpen.max or 0, r.segOpen.c40 or 0, r.segOpen.spikes or "",
                                        r.segClosed.max or 0, r.segClosed.c40 or 0,
                                        r.segReopen.max or 0, r.segReopen.c40 or 0, r.segReopen.spikes or "",
                                        r.diag or ""))
                                    fh:close()
                                end)
                            end)
                        end)
                    end)
                end)
            end)
        end
        end)
    end)
end

ns.IdleJobs = nil
do
    local J = {}
    ns.IdleJobs = J
    local qNorm, qUrg = {}, {}
    local function inCombat()
        return InCombatLockdown and InCombatLockdown() or false
    end
    local function pump(q, t0, budget, deferred)
        while #q > 0 do
            if debugprofilestop() - t0 > budget then return end
            local fn = table.remove(q, 1)
            local ok, done = pcall(fn)
            if ok and done ~= true then
                deferred[#deferred + 1] = fn
            end
        end
    end
    local f = CreateFrame("Frame")
    local armed = false
    local function tick()
        if #qUrg == 0 and #qNorm == 0 then
            armed = false
            f:SetScript("OnUpdate", nil)
            return
        end
        local urgent = #qUrg > 0
        if not urgent and inCombat() then return end
        local budget = urgent and 1.5 or 1.5
        local t0 = debugprofilestop()
        local dUrg, dNorm = {}, {}
        pump(qUrg, t0, budget, dUrg)
        if #qUrg == 0 then
            pump(qNorm, t0, budget, dNorm)
        end
        for i = 1, #dUrg do qUrg[#qUrg + 1] = dUrg[i] end
        for i = 1, #dNorm do qNorm[#qNorm + 1] = dNorm[i] end
    end
    local function arm()
        if armed then return end
        armed = true
        f:SetScript("OnUpdate", tick)
    end
    function J.Add(fn)
        if type(fn) ~= "function" then return end
        qNorm[#qNorm + 1] = fn
        arm()
    end
    function J.Urgent(fn)
        if type(fn) ~= "function" then return end
        qUrg[#qUrg + 1] = fn
        arm()
    end
    function J.StepGC(frames, kb)
        local left = frames or 120
        J.Add(function()
            if left <= 0 then return true end
            left = left - 1
            collectgarbage("step", kb or 512)
            return false
        end)
    end
end

ns.PaintJob = nil
do
    local PJ = {}
    ns.PaintJob = PJ
    local active = {}
    local genOf = {}

    local function nowMs()
        return debugprofilestop and debugprofilestop() or 0
    end

    local function hasClock()
        local f = debugprofilestop
        if type(f) ~= "function" then return false end
        local ok, v = pcall(f)
        return ok and type(v) == "number"
    end

    local function step(key, gen)
        local j = active[key]
        if not j or j.gen ~= gen then return true end
        local cap = j.cap or 4
        local t0 = nowMs()
        while true do
            if coroutine.status(j.co) == "dead" then break end
            local ok, err = coroutine.resume(j.co)
            if not ok then
                _G.DF_LAST_PAINT_ERR = tostring(err)
                print((_G.DF_NS.VisualComp.Code("ff5040") .. ns.TR("[无限副本手册] 页面渲染出错（已停止该次渲染）：|r")) .. tostring(err))
                break
            end
            if coroutine.status(j.co) == "dead" then break end
            if nowMs() - t0 >= cap then return false end
        end
        active[key] = nil
        if type(j.onDone) == "function" then pcall(j.onDone) end
        return true
    end

    function PJ.Run(key, body, onDone, cap)
        if type(body) ~= "function" and type(body) ~= "thread" then return end
        local gen = (genOf[key] or 0) + 1
        genOf[key] = gen
        active[key] = {
            co = type(body) == "thread" and body or coroutine.create(body),
            gen = gen,
            onDone = onDone,
            cap = cap or 4,
        }
        if not hasClock() or not ns.IdleJobs then
            step(key, gen)
            return gen
        end
        ns.IdleJobs.Urgent(function() return step(key, gen) end)
        return gen
    end

    function PJ.Active(key)
        return active[key] ~= nil
    end

    function PJ.Cancel(key)
        genOf[key] = (genOf[key] or 0) + 1
        active[key] = nil
    end
end

local memProbeLog, memMarkLog = {}, {}

SLASH_DFMEMLUA1 = "/dfmem"
SlashCmdList["DFMEMLUA"] = function()
    if type(UpdateAddOnMemoryUsage) == "function" then UpdateAddOnMemoryUsage() end
    local mem1 = type(GetAddOnMemoryUsage) == "function"
        and GetAddOnMemoryUsage("DungeonsForever") or 0
    local heap1 = collectgarbage("count")
    collectgarbage("collect")
    collectgarbage("collect")
    local mem2 = type(GetAddOnMemoryUsage) == "function"
        and GetAddOnMemoryUsage("DungeonsForever") or 0
    local heap2 = collectgarbage("count")
    local log = memProbeLog
    log[#log + 1] = {
        t = date("%m-%d %H:%M:%S"),
        ver = GetAddOnMetadata and GetAddOnMetadata("DungeonsForever", "Version") or "?",
        mem = mem1, heap = heap1,
        memAfterGC = mem2, heapAfterGC = heap2,
    }
    if #log > 50 then table.remove(log, 1) end
    print(format(ns.TR("[DFMem] %.2f MB -> GC后 %.2f MB (Lua堆 %.2f -> %.2f MB)"),
        mem1 / 1024, mem2 / 1024, heap1 / 1024, heap2 / 1024))
end

function ns.MemMark(label)
    collectgarbage("collect")
    local m = memMarkLog
    local ts = ""
    if type(date) == "function" then ts = date("%H:%M:%S") end
    m[#m + 1] = {
        t = ts,
        label = label,
        heap = collectgarbage("count"),
    }
    if #m > 80 then table.remove(m, 1) end
end

ns.OpenPerf = nil
do
    local OP = {}
    ns.OpenPerf = OP
    OP.log = {}
    local function commit(s, altTotal)
        local total
        if #s > 0 then
            total = s[#s][2]
        elseif altTotal then
            total = altTotal
        else
            total = debugprofilestop and (debugprofilestop() - s.t0) or 0
        end
        local ms = math.floor(total + 0.5)
        local parts = {}
        for i = 1, #s do
            parts[#parts + 1] = s[i][1] .. " " .. math.floor(s[i][2] + 0.5)
        end
        local marks = table.concat(parts, ", ")
        local arr = OP.log
        local ts = ""
        if type(date) == "function" then ts = date("%H:%M:%S") end
        arr[#arr + 1] = { t = ts, page = s.label, ms = ms, marks = marks }
        if #arr > 50 then table.remove(arr, 1) end
    end

    function OP.Begin(label)
        if not (debugprofilestop and C_Timer and C_Timer.After) then return end
        local now = debugprofilestop()
        if OP.__cur then
            local prev = OP.__cur
            OP.__cur = nil
            commit(prev, now - prev.t0)
        end
        local s = { label = tostring(label), t0 = now }
        OP.__cur = s
        C_Timer.After(0.75, function()
            if OP.__cur == s then
                OP.__cur = nil
                commit(s, now - s.t0 + 0.75)
            end
        end)
    end

    function OP.Mark(name)
        local s = OP.__cur
        if s and debugprofilestop then
            s[#s + 1] = { tostring(name), debugprofilestop() - s.t0 }
            if name == "就绪" then
                OP.__cur = nil
                commit(s)
            end
        end
    end
end

local function drainLazy(list, label)
    if type(list) ~= "table" then return 0 end
    local bad = 0
    for i = 1, #list do
        local ok, err = pcall(list[i])
        if not ok then
            bad = bad + 1
            if DEFAULT_CHAT_FRAME and bad <= 3 then
                DEFAULT_CHAT_FRAME:AddMessage((_G.DF_NS.VisualComp.Code("ff5555") .. "DungeonsForever|r ") .. string.format(ns.TR("%s第 %d 项初始化失败：%s"), label, i, tostring(err)))
            end
        end
        list[i] = nil
    end
    return bad
end

local function loadModuleAddon(m)
    if type(m) ~= "table" or type(m.addon) ~= "string" then return false end
    if ns.AddonLoaded(m.addon) then return true end
    if type(C_AddOns) == "table" and C_AddOns.EnableAddOn then pcall(C_AddOns.EnableAddOn, m.addon) end
    if type(C_AddOns) == "table" and C_AddOns.LoadAddOn then
        pcall(C_AddOns.LoadAddOn, m.addon)
    elseif type(LoadAddOn) == "function" then
        pcall(LoadAddOn, m.addon)
    end
    return ns.AddonLoaded(m.addon)
end

function ns.EnsureModuleLoaded(tabKey)
    local m = ns.MODULE_BY_TAB and ns.MODULE_BY_TAB[tabKey]
    if not m then return true end
    if ns.AddonLoaded(m.addon) then return true end
    if not ns.ModuleWant(m) then return false end
    if not ns.ModuleGateOK(tabKey) then return false end
    loadModuleAddon(m)
    return ns.AddonLoaded(m.addon)
end

function ns.ModuleVisible(tabKey)
    local m = ns.MODULE_BY_TAB and ns.MODULE_BY_TAB[tabKey]
    if not m then return false end
    if not ns.ModuleWant(m) then return false end
    return ns.ModuleGateOK(tabKey)
end

ns._loadModuleAddon = loadModuleAddon

local gateBoot, gateFrame = {}, CreateFrame("Frame")
local function drainGateBoot()
    local list = gateBoot
    gateBoot = {}
    local i = 0
    local function step()
        local t0 = debugprofilestop and debugprofilestop() or 0
        while i < #list do
            i = i + 1
            local m = list[i]
            if ns.ModuleWant(m) and not ns.AddonLoaded(m.addon) then
                loadModuleAddon(m)
            end
            if debugprofilestop and (debugprofilestop() - t0) >= 2 then break end
        end
        if i < #list then
            if type(C_Timer) == "table" and C_Timer.After then
                C_Timer.After(0, step)
            else
                step()
            end
            return
        end
        if type(ns.RefreshTabEntry) == "function" then pcall(ns.RefreshTabEntry) end
    end
    step()
end
gateFrame:SetScript("OnEvent", function(self)
    self:UnregisterAllEvents()
    if type(C_Timer) == "table" and C_Timer.After then
        C_Timer.After(1, drainGateBoot)
    else
        drainGateBoot()
    end
end)

local moduleBoot = CreateFrame("Frame")
moduleBoot:RegisterEvent("ADDON_LOADED")
moduleBoot:SetScript("OnEvent", function(self, event, name)
    if name ~= "DungeonsForever" then return end
    self:UnregisterEvent("ADDON_LOADED")
    for _, m in ipairs(ns.MODULES) do
        local want = ns.ModuleWant(m)
        if want then
            if not ns.AddonLoaded(m.addon) then
                if m.gate then
                    gateBoot[#gateBoot + 1] = m
                else
                    loadModuleAddon(m)
                end
            end
        elseif type(C_AddOns) == "table" and C_AddOns.DisableAddOn then
            pcall(C_AddOns.DisableAddOn, m.addon)
        end
    end
    if #gateBoot > 0 then
        gateFrame:RegisterEvent("PLAYER_LOGIN")
        if type(IsLoggedIn) == "function" and IsLoggedIn() then
            if type(C_Timer) == "table" and C_Timer.After then
                C_Timer.After(1, drainGateBoot)
            else
                drainGateBoot()
            end
        end
    end
    local bad = drainLazy(_G.DF_PROF_LAZY, ns.TR("专业模块"))
    bad = bad + drainLazy(_G.DF_MODULE_LAZY, ns.TR("页面模块"))
    _G.DF_PROF_LAZY = nil
    _G.DF_MODULE_LAZY = nil
    if bad > 0 and DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage((_G.DF_NS.VisualComp.Code("ff5555") .. "DungeonsForever|r ") .. string.format(ns.TR("有 %d 项页面模块初始化失败，请检查对应子插件是否已启用。"), bad))
    end
end)

do
    local LINE2SLUG = {
        [171] = "alchemy", [164] = "blacksmithing", [333] = "enchanting",
        [202] = "engineering", [165] = "leatherworking", [197] = "tailoring",
        [186] = "mining", [182] = "herbalism", [393] = "skinning",
        [185] = "cooking", [356] = "fishing", [129] = "first-aid",
        [755] = "jewelcrafting",
    }
    local memo, stamp = nil, -1

    function ns.PlayerProfSet()
        local now = (type(GetTime) == "function") and GetTime() or 0
        if memo and (now - stamp) < 1 then return memo end
        local out = {}
        if type(GetProfessions) == "function" and type(GetProfessionInfo) == "function" then
            local ok, a, b, c, d, e, f = pcall(GetProfessions)
            if ok then
                local slots = { a, b, c, d, e, f }
                for i = 1, 6 do
                    local idx = slots[i]
                    if idx then
                        local oki, _, _, cur, _, _, _, sid = pcall(GetProfessionInfo, idx)
                        local slug = oki and LINE2SLUG[sid] or nil
                        if slug then out[slug] = tonumber(cur) or 0 end
                    end
                end
            else
                out.__unknown = true
            end
        else
            out.__unknown = true
        end
        memo, stamp = out, now
        return out
    end

    function ns.HasProf(slug)
        if not slug then return true end
        local set = ns.PlayerProfSet()
        if set.__unknown then return true end
        return set[slug] ~= nil
    end

    function ns.ProfLevel(slug)
        if not slug then return 0 end
        return ns.PlayerProfSet()[slug] or 0
    end

    local ev = CreateFrame("Frame")
    ev:RegisterEvent("SKILL_LINES_CHANGED")
    ev:RegisterEvent("PLAYER_ENTERING_WORLD")
    ev:SetScript("OnEvent", function() memo, stamp = nil, -1 end)
end

function ns.RefreshTabEntry()
    if type(ns.ApplyTabVisibility) == "function" then pcall(ns.ApplyTabVisibility) end
end

do
    local seen, tries = nil, 0
    local function Check()
        tries = tries + 1
        local on = ns.QuestieOn()
        if seen == nil then seen = on end
        if on ~= seen then
            seen = on
            ns.RefreshTabEntry()
        end
        if not on and tries < 10 and C_Timer and C_Timer.After then
            C_Timer.After(0.7, Check)
        end
    end

    local ev = CreateFrame("Frame")
    ev:RegisterEvent("ADDON_LOADED")
    ev:RegisterEvent("PLAYER_ENTERING_WORLD")
    ev:SetScript("OnEvent", function(_, event, name)
        if event == "ADDON_LOADED" and name ~= "Questie" and name ~= "QuestieDB" then return end
        tries = 0
        if C_Timer and C_Timer.After then C_Timer.After(0.2, Check) end
    end)
end

local _isSecretValueFn = _G.issecretvalue
local _canAccessValueFn = _G.canaccessvalue
local _isSecretTableFn = _G.issecrettable

function ns.IsSecretOrBlocked(v)
    if v == nil then return false end
    if _isSecretValueFn and _isSecretValueFn(v) then return true end
    if _canAccessValueFn and not _canAccessValueFn(v) then return true end
    if type(v) == "table" and _isSecretTableFn and _isSecretTableFn(v) then return true end
    return false
end

function ns.Plain(v)
    if ns.IsSecretOrBlocked(v) then return nil end
    return v
end

function ns.ReadablePlainString(v)
    if ns.IsSecretOrBlocked(v) then return nil, false end
    if v == nil then return nil, true end
    if type(v) ~= "string" then return nil, false end
    if v == "" then return nil, true end
    return v, true
end

function ns.SafeTableKey(v, fallback)
    if ns.IsSecretOrBlocked(v) then return fallback end
    local t = type(v)
    if t ~= "string" and t ~= "number" and t ~= "boolean" then return fallback end
    if t == "string" and v == "" then return fallback end
    return v
end

(function()
    local ns = _G.DF_NS
    if type(ns) ~= "table" or type(CreateFrame) ~= "function" then return end
    local unpackFn = unpack or (type(table) == "table" and table.unpack)

    local E = ns.EvtBus or {}
    ns.EvtBus = E
    local rt = E.__rt
    if not rt then
        rt = {
            frame = CreateFrame("Frame"),
            lists = {},
            byKey = {},
            stats = {},
            raw = {},
            emits = {},
            internal = {},
        }
        E.__rt = rt
    end
    local busFrame = rt.frame

    local function blocked(v)
        if type(ns.IsSecretOrBlocked) == "function" then return ns.IsSecretOrBlocked(v) end
        if type(issecretvalue) == "function" and issecretvalue(v) then return true end
        if type(canaccessvalue) == "function" and not canaccessvalue(v) then return true end
        return false
    end

    local function invoke(event, entry, ...)
        rt.stats[event] = rt.stats[event] or {}
        local st = rt.stats[event][entry.key]
        if not st then
            st = { n = 0, total = 0, max = 0, last = 0 }
            rt.stats[event][entry.key] = st
        end
        st.n = st.n + 1
        local t0 = (type(debugprofilestop) == "function") and debugprofilestop() or nil
        entry.fn(event, ...)
        if t0 then
            local dt = debugprofilestop() - t0
            st.last = dt
            st.total = st.total + dt
            if dt > st.max then st.max = dt end
        end
    end

    local function runDeferred(event, entry)
        if rt.byKey[event] and rt.byKey[event][entry.key] == entry then
            local a = entry.args or {}
            invoke(event, entry, unpackFn(a, 1, entry.argc or 0))
        end
    end

    local function dispatch(event, ...)
        local list = rt.lists[event]
        if not list then return end
        local n = #list
        local snap = {}
        for i = 1, n do snap[i] = list[i] end
        for i = 1, n do
            local entry = snap[i]
            if entry and rt.byKey[event] and rt.byKey[event][entry.key] == entry then
                local mode = entry.opts.mode
                if mode == "defer" then
                    local args = { ... }
                    entry.args = args
                    entry.argc = select("#", ...)
                    if not entry.pend then
                        entry.pend = true
                        if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
                            C_Timer.After(0, function()
                                entry.pend = false
                                runDeferred(event, entry)
                            end)
                        else
                            entry.pend = false
                            runDeferred(event, entry)
                        end
                    end
                elseif mode == "debounce" then
                    entry.args = { ... }
                    entry.argc = select("#", ...)
                    entry.gen = (entry.gen or 0) + 1
                    local g = entry.gen
                    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
                        C_Timer.After(entry.opts.delay or 0.1, function()
                            if entry.gen == g then runDeferred(event, entry) end
                        end)
                    else
                        runDeferred(event, entry)
                    end
                else
                    invoke(event, entry, ...)
                end
            end
        end
    end

    busFrame:SetScript("OnEvent", function(_, event, ...)
        rt.raw[event] = (rt.raw[event] or 0) + 1
        dispatch(event, ...)
    end)

    function E.Register(event, key, fn, opts)
        if type(event) ~= "string" or type(key) ~= "string" or key == "" or type(fn) ~= "function" then
            return false, "bad_args"
        end
        if opts ~= nil and type(opts) ~= "table" then return false, "bad_opts" end
        opts = opts or {}
        local isInternal = (opts.internal == true) or (event:sub(1, 3) == "DF_")
        local byK = rt.byKey[event]
        if byK and byK[key] then
            local entry = byK[key]
            entry.fn = fn
            entry.opts = opts
            return true
        end
        if not isInternal then
            local ok, err = pcall(busFrame.RegisterEvent, busFrame, event)
            if not ok then return false, tostring(err) end
        end
        local list = rt.lists[event]
        if not list then
            list = {}
            rt.lists[event] = list
        end
        if not byK then
            byK = {}
            rt.byKey[event] = byK
        end
        local entry = { key = key, fn = fn, opts = opts, pend = false, gen = 0 }
        list[#list + 1] = entry
        byK[key] = entry
        if rt.internal[event] == nil then rt.internal[event] = isInternal end
        return true
    end

    function E.Unregister(event, key)
        local byK = rt.byKey[event]
        local entry = byK and byK[key]
        if not entry then return false end
        byK[key] = nil
        entry.gen = (entry.gen or 0) + 1
        entry.pend = false
        entry.args = nil
        local list = rt.lists[event]
        if list then
            for i = #list, 1, -1 do
                if list[i] == entry then table.remove(list, i) end
            end
            if #list == 0 then
                rt.lists[event] = nil
                rt.byKey[event] = nil
                if not rt.internal[event] then pcall(busFrame.UnregisterEvent, busFrame, event) end
                rt.internal[event] = nil
            end
        end
        return true
    end

    function E.Emit(topic, ...)
        rt.emits[topic] = (rt.emits[topic] or 0) + 1
        dispatch(topic, ...)
    end

    function E.RegisteredCount(event)
        local list = rt.lists[event]
        return list and #list or 0
    end

    function E.IsRegistered(event, key)
        local byK = rt.byKey[event]
        return not not (byK and byK[key])
    end

    function E.Stats(event)
        if event then return rt.stats[event] or {} end
        return rt.stats
    end

    function E.RawCounts() return rt.raw end
    function E.EmitCounts() return rt.emits end

    function E.ResetStats()
        for _, tbl in pairs(rt.stats) do
            for _, st in pairs(tbl) do
                st.n, st.total, st.max, st.last = 0, 0, 0, 0
            end
        end
        rt.raw = {}
        rt.emits = {}
        return true
    end

    local BC = ns.BagCache or {}
    ns.BagCache = BC
    BC.bagRev = BC.bagRev or 0
    BC.itemDataRev = BC.itemDataRev or 0

    local cntCache = { rev = -1, [1] = {}, [2] = {}, [3] = {} }
    local slotsCache = nil

    local function toNum(v)
        if v == nil then return nil end
        if type(v) == "number" then
            if (_isSecretValueFn and _isSecretValueFn(v)) or (_canAccessValueFn and not _canAccessValueFn(v)) then return nil end
            return v
        end
        if blocked(v) then return nil end
        local ok, n = pcall(tonumber, v)
        if ok and type(n) == "number" and not blocked(n) then return n end
        return nil
    end

    local function plainVal(v)
        if v == nil then return nil end
        if (_isSecretValueFn and _isSecretValueFn(v)) or (_canAccessValueFn and not _canAccessValueFn(v)) then return nil end
        return v
    end

    function BC.InvalidateAll()
        cntCache.rev = -1
        cntCache[1] = {}; cntCache[2] = {}; cntCache[3] = {}
        slotsCache = nil
    end

    function BC.Count(itemID, mode)
        if type(itemID) ~= "number" or blocked(itemID) then return 0 end
        local ci = _G.C_Item
        if type(ci) ~= "table" or type(ci.GetItemCount) ~= "function" then return 0 end
        local slot = 1
        local b, r = false, false
        if mode == "bank" then
            slot = 2; b = true
        elseif mode == "bankR" then
            slot = 3; b = true; r = true
        end
        if cntCache.rev ~= BC.bagRev then
            cntCache.rev = BC.bagRev
            cntCache[1] = {}; cntCache[2] = {}; cntCache[3] = {}
        end
        local t = cntCache[slot]
        local hit = t[itemID]
        if hit ~= nil then return hit end
        local ok, v = pcall(ci.GetItemCount, itemID, b, false, r, false)
        local n = (ok and toNum(v)) or 0
        if n < 0 then n = 0 end
        t[itemID] = n
        return n
    end

    function BC.Slots()
        if slotsCache and slotsCache.rev == BC.bagRev then return slotsCache end
        local list = {}
        local totalSlots, free = 0, 0
        local c = _G.C_Container
        local getNum = (type(c) == "table") and c.GetContainerNumSlots or nil
        local getInfo = (type(c) == "table") and c.GetContainerItemInfo or nil
        local getFree = (type(c) == "table") and c.CalculateTotalNumberOfFreeBagSlots or nil
        if type(getFree) == "function" then
            local okF, f = pcall(getFree)
            free = (okF and toNum(f)) or 0
        end
        local bagSlots, baseTotalSlots = {}, 0
        if type(getNum) == "function" and type(getInfo) == "function" then
            local baseBags = toNum(_G.NUM_BAG_SLOTS) or 4
            local nb = math.max(baseBags, toNum(_G.NUM_TOTAL_EQUIPPED_BAG_SLOTS) or 0)
            for bag = 0, nb do
                local okN, n = pcall(getNum, bag)
                local slots = (okN and toNum(n)) or 0
                bagSlots[bag] = slots
                totalSlots = totalSlots + slots
                if bag <= baseBags then baseTotalSlots = baseTotalSlots + slots end
                for s = 1, slots do
                    local okI, info = pcall(getInfo, bag, s)
                    if okI and type(info) == "table" and not blocked(info) and not (_isSecretTableFn and _isSecretTableFn(info)) then
                        local id = toNum(info.itemID)
                        if id then
                            list[#list + 1] = {
                                bag = bag,
                                slot = s,
                                itemID = id,
                                id = id,
                                count = toNum(info.stackCount) or 1,
                                quality = toNum(info.quality) or -1,
                                isLocked = (info.isLocked == true),
                                link = plainVal(info.hyperlink),
                                name = plainVal(info.itemName),
                                icon = plainVal(info.iconFileID) or plainVal(info.icon),
                            }
                        end
                    end
                end
            end
        end
        slotsCache = { rev = BC.bagRev, list = list, free = free, totalSlots = totalSlots, baseTotalSlots = baseTotalSlots > 0 and baseTotalSlots or totalSlots, bagSlots = bagSlots, count = #list }
        return slotsCache
    end

    local TOPIC_BAG = "DF_BAG_CHANGED"
    local TOPIC_ITEM = "DF_ITEM_DATA"
    local CORE_BAG_KEY = "@BagCore.changed"
    local CORE_ITEM_KEY = "@BagCore.item"
    local bagCoreOn = false
    local itemCoreOn = false
    local bagEmitPend = false
    local itemEmitPend = false
    local pendIds = {}

    local BB = ns.BagBus or {}
    ns.BagBus = BB

    local function ensureBagCore()
        if bagCoreOn then return end
        bagCoreOn = true
        local ok = E.Register("BAG_UPDATE_DELAYED", CORE_BAG_KEY, function()
            BC.bagRev = BC.bagRev + 1
            if not bagEmitPend then
                bagEmitPend = true
                if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
                    C_Timer.After(0, function()
                        bagEmitPend = false
                        E.Emit(TOPIC_BAG, BC.bagRev)
                    end)
                else
                    bagEmitPend = false
                    E.Emit(TOPIC_BAG, BC.bagRev)
                end
            end
        end, { mode = "now" })
        if not ok then bagCoreOn = false end
    end

    local function flushItemData()
        local cur = pendIds
        pendIds = {}
        itemEmitPend = false
        E.Emit(TOPIC_ITEM, cur, BC.itemDataRev)
    end

    local function onItemCore(_, itemID, success)
        if success == false or itemID == nil or blocked(itemID) or type(itemID) ~= "number" then return end
        BC.itemDataRev = BC.itemDataRev + 1
        pendIds[itemID] = true
        if not itemEmitPend then
            itemEmitPend = true
            if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
                C_Timer.After(0, flushItemData)
            else
                flushItemData()
            end
        end
    end

    local function ensureItemCore()
        if itemCoreOn then return end
        itemCoreOn = true
        local ok1 = E.Register("GET_ITEM_INFO_RECEIVED", CORE_ITEM_KEY, onItemCore, { mode = "now" })
        local ok2 = E.Register("ITEM_DATA_LOAD_RESULT", CORE_ITEM_KEY, onItemCore, { mode = "now" })
        if not ok1 and not ok2 then itemCoreOn = false end
    end

    function BB.OnChanged(key, fn)
        ensureBagCore()
        return E.Register(TOPIC_BAG, key, fn, { mode = "now" })
    end

    function BB.OffChanged(key)
        local ok = E.Unregister(TOPIC_BAG, key)
        if E.RegisteredCount(TOPIC_BAG) == 0 and bagCoreOn then
            E.Unregister("BAG_UPDATE_DELAYED", CORE_BAG_KEY)
            bagCoreOn = false
        end
        return ok
    end

    function BB.OnItemData(key, fn)
        ensureItemCore()
        return E.Register(TOPIC_ITEM, key, fn, { mode = "now" })
    end

    function BB.OffItemData(key)
        local ok = E.Unregister(TOPIC_ITEM, key)
        if E.RegisteredCount(TOPIC_ITEM) == 0 and itemCoreOn then
            E.Unregister("GET_ITEM_INFO_RECEIVED", CORE_ITEM_KEY)
            E.Unregister("ITEM_DATA_LOAD_RESULT", CORE_ITEM_KEY)
            itemCoreOn = false
        end
        return ok
    end

    function BB.Rev() return BC.bagRev end
    function BB.ItemRev() return BC.itemDataRev end
end)()
