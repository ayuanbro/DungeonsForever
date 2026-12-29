local ns = _G.DF_NS or {}

local Host = ns.ProfHost
if type(Host) ~= "table" then return end
local TT = ns.TierModule
if type(TT) ~= "table" then return end
local G = ns.ClassEnchantGuide
if type(G) ~= "table" then return end
local hui = ns.hui

local DG = Host.DG
local MakeFS = Host.MakeFS
local NewButton = Host.NewButton
local C_GOLD, C_GREY, C_DIM, C_WHITE, C_TEXT = Host.C_GOLD, Host.C_GREY, Host.C_DIM, Host.C_WHITE, Host.C_TEXT
local FALLBACK = Host.FALLBACK_ICON
local L = ns.L
local format = string.format

local E = {}
ns.EnchantUI = E

local RegisterDecodedHook

local HDR_Y = 16
local BODY = 48
local LEFT_W = 244
local GAP = 8
local CARD_H = 46
local CARD_GAP = 6
local PAD = 12
local MAP_MAX_H = 150
local PIN_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc"

local function safeCall(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    if ok then return v end
    return nil
end

local function GetInfo(id)
    if C_Item and type(C_Item.GetItemInfo) == "function" then
        local a, b, c, d, e, f, g, h, i, j = C_Item.GetItemInfo(id)
        return a, b, c, d, e, f, g, h, i, j
    end
    if type(GetItemInfo) == "function" then return GetItemInfo(id) end
    return nil
end

local function ItemName(id)
    local n2 = GetInfo(id)
    if type(n2) == "string" and n2 ~= "" then return n2 end
    local n = safeCall(DG.ItemName, id)
    if type(n) == "string" and n ~= "" and n ~= tostring(id) and n ~= "暂时没有客户端数据" then return n end
    if type(id) == "number" and C_Item and C_Item.RequestLoadItemDataByID then
        safeCall(C_Item.RequestLoadItemDataByID, id)
    end
    return format(L["物品 #%d"], id)
end

local function ItemIcon(id)
    local ic = safeCall(C_Item and C_Item.GetItemIconByID, id)
    if ic then return ic end
    local _, _, _, _, _, _, _, _, _, icon = GetInfo(id)
    return icon or FALLBACK
end

local function Owned(id)
    local c = safeCall(C_Item and C_Item.GetItemCount, id, true, true)
    if not c then c = safeCall(GetItemCount, id, true, true) end
    return tonumber(c) or 0
end

local function ItemOwned(item)
    local ids = item.mids or { item.mid }
    local t = 0
    for i = 1, #ids do t = t + Owned(ids[i]) end
    return t
end

local function OurPrice(id)
    local api
    if type(ns.EnsureProfAPI) == "function" then
        local ok, a = pcall(ns.EnsureProfAPI)
        if ok and type(a) == "table" then api = a end
    end
    if not api and type(ns.ProfAPI) == "table" then api = ns.ProfAPI end
    if api and type(api.AHPriceOf) == "function" then
        local ok, p = pcall(api.AHPriceOf, id)
        local v = ok and tonumber(p) or nil
        if v and v > 0 then return v end
    end
    return nil
end

local function AHPrice(id)
    local a = _G.Auctionator
    local api = a and a.API
    if api then
        local v1 = api.v1
        if type(v1) == "table" and type(v1.GetAuctionPriceByItemID) == "function" then
            local v = safeCall(v1.GetAuctionPriceByItemID, "DungeonsForeverClass", id)
            if type(v) == "number" and v > 0 then return v end
        end
        local v2 = api.v2
        if type(v2) == "table" and type(v2.GetAuctionPriceByItemID) == "function" then
            local v = safeCall(v2.GetAuctionPriceByItemID, "DungeonsForeverClass", id)
            if type(v) == "number" and v > 0 then return v end
        end
    end
    local ea = _G.EasyAuctionAPI
    if ea then
        local v = safeCall(ea.GetItemPrice, id)
        if type(v) == "number" and v > 0 then return v end
    end
    return nil
end

local function PriceOf(id)
    return OurPrice(id) or AHPrice(id)
end

local function Money(c)
    c = math.floor(tonumber(c) or 0)
    if c <= 0 then return nil end
    local g = math.floor(c / 10000)
    local s = math.floor((c % 10000) / 100)
    local cc = c % 100
    local parts = {}
    if g > 0 then parts[#parts + 1] = g .. "金" end
    if s > 0 then parts[#parts + 1] = s .. "银" end
    if g == 0 and s == 0 then parts[#parts + 1] = cc .. "铜" end
    return table.concat(parts, " ")
end

local function CoinStr(c)
    c = math.floor(tonumber(c) or 0)
    if c <= 0 then return nil end
    local g = math.floor(c / 10000)
    local s = math.floor((c % 10000) / 100)
    local cc = c % 100
    local parts = {}
    if g > 0 then parts[#parts + 1] = g .. "|TInterface\\MoneyFrame\\UI-GoldIcon:0:0|t" end
    if s > 0 then parts[#parts + 1] = s .. "|TInterface\\MoneyFrame\\UI-SilverIcon:0:0|t" end
    if cc > 0 or #parts == 0 then parts[#parts + 1] = cc .. "|TInterface\\MoneyFrame\\UI-CopperIcon:0:0|t" end
    return table.concat(parts, " ")
end

local ChipCol = (hui and hui.ChipColors) or {}
local INK_NEUTRAL = ChipCol.neutral or { 0.62, 0.62, 0.68 }
local INK_SUCCESS = ChipCol.success or { 0.40, 0.80, 0.45 }
local INK_INFO = ChipCol.info or { 0.46, 0.72, 1.00 }

local function DBLibs()
    local ql = _G.QuestieLoader
    local mods = type(ql) == "table" and ql._modules or nil
    local DBq = ns.LocalQuestDB or (type(mods) == "table" and mods.QuestieDB) or nil
    local Z = ns.LocalZoneDB or (type(mods) == "table" and mods.ZoneDB) or nil
    return DBq, Z
end

local SpawnCache = {}
local function ResolveSpawnMap(objId)
    if type(objId) ~= "number" then return nil end
    if SpawnCache[objId] ~= nil then return SpawnCache[objId] or nil end
    local DBq, Z = DBLibs()
    if not (DBq and type(DBq.QueryObjectSingle) == "function" and Z and type(Z.GetUiMapIdByAreaId) == "function") then
        SpawnCache[objId] = false
        return nil
    end
    local sp = safeCall(DBq.QueryObjectSingle, objId, "spawns")
    if type(sp) ~= "table" then return nil end
    local bestZone, bestList, bestN = nil, nil, 0
    for z, list in pairs(sp) do
        local zid = tonumber(z)
        if zid and type(list) == "table" and #list > bestN then
            bestZone, bestList, bestN = zid, list, #list
        end
    end
    if not bestZone then SpawnCache[objId] = false return nil end
    local ui = safeCall(Z.GetUiMapIdByAreaId, Z, bestZone)
    if type(ui) ~= "number" then SpawnCache[objId] = false return nil end
    local zname = safeCall(C_Map and C_Map.GetAreaInfo, bestZone)
    local pts = {}
    for i = 1, #bestList do
        local p = bestList[i]
        if type(p) == "table" and type(p[1]) == "number" and type(p[2]) == "number" then
            pts[#pts + 1] = { p[1], p[2] }
        end
    end
    local rec = { uiMapID = ui, zoneID = bestZone, zoneName = zname or tostring(bestZone), points = pts }
    SpawnCache[objId] = rec
    return rec
end

local ArtCache = {}
local function ZoneArt(uiMapID)
    if not uiMapID then return nil end
    if ArtCache[uiMapID] ~= nil then return ArtCache[uiMapID] or nil end
    local layers = safeCall(C_Map and C_Map.GetMapArtLayers, uiMapID)
    local layer = type(layers) == "table" and layers[1] or nil
    local texs = safeCall(C_Map and C_Map.GetMapArtLayerTextures, uiMapID, 1)
    if not (type(layer) == "table" and type(texs) == "table" and #texs > 0) then
        ArtCache[uiMapID] = false
        return nil
    end
    local rec = {
        texs = texs,
        w = tonumber(layer.layerWidth) or 0,
        h = tonumber(layer.layerHeight) or 0,
        tw = tonumber(layer.tileWidth) or 256,
        th = tonumber(layer.tileHeight) or 256,
    }
    if rec.w <= 0 or rec.h <= 0 then ArtCache[uiMapID] = false return nil end
    ArtCache[uiMapID] = rec
    return rec
end

local function DB()
    local db = ns.ClassDB and ns.ClassDB()
    return db and db.tier or nil
end

local function FlatList()
    local out = {}
    for gi = 1, #G.groups do
        local g = G.groups[gi]
        for ii = 1, #g.items do
            out[#out + 1] = { gi = gi, ii = ii, g = g, it = g.items[ii] }
        end
    end
    return out
end

local function CurItem(db)
    local gi = db.enchantGi or 1
    local ii = db.enchantIi or 1
    if gi < 1 or gi > #G.groups then gi = 1 end
    local g = G.groups[gi]
    if ii < 1 or ii > #g.items then ii = 1 end
    return gi, ii, g.items[ii], g
end

local function NeedItemInfo(id)
    if not id then return end
    if safeCall(DG.RequestItem, id) then return end
    local n = GetInfo(id)
    if not n and C_Item and C_Item.RequestLoadItemDataByID then
        safeCall(C_Item.RequestLoadItemDataByID, id)
    end
end

local function ItemTip(owner, id)
    if not (GameTooltip and id) then return end
    local T = ns.Tip
    if not T or not T.ShowItem then return end
    T.ShowItem(owner, id, {
        fillMode = "pcallOnly",
        fallback = function(tt, itemId)
            local _, link = GetInfo(itemId)
            if link and tt.SetHyperlink then pcall(tt.SetHyperlink, tt, link) end
        end,
    })
end

local function Chip(parent)
    if hui and hui.MakeSolidChip then return hui.MakeSolidChip(parent) end
    return nil
end

local function PaintChip(f, text, ink, fs)
    if not (f and hui and hui.PaintSolidChip) then return end
    hui.PaintSolidChip(f, text, ink, nil, fs or 14)
end

local function CardState(c, on, hover)
    if ns.ForeverSkin then ns.ForeverSkin.Select(c, on) end
    if hui and hui.HuiCardState then
        hui.HuiCardState(c, (on or hover) and "hover" or "norm")
    end
end

local SpawnAllCache = {}
local function CollectSpawns(ids)
    local key = table.concat(ids, ",")
    if SpawnAllCache[key] ~= nil then return SpawnAllCache[key] or nil end
    local DBq, Z = DBLibs()
    if not (DBq and type(DBq.QueryObjectSingle) == "function" and Z and type(Z.GetUiMapIdByAreaId) == "function") then
        SpawnAllCache[key] = false
        return nil
    end
    local byZone = {}
    local gotAny = false
    for oi = 1, #ids do
        local sp = safeCall(DBq.QueryObjectSingle, ids[oi], "spawns")
        if type(sp) == "table" then
            gotAny = true
            for z, pts in pairs(sp) do
                local zid = tonumber(z)
                if zid and type(pts) == "table" then
                    local bucket = byZone[zid]
                    if not bucket then bucket = {} byZone[zid] = bucket end
                    for i = 1, #pts do
                        local p = pts[i]
                        if type(p) == "table" and type(p[1]) == "number" and type(p[2]) == "number" then
                            local dup = false
                            for j = 1, #bucket do
                                local dx = bucket[j][1] - p[1]
                                local dy = bucket[j][2] - p[2]
                                if dx * dx + dy * dy < 1.0 then dup = true break end
                            end
                            if not dup then bucket[#bucket + 1] = { p[1], p[2] } end
                        end
                    end
                end
            end
        end
    end
    local list = {}
    for zid, pts in pairs(byZone) do
        if #pts > 0 then
            local ui = safeCall(Z.GetUiMapIdByAreaId, Z, zid)
            if type(ui) == "number" then
                local zn = safeCall(C_Map and C_Map.GetAreaInfo, zid)
                list[#list + 1] = { uiMapID = ui, zoneName = zn, points = pts }
            end
        end
    end
    local maxn = 0
    for i = 1, #list do if #list[i].points > maxn then maxn = #list[i].points end end
    local thr = (#list > 1) and math.max(6, math.floor(maxn * 0.15)) or 0
    local kept = {}
    for i = 1, #list do if #list[i].points >= thr then kept[#kept + 1] = list[i] end end
    table.sort(kept, function(a, b) return #a.points > #b.points end)
    if not gotAny then
        return kept
    end
    SpawnAllCache[key] = kept
    return kept
end

local function ResolveSpawnAll(objId)
    if type(objId) ~= "number" then return nil end
    return CollectSpawns({ objId })
end

local NpcSpawnCache = {}
local function CollectNpcSpawns(npcId, uiOverride)
    if type(npcId) ~= "number" then return nil end
    local key = "n" .. npcId .. ":" .. tostring(uiOverride)
    if NpcSpawnCache[key] ~= nil then return NpcSpawnCache[key] or nil end
    local DBq, Z = DBLibs()
    if not (DBq and type(DBq.QueryNPCSingle) == "function") then NpcSpawnCache[key] = false return nil end
    local sp = safeCall(DBq.QueryNPCSingle, npcId, "spawns")
    if type(sp) ~= "table" then return nil end
    local byZone = {}
    for z, pts in pairs(sp) do
        local zid = tonumber(z)
        if zid and type(pts) == "table" then
            local bucket = byZone[zid]
            if not bucket then bucket = {} byZone[zid] = bucket end
            for i = 1, #pts do
                local p = pts[i]
                if type(p) == "table" and type(p[1]) == "number" and type(p[2]) == "number" and p[1] >= 0 and p[2] >= 0 then
                    local dup = false
                    for j = 1, #bucket do
                        local dx = bucket[j][1] - p[1]
                        local dy = bucket[j][2] - p[2]
                        if dx * dx + dy * dy < 1.0 then dup = true break end
                    end
                    if not dup then bucket[#bucket + 1] = { p[1], p[2] } end
                end
            end
        end
    end
    local list = {}
    for zid, pts in pairs(byZone) do
        if #pts > 0 then
            local ui = uiOverride
            if not ui and Z and Z.GetUiMapIdByAreaId then ui = safeCall(Z.GetUiMapIdByAreaId, Z, zid) end
            if type(ui) == "number" then
                local zn = safeCall(C_Map and C_Map.GetAreaInfo, zid)
                list[#list + 1] = { uiMapID = ui, zoneName = zn, points = pts }
            end
        end
    end
    local maxn = 0
    for i = 1, #list do if #list[i].points > maxn then maxn = #list[i].points end end
    local thr = (#list > 1) and math.max(6, math.floor(maxn * 0.15)) or 0
    local kept = {}
    for i = 1, #list do if #list[i].points >= thr then kept[#kept + 1] = list[i] end end
    table.sort(kept, function(a, b) return #a.points > #b.points end)
    NpcSpawnCache[key] = kept
    return kept
end

local function QuestKillText(qid)
    if type(qid) ~= "number" then return nil end
    local ql = _G.QuestieLoader
    local mods = type(ql) == "table" and ql._modules or nil
    local DBq = type(mods) == "table" and mods.QuestieDB or nil
    if not (DBq and type(DBq.QueryQuestSingle) == "function" and type(DBq.QueryNPCSingle) == "function") then return nil end
    local ok, o = pcall(DBq.QueryQuestSingle, qid, "objectives")
    if not ok or type(o) ~= "table" then return nil end
    local names = {}
    for _, group in pairs(o) do
        if type(group) == "table" then
            for _, e in pairs(group) do
                if type(e) == "table" and type(e[1]) == "number" then
                    local ok2, nm = pcall(DBq.QueryNPCSingle, e[1], "name")
                    if ok2 and type(nm) == "string" and nm ~= "" then names[#names + 1] = nm end
                end
            end
        end
    end
    if #names == 0 then return nil end
    return table.concat(names, "、")
end

local function ManualSpawns(zoneID, pts)
    if type(zoneID) ~= "number" or type(pts) ~= "table" then return nil end
    local _, Z = DBLibs()
    local ui = Z and safeCall(Z.GetUiMapIdByAreaId, Z, zoneID)
    if type(ui) ~= "number" then return nil end
    local zn = safeCall(C_Map and C_Map.GetAreaInfo, zoneID)
    local dedup = {}
    for i = 1, #pts do
        local p = pts[i]
        if type(p) == "table" and type(p[1]) == "number" and type(p[2]) == "number" then
            local dup = false
            for j = 1, #dedup do
                local dx = dedup[j][1] - p[1]
                local dy = dedup[j][2] - p[2]
                if dx * dx + dy * dy < 1.0 then dup = true break end
            end
            if not dup then dedup[#dedup + 1] = { p[1], p[2] } end
        end
    end
    if #dedup == 0 then return nil end
    return { { uiMapID = ui, zoneName = zn, points = dedup } }
end

local function MatSpawns(entry)
    if type(entry) ~= "table" then return nil end
    if type(entry.spawnPoints) == "table" and entry.spawnPoints[1] then return ManualSpawns(entry.spawnZone, entry.spawnPoints) end
    if type(entry.npcId) == "number" then return CollectNpcSpawns(entry.npcId, entry.spawnUiMap) end
    if type(entry.objIds) == "table" and #entry.objIds > 0 then return CollectSpawns(entry.objIds) end
    if type(entry.objId) == "number" then return CollectSpawns({ entry.objId }) end
    return nil
end

local RefreshWorldPins
local UpdatePinBtn

local function ClearWorldPins()
    if E.worldPins then for i = 1, #E.worldPins do E.worldPins[i]:Hide() end end
end

local function wpTop(mapID)
    local id = mapID
    for _ = 1, 12 do
        local ok, mi = pcall(C_Map and C_Map.GetMapInfo, id)
        if not (ok and mi and mi.parentMapID and mi.parentMapID ~= 0) then break end
        id = mi.parentMapID
    end
    return id
end

local function wpIn(x, y, e)
    return x and y and x >= -e and x <= 1 + e and y >= -e and y <= 1 + e
end

local function WProject(uiMap, x, y, disp)
    if not (uiMap and disp) then return nil end
    if uiMap == disp then return x, y end
    if CreateVector2D and C_Map and C_Map.GetWorldPosFromMapPos and C_Map.GetMapPosFromWorldPos then
        local okc, cont, vp = pcall(C_Map.GetWorldPosFromMapPos, uiMap, CreateVector2D(x, y))
        if okc and cont and vp then
            local okm, _, p = pcall(C_Map.GetMapPosFromWorldPos, cont, vp, disp)
            if okm and p and wpIn(p.x, p.y, 0.03) then return p.x, p.y end
        end
    end
    if wpTop(uiMap) ~= wpTop(disp) then return nil end
    if C_Map and C_Map.GetMapRectOnMap then
        local ok, left, right, top, bottom = pcall(C_Map.GetMapRectOnMap, uiMap, disp)
        if ok and left and right ~= left then
            local rx, ry = left + x * (right - left), top + y * (bottom - top)
            if wpIn(rx, ry, 0.03) then return rx, ry end
        end
    end
    return nil
end

local deferWmPinRegen
local scheduleWmPins
do
    local regenFrame
    local pinDefer = false
    local schedPending = false
    local function flushWmPinRegen(self)
        self:UnregisterEvent("PLAYER_REGEN_ENABLED")
        if not pinDefer then return end
        pinDefer = false
        if RefreshWorldPins then RefreshWorldPins() end
    end
    deferWmPinRegen = function()
        pinDefer = true
        if not regenFrame then
            regenFrame = CreateFrame("Frame")
            regenFrame:SetScript("OnEvent", flushWmPinRegen)
        end
        regenFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    end
    scheduleWmPins = function()
        if schedPending then return end
        schedPending = true
        local function run()
            schedPending = false
            if RefreshWorldPins then RefreshWorldPins() end
        end
        if C_Timer and C_Timer.After then C_Timer.After(0, run) else run() end
    end
end

RefreshWorldPins = function()
    if type(InCombatLockdown) == "function" and InCombatLockdown() then
        deferWmPinRegen()
        return
    end
    if not E.worldPins then E.worldPins = {} end
    if not E.shown then ClearWorldPins() return end
    if not (E.pinOn and WorldMapFrame and WorldMapFrame.IsShown and WorldMapFrame:IsShown()) then ClearWorldPins() return end
    local okc, canvas = pcall(WorldMapFrame.GetCanvas, WorldMapFrame)
    local okid, disp = pcall(WorldMapFrame.GetMapID, WorldMapFrame)
    if not (okc and canvas and okid and disp) then ClearWorldPins() return end
    local db = DB()
    if not db then ClearWorldPins() return end
    local _, _, item = CurItem(db)
    if not item then ClearWorldPins() return end
    local mats = item.mats or {}
    local sel = db.enchantMat or 1
    local smid = mats[sel] and mats[sel][1]
    local mrec = smid and G.mats and G.mats[smid] or nil
    if not mrec then ClearWorldPins() return end
    local all = MatSpawns(mrec)
    if not all then ClearWorldPins() return end
    if not E.wmHost or E.wmHost:GetParent() ~= canvas then
        E.wmHost = CreateFrame("Frame", nil, canvas)
        E.wmHost:SetAllPoints(canvas)
        E.wmHost:EnableMouse(false)
        E.wmHost:SetFrameLevel((canvas:GetFrameLevel() or 1) + 5000)
    end
    local w = (canvas.GetWidth and canvas:GetWidth()) or 700
    local h = (canvas.GetHeight and canvas:GetHeight()) or 500
    ClearWorldPins()
    local n = 0
    for zi = 1, #all do
        local z = all[zi]
        for pi = 1, #z.points do
            local p = z.points[pi]
            local px, py = WProject(z.uiMapID, p[1] / 100, p[2] / 100, disp)
            if px then
                n = n + 1
                local pin = E.worldPins[n]
                if not pin then
                    pin = E.wmHost:CreateTexture(nil, "OVERLAY")
                    pin:SetDrawLayer("OVERLAY", 7)
                    if pin.SetAtlas then pcall(pin.SetAtlas, pin, "Waypoint-MapPin-Tracked") end
                    if not pin:GetTexture() then
                        pin:SetTexture(PIN_TEX)
                        pin:SetVertexColor(_G.DF_NS.VisualComp.RGB(1, 0.4, 0.3))
                    end
                    pin:SetSize(16, 16)
                    E.worldPins[n] = pin
                end
                pin:ClearAllPoints()
                pin:SetPoint("CENTER", E.wmHost, "TOPLEFT", px * w, -py * h)
                pin:Show()
            end
        end
    end
end

UpdatePinBtn = function()
    if E.pinBtn then E.pinBtn:SetText(E.pinOn and L["世界地图图钉：开"] or L["世界地图图钉：关"]) end
end

local function BuildMap(parent)
    local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    f:SetHeight(MAP_MAX_H)
    if hui and hui.HuiCardFX then
        pcall(hui.HuiCardFX, f, nil, 2)
        if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(f) end
    elseif hui and hui.SkinPopup then
        pcall(hui.SkinPopup, f, 6, nil, hui.layer.L2)
    end
    local lbl = MakeFS(f, 14, C_TEXT, "LEFT")
    lbl:SetPoint("TOPLEFT", f, "TOPLEFT", 8, -6)
    local cnt = MakeFS(f, 14, C_GREY, "LEFT")
    cnt:SetPoint("LEFT", lbl, "RIGHT", 6, 0)
    local canvas = CreateFrame("Frame", nil, f)
    canvas:SetPoint("TOPLEFT", f, "TOPLEFT", 6, -24)
    canvas:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -6, 6)
    local stage = CreateFrame("Frame", nil, canvas)
    stage:SetAllPoints(canvas)
    stage:SetClipsChildren(true)
    local tiles = {}
    for i = 1, 80 do
        local t = stage:CreateTexture(nil, "ARTWORK")
        t:Hide()
        tiles[i] = t
    end
    local detTiles = {}
    for i = 1, 60 do
        local t = stage:CreateTexture(nil, "OVERLAY")
        t:SetDrawLayer("OVERLAY", 0)
        t:Hide()
        detTiles[i] = t
    end
    return { frame = f, canvas = canvas, stage = stage, tiles = tiles, detTiles = detTiles, spots = {}, zoneBtns = {}, lbl = lbl, cnt = cnt }
end

local function SpotBtn(rec, k)
    local bt = rec.spots[k]
    if not bt then
        bt = CreateFrame("Button", nil, rec.stage)
        bt:SetSize(15, 15)
        bt:SetFrameLevel((rec.stage:GetFrameLevel() or 1) + 2)
        local tex = bt:CreateTexture(nil, "OVERLAY")
        tex:SetAllPoints(bt)
        if tex.SetAtlas then pcall(tex.SetAtlas, tex, "Waypoint-MapPin-Tracked") end
        if not tex:GetTexture() then
            tex:SetTexture(PIN_TEX)
            tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0.2))
        end
        bt.tex = tex
        bt:SetScript("OnClick", function(self)
            local sp = self.__sp
            if sp then safeCall(DG.MarkNPC, 0, { sp.ui, sp.x, sp.y, "" }) end
        end)
        bt:SetScript("OnEnter", function(self)
            local sp = self.__sp
            if not sp then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:ClearLines()
            _G.DF_NS.VisualComp.AddLine(GameTooltip, sp.zone or "", 1, 0.82, 0, true)
            _G.DF_NS.VisualComp.AddLine(GameTooltip, format("%.1f, %.1f", sp.x, sp.y), 0.72, 0.76, 0.85, true)
            GameTooltip:Show()
        end)
        bt:SetScript("OnLeave", function() GameTooltip:Hide() end)
        rec.spots[k] = bt
    end
    return bt
end

local function PaintMap(rec, spawnMap, zones, selZone, availW, availH)
    if not rec then return false end
    if not spawnMap or not spawnMap.uiMapID then rec.frame:Hide() return false end
    local art = ZoneArt(spawnMap.uiMapID)
    if not art then rec.frame:Hide() return false end
    local mapID = spawnMap.uiMapID
    if availW < 120 then availW = 320 end
    if availH < 120 then availH = 260 end
    local hasZones = type(zones) == "table" and #zones > 0
    local topPad, botPad = 6, 6
    local mapAvailH = availH - topPad - botPad
    if mapAvailH < 120 then mapAvailH = 120 end
    local S = math.min(availW / art.w, mapAvailH / art.h)
    local dispW = math.floor(art.w * S + 0.5)
    local dispH = math.floor(art.h * S + 0.5)
    rec.frame:SetHeight(topPad + dispH + botPad)
    rec.canvas:ClearAllPoints()
    rec.canvas:SetPoint("TOPLEFT", rec.frame, "TOPLEFT", 6 + math.floor((availW - dispW) / 2), -topPad)
    rec.canvas:SetSize(dispW, dispH)
    local stage = rec.stage
    stage:ClearAllPoints()
    stage:SetPoint("TOPLEFT", rec.canvas, "TOPLEFT", 0, 0)
    stage:SetSize(dispW, dispH)
    local cols = math.ceil(art.w / art.tw)
    local idx = 0
    for r = 0, math.ceil(art.h / art.th) - 1 do
        for c = 0, cols - 1 do
            idx = idx + 1
            local t = rec.tiles[idx]
            if t and art.texs[idx] then
                t:SetTexture(art.texs[idx])
                t:SetSize(art.tw * S, art.th * S)
                t:ClearAllPoints()
                t:SetPoint("TOPLEFT", stage, "TOPLEFT", c * art.tw * S, -(r * art.th * S))
                t:Show()
            elseif t then
                t:Hide()
            end
        end
    end
    for i = idx + 1, #rec.tiles do rec.tiles[i]:Hide() end
    local det = ns.MapDetail and ns.MapDetail[mapID]
    local dn = 0
    if type(det) == "table" then
        for i = 1, #det, 9 do
            local tex = det[i]
            if tex then
                local dt = rec.detTiles[dn + 1]
                if not dt then
                    dt = stage:CreateTexture(nil, "OVERLAY")
                    dt:SetDrawLayer("OVERLAY", 0)
                    rec.detTiles[dn + 1] = dt
                end
                dn = dn + 1
                local dx, dy, sw, sh = det[i + 1], det[i + 2], det[i + 3], det[i + 4]
                local u0, v0, u1, v1 = det[i + 5], det[i + 6], det[i + 7], det[i + 8]
                dt:ClearAllPoints()
                dt:SetPoint("TOPLEFT", stage, "TOPLEFT", dx * S, dy * S)
                dt:SetSize(sw * S, sh * S)
                dt:SetTexture(tex)
                if u0 then dt:SetTexCoord(u0, u1, v0, v1) else dt:SetTexCoord(0, 1, 0, 1) end
                dt:Show()
            end
        end
    end
    for i = dn + 1, #rec.detTiles do rec.detTiles[i]:Hide() end
    local n = 0
    for i = 1, #spawnMap.points do
        local p = spawnMap.points[i]
        n = n + 1
        local bt = SpotBtn(rec, n)
        if bt then
            bt.__sp = { ui = mapID, x = p[1], y = p[2], zone = spawnMap.zoneName }
            bt:ClearAllPoints()
            bt:SetPoint("CENTER", stage, "TOPLEFT", dispW * (p[1] / 100), -dispH * (p[2] / 100))
            bt:Show()
        end
    end
    for i = n + 1, #rec.spots do rec.spots[i]:Hide() end
    local zshown = 0
    if hasZones then
        local zy = 22
        local zx = 0
        for zi = 1, #zones do
            local b = rec.zoneBtns[zi]
            if not b then
                b = NewButton(rec.frame, "", 100, 22, 14)
                if b.SetPushedTextOffset then b:SetPushedTextOffset(0, 0) end
                b:SetScript("OnClick", function(self)
                    local idx = self.__zi
                    if not idx then return end
                    local db = DB()
                    if db then db.enchantZone = idx end
                    E.Render()
                    if ns.PlaySound then pcall(ns.PlaySound, 1) end
                end)
                rec.zoneBtns[zi] = b
            end
            local z = zones[zi]
            b.__zi = zi
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", rec.frame, "TOPLEFT", 6 + zx, zy)
            b:SetText(z.zoneName or ("区域 " .. zi))
            local fs = b.GetFontString and b:GetFontString() or nil
            if fs then
                if zi == selZone then fs:SetTextColor(_G.DF_NS.VisualComp.RGB(C_GOLD[1], C_GOLD[2], C_GOLD[3])) else fs:SetTextColor(_G.DF_NS.VisualComp.RGB(C_GREY[1], C_GREY[2], C_GREY[3])) end
            end
            b:Show()
            zx = zx + 104
            zshown = zshown + 1
        end
    end
    for zi = zshown + 1, #rec.zoneBtns do rec.zoneBtns[zi]:Hide() end
    rec.lbl:SetText("")
    rec.lbl:Hide()
    rec.cnt:SetText("")
    rec.cnt:Hide()
    rec.frame:Show()
    return true
end

local function BuildLeftScroll()
    if E.ls then return end
    local ls = CreateFrame("ScrollFrame", nil, E.host)
    ls:SetPoint("TOPLEFT", E.host, "TOPLEFT", 0, -(BODY - HDR_Y))
    ls:SetPoint("BOTTOMLEFT", E.host, "BOTTOMLEFT", 0, 0)
    ls:SetWidth(LEFT_W)
    ls:SetFrameLevel((E.host:GetFrameLevel() or 1) + 1)
    ls:EnableMouseWheel(true)
    local lc = CreateFrame("Frame", nil, ls)
    lc:SetSize(LEFT_W, 10)
    if ls.SetScrollChild then ls:SetScrollChild(lc) end
    E.ls, E.lc = ls, lc

    local track = CreateFrame("Frame", nil, E.host)
    if hui and hui.BuildCapsule then hui.BuildCapsule(track, 3, hui.layer.L2) end
    track:SetWidth(7)
    track:SetPoint("TOPRIGHT", E.host, "TOPLEFT", LEFT_W + GAP - 1, -(BODY - HDR_Y))
    track:SetPoint("BOTTOMRIGHT", E.host, "BOTTOMLEFT", LEFT_W + GAP - 1, 0)
    local thumb = CreateFrame("Button", nil, track)
    thumb:SetWidth(5)
    thumb:EnableMouse(true)
    if hui and hui.BuildCapsule then
        hui.BuildCapsule(thumb, 2, hui.layer.L4)
        thumb.__hov = hui.BuildCapsule(thumb, 2, hui.layer.L5)
        for _, t in ipairs(thumb.__hov) do t:Hide() end
        thumb:SetScript("OnEnter", function(self) for _, t in ipairs(self.__hov) do t:Show() end end)
        thumb:SetScript("OnLeave", function(self) for _, t in ipairs(self.__hov) do t:Hide() end end)
    end
    thumb:SetPoint("TOP", track, "TOP", 0, -1)
    if ns.ForeverSkin then ns.ForeverSkin.Scroll(track, thumb) end
    thumb:Hide()
    track:Hide()
    E.trackL, E.thumbL = track, thumb

    local function maxScroll()
        local mh = (lc.GetHeight and lc:GetHeight()) or 0
        local vh = (ls.GetHeight and ls:GetHeight()) or 0
        return math.max(0, mh - vh)
    end
    local function syncRange()
        if ls.UpdateScrollChildRect then pcall(ls.UpdateScrollChildRect, ls) end
    end
    local function updateBar()
        local vh = (ls.GetHeight and ls:GetHeight()) or 0
        local mh = (lc.GetHeight and lc:GetHeight()) or 0
        if mh <= vh + 2 then track:Hide() thumb:Hide() return end
        track:Show()
        track:SetFrameLevel((TT.contentCard and TT.contentCard:GetFrameLevel() or 0) + 10)
        local th2 = (track:GetHeight() or 0) - 2
        local maxS = mh - vh
        local frac = math.min(1, math.max(0, (E.lv or 0) / maxS))
        local th = math.max(24, th2 * vh / mh)
        thumb:SetHeight(th)
        thumb:ClearAllPoints()
        thumb:SetPoint("TOP", track, "TOP", 0, -1 - frac * (th2 - th))
        thumb:Show()
    end
    local function setV(v)
        local ms = maxScroll()
        if v < 0 then v = 0 elseif v > ms then v = ms end
        syncRange()
        ls:SetVerticalScroll(v)
        local cur = ls:GetVerticalScroll()
        if type(cur) ~= "number" then cur = v end
        if v > 0 and cur < 1 and ms > 0 then
            pcall(ls.SetScrollChild, ls, lc)
            syncRange()
            ls:SetVerticalScroll(v)
            cur = ls:GetVerticalScroll()
            if type(cur) ~= "number" then cur = v end
        end
        if v > 0 and cur < 1 then
            lc:ClearAllPoints()
            lc:SetPoint("TOPLEFT", ls, "TOPLEFT", 0, v)
            cur = v
        end
        E.lv = cur
        updateBar()
    end
    E.UpdateBarL = updateBar
    E.SetLeftV = setV
    E.LeftWheel = function(delta) setV((E.lv or 0) - delta * 48) end
    ls:SetScript("OnMouseWheel", function(_, delta) E.LeftWheel(delta) end)
end

local function Build()
    if E.built then return end
    local page = TT.page
    if not page then return end
    local host = CreateFrame("Frame", nil, page)
    host:SetPoint("TOPLEFT", page, "TOPLEFT", TT.RIGHT_X, -HDR_Y)
    host:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -(TT.EDGE + TT.INSET), TT.EDGE + TT.INSET)
    host:SetFrameLevel((TT.contentCard and TT.contentCard:GetFrameLevel() or 1) + 8)
    host:Hide()
    E.host = host

    local title = MakeFS(host, 16, C_WHITE, "LEFT")
    title:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
    title:SetText(L["头腿附魔"])
    local sub = MakeFS(host, 14, C_GREY, "LEFT")
    sub:SetPoint("LEFT", title, "RIGHT", 12, 0)
    sub:SetText(L["圣典与秘药 · 头部 / 腿部永久附魔 · 8 本圣典"])
    E.sub = sub

    BuildLeftScroll()

    local right = CreateFrame("Frame", nil, host, "BackdropTemplate")
    right:SetPoint("TOPLEFT", host, "TOPLEFT", LEFT_W + GAP, -(BODY - HDR_Y))
    right:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", 0, 0)
    if hui and hui.HuiCardFX then
        pcall(hui.HuiCardFX, right, nil, 1)
        if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(right) end
    elseif hui and hui.SkinPopup then
        pcall(hui.SkinPopup, right, 6, nil, hui.layer.L1)
    end
    E.right = right

    E.cards = {}
    E.hdrs = {}
    for i = 1, #G.groups do
        local h = MakeFS(E.lc, 14, C_GREY, "LEFT")
        h:Hide()
        E.hdrs[i] = h
    end
    for i = 1, 8 do
        local c = CreateFrame("Button", nil, E.lc)
        c:SetSize(LEFT_W, CARD_H)
        c:EnableMouse(true)
        c:EnableMouseWheel(true)
        if hui and hui.HuiCardFX then hui.HuiCardFX(c, 6, 2) end
        if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(c) end
        c.no = MakeFS(c, 14, C_GOLD, "LEFT")
        c.no:SetPoint("TOPLEFT", c, "TOPLEFT", 12, -10)
        c.nm = MakeFS(c, 14, C_WHITE, "LEFT")
        c.nm:SetPoint("LEFT", c.no, "RIGHT", 6, 0)
        c.nm:SetWidth(120)
        c.nm:SetWordWrap(false)
        c.zone = MakeFS(c, 14, C_DIM, "LEFT")
        c.zone:SetPoint("TOPLEFT", c, "TOPLEFT", 32, -28)
        c.zone:SetWidth(150)
        c.zone:SetWordWrap(false)
        c.own = Chip(c)
        if c.own then c.own:SetFrameLevel((c:GetFrameLevel() or 1) + 4) end
        c.__idx = nil
        c:SetScript("OnMouseWheel", function(_, delta) E.LeftWheel(delta) end)
        c:SetScript("OnClick", function(self)
            local idx = self.__idx
            if not idx then return end
            local db = DB()
            db.enchantGi = idx.gi
            db.enchantIi = idx.ii
            db.enchantMat = nil
            db.enchantZone = 1
            E.Render()
            if ns.PlaySound then pcall(ns.PlaySound, 1) end
        end)
        c:SetScript("OnEnter", function(self) if not self.__on then CardState(self, false, true) end ItemTip(self, self.__mid) end)
        c:SetScript("OnLeave", function(self) CardState(self, self.__on, false) if GameTooltip then GameTooltip:Hide() end end)
        c:Hide()
        E.cards[i] = c
    end

    local rx = PAD
    E.rIcon = right:CreateTexture(nil, "ARTWORK")
    E.rIcon:SetSize(40, 40)
    E.rIcon:SetPoint("TOPLEFT", right, "TOPLEFT", rx, -PAD)
    if hui and hui.RoundIcon then hui.RoundIcon(E.rIcon) end
    E.rName = MakeFS(right, 18, C_GOLD, "LEFT")
    E.rName:SetPoint("TOPLEFT", right, "TOPLEFT", rx + 52, -PAD)
    E.rEff = MakeFS(right, 14, C_TEXT, "LEFT")
    E.rEff:SetPoint("TOPLEFT", right, "TOPLEFT", rx + 52, -PAD - 26)
    E.librHead = MakeFS(right, 14, C_GOLD, "LEFT")
    E.librHead:SetText(L["开启任务所需"])
    E.rTitleBtn = CreateFrame("Button", nil, right)
    E.rTitleBtn:EnableMouse(true)
    E.rTitleBtn:RegisterForClicks("LeftButtonUp")
    E.rTitleBtn:SetFrameLevel((right:GetFrameLevel() or 1) + 2)
    E.rTitleBtn:SetScript("OnEnter", function(self) ItemTip(self, self.__mid) end)
    E.rTitleBtn:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

    E.librCard = CreateFrame("Button", nil, right)
    E.librCard:SetHeight(46)
    E.librCard:EnableMouse(true)
    if hui and hui.HuiCardFX then hui.HuiCardFX(E.librCard, 6, 2) end
    if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(E.librCard) end
    E.librIcon = E.librCard:CreateTexture(nil, "ARTWORK")
    E.librIcon:SetSize(26, 26)
    E.librIcon:SetPoint("TOPLEFT", E.librCard, "TOPLEFT", 8, -10)
    if hui and hui.RoundIcon then hui.RoundIcon(E.librIcon) end
    E.librName = MakeFS(E.librCard, 14, C_TEXT, "LEFT")
    E.librName:SetPoint("TOPLEFT", E.librCard, "TOPLEFT", 42, -8)
    E.librLvl = MakeFS(E.librCard, 14, C_GREY, "LEFT")
    E.librLvl:SetPoint("TOPLEFT", E.librCard, "TOPLEFT", 42, -28)
    E.librPrice = MakeFS(E.librCard, 14, C_GOLD, "RIGHT")
    E.librPrice:SetPoint("TOPRIGHT", E.librCard, "TOPRIGHT", -8, -8)
    E.librPrice:Hide()
    E.librCard:SetScript("OnEnter", function(self) CardState(self, false, true) ItemTip(self, self.__mid) end)
    E.librCard:SetScript("OnLeave", function(self) CardState(self, false, false) if GameTooltip then GameTooltip:Hide() end end)

    E.npcBtn = NewButton(right, L["兑换NPC"], 108, 24, 14)
    if E.npcBtn.SetPushedTextOffset then E.npcBtn:SetPushedTextOffset(0, 0) end
    if Host.AddBtnIcon then pcall(Host.AddBtnIcon, E.npcBtn, "EntryPin", 14, 6) end
    E.npcBtn:SetScript("OnEnter", function(self)
        if GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:ClearLines()
            _G.DF_NS.VisualComp.AddLine(GameTooltip, self.__tip or L["兑换NPC"], 1, 0.82, 0, true)
            GameTooltip:Show()
        end
    end)
    E.npcBtn:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

    E.matHead = MakeFS(right, 14, C_GOLD, "LEFT")
    E.matHead:SetPoint("TOPLEFT", right, "TOPLEFT", rx, -PAD - 124)
    E.matHead:SetText(L["所需材料"])

    E.mcards = {}
    for i = 1, 5 do
        local c = CreateFrame("Button", nil, right)
        c:SetHeight(74)
        c:EnableMouse(true)
        if hui and hui.HuiCardFX then hui.HuiCardFX(c, 6, 2) end
        if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(c) end
        local ic = c:CreateTexture(nil, "ARTWORK")
        ic:SetSize(24, 24)
        ic:SetPoint("TOPLEFT", c, "TOPLEFT", 8, -8)
        if hui and hui.RoundIcon then hui.RoundIcon(ic) end
        local nm = MakeFS(c, 14, C_TEXT, "LEFT")
        nm:SetPoint("TOPLEFT", c, "TOPLEFT", 40, -8)
        nm:SetWordWrap(false)
        local need = MakeFS(c, 14, C_GOLD, "LEFT")
        need:SetPoint("TOPLEFT", c, "TOPLEFT", 40, -30)
        local own = MakeFS(c, 14, C_GREY, "RIGHT")
        own:SetPoint("TOPRIGHT", c, "TOPRIGHT", -8, -30)
        local price = MakeFS(c, 14, C_GOLD, "LEFT")
        price:SetPoint("TOPLEFT", c, "TOPLEFT", 8, -52)
        local flag = Chip(c)
        if flag then flag:SetFrameLevel((c:GetFrameLevel() or 1) + 4) end
        c.__idx = nil
        c:SetScript("OnClick", function(self)
            if not self.__idx then return end
            DB().enchantMat = self.__idx
            E.Render()
            if ns.PlaySound then pcall(ns.PlaySound, 1) end
        end)
        c:SetScript("OnEnter", function(self) if not self.__on then CardState(self, false, true) end ItemTip(self, self.__mid) end)
        c:SetScript("OnLeave", function(self) CardState(self, self.__on, false) if GameTooltip then GameTooltip:Hide() end end)
        c:Hide()
        E.mcards[i] = { frame = c, icon = ic, name = nm, need = need, own = own, price = price, flag = flag }
    end

    E.acqHead = MakeFS(right, 14, C_GOLD, "LEFT")
    E.acqSrc = MakeFS(right, 14, C_TEXT, "LEFT")
    E.acqSrc:SetWordWrap(true)
    E.acqPrice = MakeFS(right, 14, C_GOLD, "LEFT")
    E.map = BuildMap(right)
    E.pinOn = false
    E.pinBtn = NewButton(right, L["世界地图图钉：关"], 168, 24, 14)
    if E.pinBtn.SetPushedTextOffset then E.pinBtn:SetPushedTextOffset(0, 0) end
    if Host.AddBtnIcon then pcall(Host.AddBtnIcon, E.pinBtn, "EntryPin", 14, 6) end
    E.pinBtn:SetScript("OnClick", function()
        E.pinOn = not E.pinOn
        UpdatePinBtn()
        RefreshWorldPins()
        if ns.PlaySound then pcall(ns.PlaySound, 1) end
    end)

    E.dunBtn = NewButton(right, L["查看副本地图"], 150, 24, 14)
    if E.dunBtn.SetPushedTextOffset then E.dunBtn:SetPushedTextOffset(0, 0) end
    if Host.AddBtnIcon then pcall(Host.AddBtnIcon, E.dunBtn, "EntryPin", 14, 6) end
    E.dunBtn:Hide()
    E.dunBossBtns = {}
    for i = 1, 5 do
        local bt = NewButton(right, "", 130, 22, 14)
        if bt.SetPushedTextOffset then bt:SetPushedTextOffset(0, 0) end
        bt:Hide()
        E.dunBossBtns[i] = bt
    end
    E.dunSel = E.dunSel or {}

    E.qCard = CreateFrame("Frame", nil, right, "BackdropTemplate")
    if hui and hui.HuiCardFX then
        pcall(hui.HuiCardFX, E.qCard, nil, 2)
        if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(E.qCard) end
    elseif hui and hui.SkinPopup then
        pcall(hui.SkinPopup, E.qCard, 6, nil, hui.layer.L2)
    end
    E.qTitle = MakeFS(E.qCard, 16, C_GOLD, "LEFT")
    E.qMeta = MakeFS(E.qCard, 14, C_GREY, "LEFT")
    E.qTags = {}
    for i = 1, 3 do
        local g = Chip(E.qCard)
        if g then g:SetFrameLevel((E.qCard:GetFrameLevel() or 1) + 2) end
        E.qTags[i] = g
    end
    E.qStartLab = MakeFS(E.qCard, 14, C_GREY, "LEFT")
    E.qStartVal = MakeFS(E.qCard, 14, C_TEXT, "LEFT")
    E.qStartVal:SetWordWrap(false)
    E.qStartBtn = NewButton(E.qCard, L["定位"], 68, 22, 14)
    if E.qStartBtn.SetPushedTextOffset then E.qStartBtn:SetPushedTextOffset(0, 0) end
    if Host.AddBtnIcon then pcall(Host.AddBtnIcon, E.qStartBtn, "EntryPin", 13, 5) end
    E.qEndLab = MakeFS(E.qCard, 14, C_GREY, "LEFT")
    E.qEndVal = MakeFS(E.qCard, 14, C_TEXT, "LEFT")
    E.qEndVal:SetWordWrap(false)
    E.qEndBtn = NewButton(E.qCard, L["定位"], 68, 22, 14)
    if E.qEndBtn.SetPushedTextOffset then E.qEndBtn:SetPushedTextOffset(0, 0) end
    if Host.AddBtnIcon then pcall(Host.AddBtnIcon, E.qEndBtn, "EntryPin", 13, 5) end
    E.qObjHead = MakeFS(E.qCard, 14, C_GOLD, "LEFT")
    E.qObjHead:SetText(L["任务目标"])
    E.qObjCards = {}
    for i = 1, 3 do
        local c = CreateFrame("Button", nil, E.qCard)
        c:EnableMouse(true)
        c:SetHeight(36)
        if hui and hui.HuiCardFX then hui.HuiCardFX(c, 6, 2) end
        if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(c) end
        local ic = c:CreateTexture(nil, "ARTWORK")
        ic:SetSize(24, 24)
        ic:SetPoint("TOPLEFT", c, "TOPLEFT", 7, -6)
        if hui and hui.RoundIcon then hui.RoundIcon(ic) end
        local nm = MakeFS(c, 14, C_TEXT, "LEFT")
        nm:SetPoint("TOPLEFT", c, "TOPLEFT", 38, -9)
        nm:SetWordWrap(false)
        local cnt = MakeFS(c, 14, C_GOLD, "RIGHT")
        cnt:SetPoint("TOPRIGHT", c, "TOPRIGHT", -8, -9)
        c.__item = nil
        c.__mobs = nil
        c:SetScript("OnEnter", function(self)
            if hui and hui.HuiCardState then pcall(hui.HuiCardState, self, "hover") end
            if not GameTooltip then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:ClearLines()
            if self.__item then
                local ok = pcall(GameTooltip.SetItemByID, GameTooltip, self.__item)
                if not ok then _G.DF_NS.VisualComp.AddLine(GameTooltip, self.__title or "", 1, 0.82, 0, true) end
            else
                _G.DF_NS.VisualComp.AddLine(GameTooltip, self.__title or "", 1, 0.82, 0, true)
            end
            if self.__mobs then _G.DF_NS.VisualComp.AddLine(GameTooltip, L["掉落："] .. self.__mobs, 0.72, 0.76, 0.85, true) end
            GameTooltip:Show()
        end)
        c:SetScript("OnLeave", function(self)
            if hui and hui.HuiCardState then pcall(hui.HuiCardState, self, "norm") end
            if GameTooltip then GameTooltip:Hide() end
        end)
        c:Hide()
        E.qObjCards[i] = { frame = c, icon = ic, name = nm, cnt = cnt }
    end
    E.qRewHead = MakeFS(E.qCard, 14, C_GOLD, "LEFT")
    E.qRewHead:SetText(L["奖励"])
    E.qRewCards = {}
    for i = 1, 3 do
        local c = CreateFrame("Button", nil, E.qCard)
        c:EnableMouse(true)
        c:SetHeight(36)
        if hui and hui.HuiCardFX then hui.HuiCardFX(c, 6, 2) end
        if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(c) end
        local ic = c:CreateTexture(nil, "ARTWORK")
        ic:SetSize(24, 24)
        ic:SetPoint("TOPLEFT", c, "TOPLEFT", 7, -6)
        if hui and hui.RoundIcon then hui.RoundIcon(ic) end
        local nm = MakeFS(c, 14, C_TEXT, "LEFT")
        nm:SetPoint("TOPLEFT", c, "TOPLEFT", 38, -9)
        nm:SetWordWrap(false)
        local cnt = MakeFS(c, 14, C_GOLD, "RIGHT")
        cnt:SetPoint("TOPRIGHT", c, "TOPRIGHT", -8, -9)
        c.__title = nil
        c:SetScript("OnEnter", function(self)
            if hui and hui.HuiCardState then pcall(hui.HuiCardState, self, "hover") end
            if not GameTooltip then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:ClearLines()
            if self.__item then
                local ok = pcall(GameTooltip.SetItemByID, GameTooltip, self.__item)
                if not ok then _G.DF_NS.VisualComp.AddLine(GameTooltip, self.__title or "", 1, 0.82, 0, true) end
            else
                _G.DF_NS.VisualComp.AddLine(GameTooltip, self.__title or "", 1, 0.82, 0, true)
                _G.DF_NS.VisualComp.AddLine(GameTooltip, L["任务奖励技能"], 0.72, 0.76, 0.85, true)
            end
            GameTooltip:Show()
        end)
        c:SetScript("OnLeave", function(self)
            if hui and hui.HuiCardState then pcall(hui.HuiCardState, self, "norm") end
            if GameTooltip then GameTooltip:Hide() end
        end)
        c:Hide()
        E.qRewCards[i] = { frame = c, icon = ic, name = nm, cnt = cnt }
    end
    E.qCard:Hide()

    E.built = true
end

local MAPEMB_H = 200

local function BuildDunMapCard(parent)
    local c = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    if hui and hui.HuiCardFX then
        pcall(hui.HuiCardFX, c, nil, 2)
        if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(c) end
    elseif hui and hui.SkinPopup then
        pcall(hui.SkinPopup, c, 6, nil, hui.layer.L2)
    end
    c:EnableMouse(false)
    local stage = CreateFrame("Frame", nil, c)
    stage:SetClipsChildren(true)
    stage:SetFrameLevel(c:GetFrameLevel() + 1)
    c.stage = stage
    local canvas = CreateFrame("Frame", nil, stage)
    canvas:SetFrameLevel(stage:GetFrameLevel() + 1)
    c.canvas = canvas
    local tiles = {}
    local M = ns.MapModule
    local n = (M and M.N) or 12
    for i = 1, n do
        local t = canvas:CreateTexture(nil, "ARTWORK")
        t:SetTexCoord(0, 1, 0, 1)
        t:Hide()
        tiles[i] = t
    end
    c.tiles = tiles
    local custom = canvas:CreateTexture(nil, "ARTWORK")
    custom:SetTexCoord(0, 1, 0, 1)
    custom:Hide()
    c.custom = custom
    local pins = CreateFrame("Frame", nil, stage)
    pins:SetFrameLevel(stage:GetFrameLevel() + 3)
    c.pins = pins
    local Rl = ns.MapWorldModule and ns.MapWorldModule.Render
    if Rl and Rl.buildPinPool then pcall(Rl.buildPinPool, c) end
    c:Hide()
    return c
end

local function PaintDunMap(c, id, bossSet, selectedEn, layerOverride, hMax)
    local M = ns.MapModule
    local Rl = ns.MapWorldModule and ns.MapWorldModule.Render
    if not (M and Rl and M.FitBox) then return nil end
    local aw = c.__aw or 470
    local iw = aw - 16
    local cw, ch, cx = M.FitBox(iw, hMax or MAPEMB_H)
    if type(cw) ~= "number" or cw < 40 or type(ch) ~= "number" or ch < 40 then return nil end
    c:SetSize(aw, ch + 12)
    c.stage:ClearAllPoints()
    c.stage:SetPoint("TOPLEFT", c, "TOPLEFT", 6 + cx, -6)
    c.stage:SetSize(cw, ch)
    c.canvas:ClearAllPoints()
    c.canvas:SetAllPoints(c.stage)
    c.pins:ClearAllPoints()
    c.pins:SetAllPoints(c.stage)
    c.cw, c.ch = cw, ch
    c.__uiK = cw / 642
    c.__instId = id
    local layer = layerOverride or (M.LayerOf and M.LayerOf(id, 1)) or 1
    local fn = (Rl.floorNumAt and Rl.floorNumAt(id, layer)) or 1
    if Rl.paintArt then pcall(Rl.paintArt, c, id, layer, cw, ch) end
    if Rl.paintArea then pcall(Rl.paintArea, c, id, fn, cw, ch) end
    if Rl.syncPins then pcall(Rl.syncPins, c, id, fn, cw, ch) end
    local ps = ((M.PinScale and M.PinScale()) or 1) * (c.__uiK or 1)
    local pinsz = M.PIN_SIZE or 48
    for n = 1, #(c.pinBtns or {}) do
        local bt = c.pinBtns[n]
        if bt and bt:IsShown() and bt.__kind == "boss" and bt.__p and bt.__p.en then
            local en = bt.__p.en
            local cr, cg, cb = M.BossColor(id, en)
            local asz = pinsz * ps
            if bt.__av then pcall(M.PaintBossPin, bt.__av, M.BossPinDisplay(id, en), cr, cg, cb, asz) end
            if bossSet and not bossSet[en] and M.PaintBossDim then pcall(M.PaintBossDim, bt.__av, 1) end
            if bt.nm then
                if not bossSet or bossSet[en] then
                    bt.nm:SetText(bt.__p.zh or bt.__p.en or "")
                    local fpath = bt.nm:GetFont()
                    if type(fpath) ~= "string" then fpath = ns.FONT or "Fonts\\FRIZQT__.TTF" end
                    bt.nm:SetFont(fpath, math.floor(14 * ps + 0.5), "OUTLINE")
                    bt.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb))
                    bt.nm:Show()
                else
                    bt.nm:SetText("")
                    bt.nm:Hide()
                end
            end
            if bt.__glow then
                if selectedEn and en == selectedEn then
                    local g = M.PIN_GLOW_GAIN or 0.85
                    bt.__glow:SetVertexColor(_G.DF_NS.VisualComp.RGB(cr * g, cg * g, cb * g))
                    bt.__glow:Show()
                else
                    bt.__glow:Hide()
                end
            end
            local bsz = (pinsz + 8) * ps
            bt:SetSize(bsz, bsz)
            if selectedEn and en == selectedEn and bt.__ring then pcall(M.HighlightPin, bt, 8) end
        end
    end
    c:Show()
    return ch + 12
end

local function PaintQuest(card, q)
    local W = card:GetWidth() or 460
    local pad = 12
    local y = -10
    E.qTitle:ClearAllPoints()
    E.qTitle:SetPoint("TOPLEFT", card, "TOPLEFT", pad, y)
    E.qTitle:SetText(q.name or "?")
    E.qMeta:ClearAllPoints()
    E.qMeta:SetPoint("LEFT", E.qTitle, "RIGHT", 10, 0)
    E.qMeta:SetText(format(L["等级 %d · 需等级 %d"], q.level or 0, q.reqLevel or 0))
    local tags = {}
    if q.faction then tags[#tags + 1] = q.faction end
    if q.shareable then tags[#tags + 1] = L["可共享"] end
    if q.repeatable then tags[#tags + 1] = L["可重复"] end
    y = y - 24
    local tx = pad
    local anyTag = false
    for i = 1, #E.qTags do
        local g = E.qTags[i]
        if g then
            if tags[i] then
                PaintChip(g, tags[i], INK_INFO)
                g:ClearAllPoints()
                g:SetPoint("TOPLEFT", card, "TOPLEFT", tx, y)
                g:Show()
                tx = tx + 100
                anyTag = true
            else
                g:Hide()
            end
        end
    end
    if anyTag then y = y - 30 else y = y - 4 end
    local function Row(lab, fsLab, fsVal, btn, info)
        info = info or {}
        fsLab:ClearAllPoints()
        fsLab:SetPoint("TOPLEFT", card, "TOPLEFT", pad, y)
        fsLab:SetText(lab)
        fsVal:ClearAllPoints()
        fsVal:SetPoint("TOPLEFT", card, "TOPLEFT", pad + 52, y)
        fsVal:SetWidth(W - pad * 2 - 52 - 76)
        fsVal:SetText(format(L["%s · %s %.1f, %.1f"], info.npc or "?", info.zone or "?", info.x or 0, info.y or 0))
        btn:ClearAllPoints()
        btn:SetPoint("TOPRIGHT", card, "TOPRIGHT", -pad, y + 3)
        local map = info.map
        local qx, qy = info.x, info.y
        btn:SetScript("OnClick", function()
            if map and qx and DG.MarkNPC then pcall(DG.MarkNPC, 0, { map, qx, qy, "" }) end
        end)
        y = y - 26
    end
    Row(L["起始"], E.qStartLab, E.qStartVal, E.qStartBtn, q.start)
    Row(L["结束"], E.qEndLab, E.qEndVal, E.qEndBtn, q["end"])
    y = y - 6
    E.qObjHead:ClearAllPoints()
    E.qObjHead:SetPoint("TOPLEFT", card, "TOPLEFT", pad, y)
    y = y - 22
    local objs = q.objectives or {}
    local colW = math.floor((W - pad * 2 - 8) / 2)
    for i = 1, #E.qObjCards do
        local c = E.qObjCards[i]
        local it = objs[i]
        if it then
            local col = (i - 1) % 2
            local rowi = math.floor((i - 1) / 2)
            local x = pad + col * (colW + 8)
            local cy = y - rowi * 42
            c.frame:ClearAllPoints()
            c.frame:SetPoint("TOPLEFT", card, "TOPLEFT", x, cy)
            c.frame:SetWidth(colW)
            c.icon:SetTexture(it.item and ItemIcon(it.item) or FALLBACK)
            c.name:SetWidth(colW - 38 - 34)
            c.name:SetText(it.name or "?")
            c.cnt:SetText("×" .. tostring(it.need or 1))
            c.frame.__item = it.item
            c.frame.__mobs = it.mobs
            c.frame.__title = it.name
            if it.item then NeedItemInfo(it.item) end
            c.frame:Show()
        else
            c.frame:Hide()
        end
    end
    local orows = math.ceil(#objs / 2)
    y = y - orows * 42 - 6
    E.qRewHead:ClearAllPoints()
    E.qRewHead:SetPoint("TOPLEFT", card, "TOPLEFT", pad, y)
    y = y - 22
    local rw = q.rewards or {}
    local rewList = {}
    for _, it in ipairs(rw.items or {}) do
        rewList[#rewList + 1] = { icon = ItemIcon(it.id), name = ItemName(it.id), count = it.count or 1, item = it.id }
    end
    if rw.skill then
        rewList[#rewList + 1] = { icon = "Interface\\Icons\\Spell_Holy_MagicalSentry", name = L["技能："] .. rw.skill }
    end
    local colW2 = math.floor((W - pad * 2 - 8) / 2)
    for i = 1, #E.qRewCards do
        local c = E.qRewCards[i]
        local it = rewList[i]
        if it then
            local col = (i - 1) % 2
            local rowi = math.floor((i - 1) / 2)
            local x = pad + col * (colW2 + 8)
            local cy = y - rowi * 42
            c.frame:ClearAllPoints()
            c.frame:SetPoint("TOPLEFT", card, "TOPLEFT", x, cy)
            c.frame:SetWidth(colW2)
            c.icon:SetTexture(it.icon or FALLBACK)
            c.name:SetWidth(colW2 - 38 - 34)
            c.name:SetText(it.name or "?")
            if it.count then c.cnt:SetText("×" .. tostring(it.count)) else c.cnt:SetText("") end
            c.frame.__item = it.item
            c.frame.__title = it.name
            if it.item then NeedItemInfo(it.item) end
            c.frame:Show()
        else
            c.frame:Hide()
        end
    end
    local rrows = math.ceil(#rewList / 2)
    y = y - rrows * 42 - 6
    card:SetHeight(-y + 10)
end

function E.Hide()
    if E.host then E.host:Hide() end
    if E.ls then E.ls:Hide() end
    if E.trackL then E.trackL:Hide() end
    if E.thumbL then E.thumbL:Hide() end
    E.shown = false
    ClearWorldPins()
end

function E.Render()
    if not TT.built then return end
    Build()
    if not E.built then return end
    if RegisterDecodedHook then RegisterDecodedHook() end
    if not (TT.page and TT.page:IsVisible()) then
        E.shown = false
        return
    end
    E.host:Show()
    if E.ls then E.ls:Show() end
    local entering = not E.shown
    E.shown = true
    local db = DB()
    if not db then return end
    if entering then
        db.enchantGi = 1
        db.enchantIi = 1
        db.enchantZone = 1
    end
    local gi, ii, item, group = CurItem(db)
    if not item then E.host:Hide() return end

    local flat = FlatList()
    local ci = 0
    local y = 0
    local lastGi = nil
    for f = 1, #flat do
        local e = flat[f]
        if e.gi ~= lastGi then
            lastGi = e.gi
            local h = E.hdrs[e.gi]
            local npc = G.npcs[G.groups[e.gi].npc]
            h:ClearAllPoints()
            h:SetPoint("TOPLEFT", E.lc, "TOPLEFT", 4, -y)
            h:SetText((npc and npc.name or "?") .. " · " .. (npc and npc.loc or ""))
            h:Show()
            y = y + 20
        end
        ci = ci + 1
        local c = E.cards[ci]
        if c then
            c.__idx = { gi = e.gi, ii = e.ii }
            local sel = (e.gi == gi and e.ii == ii)
            c.__on = sel
            c:ClearAllPoints()
            c:SetPoint("TOPLEFT", E.lc, "TOPLEFT", 0, -y)
            CardState(c, sel, false)
            c.no:SetText(format("%02d", ci))
            c.nm:SetText(ItemName(e.it.mids[1]))
            c.__mid = e.it.mids[1]
            c.zone:SetText(e.it.effect)
            local ow = ItemOwned(e.it)
            if c.own then
                PaintChip(c.own, format(L["已拥有 %d"], ow), ow > 0 and INK_SUCCESS or INK_NEUTRAL)
                c.own:ClearAllPoints()
                c.own:SetPoint("TOPRIGHT", c, "TOPRIGHT", -12, -10)
                c.own:Show()
            end
            c:Show()
            NeedItemInfo(e.it.mids[1])
            y = y + CARD_H + CARD_GAP
        end
    end
    for i = ci + 1, #E.cards do E.cards[i]:Hide() end
    E.lc:SetHeight(math.max(10, y - CARD_GAP))
    if E.UpdateBarL then E.UpdateBarL() end
    if E.SetLeftV then E.SetLeftV(E.lv or 0) end

    local native = ns.ForeverSkin and ns.ForeverSkin.IsActive()
    local rightW = E.right:GetWidth() or 470
    if native and rightW <= 2 * PAD + 2 * GAP then rightW = TT.RIGHT_W - LEFT_W - GAP end
    E.rIcon:SetTexture(ItemIcon(item.mids[1]))
    E.rName:SetText(ItemName(item.mids[1]))
    E.rEff:SetText(item.effect)
    if E.rTitleBtn then
        E.rTitleBtn:ClearAllPoints()
        E.rTitleBtn:SetPoint("TOPLEFT", E.right, "TOPLEFT", PAD, -PAD)
        E.rTitleBtn:SetSize((rightW or 460) - 2 * PAD - 120, 50)
        E.rTitleBtn.__mid = item.mids[1]
        E.rTitleBtn:Show()
    end
    local npc = G.npcs[group.npc]
    if E.librHead then
        E.librHead:ClearAllPoints()
        E.librHead:SetPoint("TOPLEFT", E.right, "TOPLEFT", PAD, -PAD - 50)
        E.librHead:Show()
    end
    if E.librCard then
        E.librCard:ClearAllPoints()
        E.librCard:SetPoint("TOPLEFT", E.right, "TOPLEFT", PAD, -PAD - 72)
        E.librCard:SetWidth((rightW or 460) - 2 * PAD)
        E.librIcon:SetTexture(ItemIcon(item.sid))
        E.librName:SetText(ItemName(item.sid))
        E.librLvl:SetText(format(L["任务起始等级 %d 级"], item.qlvl or 60))
        local lprice = PriceOf(item.sid)
        if E.librPrice then
            if lprice and lprice > 0 then
                E.librPrice:SetText(format(L["拍卖行 %s"], CoinStr(lprice)))
                E.librPrice:Show()
            else
                E.librPrice:SetText("")
                E.librPrice:Hide()
            end
        end
        E.librCard.__mid = item.sid
        E.librCard:Show()
    end
    if E.npcBtn then
        E.npcBtn:ClearAllPoints()
        E.npcBtn:SetPoint("TOPRIGHT", E.right, "TOPRIGHT", -PAD, -PAD)
        E.npcBtn.__tip = format(L["兑换NPC：%s"], npc and npc.name or "?")
        E.npcBtn:SetScript("OnClick", function()
            if npc and DG.MarkNPC then pcall(DG.MarkNPC, npc.id) end
        end)
        E.npcBtn:Show()
    end

    local mats = item.mats or {}
    local mw = math.floor((rightW - 2 * PAD - 2 * GAP) / 3)
    local mx = 0
    local matTop = -PAD - 146
    local selMat = db.enchantMat or 1
    local order = {}
    for i = 1, #mats do
        local id = mats[i][1]
        if id ~= 18335 and id ~= 14344 and id ~= 11754 then order[#order + 1] = i end
    end
    for i = 1, #mats do if mats[i][1] == 11754 then order[#order + 1] = i end end
    for i = 1, #mats do if mats[i][1] == 14344 then order[#order + 1] = i end end
    for i = 1, #mats do if mats[i][1] == 18335 then order[#order + 1] = i end end
    if not db.enchantMat or db.enchantMat < 1 or db.enchantMat > #mats then db.enchantMat = order[1] end
    selMat = db.enchantMat or order[1] or 1
    local mci, matH = 0, 74
    for oi = 1, #order do
        local i = order[oi]
        mci = mci + 1
        local mc = E.mcards[mci]
        local mid, need = mats[i][1], mats[i][2]
        if mc then
            mc.frame.__idx = i
            mc.frame.__mid = mid
            local sel = (i == selMat)
            mc.frame.__on = sel
            mc.frame:ClearAllPoints()
            mc.frame:SetPoint("TOPLEFT", E.right, "TOPLEFT", PAD + mx, matTop)
            mc.frame:SetWidth(mw)
            CardState(mc.frame, sel, false)
            mc.icon:SetTexture(ItemIcon(mid))
            mc.name:SetText(ItemName(mid))
            mc.need:SetText(format("×%d", need))
            mc.own:SetText(format(L["拥有 %d"], Owned(mid)))
            local price = AHPrice(mid)
            mc.price:SetText(price and format(L["拍卖行 %s"], CoinStr(price)) or "")
            if mc.flag then
                local mrecf = G.mats and G.mats[mid]
                if mrecf and mrecf.objId then
                    PaintChip(mc.flag, L["有刷新点"], INK_INFO)
                    mc.flag:ClearAllPoints()
                    mc.flag:SetPoint("BOTTOMLEFT", mc.frame, "BOTTOMLEFT", 8, 6)
                    mc.flag:Show()
                else
                    mc.flag:Hide()
                end
            end
            if native then
                ns.ForeverSkin.FitLabel(mc.name, mw - 48, 14, 12)
                if price then
                    if mc.price:GetStringWidth() > mw - 16 then mc.price:SetText(CoinStr(price)) end
                    if mc.flag and mc.flag:IsShown() then matH = 98 end
                end
            elseif mc.__matNative then
                local path, size, flags = mc.name:GetFont()
                mc.name:SetWidth(0)
                if size ~= 14 then mc.name:SetFont(path, 14, flags or "") end
            end
            mc.__matNative = native
            mc.frame:Show()
            NeedItemInfo(mid)
            mx = mx + mw + GAP
        end
    end
    for i = mci + 1, #E.mcards do E.mcards[i].frame:Hide() end

    if selMat < 1 or selMat > #mats then selMat = order[1] db.enchantMat = order[1] end
    local smid = mats[selMat] and mats[selMat][1]
    local mrec = smid and G.mats and G.mats[smid] or nil
    for i = 1, math.min(mci, #E.mcards) do E.mcards[i].frame:SetHeight(matH) end
    local acqTop = matTop - matH - 8
    E.acqHead:ClearAllPoints()
    E.acqHead:SetPoint("TOPLEFT", E.right, "TOPLEFT", PAD, acqTop)
    E.acqHead:SetText(format(L["材料获取 · %s"], smid and ItemName(smid) or ""))
    E.acqSrc:ClearAllPoints()
    E.acqSrc:SetPoint("LEFT", E.acqHead, "RIGHT", 10, 0)
    E.acqSrc:SetWidth(math.max(120, (rightW or 460) - 2 * PAD - 170))
    E.acqSrc:SetText(mrec and mrec.src or L["拍卖行 / 掉落"])

    local zones = MatSpawns(mrec)
    local zoneCount = (type(zones) == "table") and #zones or 0
    local selZone = db.enchantZone or 1
    if zoneCount > 0 then
        if selZone < 1 or selZone > zoneCount then selZone = 1 db.enchantZone = 1 end
    end
    local spawnMap = zoneCount > 0 and zones[selZone] or nil
    local switchZones = (zoneCount >= 2) and zones or nil
    local mapShown = false
    local sourceH = 46
    if native then
        E.acqSrc:ClearAllPoints()
        E.acqSrc:SetPoint("TOPLEFT", E.right, "TOPLEFT", PAD, acqTop - 22)
        E.acqSrc:SetWidth(rightW - 2 * PAD)
        sourceH = math.max(sourceH, 30 + math.ceil(E.acqSrc:GetStringHeight()))
    end
    local mapTop = acqTop - sourceH
    if spawnMap then
        local rightH = E.right:GetHeight() or 500
        local availW = rightW - 2 * PAD
        local availH = (rightH + mapTop) - 12
        E.map.frame:ClearAllPoints()
        E.map.frame:SetPoint("TOPLEFT", E.right, "TOPLEFT", PAD, mapTop)
        E.map.frame:SetWidth(rightW - 2 * PAD)
        mapShown = PaintMap(E.map, spawnMap, switchZones, selZone, availW, availH)
    else
        E.map.frame:Hide()
    end

    if E.pinBtn then
        local hasPins = zoneCount > 0
        E.pinBtn:SetShown(hasPins)
        if hasPins then
            E.pinBtn:ClearAllPoints()
            E.pinBtn:SetPoint("TOPRIGHT", E.right, "TOPRIGHT", -PAD, acqTop + 5)
            UpdatePinBtn()
        end
    end
    local dunId = mrec and mrec.dungeon
    if dunId then
        if not E.dunMapCard then E.dunMapCard = BuildDunMapCard(E.right) end
        local BB = (ns.MapModule and ns.MapModule.BossesFor and ns.MapModule.BossesFor(dunId)) or {}
        local npc2en, en2zh = {}, {}
        for _, b in ipairs(BB) do
            if b.npc and b.en then npc2en[tostring(b.npc)] = b.en; en2zh[b.en] = b.zh or b.en end
        end
        local bosses = mrec.dungeonBosses or {}
        local bset, order = {}, {}
        for _, b in ipairs(bosses) do
            local en = npc2en[tostring(b.npc)]
            if en then bset[en] = true; order[#order + 1] = { npc = b.npc, en = en, name = b.name or en2zh[en] or en } end
        end
        local cursel = E.dunSel[smid]
        if not cursel or not bset[cursel] then cursel = order[1] and order[1].en or nil; E.dunSel[smid] = cursel end
        if not native then
            E.acqSrc:ClearAllPoints()
            E.acqSrc:SetPoint("LEFT", E.acqHead, "RIGHT", 10, 0)
            E.acqSrc:SetWidth(300)
        end
        local Wd = (rightW or 460) - 2 * PAD
        local colW = 115
        local gap = 3
        local perRow = math.max(1, math.floor((Wd + gap) / (colW + gap)))
        local nrows = math.ceil(#order / perRow)
        local btnTop = native and mapTop or acqTop - 24
        local mapY = btnTop - nrows * 26 - 6
        local rightH = E.right:GetHeight() or 580
        local hMax = math.max(140, math.floor(rightH - 8 + mapY) - 12)
        E.dunMapCard.__aw = Wd
        E.dunMapCard:ClearAllPoints()
        E.dunMapCard:SetPoint("TOPLEFT", E.right, "TOPLEFT", PAD, mapY)
        local layerSel
        if cursel and ns.MapModule and ns.MapModule.PosFor then
            local pts = ns.MapModule.PosFor(dunId, cursel)
            if pts and pts[1] and ns.MapModule.LayerOf then layerSel = ns.MapModule.LayerOf(dunId, pts[1][3] or 1) end
        end
        PaintDunMap(E.dunMapCard, dunId, bset, cursel, layerSel, hMax)
        if E.dunBtn then E.dunBtn:Hide() end
        if E.dunBossBtns then
            local shownB = 0
            for i = 1, #E.dunBossBtns do
                local bt = E.dunBossBtns[i]
                local b = order[i]
                if b then
                    local col = (i - 1) % perRow
                    local rowi = math.floor((i - 1) / perRow)
                    bt:ClearAllPoints()
                    bt:SetPoint("TOPLEFT", E.right, "TOPLEFT", PAD + col * (colW + gap), btnTop - rowi * 26)
                    bt:SetWidth(colW)
                    bt:SetText(b.name)
                    local en = b.en
                    bt:SetScript("OnClick", function()
                        E.dunSel[smid] = en
                        E.Render()
                    end)
                    bt:Show()
                    shownB = shownB + 1
                else
                    bt:Hide()
                end
            end
            for i = shownB + 1, #E.dunBossBtns do E.dunBossBtns[i]:Hide() end
        end
    else
        if E.dunMapCard then E.dunMapCard:Hide() end
        if E.dunBossBtns then for i = 1, #E.dunBossBtns do E.dunBossBtns[i]:Hide() end end
        if E.dunBtn then
            local dslug = mrec and mrec.dungeon
            E.dunBtn:SetShown(dslug ~= nil)
            if dslug then
                E.dunBtn:ClearAllPoints()
                E.dunBtn:SetPoint("TOPRIGHT", E.right, "TOPRIGHT", -PAD, acqTop + 5)
                E.dunBtn:SetScript("OnClick", function()
                    if ns.ShowDungeonDetail then pcall(ns.ShowDungeonDetail, dslug) end
                end)
            end
        end
    end
    RefreshWorldPins()

    local price = smid and AHPrice(smid)
    E.acqPrice:ClearAllPoints()
    local py = mapShown and (mapTop - (E.map.frame:GetHeight() or MAP_MAX_H) - 12) or mapTop
    E.acqPrice:SetPoint("TOPLEFT", E.right, "TOPLEFT", PAD, py)
    E.acqPrice:SetText(price and format(L["拍卖行参考价：%s / 个"], CoinStr(price)) or "")

    local qinfo = mrec and mrec.questId and G.questInfo and G.questInfo[mrec.questId] or nil
    if native or E.__priceNative then
        E.acqPrice:SetShown(not native or not (qinfo or dunId or mapShown))
        E.__priceNative = native
    end
    if qinfo then
        E.acqSrc:SetText("")
        E.qCard:ClearAllPoints()
        E.qCard:SetPoint("TOPLEFT", E.right, "TOPLEFT", PAD, acqTop - 26)
        E.qCard:SetWidth(rightW - 2 * PAD)
        E.qCard:SetFrameLevel((E.right:GetFrameLevel() or 1) + 6)
        PaintQuest(E.qCard, qinfo)
        E.qCard:Show()
        if E.map and E.map.frame then E.map.frame:Hide() end
    elseif E.qCard then
        E.qCard:Hide()
    end
end

local function PageLive()
    if not E.shown then return false end
    local host = E.host
    if host and host.IsVisible then return host:IsVisible() and true or false end
    return E.shown
end

if ns.ForeverSkin then
    ns.ForeverSkin.OnChange(function()
        if PageLive() then E.Render() end
    end)
end

local watcher = CreateFrame("Frame")
watcher:RegisterEvent("BAG_UPDATE")
local function scheduleEnchantRender()
    if not PageLive() then return end
    if E.__pend then return end
    E.__pend = true
    if C_Timer and C_Timer.After then
        C_Timer.After(0.2, function()
            E.__pend = false
            if PageLive() then E.Render() end
        end)
    else
        E.__pend = false
        E.Render()
    end
end
watcher:SetScript("OnEvent", function() scheduleEnchantRender() end)
if ns.BagBus and type(ns.BagBus.OnItemData) == "function" then
    ns.BagBus.OnItemData("EnchantUI.itemdata", scheduleEnchantRender)
else
    watcher:RegisterEvent("GET_ITEM_INFO_RECEIVED")
end

if WorldMapFrame then
    if type(hooksecurefunc) == "function" then
        pcall(hooksecurefunc, WorldMapFrame, "Show", function() scheduleWmPins() end)
    end
    if hooksecurefunc then
        pcall(hooksecurefunc, WorldMapFrame, "OnMapChanged", function() scheduleWmPins() end)
    end
end

local wmTicker = CreateFrame("Frame")
local wmAcc = 0
wmTicker:SetScript("OnUpdate", function(_, e)
    if not E.pinOn or not E.shown then return end
    if not (WorldMapFrame and WorldMapFrame.IsShown and WorldMapFrame:IsShown()) then return end
    wmAcc = wmAcc + (e or 0)
    if wmAcc < 0.3 then return end
    wmAcc = 0
    RefreshWorldPins()
end)

local function ClearSpawnCaches()
    for k in pairs(SpawnAllCache) do SpawnAllCache[k] = nil end
    for k in pairs(SpawnCache) do SpawnCache[k] = nil end
    for k in pairs(NpcSpawnCache) do NpcSpawnCache[k] = nil end
    for k in pairs(ArtCache) do ArtCache[k] = nil end
end

local decodedHookOn = false
RegisterDecodedHook = function()
    if decodedHookOn then return end
    if type(ns.__SearchOnDecoded) ~= "function" then return end
    decodedHookOn = true
    ns.__SearchOnDecoded(function()
        ClearSpawnCaches()
        if PageLive() and E.Render then
            E.__pend = true
            if C_Timer and C_Timer.After then
                C_Timer.After(0.05, function()
                    E.__pend = false
                    if PageLive() then E.Render() end
                end)
            else
                E.__pend = false
                E.Render()
            end
        end
    end)
end
RegisterDecodedHook()
