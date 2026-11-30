local _, ns = ...
if type(ns) ~= "table" then ns = _G.DF_NS or {} end
local gns = _G.DF_NS

local R = { REVISION = 2 }
ns.ProfRecovery = R
if type(gns) == "table" and gns ~= ns then
    gns.ProfRecovery = R
end

local whitelistProvider = nil

function R.RegisterWhitelistProvider(fn)
    if fn == nil or type(fn) == "function" then
        whitelistProvider = fn
        if type(R.Invalidate) == "function" then R.Invalidate() end
    end
end

function R.GetWhitelistProvider()
    return whitelistProvider
end

local floor, min, max, ceil = math.floor, math.min, math.max, math.ceil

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

local function getBridge()
    return ns.ProfHostBridge or (type(gns) == "table" and gns.ProfHostBridge) or nil
end

local function getRouteAuto()
    return ns.ProfRouteAuto or (type(gns) == "table" and gns.ProfRouteAuto) or nil
end

local function getAuctionBridge()
    return ns.ProfAuctionScanner or ns.AuctionBridge or (type(gns) == "table" and (gns.ProfAuctionScanner or gns.AuctionBridge)) or nil
end

local function getPE()
    return ns.ProfPricingEngine or (type(gns) == "table" and gns.ProfPricingEngine) or nil
end

local function cfgNum(key, fallback)
    local cfg = getPricingCfg()
    if type(cfg) == "table" and type(cfg[key]) == "number" then
        return cfg[key]
    end
    return fallback
end

local function cfgTbl(key)
    local cfg = getPricingCfg()
    if type(cfg) == "table" and type(cfg[key]) == "table" then
        return cfg[key]
    end
    return nil
end

local function copy(t, tick)
    if type(t) ~= "table" then return t end
    local meta = getmetatable(t)
    if type(meta) == "table" and type(meta.__profLearningMaterialize) == "function" then
        t = meta.__profLearningMaterialize(t)
    end
    local o = {}
    local n = 0
    for k, v in pairs(t) do
        o[k] = copy(v, tick)
        n = n + 1
        if tick and n % 32 == 0 then tick() end
    end
    if tick then tick() end
    return o
end

local function amount(n)
    return type(n) == "number" and n == n and n >= 0 and n < math.huge
end

local function percent(n)
    return amount(n) and n <= 100
end

local function now()
    if type(_G.time) == "function" then return _G.time() end
    if type(os) == "table" and type(os.time) == "function" then return os.time() end
    return 0
end

local requestedItems = {}
local function requestMissingItem(id)
    local b = getBridge()
    if not requestedItems[id] and b and type(b.RequestItem) == "function" then
        requestedItems[id] = true
        b.RequestItem(id)
    end
end

function R.NPCSellPriceOf(id)
    if type(id) ~= "number" or id <= 0 then return nil end
    local DS = getDS()
    if DS and type(DS.Item) == "function" then
        local item = DS.Item(id)
        if type(item) == "table" and amount(item.sellPriceCopper) then
            return floor(item.sellPriceCopper)
        end
    end
    local ci = _G.C_Item
    for _, fn in ipairs({ type(ci) == "table" and ci.GetItemInfo or false, _G.GetItemInfo or false }) do
        if type(fn) == "function" then
            local values = { pcall(fn, id) }
            if values[1] and amount(values[12]) then return floor(values[12]) end
        end
    end
    if type(ci) == "table" and type(ci.GetItemSellPrice) == "function" then
        local ok, value = pcall(ci.GetItemSellPrice, id)
        if ok and amount(value) then return floor(value) end
    end
    return nil
end

local function bound(id, s)
    if type(s) == "table" and s.nonAuctionable and s.nonAuctionable[id] then return true end
    local DS = getDS()
    if DS and type(DS.Item) == "function" then
        local item = DS.Item(id)
        if type(item) == "table" then
            if item.nonAuctionable == true or item.bindType == 1 or item.bindType == 4 then
                return true
            end
            if item.bindType ~= nil or item.nonAuctionable == false then
                return false
            end
        end
    end
    local ci = _G.C_Item
    local fn = (type(ci) == "table" and ci.GetItemInfo) or _G.GetItemInfo
    if type(fn) == "function" then
        local v = { pcall(fn, id) }
        if v[1] then return v[15] == 1 or v[15] == 4 end
    end
    return false
end

function R.RobustFloorPrice(levels)
    local pe = getPE()
    if pe and type(pe.RobustReferencePrice) == "function" then
        return pe.RobustReferencePrice(levels)
    end
    local b = getAuctionBridge()
    if b and type(b.RobustReferencePrice) == "function" then
        return b.RobustReferencePrice(levels)
    end
    return nil
end

function R.Fee(snapshot, opts)
    opts = opts or {}
    if percent(opts.recoveryFeePercent) then return opts.recoveryFeePercent, "manual", false end
    local client = snapshot and snapshot.auctionFee
    if type(client) == "table" and client.reliable == true and percent(client.percent) then
        return client.percent, client.source or "client", false
    end
    local defFee = cfgNum("DEFAULT_RECOVERY_FEE_PCT", 5)
    if percent(defFee) then
        return defFee, "default", true
    end
    return 5, "default", true
end

local function livePrice(id)
    local ra = getRouteAuto()
    if ra and type(ra.AHPriceOf) == "function" then
        return ra.AHPriceOf(id)
    end
    local api = getAPI()
    if api and type(api.AHPriceOf) == "function" then
        return api.AHPriceOf(id)
    end
    return nil
end

function R.ResolveMarketCode(snapshot, opts)
    opts = opts or {}
    local DS = getDS()
    local norm = DS and type(DS.NormalizeMarketCode) == "function" and DS.NormalizeMarketCode or nil
    for _, cand in ipairs({
        opts.marketCode,
        opts.marketKey,
        snapshot and snapshot.marketCode,
        snapshot and snapshot.marketKey,
    }) do
        if type(cand) == "string" and cand ~= "" then
            return (norm and norm(cand)) or cand
        end
    end
    local b = getAuctionBridge()
    if b and type(b.MarketKey) == "function" then
        local ok, mk = pcall(b.MarketKey)
        if ok and type(mk) == "string" and mk ~= "" then
            local code = norm and norm(mk) or nil
            if code then return code end
        end
    end
    local side = snapshot and snapshot.faction
    if not side and type(_G.UnitFactionGroup) == "function" then
        local ok, f = pcall(_G.UnitFactionGroup, "player")
        if ok then side = f end
    end
    local fSlug = (side == "H" or side == "Horde" or side == "部落") and "horde"
        or ((side == "A" or side == "Alliance" or side == "联盟") and "alliance")
        or nil
    if fSlug then
        local isPvp = true
        local gr = _G.C_GameRules
        local ids = type(_G.Enum) == "table" and _G.Enum.GameRule or nil
        if type(gr) == "table" and type(gr.IsGameRuleActive) == "function" and type(ids) == "table" and ids.PvPRuleset ~= nil then
            local ok, v = pcall(gr.IsGameRuleActive, ids.PvPRuleset)
            if ok and type(v) == "boolean" then isPvp = v end
        end
        return "cn/" .. (isPvp and "pvp-" or "pve-") .. fSlug
    end
    return nil
end

local MARKET_LABELS = {
    ["cn/pvp-horde"] = "国服 PVP 部落",
    ["cn/pvp-alliance"] = "国服 PVP 联盟",
    ["cn/pve-horde"] = "国服 PVE 部落",
    ["cn/pve-alliance"] = "国服 PVE 联盟",
}

function R.MarketCodeLabel(code)
    if type(code) ~= "string" or code == "" then return "当前市场" end
    return MARKET_LABELS[code] or code
end

function R.WeeklyEntry(itemID, snapshot, opts, marketCode)
    if type(itemID) ~= "number" or itemID <= 0 then return nil end
    local mkt = marketCode or R.ResolveMarketCode(snapshot, opts)
    local DS = getDS()
    if mkt and DS and type(DS.MarketEasySellEntry) == "function" then
        return DS.MarketEasySellEntry(itemID, mkt)
    end
    if mkt and DS and type(DS.IsMarketEasySell) == "function" and DS.IsMarketEasySell(itemID, mkt) then
        return { status = "recommended" }
    end
    return nil
end

function R.GetCustomRecipes(slug)
    local DB = getDB()
    if type(DB) == "table" and type(DB.GetCustomRecoveryRecipes) == "function" then
        return DB.GetCustomRecoveryRecipes(slug)
    end
    return {}
end

function R.IsCustomRecipe(slug, spellID)
    local DB = getDB()
    if type(DB) == "table" and type(DB.IsCustomRecoveryRecipe) == "function" then
        return DB.IsCustomRecoveryRecipe(slug, spellID)
    end
    return false
end

function R.SetCustomRecipe(slug, spellID, enabled)
    local DB = getDB()
    local res = false
    if type(DB) == "table" and type(DB.SetCustomRecoveryRecipe) == "function" then
        res = DB.SetCustomRecoveryRecipe(slug, spellID, enabled)
    end
    R.Invalidate()
    local ra = getRouteAuto()
    if ra and type(ra.Invalidate) == "function" then pcall(ra.Invalidate) end
    return res
end

function R.ToggleCustomRecipe(slug, spellID)
    return R.SetCustomRecipe(slug, spellID, not R.IsCustomRecipe(slug, spellID))
end

function R.GetExcludedItems(slug)
    local DB = getDB()
    if type(DB) == "table" and type(DB.GetExcludedRecoveryItems) == "function" then
        return DB.GetExcludedRecoveryItems(slug)
    end
    return {}
end

function R.IsExcludedItem(slug, itemID)
    local DB = getDB()
    if type(DB) == "table" and type(DB.IsExcludedRecoveryItem) == "function" then
        return DB.IsExcludedRecoveryItem(slug, itemID)
    end
    return false
end

function R.SetExcludedItem(slug, itemID, excluded)
    local DB = getDB()
    local res = false
    if type(DB) == "table" and type(DB.SetExcludedRecoveryItem) == "function" then
        res = DB.SetExcludedRecoveryItem(slug, itemID, excluded)
    end
    R.Invalidate()
    local ra = getRouteAuto()
    if ra and type(ra.Invalidate) == "function" then pcall(ra.Invalidate) end
    return res
end

function R.ToggleExcludedItem(slug, itemID)
    return R.SetExcludedItem(slug, itemID, not R.IsExcludedItem(slug, itemID))
end

function R.ResetExcludedItems(slug)
    local DB = getDB()
    local res = false
    if type(DB) == "table" and type(DB.ResetExcludedRecoveryItems) == "function" then
        res = DB.ResetExcludedRecoveryItems(slug)
    end
    R.Invalidate()
    local ra = getRouteAuto()
    if ra and type(ra.Invalidate) == "function" then pcall(ra.Invalidate) end
    return res
end

function R.ClearCustomRecipes(slug)
    local DB = getDB()
    local res = false
    if type(DB) == "table" and type(DB.ClearCustomRecoveryRecipes) == "function" then
        res = DB.ClearCustomRecoveryRecipes(slug)
    end
    R.Invalidate()
    local ra = getRouteAuto()
    if ra and type(ra.Invalidate) == "function" then pcall(ra.Invalidate) end
    return res
end

function R.ResetOverrides(slug)
    local DB = getDB()
    local res = false
    if type(DB) == "table" and type(DB.ResetRecoveryOverrides) == "function" then
        res = DB.ResetRecoveryOverrides(slug)
    end
    R.Invalidate()
    local ra = getRouteAuto()
    if ra and type(ra.Invalidate) == "function" then pcall(ra.Invalidate) end
    return res
end

function R.CustomRecipeItems(slug, snapshot, opts)
    opts = opts or {}
    local spellSet = {}
    if type(opts.customRecoveryRecipes) == "table" then
        for k, v in pairs(opts.customRecoveryRecipes) do
            local sid = tonumber(k)
            if sid and sid > 0 and v then spellSet[floor(sid)] = true end
        end
    else
        for sid, v in pairs(R.GetCustomRecipes(slug)) do
            if v then spellSet[sid] = true end
        end
    end
    local items = {}
    if type(opts.customRecoveryItems) == "table" then
        for k, v in pairs(opts.customRecoveryItems) do
            local iid = tonumber(k)
            if iid and iid > 0 and v then items[floor(iid)] = true end
        end
    end
    if next(spellSet) ~= nil then
        for _, r in ipairs((snapshot and snapshot.recipes) or {}) do
            local sid = r.spell or r.spellID
            local iid = r.item or r.outputItemID
            if sid and spellSet[sid] and type(iid) == "number" and iid > 0 then
                items[iid] = sid
            end
        end
        local DS = getDS()
        if DS and type(slug) == "string" and slug ~= "" then
            local bucket = (type(DS.EnsureRecipes) == "function" and DS.EnsureRecipes(slug))
                or (type(DS.Recipes) == "function" and DS.Recipes(slug))
                or nil
            local rmap = type(bucket) == "table" and bucket.recipes or nil
            if type(rmap) == "table" then
                for sid in pairs(spellSet) do
                    local r = rmap[sid]
                    local iid = type(r) == "table" and (r.outputItemID or r.item or r.makes or r[2]) or nil
                    if type(iid) == "number" and iid > 0 and not items[iid] then
                        items[iid] = sid
                    end
                end
            end
        end
    end
    return items
end

function R.IsAuctionRecoveryEligible(id, snapshot, opts, customItems, marketCode, excludedItems)
    if type(id) ~= "number" or id <= 0 then return false, nil end
    opts = opts or {}
    if opts.auctionRecoveryEnabled ~= true then
        return false, nil
    end
    local slug = opts.profession or (snapshot and (snapshot.targetProfession or snapshot.slug))
    if customItems == nil then
        customItems = R.CustomRecipeItems(slug, snapshot, opts)
    end
    if customItems and customItems[id] then
        return true, "custom"
    end
    if excludedItems == nil then
        if type(opts.excludedRecoveryItems) == "table" then
            excludedItems = opts.excludedRecoveryItems
        else
            excludedItems = R.GetExcludedItems(slug)
        end
    end
    if type(excludedItems) == "table" and (excludedItems[id] or excludedItems[tostring(id)]) then
        return false, "excluded"
    end
    local explicit = opts.auctionRecoveryWhitelist or (snapshot and snapshot.auctionRecoveryWhitelist)
    if type(explicit) == "table" then
        if explicit[id] or explicit[tostring(id)] then
            return true, "watchlist"
        end
    end
    local mkt = marketCode or R.ResolveMarketCode(snapshot, opts)
    if type(whitelistProvider) == "function" then
        local ok, res = pcall(whitelistProvider, id, mkt, snapshot, opts)
        if ok and res then
            return true, "provider"
        end
    end
    local DS = getDS()
    if mkt and DS and type(DS.IsMarketEasySell) == "function" and DS.IsMarketEasySell(id, mkt) then
        return true, "watchlist"
    end
    return false, nil
end

function R.WhitelistSignature(slug, snapshot, opts)
    opts = opts or {}
    if opts.auctionRecoveryEnabled ~= true then
        return "ah-rec:off"
    end
    local mkt = R.ResolveMarketCode(snapshot, opts) or "unknown"
    local DB = getDB()
    local DS = getDS()
    local customFp = ""
    if type(opts.customRecoveryRecipes) == "table" then
        local ks = {}
        for k, v in pairs(opts.customRecoveryRecipes) do
            if v then ks[#ks + 1] = tonumber(k) or 0 end
        end
        table.sort(ks)
        local ps = {}
        for i = 1, #ks do ps[i] = tostring(ks[i]) end
        customFp = table.concat(ps, ",")
    elseif type(DB) == "table" and type(DB.CustomRecoveryFingerprint) == "function" then
        customFp = DB.CustomRecoveryFingerprint(slug)
    end
    local exOptFp = ""
    if type(opts.excludedRecoveryItems) == "table" then
        local ks = {}
        for k, v in pairs(opts.excludedRecoveryItems) do
            if v then ks[#ks + 1] = tonumber(k) or 0 end
        end
        table.sort(ks)
        local ps = {}
        for i = 1, #ks do ps[i] = tostring(ks[i]) end
        exOptFp = table.concat(ps, ",")
    end
    local expFp = ""
    local explicit = opts.auctionRecoveryWhitelist or (snapshot and snapshot.auctionRecoveryWhitelist)
    if type(explicit) == "table" then
        local ks = {}
        for k, v in pairs(explicit) do
            if v then ks[#ks + 1] = tonumber(k) or tostring(k) end
        end
        table.sort(ks, function(a, b) return tostring(a) < tostring(b) end)
        local ps = {}
        for i = 1, #ks do ps[i] = tostring(ks[i]) end
        expFp = table.concat(ps, ",")
    end
    local updatedAt = (DS and type(DS.MarketWatchlistUpdatedAt) == "function" and DS.MarketWatchlistUpdatedAt()) or ""
    return table.concat({ "ah-rec:on", mkt, updatedAt, customFp, exOptFp, expFp }, ":")
end

local function rerate(q, fee, _unused, auctionAllowed, eligibilitySource)
    local minGain = cfgNum("RERATE_MIN_AH_GAIN_COPPER", 100)
    q.auctionNet = q.auctionGross and fee and floor(q.auctionGross * (100 - fee) / 100 + 1e-9) or nil
    q.assumedAllSold = nil
    q.missing = nil
    q.unsellable = q.bound and true or nil
    q.auctionEligible = (auctionAllowed == true and not q.bound) or nil
    q.eligibilitySource = q.auctionEligible and eligibilitySource or nil
    if q.npcUnit ~= nil then
        q.unit = q.npcUnit
        q.source = "npc"
        if q.auctionEligible and q.auctionNet then
            local threshold = (eligibilitySource == "custom") and 0 or minGain
            if q.auctionNet - q.npcUnit > threshold then
                q.unit = q.auctionNet
                q.source = "ah"
                q.assumedAllSold = true
            end
        end
    elseif q.auctionEligible and q.auctionNet and q.auctionNet > 0 then
        q.unit = q.auctionNet
        q.source = "ah"
        q.assumedAllSold = true
    else
        q.unit = 0
        q.source = "unknown"
        q.missing = true
    end
    return q
end
R.Rerate = rerate

local function quote(id, s, fee, stamp, live, auctionAllowed, eligibilitySource)
    local npc
    if not live and type(s.sellPrices) == "table" and s.sellPrices[id] ~= nil then
        npc = s.sellPrices[id]
    else
        npc = R.NPCSellPriceOf(id)
    end
    if not amount(npc) then npc = nil else npc = floor(npc) end

    local b = getAuctionBridge()
    local auction = live and livePrice(id) or (s.prices and s.prices[id])
    if not amount(auction) or auction == 0 then
        local depth = live and (b and type(b.GetAuctionDepth) == "function" and b.GetAuctionDepth(id))
            or (s.auctionDepth and s.auctionDepth[id])
        if type(depth) == "table" and type(depth.levels) == "table" then
            auction = R.RobustFloorPrice(depth.levels)
        else
            auction = nil
        end
    end

    local supply = live and (b and type(b.GetAuctionSupply) == "function" and b.GetAuctionSupply(id, true))
        or (s.auctionSupply and s.auctionSupply[id])
    local ra = getRouteAuto()
    local maxAge = (ra and type(ra.MaxAuctionSupplyAgeSeconds) == "function" and ra.MaxAuctionSupplyAgeSeconds())
        or cfgNum("SUPPLY_MAX_AGE_SEC", 172800)
    local age = type(supply) == "table" and type(supply.observedAt) == "number" and (stamp - supply.observedAt)
    local reliable = type(supply) == "table"
        and amount(supply.quantity) and supply.quantity == floor(supply.quantity)
        and supply.complete == true
        and supply.ownerExcluded ~= false
        and supply.source == "client-auction-results"
        and ((b and type(b.ForceExpiredActive) == "function" and b.ForceExpiredActive())
            or (age and age >= 0 and age <= maxAge)) or false
    local estimated = false
    local blocked = bound(id, live and {} or s)
    local net = auction and fee and floor(auction * (100 - fee) / 100 + 1e-9) or nil
    local q = {
        id = id,
        npcUnit = npc,
        auctionGross = auction,
        auctionNet = net,
        bound = blocked,
        quantity = supply and supply.quantity,
        observedAt = supply and supply.observedAt,
        complete = supply and supply.complete,
        ownerExcluded = supply and supply.ownerExcluded,
        supplySource = supply and supply.source,
        supplyReliable = reliable,
        supplyEstimated = estimated,
        market = supply and supply.market,
        batch = supply and supply.batch,
    }
    return rerate(q, fee, nil, auctionAllowed, eligibilitySource)
end

local identityFields = {
    "npcUnit", "auctionGross", "auctionNet", "bound", "quantity", "observedAt",
    "complete", "ownerExcluded", "supplySource", "supplyReliable", "supplyEstimated",
    "market", "batch", "source", "unit", "missing", "auctionEligible", "eligibilitySource",
}
local function identity(q)
    local p = {}
    for _, key in ipairs(identityFields) do
        p[#p + 1] = key .. "=" .. tostring(q[key])
    end
    return table.concat(p, ";")
end

function R.Options(opts, slug)
    opts = opts or {}
    slug = slug or opts.profession or opts.slug
    local DB = getDB()
    local db
    if type(DB) == "function" or (type(DB) == "table" and type(getmetatable(DB)) == "table" and getmetatable(DB).__call) then
        local ok, res = pcall(DB)
        if ok and type(res) == "table" then db = res end
    elseif type(DB) == "table" and type(DB.Get) == "function" then
        local ok, res = pcall(DB.Get)
        if ok and type(res) == "table" then db = res end
    end
    local prof = type(db) == "table" and type(db.prof) == "table" and db.prof or nil
    local ps = prof and type(slug) == "string" and type(prof.professionSettings) == "table" and prof.professionSettings[slug] or nil

    local function readOverride(k)
        if type(DB) == "table" and type(DB.SettingRaw) == "function" then
            local ok, v = pcall(DB.SettingRaw, k, slug)
            if ok and v ~= nil then return v end
        end
        if type(ps) == "table" and ps[k] ~= nil then return ps[k] end
        if type(prof) == "table" and prof[k] ~= nil then return prof[k] end
        return nil
    end

    if opts.recoveryEnabled == nil then
        if opts.scheme == "net" then
            opts.recoveryEnabled = true
        elseif opts.scheme == "cost" or opts.scheme == "fixed" or opts.scheme == "fishing" then
            opts.recoveryEnabled = false
        else
            local v = readOverride("recoveryEnabled")
            if v ~= nil then opts.recoveryEnabled = v == true else opts.recoveryEnabled = false end
        end
    end
    if opts.auctionRecoveryEnabled == nil then
        local v = readOverride("auctionRecoveryEnabled")
        if v ~= nil then opts.auctionRecoveryEnabled = v == true else opts.auctionRecoveryEnabled = (slug ~= "mining") end
    end
    if opts.recoveryFeePercent == nil then
        local v = readOverride("recoveryFeePercent")
        if type(v) == "number" then opts.recoveryFeePercent = v end
    end
    return opts
end

function R.Capture(snapshot, opts, tick)
    snapshot = snapshot or {}
    local slug = (opts and (opts.profession or opts.slug)) or snapshot.slug or snapshot.targetProfession
    opts = R.Options(opts, slug)
    local wlSig = R.WhitelistSignature(slug, snapshot, opts)
    local marketCode = R.ResolveMarketCode(snapshot, opts)
    local customItems = R.CustomRecipeItems(slug, snapshot, opts)
    local excludedItems = (type(opts.excludedRecoveryItems) == "table" and opts.excludedRecoveryItems)
        or R.GetExcludedItems(slug)
    if snapshot.recovery and snapshot.recovery.revision == R.REVISION and snapshot.recovery.quotes then
        local old = snapshot.recovery
        if opts.recoveryEnabled ~= nil and opts.recoveryEnabled ~= old.enabled
            or (opts.auctionRecoveryEnabled == true) ~= (old.auctionRecoveryEnabled == true)
            or wlSig ~= old.whitelistSignature
            or percent(opts.recoveryFeePercent) and opts.recoveryFeePercent ~= old.feePercent then
            local r = copy(old, tick)
            if opts.recoveryEnabled ~= nil then r.enabled = opts.recoveryEnabled ~= false end
            r.auctionRecoveryEnabled = opts.auctionRecoveryEnabled == true
            r.whitelistSignature = wlSig
            r.marketCode = marketCode
            if percent(opts.recoveryFeePercent) then
                r.feePercent = opts.recoveryFeePercent
                r.feeSource = "manual"
                r.feeReference = false
                r.feeOverride = opts.recoveryFeePercent
            end
            for id, q in pairs(r.quotes) do
                local okAH, eligSrc = R.IsAuctionRecoveryEligible(id, snapshot, opts, customItems, marketCode, excludedItems)
                rerate(q, r.feePercent, nil, okAH, eligSrc)
                if tick then tick() end
            end
            snapshot.recovery = r
        end
        return snapshot.recovery
    end
    local fee, source, reference = R.Fee(snapshot, opts)
    local r = {
        revision = R.REVISION,
        enabled = opts.recoveryEnabled ~= false,
        auctionRecoveryEnabled = opts.auctionRecoveryEnabled == true,
        whitelistSignature = wlSig,
        marketCode = marketCode,
        feePercent = fee,
        feeSource = source,
        feeReference = reference,
        feeOverride = opts.recoveryFeePercent,
        clientFee = copy(snapshot.auctionFee, tick),
        capturedAt = snapshot.stamp or now(),
        quotes = {},
    }
    for _, recipe in ipairs(snapshot.recipes or {}) do
        local itemID = recipe.item or recipe.outputItemID
        if type(itemID) == "number" and itemID > 0 and (recipe.count or 1) > 0 then
            local okAH, eligSrc = R.IsAuctionRecoveryEligible(itemID, snapshot, opts, customItems, marketCode, excludedItems)
            r.quotes[itemID] = quote(itemID, snapshot, fee, r.capturedAt, false, okAH, eligSrc)
            if r.quotes[itemID].missing then requestMissingItem(itemID) end
        end
        if tick then tick() end
    end
    snapshot.recovery = r
    return r
end

local function revenue(state, snapshot, produced)
    local total = 0
    for id, count in pairs(produced or {}) do
        local q = snapshot and snapshot.recovery and snapshot.recovery.quotes[id]
        local retained = snapshot and snapshot.retainedToolItems and snapshot.retainedToolItems[id] or 0
        local purchased = max(0, ((state.inv or {})[id] or 0) - ((state.produced or {})[id] or 0))
        local sale = max(0, count - max(0, retained - purchased))
        if q and amount(count) then total = total + sale * (q.unit or 0) end
    end
    return total
end

function R.StateRevenue(state, snapshot)
    return revenue(state, snapshot, state and state.produced)
end

function R.PriorityRevenue(state, snapshot)
    return revenue(state, snapshot, state and (state.priorityProduced or state.produced))
end

function R.Objective(state, snapshot)
    local r = snapshot and snapshot.recovery
    return (state and state.money or 0) - (r and r.enabled and R.PriorityRevenue(state, snapshot) or 0)
end

local function changed(result, opts)
    local old = result and result.recoverySnapshot
    if not old or result.recoveryRevision ~= R.REVISION then return true end
    local slug = (opts and (opts.profession or opts.slug)) or (result and (result.profession or result.slug))
    opts = opts or {
        profession = slug,
        recoveryEnabled = old.enabled,
        auctionRecoveryEnabled = old.auctionRecoveryEnabled,
        recoveryFeePercent = old.feeOverride,
    }
    opts = R.Options(copy(opts), slug)
    if (opts.recoveryEnabled ~= false) ~= old.enabled
        or (opts.auctionRecoveryEnabled == true) ~= (old.auctionRecoveryEnabled == true) then
        return true
    end
    local supplied = opts.snapshot
    local wlSig = R.WhitelistSignature(slug, supplied, opts)
    if wlSig ~= (old.whitelistSignature or "ah-rec:off") then
        return true
    end
    if supplied and supplied.recovery and supplied.recovery.revision == R.REVISION then
        local current = supplied.recovery
        if current.enabled ~= old.enabled
            or (current.auctionRecoveryEnabled == true) ~= (old.auctionRecoveryEnabled == true)
            or current.whitelistSignature ~= old.whitelistSignature
            or current.feePercent ~= old.feePercent
            or current.feeSource ~= old.feeSource then
            return true
        end
        for id, q in pairs(old.quotes or {}) do
            if not current.quotes[id] or identity(current.quotes[id]) ~= identity(q) then return true end
        end
        return false
    end
    local fee, source, reference = R.Fee(supplied or { auctionFee = old.clientFee }, opts)
    if fee ~= old.feePercent or source ~= old.feeSource or reference ~= old.feeReference then return true end
    local mkt = R.ResolveMarketCode(supplied, opts)
    local customItems = R.CustomRecipeItems(slug, supplied, opts)
    for id, q in pairs(old.quotes or {}) do
        local okAH, eligSrc = R.IsAuctionRecoveryEligible(id, supplied, opts, customItems, mkt)
        if identity(quote(id, supplied or {}, fee, now(), not supplied, okAH, eligSrc)) ~= identity(q) then
            return true
        end
    end
    return false
end

local changedMemo = setmetatable({}, { __mode = "k" })
function R.Invalidate()
    changedMemo = setmetatable({}, { __mode = "k" })
end

function R.Changed(result, opts)
    if not result or (opts and opts.snapshot) or type(_G.GetTime) ~= "function" then
        return changed(result, opts)
    end
    local stamp = _G.GetTime()
    local bridge = getAuctionBridge()
    local revision = bridge and type(bridge.SupplyRevision) == "function" and bridge.SupplyRevision() or 0
    local slug = (opts and (opts.profession or opts.slug)) or result.profession or result.slug
    local wlSig = R.WhitelistSignature(slug, nil, R.Options(copy(opts or {}), slug))
    local signature = tostring(opts and opts.recoveryEnabled) .. ":" .. tostring(opts and opts.auctionRecoveryEnabled)
        .. ":" .. tostring(opts and opts.recoveryFeePercent)
        .. ":" .. wlSig .. ":" .. tostring(revision)
    local previous = changedMemo[result]
    if previous and previous.signature == signature and stamp >= previous.at and (stamp - previous.at) < 1 then
        return previous.value
    end
    local value = changed(result, opts)
    changedMemo[result] = { signature = signature, at = stamp, value = value }
    return value
end

local function recipeFor(step, snapshot)
    if step.recipe then return step.recipe end
    local key = tostring(step.profession or snapshot.slug or "") .. ":" .. tostring(step[3])
    if snapshot.byKey and snapshot.byKey[key] then return snapshot.byKey[key] end
    for _, r in ipairs(snapshot.recipes or {}) do
        if (r.spell or r.spellID) == step[3] and (not step.profession or r.profession == step.profession) then
            return r
        end
    end
    return nil
end

local function trace(result, snapshot)
    local recorded = result.actions and #result.actions > 0
    if recorded then
        for _, a in ipairs(result.actions) do
            if a.type == "buy" or a.type == "formula" then return result.actions end
        end
        if #(result.mats or {}) == 0 and #(result.formulas or {}) == 0 then return result.actions end
    end
    local out = {}
    for _, m in ipairs(result.mats or {}) do
        local n = m.count or m[2] or m.need or 0
        out[#out + 1] = { type = "buy", item = m.id or m[1], count = n, cost = m.cost or (m.unit or 0) * n, owner = m.owner }
    end
    for _, f in ipairs(result.formulas or {}) do
        local r = f.recipes and f.recipes[1]
        out[#out + 1] = {
            type = "formula",
            cost = f.cost or 0,
            owner = f.recipeKey or (r and (r.key or (tostring(r.profession) .. ":" .. tostring(r.spell or r.spellID)))),
        }
    end
    if recorded then
        for _, a in ipairs(result.actions) do out[#out + 1] = a end
        return out
    end
    local rows = result.steps or {}
    for i, step in ipairs(rows) do
        local r = recipeFor(step, snapshot)
        if step.kind == "essence_conversion" or step.kind == "conversion" then
            local c = step.conversion or {}
            local n = step.expectedCrafts or step[4] or 0
            local source = c.inputItemID or step.sourceItem
            local input = c.inputCount or step.sourcePerConversion
            local target = c.outputItemID or step.targetItem or step.item
            local output = c.outputCount or step.targetPerConversion or step.outputMin
            if source and target and input and output then
                out[#out + 1] = {
                    id = "derived:" .. i,
                    type = "convert",
                    count = n,
                    owner = step.owner,
                    inputs = { { source, input * n } },
                    outputs = { { target, output * n } },
                }
            end
        elseif r and not step.checkpoint then
            local n = step[4] or step.count or 0
            local inputs = {}
            for _, m in ipairs(r.mats or {}) do inputs[#inputs + 1] = { m[1], m[2] * n } end
            local id = r.item or r.outputItemID
            local qty = (r.count or 1) * n
            out[#out + 1] = {
                id = "derived:" .. i,
                type = "craft",
                profession = r.profession,
                spell = r.spell or r.spellID,
                count = n,
                inputs = inputs,
                outputs = id and { { id, qty } } or {},
                item = id,
                outputCount = qty,
                derivedStep = step,
                derivedIndex = i,
                derivedLength = #rows,
            }
        end
    end
    return out
end

local sumFields = {
    "productionCost", "attributedCost", "transferredCost", "recoveryTotal",
    "saleCount", "producedCount", "consumedCount", "naturalRemainder",
    "levelingRemainder", "demandCount", "demandCost",
}

local function newAccounting()
    local a = { recoveryOutputs = {} }
    for _, key in ipairs(sumFields) do a[key] = 0 end
    return a
end

local function addAccounting(target, a, tick)
    for _, key in ipairs(sumFields) do target[key] = (target[key] or 0) + (a[key] or 0) end
    for _, output in ipairs(a.recoveryOutputs or {}) do
        target.recoveryOutputs[#target.recoveryOutputs + 1] = copy(output, tick)
    end
end

function R.GroupOutputs(outputs, tick)
    local grouped, index = {}, {}
    for _, output in ipairs(outputs or {}) do
        local key = table.concat({
            tostring(output.id),
            tostring(output.source or ""),
            tostring(output.unit or 0),
            output.missing and "1" or "0",
        }, "\031")
        local entry = index[key]
        if not entry then
            entry = copy(output)
            entry.count = 0
            entry.cost = 0
            entry.revenue = 0
            index[key] = entry
            grouped[#grouped + 1] = entry
        end
        entry.count = entry.count + (output.count or 0)
        entry.cost = entry.cost + (output.cost or 0)
        entry.revenue = entry.revenue + (output.revenue or 0)
        if tick then tick() end
    end
    return grouped
end

function R.Apply(result, snapshot, tick)
    if not result then return end
    snapshot = snapshot or {}
    local frozen = R.Capture(snapshot, {
        profession = result.profession or snapshot.slug or snapshot.targetProfession,
        scheme = result.scheme,
        recoveryEnabled = result.recoveryEnabled,
        auctionRecoveryEnabled = result.auctionRecoveryEnabled ~= nil and result.auctionRecoveryEnabled
            or (snapshot.recovery and snapshot.recovery.auctionRecoveryEnabled),
    }, tick)
    result.recoveryRevision = R.REVISION
    result.recoveryEnabled = frozen.enabled
    result.auctionRecoveryEnabled = frozen.auctionRecoveryEnabled == true
    result.recoveryMarketCode = frozen.marketCode
    result.recoveryWhitelistSignature = frozen.whitelistSignature
    result.recoveryOptimized = frozen.enabled and (result.scheme == "net" or result.scheme == "cheapest") and not result.procurement or false
    result.recoverySnapshot = copy(frozen, tick)
    result.recoveryQuoteMissing = 0
    for _, q in pairs(frozen.quotes or {}) do
        if q.missing then result.recoveryQuoteMissing = result.recoveryQuoteMissing + 1 end
        if tick then tick() end
    end
    result.recoveryFeeMissing = frozen.feePercent == nil or nil
    if result.recoveryOptimized and (result.recoveryQuoteMissing > 0 or result.recoveryFeeMissing) then
        result.optimal = false
    end
    result.purchaseTotal = result.total or 0
    result.recoveryTotal = 0
    result.saleOutputs = {}
    result.recoveryMissing = 0
    result.recoveryMissingItems = {}
    result.purchaseRemainders = {}
    result.demandAttribution = {}
    result.demandCost = 0
    result.demandNonCraftCost = 0
    result.recoveryAssumesAllSold = false
    result.recoveryEstimated = nil

    local actions = trace(result, snapshot)
    local pools, poolHeads, accounts, byID, byStep, byRecipe, formulaCosts, recipeCounts = {}, {}, {}, {}, {}, {}, {}, {}
    local function key(a) return tostring(a.profession or "") .. ":" .. tostring(a.spell or 0) end
    for i, a in ipairs(actions) do
        if a.type == "craft" or a.type == "specialization_quest" then
            local k = a.type == "specialization_quest" and ("quest:" .. tostring(a.quest and a.quest.id or a.goalID)) or key(a)
            local ac = newAccounting()
            ac.key = k
            ac.actionID = a.id
            ac.item = a.item
            ac.count = a.count or 0
            accounts[i] = ac
            if a.id then byID[a.id] = ac end
            if a.derivedStep then
                byStep[a.derivedStep] = ac
                local equivalent = result.steps and result.steps[a.derivedIndex]
                if equivalent and #result.steps == a.derivedLength and equivalent[3] == a.spell and equivalent[4] == a.count then
                    byStep[equivalent] = ac
                end
            end
            byRecipe[k] = byRecipe[k] or {}
            byRecipe[k][#byRecipe[k] + 1] = ac
            recipeCounts[k] = (recipeCounts[k] or 0) + max(1, a.count or 0)
        elseif a.type == "formula" and a.owner then
            formulaCosts[a.owner] = (formulaCosts[a.owner] or 0) + (a.cost or 0)
        end
        if tick then tick() end
    end

    local function put(id, n, cost, origin, owner, usable)
        if not id or not n or n <= 0 then return end
        local p = pools[id] or {}
        pools[id] = p
        p[#p + 1] = { count = n, cost = cost, origin = origin, owner = owner, usable = usable ~= false }
    end

    local function take(id, n, consumer, terminalDemand)
        local cost, remaining = 0, n
        local pool = pools[id] or {}
        local heads = poolHeads[id] or { 1, 1 }
        poolHeads[id] = heads
        for pass = 1, 2 do
            local index = heads[pass]
            while n > 0 and index <= #pool do
                local lot = pool[index]
                if tick then tick() end
                if lot.usable and (lot.origin == nil) == (pass == 1) and n > 0 and lot.count > 0 then
                    if not lot.origin and not lot.owner and consumer then
                        lot.owner = consumer.key
                        lot.ownerAccount = consumer
                    end
                    local used = min(n, lot.count)
                    local part = lot.cost * used / lot.count
                    lot.count = lot.count - used
                    lot.cost = lot.cost - part
                    n = n - used
                    cost = cost + part
                    if lot.origin then
                        if terminalDemand then
                            lot.origin.attributedCost = lot.origin.attributedCost + part
                            lot.origin.demandCost = lot.origin.demandCost + part
                            lot.origin.demandCount = lot.origin.demandCount + used
                        else
                            lot.origin.transferredCost = lot.origin.transferredCost + part
                            lot.origin.consumedCount = lot.origin.consumedCount + used
                        end
                    elseif terminalDemand then
                        result.demandNonCraftCost = result.demandNonCraftCost + part
                    end
                end
                if not lot.usable or (lot.origin == nil) ~= (pass == 1) or lot.count <= 0 then
                    index = index + 1
                else
                    break
                end
            end
            heads[pass] = index
        end
        return cost, remaining - n
    end

    for i, a in ipairs(actions) do
        if a.type == "buy" then
            put(a.item, a.count, a.cost or 0, nil, a.owner)
        elseif a.type == "seed" then
            put(a.item, a.count, 0, nil, nil, a.usableOutput)
        elseif a.type == "convert" then
            local cost = 0
            for _, input in ipairs(a.inputs or {}) do cost = cost + take(input[1], input[2]) end
            local outputN = 0
            for _, output in ipairs(a.outputs or {}) do outputN = outputN + (output[2] or 0) end
            if outputN > 0 then
                for _, output in ipairs(a.outputs) do
                    put(output[1], output[2], cost * output[2] / outputN, nil, a.owner, a.usableOutput)
                end
            end
        elseif accounts[i] then
            local ac = accounts[i]
            local cost = 0
            for _, input in ipairs(a.inputs or {}) do cost = cost + take(input[1], input[2], ac) end
            cost = cost + (formulaCosts[ac.key] or 0) * max(1, a.count or 0) / max(1, recipeCounts[ac.key] or 1)
            ac.productionCost = cost
            local outputN = 0
            for _, o in ipairs(a.outputs or {}) do outputN = outputN + (o[2] or 0) end
            ac.producedCount = outputN
            if outputN > 0 and a.type == "craft" then
                for _, o in ipairs(a.outputs) do put(o[1], o[2], cost * o[2] / outputN, ac, nil, a.usableOutput) end
            else
                ac.attributedCost = cost
            end
        end
        if tick then tick() end
    end

    for id, n in pairs(result.consumedDemands or {}) do
        local cost, consumed = take(id, n, nil, true)
        result.demandAttribution[#result.demandAttribution + 1] = { id = id, count = consumed, cost = cost }
        result.demandCost = result.demandCost + cost
        if tick then tick() end
    end
    table.sort(result.demandAttribution, function(a, b) return a.id < b.id end)

    result.retainedTools = {}
    local demandNonCraftCost = result.demandNonCraftCost
    for id, n in pairs(snapshot.retainedToolItems or result.retainedToolItems or {}) do
        local cost, retained = take(id, n, nil, true)
        if retained > 0 then
            result.retainedTools[#result.retainedTools + 1] = { id = id, count = retained, cost = cost }
        end
        if tick then tick() end
    end
    result.demandNonCraftCost = demandNonCraftCost

    local sold, missing = {}, {}
    for id, pool in pairs(pools) do
        for _, lot in ipairs(pool) do
            if tick then tick() end
            if lot.count > 0 then
                if lot.origin then
                    local ac = lot.origin
                    ac.attributedCost = ac.attributedCost + lot.cost
                    ac.saleCount = ac.saleCount + lot.count
                    local q = frozen.quotes[id] or { unit = 0, source = "unknown", missing = true }
                    local entry = sold[id]
                    if not entry then
                        entry = copy(q)
                        entry.id = id
                        entry.count = 0
                        entry.cost = 0
                        entry.revenue = 0
                        sold[id] = entry
                    end
                    local revenueVal = lot.count * (q.unit or 0)
                    entry.count = entry.count + lot.count
                    entry.cost = entry.cost + lot.cost
                    entry.revenue = entry.revenue + revenueVal
                    ac.recoveryTotal = ac.recoveryTotal + revenueVal
                    ac.recoveryOutputs[#ac.recoveryOutputs + 1] = {
                        id = id,
                        count = lot.count,
                        cost = lot.cost,
                        unit = q.unit or 0,
                        source = q.source,
                        revenue = revenueVal,
                        missing = q.missing,
                    }
                    if q.missing then missing[id] = true end
                else
                    result.purchaseRemainders[#result.purchaseRemainders + 1] = {
                        id = id,
                        count = lot.count,
                        cost = lot.cost,
                        owner = lot.owner,
                    }
                    local owner = lot.ownerAccount or (lot.owner and byRecipe[lot.owner] and byRecipe[lot.owner][1])
                    if owner then owner.attributedCost = owner.attributedCost + lot.cost end
                end
            end
        end
    end

    for _, ac in pairs(accounts) do
        local per = ac.count > 0 and ac.producedCount / ac.count or 0
        local required = ac.consumedCount + ac.demandCount
        local material = per > 0 and ceil(required / per) or 0
        ac.naturalRemainder = min(ac.saleCount, max(0, material * per - required))
        ac.levelingRemainder = ac.saleCount - ac.naturalRemainder
        if tick then tick() end
    end

    for id, entry in pairs(sold) do
        result.saleOutputs[#result.saleOutputs + 1] = entry
        result.recoveryTotal = result.recoveryTotal + entry.revenue
        if entry.supplyEstimated then result.recoveryEstimated = true end
        if entry.source == "ah" then result.recoveryAssumesAllSold = true end
        if missing[id] then
            result.recoveryMissing = result.recoveryMissing + 1
            result.recoveryMissingItems[#result.recoveryMissingItems + 1] = id
        end
        if tick then tick() end
    end
    table.sort(result.saleOutputs, function(a, b) return a.id < b.id end)
    table.sort(result.recoveryMissingItems)
    table.sort(result.purchaseRemainders, function(a, b) return a.id < b.id end)

    local function fill(step)
        local total = newAccounting()
        local found = false
        if byStep[step] then
            addAccounting(total, byStep[step], tick)
            found = true
        end
        if not found then
            for _, id in ipairs(step.actionIDs or {}) do
                if byID[id] then
                    addAccounting(total, byID[id], tick)
                    found = true
                end
            end
        end
        if not found and step.actionID and byID[step.actionID] then
            addAccounting(total, byID[step.actionID], tick)
            found = true
        end
        if not found then
            local r = recipeFor(step, snapshot)
            local k = step.kind == "specialization_quest" and ("quest:" .. tostring(step.goalID))
                or (r and (r.key or (tostring(r.profession) .. ":" .. tostring(r.spell or r.spellID))) or key({ profession = step.profession, spell = step[3] }))
            for _, a in ipairs(byRecipe[k] or {}) do addAccounting(total, a, tick) end
            local all = recipeCounts[k] or 0
            local count = step[4] or 0
            if all > 0 and count > 0 and count < all then
                local ratio = count / all
                for _, field in ipairs(sumFields) do total[field] = total[field] * ratio end
                for _, o in ipairs(total.recoveryOutputs) do
                    o.count = o.count * ratio
                    o.cost = o.cost * ratio
                    o.revenue = o.revenue * ratio
                end
            end
        end
        for _, field in ipairs(sumFields) do step[field] = total[field] end
        step.attributedCostExact = nil
        step.recoveryOutputs = R.GroupOutputs(total.recoveryOutputs, tick)
        step.netTotal = step.attributedCost - step.recoveryTotal
        step.costTransferred = step.saleCount == 0 and step.transferredCost > 0 or nil
        return step.attributedCost
    end

    local allocated = 0
    for _, step in ipairs(result.steps or {}) do
        allocated = allocated + fill(step)
        if tick then tick() end
    end

    local delta = result.purchaseTotal - result.demandNonCraftCost - allocated
    result.recoveryUnallocatedCost = delta
    local last = result.steps and result.steps[#result.steps]
    if last and math.abs(delta) > 1e-8 then
        last.attributedCost = last.attributedCost + delta
        last.netTotal = last.attributedCost - last.recoveryTotal
        result.recoveryUnallocatedCost = 0
    end

    local exact, rounded = 0, 0
    for _, step in ipairs(result.steps or {}) do
        step.attributedCostExact = step.attributedCost
        exact = exact + step.attributedCostExact
        local nextRounded = floor(exact + 0.5 + 1e-8)
        step.attributedCost = nextRounded - rounded
        rounded = nextRounded
        step.netTotal = step.attributedCost - (step.recoveryTotal or 0)
        if tick then tick() end
    end

    result.attributedTotal = result.purchaseTotal
    result.netTotal = result.purchaseTotal - result.recoveryTotal
    result.productPartial = result.recoveryMissing > 0
    return result
end

local delegateInvalidate = nil
local function registerDelegate()
    local API = getAPI()
    if not API or type(API.RegisterDelegate) ~= "function" then return end
    local prev = type(API.GetDelegate) == "function" and API.GetDelegate("pricing") or nil
    local impl = {}
    if type(prev) == "table" then
        for k, v in pairs(prev) do impl[k] = v end
    end
    if not impl.NPCSellPriceOf then
        impl.NPCSellPriceOf = R.NPCSellPriceOf
    end
    local prevInv = type(prev) == "table" and type(prev.Invalidate) == "function" and prev.Invalidate or nil
    if prevInv == delegateInvalidate and delegateInvalidate ~= nil then
        impl.Invalidate = delegateInvalidate
    elseif prevInv and prevInv ~= R.Invalidate then
        local active = false
        delegateInvalidate = function()
            if active then return end
            active = true
            R.Invalidate()
            pcall(prevInv)
            active = false
        end
        impl.Invalidate = delegateInvalidate
    else
        impl.Invalidate = R.Invalidate
    end
    API.RegisterDelegate("pricing", impl)
end

R.RegisterDelegate = registerDelegate
registerDelegate()
