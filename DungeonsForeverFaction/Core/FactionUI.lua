local ns = _G.DF_NS or {}

local L = ns.L
local format = string.format
local floor = math.floor
local max = math.max
local min = math.min

local Host = ns.ProfHost
if not Host then return end

local MakeFS = Host.MakeFS
local NewButton = Host.NewButton
local SetButtonSelected = Host.SetButtonSelected
local SetTip = Host.SetTip
local Unpack = Host.Unpack
local C_GOLD, C_GREY = Host.C_GOLD, Host.C_GREY
local C_DIM, C_WHITE, C_TEXT = Host.C_DIM, Host.C_WHITE, Host.C_TEXT
local CONTENT_W = Host.CONTENT_W
local PAGE_INSET = Host.PAGE_INSET
local DG = Host.DG

local FD = ns.FactionsData
if type(FD) ~= "table" or #FD == 0 then return end

local GUTTER = (DG and type(DG.GUTTER) == "number") and DG.GUTTER or 8
local HUI = ns.hui and ns.hui.layer and ns.hui.BuildRoundedBG and ns.hui or nil

local STANDINGS = {
    { label = L["仇恨"], bottom = -42000, top = -6001, span = 36000, vis = 3000, color = { 0x9E / 255, 0x32 / 255, 0x32 / 255 } },
    { label = L["敌对"], bottom = -6000, top = -3001, span = 3000, vis = 3000, color = { 0xC7 / 255, 0x4A / 255, 0x3C / 255 } },
    { label = L["冷淡"], bottom = -3000, top = -1, span = 3000, vis = 3000, color = { 0xD9 / 255, 0x82 / 255, 0x2B / 255 } },
    { label = L["中立"], bottom = 0, top = 2999, span = 3000, vis = 3000, color = { 0xD9 / 255, 0xB9 / 255, 0x3C / 255 } },
    { label = L["友善"], bottom = 3000, top = 8999, span = 6000, vis = 6000, color = { 0x6F / 255, 0xBF / 255, 0x5A / 255 } },
    { label = L["尊敬"], bottom = 9000, top = 20999, span = 12000, vis = 12000, color = { 0x2F / 255, 0x9E / 255, 0x7F / 255 } },
    { label = L["崇敬"], bottom = 21000, top = 41999, span = 21000, vis = 21000, color = { 0x3F / 255, 0x7F / 255, 0xA0 / 255 } },
    { label = L["崇拜"], bottom = 42000, top = 43000, span = 1000, vis = 1000, color = { 0xB5 / 255, 0x8F / 255, 0xD8 / 255 } },
}

local VIS_CUM = {}
do
    local acc = 0
    for i, t in ipairs(STANDINGS) do
        VIS_CUM[i] = acc
        acc = acc + t.vis
    end
end
local VIS_TOTAL = VIS_CUM[#STANDINGS] + STANDINGS[#STANDINGS].vis

local REWARD_TIERS = { "exalted", "revered", "honored", "friendly", "neutral" }
local TIER_OF_KEY = { friendly = 5, honored = 6, revered = 7, exalted = 8, neutral = 4 }

local SIDE_INFO = {
    alliance = { text = L["联盟"], color = { 0x3F / 255, 0x7F / 255, 0xA0 / 255 },
        icon = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\FACTION\\FactionIcon_Alliance" },
    horde = { text = L["部落"], color = { 0xC7 / 255, 0x4A / 255, 0x3C / 255 },
        icon = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\FACTION\\FactionIcon_Horde" },
    neutral = { text = L["中立"], color = { 0xD9 / 255, 0xB9 / 255, 0x3C / 255 } },
}

local OPTS = {
    { key = "ally", text = L["本阵营"] },
    { key = "enemy", text = L["敌对阵营"] },
    { key = "neutral", text = L["中立"] },
}

local GOLD = { 0xE8 / 255, 0xC6 / 255, 0x6A / 255 }

local FV = {}
ns.FactionModule = FV

FV.X = PAGE_INSET
FV.W = CONTENT_W - 2 * FV.X
FV.LW = 330
FV.RW = FV.W - FV.LW - GUTTER
FV.CARD_TOP = GUTTER
FV.CARD_BOT = PAGE_INSET
FV.PAD = 12
FV.LROW_W = FV.LW - FV.PAD * 2 - 14
FV.ROW_H = 36
FV.LIST_GAP = 4
FV.COLS = 3

FV.QCOL = 196
FV.QGAP = GUTTER
FV.QDET = FV.RW - 28 - FV.QCOL - GUTTER
FV.QBAR = 7
FV.QTXT = FV.QDET - FV.QBAR - 8
FV.QTOP = 40
FV.QTOOL_H = 28
FV.QFILTER_W = 88
FV.QSEARCH_W = FV.QCOL - FV.QFILTER_W - 12
FV.QROW_H = 40
FV.QROW_PITCH = 42
FV.QGROUP_H_NATIVE = 25
FV.QLEAF_H_NATIVE = 34
FV.QROW_GAP_NATIVE = 1
FV.QROW_W = FV.QCOL - FV.QBAR
FV.QHEAD_H = 22
FV.QST_H = (ns.hui and ns.hui.ChipH and ns.hui.ChipH(14)) or 13.7
FV.QTIERS = { "buy", "fr", "ho" }
FV.QTIER_W = { 80, 56, 56 }

local QT_LABEL = { buy = L["中立 → 友善"], fr = L["友善"], ho = L["尊敬"], all = L["全部"] }
local QT_BTN = { buy = L["中立"], fr = L["友善"], ho = L["尊敬"], all = L["全部"] }
local QT_COLOR = { buy = STANDINGS[4].color, fr = STANDINGS[5].color, ho = STANDINGS[6].color, all = { 0.82, 0.82, 0.82 } }
local QSIDE_TXT = { both = L["双阵营"], ally = L["联盟"], horde = L["部落"] }
local Q_STATE_TXT = {
    done = L["你已完成此任务。"],
    ready = L["你已完成任务目标，回去交付吧。"],
    active = L["你已接取此任务，尚未完成。"],
    todo = L["你还没有接取此任务。"],
    rep = L["可重复任务，可反复完成。"],
}
local TAB_DEF = {
    { key = "reward", text = L["奖励"] },
    { key = "quest", text = L["任务"] },
}
local Q_GREEN = { 0x6F / 255, 0xBF / 255, 0x5A / 255 }
local Q_RED = { 0xC7 / 255, 0x4A / 255, 0x3C / 255 }
local Q_PIN = "Interface\\AddOns\\DungeonsForever\\Media\\Pins\\EntryPin"
local Q_ROWSEL = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\DF_RowSelGradFac"
local Q_INK_DIM = (_G.DF_NS.VisualComp.Code("9a9a9a"))
local Q_INK_GREY = (_G.DF_NS.VisualComp.Code("8c8c8c"))
local Q_INK_GOLD = (_G.DF_NS.VisualComp.Code("ffd100"))
_G.DF_NS.VisualComp.OnRefresh(function()
    Q_INK_DIM = _G.DF_NS.VisualComp.Text(Q_INK_DIM)
    Q_INK_GREY = _G.DF_NS.VisualComp.Text(Q_INK_GREY)
    Q_INK_GOLD = _G.DF_NS.VisualComp.Text(Q_INK_GOLD)
end)
local Q_END = "|r"

local function Cfg()
    local db = ns.FactionDB()
    db.factions = db.factions or {}
    local c = db.factions
    if c.ally == nil then c.ally = true end
    if c.enemy == nil then c.enemy = false end
    if c.neutral == nil then c.neutral = true end
    if c.search == nil then c.search = "" end
    if type(c.fav) ~= "table" then c.fav = {} end
    return c
end

local function PlayerSide()
    local ok, side = pcall(UnitFactionGroup, "player")
    if ok and side == "Horde" then return "horde" end
    return "alliance"
end

local function NumStr(n)
    n = floor(tonumber(n) or 0)
    local neg = n < 0
    if neg then n = -n end
    local s = tostring(n)
    local rev = s:reverse():gsub("(%d%d%d)", "%1,")
    local out = rev:reverse()
    if out:sub(1, 1) == "," then out = out:sub(2) end
    return (neg and "-" or "") .. out
end

local function TextW(s)
    local w = 0
    local bytes = { string.byte(s, 1, #s) }
    for _, ch in ipairs(bytes) do
        if ch >= 128 then w = w + 13 else w = w + 7 end
    end
    return w
end

local function StandingIdx(v)
    v = tonumber(v) or 0
    for i = #STANDINGS, 1, -1 do
        if v >= STANDINGS[i].bottom then return i end
    end
    return 1
end

local function VisPos(v)
    v = tonumber(v) or 0
    if v <= STANDINGS[1].bottom then return 0 end
    if v >= STANDINGS[#STANDINGS].top then return VIS_TOTAL end
    for i = #STANDINGS, 1, -1 do
        local t = STANDINGS[i]
        if v >= t.bottom then
            return VIS_CUM[i] + (v - t.bottom) / t.span * t.vis
        end
    end
    return 0
end

local function FacData(id)
    if type(id) == "number" and type(C_Reputation) == "table" and type(C_Reputation.GetFactionDataByID) == "function" then
        local ok, d = pcall(C_Reputation.GetFactionDataByID, id)
        if ok and type(d) == "table" then return d end
    end
    return nil
end

local function FacName(x)
    local d = FacData(x.id)
    if d and type(d.name) == "string" and d.name ~= "" then return d.name end
    if type(x.id) == "number" and type(GetFactionInfoByID) == "function" then
        local ok, nm = pcall(GetFactionInfoByID, x.id)
        if ok and type(nm) == "string" and nm ~= "" then return nm end
    end
    return x.name or ""
end

local function ClientDesc(x)
    local d = FacData(x.id)
    if d and type(d.description) == "string" and d.description ~= "" then return d.description end
    if type(x.id) == "number" and type(GetFactionInfoByID) == "function" then
        local ok, _, desc = pcall(GetFactionInfoByID, x.id)
        if ok and type(desc) == "string" and desc ~= "" then return desc end
    end
    return nil
end

local function LiveValue(id)
    if type(id) ~= "number" then return nil end
    local earned
    local d = FacData(id)
    if d then
        if type(d.currentStanding) == "number" then
            earned = d.currentStanding
        elseif type(d.earnedValue) == "number" then
            earned = d.earnedValue
        end
    end
    if not earned and type(GetFactionInfoByID) == "function" then
        local ok, _, _, _, _, _, ev = pcall(GetFactionInfoByID, id)
        if ok and type(ev) == "number" then earned = ev end
    end
    if not earned then return nil end
    if earned < STANDINGS[1].bottom then earned = STANDINGS[1].bottom end
    if earned > STANDINGS[#STANDINGS].top then earned = STANDINGS[#STANDINGS].top end
    return earned
end

local function FacBySel(sel)
    if type(sel) ~= "number" then return nil end
    for _, x in ipairs(FD) do
        if x.id == sel then return x end
    end
    return nil
end

local function QMLoc(x)
    if not (type(x) == "table" and type(x.id) == "number") then return nil end
    local q = type(ns.FactionQM) == "table" and ns.FactionQM[x.id]
    if type(q) == "table" and type(q[1]) == "number" and type(q[2]) == "number"
        and type(q[3]) == "number" and type(q[4]) == "number" then
        return q[1], q[2], q[3], q[4]
    end
    return nil
end

function FV:MarkQM()
    local x = FacBySel(Cfg().sel)
    local npc, mapID, qx, qy = QMLoc(x)
    if not npc then
        if UIErrorsFrame and UIErrorsFrame.AddMessage then
            pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, L["未收录该阵营的军需官位置"], 1, 0.4, 0.4)
        end
        return
    end
    if C_Map and C_Map.SetUserWaypoint and _G.CreateVector2D
        and (not C_Map.CanSetUserWaypointOnMap or C_Map.CanSetUserWaypointOnMap(mapID)) then
        local wp = { uiMapID = mapID, position = _G.CreateVector2D(qx / 100, qy / 100) }
        pcall(C_Map.SetUserWaypoint, wp)
        if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
            pcall(C_SuperTrack.SetSuperTrackedUserWaypoint, false)
        end
    end
    if C_Map and C_Map.OpenWorldMap then
        pcall(C_Map.OpenWorldMap, mapID)
    elseif OpenWorldMap then
        pcall(OpenWorldMap, mapID)
    end
end

function FV:SyncFav()
    local fb = FV.favBtn
    if not fb then return end
    local x = FacBySel(Cfg().sel)
    local on = (x and Cfg().fav[x.id]) and true or false
    fb:SetText(on and L["已收藏"] or L["收藏"])
    SetButtonSelected(fb, on, "tab")
end

function FV:ToggleFav()
    local x = FacBySel(Cfg().sel)
    if not x then return end
    local c = Cfg()
    if c.fav[x.id] then c.fav[x.id] = nil else c.fav[x.id] = true end
    ns.PlaySound(1)
    FV:SyncFav()
    FV:PaintList()
end

function FV:ShowQMTip(owner)
    if not GameTooltip then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:AddLine(L["点击：在地图上标记军需官位置"],_G.DF_NS.VisualComp.RGB( 1, 0.82, 0))
    local x = FacBySel(Cfg().sel)
    local npc, mapID, qx, qy = QMLoc(x)
    if npc then
        local zn = ""
        if C_Map and C_Map.GetMapInfo then
            local ok, mi = pcall(C_Map.GetMapInfo, mapID)
            if ok and type(mi) == "table" and type(mi.name) == "string" then zn = mi.name .. " " end
        end
        GameTooltip:AddLine(zn .. format("%.1f, %.1f", qx, qy),_G.DF_NS.VisualComp.RGB( 0.75, 0.75, 0.75))
    else
        GameTooltip:AddLine(L["未收录该阵营的军需官位置"],_G.DF_NS.VisualComp.RGB( 0.6, 0.6, 0.6))
    end
    GameTooltip:Show()
end

local function SideAllowed(x, pside, c)
    if x.side == "neutral" then return c.neutral and true or false end
    if x.side == pside then return c.ally and true or false end
    return c.enemy and true or false
end

local FACTION_ALIAS = {
    [890] = { "战歌峡谷", "银翼哨兵" },
    [889] = { "战歌峡谷" },
    [730] = { "奥特兰克", "奥特兰克山谷" },
    [729] = { "奥特兰克", "奥特兰克山谷" },
}

local function SearchHit(x, needle)
    if needle == "" then return true end
    local nd = needle:lower()
    local nm = FacName(x):lower()
    if nm:find(nd, 1, true) then return true end
    local fb = (x.name or ""):lower()
    if fb:find(nd, 1, true) then return true end
    local al = FACTION_ALIAS[x.id]
    if al then
        for _, k in ipairs(al) do
            if k:lower():find(nd, 1, true) then return true end
        end
    end
    return false
end

local BATTLE_FACTION = {
    [509] = { src = "battle", bg = "ab", side = "A" },
    [510] = { src = "battle", bg = "ab", side = "H" },
    [890] = { src = "battle", bg = "wsg", side = "A" },
    [889] = { src = "battle", bg = "wsg", side = "H" },
    [730] = { src = "battle", bg = "av", side = "A" },
    [729] = { src = "battle", bg = "av", side = "H" },
    [2799] = { src = "spear", side = "A" },
    [2798] = { src = "spear", side = "H" },
}

local function EnsurePvPData()
    if type(ns.PvPSetData) == "table" then return ns.PvPSetData end
    local loader
    if type(C_AddOns) == "table" and type(C_AddOns.LoadAddOn) == "function" then
        loader = function() C_AddOns.LoadAddOn("DungeonsForeverPvP") end
    else
        local legacy = rawget(_G, "LoadAddOn")
        if type(legacy) == "function" then loader = function() legacy("DungeonsForeverPvP") end end
    end
    if loader then pcall(loader) end
    return type(ns.PvPSetData) == "table" and ns.PvPSetData or nil
end

local function BattleRewards(x)
    local m = type(x) == "table" and BATTLE_FACTION[x.id]
    if not m then return nil end
    local pv = EnsurePvPData()
    if not pv then return nil end
    local src = (m.src == "spear") and pv.spear or (type(pv.battle) == "table" and pv.battle[m.bg])
    if type(src) ~= "table" then return nil end
    local out = {}
    local any = false
    for _, key in ipairs(REWARD_TIERS) do
        local tier = src[key]
        local ids = type(tier) == "table" and (tier[m.side] or tier.A)
        if type(ids) == "table" and #ids > 0 then out[key] = ids; any = true end
    end
    if not any then return nil end
    return out
end

local function RewardsOf(x)
    if type(x) ~= "table" then return nil end
    local r = BattleRewards(x)
    if r then return r end
    return x.rewards
end

local function HasRewards(x)
    local r = RewardsOf(x)
    if type(r) ~= "table" then return false end
    for _, key in ipairs(REWARD_TIERS) do
        local ids = r[key]
        if type(ids) == "table" and #ids > 0 then return true end
    end
    return false
end

local function QuestSideKey(x, pside)
    if type(x) == "table" then
        if x.side == "horde" then return "H" end
        if x.side == "alliance" then return "A" end
    end
    return pside == "horde" and "H" or "A"
end

local function HasFactionQuests(x, pside)
    local qs = type(ns.FactionQuests) == "table" and ns.FactionQuests[x.id]
    if type(qs) == "table" and #qs > 0 then return true end
    local DB = ns.LocalQuestDB
    if not (DB and type(DB.GetFactionQuests) == "function") then return false end
    if type(DB.IsReqReady) == "function" and not DB.IsReqReady() then return false end
    local ids = DB.GetFactionQuests(x.id, QuestSideKey(x, pside))
    return type(ids) == "table" and #ids > 0
end

local function PassFilter(x, pside, c)
    if not SideAllowed(x, pside, c) then return false end
    if not HasRewards(x) and not HasFactionQuests(x, pside) then return false end
    return SearchHit(x, c.search or "")
end

local function WheelTo(scroll, child, delta)
    if DG and DG.WheelScroll then
        DG.WheelScroll(scroll, child, delta)
    end
end

local function Cull(scroll, items)
    if not (scroll and items and scroll.IsShown and scroll:IsShown()) then return end
    local gt = scroll.GetTop and scroll:GetTop()
    if type(gt) ~= "number" then return end
    local viewH = scroll.GetHeight and scroll:GetHeight()
    if type(viewH) ~= "number" then return end
    local v = scroll.GetVerticalScroll and scroll:GetVerticalScroll() or 0
    if type(v) ~= "number" then v = 0 end
    local top, bot = v - 2, v + viewH + 2
    for _, f in ipairs(items) do
        if not f.__active then
            f:Hide()
        else
            local vt = f.__vtop
            if type(vt) == "number" then
                if (vt + (f.__vh or 20)) > top and vt < bot then f:Show() else f:Hide() end
            end
        end
    end
end

local NAME_FS_MAX = 14
local NAME_FS_MIN = 9
local NAME_FS_FLAGS = ""

local function ApplyFont(f, fs)
    if f.__nameFS == fs then return end
    f.__nameFS = fs
    if not ns.FONT then return end
    if not pcall(f.SetFont, f, ns.FONT, fs, NAME_FS_FLAGS) then
        pcall(f.SetFont, f, ns.FONT, fs)
    end
end

local function FitNameFS(f, nm, budget)
    if type(nm) ~= "string" or nm == "" then return NAME_FS_MAX end
    if type(budget) ~= "number" or budget <= 0 then budget = 131 end
    local fs = NAME_FS_MAX
    ApplyFont(f, fs)
    f:SetText(nm)
    local w = f.GetStringWidth and f:GetStringWidth() or 0
    if type(w) ~= "number" then w = 0 end
    while w > budget and fs > NAME_FS_MIN do
        fs = fs - 1
        ApplyFont(f, fs)
        f:SetText(nm)
        w = f.GetStringWidth and f:GetStringWidth() or 0
        if type(w) ~= "number" then w = 0 end
    end
    if w > budget and fs <= NAME_FS_MIN and f.GetUnboundedStringWidth then
        local uw = f:GetUnboundedStringWidth()
        if type(uw) == "number" and uw > 0 then w = uw end
    end
    return fs
end

local CLASS_IEX = {}
local CLASS_ALIAS = {
    ["战士"] = "WARRIOR", ["圣骑士"] = "PALADIN", ["猎人"] = "HUNTER",
    ["盗贼"] = "ROGUE", ["潜行者"] = "ROGUE",
    ["牧师"] = "PRIEST",
    ["萨满"] = "SHAMAN", ["萨满祭司"] = "SHAMAN",
    ["法师"] = "MAGE", ["术士"] = "WARLOCK", ["德鲁伊"] = "DRUID",
    ["死亡骑士"] = "DEATHKNIGHT", ["武僧"] = "MONK",
    ["恶魔猎手"] = "DEMONHUNTER", ["唤魔师"] = "EVOKER",
}

local function ClassTokenOf(name)
    if type(name) ~= "string" or name == "" then return nil end
    local t = CLASS_ALIAS[name]
    if t then return t end
    local TOK = DG and DG.QCLASS_TOKEN
    if type(TOK) == "table" then
        t = TOK[name]
        if t then return t end
    end
    return nil
end

local function ClassIconPath(token)
    local p = CLASS_IEX[token]
    if p then return p end
    if type(token) ~= "string" or token == "" then return nil end
    local low = token:sub(1, 1) .. token:sub(2):lower()
    p = "Interface\\Icons\\ClassIcon_" .. low
    CLASS_IEX[token] = p
    return p
end

local function NameWaitAdd(id)
    if type(id) ~= "number" then return end
    local f = FV.nameCand
    if type(f) ~= "table" then f = {} FV.nameCand = f end
    f[id] = true
end

local function NameWaitDrop(id)
    local f = FV.nameCand
    if type(f) ~= "table" then return end
    f[id] = nil
end

local CLS_CACHE = {}
local clsScan

local function TipReady(tt)
    for i = 1, (tt:NumLines() or 0) do
        local fs = _G[tt:GetName() .. "TextLeft" .. i]
        local txt = fs and fs:GetText()
        if type(txt) == "string" and (txt:find("正在获取物品信息", 1, true)
            or txt:find("retrieving item information", 1, true)) then
            return false
        end
    end
    return true
end

local function TipClassScan(id, tt)
    if type(id) ~= "number" then return nil end
    local hit = CLS_CACHE[id]
    if hit ~= nil then return hit or nil end
    if not (tt and tt.NumLines) then return nil end
    if not TipReady(tt) then return nil end
    if DG and DG.ItemCached and not DG.ItemCached(id) then return nil end
    local found
    for i = 1, (tt:NumLines() or 0) do
        local fs = _G[tt:GetName() .. "TextLeft" .. i]
        local txt = fs and fs:GetText()
        if type(txt) == "string" then
            local name = txt:match("^职业：%s*(.+)$") or txt:match("^职业:%s*(.+)$")
            if name then found = name break end
        end
    end
    CLS_CACHE[id] = found or false
    return found
end

local RC = ns.FactionRecipeClass

local function ClassSettled(id)
    if type(id) ~= "number" then return false end
    if type(RC) == "table" and RC[id] then return true end
    return CLS_CACHE[id] ~= nil
end

local function ClassOfItem(id)
    if type(id) ~= "number" then return nil end
    if type(RC) == "table" then
        local row = RC[id]
        if row then return row[2], row[1] end
    end
    local hit = CLS_CACHE[id]
    if hit ~= nil then return hit or nil end
    if not clsScan then
        local ok, f = pcall(CreateFrame, "GameTooltip", "DFFactionClassTip", UIParent, "GameTooltipTemplate")
        if ok then clsScan = f end
    end
    if not clsScan then return nil end
    clsScan:SetOwner(UIParent, "ANCHOR_NONE")
    local ok2 = pcall(clsScan.SetItemByID, clsScan, id)
    if not ok2 then
        local link = DG and DG.ItemLink and DG.ItemLink(id)
        if link then pcall(clsScan.SetHyperlink, clsScan, link) end
    end
    local name = TipClassScan(id, clsScan)
    clsScan:Hide()
    return name
end

local CLASS_ORDER = {
    WARRIOR = 1, PALADIN = 2, HUNTER = 3, ROGUE = 4, PRIEST = 5,
    SHAMAN = 6, MAGE = 7, WARLOCK = 8, DRUID = 9,
    DEATHKNIGHT = 10, MONK = 11, DEMONHUNTER = 12, EVOKER = 13,
}

local function ClassSortKey(id)
    local name = ClassOfItem(id)
    local token = name and ClassTokenOf(name) or nil
    if not token then return 99, "" end
    return CLASS_ORDER[token] or 98, token
end

local function EnsureClassIcon(f)
    if f.clsTex then return f.clsTex end    local t = f:CreateTexture(nil, "ARTWORK")
    t:SetSize(16, 16)
    t:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(t) end
    t:Hide()
    f.clsTex = t
    return t
end

function FV:PaintClassTag(f, id)
    local t = EnsureClassIcon(f)
    local name = ClassOfItem(id)
    local token = name and ClassTokenOf(name) or nil
    local path = ClassIconPath(token)
    f.__cls = path and name or nil
    if not path then
        t:Hide()
        if type(id) == "number" and not ClassSettled(id) then
            NameWaitAdd(id)
            if DG and DG.RequestItem then DG.RequestItem(id) end
        end
        return
    end
    t:ClearAllPoints()
    t:SetPoint("TOPRIGHT", f, "TOPRIGHT", -8, -24)
    t:SetTexture(path)
    t:Show()
end

local NAMEWAIT_RETRY = { 0.3, 1, 2.5 }

local function NameWaitReset()
    FV.nameCand = nil
    FV.nameWaitT = nil
    FV.nameWaitN = 0
end

local function NamePending(id)
    if DG and DG.ItemCached and not DG.ItemCached(id) then return true end
    if not ClassSettled(id) then return true end
    return false
end
local function NameWaitSync()
    local f = FV.nameCand
    local any, all = false, true
    if type(f) == "table" then
        for id in pairs(f) do
            any = true
            if NamePending(id) then all = false end
        end
    end
    if not any then
        NameWaitReset()
        return
    end
    FV.nameWaitMiss = not all and true or nil
end

local function NameWaitFlush()
    FV.nameWaitT = nil
    local miss = FV.nameWaitMiss
    FV.nameWaitMiss = nil
    if not miss then return end
    if not (FV.built and FV.page and FV.page.IsShown and FV.page:IsShown()) then
        NameWaitReset()
        return
    end
    local k = (tonumber(FV.nameWaitN) or 0) + 1
    if k > #NAMEWAIT_RETRY then return end
    FV.nameWaitN = k
    if not (type(C_Timer) == "table" and type(C_Timer.After) == "function") then return end
    FV.nameWaitT = true
    C_Timer.After(NAMEWAIT_RETRY[k], function()
        FV.nameWaitT = nil
        if FV.built and FV.page and FV.page.IsShown and FV.page:IsShown() then
            FV.RequestRender()
        end
    end)
end

local function NameWaitArm()
    if not FV.nameWaitMiss then return end
    if FV.nameWaitT then return end
    local done = tonumber(FV.nameWaitN) or 0
    if done >= #NAMEWAIT_RETRY then return end
    FV.nameWaitN = done
    FV.nameWaitT = "pending"
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(0, NameWaitFlush)
    else
        FV.nameWaitT = nil
        NameWaitFlush()
    end
end

local function RoundBG(f, r, color)
    if HUI then
        local fill, border, covers = ns.hui.BuildRoundedBG(f, r, color or ns.hui.layer.L1, "both", true, 1)
        if ns.ForeverSkin and color == ns.hui.layer.L1 then ns.ForeverSkin.Card(f,fill,border,nil,true) end
        return fill, border, covers
    end
    f.edge = f:CreateTexture(nil, "BACKGROUND")
    f.edge:SetAllPoints(f)
    f.edge:SetColorTexture(1, 1, 1, 0.10)
    f.bg = f:CreateTexture(nil, "BACKGROUND", nil, 1)
    f.bg:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
    f.bg:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -1, 1)
    f.bg:SetColorTexture(_G.DF_NS.VisualComp.RGB(0x10 / 255, 0x13 / 255, 0x1A / 255, 1))
    return nil, nil
end

local function MakeChip(parent)
    if ns.hui and ns.hui.MakeSolidChip then
        local f = ns.hui.MakeSolidChip(parent, nil, ns.hui.ChipH(14))
        f.txt = f.t
        f.__border = f.__chipBorder
        return f
    end
    local f = CreateFrame("Frame", nil, parent)
    f:SetHeight(20)
    local fill, border = RoundBG(f, 6, HUI and ns.hui.layer.L2 or nil)
    f.__border = border
    f.txt = MakeFS(f, 14, C_TEXT, "CENTER")
    f.txt:SetAllPoints(f)
    f.txt:SetWordWrap(false)
    return f
end

local function PaintChip(f, text, color)
    f.txt:SetText(text)
    local tw = (f.txt.GetStringWidth and f.txt:GetStringWidth()) or TextW(text)
    if type(tw) ~= "number" or tw <= 0 then tw = TextW(text) end
    local pad = (ns.hui and ns.hui.CHIP_S_PAD) or 5
    local minw = (ns.hui and ns.hui.CHIP_S_MIN_W) or 24
    f:SetWidth(math.max(tw + pad * 2, minw))
    if f.__chipFill and ns.hui and ns.hui.PaintSolidFill and ns.hui.ChipSolidBase then
        local ink = color or { 0.64, 0.61, 0.55 }
        ns.hui.PaintSolidFill(f.__chipFill, ns.hui.ChipSolidBase(ink))
        if f.__chipBorder then
            for _, t in ipairs(f.__chipBorder) do
                t:SetVertexColor(_G.DF_NS.VisualComp.RGB(ink[1], ink[2], ink[3]))
                t:SetAlpha(1)
            end
        end
        f.txt:SetTextColor(1, 1, 1)
        return
    end
    if f.__border and color then
        for _, t in ipairs(f.__border) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3])) end
    end
    if color then
        f.txt:SetTextColor(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3]))
    else
        f.txt:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
    end
end

FV.WIN_BUF = 3
FV.ROW_PITCH = FV.ROW_H + FV.LIST_GAP
FV.ROW_INIT = 8

local function ShowRowTip(row)
    if not (ns.ForeverSkin and ns.ForeverSkin.IsActive()) then
        if row.__tip and SetTip then
            SetTip(row, row.__tip)
            row.__staticTip = true
        end
        return
    end
    local tip = _G.GameTooltip
    if not tip then return end
    local title = row.name:IsTruncated() and row.name:GetText()
    if not title and not row.__tip then return end
    tip:SetOwner(row, "ANCHOR_RIGHT")
    tip:ClearLines()
    if title and not row.__fid then tip:AddLine(title,1,1,1,true) end
    if row.__tip then tip:AddLine(row.__tip,1,1,1,true) end
    tip:Show()
end

local function EnterRow(self)
    FV:CardHover(self, true)
    ShowRowTip(self)
end

local function LeaveRow(self)
    FV:CardHover(self, false)
    GameTooltip:Hide()
end

local function BindRowHover(r)
    r:SetScript("OnEnter", EnterRow)
    r:SetScript("OnLeave", LeaveRow)
    r.__staticTip = nil
end

local function MakeRow(parent)
    local r = CreateFrame("Button", nil, parent)
    r:SetSize(FV.LROW_W, FV.ROW_H)
    if HUI and ns.hui.HuiCardFX then
        ns.hui.HuiCardFX(r, 6, 2)
    end
    r.name = MakeFS(r, 14, C_TEXT, "LEFT")
    r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 8, -2)
    r.name:SetWidth(FV.LROW_W - 60)
    r.name:SetWordWrap(false)
    r.sub = MakeFS(r, 12, C_GREY, "LEFT")
    r.sub:SetPoint("TOPLEFT", r, "TOPLEFT", 8, -22)
    r.sub:SetWidth(FV.LROW_W - 16 - 96)
    r.sub:SetWordWrap(false)
    r.badge = MakeFS(r, 14, C_TEXT, "RIGHT")
    r.badge:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -11)
    r:EnableMouse(true)
    BindRowHover(r)
    r:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        FV:SelectFaction(self.__fid)
    end)
    r:SetScript("OnMouseWheel", function(_, delta)
        WheelTo(FV.lScroll, FV.lChild, delta)
        FV:CullLeft()
    end)
    r:Hide()
    return r
end

local function QuestListOf(fid)
    local all = type(ns.FactionQuests) == "table" and ns.FactionQuests[fid] or nil
    if type(all) == "table" then
        FV:HydrateQuests(all)
        return all
    end
    if type(FV.AutoListOf) == "function" then
        return FV:AutoListOf(fid)
    end
    return nil
end

local function NpcInfo(nid)
    local n = type(ns.FactionNpcs) == "table" and ns.FactionNpcs[nid] or nil
    return type(n) == "table" and n or nil
end

local function NpcName(nid)
    local n = NpcInfo(nid)
    if n and type(n.name) == "string" and n.name ~= "" then return n.name end
    local DB = ns.LocalQuestDB
    if nid and DB and type(DB.QueryNPCSingle) == "function" then
        local ok, nm = pcall(DB.QueryNPCSingle, nid, "name")
        if ok and type(nm) == "string" and nm ~= "" then return nm end
    end
    return format(L["NPC #%d"], nid or 0)
end

local function NpcLoc(nid)
    local n = NpcInfo(nid)
    if not n then return nil end
    if type(n.x) == "number" and type(n.y) == "number" then
        return { type(n.map) == "number" and n.map or 1443, n.x, n.y }
    end
    return nil
end

local function QNameByID(id)
    if id and DG and DG.QuestName then
        local ok, nm = pcall(DG.QuestName, id)
        if ok and type(nm) == "string" and nm ~= "" then return nm end
    end
    local DB = ns.LocalQuestDB
    if id and DB and type(DB.QueryQuestSingle) == "function" then
        local ok, nm = pcall(DB.QueryQuestSingle, id, "name")
        if ok and type(nm) == "string" and nm ~= "" then return nm end
    end
    return format(L["任务 #%d"], id or 0)
end

local function QName(q)
    local id = (type(q.id) == "table") and (q.id[1] or q.id[2]) or nil
    return QNameByID(id)
end

function FV:SideOfQuest(g, id)
    local mask = g and g.requiredRaces or 0
    if mask <= 0 then
        local x = ns.QuestExtra and ns.QuestExtra[id]
        if type(x) == "table" then
            if x[4] == "A" then return "ally" end
            if x[4] == "H" then return "horde" end
        end
        return "both"
    end
    local DB = ns.LocalQuestDB
    local s = DB and DB.RacesOf and DB.RacesOf(mask) or ""
    local a = s:find("人类", 1, true) or s:find("矮人", 1, true) or s:find("暗夜精灵", 1, true) or s:find("侏儒", 1, true)
    local h = s:find("兽人", 1, true) or s:find("亡灵", 1, true) or s:find("牛头人", 1, true) or s:find("巨魔", 1, true)
    if a and h then return "both" end
    if a then return "ally" end
    if h then return "horde" end
    return "both"
end

function FV:FillQuestObj(q)
    if q.obj ~= nil then return true end
    local id = type(q.id) == "table" and (q.id[1] or q.id[2]) or nil
    if not id then return false end
    if not (DG and DG.QuestDescription) then return false end
    pcall(DG.AskQuestData, id)
    local ok, od = pcall(DG.QuestDescription, id)
    if ok and type(od) == "string" and od ~= "" then
        q.obj = od
        return true
    end
    return false
end

function FV:ScheduleHydrate()
    if FV.__hydTimer or FV.__hydChecking then return end
    local n = tonumber(FV.__hydTries) or 0
    if n >= 30 then return end
    FV.__hydTries = n + 1
    FV.__hydTimer = true
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(0.5, function()
            FV.__hydTimer = nil
            if FV.built and FV.page and FV.page.IsShown and FV.page:IsShown() then
                local before = tonumber(FV.__hydSeq) or 0
                local fid = Cfg().sel
                local list = type(ns.FactionQuests) == "table" and ns.FactionQuests[fid] or nil
                FV.__hydChecking = true
                if type(list) == "table" then
                    for i = 1, #list do
                        local row = list[i]
                        if type(row) == "table" then FV:HydrateRow(row) end
                    end
                end
                FV.__hydChecking = nil
                if (tonumber(FV.__hydSeq) or 0) ~= before then
                    FV.RequestRender()
                else
                    FV:ScheduleHydrate()
                end
            end
        end)
    else
        FV.__hydTimer = nil
    end
end

function FV:ScheduleNameRefresh()
    if FV.__qnT then return end
    local n = tonumber(FV.__qnTries) or 0
    if n >= 30 then return end
    FV.__qnTries = n + 1
    FV.__qnT = true
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(0.5, function()
            FV.__qnT = nil
            if FV.built and FV.page and FV.page.IsShown and FV.page:IsShown() then
                FV:RefreshListNames()
            end
        end)
    else
        FV.__qnT = nil
    end
end

function FV:RefreshListNames()
    if type(FV.qRows) ~= "table" then return end
    local miss = false
    for i = 1, #FV.qRows do
        local r = FV.qRows[i]
        if r.__active and r.__qid and not r.__kind then
            local qn = QNameByID(r.__qid)
            if qn ~= r.name:GetText() then
                r.name:SetText(qn)
            end
            if qn == format(L["任务 #%d"], r.__qid) then miss = true end
        end
    end
    if miss then FV:ScheduleNameRefresh() end
end

function FV:ScheduleDetailRefresh(q)
    if not q then return end
    if FV.__qdRef ~= q then
        FV.__qdRef = q
        FV.__qdTries = 0
        FV.__qdGen = (FV.__qdGen or 0) + 1
    end
    local gen = FV.__qdGen or 0
    if FV.__qdT == gen then return end
    local n = tonumber(FV.__qdTries) or 0
    if n >= 30 then return end
    FV.__qdTries = n + 1
    FV.__qdT = gen
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(0.5, function()
            if FV.__qdT ~= gen then return end
            FV.__qdT = nil
            if FV.__qdRef ~= q then return end
            if not (FV.built and FV.page and FV.page.IsShown and FV.page:IsShown() and FV:Tab() == "quest") then return end
            local before = tonumber(FV.__hydSeq) or 0
            if not q.__hyd then FV:HydrateRow(q) end
            if q.obj == nil and FV:FillQuestObj(q) then FV.__hydSeq = (tonumber(FV.__hydSeq) or 0) + 1 end
            if (tonumber(FV.__hydSeq) or 0) ~= before then FV:PaintQuestDetail() end
            if (not q.__hyd) or q.obj == nil then FV:ScheduleDetailRefresh(q) end
        end)
    else
        FV.__qdT = nil
    end
end

function FV:HydrateRow(q)
    local ver = tonumber(ns.__SearchDataVer) or 0
    if q.__hyd then
        if q.__hydVer ~= ver then
            q.__hyd = nil
        else
            if q.obj == nil then
                if FV:FillQuestObj(q) then
                    FV.__hydSeq = (tonumber(FV.__hydSeq) or 0) + 1
                elseif q.__auto then
                    FV:ScheduleDetailRefresh(q)
                else
                    FV:ScheduleHydrate()
                end
            end
            return
        end
    end
    local DB = ns.LocalQuestDB
    if not (type(DB) == "table" and type(DB.GetQuest) == "function" and type(DB.GetQuestReq) == "function") then return end
    local ids = q.id
    if type(ids) ~= "table" or #ids == 0 then return end
    local gs, rqs = {}, {}
    for i = 1, #ids do
        local id = ids[i]
        local g = DB.GetQuest(id)
        local rq = DB.GetQuestReq(id)
        if type(g) ~= "table" or next(g) == nil or type(rq) ~= "table" then
            if q.__auto then FV:ScheduleDetailRefresh(q) else FV:ScheduleHydrate() end
            return
        end
        gs[i] = g
        rqs[i] = rq
    end
    if q.lv == nil then
        for i = 1, #gs do
            local v = gs[i].questLevel
            if type(v) == "number" and v > 0 then q.lv = v break end
        end
    end
    if q.req == nil then
        for i = 1, #gs do
            local v = gs[i].requiredLevel
            if type(v) == "number" and v > 0 then q.req = v break end
        end
    end
    if q.side == nil then
        local side
        for i = 1, #gs do
            local sd = FV:SideOfQuest(gs[i], ids[i])
            if side == nil then side = sd elseif side ~= sd then side = "both" end
        end
        q.side = side
    end
    if q.start == nil then
        local out, seen = {}, {}
        for i = 1, #gs do
            for _, nid in ipairs(gs[i].startedByNpc or {}) do
                if not seen[nid] then seen[nid] = true out[#out + 1] = nid end
            end
        end
        if #out > 0 then q.start = out end
    end
    if q.finish == nil then
        local out, seen = {}, {}
        for i = 1, #gs do
            for _, nid in ipairs(gs[i].finishedByNpc or {}) do
                if not seen[nid] then seen[nid] = true out[#out + 1] = nid end
            end
        end
        if #out > 0 then q.finish = out end
    end
    if q.pre == nil then
        local out, seen = {}, {}
        for i = 1, #gs do
            for _, p in ipairs(gs[i].preQuestSingle or {}) do
                if not seen[p] then seen[p] = true out[#out + 1] = p end
            end
            for _, p in ipairs(gs[i].preQuestGroup or {}) do
                if not seen[p] then seen[p] = true out[#out + 1] = p end
            end
        end
        if #out > 0 then q.pre = out end
    end
    if q.rep == nil then
        local out, seen = {}, {}
        for i = 1, #rqs do
            local rep
            if q.__auto then
                if q.__side == "H" then rep = rqs[i].reputationRewardHorde
                else rep = rqs[i].reputationRewardAlliance end
                if rep == nil then rep = rqs[i].reputationReward end
            else
                rep = rqs[i].reputationReward
            end
            if type(rep) == "table" then
                for j = 1, #rep do
                    local p = rep[j]
                    local fid, val = p and p[1], p and p[2]
                    if fid and val then
                        local key = tostring(fid) .. ":" .. tostring(val)
                        if not seen[key] then seen[key] = true out[#out + 1] = { fid, val } end
                    end
                end
            end
        end
        if #out > 0 then q.rep = out end
    end
    if q.rp == nil then
        for i = 1, #rqs do
            if DB.RepeatableKind and DB.RepeatableKind(rqs[i].questFlags or 0, rqs[i].specialFlags or 0) then
                q.rp = true
                break
            end
        end
    end
    if q.reward == nil then
        local rw = ns.QuestRewards
        if type(rw) == "table" then
            local out, seen = {}, {}
            for i = 1, #ids do
                local r = rw[ids[i]]
                if type(r) == "table" then
                    for k = 2, #r do
                        local iid = r[k]
                        if iid and not seen[iid] then seen[iid] = true out[#out + 1] = iid end
                    end
                end
            end
            if #out > 0 then q.reward = out end
        end
    end
    if q.obj == nil then
        FV:FillQuestObj(q)
        if q.obj == nil then
            if q.__auto then FV:ScheduleDetailRefresh(q) else FV:ScheduleHydrate() end
        end
    end
    q.__hydVer = ver
    q.__hyd = true
    FV.__hydSeq = (tonumber(FV.__hydSeq) or 0) + 1
end

function FV:HydrateQuests(list)
    if type(list) ~= "table" then return end
    if list.__auto then return end
    for i = 1, #list do
        FV:HydrateRow(list[i])
    end
end

local function QMaskHas(mask, id)
    mask = tonumber(mask) or 0
    if mask <= 0 then return true end
    id = tonumber(id)
    if not id or id <= 0 then return true end
    local flag = 2 ^ (id - 1)
    return mask % (flag * 2) >= flag
end

local function QStanding(fid)
    local id = tonumber(fid)
    if not id or id <= 0 then return nil end
    local api = _G.C_Reputation
    if type(api) == "table" and type(api.GetFactionDataByID) == "function" then
        local ok, fd = pcall(api.GetFactionDataByID, id)
        if ok and type(fd) == "table" then return tonumber(fd.currentStanding) or 0 end
    end
    if type(GetFactionInfoByID) == "function" then
        local ok, _, _, st = pcall(GetFactionInfoByID, id)
        if ok and tonumber(st) then return tonumber(st) end
    end
    return nil
end

local function QDone(id)
    local api = _G.C_QuestLog
    if type(api) == "table" and type(api.IsQuestFlaggedCompleted) == "function" then
        local ok, r = pcall(api.IsQuestFlaggedCompleted, id)
        if ok and r then return true end
    end
    local q = _G.Questie
    local c = q and q.db and q.db.char and q.db.char.complete
    if type(c) == "table" and c[id] then return true end
    if DG and type(DG.QuestTurnedInSaved) == "function" then
        local ok, r = pcall(DG.QuestTurnedInSaved, id)
        if ok and r then return true end
    end
    return false
end

local function QOnLog(id)
    local api = _G.C_QuestLog
    if type(api) == "table" and type(api.IsOnQuest) == "function" then
        local ok, r = pcall(api.IsOnQuest, id)
        if ok and r then return true end
    end
    return false
end

local function QAnyDone(ids)
    if type(ids) ~= "table" then return true end
    for i = 1, #ids do
        if QDone(tonumber(ids[i])) then return true end
    end
    return false
end

local function QAllDone(ids)
    if type(ids) ~= "table" then return true end
    for i = 1, #ids do
        if not QDone(tonumber(ids[i])) then return false end
    end
    return true
end

local function QAutoState(qid, rq, rp)
    if QDone(qid) then return "completed" end
    if QOnLog(qid) then return "log" end
    local lv = tonumber(UnitLevel("player")) or 0
    if rq then
        if lv > 0 and (tonumber(rq.requiredLevel) or 0) > lv then return "later" end
        local _, _, cid = UnitClass("player")
        if not QMaskHas(rq.requiredClasses, cid) then return "inelig" end
        local _, _, rid = UnitRace("player")
        if not QMaskHas(rq.requiredRaces, rid) then return "inelig" end
        local DB = ns.LocalQuestDB
        local pre = DB and type(DB.GetQuestPrereqs) == "function" and DB.GetQuestPrereqs(qid) or nil
        if type(pre) == "table" then
            local one = pre.preQuestSingle
            if type(one) == "table" and #one > 0 and not QAnyDone(one) then return "later" end
            local all = pre.preQuestGroup
            if type(all) == "table" and #all > 0 and not QAllDone(all) then return "later" end
        end
        local minr = rq.requiredMinRep
        if type(minr) == "table" and minr[1] then
            local st = QStanding(minr[1])
            if st and st < (tonumber(minr[2]) or 0) then return "later" end
        end
        local maxr = rq.requiredMaxRep
        if type(maxr) == "table" and maxr[1] then
            local st = QStanding(maxr[1])
            if st and st >= (tonumber(maxr[2]) or 0) then return "later" end
        end
        if rp then return "repeatable" end
    end
    return "available"
end

local function QAreaName(area)
    local a = tonumber(area) or 0
    if a <= 0 then return nil end
    if C_Map and C_Map.GetAreaInfo then
        local ok, nm = pcall(C_Map.GetAreaInfo, a)
        if ok and type(nm) == "string" and nm ~= "" then return nm end
    end
    return nil
end

function FV:AutoListOf(fid)
    local x = FacBySel(fid)
    if not x then return nil end
    local DB = ns.LocalQuestDB
    if not (type(DB) == "table" and type(DB.GetFactionQuests) == "function") then return nil end
    if type(DB.IsReqReady) == "function" and not DB.IsReqReady() then return nil end
    local side = QuestSideKey(x, PlayerSide())
    local ver = tonumber(ns.__SearchDataVer) or 0
    if type(FV.__auto) ~= "table" or FV.__autoVer ~= ver then
        FV.__auto = {}
        FV.__autoVer = ver
    end
    local key = fid .. ":" .. side
    local cached = FV.__auto[key]
    if cached ~= nil then
        if cached == false then return nil end
        return cached
    end
    local ids = DB.GetFactionQuests(fid, side)
    if type(ids) ~= "table" or #ids == 0 then
        FV.__auto[key] = false
        return nil
    end
    local rows = {}
    for i = 1, #ids do
        local qid = ids[i]
        local rq = DB.GetQuestReq(qid)
        local q = { id = { qid }, tier = "all", __auto = true, __side = side }
        if rq then
            if rq.questLevel and rq.questLevel > 0 then q.lv = rq.questLevel end
            if rq.requiredLevel and rq.requiredLevel > 0 then q.req = rq.requiredLevel end
            local rep
            if side == "H" then rep = rq.reputationRewardHorde
            elseif side == "A" then rep = rq.reputationRewardAlliance end
            if rep == nil then rep = rq.reputationReward end
            if type(rep) == "table" and #rep > 0 then
                local cp = {}
                for j = 1, #rep do cp[j] = { rep[j][1], rep[j][2] } end
                q.rep = cp
            end
            if type(DB.RepeatableKind) == "function" then
                q.rp = DB.RepeatableKind(rq.questFlags, rq.specialFlags)
            end
            if type(rq.requiredMinRep) == "table" and rq.requiredMinRep[1] then
                q.minRep = { rq.requiredMinRep[1], rq.requiredMinRep[2] }
            end
            if type(rq.requiredMaxRep) == "table" and rq.requiredMaxRep[1] then
                q.maxRep = { rq.requiredMaxRep[1], rq.requiredMaxRep[2] }
            end
            q.side = FV:SideOfQuest({ requiredRaces = rq.requiredRaces }, qid)
            local za = tonumber(rq.zoneOrSort) or 0
            if za > 0 then q.zone = za end
        end
        q.zone = q.zone or 0
        q.zoneName = QAreaName(q.zone) or L["其他"]
        q.state = QAutoState(qid, rq, q.rp)
        rows[#rows + 1] = q
    end
    table.sort(rows, function(a, b)
        local la, lb = a.lv or 9999, b.lv or 9999
        if la ~= lb then return la < lb end
        return a.id[1] < b.id[1]
    end)
    rows.__auto = true
    rows.__side = side
    FV.__auto[key] = rows
    return rows
end

local autoEv = CreateFrame("Frame")
autoEv:RegisterEvent("QUEST_LOG_UPDATE")
autoEv:RegisterEvent("PLAYER_LEVEL_UP")
autoEv:RegisterEvent("UPDATE_FACTION")
autoEv:RegisterEvent("PLAYER_ENTERING_WORLD")
autoEv:SetScript("OnEvent", function()
    FV.__auto = nil
    FV.__autoVer = nil
    if FV.built and FV.page and FV.page.IsShown and FV.page:IsShown() then
        FV.RequestRender()
    end
end)

local function FindQuest(list, qid)
    if not (type(list) == "table" and type(qid) == "number") then return nil end
    for _, q in ipairs(list) do
        local ids = q.id
        if type(ids) == "table" then
            for _, id in ipairs(ids) do
                if id == qid then return q end
            end
        end
    end
    return nil
end

local function QStateOf(qid)
    if qid and DG and DG.QuestBadgeState then
        local ok, st = pcall(DG.QuestBadgeState, qid)
        if ok and type(st) == "string" then return st end
    end
    return "todo"
end

local function QStateCol(st)
    if DG and DG.QStateColor then
        local ok, c = pcall(DG.QStateColor, st)
        if ok and type(c) == "table" and type(c[1]) == "number" then return c end
    end
    return C_GREY
end

local Q_TEX_DISC = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc"
local Q_TEX_TICK = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark"
local Q_TEX_IN = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkTurnIn"
local Q_TEX_ASK = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk"
local Q_TEX_EXCL = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkExcl"

local function QBadgeSpec(st)
    local g = DG or {}
    if st == "done" then return g.Q_OV_DONE, Q_TEX_TICK, { 0.043, 0.239, 0.102 } end
    if st == "ready" then return g.Q_OV_READY, Q_TEX_IN, { 0.020, 0.180, 0.172 } end
    if st == "active" then return g.Q_OV_ACT, Q_TEX_ASK, { 0.227, 0.165, 0 } end
    if st == "rep" then return g.Q_OV_REP, Q_TEX_ASK, { 0.18, 0.14, 0.26 } end
    return g.Q_OV_TODO, Q_TEX_EXCL, { 0.102, 0.102, 0.102 }
end

local function QuestXP(qid)
    local idx
    if C_QuestLog and C_QuestLog.GetLogIndexForQuestID then
        local ok, v = pcall(C_QuestLog.GetLogIndexForQuestID, qid)
        if ok and type(v) == "number" then idx = v end
    end
    if not idx and type(GetQuestLogIndexByID) == "function" then
        local ok, v = pcall(GetQuestLogIndexByID, qid)
        if ok and type(v) == "number" then idx = v end
    end
    if type(idx) == "number" and idx > 0 and type(GetQuestLogRewardXP) == "function" then
        local ok, xp = pcall(GetQuestLogRewardXP, idx)
        if ok and type(xp) == "number" then return xp end
    end
    return nil
end

local function FacNameByID(fid)
    local d = FacData(fid)
    if d and type(d.name) == "string" and d.name ~= "" then return d.name end
    if type(GetFactionInfoByID) == "function" then
        local ok, nm = pcall(GetFactionInfoByID, fid)
        if ok and type(nm) == "string" and nm ~= "" then return nm end
    end
    local x = FacBySel(fid)
    if x then return FacName(x) end
    return format("#%d", fid or 0)
end

local function TxtH(fs, fallback)
    if not fs then return fallback or 20 end
    local h = fs.GetStringHeight and fs:GetStringHeight() or 0
    if type(h) ~= "number" or h <= 0 then h = fallback or 20 end
    return h
end

local function Hex(c)
    if DG and DG.Hex then return DG.Hex(c) end
    return _G.DF_NS.VisualComp.CodeRGB(c[1], c[2], c[3])
end

local function StageOf(list)
    local d = ns.FactionDB()
    if type(list) == "table" and list.__auto then
        d.fqstage = "all"
        return "all"
    end
    local st = d.fqstage
    if st ~= "buy" and st ~= "fr" and st ~= "ho" then st = "buy" end
    if type(list) == "table" then
        local hit = 0
        for _, q in ipairs(list) do
            if q.tier == st then hit = hit + 1 end
        end
        if hit == 0 then
            for _, key in ipairs(FV.QTIERS) do
                for _, q in ipairs(list) do
                    if q.tier == key then st = key hit = 1 break end
                end
                if hit > 0 then break end
            end
        end
    end
    d.fqstage = st
    return st
end

local function SelQuestOf(fid, list, stage)
    if type(list) ~= "table" then return nil end
    local d = ns.FactionDB()
    d.fqsel = d.fqsel or {}
    local want = d.fqsel[fid]
    if list.__auto then
        if not want then return nil end
        for _, q in ipairs(list) do
            local ids = q.id
            if type(ids) == "table" then
                for _, id in ipairs(ids) do
                    if id == want then return q end
                end
            end
        end
        return nil
    end
    local first
    for _, q in ipairs(list) do
        if q.tier == stage then
            if not first then first = q end
            local ids = q.id
            if want and type(ids) == "table" then
                for _, id in ipairs(ids) do
                    if id == want then return q end
                end
            end
        end
    end
    if first then
        d.fqsel[fid] = first.id[1]
        return first
    end
    return nil
end

local function MakeScrollBar(sc, ch, host)
    local bar = CreateFrame("Frame", nil, host, "BackdropTemplate")
    if HUI and ns.hui.BuildCapsule then
        ns.hui.BuildCapsule(bar, 3, ns.hui.layer.L2)
    else
        bar:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        bar:SetBackdropColor(0, 0, 0, 0.25)
        bar:SetBackdropBorderColor(1, 1, 1, 0.08)
    end
    bar:SetWidth(FV.QBAR)
    bar:SetPoint("TOPRIGHT", sc, "TOPRIGHT", 0, -2)
    bar:SetPoint("BOTTOMRIGHT", sc, "BOTTOMRIGHT", 0, 2)
    bar:SetFrameLevel((sc:GetFrameLevel() or 0) + 10)
    bar:Hide()
    local thumb = CreateFrame("Button", nil, bar)
    thumb:SetWidth(5)
    thumb:EnableMouse(true)
    local tp
    if HUI and ns.hui.BuildCapsule then
        tp = ns.hui.BuildCapsule(thumb, 2, ns.hui.layer.L4)
    else
        local tx = thumb:CreateTexture(nil, "OVERLAY")
        tx:SetAllPoints()
        tx:SetColorTexture(1, 1, 1, 0.30)
        tp = { tx }
    end
    thumb:SetScript("OnEnter", function()
        local c5 = ns.hui and ns.hui.layer and ns.hui.layer.L5
        if not (tp and c5) then return end
        for _, t in ipairs(tp) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(c5[1], c5[2], c5[3])) end
    end)
    thumb:SetScript("OnLeave", function()
        local c4 = ns.hui and ns.hui.layer and ns.hui.layer.L4
        if not (tp and c4) then return end
        for _, t in ipairs(tp) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(c4[1], c4[2], c4[3])) end
    end)
    thumb:SetPoint("TOP", bar, "TOP", 0, -1)
    local function Update()
        if not sc:IsShown() then bar:Hide() return end
        local viewH = tonumber(sc.GetHeight and sc:GetHeight())
        local contentH = tonumber(ch.GetHeight and ch:GetHeight())
        if not (viewH and contentH) or contentH <= viewH + 2 or viewH <= 0 then
            bar:Hide()
            return
        end
        bar:Show()
        local trackH = bar:GetHeight() - 2
        local maxScroll = contentH - viewH
        local v = tonumber(sc.GetVerticalScroll and sc:GetVerticalScroll()) or 0
        local frac = min(1, max(0, v / maxScroll))
        local th = max(24, trackH * viewH / contentH)
        thumb:SetHeight(th)
        thumb:ClearAllPoints()
        thumb:SetPoint("TOP", bar, "TOP", 0, -1 - frac * (trackH - th))
    end
    thumb:SetScript("OnMouseDown", function(self, btn)
        if btn ~= "LeftButton" then return end
        local scale = UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale() or 1
        local cy0 = select(2, GetCursorPosition()) / scale
        local sc0 = tonumber(sc.GetVerticalScroll and sc:GetVerticalScroll()) or 0
        self:SetScript("OnUpdate", function(self)
            local cy = select(2, GetCursorPosition()) / scale
            local trackH = bar:GetHeight() - 2
            local span = trackH - thumb:GetHeight()
            if span <= 0 then return end
            local contentH = tonumber(ch.GetHeight()) or 0
            local viewH = tonumber(sc:GetHeight()) or 0
            local maxScroll = contentH - viewH
            if maxScroll <= 0 then return end
            sc:SetVerticalScroll(min(maxScroll, max(0, sc0 + (cy0 - cy) / span * maxScroll)))
        end)
    end)
    thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    thumb:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    if ns.ForeverSkin then ns.ForeverSkin.Scroll(bar, thumb) end
    return bar, Update
end

local function MakeMapBtn(parent)
    local bt = NewButton(parent, L["地图"], 68, 24, 14)
    local t = bt:CreateTexture(nil, "OVERLAY")
    t:SetTexture(Q_PIN)
    t:SetSize(12, 12)
    t:SetPoint("LEFT", bt, "LEFT", 4, 0)
    local fs = bt:GetFontString()
    if fs then
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", bt, "TOPLEFT", 18, 0)
        fs:SetPoint("BOTTOMRIGHT", bt, "BOTTOMRIGHT", -2, 0)
        fs:SetJustifyH("CENTER")
    end
    return bt
end

local function MakeQRow(parent)
    local r = CreateFrame("Button", nil, parent)
    r:SetSize(FV.QROW_W, FV.QROW_H)
    if HUI and ns.hui.HuiCardFX then
        ns.hui.HuiCardFX(r, 6, 2)
    end
    r.tog = MakeFS(r, 16, C_GOLD, "RIGHT")
    r.tog:SetPoint("RIGHT", r, "RIGHT", -8, 0)
    r.tog:SetWidth(16)
    r.tog:SetWordWrap(false)
    r.tog:Hide()
    r.togTex = r:CreateTexture(nil, "OVERLAY")
    r.togTex:SetSize(13, 13)
    r.togTex:SetPoint("RIGHT", r, "RIGHT", -10, 0)
    r.togTex:Hide()
    r.rule = r:CreateTexture(nil, "ARTWORK")
    r.rule:SetHeight(1)
    r.rule:Hide()
    r.stDisc = r:CreateTexture(nil, "ARTWORK")
    r.stDisc:SetSize(FV.QST_H, FV.QST_H)
    r.stDisc:SetPoint("RIGHT", r, "RIGHT", -8, 0)
    r.stDisc:SetTexture(Q_TEX_DISC)
    r.stGlyph = r:CreateTexture(nil, "OVERLAY")
    r.stGlyph:SetAllPoints(r.stDisc)
    r.name = MakeFS(r, 14, C_TEXT, "LEFT")
    r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 12, -5)
    r.name:SetWidth(FV.QROW_W - 12 - FV.QST_H - 14)
    r.name:SetWordWrap(false)
    r.sub = MakeFS(r, 12, C_GREY, "LEFT")
    r.sub:SetPoint("TOPLEFT", r, "TOPLEFT", 12, -24)
    r.sub:SetWidth(FV.QROW_W - 12 - FV.QST_H - 14)
    r.sub:SetWordWrap(false)
    r:EnableMouse(true)
    BindRowHover(r)
    r:SetScript("OnClick", function(self)
        if self.__kind == "group" then
            ns.PlaySound(1)
            FV:ToggleAutoGroup(self.__key, self.__open)
            return
        end
        if not self.__qid then return end
        ns.PlaySound(1)
        FV:SelectQuest(self.__qid)
    end)
    r:SetScript("OnMouseWheel", function(_, delta)
        WheelTo(FV.qScroll, FV.qChild, delta)
        FV:PaintQuestList()
    end)
    r:Hide()
    return r
end

local function MakeQNpc(parent)
    local f = CreateFrame("Button", nil, parent)
    f:SetSize(FV.QTXT, 24)
    f:EnableMouse(true)
    f:EnableMouseWheel(true)
    f:SetScript("OnMouseWheel", function(_, delta)
        WheelTo(FV.qdScroll, FV.qdChild, delta)
        FV:CullQuestDetail()
    end)
    f.fs = MakeFS(f, 14, C_TEXT, "LEFT")
    f.fs:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
    f.fs:SetWordWrap(false)
    f.btn = MakeMapBtn(f)
    f.btn:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
    f.btn:SetScript("OnClick", function(self)
        local row = self:GetParent()
        FV:MarkNpc(row.__npc, row.__loc)
    end)
    f.btn:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(L["在地图上标记该 NPC"],_G.DF_NS.VisualComp.RGB( 1, 0.82, 0))
        GameTooltip:Show()
    end)
    f.btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f:Hide()
    return f
end

local function MakeQPre(parent)
    local f = CreateFrame("Button", nil, parent)
    f:SetSize(FV.QTXT, 30)
    if HUI and ns.hui.HuiCardFX then
        ns.hui.HuiCardFX(f, 6, 2)
    end
    f:EnableMouse(true)
    f:EnableMouseWheel(true)
    f:SetScript("OnMouseWheel", function(_, delta)
        WheelTo(FV.qdScroll, FV.qdChild, delta)
        FV:CullQuestDetail()
    end)
    f.txt = MakeFS(f, 14, C_GOLD, "LEFT")
    f.txt:SetPoint("LEFT", f, "LEFT", 10, 0)
    f.txt:SetWordWrap(false)
    f:SetScript("OnEnter", function(self)
        FV:CardHover(self, true)
    end)
    f:SetScript("OnLeave", function(self)
        FV:CardHover(self, false)
    end)
    f:SetScript("OnClick", function(self)
        if not self.__qid then return end
        ns.PlaySound(1)
        FV:SelectQuest(self.__qid)
    end)
    f:Hide()
    return f
end

local function MakeQGoal(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(FV.QTXT, 20)
    f.dot = f:CreateTexture(nil, "ARTWORK")
    f.dot:SetSize(4, 4)
    f.dot:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -8)
    f.dot:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.55, 0.55, 0.55, 1))
    f.txt = MakeFS(f, 14, C_TEXT, "LEFT")
    f.txt:SetPoint("TOPLEFT", f, "TOPLEFT", 10, 0)
    f.txt:SetWidth(FV.QTXT - 12)
    f.txt:SetWordWrap(false)
    f:Hide()
    return f
end

local function MakeQItem(parent)
    local cd = CreateFrame("Button", nil, parent)
    cd:SetSize(FV.QTXT, 44)
    if HUI and ns.hui.HuiCardFX then
        ns.hui.HuiCardFX(cd, 12, 2)
    end
    if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(cd) end
    cd.iconTex = cd:CreateTexture(nil, "ARTWORK")
    cd.iconTex:SetSize(32, 32)
    cd.iconTex:SetPoint("LEFT", cd, "LEFT", 6, 0)
    cd.iconTex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if HUI and ns.hui.RoundIcon then ns.hui.RoundIcon(cd.iconTex) end
    cd.name = MakeFS(cd, 14, C_TEXT, "LEFT")
    cd.name:SetPoint("TOPLEFT", cd, "TOPLEFT", 46, -6)
    cd.name:SetWidth(FV.QTXT - 54)
    cd.name:SetWordWrap(false)
    cd.meta = MakeFS(cd, 12, C_GREY, "LEFT")
    cd.meta:SetPoint("TOPLEFT", cd, "TOPLEFT", 46, -26)
    cd.meta:SetWordWrap(false)
    cd:EnableMouse(true)
    cd:EnableMouseWheel(true)
    cd:SetScript("OnMouseWheel", function(_, delta)
        WheelTo(FV.qdScroll, FV.qdChild, delta)
        FV:CullQuestDetail()
    end)
    cd:SetScript("OnEnter", function(self)
        FV:CardHover(self, true)
        if self.__id and DG and DG.ShowItemTip then DG.ShowItemTip(self, { self.__id }) end
    end)
    cd:SetScript("OnLeave", function(self)
        FV:CardHover(self, false)
        GameTooltip:Hide()
    end)
    cd:SetScript("OnClick", function(self, button)
        if DG and DG.ItemShiftClick then DG.ItemShiftClick(self, button) end
    end)
    cd:Hide()
    return cd
end

function FV:MarkNpc(nid, loc)
    if type(loc) ~= "table" then return end
    local mapID, qx, qy = loc[1], loc[2], loc[3]
    if type(mapID) ~= "number" or type(qx) ~= "number" or type(qy) ~= "number" then return end
    if C_Map and C_Map.SetUserWaypoint and _G.CreateVector2D then
        local wp = { uiMapID = mapID, position = _G.CreateVector2D(qx / 100, qy / 100) }
        pcall(C_Map.SetUserWaypoint, wp)
        if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
            pcall(C_SuperTrack.SetSuperTrackedUserWaypoint, false)
        end
    end
    if C_Map and C_Map.OpenWorldMap then
        pcall(C_Map.OpenWorldMap, mapID)
    elseif OpenWorldMap then
        pcall(OpenWorldMap, mapID)
    end
end

local function AwaitItem(card, id)
    if ns.ForeverSkin and ns.ForeverSkin.IsActive() then
        card.name:SetText(format(L["物品 #%d"], id))
        card.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
        if card.__nameW then ApplyFont(card.name, NAME_FS_MAX) end
    end
    NameWaitAdd(id)
    if DG and DG.RequestItem then DG.RequestItem(id) end
end

local function LayoutItemMeta(f)
    if ns.ForeverSkin and ns.ForeverSkin.IsActive() then
        local width = f.__nameW or (FV.QTXT - 54)
        if f.clsTex and f.clsTex:IsShown() then width = width - 23 end
        ns.ForeverSkin.FitLabel(f.meta, width, 12, 11)
        f.__metaFit = true
    elseif f.__metaFit then
        f.meta:SetWidth(0)
        local path, size, flags = f.meta:GetFont()
        if size ~= 12 then f.meta:SetFont(path, 12, flags or "") end
        f.__metaFit = nil
    end
end

function FV:PaintQItem(cd, id)
    cd.__id = id
    cd.__it = { id }
    local nm, ok
    if DG and DG.ItemName then nm, ok = DG.ItemName(id) end
    if ok then
        local budget = cd.__nameW or (FV.QTXT - 54)
        cd.name:SetText((DG and DG.FitText and DG.FitText(nm, 14, budget)) or nm)
        if DG and DG.QColor and DG.QualOf then
            local qr, qg, qb = DG.QColor(DG.QualOf(id))
            if qr then cd.name:SetTextColor(_G.DF_NS.VisualComp.RGB(qr, qg, qb)) end
        end
    else
        AwaitItem(cd, id)
    end
    cd.meta:SetText((DG and DG.ItemMeta and DG.ItemMeta(id)) or "")
    LayoutItemMeta(cd)
    if DG and DG.ItemIcon then cd.iconTex:SetTexture(DG.ItemIcon(id)) end
    if ns.hui and ns.hui.SetIconRing then
        local qq = (DG and DG.QualOf) and DG.QualOf(id) or nil
        ns.hui.SetIconRing(cd.iconTex, qq and { ns.hui.QColor(qq) } or nil)
    end
end

local function FitFactionRow(r, native)
    if native then
        r.name:SetWidth(FV.LROW_W-16)
        r.badge:SetPoint("TOPRIGHT",r,"TOPRIGHT",-8,-20)
        local path, size, flags = r.badge:GetFont()
        if size ~= 12 then r.badge:SetFont(path,12,flags or "") end
        r.sub:SetWidth(max(1,FV.LROW_W-24-r.badge:GetStringWidth()))
        r.sub:SetPoint("TOPLEFT",r,"TOPLEFT",8,-20)
        r.__fit = true
    elseif r.__fit then
        r.name:SetWidth(FV.LROW_W-60)
        r.badge:SetPoint("TOPRIGHT",r,"TOPRIGHT",-8,-11)
        local path, size, flags = r.badge:GetFont()
        if size ~= 14 then r.badge:SetFont(path,14,flags or "") end
        r.sub:SetPoint("TOPLEFT",r,"TOPLEFT",8,-22)
        r.sub:SetWidth(FV.LROW_W-16-96)
        r.__fit = nil
    end
end

local function FilterCaption()
    local n = FV.filterCount
    local prefix = ns.ForeverSkin and ns.ForeverSkin.IsActive() and "" or "▽ "
    return prefix .. L["筛选"] .. (n and n < #OPTS and (" " .. n) or "")
end

if ns.ForeverSkin then
    ns.ForeverSkin.OnChange(function(native)
        if FV.filterBtn then FV.filterBtn:SetText(FilterCaption()) end
        if native then
            for _, row in ipairs(FV.rows or {}) do if row.__staticTip then BindRowHover(row) end end
            for _, row in ipairs(FV.qRows or {}) do if row.__staticTip then BindRowHover(row) end end
        end
        if not (FV.built and ns.PageVisible(FV.page)) then return end
        for _, row in ipairs(FV.rows or {}) do FitFactionRow(row,native) end
        if FV:Tab() == "quest" then
            FV:PaintQuestList()
            FV:PaintQuestDetail()
        else
            for _, f in ipairs(FV.rCards or {}) do
                if f.__active then
                    if f.meta:IsShown() then
                        LayoutItemMeta(f)
                    elseif native and f.__sell then
                        FV:PaintSellCard(f, f.__id, f.__sell, f.__key)
                    end
                end
            end
        end
    end)
end

FV.Build = function(page)
    if FV.built or FV.building then return end
    FV.building = true
    ns.FactionPhased(25, coroutine.create(function()
    FV.page = page

    local leftCard = CreateFrame("Frame", nil, page)
    leftCard:SetPoint("TOPLEFT", page, "TOPLEFT", FV.X, -FV.CARD_TOP)
    leftCard:SetPoint("BOTTOMRIGHT", page, "BOTTOMLEFT", FV.X + FV.LW, FV.CARD_BOT)
    RoundBG(leftCard, 6, HUI and ns.hui.layer.L1 or nil)
    if ns.ForeverSkin then ns.ForeverSkin.Chamfer(leftCard,6) end
    FV.leftCard = leftCard
    coroutine.yield()

    local rightCard = CreateFrame("Frame", nil, page)
    rightCard:SetPoint("TOPLEFT", page, "TOPLEFT", FV.X + FV.LW + GUTTER, -FV.CARD_TOP)
    rightCard:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -FV.X, FV.CARD_BOT)
    RoundBG(rightCard, 6, HUI and ns.hui.layer.L1 or nil)
    if ns.ForeverSkin then ns.ForeverSkin.Chamfer(rightCard,6) end
    FV.rightCard = rightCard
    coroutine.yield()

    local sb = CreateFrame("Frame", nil, leftCard)
    sb:SetSize(FV.LW - FV.PAD * 2 - 88 - GUTTER, 24)
    sb:SetPoint("TOPLEFT", leftCard, "TOPLEFT", FV.PAD, -10)
    RoundBG(sb, 8, HUI and ns.hui.layer.L2 or nil)
    FV.searchBox = sb
    local eb = CreateFrame("EditBox", nil, sb)
    eb:SetAllPoints()
    eb:SetFont(ns.FONT, 11, "")
    eb:SetTextInsets(6, 6, 0, 0)
    eb:SetAutoFocus(false)
    eb:SetMaxLetters(30)
    eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    eb:SetScript("OnTextChanged", function(self)
        local c = Cfg()
        c.search = string.lower(self:GetText() or "")
        FV.searchPH:SetShown(self:GetText() == "")
        FV.RequestRender()
    end)
    FV.searchPH = MakeFS(sb, 14, C_DIM, "LEFT")
    FV.searchPH:SetPoint("LEFT", sb, "LEFT", 8, 0)
    FV.searchPH:SetText(L["搜索阵营…"])
    if ns.ForeverSkin then
        ns.ForeverSkin.Register(sb, "search", { edit = eb })
        if ns.ForeverSkin.SearchIcon then ns.ForeverSkin.SearchIcon(sb, eb, FV.searchPH) end
    end
    coroutine.yield()

    local fb = NewButton(leftCard, FilterCaption(), 88, 24, 14)
    fb:SetPoint("TOPRIGHT", leftCard, "TOPRIGHT", -FV.PAD, -10)
    SetButtonSelected(fb, false)
    fb:SetScript("OnClick", function()
        ns.PlaySound(1)
        FV:SetPopupShown(not FV.pop:IsShown())
    end)
    FV.filterBtn = fb
    if ns.ForeverSkin then ns.ForeverSkin.Dropdown(fb) end
    coroutine.yield()

    local popMask = CreateFrame("Frame", nil, page)
    popMask:SetAllPoints(page)
    popMask:EnableMouse(true)
    popMask:SetScript("OnMouseDown", function() FV:SetPopupShown(false) end)
    popMask:Hide()
    FV.popMask = popMask
    coroutine.yield()

    local pop = CreateFrame("Frame", nil, page)
    pop:SetSize(150, #OPTS * 26 + 14)
    pop:EnableMouse(true)
    pop:Hide()
    FV.pop = pop
    local fill, border, covers = RoundBG(pop, 6, HUI and ns.hui.layer.L3 or nil)
    if ns.ForeverSkin then
        ns.ForeverSkin.Menu(pop, {fill or pop.bg, border or pop.edge, covers})
        pop:HookScript("OnShow", function() ns.ForeverSkin.MenuOpen(fb, true) end)
        pop:HookScript("OnHide", function() ns.ForeverSkin.MenuOpen(fb, false) end)
    end
    FV.optRows = {}
    for i, opt in ipairs(OPTS) do
        local bt = CreateFrame("Button", nil, pop)
        bt:SetSize(136, 26)
        bt:SetPoint("TOPLEFT", pop, "TOPLEFT", 7, -7 - (i - 1) * 26)
        local boxF = CreateFrame("Frame", nil, bt)
        boxF:SetSize(18, 18)
        boxF:SetPoint("LEFT", bt, "LEFT", 4, 0)
        bt.boxF = boxF
        bt.ring = boxF:CreateTexture(nil, "ARTWORK")
        bt.ring:SetAllPoints()
        bt.ring:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckRing")
        bt.disc = boxF:CreateTexture(nil, "ARTWORK")
        bt.disc:SetAllPoints()
        bt.disc:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
        bt.tick = boxF:CreateTexture(nil, "OVERLAY")
        bt.tick:SetAllPoints()
        bt.tick:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark")
        bt.label = MakeFS(bt, 14, C_TEXT, "LEFT")
        bt.label:SetPoint("LEFT", boxF, "RIGHT", 7, 0)
        bt.label:SetText(opt.text)
        bt:SetScript("OnClick", function()
            ns.PlaySound(1)
            local c = Cfg()
            c[opt.key] = not c[opt.key]
            FV:SyncPopup()
            FV.RequestRender()
        end)
        if ns.ForeverSkin then ns.ForeverSkin.MenuRow(bt, nil, bt.label) end
        FV.optRows[i] = bt
    end
    coroutine.yield()

    local baseLv = (page.GetFrameLevel and type(page:GetFrameLevel()) == "number") and page:GetFrameLevel() or 0
    popMask:SetFrameLevel(baseLv + 30)
    pop:SetFrameLevel(baseLv + 31)

    local scroll = CreateFrame("ScrollFrame", nil, leftCard)
    scroll:SetPoint("TOPLEFT", leftCard, "TOPLEFT", FV.PAD, -44)
    scroll:SetPoint("BOTTOMRIGHT", leftCard, "BOTTOMRIGHT", -FV.PAD, FV.PAD)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(_, delta)
        WheelTo(scroll, FV.lChild, delta)
        FV:CullLeft()
    end)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(FV.LW - FV.PAD * 2, 10)
    scroll:SetScrollChild(child)
    FV.lScroll, FV.lChild = scroll, child
    scroll:SetScript("OnUpdate", function(_, dt)
        FV.__syncT = (FV.__syncT or 0) + (dt or 0)
        if FV.__syncT < 0.1 then return end
        FV.__syncT = 0
        FV:SyncHover()
    end)
    scroll:HookScript("OnShow", function() FV:CullLeft() end)
    coroutine.yield()

    local vbar = CreateFrame("Frame", nil, leftCard, "BackdropTemplate")
    if HUI and ns.hui.BuildCapsule then
        ns.hui.BuildCapsule(vbar, 3, ns.hui.layer.L2)
    else
        vbar:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        vbar:SetBackdropColor(0, 0, 0, 0.25)
        vbar:SetBackdropBorderColor(1, 1, 1, 0.08)
    end
    vbar:SetWidth(9)
    vbar:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", -1, -2)
    vbar:SetPoint("BOTTOMRIGHT", scroll, "BOTTOMRIGHT", -1, 2)
    vbar:SetFrameLevel((scroll:GetFrameLevel() or 0) + 10)
    vbar:Hide()
    local vthumb = CreateFrame("Button", nil, vbar)
    vthumb:SetWidth(6)
    vthumb:EnableMouse(true)
    local vtp = nil
    if HUI and ns.hui.BuildCapsule then
        vtp = ns.hui.BuildCapsule(vthumb, 2, ns.hui.layer.L4)
    else
        local vtx = vthumb:CreateTexture(nil, "OVERLAY")
        vtx:SetAllPoints()
        vtx:SetColorTexture(1, 1, 1, 0.30)
        vtp = { vtx }
    end
    vthumb:SetScript("OnEnter", function()
        if not vtp then return end
        local c5 = ns.hui.layer and ns.hui.layer.L5
        if not c5 then return end
        for _, t in ipairs(vtp) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(c5[1], c5[2], c5[3])) end
    end)
    vthumb:SetScript("OnLeave", function()
        if not vtp then return end
        local c4 = ns.hui.layer and ns.hui.layer.L4
        if not c4 then return end
        for _, t in ipairs(vtp) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(c4[1], c4[2], c4[3])) end
    end)
    vthumb:SetPoint("TOP", vbar, "TOP", 0, -1)
    local function UpdateLeftBar()
        local sc, ch = FV.lScroll, FV.lChild
        if not (sc and ch) then return end
        if not sc:IsShown() then vbar:Hide() return end
        local viewH = tonumber(sc.GetHeight and sc:GetHeight())
        local contentH = tonumber(ch.GetHeight and ch:GetHeight())
        if not (viewH and contentH) or contentH <= viewH + 2 or viewH <= 0 then
            vbar:Hide()
            return
        end
        vbar:Show()
        local trackH = vbar:GetHeight() - 2
        local maxScroll = contentH - viewH
        local v = tonumber(sc.GetVerticalScroll and sc:GetVerticalScroll()) or 0
        local frac = min(1, max(0, v / maxScroll))
        local th = max(24, trackH * viewH / contentH)
        vthumb:SetHeight(th)
        vthumb:ClearAllPoints()
        vthumb:SetPoint("TOP", vbar, "TOP", 0, -1 - frac * (trackH - th))
    end
    FV.UpdateLeftBar = UpdateLeftBar
    scroll:HookScript("OnVerticalScroll", function()
        FV:PaintList()
    end)
    vthumb:SetScript("OnMouseDown", function(self, btn)
        if btn ~= "LeftButton" then return end
        local scale = UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale() or 1
        local cy0 = select(2, GetCursorPosition()) / scale
        local sc0 = FV.lScroll:GetVerticalScroll()
        self:SetScript("OnUpdate", function(self)
            local cy = select(2, GetCursorPosition()) / scale
            local trackH = vbar:GetHeight() - 2
            local span = trackH - vthumb:GetHeight()
            if span <= 0 then return end
            local maxScroll = FV.lChild:GetHeight() - FV.lScroll:GetHeight()
            FV.lScroll:SetVerticalScroll(min(maxScroll, max(0, sc0 + (cy0 - cy) / span * maxScroll)))
            FV:PaintList()
        end)
    end)
    vthumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    vthumb:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    if ns.ForeverSkin then ns.ForeverSkin.Scroll(vbar, vthumb) end
    coroutine.yield()

    FV.rows = {}
    for i = 1, FV.ROW_INIT do
        FV.rows[i] = MakeRow(child)
        if i % 4 == 0 then coroutine.yield() end
    end
    coroutine.yield()
    FV:SyncPopup()
    FV:PaintList()
    coroutine.yield()

    FV.tabs = {}
    for i, def in ipairs(TAB_DEF) do
        local bt = NewButton(rightCard, def.text, 60, 24, 14)
        bt:SetPoint("TOPLEFT", rightCard, "TOPLEFT", 14 + (i - 1) * 68, -8)
        bt.__key = def.key
        bt:SetScript("OnClick", function(self)
            ns.PlaySound(1)
            FV:SetTab(self.__key)
        end)
        FV.tabs[i] = bt
        coroutine.yield()
    end

    local dScroll = CreateFrame("ScrollFrame", nil, rightCard)
    dScroll:SetPoint("TOPLEFT", rightCard, "TOPLEFT", 0, -FV.QTOP)
    dScroll:SetPoint("BOTTOMRIGHT", rightCard, "BOTTOMRIGHT", 0, 0)
    dScroll:EnableMouseWheel(true)
    dScroll:SetScript("OnMouseWheel", function(_, delta)
        WheelTo(dScroll, FV.dChild, delta)
        FV:CullRight()
    end)
    local dChild = CreateFrame("Frame", nil, dScroll)
    dChild:SetSize(FV.RW, 10)
    dScroll:SetScrollChild(dChild)
    FV.dScroll, FV.dChild = dScroll, dChild
    dScroll:HookScript("OnShow", function() FV:CullRight() end)
    coroutine.yield()

    FV.dIcon = dChild:CreateTexture(nil, "ARTWORK")
    FV.dIcon:SetSize(16, 16)
    FV.dTitle = MakeFS(dChild, 16, C_WHITE, "LEFT")
    FV.dDesc = MakeFS(dChild, 14, C_GREY, "LEFT")

    FV.dReadout = MakeChip(dChild)
    FV.barTrack = CreateFrame("Frame", nil, dChild)
    FV.barTrack:SetHeight(14)
    if HUI and ns.hui.BuildCapsule then
        local track = ns.hui.BuildCapsule(FV.barTrack, 7, ns.hui.layer.L0)
        if ns.ForeverSkin then
            ns.ForeverSkin.Register(FV.barTrack, "progress")
            ns.ForeverSkin.Suppress(FV.barTrack, track)
        end
    else
        FV.barTrack.bg = FV.barTrack:CreateTexture(nil, "BACKGROUND")
        FV.barTrack.bg:SetAllPoints(FV.barTrack)
        FV.barTrack.bg:SetColorTexture(_G.DF_NS.VisualComp.RGB(0x0A / 255, 0x0C / 255, 0x10 / 255, 1))
    end
    FV.segs = {}
    for i = 1, #STANDINGS do
        local seg = FV.barTrack:CreateTexture(nil, "BORDER")
        seg:SetHeight(8)
        seg:SetColorTexture(_G.DF_NS.VisualComp.RGB(STANDINGS[i].color[1], STANDINGS[i].color[2], STANDINGS[i].color[3]))
        seg:Hide()
        FV.segs[i] = seg
    end
    FV.ticks = {}
    for i = 1, #STANDINGS - 1 do
        local tk = FV.barTrack:CreateTexture(nil, "OVERLAY")
        tk:SetSize(1, 8)
        local dv = HUI and ns.hui.layer and ns.hui.layer.DIV
        if dv then
            tk:SetColorTexture(_G.DF_NS.VisualComp.RGB(dv[1], dv[2], dv[3], dv[4] or 1))
        else
            tk:SetColorTexture(_G.DF_NS.VisualComp.RGB(0x1B / 255, 0x20 / 255, 0x29 / 255, 1))
        end
        tk:Hide()
        FV.ticks[i] = tk
    end
    FV.labMin = MakeFS(dChild, 14, C_DIM, "LEFT")
    FV.labMid = MakeFS(dChild, 14, C_DIM, "CENTER")
    FV.labMax = MakeFS(dChild, 14, C_DIM, "RIGHT")
    FV.cursor = FV.barTrack:CreateTexture(nil, "OVERLAY")
    FV.cursor:SetSize(3, 22)
    FV.cursor:SetColorTexture(_G.DF_NS.VisualComp.RGB(GOLD[1], GOLD[2], GOLD[3]))
    FV.cursor:Hide()
    coroutine.yield()

    FV.rSeps = {}
    for i = 1, #REWARD_TIERS do
        local s = CreateFrame("Frame", nil, dChild)
        s:SetSize(FV.RW - 28, 20)
        s.line = s:CreateTexture(nil, "BACKGROUND")
        s.line:SetPoint("BOTTOMLEFT", s, "BOTTOMLEFT", 0, 4)
        s.line:SetPoint("BOTTOMRIGHT", s, "BOTTOMRIGHT", 0, 4)
        s.line:SetHeight(1)
        s.label = MakeFS(s, 14, C_TEXT, "LEFT")
        s.label:SetPoint("BOTTOMLEFT", s, "BOTTOMLEFT", 8, 7)
        s:Hide()
        FV.rSeps[i] = s
    end
    coroutine.yield()

    FV.rCards = {}
    FV.sellLabs = {}

    local qPage = CreateFrame("Frame", nil, rightCard)
    qPage:SetPoint("TOPLEFT", rightCard, "TOPLEFT", 14, -FV.QTOP)
    qPage:SetPoint("BOTTOMRIGHT", rightCard, "BOTTOMRIGHT", -14, 12)
    qPage:Hide()
    FV.qPage = qPage

    FV.__qFilter = FV.__qFilter or "all"
    local qs = CreateFrame("Frame", nil, qPage)
    qs:SetSize(FV.QSEARCH_W, 24)
    qs:SetPoint("TOPLEFT", qPage, "TOPLEFT", 4, 0)
    RoundBG(qs, 8, HUI and ns.hui.layer.L2 or nil)
    FV.qSearchBox = qs
    local qeb = CreateFrame("EditBox", nil, qs)
    qeb:SetAllPoints()
    qeb:SetFont(ns.FONT, 11, "")
    qeb:SetTextInsets(6, 6, 0, 0)
    qeb:SetAutoFocus(false)
    qeb:SetMaxLetters(30)
    qeb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    qeb:SetScript("OnTextChanged", function(self)
        local txt = self:GetText() or ""
        FV.__qSearch = string.lower(txt)
        if FV.qSearchPH then FV.qSearchPH:SetShown(txt == "") end
        if FV.qScroll and FV.qScroll.SetVerticalScroll then FV.qScroll:SetVerticalScroll(0) end
        FV:PaintQuestList()
    end)
    FV.qSearchEdit = qeb
    FV.qSearchPH = MakeFS(qs, 14, C_DIM, "LEFT")
    FV.qSearchPH:SetPoint("LEFT", qs, "LEFT", 8, 0)
    FV.qSearchPH:SetText(L["搜索"] .. "…")
    if ns.ForeverSkin then
        ns.ForeverSkin.Register(qs, "search", { edit = qeb })
        if ns.ForeverSkin.SearchIcon then ns.ForeverSkin.SearchIcon(qs, qeb, FV.qSearchPH) end
    end
    coroutine.yield()

    local qfb = NewButton(qPage, L["过滤器"], FV.QFILTER_W, 24, 14)
    qfb:SetPoint("TOPRIGHT", qPage, "TOPLEFT", FV.QCOL - 4, 0)
    SetButtonSelected(qfb, false)
    qfb:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        local list = QuestListOf(Cfg().sel)
        local auto = type(list) == "table" and list.__auto == true
        local items = {}
        if auto then
            local cur = FV.__qFilter or "all"
            local defs = {
                { key = "all", text = L["全部"] },
                { key = "todo", text = L["未完成"] },
                { key = "done", text = L["已完成"] },
            }
            for i = 1, #defs do
                local d = defs[i]
                local key = d.key
                items[#items + 1] = { text = d.text, checked = (cur == key), func = function()
                    FV.__qFilter = key
                    if FV.qScroll and FV.qScroll.SetVerticalScroll then FV.qScroll:SetVerticalScroll(0) end
                    FV:PaintQuestList()
                end }
            end
        else
            local cur = StageOf(list)
            for _, key in ipairs(FV.QTIERS) do
                local tierKey = key
                items[#items + 1] = { text = QT_BTN[tierKey], checked = (cur == tierKey), func = function()
                    FV:SetStage(tierKey)
                end }
            end
        end
        if ns.hui and ns.hui.ShowMenu then ns.hui.ShowMenu(items, { owner = self, anchor = self }) end
    end)
    FV.qFilterBtn = qfb
    if ns.ForeverSkin then ns.ForeverSkin.Dropdown(qfb) end
    if ns.ForeverSkin and ns.ForeverSkin.LegacyDropdown then ns.ForeverSkin.LegacyDropdown(qfb) end
    coroutine.yield()

    FV.stageBtns = {}
    local sx = 0
    for i, key in ipairs(FV.QTIERS) do
        local bt = NewButton(qPage, QT_BTN[key], FV.QTIER_W[i], 24, 12)
        bt:SetPoint("TOPLEFT", qPage, "TOPLEFT", sx, 0)
        bt.__huiKeepTextColor = true
        bt.__key = key
        bt:SetScript("OnClick", function(self)
            ns.PlaySound(1)
            FV:SetStage(self.__key)
        end)
        FV.stageBtns[i] = bt
        bt:Hide()
        sx = sx + FV.QTIER_W[i] + 2
        coroutine.yield()
    end
    coroutine.yield()

    local qScroll = CreateFrame("ScrollFrame", nil, qPage)
    qScroll:SetPoint("TOPLEFT", qPage, "TOPLEFT", 0, -FV.QTOOL_H)
    qScroll:SetPoint("BOTTOMRIGHT", qPage, "BOTTOMLEFT", FV.QCOL, 0)
    qScroll:EnableMouseWheel(true)
    qScroll:SetScript("OnMouseWheel", function(_, delta)
        WheelTo(qScroll, FV.qChild, delta)
        FV:PaintQuestList()
    end)
    local qChild = CreateFrame("Frame", nil, qScroll)
    qChild:SetSize(FV.QROW_W, 10)
    qScroll:SetScrollChild(qChild)
    qScroll:HookScript("OnVerticalScroll", function() FV:PaintQuestList() end)
    FV.qScroll, FV.qChild = qScroll, qChild
    coroutine.yield()

    local dqScroll = CreateFrame("ScrollFrame", nil, qPage)
    dqScroll:SetPoint("TOPLEFT", qPage, "TOPLEFT", FV.QCOL + FV.QGAP, -FV.QTOOL_H)
    dqScroll:SetPoint("BOTTOMRIGHT", qPage, "BOTTOMRIGHT", -FV.QBAR, 0)
    dqScroll:EnableMouseWheel(true)
    dqScroll:SetScript("OnMouseWheel", function(_, delta)
        WheelTo(dqScroll, FV.qdChild, delta)
        FV:CullQuestDetail()
    end)
    local dqChild = CreateFrame("Frame", nil, dqScroll)
    dqChild:SetSize(FV.QTXT, 10)
    dqScroll:SetScrollChild(dqChild)
    dqScroll:HookScript("OnVerticalScroll", function() FV:CullQuestDetail() end)
    FV.qdScroll, FV.qdChild = dqScroll, dqChild
    coroutine.yield()

    FV.qlBar, FV.UpdateQlBar = MakeScrollBar(qScroll, qChild, qPage)
    FV.qdBar, FV.UpdateQdBar = MakeScrollBar(dqScroll, dqChild, qPage)
    coroutine.yield()

    local head = CreateFrame("Frame", nil, qChild)
    head:SetSize(FV.QROW_W, FV.QHEAD_H)
    head.lab = MakeFS(head, 13, C_TEXT, "LEFT")
    head.lab:SetPoint("LEFT", head, "LEFT", 0, 0)
    head.lab:SetWordWrap(false)
    head.line = head:CreateTexture(nil, "ARTWORK")
    head.line:SetHeight(1)
    head:Hide()
    FV.qHead = head

    FV.qEmpty = MakeFS(qChild, 14, C_GREY, "LEFT")
    FV.qEmpty:SetPoint("TOPLEFT", qChild, "TOPLEFT", 0, 0)
    FV.qEmpty:SetText(L["本阵营暂无任务数据"])
    FV.qEmpty:Hide()
    coroutine.yield()

    FV.qdName = MakeFS(dqChild, 16, C_GOLD, "LEFT")
    FV.qdName:SetWordWrap(false)
    FV.qdSub = MakeFS(dqChild, 14, C_GREY, "LEFT")
    FV.qdSub:SetWordWrap(false)
    FV.qdChip = {}
    for i = 1, 16 do
        local ch = MakeChip(dqChild)
        ch:Hide()
        FV.qdChip[i] = ch
    end
    coroutine.yield()

    FV.qdNpc = {}
    for i = 1, 4 do
        FV.qdNpc[i] = MakeQNpc(dqChild)
        coroutine.yield()
    end

    FV.qdPre = {}
    for i = 1, 3 do
        FV.qdPre[i] = MakeQPre(dqChild)
    end

    FV.qdLab = {}
    for i = 1, 8 do
        local f = MakeFS(dqChild, 14, C_TEXT, "LEFT")
        f:SetWordWrap(false)
        f:Hide()
        FV.qdLab[i] = f
    end
    coroutine.yield()

    FV.qdObj = MakeFS(dqChild, 14, C_TEXT, "LEFT")
    FV.qdObj:Hide()
    FV.qdDesc = MakeFS(dqChild, 14, C_GREY, "LEFT")
    FV.qdDesc:Hide()

    FV.qdGoal = {}
    for i = 1, 4 do
        FV.qdGoal[i] = MakeQGoal(dqChild)
    end
    FV.qdItem = {}
    for i = 1, 3 do
        FV.qdItem[i] = MakeQItem(dqChild)
        coroutine.yield()
    end
    FV.qdGain = {}
    for i = 1, 4 do
        local f = MakeFS(dqChild, 14, C_TEXT, "LEFT")
        f:SetWordWrap(false)
        f:Hide()
        FV.qdGain[i] = f
    end
    FV.qdSep = CreateFrame("Frame", nil, dqChild)
    FV.qdSep:SetSize(FV.QTXT, 1)
    local sline = FV.qdSep:CreateTexture(nil, "BACKGROUND")
    sline:SetAllPoints(FV.qdSep)
    sline:SetColorTexture(_G.DF_NS.VisualComp.RGB(0x1B / 255, 0x20 / 255, 0x29 / 255, 1))
    FV.qdSep:Hide()
    FV.qdState = MakeFS(dqChild, 14, C_GREY, "LEFT")
    FV.qdState:Hide()
    FV.qRows = {}
    coroutine.yield()

    local qb = NewButton(rightCard, L["军需官位置"], 104, 24, 14)
    qb:SetPoint("TOPRIGHT", rightCard, "TOPRIGHT", -14, -8)
    local qfs = qb:GetFontString()
    local qt = qb:CreateTexture(nil, "OVERLAY")
    qt:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Pins\\EntryPin")
    qt:SetSize(12, 12)
    qt:SetPoint("LEFT", qb, "LEFT", 4, 0)
    if qfs then
        qfs:ClearAllPoints()
        qfs:SetPoint("TOPLEFT", qb, "TOPLEFT", 18, 0)
        qfs:SetPoint("BOTTOMRIGHT", qb, "BOTTOMRIGHT", -2, 0)
        qfs:SetJustifyH("CENTER")
    end
    qb:SetScript("OnClick", function() FV:MarkQM() end)
    qb:SetScript("OnEnter", function(self) FV:ShowQMTip(self) end)
    qb:SetScript("OnLeave", function() GameTooltip:Hide() end)
    FV.qmBtn = qb

    local fb = NewButton(rightCard, L["收藏"], 78, 24, 14)
    fb:SetPoint("TOPRIGHT", rightCard, "TOPRIGHT", -14 - 104 - 6, -8)
    fb.__huiKeepTextColor = true
    fb:SetScript("OnClick", function() FV:ToggleFav() end)
    fb:SetScript("OnEnter", function(self)
        if GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(L["点击：收藏该阵营并置顶显示"],_G.DF_NS.VisualComp.RGB( 1, 0.82, 0))
            GameTooltip:Show()
        end
    end)
    fb:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    FV.favBtn = fb

    FV.built = true
    FV.building = false
    FV:PrewarmItems()
    FV:SyncTabShown()
    FV:PaintTab()
    FV:SyncFav()
    if FV:Tab() == "quest" then
        FV:PaintQuestList()
        FV:PaintQuestDetail()
    else
        FV:PaintDetail()
    end
    end))
end

function FV:CullLeft()
    if not FV.lCull then return end
    Cull(FV.lScroll, FV.lCull)
    if FV.UpdateLeftBar then FV.UpdateLeftBar() end
end

function FV:CullRight()
    if not FV.dCull then return end
    Cull(FV.dScroll, FV.dCull)
end

function FV:CullQuestList()
    if not FV.qCull then return end
    Cull(FV.qScroll, FV.qCull)
    if FV.UpdateQlBar then FV.UpdateQlBar() end
end

function FV:CullQuestDetail()
    if not FV.qdCull then return end
    Cull(FV.qdScroll, FV.qdCull)
    if FV.UpdateQdBar then FV.UpdateQdBar() end
end

local function MouseOverSafe(f)
    if not (type(GetCursorPosition) == "function"
        and f.GetEffectiveScale and f.GetLeft and f.GetBottom and f.GetWidth and f.GetHeight) then
        return false
    end
    local ok, cx, cy = pcall(GetCursorPosition)
    if not ok or type(cx) ~= "number" or type(cy) ~= "number" then return false end
    local s = f:GetEffectiveScale()
    if type(s) ~= "number" or s <= 0 then return false end
    cx, cy = cx / s, cy / s
    local l, b, w, h = f:GetLeft(), f:GetBottom(), f:GetWidth(), f:GetHeight()
    if type(l) ~= "number" or type(b) ~= "number"
        or type(w) ~= "number" or type(h) ~= "number" then return false end
    return cx >= l and cx <= l + w and cy >= b and cy <= b + h
end

function FV:CardHover(f, on)
    if not (f and f.__huiCard and ns.hui and ns.hui.HuiCardState) then return end
    if f.__qGroup and not (ns.ForeverSkin and ns.ForeverSkin.IsActive()) then return end
    local st = (on and not f.__selActive) and "hover" or "norm"
    if f.__hst == st then return end
    ns.hui.HuiCardState(f, st)
    f.__hst = st
end

function FV:SyncHover()
    if not (FV.lScroll and FV.lScroll.IsShown and FV.lScroll:IsShown()) then return end
    if not FV.dCull then return end
    for _, f in ipairs(FV.lCull) do
        if f.__active and f.__huiCard and f.__fid and f.IsShown and f:IsShown() then
            FV:CardHover(f, MouseOverSafe(f))
        end
    end
    for _, f in ipairs(FV.dCull) do
        if f.__active and f.__huiCard and f.IsShown and f:IsShown() then
            FV:CardHover(f, MouseOverSafe(f))
        end
    end
end

function FV:SetPopupShown(on)
    FV.popMask:SetShown(on and true or false)
    FV.pop:SetShown(on and true or false)
    if on then
        FV.pop:ClearAllPoints()
        FV.pop:SetPoint("TOPRIGHT", FV.filterBtn, "BOTTOMRIGHT", 0, -4)
        FV:SyncPopup()
    end
end

function FV:SyncPopup()
    local c = Cfg()
    local n = 0
    for i, opt in ipairs(OPTS) do
        local bt = FV.optRows[i]
        local on = c[opt.key] and true or false
        if ns.ForeverSkin then ns.ForeverSkin.Select(bt, on) end
        bt.ring:SetShown(not on)
        bt.disc:SetShown(on)
        bt.tick:SetShown(on)
        if on then
            bt.disc:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.91, 0.78, 0.42))
            bt.tick:SetVertexColor(1, 1, 1, 1)
        else
            bt.ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.42, 0.41, 0.38, 0.9))
        end
        if on then n = n + 1 end
    end
    FV.filterCount = n
    FV.filterBtn:SetText(FilterCaption())
end

function FV:Tab()
    local d = ns.FactionDB()
    return (d.ftab == "quest") and "quest" or "reward"
end

function FV:BuiltTab()
    return FV.paintTab or "reward"
end

function FV:SyncTabShown()
    local k = FV:Tab()
    if FV.dScroll then FV.dScroll:SetShown(k == "reward") end
    if FV.qPage then FV.qPage:SetShown(k == "quest") end
end

function FV:PaintTab()
    if not FV.tabs then return end
    local k = FV:Tab()
    for _, bt in ipairs(FV.tabs) do
        SetButtonSelected(bt, bt.__key == k, "tab")
    end
end

function FV:SelectFaction(fid)
    FV.__qSearch = ""
    if FV.qSearchEdit then
        if (FV.qSearchEdit:GetText() or "") ~= "" then FV.qSearchEdit:SetText("") end
        if FV.qSearchEdit.ClearFocus then FV.qSearchEdit:ClearFocus() end
    end
    Cfg().sel = fid
    FV.__qnTries = 0
    FV.__qdRef = nil
    FV.__qdTries = 0
    local tab = FV:Tab()
    if tab == "quest" then FV:WarmQuests(fid) end
    FV:SyncFav()
    FV:PaintTab()
    FV:PaintList()
    if tab == "quest" then
        FV:PaintQuestList()
        FV:PaintQuestDetail()
    else
        FV:PaintDetail()
    end
end

function FV:SetTab(key)
    local d = ns.FactionDB()
    d.ftab = (key == "quest") and "quest" or "reward"
    FV:SyncTabShown()
    if FV:Tab() == "quest" then FV:WarmQuests(Cfg().sel) end
    FV.RequestRender()
end

function FV:SetStage(key)
    local fid = Cfg().sel
    local list = QuestListOf(fid)
    local auto = type(list) == "table" and list.__auto
    if auto then
        key = "all"
    elseif key ~= "buy" and key ~= "fr" and key ~= "ho" then
        key = "buy"
    end
    local d = ns.FactionDB()
    d.fqstage = key
    d.fqsel = d.fqsel or {}
    if type(list) == "table" and not auto then
        for _, q in ipairs(list) do
            if q.tier == key then
                d.fqsel[fid] = q.id[1]
                break
            end
        end
    end
    if FV.qScroll and FV.qScroll.SetVerticalScroll then FV.qScroll:SetVerticalScroll(0) end
    FV:PaintQuestList()
    FV:PaintQuestDetail()
end

function FV:SelectQuest(qid)
    local fid = Cfg().sel
    local list = QuestListOf(fid)
    local q = FindQuest(list, qid)
    if not q then return end
    local d = ns.FactionDB()
    d.fqsel = d.fqsel or {}
    d.fqsel[fid] = qid
    d.fqstage = q.tier
    FV.__qdRef = nil
    FV.__qdTries = 0
    FV:PaintQuestList()
    FV:PaintQuestDetail()
end

function FV:WarmQuests(fid)
    if not fid then return end
    local list = QuestListOf(fid)
    if type(list) ~= "table" then return end
    if list.__auto then return end
    FV.__qWarm = FV.__qWarm or {}
    if FV.__qWarm[fid] then return end
    FV.__qWarm[fid] = true
    local miss = false
    if DG and DG.QuestName then
        for _, q in ipairs(list) do
            for _, id in ipairs(q.id or {}) do
                local ok, nm, has = pcall(DG.QuestName, id)
                if not (ok and has) then miss = true end
            end
        end
    end
    if miss and C_Timer and C_Timer.NewTimer then
        C_Timer.NewTimer(1.2, function()
            if FV.built then FV.RequestRender() end
        end)
    end
end

local function PY()
    if coroutine.running and coroutine.running() then coroutine.yield() end
end

local PIN_ORDER = { 2819, 2765 }

local function PinRank(fid)
    for i, v in ipairs(PIN_ORDER) do
        if v == fid then return i end
    end
    return nil
end

function FV:PaintList()
    if not FV.rows then return end
    local DB = ns.LocalQuestDB
    if DB and type(DB.IsReqReady) == "function" and not DB.IsReqReady() then FV:ScheduleHydrate() end
    local c = Cfg()
    local pside = PlayerSide()
    FV.lCull = {}
    local list = {}
    local rest = {}
    local pinned = {}
    for _, x in ipairs(FD) do
        if PassFilter(x, pside, c) then
            local pr = PinRank(x.id)
            if c.fav[x.id] then
                list[#list + 1] = x
            elseif pr then
                pinned[#pinned + 1] = { x = x, rank = pr }
            else
                rest[#rest + 1] = x
            end
        end
    end
    table.sort(pinned, function(a, b) return a.rank < b.rank end)
    for i = 1, #pinned do list[#list + 1] = pinned[i].x end
    for i = 1, #rest do list[#list + 1] = rest[i] end
    local pitch = FV.ROW_PITCH
    local n = #list
    local totalH = n * pitch
    FV.lChild:SetHeight(max(10, totalH + 10))

    local viewH = tonumber(FV.lScroll.GetHeight and FV.lScroll:GetHeight()) or 0
    if viewH <= 0 then viewH = 420 end
    local __mx = totalH + 10 - viewH
    local __v = tonumber(FV.lScroll.GetVerticalScroll and FV.lScroll:GetVerticalScroll()) or 0
    if __mx < 0 then __mx = 0 end
    if __v > __mx then
        __v = __mx
        FV.lScroll:SetVerticalScroll(__mx)
    end
    if __v < 0 then __v = 0 end

    local lo = math.floor(__v / pitch) + 1 - FV.WIN_BUF
    local hi = math.ceil((__v + viewH) / pitch) + 1 + FV.WIN_BUF
    if lo < 1 then lo = 1 end
    if n > 0 and lo > n then lo = n end
    if hi > n then hi = n end
    if hi < lo then hi = lo end

    for i = 1, #FV.rows do
        local r = FV.rows[i]
        r.__active = false
        r:Hide()
    end

    if n > 0 then
        local slot = 0
        for idx = lo, hi do
            slot = slot + 1
            local r = FV.rows[slot]
            if not r then
                r = MakeRow(FV.lChild)
                FV.rows[slot] = r
            end
            local x = list[idx]
            local y = (idx - 1) * pitch
            r.__active = true
            r.__vtop = y
            r.__vh = FV.ROW_H
            r.__fid = x.id
            r.name:SetText((c.fav[x.id] and Q_INK_GOLD .. "★ " .. Q_END or "") .. FacName(x))
            local __lv = LiveValue(x.id) or x.start
            local __ti = StandingIdx(__lv)
            local __sc = STANDINGS[__ti].color
            r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(__sc[1], __sc[2], __sc[3]))
            local __side = SIDE_INFO[x.side] or SIDE_INFO.neutral
            r.sub:SetText(__side.text .. L["阵营"])
            r.sub:SetTextColor(_G.DF_NS.VisualComp.RGB(__side.color[1], __side.color[2], __side.color[3]))
            r.badge:SetText(STANDINGS[__ti].label .. " " .. NumStr(__lv - STANDINGS[__ti].bottom)
                .. "/" .. NumStr(STANDINGS[__ti].span))
            r.badge:SetTextColor(_G.DF_NS.VisualComp.RGB(__sc[1], __sc[2], __sc[3]))
            if ns.ForeverSkin then FitFactionRow(r,ns.ForeverSkin.IsActive()) end
            local sel = (c.sel == x.id)
            r.__selActive = sel and true or nil
            if HUI and r.__huiCard and ns.hui.HuiCardState then
                ns.hui.HuiCardState(r, "norm")
                r.__hst = "norm"
            end
            if not (HUI and ns.hui.PaintRowSelect and ns.hui.PaintRowSelect(r, sel, "Interface\\AddOns\\DungeonsForever\\Media\\Common\\DF_RowSelGradFac")) then
                if sel then
                    SetButtonSelected(r, false)
                end
            end
            r.__tip = FacName(x) .. "\n" .. SIDE_INFO[x.side].text .. " · " .. L["起始声望"] .. " " .. NumStr(x.start)
                .. ((c.fav[x.id] and "\n" .. Q_INK_GOLD .. L["已收藏"] .. Q_END) or "")
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", FV.lChild, "TOPLEFT", 0, -y)
            r:Show()
            FV.lCull[#FV.lCull + 1] = r
            if slot % 4 == 0 then PY() end
        end
    end

    local selX = FacBySel(c.sel)
    if n > 0 and not (selX and PassFilter(selX, pside, c)) then
        c.sel = list[1].id
    end
    FV:CullLeft()
    if FV.UpdateLeftBar then FV.UpdateLeftBar() end
end

local function CostOf(x, key, id)
    local c = (type(x) == "table") and x.cost
    if type(c) ~= "table" then return nil end
    local item, n = c.item, c[key]
    if type(c.prices) == "table" then
        local p = type(id) == "number" and c.prices[id]
        if type(p) == "number" and p > 0 then n = p end
    end
    if type(item) == "number" and type(n) == "number" and n > 0 then return item, n end
    return nil
end

local SELL_PROF = {
    leatherworking = { "制皮", 1 },
    tailoring = { "裁缝", 2 },
    blacksmithing = { "锻造", 3 },
}
local SELL_PROF_ORDER = { "leatherworking", "tailoring", "blacksmithing" }

local function SellOf(fid)
    local s = type(ns.FactionSells) == "table" and ns.FactionSells[fid] or nil
    local e = type(s) == "table" and s.entries or nil
    if type(e) ~= "table" or #e == 0 then return nil end
    return s
end

local function SellEntry(s, id)
    if type(s) ~= "table" then return nil end
    for _, e in ipairs(s.entries or {}) do
        if e[1] == id then return e end
    end
    return nil
end

local function SellCosts(s, id)
    local e = SellEntry(s, id)
    local c = e and e[5]
    if type(c) ~= "table" or #c < 2 then return nil end
    return c
end

local function SellFirstPaid(s)
    if type(s) ~= "table" then return nil end
    for _, e in ipairs(s.entries or {}) do
        local c = type(e[5]) == "table" and e[5][1]
        if c then return c end
    end
    return nil
end

local function SellGroups(s, tier)
    local cols, bySlot, loose = {}, {}, {}
    for _, e in ipairs(s.entries) do
        if e[2] == tier then
            local prof = e[3]
            local p = SELL_PROF[prof]
            local slot = e[4]
            if type(slot) == "string" and slot ~= "" then
                bySlot[prof] = bySlot[prof] or {}
                bySlot[prof][slot] = bySlot[prof][slot] or {}
                local g = bySlot[prof][slot]
                g[#g + 1] = e[1]
                if not cols[prof] then
                    cols[prof] = { prof = prof, title = p and p[1] or prof, rank = p and p[2] or 99 }
                end
            else
                loose[#loose + 1] = e[1]
            end
        end
    end
    local out = { loose = #loose > 0 and loose or nil, cols = {} }
    for _, prof in ipairs(SELL_PROF_ORDER) do
        local c = cols[prof]
        if c then
            local slots = {}
            for _, slot in ipairs({ "legs", "hands", "shoulders", "feet" }) do
                if bySlot[prof][slot] then slots[#slots + 1] = bySlot[prof][slot] end
            end
            c.slots = slots
            out.cols[#out.cols + 1] = c
        end
    end
    return out
end

function FV:PaintRewardCard(f, id, fam, key)
    f.__id = id
    f.__it = { id }
    f.__fam = fam
    f.__key = key
    local nm, ok
    if DG and DG.ItemName then nm, ok = DG.ItemName(id) end
    if ok then
        local budget = f.__nameW or 200
        FitNameFS(f.name, nm, budget)
        if DG.QColor and DG.QualOf then
            local qr, qg, qb = DG.QColor(DG.QualOf(id))
            if qr then f.name:SetTextColor(_G.DF_NS.VisualComp.RGB(qr, qg, qb)) end
        end
    else
        AwaitItem(f, id)
    end
    FV:PaintClassTag(f, id)
    local cItem, cNum = CostOf(fam, key, id)    if cItem then
        if DG and DG.RequestItem then DG.RequestItem(cItem) end
        local tex = f.priceTex[1]
        local fs = f.priceNum[1]
        if not tex then
            tex = f:CreateTexture(nil, "ARTWORK")
            tex:SetSize(13, 13)
            f.priceTex[1] = tex
            fs = MakeFS(f, 12, C_GREY, "LEFT")
            fs:SetWordWrap(false)
            f.priceNum[1] = fs
        end
        tex:ClearAllPoints()
        tex:SetPoint("TOPLEFT", f, "TOPLEFT", 46, -24)
        tex:SetTexture((DG and DG.ItemIcon and DG.ItemIcon(cItem)) or nil)
        tex:Show()
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", tex, "TOPRIGHT", 3, 0)
        fs:SetText(format("%d", cNum))
        fs:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(GOLD)))
        fs:Show()
        for i = 2, #f.priceTex do
            f.priceTex[i]:Hide()
            f.priceNum[i]:Hide()
        end
        f.meta:SetText("")
        f.meta:Hide()
    else
        for i = 1, #f.priceTex do
            f.priceTex[i]:Hide()
            f.priceNum[i]:Hide()
        end
        f.meta:ClearAllPoints()
        f.meta:SetPoint("TOPLEFT", f, "TOPLEFT", 46, -26)
        local meta = ""
        if DG and DG.ItemMeta then meta = DG.ItemMeta(id) or "" end
        f.meta:SetText(type(meta) == "string" and meta or "")
        f.meta:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
        LayoutItemMeta(f)
        f.meta:Show()
    end
    if DG and DG.ItemIcon then
        f.iconTex:SetTexture(DG.ItemIcon(id))
    end
    if ns.hui and ns.hui.SetIconRing then
        local qq = (DG and DG.QualOf) and DG.QualOf(id) or nil
        ns.hui.SetIconRing(f.iconTex, qq and { ns.hui.QColor(qq) } or nil)
    end
end

function FV:PaintSellCard(f, id, sell, key)
    f.__id = id
    f.__it = { id }
    f.__fam = sell
    f.__key = key
    local nm, ok
    if DG and DG.ItemName then nm, ok = DG.ItemName(id) end
    if ok then
        local budget = f.__nameW or 200
        FitNameFS(f.name, nm, budget)
        if DG.QColor and DG.QualOf then
            local qr, qg, qb = DG.QColor(DG.QualOf(id))
            if qr then f.name:SetTextColor(_G.DF_NS.VisualComp.RGB(qr, qg, qb)) end
        end
    else
        AwaitItem(f, id)
    end
    FV:PaintClassTag(f, id)
    local costs = SellCosts(sell, id)
    if costs then
        local native = ns.ForeverSkin and ns.ForeverSkin.IsActive()
        local nCost = floor(#costs / 2)
        if nCost > 2 then nCost = 2 end
        local cardW = f:GetWidth() or f.__nameW + 53
        local limitX = (f.clsTex and f.clsTex:IsShown()) and (cardW - 8 - 16 - 6) or (cardW - 6)
        local x = 46
        for i = 1, nCost do
            local cItem = costs[(i - 1) * 2 + 1]
            local cNum = costs[(i - 1) * 2 + 2]
            local tex = f.priceTex[i]
            local fs = f.priceNum[i]
            if not tex then
                tex = f:CreateTexture(nil, "ARTWORK")
                tex:SetSize(13, 13)
                tex:Hide()
                f.priceTex[i] = tex
                fs = MakeFS(f, 12, C_GREY, "LEFT")
                fs:SetWordWrap(false)
                f.priceNum[i] = fs
            end
            if DG and DG.RequestItem then DG.RequestItem(cItem) end
            local count = format("×%d", cNum)
            if native then fs:SetText(count) end
            local costW = 13 + 3 + (fs:GetStringWidth() or 20) + 8
            if x + costW > limitX then
                nCost = i - 1
                break
            end
            tex:ClearAllPoints()
            tex:SetPoint("TOPLEFT", f, "TOPLEFT", x, -24)
            tex:SetTexture((DG and DG.ItemIcon and DG.ItemIcon(cItem)) or nil)
            tex:Show()
            fs:ClearAllPoints()
            fs:SetPoint("TOPLEFT", tex, "TOPRIGHT", 3, 0)
            if not native then fs:SetText(count) end
            fs:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(GOLD)))
            fs:Show()
            x = x + costW
        end
        for i = nCost + 1, #f.priceTex do
            f.priceTex[i]:Hide()
            f.priceNum[i]:Hide()
        end
        f.meta:SetText("")
        f.meta:Hide()
    else
        for i = 1, #f.priceTex do
            f.priceTex[i]:Hide()
            f.priceNum[i]:Hide()
        end
        f.meta:ClearAllPoints()
        f.meta:SetPoint("TOPLEFT", f, "TOPLEFT", 46, -26)
        local meta = ""
        if DG and DG.ItemMeta then meta = DG.ItemMeta(id) or "" end
        f.meta:SetText(type(meta) == "string" and meta or "")
        f.meta:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
        LayoutItemMeta(f)
        f.meta:Show()
    end
    if DG and DG.ItemIcon then
        f.iconTex:SetTexture(DG.ItemIcon(id))
    end
    if ns.hui and ns.hui.SetIconRing then
        local qq = (DG and DG.QualOf) and DG.QualOf(id) or nil
        ns.hui.SetIconRing(f.iconTex, qq and { ns.hui.QColor(qq) } or nil)
    end
end

function FV:PaintSellLab(f, grp)
    local nS = 0
    for _, ids in ipairs(grp.slots or {}) do nS = nS + #ids end
    f:SetText(format(L["%s · %d 个部位 %d 张"], grp.title, #(grp.slots or {}), nS))
    f:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
end

function FV:NudgeItem(itemID)
    if not FV.built then return end
    local r = FV.rRepaint
    local q = FV.qRepaint
    if type(r) ~= "table" then r = {} FV.rRepaint = r end
    if type(q) ~= "table" then q = {} FV.qRepaint = q end
    r[itemID] = true
    q[itemID] = true
    if FV.repaintT then return end
    FV.repaintT = true
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(0.1, FV.FlushRepaint)
    else
        FV.FlushRepaint()
    end
end

function FV.FlushRepaint()
    FV.repaintT = nil
    local r, q = FV.rRepaint, FV.qRepaint
    FV.rRepaint, FV.qRepaint = nil, nil
    if not FV.built then return end
    local shown = FV.page and FV.page.IsShown and FV.page:IsShown()
    if shown and FV:BuiltTab() == "reward" then
        for _, f in ipairs(FV.rCards or {}) do
            if f.__active and f:IsShown() and f.__id and r and r[f.__id] then
                if f.__sell then
                    FV:PaintSellCard(f, f.__id, f.__sell, f.__key)
                else
                    FV:PaintRewardCard(f, f.__id, f.__fam, f.__key)
                end
                FV:CardHover(f, MouseOverSafe(f))
            end
        end
    end
    if shown and FV:BuiltTab() == "quest" then
        for _, f in ipairs(FV.qdItem or {}) do
            if f.__active and f:IsShown() and f.__id and q and q[f.__id] then
                FV:PaintQItem(f, f.__id)
                FV:CardHover(f, MouseOverSafe(f))
            end
        end
    end
    if FV.nameCand then
        NameWaitSync()
        NameWaitArm()
    end
end

function FV.OnItemData(itemID)
    if type(itemID) ~= "number" then return end
    if not FV.built then return end
    if not ClassSettled(itemID) then
        CLS_CACHE[itemID] = nil
    end
    local cand = FV.nameCand
    if cand and cand[itemID] and not NamePending(itemID) then
        NameWaitDrop(itemID)
        NameWaitSync()
    end
    FV:NudgeItem(itemID)
end

function FV:MakeRewardCard(cardW)
    local cd = CreateFrame("Button", nil, FV.dChild)
    cd:SetSize(cardW, 44)
    if HUI and ns.hui.HuiCardFX then
        ns.hui.HuiCardFX(cd, 12, 2)
    end
    if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(cd) end
    cd.iconTex = cd:CreateTexture(nil, "ARTWORK")
    cd.iconTex:SetSize(32, 32)
    cd.iconTex:SetPoint("LEFT", cd, "LEFT", 6, 0)
    cd.iconTex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if HUI and ns.hui.RoundIcon then ns.hui.RoundIcon(cd.iconTex) end
    cd.name = MakeFS(cd, 14, C_TEXT, "LEFT")
    cd.name:SetPoint("TOPLEFT", cd, "TOPLEFT", 46, -6)
    cd.name:SetWidth(cardW - 53)
    cd.name:SetWordWrap(false)
    cd.meta = MakeFS(cd, 12, C_GREY, "LEFT")
    cd.meta:SetPoint("TOPLEFT", cd, "TOPLEFT", 46, -26)
    cd.meta:SetWordWrap(false)
    cd.priceTex = {}
    cd.priceNum = {}
    cd.__nameW = cardW - 53
    cd:EnableMouse(true)
    cd:SetScript("OnEnter", function(self)
        FV:CardHover(self, true)
        if self.__id and DG and DG.ShowItemTip then DG.ShowItemTip(self, { self.__id }) end
    end)
    cd:SetScript("OnLeave", function(self)
        FV:CardHover(self, false)
        GameTooltip:Hide()
    end)
    cd:SetScript("OnClick", function(self, button)
        if DG and DG.ItemShiftClick then DG.ItemShiftClick(self, button) end
    end)
    cd:SetScript("OnMouseWheel", function(_, delta)
        WheelTo(FV.dScroll, FV.dChild, delta)
        FV:CullRight()
    end)
    return cd
end

function FV:PaintDetail()
    if not FV.segs then return end
    local c = Cfg()
    local x = FacBySel(c.sel)
    local rw = x and RewardsOf(x) or nil
    FV.dCull = {}
    for _, seg in ipairs(FV.segs) do seg:Hide() end
    for _, tk in ipairs(FV.ticks) do tk:Hide() end
    FV.cursor:Hide()
    local innerW = FV.RW - 28
    local cardW = floor((innerW - (FV.COLS - 1) * GUTTER) / FV.COLS)
    local nCard = 0
    local nLab = 0
    for _, lb in ipairs(FV.sellLabs or {}) do lb.__active = false; lb:Hide() end
    local y = 0

    if not x then
        FV.dTitle:ClearAllPoints()
        FV.dTitle:SetPoint("TOPLEFT", FV.dChild, "TOPLEFT", 14, -y)
        FV.dTitle:SetText("")
        FV.dChild:SetHeight(10)
        FV.__lastSel = nil
        FV:CullRight()
        return
    end

    local info = SIDE_INFO[x.side] or SIDE_INFO.neutral

    FV.dIcon:SetTexture(info.icon or "")
    FV.dIcon:SetShown(type(info.icon) == "string")
    FV.dIcon:ClearAllPoints()
    FV.dIcon:SetPoint("TOPLEFT", FV.dChild, "TOPLEFT", 14, -y)
    FV.dIcon.__active = true
    FV.dIcon.__vtop = y
    FV.dIcon.__vh = 16
    FV.dCull[#FV.dCull + 1] = FV.dIcon

    FV.dTitle:ClearAllPoints()
    FV.dTitle:SetPoint("TOPLEFT", FV.dChild, "TOPLEFT", (info.icon and 38 or 14), -(y - 1))
    FV.dTitle:SetText(FacName(x))
    FV.dTitle.__active = true
    FV.dTitle.__vtop = y - 1
    FV.dTitle.__vh = 24
    FV.dCull[#FV.dCull + 1] = FV.dTitle
    y = y + 26

    local desc = ClientDesc(x) or ""
    local descH = 0
    if desc ~= "" then
        FV.dDesc:ClearAllPoints()
        FV.dDesc:SetPoint("TOPLEFT", FV.dChild, "TOPLEFT", 14, -y)
        FV.dDesc:SetWidth(innerW)
        FV.dDesc:SetText(desc)
        local gh = FV.dDesc.GetStringHeight and FV.dDesc:GetStringHeight() or 0
        descH = (type(gh) == "number" and gh > 0) and gh or 16
        FV.dDesc.__active = true
        FV.dDesc.__vtop = y
        FV.dDesc.__vh = descH
        FV.dCull[#FV.dCull + 1] = FV.dDesc
    else
        FV.dDesc:SetText("")
        FV.dDesc.__active = false
    end
    y = y + descH + 10

    local live = LiveValue(x.id)
    local curVal = live or x.start
    local curTier = StandingIdx(curVal)
    local pos = VisPos(curVal)

    FV.dReadout:ClearAllPoints()
    FV.dReadout:SetPoint("TOPLEFT", FV.dChild, "TOPLEFT", 14, -y)
    PaintChip(FV.dReadout, STANDINGS[curTier].label .. " " .. NumStr(curVal - STANDINGS[curTier].bottom)
        .. "/" .. NumStr(STANDINGS[curTier].span), STANDINGS[curTier].color)
    FV.dReadout.__active = true
    FV.dReadout.__vtop = y
    FV.dReadout.__vh = 22
    FV.dCull[#FV.dCull + 1] = FV.dReadout

    local INSET = 3
    local barX = 14 + FV.dReadout:GetWidth() + 8
    local barW = innerW - (barX - 14)
    local scale = (barW - INSET * 2) / VIS_TOTAL
    FV.barTrack:ClearAllPoints()
    FV.barTrack:SetPoint("TOPLEFT", FV.dChild, "TOPLEFT", barX, -(y - 0.2))
    FV.barTrack:SetWidth(barW)
    FV.barTrack.__active = true
    FV.barTrack.__vtop = y
    FV.barTrack.__vh = 14
    FV.dCull[#FV.dCull + 1] = FV.barTrack
    for i, seg in ipairs(FV.segs) do
        if i <= curTier then
            local x0 = INSET + VIS_CUM[i] * scale
            local w = STANDINGS[i].vis * scale
            if i == curTier then
                w = (pos - VIS_CUM[i]) * scale
            end
            seg:ClearAllPoints()
            seg:SetPoint("TOPLEFT", FV.barTrack, "TOPLEFT", x0, -3)
            seg:SetWidth(max(1, w))
            seg:Show()
        else
            seg:Hide()
        end
    end
    for i = 2, #STANDINGS do
        local tk = FV.ticks[i - 1]
        tk:ClearAllPoints()
        tk:SetPoint("TOPLEFT", FV.barTrack, "TOPLEFT", INSET + VIS_CUM[i] * scale, -3)
        tk:Show()
    end
    FV.labMin:ClearAllPoints()
    FV.labMin:SetPoint("TOPLEFT", FV.dChild, "TOPLEFT", barX + INSET, -(y + 23))
    FV.labMin:SetText("-42,000")
    FV.labMid:ClearAllPoints()
    FV.labMid:SetPoint("TOPLEFT", FV.dChild, "TOPLEFT", barX + INSET + VisPos(0) * scale - 4, -(y + 23))
    FV.labMid:SetText("0")
    FV.labMax:ClearAllPoints()
    FV.labMax:SetPoint("TOPRIGHT", FV.dChild, "TOPLEFT", barX + barW - INSET, -(y + 23))
    FV.labMax:SetText("+42,999")
    FV.cursor:ClearAllPoints()
    FV.cursor:SetPoint("TOPLEFT", FV.barTrack, "TOPLEFT", INSET + pos * scale - 1, 4)
    FV.cursor:Show()
    y = y + 46

    local nSep = 0
    for _, key in ipairs(REWARD_TIERS) do
        local ids = rw and rw[key]
        if type(ids) == "table" and #ids > 0 then
            nSep = nSep + 1
            local s = FV.rSeps[nSep]
            local ti = TIER_OF_KEY[key]
            s.__active = true
            s.__vtop = y
            s.__vh = 20
            s:ClearAllPoints()
            s:SetPoint("TOPLEFT", FV.dChild, "TOPLEFT", 14, -y)
            s.line:SetColorTexture(_G.DF_NS.VisualComp.RGB(STANDINGS[ti].color[1], STANDINGS[ti].color[2], STANDINGS[ti].color[3], 0.55))
            s.label:SetText(STANDINGS[ti].label)
            s.label:SetTextColor(_G.DF_NS.VisualComp.RGB(STANDINGS[ti].color[1], STANDINGS[ti].color[2], STANDINGS[ti].color[3]))
            s:Show()
            FV.dCull[#FV.dCull + 1] = s
            y = y + 24
            local col = 0
            local rowTop = y
            for _, id in ipairs(ids) do
                nCard = nCard + 1
                local cd = FV.rCards[nCard]
                if not cd then
                    cd = FV:MakeRewardCard(cardW)
                    FV.rCards[nCard] = cd
                end
                if col == 0 then rowTop = y end
                cd:ClearAllPoints()
                cd:SetPoint("TOPLEFT", FV.dChild, "TOPLEFT", 14 + col * (cardW + GUTTER), -rowTop)
                cd.__sell = nil
                FV:PaintRewardCard(cd, id, x, key)
                cd.__active = true
                cd.__vtop = rowTop
                cd.__vh = 44
                cd:Show()
                FV:CardHover(cd, MouseOverSafe(cd))
                FV.dCull[#FV.dCull + 1] = cd
                col = col + 1
                if nCard % 4 == 0 then PY() end
                if col >= FV.COLS then
                    col = 0
                    y = y + 44 + GUTTER
                end
            end
            if col > 0 then
                y = y + 44 + GUTTER
            end
            y = y + 4
        end
    end

    local sell = SellOf(x.id)
    if sell then
        for _, key in ipairs(REWARD_TIERS) do
            local g = (key == "friendly" or key == "honored") and SellGroups(sell, key) or nil
            if g and (g.loose or #g.cols > 0) then
                nSep = nSep + 1
                local s = FV.rSeps[nSep]
                local ti = TIER_OF_KEY[key]
                s.__active = true
                s.__vtop = y
                s.__vh = 20
                s:ClearAllPoints()
                s:SetPoint("TOPLEFT", FV.dChild, "TOPLEFT", 14, -y)
                s.line:SetColorTexture(_G.DF_NS.VisualComp.RGB(STANDINGS[ti].color[1], STANDINGS[ti].color[2], STANDINGS[ti].color[3], 0.55))
                s.label:SetText(STANDINGS[ti].label .. L[" · 军需官出售"])
                s.label:SetTextColor(_G.DF_NS.VisualComp.RGB(STANDINGS[ti].color[1], STANDINGS[ti].color[2], STANDINGS[ti].color[3]))
                s:Show()
                FV.dCull[#FV.dCull + 1] = s
                y = y + 24
                local col = 0
                local rowTop = y
                local function card(id)
                    nCard = nCard + 1
                    local cd = FV.rCards[nCard]
                    if not cd then
                        cd = FV:MakeRewardCard(cardW)
                        FV.rCards[nCard] = cd
                    end
                    if col == 0 then rowTop = y end
                    cd:ClearAllPoints()
                    cd:SetPoint("TOPLEFT", FV.dChild, "TOPLEFT", 14 + col * (cardW + GUTTER), -rowTop)
                    cd.__sell = sell
                    FV:PaintSellCard(cd, id, sell, key)
                    cd.__active = true
                    cd.__vtop = rowTop
                    cd.__vh = 44
                    cd:Show()
                    FV:CardHover(cd, MouseOverSafe(cd))
                    FV.dCull[#FV.dCull + 1] = cd
                    col = col + 1
                    if col >= FV.COLS then
                        col = 0
                        y = y + 44 + GUTTER
                    end
                end
                local function byClass(a, b)
                    local ra, ta = ClassSortKey(a)
                    local rb, tb = ClassSortKey(b)
                    if ra ~= rb then return ra < rb end
                    if ta ~= tb then return ta < tb end
                    return (a or 0) < (b or 0)
                end
                local all = {}
                for _, id in ipairs(g.loose or {}) do all[#all + 1] = id end
                for _, grp in ipairs(g.cols) do
                    for _, ids in ipairs(grp.slots) do
                        for _, id in ipairs(ids) do all[#all + 1] = id end
                    end
                end
                if #all > 1 then table.sort(all, byClass) end
                for _, id in ipairs(all) do card(id) end
                if col > 0 then
                    col = 0
                    y = y + 44 + GUTTER
                end
                y = y + 4
            end
        end
    end
    for i = nSep + 1, #FV.rSeps do
        FV.rSeps[i].__active = false
        FV.rSeps[i]:Hide()
    end
    for i = nCard + 1, #FV.rCards do
        FV.rCards[i].__active = false
        FV.rCards[i]:Hide()
    end
    for i = nLab + 1, #FV.sellLabs do
        FV.sellLabs[i].__active = false
        FV.sellLabs[i]:Hide()
    end

    FV.dChild:SetHeight(max(10, y + 12))
    if FV.__lastSel ~= x.id then
        FV.__lastSel = x.id
        if FV.dScroll.SetVerticalScroll then FV.dScroll:SetVerticalScroll(0) end
    end
    FV:CullRight()
    FV.paintTab = "reward"
    NameWaitSync()
    NameWaitArm()
end

local AUTO_CAT_ORDER = { "log", "available", "repeatable", "later", "completed", "inelig" }
local AUTO_CAT_LABEL = {
    log = L["任务日志"],
    available = L["可接的任务"],
    repeatable = L["可重复的任务"],
    later = L["条件不满足"],
    completed = L["已完成的任务"],
    inelig = L["不可接取"],
}
local AUTO_OPEN_DEFAULT = { log = true, available = true, repeatable = true }

function FV:AutoGroupOpen(key, defaultOpen)
    if type(FV.__qSearch) == "string" and FV.__qSearch ~= "" then return true end
    if (FV.__qFilter or "all") ~= "all" then return true end
    local v = FV.__qtreeOpen and FV.__qtreeOpen[key]
    if v == nil then return defaultOpen == true end
    return v == true
end

function FV:ToggleAutoGroup(key, wasOpen)
    FV.__qtreeOpen = FV.__qtreeOpen or {}
    FV.__qtreeOpen[key] = not wasOpen
    FV:PaintQuestList()
end

function FV:AutoTreeRows(fid, list)
    local cats = {}
    for _, q in ipairs(list) do
        local st = q.state or "available"
        local c = cats[st]
        if not c then c = {}; cats[st] = c end
        c[#c + 1] = q
    end
    local out = {}
    for _, st in ipairs(AUTO_CAT_ORDER) do
        local items = cats[st]
        if items and #items > 0 then
            local ck = "cat:" .. st
            local open = FV:AutoGroupOpen(ck, AUTO_OPEN_DEFAULT[st])
            out[#out + 1] = { kind = "group", group = "cat", state = st, key = ck, open = open,
                title = AUTO_CAT_LABEL[st], count = #items }
            if open then
                if st == "available" or st == "later" then
                    local zones, zlist = {}, {}
                    for _, q in ipairs(items) do
                        local zk = tonumber(q.zone) or 0
                        local zl = zones[zk]
                        if not zl then
                            zl = { key = zk, name = q.zoneName or L["其他"], items = {}, rep = 0 }
                            zones[zk] = zl
                            zlist[#zlist + 1] = zl
                        end
                        zl.items[#zl.items + 1] = q
                        for _, rr in ipairs(q.rep or {}) do
                            if rr[1] == fid then zl.rep = zl.rep + (tonumber(rr[2]) or 0) end
                        end
                    end
                    table.sort(zlist, function(a, b)
                        if a.rep ~= b.rep then return a.rep > b.rep end
                        if a.name ~= b.name then return a.name < b.name end
                        return a.key < b.key
                    end)
                    for _, zl in ipairs(zlist) do
                        local zkey = "zone:" .. st .. ":" .. zl.key
                        local zopen = FV:AutoGroupOpen(zkey, false)
                        out[#out + 1] = { kind = "group", group = "zone", state = st, key = zkey, open = zopen,
                            title = zl.name, count = #zl.items }
                        if zopen then
                            for _, q in ipairs(zl.items) do
                                q.__treeNest = 1
                                out[#out + 1] = q
                            end
                        end
                    end
                else
                    for _, q in ipairs(items) do
                        q.__treeNest = 0
                        out[#out + 1] = q
                    end
                end
            end
        end
    end
    return out
end

function FV:PaintQuestList()
    if not FV.qRows then return end
    local fid = Cfg().sel
    local list = QuestListOf(fid)
    local stage = StageOf(list)
    local auto = type(list) == "table" and list.__auto == true
    local cull = {}
    FV.qCull = cull
    if FV.qScroll and FV.qPage then
        FV.qScroll:SetPoint("TOPLEFT", FV.qPage, "TOPLEFT", 0, -FV.QTOOL_H)
    end

    for _, bt in ipairs(FV.stageBtns or {}) do
        bt:Hide()
    end

    for i = 1, #FV.qRows do
        local r = FV.qRows[i]
        r.__active = false
        r:Hide()
    end
    FV.qHead.__active = false
    FV.qHead:Hide()
    FV.qEmpty:Hide()

    if type(list) ~= "table" then
        FV.qEmpty:ClearAllPoints()
        FV.qEmpty:SetPoint("TOPLEFT", FV.qChild, "TOPLEFT", 0, 0)
        FV.qEmpty:SetText(L["本阵营暂无任务数据"])
        FV.qEmpty:Show()
        FV.qChild:SetHeight(24)
        FV:CullQuestList()
        return
    end

    local needle = type(FV.__qSearch) == "string" and FV.__qSearch or ""
    local stateFilter = type(FV.__qFilter) == "string" and FV.__qFilter or "all"
    local work = list
    if needle ~= "" or (auto and stateFilter ~= "all") then
        work = {}
        for _, q in ipairs(list) do
            local keep = true
            if auto and stateFilter == "done" and q.state ~= "completed" then keep = false end
            if auto and stateFilter == "todo" and q.state == "completed" then keep = false end
            if keep and needle ~= "" then
                local qn = string.lower(QName(q) or "")
                local id1 = q.id and q.id[1]
                local hit = string.find(qn, needle, 1, true) ~= nil
                if not hit and id1 ~= nil then hit = string.find(tostring(id1), needle, 1, true) ~= nil end
                if not hit then keep = false end
            end
            if keep then work[#work + 1] = q end
        end
    end

    local rows
    if auto then
        rows = FV:AutoTreeRows(fid, work)
    else
        rows = {}
        for _, q in ipairs(work) do
            if q.tier == stage then rows[#rows + 1] = q end
        end
    end
    local cur = SelQuestOf(fid, list, stage)
    local native = ns.ForeverSkin and ns.ForeverSkin.IsActive()
    local headH = auto and 0 or FV.QHEAD_H
    local rowY0 = auto and (native and 5 or 2) or headH + (native and 5 or 4)

    if not auto then
        local head = FV.qHead
        local hcol = QT_COLOR[stage]
        head:ClearAllPoints()
        head:SetPoint("TOPLEFT", FV.qChild, "TOPLEFT", 0, 0)
        head.lab:SetText(QT_LABEL[stage])
        head.lab:SetTextColor(_G.DF_NS.VisualComp.RGB(hcol[1], hcol[2], hcol[3]))
        head.line:ClearAllPoints()
        head.line:SetPoint("LEFT", head.lab, "RIGHT", 6, 0)
        head.line:SetPoint("RIGHT", head, "RIGHT", 0, 0)
        head.line:SetColorTexture(_G.DF_NS.VisualComp.RGB(hcol[1], hcol[2], hcol[3], 0.5))
        head:Show()
        head.__active = true
        head.__vtop = 0
        head.__vh = headH
        cull[#cull + 1] = head
    end

    local n = #rows
    if n == 0 then
        FV.qEmpty:ClearAllPoints()
        FV.qEmpty:SetPoint("TOPLEFT", FV.qChild, "TOPLEFT", 0, -rowY0)
        if needle ~= "" or (auto and stateFilter ~= "all") then
            FV.qEmpty:SetText(L["没有符合条件的任务"])
        else
            FV.qEmpty:SetText(L["本阵营暂无任务数据"])
        end
        FV.qEmpty:Show()
    end

    local tops, hs = {}, {}
    local ycur = rowY0
    local gap = native and FV.QROW_GAP_NATIVE or 2
    for i = 1, n do
        local q = rows[i]
        local h
        if native then
            h = (q.kind == "group") and FV.QGROUP_H_NATIVE or FV.QLEAF_H_NATIVE
        else
            h = FV.QROW_H
        end
        tops[i] = ycur
        hs[i] = h
        ycur = ycur + h + gap
    end
    local totalH
    if n > 0 then
        totalH = tops[n] + hs[n] + gap + (native and 5 or 4)
    else
        totalH = rowY0 + (native and 5 or 4)
    end
    FV.qChild:SetHeight(max(10, totalH))
    local viewH = tonumber(FV.qScroll.GetHeight and FV.qScroll:GetHeight()) or 0
    if viewH <= 0 then viewH = 600 end
    local maxScroll = totalH - viewH
    if maxScroll < 0 then maxScroll = 0 end
    local v0 = tonumber(FV.qScroll.GetVerticalScroll and FV.qScroll:GetVerticalScroll()) or 0
    local needScroll = false
    local v = v0
    if v > maxScroll then v = maxScroll; needScroll = true end
    if v < 0 then v = 0; needScroll = true end

    local first, last = 1, 0
    if n > 0 then
        local fi, li = nil, nil
        local vtop, vbot = v - 2, v + viewH + 2
        for i = 1, n do
            local top = tops[i]
            if (top + hs[i]) > vtop and top < vbot then
                if not fi then fi = i end
                li = i
            end
        end
        if fi then
            first = fi - 4
            if first < 1 then first = 1 end
            last = li + 4
            if last > n then last = n end
        end
    end

    local used = 0
    local needName = false
    for i = first, last do
        local q = rows[i]
        used = used + 1
        local r = FV.qRows[used]
        if not r then
            r = MakeQRow(FV.qChild)
            FV.qRows[used] = r
        end
        r.__tip = nil
        r.__kind = nil
        r.__key = nil
        r.__open = nil
        if q.kind == "group" then
            local isZone = q.group == "zone"
            local col = (isZone and not native) and C_TEXT or C_GOLD
            local x = isZone and 22 or 12
            r.__qGroup = true
            r.__qid = nil
            r.__selActive = nil
            r.__kind = "group"
            r.__key = q.key
            r.__open = q.open
            r.__tip = L["点击折叠 / 展开该组"]
            r.name:ClearAllPoints()
            r.name:SetPoint("LEFT", r, "LEFT", x, 0)
            r.name:SetWidth(FV.QROW_W - x - 28)
            r.name:SetText(q.title .. "  "
                .. _G.DF_NS.VisualComp.Code("5a6274") .. "(" .. q.count .. ")|r")
            r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(col[1], col[2], col[3]))
            r.sub:SetText("")
            r.stDisc:Hide()
            r.stGlyph:Hide()
            if r.tog then
                if native then
                    r.tog:Hide()
                else
                    r.tog:ClearAllPoints()
                    r.tog:SetPoint("RIGHT", r, "RIGHT", -8, 0)
                    r.tog:SetText(q.open and "-" or "+")
                    r.tog:SetTextColor(_G.DF_NS.VisualComp.RGB(col[1], col[2], col[3]))
                    r.tog:Show()
                end
            end
            if r.togTex then
                if native then
                    r.togTex:SetAtlas(q.open and "common-button-list-minus" or "common-button-list-plus", true)
                    r.togTex:SetVertexColor(1, 1, 1, 1)
                    r.togTex:Show()
                else
                    r.togTex:Hide()
                end
            end
            if native then
                if r.rule then r.rule:Hide() end
            else
                local tw = r.name:GetStringWidth() or 0
                if type(tw) ~= "number" or tw < 0 then tw = 0 end
                if r.rule and x + tw + 10 < FV.QROW_W - 26 then
                    r.rule:ClearAllPoints()
                    r.rule:SetPoint("LEFT", r, "LEFT", x + tw + 8, 0)
                    r.rule:SetPoint("RIGHT", r, "RIGHT", -24, 0)
                    r.rule:SetHeight(1)
                    r.rule:SetColorTexture(_G.DF_NS.VisualComp.RGB(col[1], col[2], col[3], isZone and 0.18 or 0.36))
                    r.rule:Show()
                elseif r.rule then
                    r.rule:Hide()
                end
            end
            if ns.ForeverSkin and ns.ForeverSkin.LegacyCard then
                ns.ForeverSkin.LegacyCard(r, "header", false)
            end
            if HUI and r.__huiCard and ns.hui.HuiCardState then
                ns.hui.HuiCardState(r, native and "norm" or "flat")
                r.__hst = native and "norm" or "flat"
            end
            if HUI and ns.hui.PaintRowSelect then
                ns.hui.PaintRowSelect(r, false, Q_ROWSEL)
            end
        else
            r.__qGroup = nil
            if r.tog then r.tog:Hide() end
            if r.togTex then r.togTex:Hide() end
            if r.rule then r.rule:Hide() end
            local qid = q.id[1]
            local sel = false
            if cur then
                for _, id in ipairs(cur.id or {}) do
                    if id == qid then sel = true end
                end
            end
            local own
            for _, rr in ipairs(q.rep or {}) do
                if rr[1] == fid then own = rr[2] break end
            end
            r.__qid = qid
            r.__selActive = sel or nil
            local nest = q.__treeNest == 1 and 22 or 0
            r.name:ClearAllPoints()
            r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 12 + nest, -5)
            r.name:SetWidth(FV.QROW_W - 12 - nest - FV.QST_H - 14)
            r.sub:ClearAllPoints()
            r.sub:SetPoint("TOPLEFT", r, "TOPLEFT", 12 + nest, -24)
            r.sub:SetWidth(FV.QROW_W - 12 - nest - FV.QST_H - 14)
            r.stDisc:Show()
            r.stGlyph:Show()
            if native then
                r.name:ClearAllPoints()
                r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 12 + nest, -2)
                r.sub:ClearAllPoints()
                r.sub:SetPoint("TOPLEFT", r, "TOPLEFT", 12 + nest, -20)
            end
            local qn = QName(q)
            r.name:SetText(qn)
            if qn == format(L["任务 #%d"], qid) then needName = true end
            if sel then
                r.name:SetTextColor(1, 1, 1)
            elseif native then
                if q.state == "completed" or q.state == "inelig" then
                    r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
                else
                    r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GOLD)))
                end
            elseif own and own > 0 and not q.rp then
                r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
            else
                r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
            end
            local bits = {}
            if own then bits[#bits + 1] = format("%s%d", own > 0 and "+" or "", own) end
            if q.lv then bits[#bits + 1] = format("L%d", q.lv) end
            if q.rp then bits[#bits + 1] = L["可重复"] end
            r.sub:SetText(table.concat(bits, " · "))
            local dc, gtex, gc = QBadgeSpec(QStateOf(qid))
            r.stDisc:SetVertexColor(_G.DF_NS.VisualComp.RGB(dc[1], dc[2], dc[3], 1))
            r.stGlyph:SetTexture(gtex)
            r.stGlyph:SetVertexColor(_G.DF_NS.VisualComp.RGB(gc[1], gc[2], gc[3], 1))
            if ns.ForeverSkin and ns.ForeverSkin.LegacyCard then
                ns.ForeverSkin.LegacyCard(r, "leaf", sel)
            end
            if HUI and r.__huiCard and ns.hui.HuiCardState then
                ns.hui.HuiCardState(r, "norm")
                r.__hst = "norm"
            end
            if HUI and ns.hui.PaintRowSelect then
                ns.hui.PaintRowSelect(r, (not native) and sel, Q_ROWSEL)
            end
            if native and r.__huiRowSelTex then
                r.__huiRowSelTex:Hide()
            end
        end
        local y = tops[i]
        local h = hs[i]
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", FV.qChild, "TOPLEFT", 0, -y)
        r:SetHeight(h)
        r:Show()
        r.__active = true
        r.__vtop = y
        r.__vh = h
        cull[#cull + 1] = r
        if used % 6 == 0 then PY() end
    end

    for i = used + 1, #FV.qRows do
        local r = FV.qRows[i]
        r.__active = false
        r:Hide()
    end

    if needName then FV:ScheduleNameRefresh() end
    if needScroll and FV.qScroll.SetVerticalScroll then FV.qScroll:SetVerticalScroll(v) end
    FV:CullQuestList()
end

function FV:PaintQuestDetail()
    if not FV.qdName then return end
    local child = FV.qdChild
    local fid = Cfg().sel
    local list = QuestListOf(fid)
    local stage = StageOf(list)
    local q = SelQuestOf(fid, list, stage)
    local W = FV.QTXT
    local cull = {}
    FV.qdCull = cull
    local y = 0
    local nChip, nNpc, nPre, nLab, nGoal, nItem, nGain = 0, 0, 0, 0, 0, 0, 0

    for _, pool in ipairs({ FV.qdChip, FV.qdNpc, FV.qdPre, FV.qdLab, FV.qdGoal, FV.qdItem, FV.qdGain }) do
        for _, f in ipairs(pool) do
            f.__active = false
            f:Hide()
        end
    end
    for _, f in ipairs({ FV.qdName, FV.qdSub, FV.qdObj, FV.qdDesc, FV.qdSep, FV.qdState }) do
        f.__active = false
        f:Hide()
    end

    local function put(f, h)
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -y)
        f:Show()
        f.__active = true
        f.__vtop = y
        f.__vh = h
        cull[#cull + 1] = f
        y = y + h
    end

    local native = ns.ForeverSkin and ns.ForeverSkin.IsActive()
    local function putText(f, text, height, padding)
        if native or text.__fitQuest then
            text:SetWordWrap(native)
            text.__fitQuest = native
            if native then height = max(height, math.ceil(TxtH(text,0)) + padding) end
            if f ~= text then f:SetHeight(height) end
        end
        put(f,height)
    end

    local function gap(h)
        y = y + h
    end

    local function sect(text)
        gap(8)
        nLab = nLab + 1
        local f = FV.qdLab[nLab]
        if not f then return end
        f:SetText(text)
        f:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
        f:SetWidth(W)
        put(f, 20)
    end

    if not q then
        FV.qdName:SetText(L["点左侧任务查看详情"])
        FV.qdName:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
        FV.qdName:SetWidth(W)
        putText(FV.qdName, FV.qdName, 24, 6)
        child:SetHeight(60)
        FV:CullQuestDetail()
        return
    end

    local qid = q.id[1]
    if q.__auto then
        FV:HydrateRow(q)
        if not q.__hyd then FV:ScheduleDetailRefresh(q) end
    end
    if q.obj == nil and not FV:FillQuestObj(q) then
        if q.__auto then FV:ScheduleDetailRefresh(q) else FV:ScheduleHydrate() end
    end
    FV.qdName:SetText(QName(q))
    FV.qdName:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GOLD)))
    FV.qdName:SetWidth(W)
    putText(FV.qdName, FV.qdName, 22, 6)

    local sub = {}
    if q.lv then sub[#sub + 1] = format(L["等级 %d"], q.lv) end
    if q.req then sub[#sub + 1] = format(L["需要 %d"], q.req) end
    if q.side and QSIDE_TXT[q.side] then sub[#sub + 1] = QSIDE_TXT[q.side] end
    FV.qdSub:SetText(table.concat(sub, "   ·   "))
    FV.qdSub:SetWidth(W)
    putText(FV.qdSub, FV.qdSub, 20, 5)

    local chipY = y + 2
    local chipX = 0
    local function addChip(text, color)
        nChip = nChip + 1
        local f = FV.qdChip[nChip]
        if not f then return end
        PaintChip(f, text, color)
        local cw = f:GetWidth() or 0
        if chipX > 0 and chipX + cw > W then
            chipX = 0
            chipY = chipY + 22
        end
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", child, "TOPLEFT", chipX, -chipY)
        f:Show()
        f.__active = true
        f.__vtop = chipY
        f.__vh = 18
        cull[#cull + 1] = f
        chipX = chipX + cw + 6
    end
    for _, rr in ipairs(q.rep or {}) do
        local delta = rr[2] or 0
        local txt = format("%s%s %s", delta > 0 and "+" or "", NumStr(delta), FacNameByID(rr[1]))
        addChip(txt, delta >= 0 and Q_GREEN or Q_RED)
    end
    if q.rp then addChip(L["可重复"], Q_GREEN) end
    if q.minRep then
        addChip(format("%s %s %s", L["需要声望"], FacNameByID(q.minRep[1]), NumStr(q.minRep[2])), { 0.72, 0.72, 0.72 })
    end
    if q.maxRep then
        addChip(format("%s %s %s", L["声望上限"], FacNameByID(q.maxRep[1]), NumStr(q.maxRep[2])), { 0.72, 0.72, 0.72 })
    end
    if nChip > 0 then y = chipY + 20 end

    local function addNpcRow(label, nid)
        nNpc = nNpc + 1
        local f = FV.qdNpc[nNpc]
        if not f then return end
        local loc = NpcLoc(nid)
        local info = NpcInfo(nid)
        local txt = Q_INK_GREY .. label .. Q_END .. Q_INK_GOLD .. NpcName(nid) .. Q_END
        if loc then
            txt = txt .. format(" %s%.1f, %.1f%s", Q_INK_DIM, loc[2], loc[3], Q_END)
        elseif info and type(info.place) == "string" and info.place ~= "" then
            txt = txt .. " " .. Q_INK_DIM .. info.place .. Q_END
        end
        f.__npc = nid
        f.__loc = loc
        f.fs:SetText(txt)
        f.fs:SetWidth(loc and (W - 74) or W)
        f.btn:SetShown(loc and true or false)
        putText(f,f.fs,24,6)
    end

    local sN = 0
    for _, nid in ipairs(q.start or {}) do
        if sN < 2 then
            addNpcRow(sN == 0 and L["起始："] or "", nid)
            sN = sN + 1
        end
    end
    local eN = 0
    for _, nid in ipairs(q.finish or {}) do
        if eN < 2 then
            addNpcRow(eN == 0 and L["结束："] or "", nid)
            eN = eN + 1
        end
    end

    local pres = q.pre
    if type(pres) == "table" and #pres > 0 then
        sect(L["前置任务"])
        for _, pid in ipairs(pres) do
            if nPre < 3 then
                nPre = nPre + 1
                local f = FV.qdPre[nPre]
                f.__qid = pid
                f.txt:SetText(format("《%s》", QNameByID(pid)))
                f.txt:SetWidth(W - 20)
                putText(f,f.txt,30,12)
                gap(6)
            end
        end
    end

    if type(q.obj) == "string" and q.obj ~= "" then
        sect(L["目标"])
        FV.qdObj:SetWidth(W)
        FV.qdObj:SetText(q.obj)
        put(FV.qdObj, TxtH(FV.qdObj, 20))
    end

    local goals = q.goals
    if type(goals) == "table" and #goals > 0 then
        sect(L["任务要求"])
        for _, g in ipairs(goals) do
            if nGoal < 4 then
                nGoal = nGoal + 1
                local f = FV.qdGoal[nGoal]
                local nm = g[1] or ""
                local gn = tonumber(g[2]) or 0
                if gn > 0 then
                    f.txt:SetText(format("%s%s%s ×%d", Q_INK_GOLD, nm, Q_END, gn))
                else
                    f.txt:SetText(Q_INK_GOLD .. nm .. Q_END)
                end
                putText(f,f.txt,20,5)
            end
        end
    end

    if type(q.desc) == "string" and q.desc ~= "" then
        sect(L["任务说明"])
        FV.qdDesc:SetWidth(W)
        FV.qdDesc:SetText(q.desc)
        put(FV.qdDesc, TxtH(FV.qdDesc, 20))
    end

    local rw = q.reward
    if type(rw) == "table" and #rw > 0 then
        sect(format(L["任务奖励（%d 选 1）"], #rw))
        for _, id in ipairs(rw) do
            if nItem < 3 then
                nItem = nItem + 1
                local c = FV.qdItem[nItem]
                FV:PaintQItem(c, id)
                put(c, 44)
                FV:CardHover(c, MouseOverSafe(c))
                gap(6)
            end
        end
    end

    sect(L["收获"])
    for _, rr in ipairs(q.rep or {}) do
        if nGain < 4 then
            nGain = nGain + 1
            local f = FV.qdGain[nGain]
            local delta = rr[2] or 0
            local col = delta >= 0 and Q_GREEN or Q_RED
            f:SetText(format("%s%s %s %s%s%s", Q_INK_GREY, FacNameByID(rr[1]), L["声望"],
                Hex(col), format("%s%s", delta > 0 and "+" or "", NumStr(delta)), Q_END))
            put(f, 20)
        end
    end
    if nGain < 4 then
        nGain = nGain + 1
        local f = FV.qdGain[nGain]
        local xp = QuestXP(qid)
        if xp then
            f:SetText(format("%s%s %s%s%s", Q_INK_GREY, L["经验值"], Q_INK_GOLD, NumStr(xp), Q_END))
        else
            f:SetText(format("%s%s %s—%s %s%s%s", Q_INK_GREY, L["经验值"], Q_INK_DIM, Q_END,
                Q_INK_GREY, L["接取后按客户端显示"], Q_END))
        end
        put(f, 20)
    end

    gap(10)
    FV.qdSep:ClearAllPoints()
    FV.qdSep:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -y)
    FV.qdSep:Show()
    FV.qdSep.__active = true
    FV.qdSep.__vtop = y
    FV.qdSep.__vh = 1
    cull[#cull + 1] = FV.qdSep
    y = y + 9

    local st = QStateOf(qid)
    FV.qdState:SetText(Q_STATE_TXT[st] or Q_STATE_TXT.todo)
    FV.qdState:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(QStateCol(st))))
    FV.qdState:SetWidth(W)
    put(FV.qdState, 20)

    child:SetHeight(max(10, y + 12))
    if FV.__lastQSel ~= qid then
        FV.__lastQSel = qid
        if FV.qdScroll and FV.qdScroll.SetVerticalScroll then FV.qdScroll:SetVerticalScroll(0) end
    end
    FV:CullQuestDetail()
    FV.paintTab = "quest"
    NameWaitSync()
    NameWaitArm()
end

function FV.RequestRender()
    if not FV.built then return end
    local function paint()
        NameWaitReset()
        FV:PaintTab()
        FV:PaintList()
        if FV:Tab() == "quest" then
            FV:PaintQuestList()
            FV:PaintQuestDetail()
        else
            FV:PaintDetail()
        end
    end
    if not (ns.FactionPaint and ns.FactionIdle) then
        paint()
        return
    end
    if ns.FactionPaint.Active("Factions") then
        FV.__pend = true
        return
    end
    ns.FactionPaint.Run("Factions", paint, function()
        if FV.__pend then
            FV.__pend = false
            FV.RequestRender()
        end
    end)
end

function FV.Open()
    if not FV.built then return end
    FV.__hydTries = 0
    FV.__qnTries = 0
    FV.__qdRef = nil
    FV.__qdTries = 0
    local c = Cfg()
    if not FacBySel(c.sel) then
        local pside = PlayerSide()
        for _, x in ipairs(FD) do
            if PassFilter(x, pside, c) then
                c.sel = x.id
                break
            end
        end
    end
    FV:SyncTabShown()
    if FV:Tab() == "quest" then FV:WarmQuests(c.sel) end
    FV:PrewarmItems()
    FV.RequestRender()
end

function FV.Refresh()
    if not FV.built then return end
    FV.RequestRender()
end

function FV:PrewarmItems()
    if type(DG) ~= "table" or type(DG.RequestItem) ~= "function" then return end
    if FV.__warmF then return end
    FV.__warmF = true
    local ids = {}
    for _, x in ipairs(FD) do
        local rw = RewardsOf(x)
        if type(rw) == "table" then
            for _, key in ipairs(REWARD_TIERS) do
                local list = rw[key]
                if type(list) == "table" then
                    for _, id in ipairs(list) do
                        if type(id) == "number" then ids[id] = true end
                    end
                end
            end
        end
        local c1 = type(x.cost) == "table" and x.cost or nil
        if c1 then
            if type(c1.item) == "number" then ids[c1.item] = true end
            for id in pairs(c1.prices or {}) do
                if type(id) == "number" then ids[id] = true end
            end
        end
        local s = SellOf(x.id)
        if s then
            for _, e in ipairs(s.entries) do
                if type(e[1]) == "number" then ids[e[1]] = true end
                local cc = type(e[5]) == "table" and e[5] or nil
                if cc then
                    for i = 1, #cc, 2 do
                        if type(cc[i]) == "number" then ids[cc[i]] = true end
                    end
                end
            end
        end
        local list = type(ns.FactionQuests) == "table" and ns.FactionQuests[x.id] or nil
        if type(list) == "table" then
            for _, q in ipairs(list) do
                local rwq = type(q.reward) == "table" and q.reward or nil
                for _, id in ipairs(rwq or {}) do
                    if type(id) == "number" then ids[id] = true end
                end
            end
        end
    end
    local all = {}
    for id in pairs(ids) do all[#all + 1] = id end
    table.sort(all)
    local n = #all
    if n == 0 then return end
    local i = 0
    local function chunk()
        local stop = i + 3
        if stop > n then stop = n end
        for k = i + 1, stop do
            local id = all[k]
            local _, named = DG.ItemName(id)
            if not named then DG.RequestItem(id) end
        end
        i = stop
        if i < n and type(C_Timer) == "table" and type(C_Timer.After) == "function" then
            C_Timer.After(0.1, chunk)
        end
    end
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(0.1, chunk)
    else
        chunk()
    end
end
