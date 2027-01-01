local _, ns = ...

local L = ns.L or function(k) return k end
local Z = {}
ns.ZoneHint = Z

local CITIES = {
    ["暴风城"] = true, ["铁炉堡"] = true, ["达纳苏斯"] = true, ["埃索达"] = true,
    ["奥格瑞玛"] = true, ["雷霆崖"] = true, ["幽暗城"] = true, ["银月城"] = true,
    ["沙塔斯"] = true, ["沙塔斯城"] = true, ["达拉然"] = true,
    ["Stormwind"] = true, ["Ironforge"] = true, ["Darnassus"] = true, ["Exodar"] = true,
    ["Orgrimmar"] = true, ["Thunder Bluff"] = true, ["Undercity"] = true,
    ["Silvermoon"] = true, ["Shattrath"] = true, ["Dalaran"] = true,
}

local DELAYS = { 0.5, 1.5, 3, 6 }

local QDISC = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc"
local OV_LEGEND = {
    done   = { col = { 0.25, 0.85, 0.35, 1 }, sym = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark",        ink = { 0.043, 0.239, 0.102 } },
    ready  = { col = { 0.15, 0.82, 0.78, 1 }, sym = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkTurnIn",  ink = { 0.020, 0.180, 0.172 } },
    active = { col = { 1, 0.82, 0, 1 },       sym = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk",     ink = { 0.227, 0.165, 0 } },
    todo   = { col = { 0.55, 0.55, 0.55, 1 }, sym = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkExcl",    ink = { 0.102, 0.102, 0.102 } },
    rep    = { col = { 0.62, 0.50, 0.86, 1 }, sym = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk",     ink = { 0.18, 0.14, 0.26 } },
}
local OV_KEY = { done = "DONE", ready = "READY", active = "ACT", todo = "TODO", rep = "REP" }

local function OVDiscCol(DG, st)
    local k = OV_KEY[st]
    if DG and k and DG["Q_OV_" .. k] then
        local c = DG["Q_OV_" .. k]
        return { c[1], c[2], c[3] }
    end
    local e = OV_LEGEND[st] or OV_LEGEND.todo
    return { e.col[1], e.col[2], e.col[3] }
end

local function CFG()
    local db = ns.DB()
    db.ui.zoneHint = db.ui.zoneHint or {}
    local c = db.ui.zoneHint
    if c.on == nil then c.on = true end
    if c.book == nil then c.book = true end
    if c.bag == nil then c.bag = true end
    if c.torch == nil then c.torch = true end
    if c.banner == nil then c.banner = true end
    if c.quest == nil then c.quest = true end
    if c.qtDefault ~= 2 then
        c.qtDefault = 2
        c.questTaken = true
    end
    if c.questTaken == nil then c.questTaken = true end
    if c.questGrey == nil then c.questGrey = true end
    if c.spell == nil then c.spell = true end
    if c.weapon == nil then c.weapon = true end
    if c.talent == nil then c.talent = true end
    if c.food == nil then c.food = true end
    if tonumber(c.preferFood) == nil then c.preferFood = 0 end
    if c.rested == nil then c.rested = true end
    if c.camp == nil then c.camp = true end
    if c.renew == nil then c.renew = true end
    if c.tent == nil then c.tent = true end
    if c.tentOwn == nil then c.tentOwn = true end
    if tonumber(c.tentText) == nil then c.tentText = 1 end
    if c.carrot == nil then c.carrot = true end
    if c.carrot == false and c.carrotAuto == nil then c.carrotAuto = false; c.carrot = true end
    if c.carrotAutoInit ~= 2 then
        c.carrotAutoInit = 2
        c.carrotAuto = false
    end
    if c.argent == nil then c.argent = true end
    if c.argent == false and c.argentAuto == nil then c.argentAuto = false; c.argent = true end
    if c.argentAutoInit ~= 2 then
        c.argentAutoInit = 2
        c.argentAuto = false
    end
    if c.voice == nil then c.voice = false end
    if c.voiceInit ~= 2 then
        c.voiceInit = 2
        c.voice = false
    end
    if c.foodVoice == nil then c.foodVoice = true end
    if c.restedVoice == nil then c.restedVoice = true end
    if c.turnin == nil then c.turnin = true end
    if c.keyitem == nil then c.keyitem = true end
    if c.profcd == nil then c.profcd = true end
    if c.legacycd == nil then c.legacycd = true end
    if tonumber(c.legacyWarnMin) == nil then c.legacyWarnMin = 30 end
    if c.onlyTodo == nil then c.onlyTodo = false end
    if c.noZonePopup == nil then c.noZonePopup = true end
    if c.noAutoPopup == nil then c.noAutoPopup = true end
    if c.instCard == nil then c.instCard = true end
    if c.bossCard == nil then c.bossCard = true end
    if c.bossToast == nil then c.bossToast = true end
    if c.bossDrop == nil then c.bossDrop = true end
    if c.bossWin == nil then c.bossWin = true end
    local _bc = tonumber(c.bossCols)
    if _bc == nil or _bc < 6 or _bc > 10 then c.bossCols = 8 end
    if c.mapCard == nil then c.mapCard = true end
    if c.instToast == nil then c.instToast = true end
    if c.realToast == nil then c.realToast = true end
    if tonumber(c.instToastSec) == nil then c.instToastSec = 60 end
    if tonumber(c.bossToastSec) == nil then c.bossToastSec = 30 end
    if tonumber(c.instHourLimit) == nil then c.instHourLimit = ns.IsForever and 1 or 5 end
    if c.instFirstFree == nil then c.instFirstFree = ns.IsForever and true or false end
    if c.instShowKills == nil then c.instShowKills = true end
    if c.instShowXp == nil then c.instShowXp = true end
    if c.instShowGold == nil then c.instShowGold = true end
    if tonumber(c.instLogCap) == nil then c.instLogCap = 100 end
    if c.mode == nil then c.mode = "auto" end
    if c.dur == nil then c.dur = 12 end
    if c.icon == nil then c.icon = 32 end
    if c.badgeSizeOn == nil then c.badgeSizeOn = true end
    if tonumber(c.badgeScale) == nil then c.badgeScale = 10 end
    c.badgeScale = tonumber(c.badgeScale) or 10
    if c.badgeScale < 8 then c.badgeScale = 8 end
    if c.badgeScale > 20 then c.badgeScale = 20 end
    if type(c.blacklist) ~= "table" then c.blacklist = {} end
    if type(c.asked) ~= "table" then c.asked = {} end
    if type(c.ignore) ~= "table" then c.ignore = {} end
    if type(c.cnt) ~= "table" then c.cnt = {} end
    return c
end
Z.CFG = CFG

Z.COUNTED = {
    book = true, bag = true, torch = true, banner = true, turnin = true,
    quest = true, keyitem = true, spell = true, weapon = true, profcd = true,
    legacycd = true, talent = true, food = true, rested = true, camp = true,
    renew = true, tent = true, carrot = true, argent = true,
}
Z.CNT_DEFAULT = { carrot = true, argent = true }

function Z.CountOn(key)
    local v = CFG().cnt[key]
    if v == nil then return not Z.CNT_DEFAULT[key] end
    return v ~= false
end

function Z.SetCountOn(key, on)
    if not key then return end
    local c = CFG()
    if on then c.cnt[key] = Z.CNT_DEFAULT[key] and true or nil else c.cnt[key] = false end
end

local function NextSeq()
    local c = CFG()
    c.seq = (tonumber(c.seq) or 0) + 1
    return c.seq
end

local function Trim(s)
    if type(s) ~= "string" then return "" end
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function SameName(a, b)
    a, b = Trim(a), Trim(b)
    if a == "" or b == "" then return false end
    if a == b then return true end
    a = a:gsub("[%s　]", "")
    b = b:gsub("[%s　]", "")
    return a == b
end
Z.SameName = SameName

local function ItemKey(kind, id)
    if not kind or id == nil then return nil end
    return kind .. ":" .. tostring(id)
end
Z.ItemKey = ItemKey

function Z.IsIgnored(key)
    if not key then return false end
    return CFG().ignore[key] ~= nil
end

local function NotifyList()
    local B = ns.ZoneHintList
    if type(B) == "table" and type(B.Notify) == "function" then
        pcall(B.Notify)
    end
end

function Z.IgnoreItem(kind, id, label)
    local key = ItemKey(kind, id)
    if not key then return nil end
    CFG().ignore[key] = {
        kind = kind,
        id = id,
        label = label or key,
        seq = NextSeq(),
    }
    Z.IgnoreRev = (Z.IgnoreRev or 0) + 1
    NotifyList()
    return key
end

function Z.UnignoreItem(key)
    if key then
        CFG().ignore[key] = nil
        Z.IgnoreRev = (Z.IgnoreRev or 0) + 1
        NotifyList()
    end
end

function Z.ItemList()
    local c = CFG()
    local out = {}
    for k, v in pairs(c.ignore) do
        out[#out + 1] = {
            key = k,
            kind = (type(v) == "table" and v.kind) or "item",
            id = (type(v) == "table" and v.id) or nil,
            label = (type(v) == "table" and v.label) or k,
            seq = (type(v) == "table" and tonumber(v.seq)) or 0,
        }
    end
    table.sort(out, function(a, b)
        if (a.seq or 0) ~= (b.seq or 0) then return (a.seq or 0) > (b.seq or 0) end
        return tostring(a.label) < tostring(b.label)
    end)
    return out
end

function Z.ItemCount()
    local n = 0
    for _ in pairs(CFG().ignore) do n = n + 1 end
    return n
end

function Z.ClearItems()
    local c = CFG()
    local n = 0
    for k in pairs(c.ignore) do c.ignore[k] = nil; n = n + 1 end
    if n > 0 then Z.IgnoreRev = (Z.IgnoreRev or 0) + 1 end
    NotifyList()
end

function Z.Context()
    local zone = Trim(GetZoneText and GetZoneText() or "")
    local sub = Trim(GetSubZoneText and GetSubZoneText() or "")
    local mapID
    if C_Map and C_Map.GetBestMapForUnit then
        local ok, v = pcall(C_Map.GetBestMapForUnit, "player")
        if ok then mapID = v end
    end
    return { zone = zone, sub = sub, mapID = mapID }
end

function Z.Key(ctx)
    ctx = ctx or Z.Context()
    if ctx.zone ~= "" then return ctx.zone end
    if ctx.mapID then return "map:" .. tostring(ctx.mapID) end
    return nil
end

local providers = {}
function Z.Register(kind, fn)
    if kind and type(fn) == "function" then providers[kind] = fn end
end

local function AreaName(areaID)
    local EG = ns.ExploreModule
    if EG and EG.ZoneName and areaID then
        local ok, v = pcall(EG.ZoneName, areaID)
        if ok and type(v) == "string" and v ~= "" then return v end
    end
    local mapID = areaID and (ns.AreaMap or {})[areaID]
    if mapID and C_Map and C_Map.GetMapInfo then
        local ok, mi = pcall(C_Map.GetMapInfo, mapID)
        if ok and mi and mi.name then return mi.name end
    end
    return nil
end

local function DGRef()
    return ns.DungeonDG or (ns.ProfHost and ns.ProfHost.DG)
end

local softQueued = false
local softForce = false
local softDirty = nil
local softFull = false
local hintDirty = false
local function inCombatNow()
    return (type(InCombatLockdown) == "function") and InCombatLockdown() or false
end
local tentShown = false
local tentPokeAt = nil
local TENT_GAP = 60

local function TentIn(res)
    local items = (type(res) == "table" and res.items) or {}
    for i = 1, #items do
        if items[i].kind == "tent" then return true end
    end
    return false
end

local softRes = { key = nil, t = 0 }
local SOFT_MIN = 1.0
local kindCache = {}

function Z.ClearKind(kind)
    if kind then
        kindCache[kind] = nil
    else
        for k in pairs(kindCache) do kindCache[k] = nil end
    end
end

function Z.RefreshSoft(force, dirty)
    local ctx = Z.Context()
    local nowT = (GetTime and GetTime()) or 0
    local key = Z.Key(ctx)
    if softRes.key ~= nil and key ~= softRes.key then
        for k in pairs(kindCache) do kindCache[k] = nil end
        dirty = nil
    end
    if not force and key and softRes.key == key and (nowT - softRes.t) < SOFT_MIN then return end
    local res = Z.Collect(ctx, dirty)
    res.key = key
    softRes.key, softRes.t = key, nowT
    if ns.ZoneOrb and ns.ZoneOrb.Update then ns.ZoneOrb.Update(res) end
    if ns.ZoneHintList and ns.ZoneHintList.Refresh and ns.ZoneHintList.Count and ns.ZoneHintList.Count() > 0 then
        ns.ZoneHintList.Refresh()
    end
    local hasTent = TentIn(res)
    if not hasTent then
        tentShown = false
        tentPokeAt = nil
        return
    end
    if force then
        tentShown = false
        tentPokeAt = nil
    end
    if tentShown then return end
    local now = (GetTime and GetTime()) or 0
    local c = CFG()
    local busy = (type(InCombatLockdown) == "function") and InCombatLockdown()
    if busy or not c.on then return end
    if Z.IsBlocked(res.key) or Z.IsSessionSkipped(res.key) then return end
    if tentPokeAt and (now - tentPokeAt) < TENT_GAP then
        tentShown = true
        return
    end
    tentShown = true
    tentPokeAt = now
    if ns.ZoneOrb and ns.ZoneOrb.Reveal then ns.ZoneOrb.Reveal(res, "tent") end
end

function Z.ScheduleSoft(delay, force, dirty)
    if inCombatNow() then hintDirty = true return end
    if force then softForce = true end
    if dirty == nil then
        softFull = true
    else
        softDirty = softDirty or {}
        for k in pairs(dirty) do softDirty[k] = true end
    end
    if softQueued then return end
    softQueued = true
    local nowT = (GetTime and GetTime()) or 0
    local wait = delay or 1.5
    if softRes.t > 0 and (nowT - softRes.t) < SOFT_MIN then
        local gap = SOFT_MIN - (nowT - softRes.t)
        if wait < gap then wait = gap end
    end
    local function fire()
        softQueued = false
        if inCombatNow() then
            hintDirty = true
            softForce = false
            softFull = false
            softDirty = nil
            return
        end
        local f = softForce
        softForce = false
        local d
        if softFull then d = nil else d = softDirty end
        softFull = false
        softDirty = nil
        Z.RefreshSoft(f, d)
    end
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(wait, fire)
    else
        fire()
    end
end

local nameAsk = {}

local function AskName(id)
    if not id then return end
    local n = nameAsk[id] or 0
    if n >= 3 then return end
    nameAsk[id] = n + 1
    local DG = DGRef()
    if DG and DG.RequestItem then pcall(DG.RequestItem, id) end
    Z.ScheduleSoft()
end

local MISSING = nil

local function ItemName(id)
    if MISSING == nil then MISSING = L["暂时没有客户端数据"] end
    local DG = DGRef()
    if DG and DG.ItemName then
        local ok, nm = pcall(DG.ItemName, id)
        if ok and type(nm) == "string" and nm ~= "" and nm ~= MISSING then return nm, true end
    end
    AskName(id)
    return L["书籍"], false
end

local function ItemIcon(id)
    local DG = DGRef()
    if DG and DG.ItemIcon then
        local ok, ic = pcall(DG.ItemIcon, id)
        if ok then
            if type(ic) == "number" then return ic end
            if type(ic) == "string" and ic ~= "" then
                if ic:find("\\") then return ic end
                return "Interface\\Icons\\" .. ic
            end
        end
    end
    local f = C_Item and C_Item.GetItemIconByID
    if f then
        local ok, ic = pcall(f, id)
        if ok and type(ic) == "string" and ic ~= "" then return ic end
    end
    return "Interface\\Icons\\INV_Misc_Book_09"
end

local function QuestBadge(qid)
    local DG = DGRef()
    local st = "todo"
    if DG and DG.QuestBadgeState and qid then st = DG.QuestBadgeState(qid) or "todo" end
    return DG, st, OV_LEGEND[st] or OV_LEGEND.todo
end

local function QuestIconState(qid)
    local _, _, e = QuestBadge(qid)
    return e.sym
end

local function SplitLoc(s)
    if type(s) ~= "string" or s == "" then return nil end
    local x, y = s:match("([%d%.]+)%s*,%s*([%d%.]+)%s*$")
    local head = s:gsub("%s*[%d%.]+%s*,%s*[%d%.]+%s*$", "")
    local mapName, place = head:match("^(.-)%s*%-%s*(.+)$")
    if not mapName then mapName, place = head, nil end
    return Trim(mapName), Trim(place or ""), tonumber(x), tonumber(y)
end

local dgNames, dgOrder

local function LoadDungeons()
    if dgNames then return end
    dgNames, dgOrder = {}, {}
    local dd = ns.DungeonData and ns.DungeonData.dungeons
    if type(dd) ~= "table" then return end
    for i = 1, #dd do
        local d = dd[i]
        if d and d.id then
            dgNames[d.id] = d.name
            if dgOrder[d.id] == nil then dgOrder[d.id] = i end
        end
    end
end

local function DungeonName(slug)
    LoadDungeons()
    return slug and dgNames and dgNames[slug] or nil
end

local function DungeonOrder(slug)
    LoadDungeons()
    return (slug and dgOrder and dgOrder[slug]) or 9999
end

local BAG_TOY = 211527

local function HereArea(areaID, ctx)
    if not areaID then return false end
    local mid = (ns.AreaMap or {})[areaID]
    if mid and ctx.mapID and mid == ctx.mapID then return true end
    local nm = AreaName(areaID)
    if nm and SameName(nm, ctx.zone) then return true end
    return false
end

local function OwnItem(iid)
    if not iid then return false end
    if ns.BagCache and type(ns.BagCache.Count) == "function" then
        return ns.BagCache.Count(iid, "bagR") > 0
    end
    local EG = ns.ExploreModule
    if EG and EG.CountInBags then
        local ok, n = pcall(EG.CountInBags, iid)
        if ok and type(n) == "number" then return n > 0 end
    end
    if type(C_Item) == "table" and type(C_Item.GetItemCount) == "function" then
        local ok, n = pcall(C_Item.GetItemCount, iid, false, false, false)
        if ok and (n or 0) > 0 then return true end
    end
    return false
end

local function BookLoc(rec, ctx)
    if type(rec[3]) == "number" and type(rec[4]) == "number" and HereArea(rec[2], ctx) then
        return { area = rec[2], x = rec[3], y = rec[4] }
    end
    local alt = rec[7]
    if type(alt) ~= "table" then return nil end
    for i = 1, #alt do
        local a = alt[i]
        if type(a) == "table" and type(a[2]) == "number" and type(a[3]) == "number"
           and HereArea(a[1], ctx) then
            return { area = a[1], x = a[2], y = a[3], alt = true }
        end
    end
    return nil
end

local function BookRows(ctx)
    local EG = ns.ExploreModule
    if not (EG and EG.IsBookFound) then return nil end
    if EG.ScanAuto then pcall(EG.ScanAuto) end
    local Got = EG.IsBookGot or EG.IsBookFound
    local books = ns.ExploreBooks
    if type(books) ~= "table" then return nil end
    local keys, locs = {}, {}
    for bk, rec in pairs(books) do
        local loc = BookLoc(rec, ctx)
        if loc then
            local iid = (rec and rec[1]) or bk
            local found = false
            local ok, v = pcall(Got, bk)
            if ok and v then found = true end
            if not found and iid ~= bk then
                local ok2, v2 = pcall(Got, iid)
                if ok2 and v2 then found = true end
            end
            if not found and not Z.IsIgnored(ItemKey("book", iid)) then
                keys[#keys + 1] = bk
                locs[bk] = loc
            end
        end
    end
    local n = #keys
    if n == 0 then return nil end
    table.sort(keys)
    local list = {}
    for i = 1, n do
        local bk = keys[i]
        local rec = books[bk]
        local loc = locs[bk]
        local iid = rec[1] or bk
        local desc = rec[5]
        if type(desc) ~= "string" then desc = nil end
        local sub = string.format("%.1f, %.1f", loc.x, loc.y)
        if loc.alt then sub = sub .. " · " .. L["另一位置"] end
        list[i] = {
            id = iid, base = iid, ikey = ItemKey("book", iid), ikind = "book", cntKind = "book",
            name = ItemName(iid), icon = ItemIcon(iid),
            sub = sub, desc = ns.TR(desc),
            areaID = loc.area, x = loc.x, y = loc.y,
        }
    end
    return list
end

local TURNIN_AREA = 1497

local function TurnInSpot()
    local TI = ns.ExploreTurnIn
    if type(TI) ~= "table" then return nil end
    local side = (UnitFactionGroup and UnitFactionGroup("player")) or nil
    if type(side) == "string" then side = side:sub(1, 1) end
    local pick
    for i = 1, #TI do
        local o = TI[i]
        if type(o) == "table" and type(o.x) == "number" and type(o.y) == "number" then
            if side and o.side == side then return o end
            if not pick and o.area == TURNIN_AREA then pick = o end
        end
    end
    return pick
end

local function TurnInRows(ctx)
    local EG = ns.ExploreModule
    if not (EG and EG.CountInBags and EG.ScanAuto) then return nil end
    if not HereArea(TURNIN_AREA, ctx) then return nil end
    if not EG._auto then pcall(EG.ScanAuto) end
    local auto = EG._auto or {}
    local books = ns.ExploreBooks
    if type(books) ~= "table" then return nil end
    local spot = TurnInSpot()
    local subTxt, descTxt = L["可上交"], L["在幽暗城上交背包里的书"]
    if spot then
        subTxt = string.format("%s · %.1f, %.1f", L["可上交"], spot.x, spot.y)
        local nm, pl = ns.TR(tostring(spot.npc or "")), ns.TR(tostring(spot.place or ""))
        if nm ~= "" and pl ~= "" then
            descTxt = string.format(L["%s（%s）"], nm, pl)
        elseif nm ~= "" then
            descTxt = nm
        end
    end
    local list = {}
    for bk, rec in pairs(books) do
        local iid = (rec and rec[1]) or bk
        if auto[iid] == "bag" and not Z.IsIgnored(ItemKey("turnin", iid)) then
            local row = {
                id = iid, base = iid, ikey = ItemKey("turnin", iid), ikind = "turnin",
                name = ItemName(iid), icon = ItemIcon(iid),
                sub = subTxt, desc = descTxt,
            }
            if spot then
                row.areaID, row.x, row.y = spot.area, spot.x, spot.y
            end
            list[#list + 1] = row
        end
    end
    local n = #list
    if n == 0 then return nil end
    table.sort(list, function(a, b) return tostring(a.name or "") < tostring(b.name or "") end)
    return {
        kind = "turnin", n = n, keys = {}, list = list,
        title = L["探索 · 书籍上交"],
        text = string.format(L["背包里有 %d 本可上交的书"], n),
    }
end

local function BagRows(ctx)
    local EG = ns.ExploreModule
    local chain = EG and EG.BagChain
    if type(chain) ~= "table" then return nil end
    if OwnItem(BAG_TOY) then return nil end
    if Z.IsIgnored(ItemKey("collect", BAG_TOY)) then return nil end
    local DG = DGRef()
    local side = (DG and DG.PlayerSide and DG.PlayerSide()) or "A"
    local step = 0
    for i = 1, #chain do
        local e = chain[i]
        if not e.optional then
            step = step + 1
            local q = e.q
            if type(q) == "table" then q = q[side] or q.A end
            if q then
                local done = DG and DG.QuestDone and DG.QuestDone(q)
                if not done then
                    local qs = DG and DG.QuestState and DG.QuestState(q)
                    if qs == "active" or qs == "ready" then return nil end
                    local loc = e.loc
                    if type(loc) == "table" and loc.area == nil then loc = loc[side] or loc.A end
                    if type(loc) == "table" and HereArea(loc.area, ctx) then
                        local qn, ok = nil, false
                        if DG and DG.QuestName then qn, ok = DG.QuestName(q) end
                        if not ok then Z.ScheduleSoft() end
                        local sub
                        if loc.x and loc.y then
                            sub = string.format(L["第 %d 步 · %.1f,%.1f"], step, loc.x, loc.y)
                        else
                            sub = string.format(L["第 %d 步"], step)
                        end
                        return { {
                            id = BAG_TOY, base = BAG_TOY, ikey = ItemKey("collect", BAG_TOY), ikind = "collect",
                            cntKind = "bag",
                            name = qn or L["睡袋"], icon = ItemIcon(BAG_TOY), sub = sub,
                            desc = ns.TR(loc.place), areaID = loc.area, x = loc.x, y = loc.y, qid = q,
                        } }
                    end
                    return nil
                end
            end
        end
    end
    return nil
end

local function TorchRows(ctx)
    local toys = ns.ExploreToys
    if type(toys) ~= "table" then return nil end
    local list = {}
    for i = 1, #toys do
        local t = toys[i]
        local iid, areaID = t[1], t[5]
        if iid and HereArea(areaID, ctx) and not OwnItem(iid) and not Z.IsIgnored(ItemKey("collect", iid)) then
            local pins = t[10]
            local x, y
            if type(pins) == "table" and type(pins[1]) == "table" then
                x, y = pins[1][3], pins[1][4]
            end
            local icon = t[2]
            if type(icon) == "string" and icon ~= "" then
                icon = "Interface\\Icons\\" .. icon
            else
                icon = ItemIcon(iid)
            end
            local sub = L["多点刷新"]
            if x and y then sub = string.format(L["多点刷新 · %.1f,%.1f"], x, y) end
            list[#list + 1] = {
                id = iid, base = iid, ikey = ItemKey("collect", iid), ikind = "collect", cntKind = "torch",
                name = ItemName(iid) or L["守夜人火炬"], icon = icon, sub = sub,
                desc = ns.TR(t[8]), areaID = areaID, x = x, y = y,
            }
        end
    end
    if #list == 0 then return nil end
    return list
end

local function FirstSeg(s)
    if type(s) ~= "string" then return nil end
    local i = string.find(s, " · ", 1, true)
    if i then return string.sub(s, 1, i - 1) end
    return s
end

local function InInstNow()
    if type(GetInstanceInfo) ~= "function" then return nil end
    local ok, nm, itype, _, _, _, _, _, iid = pcall(GetInstanceInfo)
    if not ok then return nil end
    local inside = (type(itype) == "string" and itype ~= "none") or (type(iid) == "number" and iid > 0)
    if not inside and type(IsInInstance) == "function" then
        local ok2, v = pcall(IsInInstance)
        if ok2 and v then inside = true end
    end
    if not inside then return nil end
    return nm
end

local function InstNamed(prefix)
    if type(prefix) ~= "string" or #prefix < 2 then return false end
    local nm = InInstNow()
    if not nm then return false end
    local cands = { nm, GetRealZoneText and GetRealZoneText() or nil, GetZoneText and GetZoneText() or nil }
    for i = 1, #cands do
        local s = cands[i]
        if type(s) == "string" and s ~= "" and (SameName(s, prefix) or string.find(s, prefix, 1, true)) then
            return true
        end
    end
    return false
end

local function BannerRows(ctx)
    local bs = ns.ExploreBanner
    if type(bs) ~= "table" then return nil end
    local list = {}
    for i = 1, #bs do
        local b = bs[i]
        local iid, areaID = b[1], b[5]
        local here = InstNamed(FirstSeg(b[8]) or "")
        if iid and here and not OwnItem(iid) and not Z.IsIgnored(ItemKey("collect", iid)) then
            local icon = b[2]
            if type(icon) == "string" and icon ~= "" then
                icon = "Interface\\Icons\\" .. icon
            else
                icon = ItemIcon(iid)
            end
            list[#list + 1] = {
                id = iid, base = iid, ikey = ItemKey("collect", iid), ikind = "collect", cntKind = "banner",
                name = ItemName(iid) or L["血色旗帜"], icon = icon,
                sub = L["副本内"],
                desc = ns.TR(b[8]), areaID = areaID,
                jump = function()
                    if ns.OpenPage then ns.OpenPage("Explore") end
                    local EG = ns.ExploreModule
                    if EG and EG.ShowSub then pcall(EG.ShowSub, "banner") end
                    return true
                end,
                jumpTip = L["点击查看获取步骤"],
            }
        end
    end
    if #list == 0 then return nil end
    return list
end

local function PCollect(ctx)
    local c = CFG()
    if not (c.book or c.bag or c.torch or c.banner) then return nil end
    local EG = ns.ExploreModule
    if not EG then return nil end
    if EG.ScanAuto and not EG._auto then pcall(EG.ScanAuto) end
    local list, keys = {}, {}
    local function Add(rows)
        if type(rows) ~= "table" then return end
        for i = 1, #rows do
            list[#list + 1] = rows[i]
            keys[#keys + 1] = rows[i].base
        end
    end
    if c.book then Add(BookRows(ctx)) end
    if c.bag then Add(BagRows(ctx)) end
    if c.torch then Add(TorchRows(ctx)) end
    if c.banner then Add(BannerRows(ctx)) end
    local n = #list
    if n == 0 then return nil end
    return {
        kind = "collect", n = n, keys = keys, list = list,
        title = L["探索 · 收集"],
        text = string.format(L["还有 %d 处未收集"], n),
    }
end

local function QuestClassOK(q)
    local raw = q[15]
    if not raw or raw == "" then return true end
    if type(UnitClass) ~= "function" then return true end
    local DG = DGRef()
    if not DG then return true end
    local list = DG.QClassList and DG.QClassList(raw)
    if not list then return true end
    local cn, tok = UnitClass("player")
    local map = DG.QCLASS_TOKEN
    for i = 1, #list do
        local s = list[i]
        if cn and s == cn then return true end
        local t = map and map[s]
        if t and tok and t == tok then return true end
    end
    return false
end

local dunLvCache
local function DunLvRange(slug)
    if not slug then return nil end
    if dunLvCache then return dunLvCache[slug] end
    local m = {}
    local dd = ns.DungeonData
    local list = dd and dd.dungeons
    if type(list) == "table" then
        for _, d in ipairs(list) do
            if type(d) == "table" and d.id then
                m[d.id] = { d.levelMin or 0, d.levelMax or 999 }
            end
        end
    end
    dunLvCache = m
    return m[slug]
end

local function QGreyLv(lv, qlv)
    if GetQuestDifficultyColor then
        local ok, c = pcall(GetQuestDifficultyColor, qlv)
        if ok and c and c.r then
            if math.abs(c.r - c.g) < 0.01 and math.abs(c.g - c.b) < 0.01 then return true end
            return false
        end
    end
    if lv <= 5 then return false end
    local g
    if lv <= 39 then
        g = lv - 5 - math.floor(lv / 10)
    elseif lv <= 59 then
        g = lv - 8 - math.floor((lv - 40) / 5)
    else
        g = lv - 12
    end
    return qlv <= g
end

local function HereSloc(pid, ctx)
    local sl = ns.DungeonQuestStartLoc
    local s = sl and sl[pid]
    if not s then return nil end
    if ctx.mapID and s[3] and s[3] == ctx.mapID then return s end
    if s[6] and SameName(s[6], ctx.zone) then return s end
    return nil
end

local function CurInstSlugs()
    local nm = InInstNow()
    if type(nm) ~= "string" or nm == "" then return nil end
    local dd = ns.DungeonData and ns.DungeonData.dungeons
    if type(dd) ~= "table" then return nil end
    local exact, pref = {}, {}
    for i = 1, #dd do
        local d = dd[i]
        if type(d) == "table" and d.id then
            if SameName(nm, d.name) or SameName(nm, d.nameEn) then
                exact[#exact + 1] = d.id
            elseif type(d.name) == "string" and #nm >= 2 and string.find(d.name, nm, 1, true) == 1 then
                pref[#pref + 1] = d.id
            end
        end
    end
    if #exact > 0 then return exact end
    if #pref > 0 then return pref end
    return nil
end

local questCache = { key = nil, t = 0, res = nil }

local questSlugs, qscan = nil, nil

local function ScanQOwn(sc, q)
    if ns.MapModule and ns.MapModule.QuestPinOK and not ns.MapModule.QuestPinOK(q[1]) then return false end
    if sc.side and q[2] and q[2] ~= sc.side then return false end
    if not QuestClassOK(q) then return false end
    if sc.DG.QuestRaceOK and not sc.DG.QuestRaceOK(q[1]) then return false end
    return true
end

local function ScanQHit(sc, q, slug)
    if not ScanQOwn(sc, q) then return false end
    local r = DunLvRange(slug)
    if sc.hideGrey then
        local gt
        if type(q[13]) == "table" then
            for k = 1, #q[13] do
                local dd = q[13][k]
                if type(dd) == "table" and dd[2] == 5 and type(dd[1]) == "number" then gt = dd[1] break end
            end
        end
        if gt then
            if sc.lv >= gt then return false end
        else
            local glv = sc.DG.QuestLevel and sc.DG.QuestLevel(q[1]) or nil
            if glv == nil then glv = q[4] end
            if glv == nil then glv = q[3] end
            if glv and QGreyLv(sc.lv, glv) then return false end
        end
    end
    if r and sc.lv >= r[1] and sc.lv <= r[2] then return true end
    return q[3] ~= nil and q[3] <= sc.lv
end

local function ScanRowDirect(sc, slug, q)
    local ctx = sc.ctx
    local loc = q[6]
    local sloc = HereSloc(q[1], ctx)
    local mapName = sloc and sloc[6] or (loc and sc.DG.QuestMapName and sc.DG.QuestMapName(loc))
    if not (mapName and not q[8] and SameName(mapName, ctx.zone)) then return end
    local DG = sc.DG
    local ok = ScanQHit(sc, q, slug)
    if ok and q[9] then
        for k = 1, #q[9] do
            if not DG.QuestDone(q[9][k]) and not DG.IsOptPre(q[1], q[9][k]) then ok = false break end
        end
    end
    if ok and DG.QuestState and DG.QuestState(q[1]) ~= "todo" then ok = false end
    if ok and Z.IsIgnored(ItemKey("quest", q[1])) then ok = false end
    if ok and sc.wantTodo then
        sc.n = sc.n + 1
        sc.hits[sc.n] = { q = q, slug = slug, loc = loc, sloc = sloc }
        sc.directSeen[q[1]] = true
    end
end

local function ScanRowPre(sc, slug, q)
    local pre = q[9]
    if not (type(pre) == "table" and not q[8] and not sc.directSeen[q[1]] and sc.wantTodo) then return end
    local DG = sc.DG
    if not (ScanQHit(sc, q, slug) and (not DG.QuestState or DG.QuestState(q[1]) == "todo")) then return end
    for k = 1, #pre do
        local pid = pre[k]
        local prow = DG.QuestRowByID and DG.QuestRowByID(pid) or nil
        local psd = (type(prow) == "table") and prow[2] or nil
        if not sc.preSeen[pid] and not sc.directSeen[pid] and not (DG.QuestDone and DG.QuestDone(pid))
           and not Z.IsIgnored(ItemKey("quest", pid))
           and not (sc.side and psd and psd ~= sc.side)
           and not (DG.QuestRaceOK and not DG.QuestRaceOK(pid))
           and not (ns.MapModule and ns.MapModule.QuestSideOK and not ns.MapModule.QuestSideOK(pid)) then
            local ps = HereSloc(pid, sc.ctx)
            if ps and (not DG.QuestState or DG.QuestState(pid) == "todo") then
                local pe = ns.DungeonQuestPreExtra and ns.DungeonQuestPreExtra[pid]
                local plv = (type(prow) == "table" and type(prow[3]) == "number") and prow[3] or nil
                if plv == nil and type(pe) == "table" and type(pe.lv) == "number" then plv = pe.lv end
                local chainOk = true
                if type(pe) == "table" then
                    for j = 1, #pe do
                        local pq = pe[j]
                        if type(pq) == "number" and not DG.QuestDone(pq) then chainOk = false break end
                    end
                end
                if chainOk and type(prow) == "table" and type(prow[9]) == "table" then
                    for j = 1, #prow[9] do
                        if not DG.QuestDone(prow[9][j]) then chainOk = false break end
                    end
                end
                if chainOk and (plv == nil or sc.lv >= plv) then
                    sc.preSeen[pid] = true
                    sc.n = sc.n + 1
                    sc.hits[sc.n] = { q = q, slug = slug, pre = pid, sloc = ps }
                end
            end
        end
    end
end

local function FinishQuestScan(sc)
    local DG = sc.DG
    local ctx = sc.ctx
    local lv = sc.lv
    local hits, n = sc.hits, sc.n
    local instSlugs = CurInstSlugs()
    if instSlugs then
        local seenQ = {}
        for k in pairs(sc.directSeen) do seenQ[k] = true end
        for si = 1, #instSlugs do
            local slug = instSlugs[si]
            local rows = sc.all[slug]
            if type(rows) == "table" then
                for i = 1, #rows do
                    local q = rows[i]
                    local st = DG.QuestState and DG.QuestState(q[1]) or "todo"
                    if st ~= "ready" and st ~= "done" then
                        local ok
                        if st == "active" then
                            ok = ScanQOwn(sc, q)
                        else
                            ok = ScanQHit(sc, q, slug)
                            if ok and type(q[9]) == "table" then
                                for k = 1, #q[9] do
                                    if not DG.QuestDone(q[9][k]) and not DG.IsOptPre(q[1], q[9][k]) then ok = false break end
                                end
                            end
                        end
                        if ok and Z.IsIgnored(ItemKey("quest", q[1])) then ok = false end
                        if ok and not seenQ[q[1]] and ((st == "active" and sc.wantTaken) or (st ~= "active" and sc.wantTodo)) then
                            seenQ[q[1]] = true
                            n = n + 1
                            hits[n] = { q = q, slug = slug, loc = q[6], inst = true }
                        end
                    end
                end
            end
        end
    end
    local nowT = (GetTime and GetTime()) or 0
    if n == 0 then
        questCache.key, questCache.t, questCache.res = sc.ck, nowT, nil
        Z.ScheduleSoft(0, true)
        return
    end
    table.sort(hits, function(a, b)
        local oa, ob = DungeonOrder(a.slug), DungeonOrder(b.slug)
        if oa ~= ob then return oa < ob end
        return (a.q[1] or 0) < (b.q[1] or 0)
    end)
    local ids, list = {}, {}
    for i = 1, n do
        local h = hits[i]
        local q = h.q
        local dun = DungeonName(h.slug) or L["副本"]
        local ids2 = i
        if h.pre then
            local pid = h.pre
            local ps = h.sloc
            local pe = ns.DungeonQuestPreExtra and ns.DungeonQuestPreExtra[pid]
            local optPair = DG.IsOptPre(q[1], pid)
            local lvreq = pe and pe.lv or nil
            if lvreq and lvreq <= 0 then lvreq = nil end
            local st = DG.QuestState and DG.QuestState(pid)
            local can = (st ~= "done")
            if can and lvreq and lv < lvreq then can = false end
            local qname, qok = nil, false
            if DG.QuestName then qname, qok = DG.QuestName(pid) end
            if not qok then Z.ScheduleSoft() end
            local mainName = nil
            if DG.QuestName then mainName = DG.QuestName(q[1]) end
            local sub = dun
            local locdesc = dun
            if ps[2] and ps[2] ~= "" then
                locdesc = dun .. " · " .. ns.TR(ps[2])
                if ps[4] and ps[5] then locdesc = locdesc .. string.format(" %.1f, %.1f", ps[4], ps[5]) end
            end
            locdesc = locdesc .. " · " .. string.format(L["完成后解锁《%s》"], mainName or dun)
            ids2 = pid
            local _, bst, ovl = QuestBadge(pid)
            list[i] = {
                id = pid, base = pid, ikey = ItemKey("quest", pid),
                name = qname or tostring(pid),
                icon = ovl.sym,
                sub = sub, desc = locdesc, lvreq = lvreq, can = can,
                badge = { t = optPair and L["可选"] or L["前置"], col = optPair and (DG.Q_BADGE_OPT_BG or DG.Q_BADGE_PRE_BG) or DG.Q_BADGE_PRE_BG },
                discTex = QDISC, discCol = OVDiscCol(DG, bst),
                sym = ovl.sym, symCol = { ovl.ink[1], ovl.ink[2], ovl.ink[3] },
                qid = pid, mapName = ps[6], x = ps[4], y = ps[5], slug = h.slug,
            }
        else
            local mapName, place, x, y = SplitLoc(h.loc)
            local lvreq = q[3]
            if lvreq and lvreq <= 0 then lvreq = nil end
            local can = true
            if lvreq and lv < lvreq then can = false end
            if can and q[9] then
                for k = 1, #q[9] do
                    if not DG.QuestDone(q[9][k]) and not DG.IsOptPre(q[1], q[9][k]) then can = false break end
                end
            end
            local locdesc = dun
            if place and place ~= "" then
                locdesc = dun .. " · " .. ns.TR(place)
                if x and y then locdesc = locdesc .. string.format(" %.0f,%.0f", x, y) end
            end
            if lvreq then
                locdesc = locdesc .. " · " .. L["可接等级"] .. " " .. lvreq
            end
            local qt = DG.QLCall and DG.QLCall("GetQuestType", q[1]) or nil
            local btext = (qt == 81) and L["地下城"] or L["副本内"]
            local progSub = nil
            local inDun = false
            if instSlugs then
                for _, s in ipairs(instSlugs) do
                    if s == h.slug then inDun = true break end
                end
            end
            if inDun and DG.QuestState and DG.QuestState(q[1]) == "active" then
                local objs = DG.QuestObjectiveList and DG.QuestObjectiveList(q[1]) or nil
                if objs then
                    local parts = {}
                    for oi = 1, #objs do
                        local ob = objs[oi]
                        if type(ob[1]) == "string" and ob[1] ~= "" then
                            if ob[3] > 0 and not ob[1]:find("%d+/%d+") then
                                parts[#parts + 1] = string.format("%d/%d %s", ob[2], ob[3], ob[1])
                            else
                                parts[#parts + 1] = ob[1]
                            end
                        end
                    end
                    if #parts > 0 then progSub = table.concat(parts, "\n") end
                end
            end
            ids2 = q[1]
            local qname, qok = nil, false
            if DG.QuestName then qname, qok = DG.QuestName(q[1]) end
            if not qok then Z.ScheduleSoft() end
            local _, bst, ovl = QuestBadge(q[1])
            list[i] = {
                id = q[1], base = q[1], ikey = ItemKey("quest", q[1]),
                name = qname or tostring(q[1]),
                icon = ovl.sym,
                sub = progSub or dun, desc = locdesc, lvreq = lvreq, can = can,
                badge = { t = btext, col = DG.Q_BADGE_IN_BG },
                discTex = QDISC, discCol = OVDiscCol(DG, bst),
                sym = ovl.sym, symCol = { ovl.ink[1], ovl.ink[2], ovl.ink[3] },
                qid = q[1], mapName = mapName, x = x, y = y, slug = h.slug,
            }
        end
        ids[i] = ids2
    end
    local anyInst = false
    for i = 1, n do
        if hits[i].inst then anyInst = true break end
    end
    local res = {
        kind = "quest", n = n, keys = ids, list = list,
        title = L["副本 · 任务"],
        text = string.format(anyInst and L["本副本待办 %d 个任务"] or L["本图可接 %d 个副本任务"], n),
    }
    questCache.key, questCache.t, questCache.res = sc.ck, nowT, res
    Z.ScheduleSoft(0, true)
end

local function QuestScanTick(sc)
    if qscan ~= sc then return true end
    local all = sc.all
    if type(all) ~= "table" then qscan = nil return true end
    local over = debugprofilestop() + 1
    while true do
        if sc.phase <= 2 then
            local slugs = sc.slugs
            local si, ri = sc.si, sc.ri
            while si <= #slugs do
                local slug = slugs[si]
                local rows = all[slug]
                local cnt = type(rows) == "table" and #rows or 0
                local i = ri + 1
                while i <= cnt do
                    local q = rows[i]
                    if sc.phase == 1 then
                        ScanRowDirect(sc, slug, q)
                    else
                        ScanRowPre(sc, slug, q)
                    end
                    if debugprofilestop() > over then
                        sc.si, sc.ri = si, i
                        return
                    end
                    i = i + 1
                end
                si, ri = si + 1, 0
            end
            sc.phase = sc.phase + 1
            sc.si, sc.ri = 1, 0
        else
            FinishQuestScan(sc)
            qscan = nil
            return true
        end
    end
end

local function StartQuestScan(ck, ctx, DG, all, lv, side, hideGrey, wantTodo, wantTaken)
    local sc = qscan
    if sc and sc.ck == ck then return end
    if not questSlugs then
        questSlugs = {}
        for k in pairs(all) do questSlugs[#questSlugs + 1] = k end
    end
    sc = {
        ck = ck, ctx = ctx, DG = DG, all = all, lv = lv, side = side,
        hideGrey = hideGrey, wantTodo = wantTodo, wantTaken = wantTaken,
        slugs = questSlugs, hits = {}, n = 0, directSeen = {}, preSeen = {},
        phase = 1, si = 1, ri = 0,
    }
    qscan = sc
    if ns.IdleJobs and ns.IdleJobs.Add then
        ns.IdleJobs.Add(function() return QuestScanTick(sc) end)
    else
        while qscan == sc do
            QuestScanTick(sc)
        end
    end
end

local function PQuest(ctx)
    local c = CFG()
    local wantTodo = (c.quest ~= false)
    local wantTaken = (c.questTaken == true)
    if not wantTodo and not wantTaken then return nil end
    local DG = DGRef()
    local all = ns.DungeonQuests
    if not (DG and all) then return nil end
    local lv = (UnitLevel and UnitLevel("player")) or 60
    local side = DG.PlayerSide and DG.PlayerSide() or nil
    local hideGrey = (c.questGrey ~= false)
    local ck = tostring(ctx and ctx.zone) .. "|" .. tostring(ctx and ctx.sub) .. "|" .. tostring(lv) .. "|" .. tostring(side) .. "|" .. tostring(Z.IgnoreRev or 0) .. "|" .. tostring(wantTodo) .. tostring(wantTaken) .. "|" .. tostring(hideGrey)
    local nowT = (GetTime and GetTime()) or 0
    if questCache.key == ck and (nowT - questCache.t) < 30 then return questCache.res end
    local staleRes = (questCache.key == ck) and questCache.res or nil
    StartQuestScan(ck, ctx, DG, all, lv, side, hideGrey, wantTodo, wantTaken)
    if staleRes ~= nil then return staleRes end
    return nil
end

local function CurrentTrainerZone(ctx)
    local data = ns.ClassTrainerData
    if not (data and data.zones and data.classes) then return nil end
    if not UnitClass then return nil end
    local cls = select(2, UnitClass("player"))
    local fac = UnitFactionGroup and select(1, UnitFactionGroup("player")) or nil
    if not (cls and fac) then return nil end
    local rows = data.classes[cls]
    if not rows then return nil end
    local zid = nil
    for z, ui in pairs(data.zones) do
        if ui == ctx.mapID then zid = z break end
    end
    if not zid and ctx.mapID and C_Map and C_Map.GetMapInfo then
        local ok, mi = pcall(C_Map.GetMapInfo, ctx.mapID)
        if ok and mi and mi.parentMapID then
            for z, ui in pairs(data.zones) do
                if ui == mi.parentMapID then zid = z break end
            end
        end
    end
    if not zid then return nil end
    for i = 1, #rows do
        local r = rows[i]
        if r.zoneId == zid and (r.faction == fac or r.faction == "Both") then
            return r, zid, data
        end
    end
    return nil, zid, data
end

local function ZoneHasClassTrainer(ctx)
    return CurrentTrainerZone(ctx) ~= nil
end

local function MarkTrainerMap(uiMapId, x, y)
    if not (uiMapId and x and y) then return false end
    if C_Map and C_Map.SetUserWaypoint and _G.CreateVector2D
        and (not C_Map.CanSetUserWaypointOnMap or pcall(C_Map.CanSetUserWaypointOnMap, uiMapId)) then
        local pt = { uiMapID = uiMapId, position = _G.CreateVector2D(x / 100, y / 100) }
        pcall(C_Map.SetUserWaypoint, pt)
        if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
            pcall(C_SuperTrack.SetSuperTrackedUserWaypoint, false)
        end
    end
    ns.OpenWorldMapSafe(uiMapId)
    return true
end

local function PSpell(ctx)
    local c = CFG()
    if not c.spell then return nil end
    local ST = ns.SpellTraining
    if not (ST and ST.Rows) then return nil end
    local ok, g, lv = pcall(ST.Rows)
    if not ok or type(g) ~= "table" or type(g.available) ~= "table" then return nil end
    local inCity = (CITIES[ctx.zone] or CITIES[ctx.sub]) and true or false
    local trainerRow, trainerZid, trainerData = CurrentTrainerZone(ctx)
    local inTrainerZone = trainerRow ~= nil
    local avail = (inCity and inTrainerZone) and g.available or {}
    local tUi, tx, ty
    if trainerRow and trainerData and trainerZid then
        tUi = trainerData.zones[trainerZid]
        tx, ty = trainerRow.x, trainerRow.y
    end
    local disc, discTip
    if ns.TrainerDiscount and ns.TrainerDiscount.Hint then
        local ok, r, t = pcall(ns.TrainerDiscount.Hint)
        if ok then disc, discTip = r, t end
    end
    local list, n = {}, 0
    for i = 1, #avail do
        local row = avail[i]
        if type(row) == "table" and row.id then
            local base = row.base or row.id
            local key = ItemKey("spell", base)
            if not Z.IsIgnored(key) then
                n = n + 1
                list[n] = {
                    id = row.id, base = base, ikey = key,
                    name = row.name or "", icon = row.icon,
                    learn = row.learn, rank = row.rank, tab = row.tab,
                    disc = disc, discTip = discTip or (tUi and L["点击：在地图上标记该训练师"] or nil),
                    jumpTip = tUi and L["点击：在地图上标记该训练师"] or nil,
                    jump = (tUi and tx and ty) and function()
                        return MarkTrainerMap(tUi, tx, ty)
                    end or nil,
                }
            end
        end
    end
    if n == 0 then return nil end
    local names, limit = {}, (n > 3 and 3 or n)
    for i = 1, limit do
        local nm = list[i].name
        if nm and nm ~= "" then names[#names + 1] = nm end
    end
    local text
    if #names > 0 then
        text = table.concat(names, " · ")
        if n > limit then text = text .. string.format(L[" 等 %d 个"], n) end
    else
        text = string.format(L["%d 个技能可学"], n)
    end
    return {
        kind = "spell", n = n, keys = {}, list = list,
        title = L["训练 · 技能"],
        text = text,
    }
end

local function PLearn(ctx)
    local c = CFG()
    if not c.spell then return nil end
    local ST = ns.SpellTraining
    if not (ST and ST.Rows) then return nil end
    local ok, g, lv = pcall(ST.Rows)
    if not ok or type(g) ~= "table" then return nil end
    local inTrainerZone = ZoneHasClassTrainer(ctx)
    local DG = ns.DungeonDG
    local list, n, nBook, nQuest = {}, 0, 0, 0
    local function put(row, src, q)
        if src == "quest" and q and q.qid then
            local done = false
            if DG and DG.QuestDone then
                done = (DG.QuestDone(q.qid) == true)
            elseif C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
                local cok, v = pcall(C_QuestLog.IsQuestFlaggedCompleted, q.qid)
                done = (cok and v == true)
            end
            if done then return end
        end
        local base = row.base or row.id
        local key = ItemKey("spell", base)
        if Z.IsIgnored(key) then return end
        n = n + 1
        local it = {
            id = row.id, base = base, ikey = key, ikind = "spell",
            name = row.name or "", icon = row.icon,
            learn = row.learn, rank = row.rank,
        }
        if src == "quest" then
            nQuest = nQuest + 1
            it.sub = L["任务获得"]
            if q and q.name and q.name ~= "" then
                local qn = ns.TR(q.name)
                -- 子插件的任务名是简体，繁中客户端优先用客户端自己的任务名
                if DF_Locale() == "zhTW" and q.qid and DG and DG.QuestName then
                    local v, ok = DG.QuestName(q.qid)
                    if ok then qn = v end
                end
                it.sub = it.sub .. " · " .. qn
            end
            it.badge = (DG and DG.Q_BADGE_PRE_BG) and { t = L["任务"], col = DG.Q_BADGE_PRE_BG } or nil
            it.mapID = q and q.uiMapId or nil
            it.x = q and q.x or nil
            it.y = q and q.y or nil
        elseif src == "misc" then
            it.sub = L["其他途径"]
            it.badge = (DG and DG.Q_BADGE_IN_BG) and { t = L["其他"], col = DG.Q_BADGE_IN_BG } or nil
        else
            nBook = nBook + 1
            local nm = row.book and ItemName(row.book) or nil
            it.sub = nm and nm or L["书"]
            it.badge = (DG and DG.Q_BADGE_IN_BG) and { t = L["书"], col = DG.Q_BADGE_IN_BG } or nil
        end
        list[n] = it
    end
    for i = 1, #(g.quest or {}) do
        local row = g.quest[i]
        if type(row) == "table" and row.id then
            local q = row.quest
            local nearSource = q and q.uiMapId and q.uiMapId == ctx.mapID
            if (inTrainerZone or nearSource) and not (lv and q and q.lv and q.lv > lv) then
                put(row, "quest", q)
            end
        end
    end
    if inTrainerZone then
        for i = 1, #(g.learn or {}) do
            local row = g.learn[i]
            if type(row) == "table" and row.id then put(row, row.src or "book", nil) end
        end
    end
    if n == 0 then return nil end
    local names, limit = {}, (n > 3 and 3 or n)
    for i = 1, limit do
        local nm = list[i].name
        if nm and nm ~= "" then names[#names + 1] = nm end
    end
    local text
    if #names > 0 then
        text = table.concat(names, " · ")
        if n > limit then text = text .. string.format(L[" 等 %d 个"], n) end
    else
        text = string.format(L["%d 个技能可学"], n)
    end
    local title
    if nBook > 0 and nQuest > 0 then
        title = L["学习 · 书 / 任务"]
    elseif nBook > 0 then
        title = L["学习 · 书"]
    elseif nQuest > 0 then
        title = L["学习 · 任务"]
    else
        title = L["学习 · 其他途径"]
    end
    return {
        kind = "learn", n = n, keys = {}, list = list,
        title = title,
        text = text,
    }
end

local function ZoneHasWeaponTrainer(ctx, data)
    if not (data and data.skills and data.zones) then return false, nil end
    local cls = UnitClass and select(2, UnitClass("player")) or nil
    local fac = UnitFactionGroup and select(1, UnitFactionGroup("player")) or nil
    if not (cls and fac) then return false, nil end
    local wm = ns.WeaponMasters
    local availIds = nil
    if wm and wm.Rows then
        local okR, groups = pcall(wm.Rows)
        if okR and type(groups) == "table" then
            availIds = {}
            local av = groups.available or {}
            for i = 1, #av do
                local row = av[i]
                if type(row) == "table" and row.id then availIds[row.id] = true end
            end
        end
    end
    local zid = nil
    for z, ui in pairs(data.zones) do
        if ui == ctx.mapID then zid = z break end
    end
    if not zid and ctx.mapID and C_Map and C_Map.GetMapInfo then
        local ok, mi = pcall(C_Map.GetMapInfo, ctx.mapID)
        if ok and mi and mi.parentMapID then
            for z, ui in pairs(data.zones) do
                if ui == mi.parentMapID then zid = z break end
            end
        end
    end
    if not zid then return false, nil end
    local order = data.order or {}
    for i = 1, #order do
        local id = order[i]
        local sk = data.skills[id]
        if sk and sk.classes and sk.classes[cls] and (availIds == nil or availIds[id]) then
            local trs = sk.trainers or {}
            for j = 1, #trs do
                local tr = trs[j]
                if tr.zoneId == zid and tr.faction == fac then return true, zid end
            end
        end
    end
    return false, zid
end

local function PWeapon(ctx)
    local c = CFG()
    if not c.weapon then return nil end
    local wm = ns.WeaponMasters
    if not (wm and wm.Rows) then return nil end
    local okR, groups = pcall(wm.Rows)
    if not okR or type(groups) ~= "table" then return nil end
    local avail = groups.available
    if type(avail) ~= "table" or #avail == 0 then return nil end
    local data = ns.WeaponTraining
    local here, zid = ZoneHasWeaponTrainer(ctx, data)
    if not here then return nil end
    local fac = UnitFactionGroup and UnitFactionGroup("player") or nil
    local list, n = {}, 0
    for i = 1, #avail do
        local row = avail[i]
        if type(row) == "table" and row.id then
            local key = ItemKey("weapon", row.id)
            if not Z.IsIgnored(key) then
                local loc
                if fac then
                    local sk = data and data.skills and data.skills[row.id] or nil
                    local trs = sk and sk.trainers or {}
                    for j = 1, #trs do
                        local tr = trs[j]
                        if tr.zoneId == zid and tr.faction == fac and tr.npc and tr.x and tr.y then
                            local ui = data.zones and data.zones[tr.zoneId]
                            if ui and (ui == ctx.mapID or ui == (data.zones and data.zones[zid])) then
                                loc = { name = tr.name, x = tr.x, y = tr.y, uiMapId = ui }
                                break
                            end
                        end
                    end
                end
                if loc then
                local sub = (loc and loc.name) and string.format(L["训练师：%s"], loc.name) or ""
                n = n + 1
                list[n] = {
                    id = row.id, base = row.id, ikey = key, ikind = "weapon",
                    name = row.name or "", icon = row.icon,
                    sub = sub,
                    discTip = L["点击：在地图上标记该训练师"],
                    trainX = loc and loc.x or nil,
                    trainY = loc and loc.y or nil,
                    trainUi = loc and loc.uiMapId or nil,
                    jumpTip = L["点击：在地图上标记该训练师"],
                    jump = function()
                        return MarkTrainerMap(loc and loc.uiMapId, loc and loc.x, loc and loc.y)
                    end,
                }
                end
            end
        end
    end
    if n == 0 then return nil end
    local names, limit = {}, (n > 3 and 3 or n)
    for i = 1, limit do
        local nm = list[i].name
        if nm and nm ~= "" then names[#names + 1] = nm end
    end
    local text
    if #names > 0 then
        text = table.concat(names, " · ")
        if n > limit then text = text .. string.format(L[" 等 %d 个"], n) end
    else
        text = string.format(L["%d 个武器技能可学"], n)
    end
    return {
        kind = "weapon", n = n, keys = {}, list = list,
        title = L["训练 · 武器技能"],
        text = text,
    }
end

local KEY_ITEMS = {
    { "shadowfang_keep", { 276561, 275989 },
      L["达拉然隐藏 BOSS 激活物品"],
      L["阿鲁高书桌上拾取；带到银松森林 63.4, 64.3 换得召唤用书，用于召唤达拉然隐藏 BOSS"] },
}

local function OwnAny(ids)
    for i = 1, #ids do
        if OwnItem(ids[i]) then return true end
    end
    return false
end

local ARGENT_FACTION = 529
local ARGENT = {
    base = 12846,
    upgrades = { 13209, 19812 },
    ids = { 13209, 19812, 12846 },
    names = {},
}
local argentEventAt = 0

function ARGENT.IsId(id)
    for i = 1, #ARGENT.ids do
        if ARGENT.ids[i] == id then return true end
    end
    return false
end

function ARGENT.IsUpgrade(id)
    for i = 1, #ARGENT.upgrades do
        if ARGENT.upgrades[i] == id then return true end
    end
    return false
end

local function ArgentExalted()
    if C_Reputation and C_Reputation.GetFactionDataByID then
        local ok, d = pcall(C_Reputation.GetFactionDataByID, ARGENT_FACTION)
        if ok and type(d) == "table" and type(d.reaction) == "number" then
            return d.reaction >= 8
        end
    end
    if type(GetFactionInfoByID) == "function" then
        local ok, _, _, standing = pcall(GetFactionInfoByID, ARGENT_FACTION)
        if ok and type(standing) == "number" then return standing >= 8 end
    end
    return false
end

local AD_DUNGEON_SLUGS = { stratholme_main = true, stratholme_service = true, scholomance = true }
local AD_FIELD_ZONES = { ["东瘟疫之地"] = true, ["西瘟疫之地"] = true, ["東瘟疫之地"] = true, ["Eastern Plaguelands"] = true, ["Western Plaguelands"] = true }
-- 1422 西瘟疫之地、1423 东瘟疫之地：再按 uiMapID 取客户端自己的地图名，不受语言写法影响
if C_Map and C_Map.GetMapInfo then
    for _, id in ipairs({ 1422, 1423 }) do
        local ok, mi = pcall(C_Map.GetMapInfo, id)
        if ok and type(mi) == "table" and type(mi.name) == "string" and mi.name ~= "" then
            AD_FIELD_ZONES[mi.name] = true
        end
    end
end

local function NameHasAD(name)
    if type(name) ~= "string" then return false end
    return (string.find(name, "斯坦索姆", 1, true) ~= nil)
        or (string.find(name, "通灵学院", 1, true) ~= nil)
        or (string.find(name, "Stratholme", 1, true) ~= nil)
        or (string.find(name, "Scholomance", 1, true) ~= nil)
end

local function InArgentArea(ctx)
    local cands = { ctx and ctx.zone, GetZoneText and GetZoneText() or nil, GetRealZoneText and GetRealZoneText() or nil }
    for i = 1, #cands do
        local z = cands[i]
        if AD_FIELD_ZONES[z] then return true end
        if NameHasAD(z) then return true end
    end
    local slugs = CurInstSlugs()
    if type(slugs) == "table" then
        for i = 1, #slugs do
            if AD_DUNGEON_SLUGS[slugs[i]] then return true end
        end
    end
    return false
end

local function ArgentOn()
    if type(GetInventoryItemID) ~= "function" then return false end
    for _, s in ipairs({ 13, 14 }) do
        local ok, v = pcall(GetInventoryItemID, "player", s)
        if ok and ARGENT.IsId(v) then return true end
    end
    return false
end

local function ArgentTrinketName(id)
    id = id or ARGENT.base
    local cached = ARGENT.names[id]
    if cached then return cached end
    local DG = DGRef()
    if DG and DG.ItemName then
        local ok, nm = pcall(DG.ItemName, id)
        if ok and type(nm) == "string" and nm ~= "" and nm ~= L["暂时没有客户端数据"] then
            ARGENT.names[id] = nm
            return nm
        end
    end
    if C_Item and C_Item.GetItemNameByID then
        local ok, nm = pcall(C_Item.GetItemNameByID, id)
        if ok and type(nm) == "string" and nm ~= "" then
            ARGENT.names[id] = nm
            return nm
        end
    end
    AskName(id)
    if id == 13209 then return L["黎明之印"] end
    if id == 19812 then return L["黎明符文"] end
    return L["银色黎明委任徽章"]
end

local function PKeyItem(ctx)
    local c = CFG()
    if c.keyitem == false then return nil end
    local slugs = CurInstSlugs()
    local here = {}
    if slugs then
        for i = 1, #slugs do here[slugs[i]] = true end
    end
    local list, n = {}, 0
    for i = 1, #KEY_ITEMS do
        local e = KEY_ITEMS[i]
        local ids = e[2]
        local iid = ids[1]
        if e[1] and here[e[1]] and not OwnAny(ids) and not Z.IsIgnored(ItemKey("collect", iid)) then
            n = n + 1
            list[n] = {
                id = iid, base = iid, ikey = ItemKey("collect", iid), ikind = "collect",
                name = ItemName(iid), icon = ItemIcon(iid),
                sub = e[3], desc = e[4],
                jump = function()
                    if ns.ShowDungeonDetail then
                        pcall(ns.ShowDungeonDetail, e[1])
                        return true
                    end
                    return false
                end,
                jumpTip = L["点击打开副本详情"],
            }
        end
    end
    if n == 0 then return nil end
    return {
        kind = "keyitem", n = n, keys = {}, list = list,
        title = L["副本 · 必备物品"],
        text = string.format(L["还差 %d 件必备物品"], n),
    }
end

Z.Register("collect", PCollect)
Z.Register("turnin", TurnInRows)
Z.Register("quest", PQuest)
Z.Register("keyitem", PKeyItem)
Z.Register("spell", PSpell)
Z.Register("learn", PLearn)
Z.Register("weapon", PWeapon)

local function CDClassHex(cls)
    local c = cls and RAID_CLASS_COLORS and RAID_CLASS_COLORS[cls]
    if not c then return nil end
    return _G.DF_NS.VisualComp.Hex6(c.r or 1, c.g or 1, c.b or 1)
end

local function CDReadyLine(nm, cls)
    local hex = CDClassHex(cls)
    if hex and nm and nm ~= "" then nm = "|cff" .. hex .. nm .. "|r" end
    return nm .. " " .. L["CD就绪了"]
end

local function PProfCD(ctx)
    local c = CFG()
    if c.profcd == false then return nil end
    local api = (type(ns.EnsureProfAPI) == "function" and ns.EnsureProfAPI()) or (type(ns.ProfAPI) == "table" and ns.ProfAPI) or nil
    if not (type(api) == "table" and type(api.ActiveCooldownAlerts) == "function") then return nil end
    local ok, list = pcall(api.ActiveCooldownAlerts)
    if not ok or type(list) ~= "table" or #list == 0 then return nil end
    if _G.ProfessionsFrame and not ns.__profCdFrameHooked and type(hooksecurefunc) == "function" then
        ns.__profCdFrameHooked = true
        pcall(hooksecurefunc, _G.ProfessionsFrame, "Show", function() Z.ScheduleSoft(0.1, true) end)
        pcall(hooksecurefunc, _G.ProfessionsFrame, "Hide", function() Z.ScheduleSoft(0.1, true) end)
    end
    local items, names = {}, {}
    for i = 1, #list do
        local e = list[i]
        local ign = Z.IsIgnored(ItemKey("profcd", e.spell))
        if not ign and e.item then ign = Z.IsIgnored(ItemKey("profcd", e.item)) end
        if not ign then
            local nm = e.name or L["冷却配方"]
            names[#names + 1] = nm
            local slug = e.slug
            local byc = e.byc
            local lines = {}
            if type(byc) == "table" and #byc > 0 then
                for j = 1, #byc do
                    local ch = byc[j]
                    lines[#lines + 1] = CDReadyLine(ch and ch.name or "", ch and ch.cls)
                end
            else
                local by = e.by
                if type(by) == "table" and #by > 0 then
                    for j = 1, #by do lines[#lines + 1] = CDReadyLine(by[j], nil) end
                else
                    lines[#lines + 1] = L["可再做"]
                end
            end
            local function profcdOpen()
                if ns.OpenPage then pcall(ns.OpenPage, "Professions") end
                local a = (type(ns.EnsureProfAPI) == "function" and ns.EnsureProfAPI()) or ns.ProfAPI
                if a and slug and a.Show then pcall(a.Show, slug, "overview", "mgr") end
                return true
            end
            local canDo = e.mine == true
            local panelOn = type(api.CraftPanelShown) == "function" and api.CraftPanelShown() or false
            local curSlug = type(api.CraftPanelSlug) == "function" and api.CraftPanelSlug() or nil
            local onThis = panelOn and (curSlug == nil or curSlug == slug)
            local actLabel, actTip
            if onThis then
                actLabel = L["点击制作"]
                actTip = string.format(L["左键点击制作「%s」"], nm)
            elseif canDo then
                actLabel = L["点击打开专业"]
                actTip = string.format(L["左键点击打开专业并定位「%s」"], nm)
            end
            items[#items + 1] = {
                id = e.item or e.spell, base = e.item or e.spell,
                ikey = ItemKey("profcd", e.spell), ikind = "profcd",
                name = nm,
                icon = e.item and ItemIcon(e.item) or nil,
                sub = table.concat(lines, "\n"),
                desc = L["专业冷却"],
                actLabel = actLabel,
                actTip = actTip,
                onItemClick = function(btn)
                    local a = (type(ns.EnsureProfAPI) == "function" and ns.EnsureProfAPI()) or (type(ns.ProfAPI) == "table" and ns.ProfAPI) or nil
                    if btn == "LeftButton" and a and type(a.CraftNow) == "function" then
                        local okC, did = pcall(a.CraftNow, e.spell)
                        Z.ScheduleSoft(0.3, true)
                        if okC and did then return true end
                    end
                    return profcdOpen()
                end,
                jump = profcdOpen,
                jumpTip = L["点击打开专业页"],
            }
        end
    end
    if #items == 0 then return nil end
    return {
        kind = "profcd", n = #items, keys = {}, list = items,
        title = L["专业 · 冷却可做"],
        text = table.concat(names, " · "),
    }
end
Z.Register("profcd", PProfCD)

local LEGACY_CD_SPELL = 1225469
local LEGACY_TREE_ID = 1187
local LEGACY_NODE_110284 = 110284
local legacySpellName, legacySpellIcon

local function ResolveLegacySpellName()
    if legacySpellName then return legacySpellName end
    local f = C_Spell and C_Spell.GetSpellInfo
    if type(f) == "function" then
        local ok, si = pcall(f, LEGACY_CD_SPELL)
        if ok and type(si) == "table" and si.name and si.name ~= "" then
            legacySpellName = si.name
            if si.iconID and si.iconID ~= 0 then legacySpellIcon = si.iconID end
        end
    end
    if not legacySpellName then
        local f2 = C_Spell and C_Spell.GetSpellName
        if type(f2) == "function" then
            local ok, nm = pcall(f2, LEGACY_CD_SPELL)
            if ok and type(nm) == "string" and nm ~= "" then legacySpellName = nm end
        end
    end
    if not legacySpellName then
        legacySpellName = "Spell #" .. tostring(LEGACY_CD_SPELL)
    end
    return legacySpellName
end

local function ResolveLegacySpellIcon()
    ResolveLegacySpellName()
    if legacySpellIcon then return legacySpellIcon end
    local f = C_Spell and C_Spell.GetSpellTexture
    if type(f) == "function" then
        local ok, tex = pcall(f, LEGACY_CD_SPELL)
        if ok and tex then legacySpellIcon = tex return tex end
    end
    return 133740
end

local function legacyLearned()
    local ct = C_Traits
    if type(ct) == "table" then
        if type(ct.GetConfigIDByTreeID) == "function" and type(ct.GetNodeInfo) == "function" then
            local okCfg, cid = pcall(ct.GetConfigIDByTreeID, LEGACY_TREE_ID)
            if okCfg and type(cid) == "number" and cid > 0 then
                local okNode, info = pcall(ct.GetNodeInfo, cid, LEGACY_NODE_110284)
                if okNode and type(info) == "table" then
                    local r = tonumber(info.ranksPurchased) or tonumber(info.currentRank) or tonumber(info.activeRank)
                    if r and r > 0 then return true end
                end
            end
        end
        if type(ct.GetConfigsByType) == "function" and type(ct.GetNodeInfo) == "function" then
            local list = ({ pcall(ct.GetConfigsByType, 3) })[2]
            if type(list) == "table" then
                for i = 1, #list do
                    local cid = list[i]
                    if type(cid) == "number" and cid > 0 then
                        local okNode, info = pcall(ct.GetNodeInfo, cid, LEGACY_NODE_110284)
                        if okNode and type(info) == "table" then
                            local r = tonumber(info.ranksPurchased) or tonumber(info.currentRank) or tonumber(info.activeRank)
                            if r and r > 0 then return true end
                        end
                    end
                end
            end
        end
    end
    for _, fn in ipairs({ C_SpellBook and C_SpellBook.IsSpellKnown, IsSpellKnown, IsPlayerSpell, C_Spell and C_Spell.IsSpellKnown }) do
        if type(fn) == "function" then
            local ok, v = pcall(fn, LEGACY_CD_SPELL)
            if ok and v == true then return true end
        end
    end
    return false
end

local LEGACY_WARN_DEFAULT = 30

local function legacyWatch()
    local api = (type(ns.EnsureProfAPI) == "function" and ns.EnsureProfAPI()) or (type(ns.ProfAPI) == "table" and ns.ProfAPI) or nil
    if type(api) == "table" and type(api.GetDelegate) == "function" then
        local ok, d = pcall(api.GetDelegate, "cdwatch")
        if ok and type(d) == "table" then return d end
    end
    return nil
end

local function legacyCfgMin()
    local c = CFG()
    local v = tonumber(c.legacyWarnMin)
    if v == nil or v < 0 then v = LEGACY_WARN_DEFAULT end
    return math.floor(v)
end

local function legacyCastName()
    local nm = ResolveLegacySpellName()
    if type(nm) ~= "string" or nm == "" or nm:find("^Spell #", 1, true) then
        return tostring(LEGACY_CD_SPELL)
    end
    return nm
end

local function legacyAskRemove(spell, key, name)
    local d = legacyWatch()
    if not (d and type(d.RemoveChar) == "function") then return false end
    local function doRemove()
        local d2 = legacyWatch()
        if d2 and type(d2.RemoveChar) == "function" then d2.RemoveChar(spell, key) end
        if ns.ZoneOrb and type(ns.ZoneOrb.Refresh) == "function" then pcall(ns.ZoneOrb.Refresh) end
    end
    if type(StaticPopupDialogs) == "table" and type(StaticPopup_Show) == "function" then
        StaticPopupDialogs.DF_LEGACY_CD_REMOVE = StaticPopupDialogs.DF_LEGACY_CD_REMOVE or {
            text = L["从潜心研究中删除角色「%s」？只删除这一条记录，该角色再次登录扫描后会重新出现。"],
            button1 = L["删除"], button2 = L["取消"],
            OnAccept = function(self, data)
                if type(data) == "table" and type(data.act) == "function" then data.act() end
            end,
            timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
        }
        StaticPopup_Show("DF_LEGACY_CD_REMOVE", tostring(name or tostring(key)), nil, { act = doRemove })
        return true
    end
    doRemove()
    return true
end

local function PLegacyCD(ctx)
    local c = CFG()
    if c.legacycd == false then return nil end
    local key = ItemKey("legacycd", LEGACY_CD_SPELL)
    if Z.IsIgnored(key) then return nil end
    local d = legacyWatch()
    if not d or type(d.LegacyAlert) ~= "function" then return nil end
    local warnMin = legacyCfgMin()
    local okA, left, state = pcall(d.LegacyAlert, warnMin)
    if not okA or state == nil then return nil end
    if state ~= "ready" and state ~= "soon" then return nil end
    if type(d.LegacyChars) ~= "function" then return nil end
    local okC, chars = pcall(d.LegacyChars)
    if not okC or type(chars) ~= "table" or #chars == 0 then return nil end
    local nm = ResolveLegacySpellName()
    local ic = ResolveLegacySpellIcon()
    local castName = legacyCastName()
    local list, seen = {}, {}
    for i = 1, #chars do
        local ch = chars[i]
        if type(ch) == "table" and type(ch.key) == "string" and ch.key ~= "" and not seen[ch.key] then
            seen[ch.key] = true
            local name = tostring(ch.name or ch.key)
            local hex = CDClassHex(ch.cls)
            local nameCol = hex and ("|cff" .. hex .. name .. "|r") or name
            local ready = ch.free == true
            local row = {
                id = LEGACY_CD_SPELL, base = LEGACY_CD_SPELL,
                ikey = key, ikind = "legacycd",
                name = nameCol, icon = ic,
                sub = ready and L["可做"] or string.format(L["剩余 %s"], tostring(ch.text or "")),
                desc = "",
                note = ch.cur and L["当前"] or nil,
                charKey = ch.key,
                tipHint = L["点行尾 × 可删除该角色"],
                del = {
                    title = L["删除角色"],
                    desc = L["从潜心研究中删除该角色（只删除这一条记录）"],
                    act = function() legacyAskRemove(LEGACY_CD_SPELL, ch.key, name) end,
                },
            }
            if ch.cur and ready then
                row.actLabel = L["使用"]
                row.actTip = string.format(L["左键施放「%s」"], nm)
                row.useMacro = "/cast " .. castName
            elseif ready then
                row.actLabel = L["可做"]
            end
            list[#list + 1] = row
        end
    end
    if #list == 0 then return nil end
    return {
        kind = "legacycd", n = #list, keys = {}, list = list,
        title = L["传承 · 潜心研究"],
        text = nm,
        cntText = string.format(L["%d 个角色"], #list),
    }
end
Z.Register("legacycd", PLegacyCD)

local WELL_FED_SPELL = 19705
local WELL_FED_SPELL_ALT = 1294007
local wellFedName = nil

local function ResolveWellFedName()
    if wellFedName then return wellFedName end
    local f = C_Spell and C_Spell.GetSpellInfo
    if f then
        local ids = { WELL_FED_SPELL, WELL_FED_SPELL_ALT }
        for i = 1, #ids do
            local ok, si = pcall(f, ids[i])
            if ok and type(si) == "table" and si.name and si.name ~= "" then
                wellFedName = si.name
                break
            end
        end
    end
    return wellFedName
end

local function WellFedIcon()
    local f = C_Spell and C_Spell.GetSpellInfo
    if f then
        local ok, si = pcall(f, WELL_FED_SPELL)
        if ok and type(si) == "table" and si.iconID then return si.iconID end
    end
    return "Interface\\Icons\\INV_Misc_Food_01"
end

local function Sealed(v)
    if type(issecretvalue) ~= "function" then return false end
    local ok, s = pcall(issecretvalue, v)
    return ok and s == true
end

local TALENT_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"

local function TalentCount()
    local CT = _G.C_ClassTalents
    if type(CT) ~= "table" or type(CT.HasUnspentTalentPoints) ~= "function" then return nil end
    local ok, has, classPt, specPt = pcall(CT.HasUnspentTalentPoints)
    if not ok or Sealed(has) then return nil end
    local n = 0
    if not Sealed(classPt) and type(classPt) == "number" then n = n + classPt end
    if not Sealed(specPt) and type(specPt) == "number" then n = n + specPt end
    if type(CT.HasUnspentHeroTalentPoints) == "function" then
        local ok2, _, heroPt = pcall(CT.HasUnspentHeroTalentPoints)
        if ok2 and not Sealed(heroPt) and type(heroPt) == "number" then n = n + heroPt end
    end
    if n > 0 then return n end
    if has == true then return -1 end
    return nil
end

local function TalentIcon()
    local CSI = _G.C_SpecializationInfo
    if type(CSI) == "table"
        and type(CSI.GetSpecialization) == "function"
        and type(CSI.GetSpecializationInfo) == "function" then
        local ok, idx = pcall(CSI.GetSpecialization)
        if ok and not Sealed(idx) and type(idx) == "number" and idx > 0 then
            local ok2, _, _, _, icon = pcall(CSI.GetSpecializationInfo, idx)
            if ok2 and icon then return icon end
        end
    end
    return TALENT_ICON
end

local function PTalent()
    local c = CFG()
    if c.talent == false then return nil end
    local key = ItemKey("talent", "talent")
    if Z.IsIgnored(key) then return nil end
    local n = TalentCount()
    if not n then return nil end
    local sub
    if n > 0 then
        sub = string.format(L["有 %d 点还没有分配"], n)
    else
        sub = L["有天赋点还没有分配"]
    end
    return {
        kind = "talent", n = 1, keys = {}, title = L["天赋"],
        list = {
            {
                id = "talent", base = "talent", ikey = key, ikind = "talent",
                name = L["天赋点未分配"],
                sub = sub,
                desc = L["在天赋界面把点数用掉，角色会更强"],
                icon = TalentIcon(),
                jumpTip = L["点击打开天赋界面"],
            },
        },
    }
end

Z.Register("talent", PTalent)

local function HasWellFed()
    local name = ResolveWellFedName()
    if not (C_UnitAuras and C_UnitAuras.GetAuraDataByIndex) then return false end
    for i = 1, 40 do
        local ok, a = pcall(C_UnitAuras.GetAuraDataByIndex, "player", i, "HELPFUL")
        if not ok then return false end
        if not a then break end
        if not Sealed(a.spellId) and (a.spellId == WELL_FED_SPELL or a.spellId == WELL_FED_SPELL_ALT) then return true end
        if name and not Sealed(a.name) and a.name == name then return true end
    end
    return false
end

local foodList, foodListAt = nil, 0

local function ItemInfo(id)
    local f = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if type(f) ~= "function" then return nil end
    return f(id)
end

local function SlotInfo(bag, slot)
    local f = C_Container and C_Container.GetContainerItemInfo
    if type(f) == "function" then
        local ok, info = pcall(f, bag, slot)
        if ok and type(info) == "table" then
            return tonumber(info.stackCount) or 1, info.iconFileID or info.icon
        end
    end
    return 1, nil
end

local function FoodList()
    local now = (GetTime and GetTime()) or 0
    if foodList and (now - foodListAt) < 2 then return foodList end
    foodListAt = now
    foodList = {}
    local drink, foodSpell
    if type(C_Spell) == "table" and type(C_Spell.GetSpellName) == "function" then
        local ok, n = pcall(C_Spell.GetSpellName, 430)
        if ok then drink = n end
        local ok2, n2 = pcall(C_Spell.GetSpellName, 433)
        if ok2 then foodSpell = n2 end
    end
    local seen = {}
    local function considerFood(id, cnt, sic)
        if not id then return end
        local nm, _, _, ilvl, _, _, _, _, _, tex, _, cid, scid = ItemInfo(id)
        if cid == 0 and scid == 5 then
            local ok2, sn = pcall(C_Item.GetItemSpell, id)
            if not (ok2 and drink and sn == drink) then
                local e = seen[id]
                if e then
                    e.count = e.count + cnt
                else
                    e = { id = id, name = nm or tostring(id), ilvl = tonumber(ilvl) or 0,
                          count = cnt, icon = sic or tex, meal = (ok2 and foodSpell and sn == foodSpell) and true or false }
                    seen[id] = e
                    foodList[#foodList + 1] = e
                end
            end
        end
    end
    local BCa = ns.BagCache
    if BCa and type(BCa.Slots) == "function" then
        local okS, snap = pcall(BCa.Slots)
        if okS and type(snap) == "table" and type(snap.list) == "table" then
            local maxB = (type(NUM_BAG_SLOTS) == "number" and NUM_BAG_SLOTS) or 4
            for _, it in ipairs(snap.list) do
                if it.bag <= maxB then considerFood(it.itemID, it.count or 1, it.icon) end
            end
            table.sort(foodList, function(a, b)
                if a.meal ~= b.meal then return a.meal end
                if a.ilvl ~= b.ilvl then return a.ilvl > b.ilvl end
                return a.id < b.id
            end)
            return foodList
        end
    end
    if type(C_Container) ~= "table" or type(C_Container.GetContainerItemID) ~= "function" then return foodList end
    local bags = (type(NUM_BAG_SLOTS) == "number" and NUM_BAG_SLOTS) or 4
    for bag = 0, bags do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            local id = C_Container.GetContainerItemID(bag, slot)
            if id then
                local cnt, sic = SlotInfo(bag, slot)
                considerFood(id, cnt, sic)
            end
        end
    end
    table.sort(foodList, function(a, b)
        if a.meal ~= b.meal then return a.meal end
        if a.ilvl ~= b.ilvl then return a.ilvl > b.ilvl end
        return a.id < b.id
    end)
    return foodList
end

Z.FoodList = FoodList

local DEFAULT_FOOD_ITEM = 6890

local function PreferredFood()
    local list = FoodList()
    local want = tonumber(CFG().preferFood) or 0
    if want > 0 then
        for i = 1, #list do if list[i].id == want then return list[i] end end
        return list[1]
    end
    for i = 1, #list do if list[i].id == DEFAULT_FOOD_ITEM then return list[i] end end
    return list[1]
end

local function FoodRow(c)
    if not c.food then return nil end
    if Z.IsIgnored(ItemKey("food", WELL_FED_SPELL)) then return nil end
    if type(IsResting) == "function" then
        local ok, rest = pcall(IsResting)
        if ok and rest == true then return nil end
    end
    if HasWellFed() then return nil end
    local f = PreferredFood()
    local sub = L["缺少进食充分"]
    local actTip, actLabel
    if f then
        sub = string.format(L["吃「%s」×%d"], f.name, f.count)
        actTip = string.format(L["左键吃「%s」，右键换一种"], f.name)
        actLabel = L["使用"]
    else
        actTip = L["背包里没有食物"]
    end
    return {
        id = WELL_FED_SPELL, base = WELL_FED_SPELL,
        ikey = ItemKey("food", WELL_FED_SPELL), ikind = "food",
        name = L["食物"],
        note = L["5%经验"],
        icon = WellFedIcon(),
        sub = sub,
        desc = L["吃任意食物获得进食充分效果，打怪经验 +5%"],
        foodID = f and f.id,
        actLabel = actLabel,
        actTip = actTip,
    }
end

local SLEEP_BAG_ITEM = 211527
local WELL_RESTED_SPELL = 429959
local wellRestedName = nil
local worldAt = nil

local function ResolveWellRestedName()
    if wellRestedName then return wellRestedName end
    local f = C_Spell and C_Spell.GetSpellInfo
    if f then
        local ok, si = pcall(f, WELL_RESTED_SPELL)
        if ok and type(si) == "table" and si.name and si.name ~= "" then
            wellRestedName = si.name
        end
    end
    return wellRestedName
end

local function WellRestedState()
    local name = ResolveWellRestedName()
    local now = (GetTime and GetTime()) or 0
    if worldAt == nil then return nil, nil end
    if now > 0 and now - worldAt < 6 then return nil, nil end
    local seen = false
    if not (C_UnitAuras and C_UnitAuras.GetAuraDataByIndex) then return nil, nil end
    for i = 1, 40 do
        local ok, a = pcall(C_UnitAuras.GetAuraDataByIndex, "player", i, "HELPFUL")
        if not ok then return nil, nil end
        if not a then break end
        seen = true
        if (not Sealed(a.spellId) and a.spellId == WELL_RESTED_SPELL)
            or (name and not Sealed(a.name) and a.name == name) then
            local rem = math.huge
            local exp = a.expirationTime
            if not Sealed(exp) and type(exp) == "number" and exp > 0 then
                rem = math.max(0, exp - now)
            end
            return true, rem
        end
    end
    if not seen then return false, nil end
    return false, nil
end

local function SleepBagCdLeft()
    local f = (C_Container and C_Container.GetItemCooldown) or (C_Item and C_Item.GetItemCooldown) or GetItemCooldown
    if not f then return 0 end
    local ok, start, dur, en = pcall(f, SLEEP_BAG_ITEM)
    if not ok or Sealed(start) or Sealed(dur) or Sealed(en) or type(start) ~= "number" or type(dur) ~= "number" or start <= 0 or dur <= 0 or en == 0 or en == false then return 0 end
    local now = (GetTime and GetTime()) or 0
    if start > now then
        if (start - now) > 2147483.648 then
            start = start - 4294967.296
        elseif (start - now) > 60 then
            return 0
        end
    end
    local left = start + dur - now
    if left <= 0 then return 0 end
    if left > dur + 60 then
        local unwrapped = left - 4294967.296
        if unwrapped > 0 and unwrapped <= dur + 60 then
            left = unwrapped
        else
            return 0
        end
    end
    if left > dur then left = dur end
    return left
end

local function SleepBagCdReady()
    return SleepBagCdLeft() <= 0
end

local function SleepBagIcon()
    local f = GetItemIcon
    if f then
        local ok, ic = pcall(f, SLEEP_BAG_ITEM)
        if ok and ic then return ic end
    end
    return 133662
end

local function AtMaxLevel()
    local lv = UnitLevel and UnitLevel("player") or nil
    if type(lv) ~= "number" or lv <= 0 then return false end
    local mx
    if type(GetMaxPlayerLevel) == "function" then
        local ok, v = pcall(GetMaxPlayerLevel)
        if ok and type(v) == "number" and v > 0 then mx = v end
    end
    if not mx then
        local raw = rawget(_G, "MAX_PLAYER_LEVEL")
        if type(raw) == "number" and raw > 0 then mx = raw end
    end
    if not mx then return false end
    return lv >= mx
end

local function InMainCity(ctx)
    if type(ctx) ~= "table" then return false end
    local z, s = ctx.zone, ctx.sub
    if type(z) == "string" and CITIES[z] then return true end
    if type(s) == "string" and CITIES[s] then return true end
    return false
end

local RESTED_WARN = 1800
local restedGen = 0
local function ArmRestedTimer(rem)
    restedGen = restedGen + 1
    if not (rem and rem ~= math.huge and rem > RESTED_WARN) then return end
    if not (type(C_Timer) == "table" and type(C_Timer.After) == "function") then return end
    local my = restedGen
    C_Timer.After(rem - RESTED_WARN + 1, function()
        if my == restedGen then Z.ScheduleSoft(0.1, true) end
    end)
end

local function RestedRow(c, ctx)
    if not c.rested then return nil end
    if AtMaxLevel() then return nil end
    if InMainCity(ctx) then return nil end
    if Z.IsIgnored(ItemKey("rested", SLEEP_BAG_ITEM)) then return nil end
    if not OwnItem(SLEEP_BAG_ITEM) then return nil end
    local buffed, rem = WellRestedState()
    if buffed == nil then return nil end
    ArmRestedTimer(buffed and rem or nil)
    local sub = L["缺少精神饱满"]
    if buffed then
        if rem == nil or rem >= RESTED_WARN then return nil end
        sub = L["精神饱满即将到期"]
    end
    if not SleepBagCdReady() then
        local left = SleepBagCdLeft()
        restedGen = restedGen + 1
        if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
            local my = restedGen
            C_Timer.After(left + 1, function()
                if my == restedGen then Z.ScheduleSoft(0.1, true) end
            end)
        end
        return nil
    end
    return {
        id = SLEEP_BAG_ITEM, base = SLEEP_BAG_ITEM,
        ikey = ItemKey("rested", SLEEP_BAG_ITEM), ikind = "rested",
        name = L["使用舒适的睡袋"], icon = SleepBagIcon(),
        sub = sub,
        desc = L["在睡袋中休息至少一分钟，获得的经验值提高 1%，最多叠加 3 次"],
        useItem = SLEEP_BAG_ITEM,
        actLabel = L["使用"],
        actTip = L["左键铺开睡袋"],
    }
end

local function PBuff(ctx)
    local c = CFG()
    local list = {}
    local fr = FoodRow(c)
    if fr then list[#list + 1] = fr end
    local rr = RestedRow(c, ctx)
    if rr then list[#list + 1] = rr end
    local CW = ns.CampWatch
    if CW and CW.Rows then
        local ok, rows = pcall(CW.Rows)
        if ok and type(rows) == "table" then
            for i = 1, #rows do list[#list + 1] = rows[i] end
        end
    end
    if #list == 0 then return nil end
    return { kind = "buff", n = #list, keys = {}, list = list, title = L["增益"] }
end

Z.Register("buff", PBuff)

local CARROT_ID = 11122
local CT = { slot = nil, orig = nil, id = nil, wait = nil, was = nil }
Z.MountSwap = CT

local function InvID(slot)
    if type(GetInventoryItemID) ~= "function" then return nil end
    local ok, v = pcall(GetInventoryItemID, "player", slot)
    if ok then return v end
    return nil
end

local function CarrotOn()
    return InvID(13) == CARROT_ID or InvID(14) == CARROT_ID
end

local function InInst()
    if type(IsInInstance) ~= "function" then return false end
    local ok, v = pcall(IsInInstance)
    return ok and v == true
end

local function BagFn(k)
    local C = rawget(_G, "C_Container")
    return (type(C) == "table" and C[k]) or rawget(_G, k)
end

local function FindInBags(id)
    local num, get = BagFn("GetContainerNumSlots"), BagFn("GetContainerItemID")
    if not (num and get) then return nil end
    for bag = 0, tonumber(NUM_BAG_SLOTS) or 4 do
        local okN, n = pcall(num, bag)
        if okN then
            for s = 1, tonumber(n) or 0 do
                local ok, v = pcall(get, bag, s)
                if ok and v == id then return bag, s end
            end
        end
    end
end

local function FreeBagSlot()
    local num, get, free = BagFn("GetContainerNumSlots"), BagFn("GetContainerItemID"), BagFn("GetContainerNumFreeSlots")
    if not (num and get and free) then return nil end
    for bag = 0, tonumber(NUM_BAG_SLOTS) or 4 do
        local okF, _, fam = pcall(free, bag)
        if okF and (tonumber(fam) or 0) == 0 then
            local okN, n = pcall(num, bag)
            if okN then
                for s = 1, tonumber(n) or 0 do
                    local ok, v = pcall(get, bag, s)
                    if ok and v == nil then return bag, s end
                end
            end
        end
    end
end

local function TrinketBusy()
    if type(InCombatLockdown) == "function" and InCombatLockdown() then return true end
    if type(UnitAffectingCombat) == "function" then
        local ok, v = pcall(UnitAffectingCombat, "player")
        if ok and v then return true end
    end
    if type(UnitIsDeadOrGhost) == "function" and UnitIsDeadOrGhost("player") then return true end
    if type(CursorHasItem) == "function" and CursorHasItem() then return true end
    local casts = {}
    if type(UnitCastingInfo) == "function" then casts[#casts + 1] = UnitCastingInfo end
    if type(UnitChannelInfo) == "function" then casts[#casts + 1] = UnitChannelInfo end
    for i = 1, #casts do
        local ok, v = pcall(function() return casts[i]("player") ~= nil end)
        if ok and v then return true end
    end
    return false
end

local function TrinketName(id, fallback)
    local DG = DGRef()
    if DG and DG.ItemName then
        local ok, nm = pcall(DG.ItemName, id)
        if ok and type(nm) == "string" and nm ~= "" and nm ~= L["暂时没有客户端数据"] then return nm end
    end
    if C_Item and C_Item.GetItemNameByID then
        local ok, nm = pcall(C_Item.GetItemNameByID, id)
        if ok and type(nm) == "string" and nm ~= "" then return nm end
    end
    return fallback
end

local function CursorHas()
    return type(CursorHasItem) == "function" and CursorHasItem()
end

local function EquipTo(id, slot)
    if not id then return false end
    local pick = BagFn("PickupContainerItem")
    if not (pick and PickupInventoryItem) then return false end
    local bag, s = FindInBags(id)
    if not bag then return false end
    if CursorHas() then return false end
    local ok = pcall(pick, bag, s)
    if not ok or (type(CursorHasItem) == "function" and not CursorHasItem()) then
        if type(ClearCursor) == "function" then pcall(ClearCursor) end
        return false
    end
    local slotOk = pcall(PickupInventoryItem, slot)
    if CursorHas() then pcall(pick, bag, s) end
    if CursorHas() and type(ClearCursor) == "function" then pcall(ClearCursor) end
    return slotOk and not CursorHas()
end

local function CharName()
    local n = (type(UnitName) == "function" and UnitName("player")) or nil
    return n or "?"
end

local function PushCarrotLog(slot, orig)
    local c = CFG()
    if type(c.carrotLog) ~= "table" then c.carrotLog = {} end
    local log = c.carrotLog
    log[#log + 1] = { t = (GetTime and GetTime()) or 0, slot = slot, orig = orig or false, char = CharName() }
    local MAXL = 12
    while #log > MAXL do table.remove(log, 1) end
end

local function LastCarrotLog(slot)
    local c = CFG()
    local log = c.carrotLog
    if type(log) ~= "table" then return nil end
    local who = CharName()
    for i = #log, 1, -1 do
        local e = log[i]
        if type(e) == "table" and e.char == who and (slot == nil or e.slot == slot) and e.orig and e.orig ~= false then
            return e
        end
    end
    return nil
end

local function SwapSay()
    if ns.ZoneOrb and ns.ZoneOrb.SaySwap then pcall(ns.ZoneOrb.SaySwap) end
end

local PickTrinketSlot

local function SaveSwap()
    local c = CFG()
    if CT.slot then
        c.carrotSwap = { CT.slot, CT.orig or false, CT.id }
    else
        c.carrotSwap = nil
    end
end

function CT.DoEquip()
    if TrinketBusy() then CT.wait = true; return false end
    if CarrotOn() then return false end
    if not FindInBags(CARROT_ID) then return false end
    local slot = PickTrinketSlot(Z.ArgentSwap and Z.ArgentSwap.slot, true)
    CT.slot, CT.orig, CT.id = slot, InvID(slot), CARROT_ID
    CT.wait, CT.nextTry, CT.pendingRestore = nil, nil, nil
    CT.armedAt = (GetTime and GetTime()) or 0
    SaveSwap()
    PushCarrotLog(slot, CT.orig)
    EquipTo(CARROT_ID, slot)
    SwapSay()
    Z.ScheduleSoft(0.3, true)
    return true
end

function CT.DoRestore()
    local slot, orig, id = CT.slot, CT.orig, CT.id
    if not slot then return false end
    if TrinketBusy() then CT.wait = true; return false end
    if InvID(slot) ~= id then
        local alt = (slot == 13) and 14 or 13
        if InvID(alt) == id then
            slot = alt
            CT.slot = alt
            SaveSwap()
        else
            CT.wait = true
            return false
        end
    end
    if orig then
        if not FindInBags(orig) then CT.wait = true; return false end
        if not EquipTo(orig, slot) then CT.wait = true; return false end
    else
        local bag, s = FreeBagSlot()
        local pick = BagFn("PickupContainerItem")
        if not (bag and pick and PickupInventoryItem) then CT.wait = true; return false end
        PickupInventoryItem(slot)
        pcall(pick, bag, s)
        if ClearCursor then pcall(ClearCursor) end
    end
    CT.pendingRestore = true
    CT.wait = nil
    CT.nextTry = ((GetTime and GetTime()) or 0) + 0.8
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(0.9, function() pcall(CT.Settle) end)
    end
    Z.ScheduleSoft(0.3, true)
    return true
end

function CT.Settle()
    if not CT.slot or not CT.pendingRestore then return end
    local cur = InvID(CT.slot)
    local done
    if CT.orig ~= nil then
        done = (cur == CT.orig)
    else
        done = (cur == nil and not CarrotOn() and FindInBags(CT.id) ~= nil)
    end
    if done then
        CT.slot, CT.orig, CT.id, CT.wait = nil, nil, nil, nil
        CT.nextTry, CT.armedAt, CT.pendingRestore = nil, nil, nil
        SaveSwap()
        SwapSay()
        Z.ScheduleSoft(0.3, true)
    else
        CT.pendingRestore = nil
        CT.wait = true
    end
end

function CT.Heal()
    if CT.slot then return end
    if not CarrotOn() then return end
    local cslot = (InvID(13) == CARROT_ID and 13) or (InvID(14) == CARROT_ID and 14)
    if not cslot then return end
    local e = LastCarrotLog(cslot)
    if e and e.orig and e.orig ~= false and FindInBags(e.orig) then
        CT.slot, CT.orig, CT.id = cslot, e.orig, CARROT_ID
        SaveSwap()
    end
end

function CT.Sync(force)
    local m = (IsMounted and IsMounted()) and true or false
    if not force and m == CT.was and not CT.wait then return end
    if TrinketBusy() then CT.wait = true; return end
    local now = (GetTime and GetTime()) or 0
    CT.was, CT.wait = m, nil
    if CT.slot then
        local cur = InvID(CT.slot)
        local alt = (CT.slot == 13) and 14 or 13
        if cur == CT.id then
            if InvID(alt) == CT.id then
                CT.slot = alt
                SaveSwap()
            end
        elseif CT.pendingRestore and ((CT.orig ~= nil and cur == CT.orig) or (CT.orig == nil and cur == nil and not CarrotOn() and FindInBags(CT.id) ~= nil)) then
            CT.slot, CT.orig, CT.id, CT.wait = nil, nil, nil, nil
            CT.nextTry, CT.armedAt, CT.pendingRestore = nil, nil, nil
            SaveSwap()
            SwapSay()
        elseif cur ~= nil and not CarrotOn() and FindInBags(CT.id) and (now - (CT.armedAt or -1e9)) > 1.5 then
            CT.slot, CT.orig, CT.id = nil, nil, nil
            CT.nextTry, CT.pendingRestore = nil, nil
            SaveSwap()
        else
            CT.wait = true
        end
    end
    if m then
        if not InInst() and CFG().carrot ~= false and CFG().carrotAuto ~= false and not CT.slot and not CarrotOn() then CT.DoEquip() end
    elseif CT.slot then
        if CT.nextTry and now < CT.nextTry then CT.wait = true; return end
        if not CT.DoRestore() then CT.nextTry = now + 1.5 end
    end
end

function CT.ToggleAuto()
    local c = CFG()
    if c.carrotAuto == false then
        c.carrotAuto = true
        CT.Sync(true)
    else
        c.carrotAuto = false
        if CT.slot then CT.DoRestore() end
    end
    Z.ScheduleSoft(0.2, true)
end

function CT.ToggleMaster()
    local c = CFG()
    if c.carrot == false then
        c.carrot = true
        CT.Sync(true)
    else
        c.carrot = false
        if CT.slot then CT.DoRestore() end
    end
    Z.ScheduleSoft(0.2, true)
end

function CT.ManualEquip()
    return CT.DoEquip()
end

function CT.ManualRestore()
    local c = CFG()
    if c.carrotAuto ~= false then c.carrotAuto = false end
    return CT.DoRestore()
end

local ownT, ownV = -1e9, false
local function CarrotOwned()
    if CarrotOn() then return true end
    local nowT = (GetTime and GetTime()) or 0
    if nowT - ownT < 2 then return ownV end
    ownT = nowT
    ownV = FindInBags(CARROT_ID) ~= nil
    return ownV
end

function CT.Owned()
    return CarrotOwned()
end

local carrotName
local function CarrotNameCached()
    if carrotName then return carrotName end
    local DG = DGRef()
    if DG and DG.ItemName then
        local ok, nm = pcall(DG.ItemName, CARROT_ID)
        if ok and type(nm) == "string" and nm ~= "" and nm ~= L["暂时没有客户端数据"] then carrotName = nm end
    end
    return carrotName or L["棍子上的胡萝卜"]
end

local AT = { slot = nil, orig = nil, id = ARGENT.base }
Z.ArgentSwap = AT

PickTrinketSlot = function(otherSlot, preferTop)
    local first = preferTop and 13 or 14
    local second = preferTop and 14 or 13
    if first ~= otherSlot then return first end
    if second ~= otherSlot then return second end
    return first
end

function AT.PreferUpgrade()
    local csi = rawget(_G, "C_SpecializationInfo")
    local role, stat
    if type(csi) == "table"
        and type(csi.GetSpecialization) == "function"
        and type(csi.GetSpecializationInfo) == "function" then
        local ok, idx = pcall(csi.GetSpecialization)
        if ok and type(idx) == "number" and idx > 0 then
            local ok2, _, _, _, _, r, ps = pcall(csi.GetSpecializationInfo, idx)
            if ok2 then role, stat = r, ps end
        end
    end
    if role == "HEALER" or stat == 5 then return 19812 end
    return 13209
end

function AT.Equipped()
    local a, b = InvID(13), InvID(14)
    if ARGENT.IsUpgrade(a) then return a, 13 end
    if ARGENT.IsUpgrade(b) then return b, 14 end
    if ARGENT.IsId(a) then return a, 13 end
    if ARGENT.IsId(b) then return b, 14 end
    return nil, nil
end

function AT.UpgradeInBags()
    local mark, rune = FindInBags(13209), FindInBags(19812)
    if mark and rune then return AT.PreferUpgrade() end
    if mark then return 13209 end
    if rune then return 19812 end
    return nil
end

function AT.BestId()
    local eq = AT.Equipped()
    if ARGENT.IsUpgrade(eq) then return eq end
    local up = AT.UpgradeInBags()
    if up then return up end
    if eq then return eq end
    if FindInBags(ARGENT.base) then return ARGENT.base end
    return nil
end

function AT.Useful(id)
    if not id then return false end
    if ARGENT.IsUpgrade(id) then return true end
    return not ArgentExalted()
end

local function PushArgentLog(slot, orig, id)
    local c = CFG()
    if type(c.argentLog) ~= "table" then c.argentLog = {} end
    local log = c.argentLog
    log[#log + 1] = { t = (GetTime and GetTime()) or 0, slot = slot, orig = orig or false, id = id or false, char = CharName() }
    local MAXL = 12
    while #log > MAXL do table.remove(log, 1) end
end

local function LastArgentLog(slot, id)
    local c = CFG()
    local log = c.argentLog
    if type(log) ~= "table" then return nil end
    local who = CharName()
    for i = #log, 1, -1 do
        local e = log[i]
        if type(e) == "table" and e.char == who and (slot == nil or e.slot == slot) and e.orig and e.orig ~= false
            and (id == nil or e.id == id or (e.id == nil and id == ARGENT.base)) then
            return e
        end
    end
    return nil
end

local function SaveArgentSwap()
    local c = CFG()
    if AT.slot then
        c.argentSwap = { AT.slot, AT.orig or false, AT.id }
    else
        c.argentSwap = nil
    end
end

local function InArgentZoneNow()
    return InArgentArea(Z.Context())
end

function AT.DoEquip()
    if TrinketBusy() then AT.wait = true; return false end
    local target = AT.BestId()
    if not target or not AT.Useful(target) then return false end
    local eq, eqSlot = AT.Equipped()
    if eq == target then return false end
    if eq and not (ARGENT.IsUpgrade(target) and not ARGENT.IsUpgrade(eq)) then return false end
    if not FindInBags(target) then return false end
    local slot = eq and eqSlot or PickTrinketSlot(CT.slot, false)
    if slot ~= 13 and slot ~= 14 then slot = PickTrinketSlot(CT.slot, false) end
    AT.slot, AT.orig, AT.id = slot, InvID(slot), target
    AT.wait, AT.nextTry, AT.pendingRestore = nil, nil, nil
    AT.armedAt = (GetTime and GetTime()) or 0
    SaveArgentSwap()
    PushArgentLog(slot, AT.orig, AT.id)
    EquipTo(target, slot)
    SwapSay()
    Z.ScheduleSoft(0.3, true)
    return true
end

function AT.DoRestore()
    local slot, orig, id = AT.slot, AT.orig, AT.id
    if not slot then return false end
    if TrinketBusy() then AT.wait = true; return false end
    if InvID(slot) ~= id then
        local alt = (slot == 13) and 14 or 13
        if InvID(alt) == id then
            slot = alt
            AT.slot = alt
            SaveArgentSwap()
        else
            AT.wait = true
            return false
        end
    end
    if orig then
        if not FindInBags(orig) then AT.wait = true; return false end
        if not EquipTo(orig, slot) then AT.wait = true; return false end
    else
        local bag, s = FreeBagSlot()
        local pick = BagFn("PickupContainerItem")
        if not (bag and pick and PickupInventoryItem) then AT.wait = true; return false end
        PickupInventoryItem(slot)
        pcall(pick, bag, s)
        if ClearCursor then pcall(ClearCursor) end
    end
    AT.pendingRestore = true
    AT.wait = nil
    AT.nextTry = ((GetTime and GetTime()) or 0) + 0.8
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(0.9, function() pcall(AT.Settle) end)
    end
    Z.ScheduleSoft(0.3, true)
    return true
end

function AT.Settle()
    if not AT.slot or not AT.pendingRestore then return end
    local cur = InvID(AT.slot)
    local alt = (AT.slot == 13) and 14 or 13
    local done
    if AT.orig ~= nil then
        done = (cur == AT.orig)
    else
        done = (cur == nil and InvID(alt) ~= AT.id and FindInBags(AT.id) ~= nil)
    end
    if done then
        AT.slot, AT.orig, AT.id, AT.wait = nil, nil, nil, nil
        AT.nextTry, AT.armedAt, AT.pendingRestore = nil, nil, nil
        SaveArgentSwap()
        SwapSay()
        Z.ScheduleSoft(0.3, true)
    else
        AT.pendingRestore = nil
        AT.wait = true
    end
end

function AT.Heal()
    if AT.slot then return end
    local id, slot = AT.Equipped()
    if not id then return end
    local e = LastArgentLog(slot, id)
    if e and e.orig and e.orig ~= false and FindInBags(e.orig) then
        AT.slot, AT.orig, AT.id = slot, e.orig, id
        SaveArgentSwap()
    end
end

function AT.Sync(force)
    local inArea = InArgentZoneNow()
    if not force and inArea == AT.was and not AT.wait then return end
    if TrinketBusy() then AT.wait = true; return end
    local now = (GetTime and GetTime()) or 0
    AT.was, AT.wait = inArea, nil
    if AT.slot then
        local cur = InvID(AT.slot)
        local alt = (AT.slot == 13) and 14 or 13
        if cur == AT.id then
            if InvID(alt) == AT.id then
                AT.slot = alt
                SaveArgentSwap()
            end
        elseif AT.pendingRestore and ((AT.orig ~= nil and cur == AT.orig) or (AT.orig == nil and cur == nil and InvID(alt) ~= AT.id and FindInBags(AT.id) ~= nil)) then
            AT.slot, AT.orig, AT.id, AT.wait = nil, nil, nil, nil
            AT.nextTry, AT.armedAt, AT.pendingRestore = nil, nil, nil
            SaveArgentSwap()
            SwapSay()
        elseif (now - (AT.armedAt or -1e9)) > 1.5 and InvID(AT.slot) ~= AT.id and InvID(alt) ~= AT.id and FindInBags(AT.id) then
            AT.slot, AT.orig, AT.id = nil, nil, nil
            AT.nextTry, AT.pendingRestore = nil, nil
            SaveArgentSwap()
        else
            AT.wait = true
        end
    end
    if inArea then
        if CFG().argent ~= false and CFG().argentAuto ~= false and not AT.slot then
            local eq = AT.Equipped()
            local target = AT.BestId()
            if target and target ~= eq and AT.Useful(target) then AT.DoEquip() end
        end
    elseif AT.slot then
        if AT.nextTry and now < AT.nextTry then AT.wait = true; return end
        if not AT.DoRestore() then AT.nextTry = now + 1.5 end
    end
end

function AT.ToggleAuto()
    local c = CFG()
    if c.argentAuto == false then
        c.argentAuto = true
        AT.Sync(true)
    else
        c.argentAuto = false
        if AT.slot then AT.DoRestore() end
    end
    Z.ScheduleSoft(0.2, true)
end

function AT.ToggleMaster()
    local c = CFG()
    if c.argent == false then
        c.argent = true
        AT.Sync(true)
    else
        c.argent = false
        if AT.slot then AT.DoRestore() end
    end
    Z.ScheduleSoft(0.2, true)
end

function AT.ManualEquip()
    return AT.DoEquip()
end

function AT.ManualRestore()
    local c = CFG()
    if c.argentAuto ~= false then c.argentAuto = false end
    if AT.slot then return AT.DoRestore() end
    local id, slot = AT.Equipped()
    if not id then return false end
    if TrinketBusy() then AT.wait = true; return false end
    local bag, s = FreeBagSlot()
    local pick = BagFn("PickupContainerItem")
    if not (bag and pick and PickupInventoryItem) then return false end
    PickupInventoryItem(slot)
    pcall(pick, bag, s)
    if ClearCursor then pcall(ClearCursor) end
    AT.wait = nil
    Z.ScheduleSoft(0.3, true)
    return true
end

local function ArgentOwned()
    if ArgentOn() then return true end
    for i = 1, #ARGENT.ids do
        if FindInBags(ARGENT.ids[i]) then return true end
    end
    return false
end

function AT.Owned()
    return ArgentOwned()
end

local function PArgent(ctx)
    if CFG().argent == false then return nil end
    local inArea = InArgentArea(ctx)
    if not inArea then
        local eq = AT.Equipped()
        if not eq then return nil end
        local swapped = (AT.slot and InvID(AT.slot) == AT.id) and true or false
        if not swapped and eq ~= ARGENT.base then return nil end
        local key = ItemKey("equip", eq)
        if Z.IsIgnored(key) then return nil end
        local row = {
            id = eq, base = eq,
            ikey = key, ikind = "equip",
            name = ArgentTrinketName(eq), icon = ItemIcon(eq),
            sub = L["当前地图 · 提醒摘下"],
            desc = L["离开斯坦索姆、通灵学院与东西瘟疫之地时应在饰品栏外，占用饰品栏位置"],
            argentAct = "restore",
            autoOn = CFG().argentAuto ~= false,
            autoKey = true,
            jumpTip = L["点击立即摘下"],
        }
        return { kind = "equip", n = 1, keys = {}, list = { row }, title = L["银色黎明"], text = "" }
    end
    local swapped = (AT.slot and InvID(AT.slot) == AT.id) and true or false
    local id = swapped and AT.id or AT.BestId()
    if not id then return nil end
    local key = ItemKey("equip", id)
    if Z.IsIgnored(key) then return nil end
    local on = CFG().argentAuto ~= false
    local sub, act
    if ArgentExalted() and not ARGENT.IsUpgrade(id) then
        sub = L["声望已崇拜 · 无需佩戴"]
    elseif swapped then
        act = "restore"
        sub = string.format(L["离开后换回「%s」"], TrinketName(AT.orig, L["原饰品"]))
    elseif AT.Equipped() == id then
        sub = L["已装备 · 无需换装"]
    elseif not on then
        sub = L["自动换装已关"]
        act = "equip"
    elseif AT.wait then
        sub = L["战斗中 · 脱战后自动换上"]
        act = "equip"
    else
        sub = L["进入即自动换上"]
        act = "equip"
    end
    local desc
    if ARGENT.IsUpgrade(id) then
        desc = L["升级版：放在饰品栏，刷亡灵时享受加成并收集天灾石；崇拜后仍会提醒"]
    else
        desc = L["把「银色黎明委任徽章」放在饰品栏，刷亡灵才享受声望加成；崇拜后不再提醒"]
    end
    return {
        kind = "equip", n = 1, keys = {},
        list = {
            {
                id = id, base = id,
                ikey = key, ikind = "equip",
                name = ArgentTrinketName(id), icon = ItemIcon(id),
                sub = sub,
                desc = desc,
                argentAct = act, autoOn = on, autoKey = true,
                jumpTip = L["点击立即换上"],
            },
        },
        title = L["银色黎明"], text = "",
    }
end

local function PMount(ctx)
    if Z.IsIgnored(ItemKey("mount", CARROT_ID)) then return nil end
    if CFG().carrot == false then return nil end
    if InInst() then
        if not CarrotOn() then return nil end
        local swapped = (CT.slot and InvID(CT.slot) == CT.id) and true or false
        local row = {
            id = CARROT_ID, base = CARROT_ID,
            ikey = ItemKey("mount", CARROT_ID), ikind = "mount",
            name = CarrotNameCached(), icon = ItemIcon(CARROT_ID),
            desc = L["副本里坐骑饰品不起作用，换回正常装备再开打"],
            jumpTip = L["上马自动换上，下马自动换回"],
        }
        if swapped then
            row.sub = string.format(L["副本中 · 换回「%s」"], TrinketName(CT.orig, L["原饰品"]))
            row.mountAct = "restore"
            row.autoOn = CFG().carrotAuto ~= false
            row.autoKey = true
        else
            row.sub = L["副本中 · 建议换回正常饰品"]
        end
        return { kind = "mount", n = 1, keys = {}, list = { row }, title = L["坐骑"], text = "" }
    end
    if not CarrotOwned() then return nil end
    local on = CFG().carrotAuto ~= false
    local m = (IsMounted and IsMounted()) and true or false
    local swapped = (CT.slot and InvID(CT.slot) == CT.id) and true or false
    local sub, act
    if swapped then
        act = "restore"
        if m then
            if CT.orig then
                sub = string.format(L["下马将换回「%s」"], TrinketName(CT.orig, L["原饰品"]))
            else
                sub = L["下马将摘回背包"]
            end
        else
            sub = L["已换上 · 点换回摘下"]
        end
    elseif m then
        if CarrotOn() then
            sub = L["已装备 · 无需换装"]
        elseif not on then
            sub = L["自动换装已关"]
            act = "equip"
        elseif CT.wait then
            sub = L["战斗中 · 脱战后自动换上"]
            act = "equip"
        else
            sub = L["上马将自动换上"]
            act = "equip"
        end
    else
        if on then
            sub = L["上马将自动换上"]
        else
            sub = L["自动换装已关"]
        end
    end
    return {
        kind = "mount", n = 1, keys = {},
        list = {
            {
                id = CARROT_ID, base = CARROT_ID,
                ikey = ItemKey("mount", CARROT_ID), ikind = "mount",
                name = CarrotNameCached(),
                icon = ItemIcon(CARROT_ID),
                sub = sub,
                desc = L["上马自动换上「棍子上的胡萝卜」，下马自动换回原饰品"],
                mountAct = act, autoOn = on, autoKey = true,
                jumpTip = L["上马自动换上，下马自动换回"],
            },
        },
        title = L["坐骑"], text = "",
    }
end

Z.Register("mount", PMount)
Z.Register("argent", PArgent)

local function PTent(ctx)
    local CW = ns.CampWatch
    if not (CW and CW.Card) then return nil end
    local ok, card = pcall(CW.Card)
    if not ok or type(card) ~= "table" then return nil end
    return card
end

Z.Register("tent", PTent)

local sessionSkip = {}
local shownPrint = {}
local pending = nil
local zoneTimer = false

local sim = nil
local SIM_ICON = "Interface\\Icons\\"
local SIM_SPELLS = {
    { "圣光闪现", "Spell_Holy_FlashHeal", 26, 2 },
    { "寒冰箭", "Spell_Frost_FrostBolt02", 28 },
    { "灼热之光", "Spell_Fire_FlameShock", 30, 3 },
    { "治疗祷言", "Spell_Holy_PrayerOfHealing", 34 },
    { "驱散魔法", "Spell_Holy_DispelMagic", 36, 1 },
    { "真言术：盾", "Spell_Holy_PowerWordShield", 40, 4 },
    { "次级治疗术", "Spell_Holy_LesserHeal", 42 },
    { "强化暗影箭", "Spell_Shadow_ShadowBolt", 46, 2 },
    { "变形术", "Spell_Magic_PolymorphPig", 50 },
    { "神圣新星", "Spell_Holy_HolyNova", 54, 5 },
}

local function SimSpells(n)
    local list = {}
    for i = 1, n do
        local t = SIM_SPELLS[(i - 1) % #SIM_SPELLS + 1]
        local lap = math.floor((i - 1) / #SIM_SPELLS)
        list[i] = {
            id = 900000 + i,
            base = 900000 + i,
            name = ns.TR(t[1]),
            icon = SIM_ICON .. t[2],
            learn = t[3] + lap * 6,
            rank = t[4],
            tab = L["模拟"],
        }
    end
    return list
end

function Z.IsSim()
    return sim ~= nil
end

function Z.SimSet(book, quest, spell)
    local b = math.max(0, math.floor(tonumber(book) or 0))
    local q = math.max(0, math.floor(tonumber(quest) or 0))
    local s = math.max(0, math.floor(tonumber(spell) or 0))
    if b + q + s <= 0 then
        sim = nil
    else
        sim = { book = b, quest = q, spell = s }
    end
    return sim
end

local SIM_BOOKS = {
    { "《大法师安东尼达斯：未删节的自传》", 62.4, 45.1, "探险者大厅中央的圆桌上" },
    { "药剂师的超自然读本", 59.4, 52.3, "布瑞尔炼金店的货架上，药剂师旁边" },
    { "《阿塔瑞克：论奥术奇迹》", 43.4, 41.2, "银松森林墓穴内的桌上" },
}
local SIM_QUESTS = {
    { "影牙城堡的诅咒", "影牙城堡", "银松森林 - 焚木村", 46, 69, 26, true },
    { "被遗忘者的援军", "影牙城堡", "幽暗城 - 皇家区", 56, 92, 30, true },
    { "南海镇的委托", "影牙城堡", "希尔斯布莱德丘陵 - 南海镇", 51, 58, 56, false },
}

local function SimBooks(n)
    local list = {}
    for i = 1, n do
        local t = SIM_BOOKS[(i - 1) % #SIM_BOOKS + 1]
        local lap = math.floor((i - 1) / #SIM_BOOKS)
        list[i] = {
            id = 800000 + i, base = 800000 + i,
            name = ns.TR(t[1]), icon = "Interface\\Icons\\INV_Misc_Book_09",
            sub = string.format("%.1f, %.1f", t[2] + lap, t[3]),
            desc = ns.TR(t[4]),
            areaID = 130, x = t[2] + lap, y = t[3],
        }
    end
    return list
end

local function SimQuests(n)
    local list = {}
    for i = 1, n do
        local t = SIM_QUESTS[(i - 1) % #SIM_QUESTS + 1]
        local lap = math.floor((i - 1) / #SIM_QUESTS)
        local simOv = OV_LEGEND.todo
        list[i] = {
            id = 700000 + i, base = 700000 + i,
            name = ns.TR(t[1]), icon = simOv.sym,
            sub = string.format(L["%s · 可接等级 %d"], ns.TR(t[2]), t[6]),
            desc = string.format("%s · %s %.0f,%.0f", ns.TR(t[2]), ns.TR(t[3]), t[4] + lap, t[5]),
            lvreq = t[6], can = t[7],
            discTex = QDISC, discCol = OVDiscCol(nil, "todo"),
            sym = simOv.sym, symCol = { simOv.ink[1], simOv.ink[2], simOv.ink[3] },
            qid = 700000 + i, x = t[4] + lap, y = t[5],
        }
    end
    return list
end

local function SimCollect(ctx)
    local out = {
        ctx = { zone = L["模拟预览"], sub = "", mapID = ctx and ctx.mapID },
        items = {}, total = 0, sim = true,
    }
    if sim.book > 0 then
        local list = SimBooks(sim.book)
        out.items[#out.items + 1] = {
            kind = "book", n = #list, keys = {}, list = list,
            title = L["探索 · 书籍"], text = "",
        }
        out.total = out.total + #list
    end
    if sim.quest > 0 then
        local list = SimQuests(sim.quest)
        out.items[#out.items + 1] = {
            kind = "quest", n = #list, keys = {}, list = list,
            title = L["副本 · 任务"], text = "",
        }
        out.total = out.total + #list
    end
    if sim.spell > 0 then
        local list = SimSpells(sim.spell)
        out.items[#out.items + 1] = {
            kind = "spell", n = #list, keys = {}, list = list,
            title = L["训练 · 技能"], text = "",
        }
        out.total = out.total + #list
    end
    out.key = Z.Key(out.ctx)
    return out
end

function Z.Collect(ctx, dirty)
    ctx = ctx or Z.Context()
    if sim then return SimCollect(ctx) end
    local out = { ctx = ctx, items = {}, total = 0 }
    local c = CFG()
    local full = (dirty == nil)
    local order = { "collect", "turnin", "quest", "keyitem", "spell", "learn", "weapon", "profcd", "legacycd", "talent", "buff", "mount", "argent", "tent" }
    for i = 1, #order do
        local kind = order[i]
        local on = c[kind]
        if kind == "learn" then on = c.spell end
        if kind == "weapon" then on = c.weapon end
        if kind == "collect" then on = (c.book or c.bag or c.torch or c.banner) end
        if kind == "buff" then on = (c.food or c.rested or c.camp or c.renew) end
        if kind == "mount" then on = true end
        if kind == "argent" then on = true end
        if on and providers[kind] then
            local res
            if (not full) and (not dirty[kind]) and kindCache[kind] ~= nil then
                res = kindCache[kind]
            else
                local ok, r = pcall(providers[kind], ctx)
                res = (ok and type(r) == "table") and r or nil
                kindCache[kind] = res
            end
            if type(res) == "table" and (res.n or 0) > 0 then
                out.items[#out.items + 1] = res
                out.total = out.total + res.n
            end
        elseif not on then
            kindCache[kind] = nil
        end
    end
    return out
end

function Z.CountN(res)
    if type(res) ~= "table" or type(res.items) ~= "table" then return 0 end
    local subKey = {
        collect = function(s) return s.cntKind end,
        buff = function(s) return s.ikind == "campren" and "renew" or s.ikind end,
    }
    local itemKey = {
        turnin = "turnin", quest = "quest", keyitem = "keyitem", spell = "spell", learn = "spell",
        weapon = "weapon", profcd = "profcd", legacycd = "legacycd", talent = "talent",
        tent = "tent", mount = "carrot", equip = "argent",
    }
    local seen, n = {}, 0
    for i = 1, #res.items do
        local it = res.items[i]
        if type(it) == "table" then
            local f = subKey[it.kind]
            if f and type(it.list) == "table" then
                for k = 1, #it.list do
                    local s = it.list[k]
                    local kd = type(s) == "table" and f(s) or nil
                    if kd and Z.COUNTED[kd] and not seen[kd] and Z.CountOn(kd) then
                        seen[kd] = true
                        n = n + 1
                    end
                end
            else
                local kd = itemKey[it.kind]
                if kd and Z.COUNTED[kd] and not seen[kd] and Z.CountOn(kd) then
                    seen[kd] = true
                    n = n + 1
                end
            end
        end
    end
    return n
end

local function Sig(res)
    local parts = {}
    for i = 1, #res.items do
        local it = res.items[i]
        parts[i] = tostring(it.kind) .. "=" .. tostring(it.n)
    end
    return table.concat(parts, ";")
end

function Z.IsBlocked(key)
    if not key then return false end
    return CFG().blacklist[key] ~= nil
end

function Z.IsSessionSkipped(key)
    return key ~= nil and sessionSkip[key] == true
end

function Z.SkipSession(key)
    if key then sessionSkip[key] = true end
end

function Z.Block(key, name, kinds)
    if not key then return end
    local c = CFG()
    c.blacklist[key] = {
        name = name or key,
        kinds = kinds or "all",
        seq = NextSeq(),
    }
    NotifyList()
end

function Z.Unblock(key)
    if not key then return end
    CFG().blacklist[key] = nil
    NotifyList()
end

function Z.ClearBlock()
    local c = CFG()
    for k in pairs(c.blacklist) do c.blacklist[k] = nil end
    NotifyList()
end

function Z.BlockList()
    local c = CFG()
    local out = {}
    for k, v in pairs(c.blacklist) do
        out[#out + 1] = { key = k, name = (type(v) == "table" and v.name) or k,
                          kinds = (type(v) == "table" and v.kinds) or "all",
                          seq = (type(v) == "table" and tonumber(v.seq)) or 0 }
    end
    table.sort(out, function(a, b)
        if (a.seq or 0) ~= (b.seq or 0) then return (a.seq or 0) > (b.seq or 0) end
        return tostring(a.name) < tostring(b.name)
    end)
    return out
end

function Z.BlockCount()
    local c = CFG()
    local n = 0
    for _ in pairs(c.blacklist) do n = n + 1 end
    return n
end

function Z.Schedule(reason, attempt)
    local d = DELAYS[attempt + 1]
    if not d then return false end
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(d, function() Z.Check(reason, attempt + 1) end)
    end
    return false
end

function Z.LoginCheck(spent)
    local DG = DGRef()
    if DG and DG.questDoneSet == nil and (spent or 0) < 2 then
        if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
            C_Timer.After(0.1, function() Z.LoginCheck((spent or 0) + 0.1) end)
        else
            Z.Check("login", 0)
        end
        return
    end
    Z.Check("login", 0)
end

function Z.Check(reason, attempt)
    attempt = attempt or 0
    local c = CFG()
    if not c.on then
        if ns.ZoneOrb and ns.ZoneOrb.Hide then ns.ZoneOrb.Hide() end
        return false
    end
    local ctx = Z.Context()
    local key = Z.Key(ctx)
    if not key then return false end
    if Z.IsBlocked(key) then return false end
    if Z.IsSessionSkipped(key) then return false end

    local res = Z.Collect(ctx)
    res.key = key
    res.reason = reason

    if res.total == 0 and attempt < #DELAYS then
        return Z.Schedule(reason, attempt)
    end

    if ns.ZoneOrb and ns.ZoneOrb.Update then ns.ZoneOrb.Update(res) end

    if res.total == 0 then return false end

    if c.noZonePopup ~= false and (reason == "zone" or reason == "login") then return false end

    if type(InCombatLockdown) == "function" and InCombatLockdown() then
        pending = key
        return false
    end

    if ns.MainFrame and ns.MainFrame.IsShown and ns.MainFrame:IsShown() then
        return false
    end

    local fp = Sig(res)
    if shownPrint[key] == fp then return false end
    shownPrint[key] = fp

    if ns.ZoneOrb and ns.ZoneOrb.Reveal then ns.ZoneOrb.Reveal(res, reason) end
    return true
end

function Z.CheckNow(reason)
    return Z.Check(reason or "manual", 0)
end

local KIND_NAME = { collect = L["收集"], book = L["书籍"], turnin = L["书籍上交"], quest = L["任务"], keyitem = L["必备物品"], equip = L["饰品"], argent = L["银色黎明"], spell = L["技能"], learn = L["学习"], weapon = L["武器技能"], talent = L["天赋"], buff = L["增益"], camp = L["露营"], campren = L["到期"], tent = L["蹭帐篷"], food = L["食物"], profcd = L["冷却"], legacycd = L["传承"], rested = L["睡袋"], bag = L["睡袋"], torch = L["火炬"], banner = L["旗帜"], mount = L["坐骑"], map = L["整张地图"] }
function Z.KindName(kind)
    return KIND_NAME[kind] or L["条目"]
end

function Z.IconFor(kind, id)
    if kind == "book" or kind == "collect" or kind == "turnin" or kind == "equip" or kind == "mount" then return ItemIcon(id) end
    if kind == "talent" then return TalentIcon() end
    if kind == "quest" then return QuestIconState(id) end
    if kind == "rested" then
        local f = GetItemIcon
        if f then
            local ok, ic = pcall(f, id)
            if ok and ic then return ic end
        end
        return 133662
    end
    if kind == "profcd" then
        local ic = ItemIcon(id)
        if ic then return ic end
        local f = C_Spell and C_Spell.GetSpellInfo
        if f then
            local ok, si = pcall(f, id)
            if ok and type(si) == "table" and si.iconID then return si.iconID end
        end
        return "Interface\\Icons\\INV_Misc_QuestionMark"
    end
    if kind == "legacycd" then
        local ic = ResolveLegacySpellIcon()
        if ic then return ic end
        return 133740
    end
    if kind == "spell" or kind == "learn" or kind == "weapon" or kind == "food" or kind == "camp" or kind == "campren" then
        local f = C_Spell and C_Spell.GetSpellInfo
        if f then
            local ok, si = pcall(f, id)
            if ok and type(si) == "table" and si.iconID then return si.iconID end
        end
        return "Interface\\Icons\\INV_Misc_QuestionMark"
    end
    return "Interface\\Icons\\INV_Misc_QuestionMark"
end

function Z.Refresh()
    local ctx = Z.Context()
    local key = Z.Key(ctx)
    local res = Z.Collect(ctx)
    res.key = key
    if ns.ZoneOrb and ns.ZoneOrb.Update then ns.ZoneOrb.Update(res) end
    return res
end

function Z.OnZoneChanged()
    CT.Sync(true)
    AT.Sync(true)
    if zoneTimer then return end
    zoneTimer = true
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(0.8, function()
            zoneTimer = false
            Z.Check("zone", 0)
        end)
    else
        zoneTimer = false
        Z.Check("zone", 0)
    end
end

function Z.ResetSession()
    for k in pairs(sessionSkip) do sessionSkip[k] = nil end
    for k in pairs(shownPrint) do shownPrint[k] = nil end
    pending = nil
end

local frame = CreateFrame("Frame")

ns.Init(function()
    CFG()
    local savedSwap = CFG().carrotSwap
    if type(savedSwap) == "table" and savedSwap[1] then
        CT.slot = savedSwap[1]
        CT.orig = (savedSwap[2] ~= false and savedSwap[2]) or nil
        CT.id = savedSwap[3]
    end
    local savedArgent = CFG().argentSwap
    if type(savedArgent) == "table" and savedArgent[1] then
        AT.slot = savedArgent[1]
        AT.orig = (savedArgent[2] ~= false and savedArgent[2]) or nil
        AT.id = savedArgent[3]
    end
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    frame:RegisterEvent("ZONE_CHANGED")
    frame:RegisterEvent("PLAYER_REGEN_ENABLED")
    if not (ns.BagBus and type(ns.BagBus.OnChanged) == "function") then
        frame:RegisterEvent("BAG_UPDATE_DELAYED")
    end
    frame:RegisterEvent("QUEST_LOG_UPDATE")
    if frame.RegisterUnitEvent then
        frame:RegisterUnitEvent("UNIT_AURA", "player")
    else
        frame:RegisterEvent("UNIT_AURA")
    end
    pcall(frame.RegisterEvent, frame, "ITEM_COOLDOWN_UPDATE")
    pcall(frame.RegisterEvent, frame, "SPELL_UPDATE_COOLDOWN")
    pcall(frame.RegisterEvent, frame, "CHARACTER_POINTS_CHANGED")
    pcall(frame.RegisterEvent, frame, "PLAYER_LEVEL_UP")
    pcall(frame.RegisterEvent, frame, "SKILL_LINES_CHANGED")
    pcall(frame.RegisterEvent, frame, "LEARNED_SPELL_IN_SKILL_LINE")
    pcall(frame.RegisterEvent, frame, "PLAYER_SPECIALIZATION_CHANGED")
    pcall(frame.RegisterEvent, frame, "TRAIT_CONFIG_UPDATED")
    pcall(frame.RegisterEvent, frame, "ACTIVE_TALENT_GROUP_CHANGED")
    pcall(frame.RegisterEvent, frame, "PLAYER_EQUIPMENT_CHANGED")
    pcall(frame.RegisterEvent, frame, "UPDATE_FACTION")
    frame:RegisterEvent("PLAYER_TARGET_CHANGED")
    pcall(frame.RegisterEvent, frame, "PLAYER_UPDATE_RESTING")
    pcall(frame.RegisterEvent, frame, "PLAYER_MOUNT_DISPLAY_CHANGED")
    pcall(frame.RegisterEvent, frame, "PLAYER_ALIVE")
    pcall(frame.RegisterEvent, frame, "PLAYER_UNGHOST")
    pcall(frame.RegisterUnitEvent, frame, "UNIT_SPELLCAST_STOP", "player")
    pcall(frame.RegisterUnitEvent, frame, "UNIT_SPELLCAST_CHANNEL_STOP", "player")
    pcall(frame.RegisterUnitEvent, frame, "UNIT_SPELLCAST_INTERRUPTED", "player")
    pcall(frame.RegisterUnitEvent, frame, "UNIT_SPELLCAST_SUCCEEDED", "player")
    frame:SetScript("OnEvent", function(_, event, arg1, arg2, arg3)
        if event == "PLAYER_ENTERING_WORLD" then
            worldAt = (GetTime and GetTime()) or 0
            questCache.t = -1e9
            CT.Heal()
            CT.Sync(true)
            AT.Heal()
            AT.Sync(true)
            Z.LoginCheck(0)
        elseif event == "UNIT_AURA" then
            CT.Sync()
            AT.Sync()
            Z.ScheduleSoft(5, false, { buff = true })
        elseif event == "PLAYER_UPDATE_RESTING" then
            Z.ScheduleSoft(0.5, true)
        elseif event == "ITEM_COOLDOWN_UPDATE" or event == "SPELL_UPDATE_COOLDOWN" then
            Z.ScheduleSoft(1.2, false, { profcd = true, legacycd = true })
        elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
            if arg1 == "player" and arg3 == LEGACY_CD_SPELL then
                Z.ScheduleSoft(1.2, false, { legacycd = true })
            end
        elseif event == "PLAYER_TARGET_CHANGED" then
            local CW = ns.CampWatch
            if CW and CW.TentUnit and CW.TentUnit() then
                Z.ScheduleSoft(0.1, true)
            else
                Z.ScheduleSoft(0.4)
            end
        elseif event == "BAG_UPDATE_DELAYED" then
            Z.ScheduleSoft(0.6, true)
        elseif event == "QUEST_LOG_UPDATE" then
            local EG = ns.ExploreModule
            if EG then
                EG.__scanDirty = true
            end
            if ns.ExploreMapRefresh then pcall(ns.ExploreMapRefresh) end
            questCache.t = -1e9
            qscan = nil
            Z.ScheduleSoft(0.6, true)
        elseif event == "PLAYER_EQUIPMENT_CHANGED" or event == "UPDATE_FACTION" then
            local nowT = (GetTime and GetTime()) or 0
            if nowT - argentEventAt >= 1 then
                argentEventAt = nowT
                CT.Sync(true)
                AT.Sync(true)
                Z.ScheduleSoft(0.8)
            end
        elseif event == "PLAYER_REGEN_ENABLED" then
            CT.Sync(true)
            AT.Sync(true)
            if pending then
                pending = nil
                Z.Check("regen", 0)
            end
            hintDirty = false
            Z.ScheduleSoft(0.6)
        elseif event == "PLAYER_MOUNT_DISPLAY_CHANGED" then
            CT.Sync(true)
            AT.Sync(true)
            Z.ScheduleSoft(0.3, true)
        elseif event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST" then
            CT.Sync(true)
            AT.Sync(true)
        elseif event == "UNIT_SPELLCAST_STOP" or event == "UNIT_SPELLCAST_CHANNEL_STOP" or event == "UNIT_SPELLCAST_INTERRUPTED" then
            CT.Sync()
            AT.Sync()
        elseif event == "CHARACTER_POINTS_CHANGED" or event == "PLAYER_LEVEL_UP"
            or event == "PLAYER_SPECIALIZATION_CHANGED" or event == "TRAIT_CONFIG_UPDATED"
            or event == "ACTIVE_TALENT_GROUP_CHANGED"
            or event == "SKILL_LINES_CHANGED" or event == "LEARNED_SPELL_IN_SKILL_LINE" then
            Z.ScheduleSoft(0.4, true)
        else
            Z.OnZoneChanged()
        end
    end)
    if ns.BagBus and type(ns.BagBus.OnChanged) == "function" then
        ns.BagBus.OnChanged("ZoneHint.bag", function()
            Z.ScheduleSoft(0.6, true)
        end)
    end
    if ns.ZoneOrb and ns.ZoneOrb.Init then ns.ZoneOrb.Init() end
    if worldAt == nil then
        worldAt = (GetTime and GetTime()) or 0
        if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
            C_Timer.After(6.5, function() Z.ScheduleSoft(0.1, true) end)
        end
    end
    Z.LoginCheck(0)
end)

local SIM_USAGE = "/dfhint 4 3 8 · /dfhint spells 8 · /dfhint off"

function Z.SimCommand(msg)
    local s = Trim(tostring(msg or "")):lower()
    local head = (_G.DF_NS.VisualComp.Code("46bf72") .. "[") .. L["无限副本手册"] .. "·" .. ns.TR("模拟") .. "]|r "
    if s == "" then
        local res = Z.Collect(Z.Context())
        res.key = Z.Key(res.ctx)
        if ns.ZoneOrb and ns.ZoneOrb.ForceOpen then ns.ZoneOrb.ForceOpen(res) end
        if sim then
            print(head .. string.format(L["模拟中：书 %d / 任务 %d / 技能 %d"], sim.book, sim.quest, sim.spell))
        else
            print(head .. L["当前为真实数据"])
        end
        print(head .. L["用法"] .. L["： "] .. SIM_USAGE)
        return
    end
    if s == "off" or s == "0" or s == "clear" or s == "关" then
        sim = nil
        Z.ResetSession()
        if ns.ZoneOrb then
            if ns.ZoneOrb.Hide then
                local res = Z.Refresh()
                if (res.total or 0) == 0 then ns.ZoneOrb.Hide() end
            end
        end
        print(head .. L["已关闭模拟，恢复真实待办"])
        return
    end
    local mode = s:match("^mode%s+(%a+)$")
    if mode then
        if mode ~= "auto" and mode ~= "badge" and mode ~= "silent" then
            print(head .. L["用法"] .. L["： /dfhint mode auto|badge|silent"])
            return
        end
        CFG().mode = mode
        print(head .. L["提醒方式"] .. " = " .. mode)
        return
    end
    local kind, num = s:match("^(%a+)%s+(%d+)$")
    if kind then
        local cur = sim or { book = 0, quest = 0, spell = 0 }
        local v = tonumber(num) or 0
        if kind == "book" or kind == "books" then
            cur.book = v
        elseif kind == "quest" or kind == "quests" then
            cur.quest = v
        elseif kind == "spell" or kind == "spells" or kind == "train" then
            cur.spell = v
        else
            print(head .. L["用法"] .. L["： "] .. SIM_USAGE)
            return
        end
        Z.SimSet(cur.book, cur.quest, cur.spell)
    else
        local a, b, c = s:match("^(%d+)%s*(%d*)%s*(%d*)$")
        if not a then
            print(head .. L["用法"] .. L["： "] .. SIM_USAGE)
            return
        end
        Z.SimSet(tonumber(a), tonumber(b), tonumber(c))
    end
    if not sim then
        print(head .. L["模拟条数为 0，已回到真实数据"])
        Z.Refresh()
        return
    end
    local res = Z.Collect(Z.Context())
    res.key = Z.Key(res.ctx)
    if ns.ZoneOrb then
        if ns.ZoneOrb.Update then ns.ZoneOrb.Update(res) end
        if ns.ZoneOrb.ForceOpen then ns.ZoneOrb.ForceOpen(res) end
    end
    print(head .. string.format(L["模拟中：书 %d / 任务 %d / 技能 %d"], sim.book, sim.quest, sim.spell))
    print(head .. L["关闭"] .. L["： /dfhint off"])
end
