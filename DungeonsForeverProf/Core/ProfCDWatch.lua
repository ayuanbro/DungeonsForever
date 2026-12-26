local _, ns = ...
if type(ns) ~= "table" then ns = _G.DF_NS or {} end
local gns = _G.DF_NS

local format = string.format

local W = (type(gns) == "table" and type(gns.ProfCDWatch) == "table" and gns.ProfCDWatch)
    or (type(ns.ProfCDWatch) == "table" and ns.ProfCDWatch)
    or {}
ns.ProfCDWatch = W
if type(gns) == "table" and gns ~= ns then
    gns.ProfCDWatch = W
end

local KEEP_SEC = 45 * 86400
local TICK_WRAP = 4294967.296
local TICK_HALF = 2147483.648
local MAX_SANE_CD = 30 * 86400
local REPAIR_MARGIN = 10 * 86400
local fallbackStore = nil

local function getDS()
    return ns.ProfDataStore or (type(gns) == "table" and gns.ProfDataStore) or nil
end

local function getAPI()
    return ns.ProfAPI or (type(gns) == "table" and gns.ProfAPI) or nil
end

local function getDB()
    return ns.ProfDB or (type(gns) == "table" and gns.ProfDB) or nil
end

local function getPricingCfg()
    return ns.PricingConfig or (type(gns) == "table" and gns.PricingConfig) or nil
end

local function getRouteAuto()
    return ns.ProfRouteAuto or (type(gns) == "table" and gns.ProfRouteAuto) or nil
end

local function getBridge()
    return ns.ProfHostBridge or (type(gns) == "table" and gns.ProfHostBridge) or nil
end

local function getZoneHint()
    local b = getBridge()
    return b and type(b.ZoneHint) == "function" and b.ZoneHint() or nil
end

local function getProfModule()
    return ns.ProfModule or (type(gns) == "table" and gns.ProfModule) or nil
end

local function tr(key)
    local b = getBridge()
    if b and type(b.L) == "function" then return b.L(key) end
    return key
end

local function now()
    if type(_G.time) == "function" then return _G.time() end
    if type(os) == "table" and type(os.time) == "function" then return os.time() end
    return 0
end

local function clock()
    local f = _G.GetTime
    return type(f) == "function" and f() or 0
end

local function isSecret(v)
    if v == nil then return false end
    local fn = _G.issecretvalue
    if type(fn) == "function" then
        local ok, s = pcall(fn, v)
        if ok and s == true then return true end
    end
    local can = _G.canaccessvalue
    if type(can) == "function" then
        local ok, accessible = pcall(can, v)
        if ok and accessible == false then return true end
    end
    return false
end

local function isSecretTable(t)
    if isSecret(t) then return true end
    local fn = _G.issecrettable
    if type(fn) == "function" then
        local ok, s = pcall(fn, t)
        if ok and s == true then return true end
    end
    local can = _G.canaccesstable
    if type(can) == "function" then
        local ok, accessible = pcall(can, t)
        if ok and accessible == false then return true end
    end
    return false
end

local function safeNum(v)
    if isSecret(v) or type(v) ~= "number" then return nil end
    return v
end

local function safeStr(v)
    if isSecret(v) or type(v) ~= "string" then return nil end
    return v
end

local function inCombat()
    local fn = _G.InCombatLockdown
    if type(fn) ~= "function" then return false end
    local ok, v = pcall(fn)
    return ok and v == true
end

local function getRootDB()
    local DB = getDB()
    if type(DB) == "function" or (type(DB) == "table" and type(getmetatable(DB)) == "table" and getmetatable(DB).__call) then
        local ok, res = pcall(DB)
        if ok and type(res) == "table" then return res end
    end
    if type(DB) == "table" and type(DB.Get) == "function" then
        local ok, res = pcall(DB.Get)
        if ok and type(res) == "table" then return res end
    end
    if not fallbackStore then
        fallbackStore = { chars = {}, cdWatch = {} }
    end
    return fallbackStore
end

local function cdWatchBucket()
    local db = getRootDB()
    if type(db.cdWatch) ~= "table" then db.cdWatch = {} end
    local cw = db.cdWatch
    if type(cw.records) ~= "table" then cw.records = {} end
    if type(cw.list) ~= "table" then cw.list = {} end
    if type(cw.know) ~= "table" then cw.know = {} end
    if type(cw.off) ~= "table" then cw.off = {} end
    if type(cw.todoOn) ~= "table" then cw.todoOn = {} end
    if type(cw.cls) ~= "table" then cw.cls = {} end
    return cw
end

local function store()
    return cdWatchBucket().records
end

local function list()
    return cdWatchBucket().list
end

local function know()
    return cdWatchBucket().know
end

local function offs()
    return cdWatchBucket().off
end

local function todoOns()
    return cdWatchBucket().todoOn
end

local function clsMap()
    return cdWatchBucket().cls
end

local TODO_DEF = { [17187] = true, [1317279] = true }
local slugOf

local LEGACY_SLUG = "legacy"
local LEGACY_CD_SPELL = 1225469
local LEGACY_TREE_ID = 1187
local LEGACY_NODE_110284 = 110284
local LEGACY_NAMES = {}
local LEGACY_NAME_DEF = { [1225469] = "潜心研究" }

local function legacyName(spell)
    if LEGACY_NAMES[spell] then return LEGACY_NAMES[spell] end
    local cs = _G.C_Spell
    if type(cs) == "table" and type(cs.GetSpellInfo) == "function" then
        local ok, si = pcall(cs.GetSpellInfo, spell)
        if ok and type(si) == "table" and type(si.name) == "string" and si.name ~= "" then
            LEGACY_NAMES[spell] = si.name
            return si.name
        end
    end
    local nm = LEGACY_NAME_DEF[spell] or ("#" .. tostring(spell))
    LEGACY_NAMES[spell] = nm
    return nm
end

local function legacyNodeRank(info)
    if type(info) ~= "table" then return 0 end
    local r = tonumber(info.ranksPurchased) or tonumber(info.currentRank) or tonumber(info.activeRank)
    return r or 0
end

local function legacyLearned()
    local ct = _G.C_Traits
    if type(ct) == "table" then
        if type(ct.GetConfigIDByTreeID) == "function" and type(ct.GetNodeInfo) == "function" then
            local okCfg, cid = pcall(ct.GetConfigIDByTreeID, LEGACY_TREE_ID)
            if okCfg and type(cid) == "number" and cid > 0 then
                local okNode, info = pcall(ct.GetNodeInfo, cid, LEGACY_NODE_110284)
                if okNode and legacyNodeRank(info) > 0 then return true end
            end
        end
        if type(ct.GetConfigsByType) == "function" and type(ct.GetNodeInfo) == "function" then
            local cfgs = ({ pcall(ct.GetConfigsByType, 3) })[2]
            if type(cfgs) == "table" then
                for i = 1, #cfgs do
                    local cid = cfgs[i]
                    if type(cid) == "number" and cid > 0 then
                        local okNode, info = pcall(ct.GetNodeInfo, cid, LEGACY_NODE_110284)
                        if okNode and legacyNodeRank(info) > 0 then return true end
                    end
                end
            end
        end
    end
    local checks = {
        _G.C_SpellBook and _G.C_SpellBook.IsSpellKnown,
        _G.IsSpellKnown,
        _G.IsPlayerSpell,
        _G.C_Spell and _G.C_Spell.IsSpellKnown,
    }
    for i = 1, #checks do
        local fn = checks[i]
        if type(fn) == "function" then
            local ok, v = pcall(fn, LEGACY_CD_SPELL)
            if ok and v == true then return true end
        end
    end
    return false
end

local function legacyEntries()
    return {
        {
            spell = LEGACY_CD_SPELL,
            slug = LEGACY_SLUG,
            name = legacyName(LEGACY_CD_SPELL),
        },
    }
end

local ITEM_COOLDOWNS = {
    {
        spell = 19566,
        slug = "leatherworking",
        skillLineID = 165,
        reqSkill = 250,
        useItemID = 15846,
        outputItemID = 15409,
        reagents = { { 8150, 1 } },
    },
}
local ITEM_CD_BY_SPELL = {}
local ITEM_CD_BY_SLUG = {}
for i = 1, #ITEM_COOLDOWNS do
    local e = ITEM_COOLDOWNS[i]
    ITEM_CD_BY_SPELL[e.spell] = e
    local bucket = ITEM_CD_BY_SLUG[e.slug]
    if not bucket then
        bucket = {}
        ITEM_CD_BY_SLUG[e.slug] = bucket
    end
    bucket[#bucket + 1] = e
end
local legacyList = legacyEntries()
for i = 1, #legacyList do
    local e = legacyList[i]
    ITEM_CD_BY_SPELL[e.spell] = e
    local bucket = ITEM_CD_BY_SLUG[e.slug]
    if not bucket then
        bucket = {}
        ITEM_CD_BY_SLUG[e.slug] = bucket
    end
    bucket[#bucket + 1] = e
end

function W.TodoOn(spell)
    local v = todoOns()[spell]
    if v ~= nil then return v == true end
    if offs()[spell] == true then return false end
    return TODO_DEF[spell] == true
end

function W.SetTodo(spell, on)
    if type(spell) ~= "number" then return false end
    on = (on == true)
    if W.TodoOn(spell) == on and todoOns()[spell] ~= nil then return false end
    local o = todoOns()
    if on then
        o[spell] = true
        local slug = slugOf(spell)
        if type(slug) == "string" and slug ~= "" then W.Mark(spell, slug) end
    else
        o[spell] = false
    end
    offs()[spell] = nil
    local pd = getProfModule()
    if pd and pd.RequestRender then pcall(pd.RequestRender) end
    local zh = getZoneHint()
    if zh and zh.RefreshSoft then pcall(zh.RefreshSoft, true) end
    return true
end

function W.Enabled(spell)
    return W.TodoOn(spell)
end

function W.SetEnabled(spell, on)
    return W.SetTodo(spell, on)
end

W.Store = store

local function hasSurname()
    if type(_G.RegionalUniqueNamesEnabled) ~= "function" then return false end
    local ok, v = pcall(_G.RegionalUniqueNamesEnabled)
    return ok and v == true
end

local function nameParts()
    local n, s2
    if type(_G.UnitNameUnmodified) == "function" then
        local ok, a, b = pcall(_G.UnitNameUnmodified, "player")
        if ok then n, s2 = safeStr(a), safeStr(b) end
    end
    if (type(n) ~= "string" or n == "") and type(_G.UnitName) == "function" then
        local ok, a = pcall(_G.UnitName, "player")
        local sa = ok and safeStr(a) or nil
        if sa then n = sa end
    end
    if type(s2) ~= "string" or s2 == "" then s2 = nil end
    if s2 and not hasSurname() then s2 = nil end
    return n, s2
end

function W.Name()
    local n, s2 = nameParts()
    if type(n) ~= "string" or n == "" then return "?" end
    if s2 and s2 ~= n then return n .. " " .. s2 end
    return n
end

function W.CharKey()
    local DB = getDB()
    if type(DB) == "table" and type(DB.CharacterKey) == "function" then
        return DB.CharacterKey()
    end
    if type(_G.UnitGUID) == "function" then
        local ok, guid = pcall(_G.UnitGUID, "player")
        guid = ok and safeStr(guid) or nil
        if guid and guid ~= "" then
            return guid
        end
    end
    local r
    if type(_G.GetRealmName) == "function" then
        local ok, v = pcall(_G.GetRealmName)
        v = ok and safeStr(v) or nil
        if v and v ~= "" then r = v end
    end
    local nm = W.Name()
    if nm ~= "?" or r then
        return "offline:" .. nm .. "-" .. tostring(r or "?")
    end
    return "offline:player"
end

local function charName()
    return W.Name()
end

local function charClass()
    if type(_G.UnitClass) ~= "function" then return nil end
    local ok, _, token, id = pcall(_G.UnitClass, "player")
    if not ok then return nil end
    token = safeStr(token)
    if token and token ~= "" then return token end
    id = safeStr(id)
    if id and id ~= "" then return id end
    return nil
end

local function syncCharacterMeta(key)
    local DB = getDB()
    if type(DB) == "table" and type(DB.CharacterMeta) == "function" and key == W.CharKey() then
        pcall(DB.CharacterMeta, key)
    end
end

local function clsOf(key, rec)
    if type(rec) == "table" and type(rec.cls) == "string" then return rec.cls end
    local db = getRootDB()
    if type(db.chars) == "table" and type(db.chars[key]) == "table" and type(db.chars[key].class) == "string" then
        return db.chars[key].class
    end
    local t = clsMap()
    if type(t[key]) == "string" then return t[key] end
    if key == W.CharKey() then return charClass() end
    return nil
end

local function baseCD(spell)
    local cs = _G.C_Spell
    if type(cs) == "table" and type(cs.GetSpellBaseCooldown) == "function" then
        local ok, ms = pcall(cs.GetSpellBaseCooldown, spell)
        ms = ok and safeNum(ms) or nil
        if ms then return ms > 0 end
    end
    local f = _G.GetSpellBaseCooldown
    if type(f) == "function" then
        local ok, ms = pcall(f, spell)
        ms = ok and safeNum(ms) or nil
        if ms then return ms > 0 end
    end
    return nil
end

local FALLBACK_SKILLLINE_TO_SLUG = {
    [171] = "alchemy",
    [164] = "blacksmithing",
    [185] = "cooking",
    [2939] = "cooking",
    [333] = "enchanting",
    [202] = "engineering",
    [129] = "first-aid",
    [2942] = "first-aid",
    [356] = "fishing",
    [182] = "herbalism",
    [165] = "leatherworking",
    [186] = "mining",
    [2946] = "mining",
    [393] = "skinning",
    [197] = "tailoring",
}

local function skillLineToSlug(sid)
    if type(sid) ~= "number" or sid <= 0 then return nil end
    local DS = getDS()
    if DS and type(DS.SkillLineToSlug) == "function" then
        local s = DS.SkillLineToSlug(sid)
        if type(s) == "string" and s ~= "" then return s end
    end
    return FALLBACK_SKILLLINE_TO_SLUG[sid]
end

local function playerLearnedProfs()
    local gp, gpi = _G.GetProfessions, _G.GetProfessionInfo
    if type(gp) ~= "function" or type(gpi) ~= "function" then
        return nil, nil, false
    end
    local ok, p1, p2, p3, p4, p5, p6 = pcall(gp)
    if not ok then return nil, nil, false end
    local slots = { p1, p2, p3, p4, p5, p6 }
    local ranksBySlug = {}
    local slugs = {}
    local loaded = false
    for i = 1, 6 do
        local idx = safeNum(slots[i])
        if idx then
            local oki, _, _, cur, _, _, _, sid = pcall(gpi, idx)
            sid = oki and safeNum(sid) or nil
            if sid and sid > 0 then
                loaded = true
                local rank = safeNum(cur) or 0
                local slug = skillLineToSlug(sid)
                if slug then
                    slugs[slug] = true
                    if not ranksBySlug[slug] or rank > ranksBySlug[slug] then
                        ranksBySlug[slug] = rank
                    end
                end
            end
        end
    end
    if not loaded then return nil, nil, false end
    return ranksBySlug, slugs, true
end

local function playerHasItem(itemID)
    if type(itemID) ~= "number" or itemID <= 0 then return nil end
    local ci = _G.C_Item
    if type(ci) == "table" and type(ci.GetItemCount) == "function" then
        local ok, n = pcall(ci.GetItemCount, itemID, false, false, false)
        n = ok and safeNum(n) or nil
        if n then return n > 0 end
    end
    local fn = _G.GetItemCount
    if type(fn) == "function" then
        local ok, n = pcall(fn, itemID)
        n = ok and safeNum(n) or nil
        if n then return n > 0 end
    end
    return nil
end

local function calcCooldownLeft(st, du, nowClk)
    if type(st) ~= "number" or type(du) ~= "number" or st <= 0 or du <= 0 then return nil, false end
    if type(nowClk) ~= "number" then nowClk = clock() end
    if st > nowClk then
        if (st - nowClk) > TICK_HALF then
            st = st - TICK_WRAP
        elseif (st - nowClk) > 60 then
            return nil, false
        end
    end
    local left = st + du - nowClk
    if left <= 0 then return nil, true end
    if left > du + 60 then
        local unwrapped = left - TICK_WRAP
        if unwrapped <= 0 then return nil, true end
        if unwrapped <= du + 60 then
            left = unwrapped
        else
            return nil, false
        end
    end
    if left > du then left = du end
    if left > MAX_SANE_CD then return nil, false end
    return left, false
end

local function liveItemCD(itemID)
    if type(itemID) ~= "number" or itemID <= 0 then return nil, nil, false end
    local function tryFn(fn)
        if type(fn) ~= "function" then return nil, nil, false end
        local ok, st, du, en = pcall(fn, itemID)
        if not ok then return nil, nil, false end
        st, du = safeNum(st), safeNum(du)
        if st and du and not isSecret(en) then
            if st > 0 and du > 60 and en ~= 0 and en ~= false then
                local left, expired = calcCooldownLeft(st, du, clock())
                if left then return left, du, true end
                if expired then return nil, nil, true end
                return nil, nil, false
            end
            return nil, nil, true
        end
        return nil, nil, false
    end
    local cc = _G.C_Container
    if type(cc) == "table" and type(cc.GetItemCooldown) == "function" then
        local left, du, handled = tryFn(cc.GetItemCooldown)
        if handled then return left, du, true end
    end
    local ci = _G.C_Item
    if type(ci) == "table" and type(ci.GetItemCooldown) == "function" then
        local left, du, handled = tryFn(ci.GetItemCooldown)
        if handled then return left, du, true end
    end
    local left, du, handled = tryFn(_G.GetItemCooldown)
    if handled then return left, du, true end
    return nil, nil, false
end

local function liveCD(spell)
    if isSecret(spell) or type(spell) ~= "number" or spell <= 0 then return nil, nil, false end
    local ic = ITEM_CD_BY_SPELL[spell]
    if ic then
        local ileft, idu, handled = liveItemCD(ic.useItemID)
        if ileft then return ileft, idu, true end
        if handled then return nil, nil, true end
    end
    local minDur = ic and 60 or 2
    local confirmed = false
    local api = _G.C_Spell
    if type(api) == "table" and type(api.GetSpellCooldownDuration) == "function" then
        local ok, durObj = pcall(api.GetSpellCooldownDuration, spell, true)
        if ok and durObj ~= nil and not isSecret(durObj) then
            local hasSec = false
            if type(durObj.HasSecretValues) == "function" then
                local okS, s = pcall(durObj.HasSecretValues, durObj)
                if not okS or s == true then hasSec = true end
            end
            if not hasSec then
                local isZero = false
                if type(durObj.IsZero) == "function" then
                    local okZ, z = pcall(durObj.IsZero, durObj)
                    if okZ and z == true then isZero = true end
                end
                local rem, tot
                if type(durObj.GetRemainingDuration) == "function" then
                    local okR, r = pcall(durObj.GetRemainingDuration, durObj)
                    rem = okR and safeNum(r) or nil
                end
                if type(durObj.GetTotalDuration) == "function" then
                    local okT, t = pcall(durObj.GetTotalDuration, durObj)
                    tot = okT and safeNum(t) or nil
                end
                if rem and rem > 0 and tot and tot > minDur and rem <= MAX_SANE_CD then
                    return rem, tot, true
                end
                if isZero or (rem == 0 and tot == 0) then
                    confirmed = true
                end
            end
        end
    end
    if type(api) == "table" and type(api.GetSpellCooldown) == "function" then
        local ok, sc = pcall(api.GetSpellCooldown, spell)
        if ok and type(sc) == "table" and not isSecretTable(sc) then
            local onGCD = (not isSecret(sc.isOnGCD)) and sc.isOnGCD == true
            local disabled = (not isSecret(sc.isEnabled)) and sc.isEnabled == false
            local st, du = safeNum(sc.startTime), safeNum(sc.duration)
            local remRec = safeNum(sc.timeUntilEndOfStartRecovery)
            if not onGCD and not disabled and du and du > minDur then
                if remRec and remRec > 0 and remRec <= du + 60 and remRec <= MAX_SANE_CD then
                    local left = remRec <= du and remRec or du
                    return left, du, true
                end
                if st and st > 0 then
                    local left, expired = calcCooldownLeft(st, du, clock())
                    if left then return left, du, true end
                    if expired then confirmed = true end
                end
            elseif (st == 0 and du == 0) or onGCD then
                confirmed = true
            end
        end
    end
    local gsc = _G.GetSpellCooldown
    if type(gsc) == "function" then
        local ok, st, du, en = pcall(gsc, spell)
        if ok and not isSecret(en) then
            st, du = safeNum(st), safeNum(du)
            if st and du then
                if st > 0 and du > minDur and en ~= 0 and en ~= false then
                    local left, expired = calcCooldownLeft(st, du, clock())
                    if left then return left, du, true end
                    if expired then confirmed = true end
                elseif st == 0 and du == 0 then
                    confirmed = true
                end
            end
        end
    end
    if not ic then
        local ct = _G.C_TradeSkillUI
        if type(ct) == "table" and type(ct.GetRecipeCooldown) == "function" then
            local ok, sec = pcall(ct.GetRecipeCooldown, spell)
            sec = ok and safeNum(sec) or nil
            if sec and sec > 0 and sec <= MAX_SANE_CD then return sec, sec, true end
        end
    end
    return nil, nil, confirmed
end

local knownCDSpellSet = {}
for spell, ic in pairs(ITEM_CD_BY_SPELL) do
    knownCDSpellSet[spell] = ic.slug
end

function W.Mark(spell, slug)
    if type(spell) ~= "number" or type(slug) ~= "string" then return false end
    knownCDSpellSet[spell] = slug
    local l = list()
    if l[spell] == slug then return false end
    l[spell] = slug
    return true
end

function W.UnmarkChar(spell, key)
    local k = know()
    local marks = k[key]
    if type(marks) ~= "table" then return false end
    if marks[spell] == nil then return false end
    marks[spell] = nil
    return true
end

function W.MarkChar(spell, key, nm)
    if type(spell) ~= "number" or type(key) ~= "string" or key == "" then return false end
    local k = know()
    local marks = k[key]
    if type(marks) ~= "table" then
        marks = {}
        k[key] = marks
    end
    syncCharacterMeta(key)
    local cm = clsMap()
    local c = charClass()
    if c and key == W.CharKey() then cm[key] = c end
    local val = nm or key
    if marks[spell] == val then return false end
    marks[spell] = val
    local cw = cdWatchBucket()
    local rm = cw.removed
    if type(rm) == "table" and type(rm[spell]) == "table" then
        rm[spell][key] = nil
        if next(rm[spell]) == nil then rm[spell] = nil end
    end
    return true
end

local function removedSet()
    local cw = cdWatchBucket()
    if type(cw.removed) ~= "table" then cw.removed = {} end
    return cw.removed
end

local function isRemoved(spell, key)
    local by = removedSet()[spell]
    return type(by) == "table" and by[key] == true
end

local function markRemoved(spell, key)
    local rm = removedSet()
    local by = rm[spell]
    if type(by) ~= "table" then
        by = {}
        rm[spell] = by
    end
    by[key] = true
end

local function notifyChanged()
    local pd = getProfModule()
    if pd and pd.RequestRender then pcall(pd.RequestRender) end
    local zh = getZoneHint()
    if zh and zh.ScheduleSoft then pcall(zh.ScheduleSoft, 1) end
end

local function reconcileRemoved()
    local k = know()
    local rm = removedSet()
    for spell, by in pairs(rm) do
        if type(by) == "table" then
            for key in pairs(by) do
                local marks = k[key]
                if type(marks) == "table" and marks[spell] ~= nil then
                    marks[spell] = nil
                    local cdBy = store()[spell]
                    if type(cdBy) == "table" then cdBy[key] = nil end
                    by[key] = nil
                end
            end
            if next(by) == nil then rm[spell] = nil end
        else
            rm[spell] = nil
        end
    end
    return rm
end

function W.RemoveChar(spell, key)
    if type(spell) ~= "number" or type(key) ~= "string" or key == "" then return false end
    local changed = false
    local k = know()
    local marks = k[key]
    if type(marks) == "table" and marks[spell] ~= nil then
        marks[spell] = nil
        changed = true
    end
    local by = store()[spell]
    if type(by) == "table" and by[key] ~= nil then
        by[key] = nil
        changed = true
    end
    if changed or key == W.CharKey() then
        markRemoved(spell, key)
        notifyChanged()
        return true
    end
    return false
end

function W.RemoveEntry(spell, key)
    if type(spell) ~= "number" or type(key) ~= "string" or key == "" then return false end
    reconcileRemoved()
    return W.RemoveChar(spell, key)
end

local function recipeInfo(spell)
    local api = _G.C_TradeSkillUI
    if type(api) ~= "table" or type(api.GetRecipeInfo) ~= "function" then return nil end
    local ok, info = pcall(api.GetRecipeInfo, spell)
    if ok and type(info) == "table" then return info end
    return nil
end

local function openRecipes()
    local api = _G.C_TradeSkillUI
    if type(api) ~= "table" or type(api.GetAllRecipeIDs) ~= "function" then return nil end
    local ok, ids = pcall(api.GetAllRecipeIDs)
    if not ok or type(ids) ~= "table" or #ids == 0 then return nil end
    if type(api.IsDataSourceChanging) == "function" then
        local ok2, changing = pcall(api.IsDataSourceChanging)
        if ok2 and changing == true then return nil end
    end
    if type(api.IsTradeSkillReady) == "function" then
        local ok3, ready = pcall(api.IsTradeSkillReady)
        if ok3 and ready == false then return nil end
    end
    local set = {}
    for i = 1, #ids do
        local id = ids[i]
        if type(id) == "number" then set[id] = true end
    end
    return set
end

local function openTradeSkillSlug()
    local api = _G.C_TradeSkillUI
    if type(api) ~= "table" or type(api.GetBaseProfessionInfo) ~= "function" then return nil end
    local ok, info = pcall(api.GetBaseProfessionInfo)
    if not ok or type(info) ~= "table" then return nil end
    local pid = safeNum(info.professionID)
    if pid and pid > 0 then return skillLineToSlug(pid) end
    return nil
end

local function confirmedUnlearned(spell, info, cachedOpen)
    if type(info) ~= "table" or info.learned ~= false then return false end
    if type(info.recipeID) == "number" and info.recipeID ~= spell then return false end
    local set = cachedOpen
    if set == nil then set = openRecipes() end
    return type(set) == "table" and set[spell] == true
end

local function slugOfReadOnly(spell)
    local ic = ITEM_CD_BY_SPELL[spell]
    if ic then return ic.slug end
    local kslug = knownCDSpellSet[spell]
    if type(kslug) == "string" then return kslug end
    local l = list()
    if type(l[spell]) == "string" then return l[spell] end
    local DS = getDS()
    if DS and type(DS.RecipeProfession) == "function" then
        local slug = DS.RecipeProfession(spell)
        if type(slug) == "string" and slug ~= "" then return slug end
    end
    return nil
end

slugOf = function(spell)
    local ic = ITEM_CD_BY_SPELL[spell]
    if ic then
        W.Mark(spell, ic.slug)
        return ic.slug
    end
    local l = list()
    if type(l[spell]) == "string" then return l[spell] end
    local DS = getDS()
    if DS and type(DS.RecipeProfession) == "function" then
        local slug = DS.RecipeProfession(spell)
        if type(slug) == "string" and slug ~= "" then
            W.Mark(spell, slug)
            return slug
        end
    end
    return nil
end

local function recipeEntryDS(slug, spell)
    local DS = getDS()
    if not DS then return nil end
    if type(slug) == "string" and type(DS.Recipes) == "function" then
        local bucket = DS.Recipes(slug)
        if type(bucket) == "table" and type(bucket.recipes) == "table" and type(bucket.recipes[spell]) == "table" then
            return bucket.recipes[spell]
        end
    end
    if type(DS.Recipe) == "function" then
        return DS.Recipe(spell)
    end
    return nil
end

local function isCraftableCooldownRecipe(rec)
    if type(rec) ~= "table" then return false end
    if rec.availability ~= "live" then return false end
    if rec.categoryKey == "camping" then return false end
    if rec.outputKind == "effect" then return false end
    if type(rec.outputItemID) ~= "number" or rec.outputItemID <= 0 then return false end
    return (type(rec.cooldownSeconds) == "number" and rec.cooldownSeconds > 0)
        or (type(rec.cooldownGroup) == "string" and rec.cooldownGroup ~= "")
end

local function hasRecipeCooldown(spell, rec)
    if ITEM_CD_BY_SPELL[spell] then return true end
    if type(rec) == "table" then
        if rec.availability ~= "live" then return false end
        if rec.categoryKey == "camping" or rec.outputKind == "effect" then return false end
        if type(rec.outputItemID) ~= "number" or rec.outputItemID <= 0 then return false end
        if type(rec.cooldownSeconds) == "number" and rec.cooldownSeconds > 0 then return true end
        if type(rec.cooldownGroup) == "string" and rec.cooldownGroup ~= "" then return true end
        return baseCD(spell) == true
    end
    return baseCD(spell) == true
end

local cdCacheDS = nil
local cdCacheFP = nil
local cdSpellsCache = {}
local cdOutputCache = {}
local hasCDCache = {}
local recipeProfSetCache = nil

local function ensureCacheOwner()
    local DS = getDS()
    local fp = (DS and type(DS.Fingerprint) == "function" and DS.Fingerprint()) or nil
    if DS ~= cdCacheDS or fp ~= cdCacheFP then
        cdCacheDS = DS
        cdCacheFP = fp
        cdSpellsCache = {}
        cdOutputCache = {}
        hasCDCache = {}
        recipeProfSetCache = nil
    end
    return DS
end

local function hasEagerCooldownIndex(DS)
    if not DS then return false end
    if type(DS.HasCooldownIndex) == "function" then
        return DS.HasCooldownIndex() == true
    end
    if type(DS.CooldownRecipes) == "function" then
        return type(DS.CooldownRecipes()) == "table"
    end
    return false
end

local function cooldownOutputFromIndex(slug, spell)
    if type(spell) ~= "number" then return nil end
    local DS = ensureCacheOwner()
    local cached = cdOutputCache[spell]
    if cached ~= nil then return cached end
    if hasEagerCooldownIndex(DS) and type(DS.CooldownRecipes) == "function" then
        local map = type(slug) == "string" and slug ~= "" and DS.CooldownRecipes(slug) or nil
        if type(map) == "table" and type(map[spell]) == "number" and map[spell] > 0 then
            cdOutputCache[spell] = map[spell]
            knownCDSpellSet[spell] = slug
            return map[spell]
        end
    end
    return nil
end

local function isRecipeProfession(DS, slug)
    if not DS or type(DS.RecipeProfessions) ~= "function" then return true end
    if recipeProfSetCache == nil then
        local profs = DS.RecipeProfessions()
        if type(profs) == "table" then
            recipeProfSetCache = {}
            for i = 1, #profs do
                if type(profs[i]) == "string" then
                    recipeProfSetCache[profs[i]] = true
                end
            end
        else
            return true
        end
    end
    return recipeProfSetCache[slug] == true
end

local function cooldownRecipeIds(slug)
    if type(slug) ~= "string" or slug == "" then return nil end
    local DS = ensureCacheOwner()
    local cached = cdSpellsCache[slug]
    if cached ~= nil then return cached end
    if hasEagerCooldownIndex(DS) and type(DS.CooldownRecipes) == "function" then
        local map = DS.CooldownRecipes(slug)
        local ids = {}
        if type(map) == "table" then
            for spell, outID in pairs(map) do
                if type(spell) == "number" and spell > 0 then
                    ids[#ids + 1] = spell
                    knownCDSpellSet[spell] = slug
                    if type(outID) == "number" and outID > 0 then
                        cdOutputCache[spell] = outID
                    end
                end
            end
            if #ids > 1 then table.sort(ids) end
        end
        cdSpellsCache[slug] = ids
        return ids
    end
    if not DS or type(DS.Recipes) ~= "function" or not isRecipeProfession(DS, slug) then
        cdSpellsCache[slug] = {}
        return cdSpellsCache[slug]
    end
    local ok, bucket = pcall(DS.Recipes, slug)
    local recipes = ok and type(bucket) == "table" and bucket.recipes or nil
    local ids = {}
    if type(recipes) == "table" then
        for spell, rec in pairs(recipes) do
            if type(spell) == "number" and isCraftableCooldownRecipe(rec) then
                ids[#ids + 1] = spell
                knownCDSpellSet[spell] = slug
                if type(rec.outputItemID) == "number" and rec.outputItemID > 0 then
                    cdOutputCache[spell] = rec.outputItemID
                end
            end
        end
        if #ids > 1 then table.sort(ids) end
    end
    cdSpellsCache[slug] = ids
    return ids
end

local function isKnownCooldownSpell(spell, slug)
    if ITEM_CD_BY_SPELL[spell] then return true end
    if knownCDSpellSet[spell] ~= nil then return true end
    if cooldownOutputFromIndex(slug, spell) ~= nil then return true end
    local l = list()
    if type(l[spell]) == "string" then
        knownCDSpellSet[spell] = l[spell]
        return true
    end
    if type(slug) == "string" and slug ~= "" then
        local ids = cooldownRecipeIds(slug)
        if type(ids) == "table" then
            for i = 1, #ids do
                if ids[i] == spell then return true end
            end
        end
    end
    return false
end

function W.HasCooldownRecipes(slug)
    if type(slug) ~= "string" or slug == "" then return false end
    ensureCacheOwner()
    local cached = hasCDCache[slug]
    if cached ~= nil then return cached end
    local icList = ITEM_CD_BY_SLUG[slug]
    if type(icList) == "table" and #icList > 0 then
        hasCDCache[slug] = true
        return true
    end
    local ids = cooldownRecipeIds(slug)
    local has = type(ids) == "table" and #ids > 0
    hasCDCache[slug] = has
    return has
end

local function repairExisting()
    local db = store()
    local t = now()
    local fixed = 0
    local lo = TICK_WRAP - REPAIR_MARGIN
    local hi = TICK_WRAP + REPAIR_MARGIN
    for _, by in pairs(db) do
        if type(by) == "table" then
            local drop = nil
            for key, rec in pairs(by) do
                if type(rec) == "table" and type(rec.u) == "number" then
                    local t0 = (type(rec.t) == "number" and rec.t > 0) and rec.t or t
                    local span = rec.u - t0
                    if span >= lo and span <= hi then
                        rec.u = rec.u - TICK_WRAP
                        if type(rec.d) == "number" and rec.d >= lo and rec.d <= hi then
                            rec.d = rec.d - TICK_WRAP
                            if rec.d < 0 then rec.d = 0 end
                        elseif type(rec.d) == "number" and rec.d > MAX_SANE_CD then
                            rec.d = math.max(0, rec.u - t0)
                        end
                        if type(rec.d) == "number" then
                            rec.s = rec.u - rec.d
                        end
                        fixed = fixed + 1
                    elseif span > MAX_SANE_CD then
                        drop = drop or {}
                        drop[#drop + 1] = key
                        fixed = fixed + 1
                    elseif type(rec.d) == "number" and rec.d >= lo and rec.d <= hi then
                        rec.d = rec.d - TICK_WRAP
                        if rec.d < 0 then rec.d = 0 end
                        rec.s = rec.u - rec.d
                        fixed = fixed + 1
                    end
                end
            end
            if drop then
                for i = 1, #drop do by[drop[i]] = nil end
            end
        end
    end
    return fixed
end

W.Repair = repairExisting

local function clearStaleRecord(spell, key)
    local db = store()
    local by = db[spell]
    if type(by) ~= "table" then return false end
    local rec = by[key]
    if type(rec) == "table" and type(rec.u) == "number" and rec.u > now() then
        by[key] = nil
        return true
    end
    return false
end

function W.Record(spell, slug, left, dur)
    if type(spell) ~= "number" or type(left) ~= "number" or left <= 0 or left > MAX_SANE_CD then return false end
    local key = W.CharKey()
    if isRemoved(spell, key) then return false end
    local d = (type(dur) == "number" and dur >= left and dur <= MAX_SANE_CD) and dur or left
    local t0 = now()
    local db = store()
    local by = db[spell]
    if type(by) ~= "table" then
        by = {}
        db[spell] = by
    end
    syncCharacterMeta(key)
    local rec = by[key]
    if type(rec) ~= "table" then
        rec = {}
        by[key] = rec
    end
    local stop = t0 + left
    local changed = (type(rec.u) ~= "number") or (math.abs(rec.u - stop) > 3) or rec.prof ~= slug
    rec.u = stop
    rec.d = d
    rec.s = stop - d
    rec.t = t0
    rec.prof = slug
    rec.n = charName()
    local c = charClass()
    rec.cls = c or rec.cls
    if rec.cls then clsMap()[key] = rec.cls end
    return changed
end

function W.Observe(spell, slug)
    if isSecret(spell) or type(spell) ~= "number" or spell <= 0 then return false end
    local ic = ITEM_CD_BY_SPELL[spell]
    if ic then
        slug = ic.slug
        local left, dur, handled = liveCD(spell)
        if not left then
            if handled and (ic.slug == LEGACY_SLUG or playerHasItem(ic.useItemID) == true) then
                return clearStaleRecord(spell, W.CharKey())
            end
            return false
        end
        W.Mark(spell, slug)
        W.MarkChar(spell, W.CharKey(), charName())
        return W.Record(spell, slug, left, dur)
    end
    if type(slug) ~= "string" then slug = slugOf(spell) end
    if type(slug) ~= "string" then return false end
    local rds = recipeEntryDS(slug, spell)
    if type(rds) == "table" and (rds.categoryKey == "camping" or rds.outputKind == "effect"
        or type(rds.outputItemID) ~= "number" or rds.outputItemID <= 0) then
        return false
    end
    local left, dur, handled = liveCD(spell)
    if not left then
        if handled then
            return clearStaleRecord(spell, W.CharKey())
        end
        return false
    end
    return W.Record(spell, slug, left, dur)
end

local eligibleItemCDCache = nil

local function hasEligibleItemCD(ranksBySlug, profsLoaded)
    if ranksBySlug == nil and eligibleItemCDCache ~= nil then return eligibleItemCDCache end
    if profsLoaded == nil then
        ranksBySlug, _, profsLoaded = playerLearnedProfs()
    end
    local key = W.CharKey()
    local marks = know()[key]
    local eligible = false
    for i = 1, #ITEM_COOLDOWNS do
        local ic = ITEM_COOLDOWNS[i]
        local rank = ranksBySlug and ranksBySlug[ic.slug] or nil
        if (type(rank) == "number" and rank >= (ic.reqSkill or 1))
            or (type(marks) == "table" and marks[ic.spell] ~= nil)
            or playerHasItem(ic.useItemID) == true then
            eligible = true
            break
        end
    end
    if profsLoaded then
        eligibleItemCDCache = eligible
        return eligible
    end
    return eligible or (type(_G.GetProfessions) ~= "function")
end

local function charHasAnyMark(key)
    local marks = know()[key]
    return type(marks) == "table" and next(marks) ~= nil
end

local function charHasMarkedSlug(key, slug)
    local marks = know()[key]
    if type(marks) ~= "table" then return false end
    local l = list()
    for spell in pairs(marks) do
        if type(spell) == "number" then
            local s = l[spell] or (ITEM_CD_BY_SPELL[spell] and ITEM_CD_BY_SPELL[spell].slug) or knownCDSpellSet[spell]
            if s == slug then return true end
        end
    end
    return false
end

local function pruneDroppedProfMarks(key, learnedSlugs)
    if type(learnedSlugs) ~= "table" then return 0 end
    local marks = know()[key]
    if type(marks) ~= "table" then return 0 end
    local l = list()
    local db = store()
    local toDrop = nil
    for spell in pairs(marks) do
        if type(spell) == "number" then
            local s = l[spell] or (ITEM_CD_BY_SPELL[spell] and ITEM_CD_BY_SPELL[spell].slug) or knownCDSpellSet[spell]
            if type(s) == "string" and s ~= "" and s ~= LEGACY_SLUG and not learnedSlugs[s] then
                toDrop = toDrop or {}
                toDrop[#toDrop + 1] = spell
            end
        end
    end
    if not toDrop then return 0 end
    local changed = 0
    for i = 1, #toDrop do
        local spell = toDrop[i]
        if W.UnmarkChar(spell, key) then changed = changed + 1 end
        local by = db[spell]
        if type(by) == "table" and by[key] ~= nil then
            by[key] = nil
            changed = changed + 1
        end
    end
    return changed
end

local function scanItemCooldowns(slug, ranksBySlug, profsLoaded)
    local entries = slug and ITEM_CD_BY_SLUG[slug] or ITEM_COOLDOWNS
    if type(entries) ~= "table" or #entries == 0 then return 0 end
    if profsLoaded == nil then
        ranksBySlug, _, profsLoaded = playerLearnedProfs()
    end
    local hit = 0
    local key, nm = W.CharKey(), charName()
    local db = store()
    for i = 1, #entries do
        local ic = entries[i]
        W.Mark(ic.spell, ic.slug)
        local rank = ranksBySlug and ranksBySlug[ic.slug] or (profsLoaded and 0 or nil)
        local left, dur, handled = liveCD(ic.spell)
        local eligible
        if ic.slug == LEGACY_SLUG then
            eligible = legacyLearned() or (left ~= nil)
        else
            eligible = (type(rank) == "number" and rank >= (ic.reqSkill or 1)) or (left ~= nil)
        end
        if eligible then
            if W.MarkChar(ic.spell, key, nm) then hit = hit + 1 end
            if left then
                if W.Record(ic.spell, ic.slug, left, dur) then hit = hit + 1 end
            elseif handled and (ic.slug == LEGACY_SLUG or playerHasItem(ic.useItemID) == true) then
                if clearStaleRecord(ic.spell, key) then hit = hit + 1 end
            end
        elseif profsLoaded then
            if W.UnmarkChar(ic.spell, key) then hit = hit + 1 end
            local by = db[ic.spell]
            if type(by) == "table" and by[key] ~= nil then
                by[key] = nil
                hit = hit + 1
            end
        end
    end
    return hit
end

local function scanRows(slug, ranksBySlug, profsLoaded)
    local hit = 0
    local ids = cooldownRecipeIds(slug)
    local extra = nil
    local l = list()
    for spell, s in pairs(l) do
        if type(spell) == "number" and s == slug and not ITEM_CD_BY_SPELL[spell] then
            local inStatic = false
            if type(ids) == "table" then
                for i = 1, #ids do
                    if ids[i] == spell then inStatic = true; break end
                end
            end
            if not inStatic then
                local rec = recipeEntryDS(slug, spell)
                if rec == nil or hasRecipeCooldown(spell, rec) then
                    extra = extra or {}
                    extra[#extra + 1] = spell
                end
            end
        end
    end
    local hasIds = (type(ids) == "table" and #ids > 0) or (extra ~= nil)
    if hasIds then
        local key, nm = W.CharKey(), charName()
        local db = store()
        local openSet = false
        local function checkSpell(spell)
            W.Mark(spell, slug)
            local info = recipeInfo(spell)
            if info and info.learned == true then
                if W.MarkChar(spell, key, nm) then hit = hit + 1 end
                local left, dur, handled = liveCD(spell)
                if left then
                    if W.Record(spell, slug, left, dur) then hit = hit + 1 end
                elseif handled then
                    if clearStaleRecord(spell, key) then hit = hit + 1 end
                end
            elseif type(info) == "table" and info.learned == false then
                if openSet == false then openSet = openRecipes() end
                if confirmedUnlearned(spell, info, openSet) then
                    if W.UnmarkChar(spell, key) then hit = hit + 1 end
                    local by = db[spell]
                    if type(by) == "table" and by[key] ~= nil then
                        by[key] = nil
                        hit = hit + 1
                    end
                end
            end
        end
        if type(ids) == "table" then
            for i = 1, #ids do checkSpell(ids[i]) end
        end
        if extra then
            if #extra > 1 then table.sort(extra) end
            for i = 1, #extra do checkSpell(extra[i]) end
        end
    end
    hit = hit + scanItemCooldowns(slug, ranksBySlug, profsLoaded)
    return hit
end

local scanGen = 0
local scanTimerArmed = false
local scanPendingAll = false
local scanPendingSlugs = {}
local bagTimerArmed = false
local pendingBagAfterCombat = false
local pendingScanAfterCombat = false
local pendingCastTimers = {}

local function setFrameEvent(f, event, on)
    if type(f) ~= "table" then return end
    if on then
        if type(f.RegisterEvent) == "function" then pcall(f.RegisterEvent, f, event) end
    else
        if type(f.UnregisterEvent) == "function" then pcall(f.UnregisterEvent, f, event) end
    end
end

local function setFrameUnitEvent(f, event, unit, on)
    if type(f) ~= "table" then return end
    if on then
        if type(f.RegisterUnitEvent) == "function" then
            pcall(f.RegisterUnitEvent, f, event, unit)
        elseif type(f.RegisterEvent) == "function" then
            pcall(f.RegisterEvent, f, event)
        end
    else
        if type(f.UnregisterEvent) == "function" then pcall(f.UnregisterEvent, f, event) end
    end
end

local function syncRegenEvent()
    local f = W.__ef
    if not f then return end
    setFrameEvent(f, "PLAYER_REGEN_ENABLED", pendingBagAfterCombat or pendingScanAfterCombat)
end

local function armCombatDefer(deferBag, deferScan)
    if deferBag then pendingBagAfterCombat = true end
    if deferScan then pendingScanAfterCombat = true end
    syncRegenEvent()
end

local function hasLearnedCooldownInterest(learnedSlugs, profsLoaded)
    if not profsLoaded or type(learnedSlugs) ~= "table" then
        return type(_G.GetProfessions) ~= "function"
    end
    if charHasAnyMark(W.CharKey()) then return true end
    local DS = ensureCacheOwner()
    local hasIndex = hasEagerCooldownIndex(DS)
    for slug in pairs(learnedSlugs) do
        local icList = ITEM_CD_BY_SLUG[slug]
        if type(icList) == "table" and #icList > 0 then return true end
        if hasIndex then
            if W.HasCooldownRecipes(slug) then return true end
        elseif hasCDCache[slug] ~= nil then
            if hasCDCache[slug] then return true end
        else
            return true
        end
    end
    return false
end

local function syncDynamicEvents(ranksBySlug, learnedSlugs, profsLoaded)
    local f = W.__ef
    if not f then return end
    if profsLoaded == nil then
        ranksBySlug, learnedSlugs, profsLoaded = playerLearnedProfs()
    end
    local wantBag = hasEligibleItemCD(ranksBySlug, profsLoaded)
    local wantCast = wantBag or hasLearnedCooldownInterest(learnedSlugs, profsLoaded)
    setFrameEvent(f, "BAG_UPDATE_COOLDOWN", wantBag)
    setFrameUnitEvent(f, "UNIT_SPELLCAST_SUCCEEDED", "player", wantCast)
    setFrameEvent(f, "TRADE_SKILL_UPDATE", wantCast)
    syncRegenEvent()
end

local function observeItemCooldowns()
    local changed = false
    for i = 1, #ITEM_COOLDOWNS do
        local ic = ITEM_COOLDOWNS[i]
        if W.Observe(ic.spell, ic.slug) then changed = true end
    end
    if changed then notifyChanged() end
    return changed
end

local function scheduleBagCheck(delay)
    if bagTimerArmed then return end
    local ct = _G.C_Timer
    if type(ct) == "table" and type(ct.After) == "function" then
        bagTimerArmed = true
        ct.After(delay or 0.35, function()
            bagTimerArmed = false
            if inCombat() then
                if hasEligibleItemCD() then armCombatDefer(true, false) end
                return
            end
            if not hasEligibleItemCD() then return end
            observeItemCooldowns()
        end)
    else
        observeItemCooldowns()
    end
end

local function runQueuedScan()
    local doAll = scanPendingAll
    local queued = scanPendingSlugs
    scanPendingAll = false
    scanPendingSlugs = {}
    if inCombat() then
        armCombatDefer(false, true)
        return
    end
    if doAll then
        W.ScanAll()
        return
    end
    local ranksBySlug, learnedSlugs, profsLoaded = playerLearnedProfs()
    local key = W.CharKey()
    local changed = 0
    for slug in pairs(queued) do
        if (not profsLoaded) or (learnedSlugs and learnedSlugs[slug]) or charHasMarkedSlug(key, slug) then
            changed = changed + scanRows(slug, ranksBySlug, profsLoaded)
        end
    end
    syncDynamicEvents(ranksBySlug, learnedSlugs, profsLoaded)
    if changed > 0 then notifyChanged() end
end

local function scheduleScan(slug, delay)
    if slug == nil then
        scanPendingAll = true
    elseif type(slug) == "string" and slug ~= "" then
        scanPendingSlugs[slug] = true
    end
    if scanTimerArmed then return end
    local ct = _G.C_Timer
    if type(ct) == "table" and type(ct.After) == "function" then
        scanTimerArmed = true
        ct.After(delay or 0.5, function()
            scanTimerArmed = false
            runQueuedScan()
        end)
    else
        runQueuedScan()
    end
end

local function ensureEvents()
    if W.__ef and W.__efVer == 5 then return end
    local f = W.__ef
    if not f then
        if type(_G.CreateFrame) ~= "function" then return end
        local ok, made = pcall(_G.CreateFrame, "Frame")
        if not ok or type(made) ~= "table" or type(made.RegisterEvent) ~= "function" or type(made.SetScript) ~= "function" then
            return
        end
        f = made
        W.__ef = f
    end
    W.__efVer = 5
    setFrameEvent(f, "SPELLS_CHANGED", false)
    setFrameEvent(f, "PLAYER_ENTERING_WORLD", true)
    setFrameEvent(f, "SKILL_LINES_CHANGED", true)
    setFrameEvent(f, "NEW_RECIPE_LEARNED", true)
    setFrameEvent(f, "TRADE_SKILL_SHOW", true)
    syncDynamicEvents()
    pcall(f.SetScript, f, "OnEvent", function(_, event, arg1, _, arg3)
        if event == "PLAYER_REGEN_ENABLED" then
            local doBag = pendingBagAfterCombat
            local doScan = pendingScanAfterCombat
            pendingBagAfterCombat = false
            pendingScanAfterCombat = false
            syncRegenEvent()
            if doBag and hasEligibleItemCD() then scheduleBagCheck(0.2) end
            if doScan then scheduleScan(nil, 0.35) end
            return
        end
        if event == "BAG_UPDATE_COOLDOWN" then
            if inCombat() then
                if hasEligibleItemCD() then armCombatDefer(true, false) end
                return
            end
            if not hasEligibleItemCD() then
                setFrameEvent(f, "BAG_UPDATE_COOLDOWN", false)
                return
            end
            scheduleBagCheck(0.35)
            return
        end
        if event == "UNIT_SPELLCAST_SUCCEEDED" then
            if isSecret(arg1) or isSecret(arg3) or arg1 ~= "player" or type(arg3) ~= "number" then return end
            if inCombat() then return end
            local spell = arg3
            local slug = slugOfReadOnly(spell)
            if not slug or not isKnownCooldownSpell(spell, slug) then return end
            if pendingCastTimers[spell] then return end
            local function grab()
                pendingCastTimers[spell] = nil
                if inCombat() then
                    armCombatDefer(false, true)
                    return
                end
                if W.Observe(spell, slug) then
                    notifyChanged()
                end
            end
            local ct = _G.C_Timer
            if type(ct) == "table" and type(ct.After) == "function" then
                pendingCastTimers[spell] = true
                ct.After(0.2, grab)
            else
                grab()
            end
            return
        end
        if event == "NEW_RECIPE_LEARNED" then
            local learnedID = safeNum(arg1)
            if not learnedID or learnedID <= 0 then return end
            local slug = slugOfReadOnly(learnedID)
            if not slug then return end
            if not isKnownCooldownSpell(learnedID, slug) then
                local info = recipeInfo(learnedID)
                if not (info and info.hasCooldown == true) then return end
            end
            W.Mark(learnedID, slug)
            local changed = W.MarkChar(learnedID, W.CharKey(), charName())
            if W.Observe(learnedID, slug) then changed = true end
            syncDynamicEvents()
            if changed then notifyChanged() end
            return
        end
        if event == "TRADE_SKILL_SHOW" or event == "TRADE_SKILL_UPDATE" then
            if inCombat() then
                armCombatDefer(false, true)
                return
            end
            local slug = openTradeSkillSlug()
            scheduleScan(slug, 0.4)
            return
        end
        if event == "PLAYER_ENTERING_WORLD" or event == "SKILL_LINES_CHANGED" then
            eligibleItemCDCache = nil
            if inCombat() then
                armCombatDefer(false, true)
                return
            end
            W.__last = 0
            W.__lastBySlug = nil
            scheduleScan(nil, 0.5)
            return
        end
    end)
end

local function allSlugs()
    local DS = getDS()
    if not DS or type(DS.RecipeProfessions) ~= "function" then return {} end
    local raw = DS.RecipeProfessions()
    local out = {}
    if type(raw) == "table" then
        for i = 1, #raw do
            if type(raw[i]) == "string" then out[#out + 1] = raw[i] end
        end
    end
    table.sort(out)
    return out
end

local function slugsToScan(learnedSlugs, profsLoaded)
    local all = allSlugs()
    local DS = ensureCacheOwner()
    local hasIndex = hasEagerCooldownIndex(DS)
    if not profsLoaded or type(learnedSlugs) ~= "table" then
        if not hasIndex then return all end
        local out = {}
        local seen = {}
        for i = 1, #all do
            local slug = all[i]
            if W.HasCooldownRecipes(slug) then
                out[#out + 1] = slug
                seen[slug] = true
            end
        end
        for slug in pairs(ITEM_CD_BY_SLUG) do
            if not seen[slug] then
                out[#out + 1] = slug
                seen[slug] = true
            end
        end
        if #out > 1 then table.sort(out) end
        return out
    end
    local out = {}
    local seen = {}
    for i = 1, #all do
        local slug = all[i]
        if learnedSlugs[slug] and ((not hasIndex) or W.HasCooldownRecipes(slug)) then
            out[#out + 1] = slug
            seen[slug] = true
        end
    end
    for slug in pairs(ITEM_CD_BY_SLUG) do
        if learnedSlugs[slug] and not seen[slug] then
            out[#out + 1] = slug
            seen[slug] = true
        end
    end
    if #out > 1 then table.sort(out) end
    return out
end

function W.ScanAll()
    ensureEvents()
    eligibleItemCDCache = nil
    local ranksBySlug, learnedSlugs, profsLoaded = playerLearnedProfs()
    local changed = repairExisting()
    if profsLoaded then
        changed = changed + pruneDroppedProfMarks(W.CharKey(), learnedSlugs)
    end
    if legacyLearned() or charHasMarkedSlug(W.CharKey(), LEGACY_SLUG) then
        changed = changed + scanItemCooldowns(LEGACY_SLUG, ranksBySlug, profsLoaded)
    end
    local list_ = slugsToScan(learnedSlugs, profsLoaded)
    scanGen = scanGen + 1
    local myGen = scanGen
    if #list_ == 0 then
        syncDynamicEvents(ranksBySlug, learnedSlugs, profsLoaded)
        if changed > 0 then notifyChanged() end
        return 0
    end
    local i = 0
    local function step()
        if myGen ~= scanGen then return end
        if inCombat() then
            armCombatDefer(false, true)
            return
        end
        for _ = 1, 2 do
            i = i + 1
            local slug = list_[i]
            if not slug then break end
            changed = changed + scanRows(slug, ranksBySlug, profsLoaded)
        end
        if i < #list_ then
            local ct = _G.C_Timer
            if type(ct) == "table" and type(ct.After) == "function" then
                ct.After(0.02, step)
            else
                step()
            end
        else
            syncDynamicEvents(ranksBySlug, learnedSlugs, profsLoaded)
            if changed > 0 then notifyChanged() end
        end
    end
    step()
    return #list_
end

function W.AutoScan(slug)
    ensureEvents()
    if inCombat() then return end
    local t = now()
    if type(slug) == "string" and slug ~= "" then
        if type(W.__lastBySlug) ~= "table" then W.__lastBySlug = {} end
        local last = W.__lastBySlug[slug] or 0
        if t - last < 6 then return end
        W.__lastBySlug[slug] = t
        local ranksBySlug, learnedSlugs, profsLoaded = playerLearnedProfs()
        local key = W.CharKey()
        if profsLoaded and learnedSlugs and not learnedSlugs[slug] and not charHasMarkedSlug(key, slug) then
            return
        end
        local changed = scanRows(slug, ranksBySlug, profsLoaded)
        syncDynamicEvents(ranksBySlug, learnedSlugs, profsLoaded)
        if changed > 0 then notifyChanged() end
        return
    end
    W.__last = W.__last or 0
    if t - W.__last < 6 then return end
    W.__last = t
    W.ScanAll()
end

function W.Sweep(slug)
    if type(slug) ~= "string" then return 0 end
    eligibleItemCDCache = nil
    local ranksBySlug, learnedSlugs, profsLoaded = playerLearnedProfs()
    local changed = scanRows(slug, ranksBySlug, profsLoaded)
    syncDynamicEvents(ranksBySlug, learnedSlugs, profsLoaded)
    return changed
end

function W.ScanOpen()
    ensureEvents()
    return W.ScanAll()
end

function W.Left(rec)
    if type(rec) ~= "table" or type(rec.u) ~= "number" then return nil end
    return rec.u - now()
end

local function itemName(id, spell)
    if type(id) == "number" and id > 0 then
        local api = getAPI()
        if api and type(api.ItemName) == "function" then
            local nm, known = api.ItemName(id)
            if known == true and type(nm) == "string" and nm ~= "" then
                return nm
            end
        end
        local ci = _G.C_Item
        if type(ci) == "table" and type(ci.GetItemNameByID) == "function" then
            local ok, v = pcall(ci.GetItemNameByID, id)
            if ok and type(v) == "string" and v ~= "" then return v end
        end
        if type(_G.GetItemInfo) == "function" then
            local ok, v = pcall(_G.GetItemInfo, id)
            if ok and type(v) == "string" and v ~= "" then return v end
        end
    end
    if type(spell) == "number" then
        local DS = getDS()
        if DS and type(DS.RawText) == "function" then
            local snm = DS.RawText("spell", spell)
            if type(snm) == "string" and snm ~= "" then return snm end
        end
        return format(tr("法术 #%d"), spell)
    end
    return nil
end

local function recipeName(spell, item)
    local ic = ITEM_CD_BY_SPELL[spell]
    if ic then
        if ic.slug == LEGACY_SLUG then
            local nm = legacyName(spell)
            if type(nm) == "string" and nm ~= "" then return nm end
        end
        local DS = getDS()
        if DS and type(DS.RawText) == "function" and type(ic.outputItemID) == "number" then
            local inm = DS.RawText("item", ic.outputItemID)
            if type(inm) == "string" and inm ~= "" then return inm end
        end
        return itemName(ic.outputItemID, spell)
    end
    if type(spell) == "number" then
        local DS = getDS()
        if DS and type(DS.RawText) == "function" then
            local snm = DS.RawText("spell", spell)
            if type(snm) == "string" and snm ~= "" then return snm end
        end
        local cs = _G.C_Spell
        if type(cs) == "table" and type(cs.GetSpellName) == "function" then
            local ok, v = pcall(cs.GetSpellName, spell)
            if ok and type(v) == "string" and v ~= "" then return v end
        end
        if type(_G.GetSpellInfo) == "function" then
            local ok, v = pcall(_G.GetSpellInfo, spell)
            if ok and type(v) == "string" and v ~= "" then return v end
        end
    end
    return itemName(item, spell)
end

local function recipeMats(rec)
    if type(rec) ~= "table" or type(rec.reagents) ~= "table" then return nil end
    local out = {}
    for i = 1, #rec.reagents do
        local rg = rec.reagents[i]
        if type(rg) == "table" and type(rg.itemID) == "number" then
            out[#out + 1] = { rg.itemID, rg.count or 1 }
        end
    end
    return out
end

local function gainOf(item, mats)
    if type(item) ~= "number" then return nil end
    local api = getAPI()
    local ra = getRouteAuto()
    local ah
    if api and type(api.AHPriceOf) == "function" then
        local ok, v = pcall(api.AHPriceOf, item)
        if ok and type(v) == "number" then ah = v end
    end
    if (type(ah) ~= "number" or ah <= 0) and ra and type(ra.AHPriceOf) == "function" then
        local ok, v = pcall(ra.AHPriceOf, item)
        if ok and type(v) == "number" then ah = v end
    end
    if type(ah) ~= "number" or ah <= 0 then return nil end
    if type(mats) ~= "table" or #mats == 0 then return nil end

    local cost
    if ra and type(ra.MatListCost) == "function" then
        local ok2, c, unpriced, n = pcall(ra.MatListCost, mats)
        if ok2 and type(c) == "number" and c > 0
            and not (type(unpriced) == "number" and type(n) == "number" and n > 0 and unpriced >= n) then
            cost = c
        end
    elseif api and type(api.EffectiveCost) == "function" then
        local sum, unpriced = 0, 0
        for i = 1, #mats do
            local m = mats[i]
            local c = api.EffectiveCost(m[1], m[2] or 1)
            if type(c) == "number" and c >= 0 then
                sum = sum + c
            else
                unpriced = unpriced + 1
            end
        end
        if sum > 0 and unpriced < #mats then cost = sum end
    end
    if type(cost) ~= "number" or cost <= 0 then return nil end

    local cfg = getPricingCfg()
    local mult = (type(cfg) == "table" and type(cfg.NET_MULTIPLIER) == "number" and cfg.NET_MULTIPLIER) or 0.95
    return math.floor(ah * mult) - cost
end

local function fmtLeft(sec)
    if type(sec) ~= "number" then return nil end
    if sec <= 0 then return tr("可再做") end
    local s = math.floor(sec)
    local d = math.floor(s / 86400)
    local h = math.floor((s % 86400) / 3600)
    local m = math.floor((s % 3600) / 60)
    if d > 0 then return format(tr("%d 天 %d 小时"), d, h) end
    if h > 0 then return format(tr("%d 小时 %d 分"), h, m) end
    if m > 0 then return format(tr("%d 分钟"), m) end
    return tr("不到 1 分钟")
end

W.FmtLeft = fmtLeft

local function buildCharStatus(spell, slug, db, k, cur, t)
    local by = type(db[spell]) == "table" and db[spell] or {}
    local rows = {}
    for key, rec in pairs(by) do
        local marks = k[key]
        local learned = type(marks) == "table" and marks[spell] ~= nil
        if learned and type(rec) == "table" and (rec.prof == nil or rec.prof == slug) then
            if type(rec.t) == "number" and (t - rec.t) > KEEP_SEC then
                by[key] = nil
            else
                rows[#rows + 1] = {
                    key = key,
                    name = rec.n or key,
                    left = (type(rec.u) == "number") and (rec.u - t) or nil,
                    cls = clsOf(key, rec),
                }
            end
        end
    end
    for key, marks in pairs(k) do
        if type(marks) == "table" and marks[spell] and type(by[key]) ~= "table" then
            rows[#rows + 1] = {
                key = key,
                name = marks[spell],
                left = nil,
                cls = clsOf(key, nil),
            }
        end
    end
    if #rows == 0 then
        return {}, 0, nil, 0
    end
    table.sort(rows, function(a, b)
        local ac, bc = (a.key == cur), (b.key == cur)
        if ac ~= bc then return ac end
        local al, bl = (a.left or 0), (b.left or 0)
        if al ~= bl then return al < bl end
        return tostring(a.name or "") < tostring(b.name or "")
    end)
    local free, best = 0, nil
    for i = 1, #rows do
        local it = rows[i]
        if it.left == nil or it.left <= 0 then
            free = free + 1
        elseif not best or it.left < best then
            best = it.left
        end
    end
    local limit = #rows
    local shown = {}
    local myName = W.Name()
    local myCls = nil
    for i = 1, limit do
        local it = rows[i]
        local c = it.cls
        if not c and it.name == myName then
            if not myCls then myCls = charClass() end
            c = myCls
        end
        shown[#shown + 1] = {
            key = it.key,
            name = it.name,
            text = (it.left == nil) and tr("可再做") or fmtLeft(it.left),
            free = (it.left == nil or it.left <= 0),
            cur = (it.key == cur),
            cls = c,
        }
    end
    return shown, free, best, #rows
end

function W.Cards(slug)
    local out = {}
    if type(slug) ~= "string" then return out end
    repairExisting()
    local db = store()
    local l = list()
    local k = know()
    local cur = W.CharKey()
    local t = now()
    local spells = {}
    for spell, s in pairs(l) do
        if s == slug and W.TodoOn(spell) then spells[spell] = true end
    end
    for spell, by in pairs(db) do
        if type(by) == "table" and W.TodoOn(spell) then
            for _, rec in pairs(by) do
                if type(rec) == "table" and rec.prof == slug then
                    spells[spell] = true
                    break
                end
            end
        end
    end
    for spell in pairs(spells) do
        local ic = ITEM_CD_BY_SPELL[spell]
        local rds = (not ic) and recipeEntryDS(slug, spell) or nil
        if ic or rds == nil or hasRecipeCooldown(spell, rds) then
            local shown, free, best, count = buildCharStatus(spell, slug, db, k, cur, t)
            if count > 0 then
                local item = (ic and ic.outputItemID) or (rds and rds.outputItemID) or nil
                local mats = (ic and ic.reagents) or recipeMats(rds)
                out[#out + 1] = {
                    spell = spell,
                    item = item,
                    name = recipeName(spell, item),
                    mats = mats,
                    gain = gainOf(item, mats),
                    rows = shown,
                    free = free,
                    best = best,
                    count = count,
                }
            end
        end
    end
    table.sort(out, function(a, b)
        local af = (a.free or 0) > 0
        local bf = (b.free or 0) > 0
        if af ~= bf then return af end
        return (a.best or 0) < (b.best or 0)
    end)
    return out
end

function W.TodoList()
    local out = {}
    repairExisting()
    local db = store()
    local l = list()
    local k = know()
    local t = now()
    local myKey = W.CharKey()
    local candidates = {}
    for spell, slug in pairs(l) do
        if type(spell) == "number" and type(slug) == "string" then
            candidates[spell] = slug
        end
    end
    for _, marks in pairs(k) do
        if type(marks) == "table" then
            for spell in pairs(marks) do
                if type(spell) == "number" and candidates[spell] == nil then
                    local slug = slugOf(spell)
                    if type(slug) == "string" and slug ~= "" then
                        candidates[spell] = slug
                    end
                end
            end
        end
    end
    for spell, slug in pairs(candidates) do
        if W.TodoOn(spell) then
            local ic = ITEM_CD_BY_SPELL[spell]
            local idxOut = (not ic) and cooldownOutputFromIndex(slug, spell) or nil
            local rds = nil
            local okCD = (ic ~= nil) or (idxOut ~= nil)
            if not okCD then
                rds = recipeEntryDS(slug, spell)
                okCD = (rds == nil or hasRecipeCooldown(spell, rds))
            end
            if okCD then
                local by = type(db[spell]) == "table" and db[spell] or {}
                local names, byc = {}, {}
                local mine = false
                for key, rec in pairs(by) do
                    local marks = k[key]
                    if type(marks) == "table" and marks[spell] and type(rec) == "table"
                        and (rec.prof == nil or rec.prof == slug) then
                        local left = (type(rec.u) == "number") and (rec.u - t) or nil
                        if left == nil or left <= 0 then
                            local nm = rec.n or key
                            names[#names + 1] = nm
                            byc[#byc + 1] = { name = nm, cls = clsOf(key, rec) }
                            if key == myKey then mine = true end
                        end
                    end
                end
                for key, marks in pairs(k) do
                    if type(marks) == "table" and marks[spell] and type(by[key]) ~= "table" then
                        local nm = marks[spell]
                        names[#names + 1] = nm
                        byc[#byc + 1] = { name = nm, cls = clsOf(key, nil) }
                        if key == myKey then mine = true end
                    end
                end
                if #names > 0 then
                    table.sort(names)
                    table.sort(byc, function(a, b) return (a.name or "") < (b.name or "") end)
                    local item = (ic and ic.outputItemID) or idxOut or (rds and rds.outputItemID) or nil
                    out[#out + 1] = {
                        spell = spell,
                        slug = slug,
                        item = item,
                        name = recipeName(spell, item),
                        by = names,
                        byc = byc,
                        mine = mine,
                    }
                end
            end
        end
    end
    table.sort(out, function(a, b)
        if a.slug ~= b.slug then return a.slug < b.slug end
        return a.spell < b.spell
    end)
    return out
end

function W.ManageList(entrySpell, slugHint)
    local out = {}
    if type(entrySpell) ~= "number" then return out end
    repairExisting()
    local slug = slugHint
    if type(slug) ~= "string" or slug == "" then slug = slugOf(entrySpell) end
    local DS = getDS()
    local bucket = DS and type(DS.Recipes) == "function" and slug and DS.Recipes(slug) or nil
    local recipes = type(bucket) == "table" and bucket.recipes or nil
    local db = store()
    local k = know()
    local cur = W.CharKey()
    local t = now()
    local ic = ITEM_CD_BY_SPELL[entrySpell]
    local recDS = type(recipes) == "table" and recipes[entrySpell] or nil
    local item = (ic and ic.outputItemID) or (type(recDS) == "table" and recDS.outputItemID) or nil
    local by = type(db[entrySpell]) == "table" and db[entrySpell] or {}
    local rec = by[cur]
    local left
    if type(rec) == "table" and type(rec.u) == "number" then
        left = rec.u - t
        if left < 0 then left = 0 end
    end
    local shown, free, best, count = buildCharStatus(entrySpell, slug or "", db, k, cur, t)
    if entrySpell == LEGACY_CD_SPELL then
        local hasCur = false
        for i = 1, #shown do
            if shown[i].key == cur then hasCur = true break end
        end
        if not hasCur and legacyLearned() and not isRemoved(LEGACY_CD_SPELL, cur) then
            local curReady = true
            local curText = tr("可再做")
            if left ~= nil and left > 0 then
                curReady = false
                curText = fmtLeft(left)
            end
            table.insert(shown, 1, {
                key = cur,
                name = charName(),
                text = curText,
                free = curReady,
                cur = true,
                cls = charClass() or clsOf(cur, type(rec) == "table" and rec or nil),
            })
            count = count + 1
            if curReady then
                free = free + 1
            elseif best == nil or left < best then
                best = left
            end
        end
    end
    local todo = W.TodoOn(entrySpell)
    return {
        spell = entrySpell,
        slug = slug,
        item = item,
        useItemID = ic and ic.useItemID or nil,
        name = recipeName(entrySpell, item),
        on = todo,
        todo = todo,
        rows = shown,
        free = free,
        best = best,
        count = count,
        left = left,
        has = (type(rec) == "table"),
    }
end

function W.Manage(slug)
    local out = {}
    if type(slug) ~= "string" then return out end
    repairExisting()
    local DS = getDS()
    local bucket = DS and type(DS.Recipes) == "function" and DS.Recipes(slug) or nil
    local recipes = type(bucket) == "table" and bucket.recipes or nil
    local l = list()
    local seen = {}
    local function addRow(spell, hintSlug)
        if seen[spell] then return end
        seen[spell] = true
        out[#out + 1] = W.ManageList(spell, hintSlug or slug)
    end
    if type(recipes) == "table" then
        local ids = cooldownRecipeIds(slug)
        if type(ids) == "table" then
            for i = 1, #ids do
                local spell = ids[i]
                addRow(spell)
            end
        end
        for spell, s in pairs(l) do
            if type(spell) == "number" and s == slug and not seen[spell] and not ITEM_CD_BY_SPELL[spell] then
                local recDS = recipes[spell]
                if type(recDS) == "table" and hasRecipeCooldown(spell, recDS) then
                    addRow(spell)
                end
            end
        end
    end
    local icList = ITEM_CD_BY_SLUG[slug]
    if type(icList) == "table" then
        for i = 1, #icList do
            addRow(icList[i].spell)
        end
    end
    table.sort(out, function(a, b)
        local ak = (a.count or 0) > 0
        local bk = (b.count or 0) > 0
        if ak ~= bk then return ak end
        if ak then
            local af = (a.free or 0) > 0
            local bf = (b.free or 0) > 0
            if af ~= bf then return af end
            local ab, bb = (a.best or 0), (b.best or 0)
            if ab ~= bb then return ab < bb end
        end
        return (a.spell or 0) < (b.spell or 0)
    end)
    return out
end

function W.ManageCount(slug)
    local list_ = W.Manage(slug)
    local on = 0
    for _, it in ipairs(list_) do
        if it.todo then on = on + 1 end
    end
    return #list_, on
end

function W.Summary(slug)
    local cards = W.Cards(slug)
    local free, total, priced = 0, 0, 0
    for _, c in ipairs(cards) do
        if c.free > 0 then
            free = free + 1
            if type(c.gain) == "number" then
                total = total + c.gain
                priced = priced + 1
            end
        end
    end
    return free, total, priced, #cards
end

local function ensureDelegate()
    local api = getAPI()
    if api and type(api.RegisterDelegate) == "function" then
        api.RegisterDelegate("cdwatch", {
            TodoList = W.TodoList,
            LegacyAlert = function(w) return W.LegacyAlert(w) end,
            LegacyChars = function()
                local m = W.ManageList(LEGACY_CD_SPELL, LEGACY_SLUG)
                return type(m) == "table" and type(m.rows) == "table" and m.rows or {}
            end,
            RemoveChar = function(spell, key)
                if type(spell) ~= "number" or type(key) ~= "string" or key == "" then return false end
                return W.RemoveEntry(spell, key)
            end,
        })
    end
end

local function legacyWho(rec, key, marksName)
    local nm = (type(rec) == "table" and rec.n) or nil
    if type(nm) ~= "string" or nm == "" then nm = marksName end
    local cls = (type(rec) == "table" and rec.cls) or clsOf(key, type(rec) == "table" and rec or nil)
    if (type(nm) ~= "string" or nm == "") and type(key) == "string" then
        local db2 = getRootDB()
        local chars = type(db2) == "table" and type(db2.chars) == "table" and db2.chars[key]
        if type(chars) == "table" and type(chars.name) == "string" and chars.name ~= "" then nm = chars.name end
        if type(chars) == "table" and type(chars.class) == "string" and chars.class ~= "" and not cls then cls = chars.class end
    end
    if type(nm) ~= "string" or nm == "" then nm = tostring(key or "?") end
    return nm, cls
end

function W.LegacyAlert(warnMin)
    local warnSec = tonumber(warnMin)
    if warnSec == nil or warnSec < 0 then warnSec = 30 end
    warnSec = warnSec * 60
    local db = store()
    local k = know()
    local t = now()
    local spell = LEGACY_CD_SPELL
    local by = type(db[spell]) == "table" and db[spell] or {}
    local curKey = W.CharKey()
    local curLearned = legacyLearned() and not isRemoved(spell, curKey)
    local curName = curLearned and charName() or nil
    local curCls = curLearned and charClass() or nil
    local hasMark = curLearned
    local cands, seen = {}, {}
    local function addCand(key, marked, marksName)
        if type(key) ~= "string" or key == "" or seen[key] then return end
        local rec = type(by[key]) == "table" and by[key] or nil
        if rec and rec.prof ~= nil and rec.prof ~= LEGACY_SLUG then rec = nil end
        local pending = rec ~= nil and type(rec.u) == "number" and rec.u > t
        if not marked and not pending then return end
        seen[key] = true
        local left
        if pending then left = rec.u - t elseif marked then left = 0 end
        local nm, cls = legacyWho(rec, key, marked and marksName or nil)
        if key == curKey and curLearned then
            nm = curName or nm
            cls = curCls or cls
        end
        cands[#cands + 1] = { key = key, name = nm, cls = cls, left = left, cur = (key == curKey) }
    end
    for key, marks in pairs(k) do
        if type(marks) == "table" and marks[spell] ~= nil then
            hasMark = true
            addCand(key, true, marks[spell])
        end
    end
    for key, rec in pairs(by) do
        if type(rec) == "table" and (rec.prof == nil or rec.prof == LEGACY_SLUG) then
            addCand(key, false, nil)
        end
    end
    if curLearned and not seen[curKey] then
        seen[curKey] = true
        cands[#cands + 1] = { key = curKey, name = curName or curKey, cls = curCls, left = 0, cur = true }
    end
    if not hasMark or #cands == 0 then return nil, "unknown" end
    local ready, best = nil, nil
    for i = 1, #cands do
        local c = cands[i]
        if c.left == nil or c.left <= 0 then
            if ready == nil or (c.cur and not ready.cur)
                or (c.cur == ready.cur and tostring(c.name or "") < tostring(ready.name or "")) then
                ready = c
            end
        elseif best == nil or c.left < best.left
            or (c.left == best.left and ((c.cur and not best.cur)
                or (c.cur == best.cur and tostring(c.name or "") < tostring(best.name or "")))) then
            best = c
        end
    end
    if ready then return nil, "ready", ready.name, ready.cls, ready.cur == true end
    if not best then return nil, "unknown" end
    local left = best.left
    if left <= warnSec then return left, "soon", best.name, best.cls, best.cur == true end
    return left, "cooling", best.name, best.cls, best.cur == true
end

W.RegisterDelegate = ensureDelegate
ensureDelegate()
ensureEvents()
