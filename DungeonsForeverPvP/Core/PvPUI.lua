local ns = _G.DF_NS or {}

local format = string.format
local floor = math.floor
local ceil = math.ceil
local L = ns.L

local Host = ns.ProfHost
if not Host then return end

local MakeFS = Host.MakeFS
local NewButton = Host.NewButton
local SetButtonSelected = Host.SetButtonSelected
local SetTip = Host.SetTip
local Unpack = Host.Unpack
local C_GOLD, C_GREY = Host.C_GOLD, Host.C_GREY
local C_DIM, C_WHITE, C_TEXT = Host.C_DIM, Host.C_WHITE, Host.C_TEXT
local PAGE_INSET = Host.PAGE_INSET
local CONTENT_W = Host.CONTENT_W

local RD = ns.PvPRankData
local SD = ns.PvPSetData
local HD = ns.PvPHonorData
if type(RD) ~= "table" or type(SD) ~= "table" or type(HD) ~= "table" then return end

local PV = {}
ns.PvPModule = PV

PV.X = PAGE_INSET
PV.W = CONTENT_W - 2 * PAGE_INSET
PV.HEAD_TOP, PV.HEAD_PAD, PV.HEAD_H = 8, 12, 88
PV.TITLE_Y, PV.NOTE_Y = 8, 34
PV.TAB_Y, PV.TAB_W, PV.TAB_H, PV.TAB_STEP = 58, 76, 24, 84
PV.TOP = 104
PV.VIEW_H = 532
PV.WEEK_PAD = 8
PV.WEEK_CARD_W = PV.W - 2 * PV.WEEK_PAD
PV.HEAD_ART = 131883
PV.HEAD_TEX = { 0.0, 1.0, 0.36, 0.455 }
PV.FAC_ICON = {
    a = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\FACTION\\FactionIcon_Alliance",
    h = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\FACTION\\FactionIcon_Horde",
}

PV.ROW_H = 30
PV.ROW_GAP = 4
PV.CHIP = 26
PV.CARD_H = 44
PV.CARD_ICON = 32
PV.CARD_TX = 6 + PV.CARD_ICON + 5
PV.CARD_COLS = 2
PV.REP_COLS = 4
PV.CARD_GAP = 8
PV.MORE_BTN_W = 72
PV.ELITE_PAD = 8
PV.ELITE_BAR_W = 7
PV.SETS_LIST_W = 252
PV.SETS_DET_X = PV.SETS_LIST_W + 24
PV.MARK_TOP = 8
PV.MARK_ICON = 26
PV.MARK_PAD_X = 8
PV.MARK_PAD_Y = 4
PV.MARK_TXT_GAP = 8
PV.MARK_RANK_H = 16
PV.MARK_RANK_DY = 2
PV.MARK_IN_H = PV.MARK_ICON + PV.MARK_PAD_Y * 2
PV.MARK_STEP_GAP = 8
PV.MARK_ARROW = 16
PV.MARK_ARROW_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\PVP\\PvPRankArrow.tga"
PV.MARK_AVAIL = PV.W - PV.SETS_DET_X - 12
PV.MARK_IN_W = floor((PV.MARK_AVAIL - 7 * PV.MARK_STEP_GAP) / 8)
PV.MARK_ARROW_DX = PV.MARK_IN_W + (PV.MARK_STEP_GAP - PV.MARK_ARROW) / 2
PV.MARK_ARROW_DY = -(PV.MARK_IN_H / 2 - PV.MARK_ARROW / 2)
PV.CARD_W = floor((PV.W - 24 - PV.CARD_GAP) / PV.CARD_COLS)
PV.SET_SLOT_ORDER = { "head", "shoulder", "chest", "legs", "hands", "feet" }
local SET_SLOT_INDEX = {}
for _k = 1, #PV.SET_SLOT_ORDER do SET_SLOT_INDEX[PV.SET_SLOT_ORDER[_k]] = _k end
PV.HONOR_ID = 1792
PV.BLUE_COST = {
    head = { 9000, 20560, 15 },
    shoulder = { 6350, 20559, 10 },
    chest = { 9350, 20559, 15 },
    legs = { 9000, 20558, 15 },
    hands = { 7500, 20558, 10 },
    feet = { 7500, 274895, 10 },
}
PV.CARD_COST_FS = 11
PV.CARD_COST_X = 7
PV.CARD_META_Y = 26

local CLASS_ICON_DIR = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\CLASS\\ClassIcon_"
local CLASS_ICON_FILE = {
    WARRIOR = "Warrior", PALADIN = "Paladin", HUNTER = "Hunter", ROGUE = "Rogue",
    PRIEST = "Priest", SHAMAN = "Shaman", MAGE = "Mage", WARLOCK = "Warlock", DRUID = "Druid",
}

PV.ELITE_TOOL_H = 40
PV.ELITE_CLASS_ICON = 16
local ELITE_CLASS_DEFS = {
    { key = "", text = L["全部"], w = 52 },
    { key = "any", text = L["通用"], w = 52 },
    { key = "WARRIOR", text = L["战士"], w = 76, icon = true },
    { key = "PALADIN", text = L["圣骑士"], w = 76, icon = true },
    { key = "HUNTER", text = L["猎人"], w = 76, icon = true },
    { key = "ROGUE", text = L["盗贼"], w = 76, icon = true },
    { key = "PRIEST", text = L["牧师"], w = 76, icon = true },
    { key = "SHAMAN", text = L["萨满"], w = 76, icon = true },
    { key = "MAGE", text = L["法师"], w = 76, icon = true },
    { key = "WARLOCK", text = L["术士"], w = 76, icon = true },
    { key = "DRUID", text = L["德鲁伊"], w = 76, icon = true },
}
function PV.MatchElite(id, key)
    local tag = SD.eliteClass and SD.eliteClass[id]
    if not key or key == "" then return true end
    if key == "any" then return not tag end
    if tag then return tag == key end
    local LF = ns.LootFilterData
    local gear = SD.eliteGear and SD.eliteGear[id]
    if gear then
        local cu = LF and LF.ClassUsable and LF.ClassUsable[key]
        if not cu then return false end
        local cid, scid = gear[1], gear[2]
        local list = cid == LF.CLASS_WEAPON and cu.weapon or (cid == LF.CLASS_ARMOR and cu.armor)
        if list then
            local nm = cid == LF.CLASS_WEAPON and LF.WeaponName[scid] or LF.ArmorName[scid]
            if nm then
                for i = 1, #list do
                    if list[i] == nm then return true end
                end
            end
        end
        return false
    end
    return true
end

local RANK_NAMES = {
    { a = L["列兵"], h = L["侦察兵"] },
    { a = L["下士"], h = L["步兵"] },
    { a = L["中士"], h = L["中士"] },
    { a = L["军士长"], h = L["高阶军士"] },
    { a = L["士官长"], h = L["一等军士长"] },
    { a = L["骑士"], h = L["石头守卫"] },
    { a = L["骑士中尉"], h = L["血卫士"] },
    { a = L["骑士队长"], h = L["军团士兵"] },
    { a = L["护卫骑士"], h = L["百夫长"] },
    { a = L["少校"], h = L["勇士"] },
    { a = L["司令"], h = L["中将"] },
    { a = L["统帅"], h = L["将军"] },
    { a = L["元帅"], h = L["督军"] },
    { a = L["大元帅"], h = L["高阶督军"] },
}

local SPEC_LABEL = {
    all = L["所有专精"], holy = L["神圣"], retri = L["惩戒"], shadow = L["暗影"],
    holydisc = L["神圣和戒律"], enhance = L["增强"], resto = L["恢复"], ele = L["元素"],
    feral = L["野性战斗"], balance = L["平衡"],
}

local ELITE_GROUP_KEYS = {
    L["精锐军团士兵"], L["精锐骑士队长"], L["精锐大元帅"], L["精锐高阶督军"], L["其他精锐护腕腰带"],
}

local function EliteGroups()
    local groups = {}
    for i = 1, 5 do
        local ids = SD["eliteG" .. i] or {}
        if #ids > 0 then
            groups[#groups + 1] = { title = ELITE_GROUP_KEYS[i], ids = ids }
        end
    end
    return groups
end

local TASK_TEXTS = {
    L["完成 3 场战歌峡谷 / 阿拉希盆地 / 暗矛群岛战斗"],
    L["赢得一场任意战场战斗"],
    L["在战歌峡谷 / 阿拉希盆地 / 暗矛群岛击杀 25 次"],
    L["在奥特兰克山谷击杀 200 次"],
    L["在古拉巴什竞技场击杀 25 次"],
    L["赢得 10 场决斗"],
}

local LEGACY_TEXTS = {
    L["达到军衔 3 / 7 / 10 / 13 / 14（各 1 点，共 5 点）"],
    L["在四个战场阵营声望达到崇拜（各 1 点，共 4 点）"],
    L["荣誉之地第 4 / 7 / 10 周任务（各 1 点，共 3 点，跨赛季持续开放）"],
}

local LiveState

local function fmtN(n)
    local s = tostring(floor((n or 0) + 0.5))
    repeat
        local k
        s, k = s:gsub("^(%d+)(%d%d%d)", "%1,%2")
    until not k or k == 0
    return s
end

local function CalcCP(rank, progress)
    if rank <= 1 then return 0 end
    return (HD.cpCeiling[rank] - HD.cpFloor[rank]) * (progress or 1) + HD.cpFloor[rank]
end

local function CalcPredictedRank(inputRank, cp)
    local rank, prog
    for k = 1, #HD.cpCeiling do
        if cp >= HD.cpFloor[k] and k <= inputRank then
            rank = k
            prog = (cp - HD.cpFloor[k]) / (HD.cpCeiling[k] - HD.cpFloor[k])
            if k >= 14 then
                rank, prog = 14, 0
            end
        else
            return rank, prog
        end
    end
    return rank, prog
end

local function MaxHonorNeeded(rank, honor)
    if rank == 0 then rank = 1 end
    local need
    if rank <= 6 then
        need = HD.cpFloor[rank] * HD.honorRatio[rank]
    elseif rank <= 10 then
        need = 45000 + (HD.cpFloor[rank] - 20000) * HD.honorRatio[rank]
    else
        need = 175000 + (HD.cpFloor[rank] - 40000) * HD.honorRatio[rank]
    end
    return need, need - (honor or 0)
end

local function CPGain(rank, objectiveRank, currentCP)
    if rank == 0 then rank = 1 end
    local newCP, bonus = 0, 0
    local buckets = objectiveRank - rank
    for key = rank + 1, objectiveRank do
        local gained = 0
        if key ~= 1 then
            gained = (HD.cpFloor[key] - HD.cpFloor[key - 1]) * HD.rankChangeFactor[key]
        end
        if key == rank + 1 then
            if rank == 9 then
                gained = 3000
            elseif rank == 11 then
                gained = 2500
            end
            local span = HD.cpFloor[key] - HD.cpFloor[key - 1]
            local withCeiling = span * (1 - ((currentCP - HD.cpFloor[key - 1]) / span))
            if withCeiling < gained then gained = withCeiling end
            if (rank == 6 and buckets == 4) or (rank == 7 and buckets >= 3)
                or (rank == 8 and (buckets == 2 or buckets == 3))
                or (rank == 9 and buckets >= 3) or (rank == 10 and buckets >= 2) then
                bonus = 500
            elseif rank == 8 and buckets == 4 then
                bonus = 1000
            end
        end
        newCP = newCP + gained
    end
    return newCP, bonus
end

local function Scenarios(rank, honor, progress)
    local options = {}
    local currentCP = CalcCP(rank, ceil(progress * 1000) / 1000)
    local situations = { "0", "+1", "+2", "+3", "+4" }
    for num = 1, 5 do
        if rank + num - 1 <= 14 then
            local situation = situations[num]
            local need, remains = MaxHonorNeeded(rank + num - 1, honor)
            local gainCP, bonus = CPGain(rank, rank + num - 1, currentCP)
            local totalNewCP
            if gainCP == 0 then
                totalNewCP = HD.cpFloor[rank + num - 1]
            else
                totalNewCP = currentCP + gainCP
            end
            totalNewCP = totalNewCP + (bonus or 0)
            local newRank, newProg = CalcPredictedRank(rank + 4, totalNewCP)
            if num == 1 and rank + 1 <= 14 then
                situation = "!!"
                local g2 = CPGain(rank, rank + 1, HD.cpFloor[rank + 1], currentCP)
                local cp2
                if g2 == 0 then
                    cp2 = HD.cpFloor[rank + 1]
                else
                    cp2 = currentCP + g2
                end
                newRank, newProg = CalcPredictedRank(rank + 4, cp2)
            end
            options[#options + 1] = {
                situation = situation, need = need, remains = remains,
                rank = newRank or 0, rankProgress = newProg or 0,
            }
        end
    end
    return options
end

local function SimplePath(rank, progress, goal)
    local total, weeks = 0, 0
    local curRank, curProg = rank, progress
    local firstNeed, firstRank, firstProg
    while weeks < 20 do
        local opts = Scenarios(curRank, 0, curProg)
        local doneT, doneO
        for _, o in ipairs(opts) do
            if o.rank >= goal then
                local t = total + (o.need or 0)
                if not doneT or t < doneT then doneT, doneO = t, o end
            end
        end
        if doneT then
            if weeks == 0 then
                firstNeed, firstRank, firstProg = doneO.need, doneO.rank, doneO.rankProgress
            end
            return doneT, weeks + 1, firstNeed, firstRank, firstProg
        end
        if curRank >= 14 then break end
        local best, bestRank, bestProg
        for _, o in ipairs(opts) do
            if o.rank > (bestRank or -1)
                or (o.rank == bestRank and (o.rankProgress or 0) > (bestProg or -1)) then
                best, bestRank, bestProg = o, o.rank, o.rankProgress
            end
        end
        if not best then break end
        if best.rank == curRank and (best.rankProgress or 0) <= curProg then break end
        if weeks == 0 then
            firstNeed, firstRank, firstProg = best.need, best.rank, best.rankProgress
        end
        total = total + (best.need or 0)
        curRank, curProg = best.rank, best.rankProgress
        weeks = weeks + 1
    end
    return total, weeks, firstNeed, firstRank, firstProg
end

local TAB_DEFS = {
    { key = "ranks", text = L["军衔"] },
    { key = "week",  text = L["本周"] },
    { key = "rep",   text = L["声望"] },
    { key = "sets",  text = L["套装"] },
    { key = "elite", text = L["精锐散件"] },
}

local REP_DEFS = {
    { key = "spear", text = L["暗矛群岛"] },
    { key = "honor", text = L["荣誉之地"] },
}

local BATTLE_BGS = {
    { key = "ab",  label = L["阿拉希盆地"] },
    { key = "wsg", label = L["战歌峡谷"] },
    { key = "av",  label = L["奥特兰克山谷"] },
}
local BATTLE_META = {
    ab = {
        A = L["阿拉索联军正试图为暴风城夺回阿拉希盆地。"],
        H = L["污染者试图为部落夺取阿拉希盆地的重要资源。"],
    },
    wsg = {
        A = L["灰谷地区坚定的守卫者，目前正与战歌氏族在战歌峡谷中激烈交战。"],
        H = L["战歌氏族是最具攻击性的兽人氏族，目前正与暗夜精灵的银翼哨兵部队在战歌峡谷中激烈地交战中。"],
        ach = L["达到崇拜解锁成就「战歌峡谷主宰」"],
    },
    av = {
        A = L["一群在奥特兰克山谷建立了永久居所的矮人，正与霜狼氏族的兽人激烈交战中。"],
        H = L["霜狼氏族正在努力将雷矛探险队赶出奥特兰克山谷。"],
        ach = L["达到崇拜解锁成就「奥特兰克山谷主宰」"],
    },
}
local STANDING_LABEL = {
    friendly = L["友善"], honored = L["尊敬"], revered = L["崇敬"], exalted = L["崇拜"],
}
local BATTLE_KEYS = { ab = true, wsg = true, av = true }

local LVL_BTN_W, LVL_BTN_GAP = 44, 4

function PV.ItemLvl(id)
    local lv = SD.itemLevel and SD.itemLevel[id]
    if type(lv) == "number" then return lv end
    local ci = _G.C_Item
    local fn = ci and ci.GetItemInfo
    if type(fn) == "function" then
        local ok, _, _, _, _, req = pcall(fn, id)
        if ok and type(req) == "number" then return req end
    end
    return nil
end

local function LvlTiers(ids)
    local seen, tiers = {}, {}
    for _, id in ipairs(ids or {}) do
        local lv = PV.ItemLvl(id)
        if type(lv) == "number" and lv > 0 and not seen[lv] then
            seen[lv] = true
            tiers[#tiers + 1] = lv
        end
    end
    table.sort(tiers)
    return tiers
end

local function PlayerLevel()
    local fn = _G.UnitLevel
    if type(fn) == "function" then
        local ok, lv = pcall(fn, "player")
        if ok and type(lv) == "number" and lv > 0 then return lv end
    end
    return 0
end

local function DefaultTier(tiers)
    if #tiers == 0 then return nil end
    local pl = PlayerLevel()
    local best = tiers[1]
    for _, t in ipairs(tiers) do
        if t <= pl then best = t else break end
    end
    return best
end

function PV.SelTier(secKey, tiers)
    local cur = PV.selLvl[secKey]
    if cur then
        for _, t in ipairs(tiers) do if t == cur then return cur end end
    end
    local d = DefaultTier(tiers)
    PV.selLvl[secKey] = d
    return d
end

local function FilterByTier(ids, lvl)
    if not lvl then return ids end
    local out = {}
    for _, id in ipairs(ids or {}) do
        local lv = PV.ItemLvl(id)
        if type(lv) ~= "number" or lv == 0 or lv == lvl then
            out[#out + 1] = id
        end
    end
    return out
end

local function MyFaction()
    if type(UnitFactionGroup) == "function" then
        local f = UnitFactionGroup("player")
        if f == "Horde" then return "H" end
    end
    return "A"
end

local function FSHeight(fs, fallback)
    local h = fs and fs.GetStringHeight and fs:GetStringHeight()
    if type(h) == "number" and h > 0 then return h end
    return fallback or 18
end

local function TextW(fs)
    local w = fs and fs.GetUnboundedStringWidth and fs:GetUnboundedStringWidth()
    if type(w) == "number" and w > 0 then return w end
    return 100
end

local function ItemIcon(id)
    if id and Host.DG and Host.DG.ItemIcon then return Host.DG.ItemIcon(id) end
    return Host.FALLBACK_ICON
end

local function ForwardWheel(f)
    f:EnableMouse(true)
    f:SetScript("OnMouseWheel", function(_, delta)
        if Host.DG and Host.DG.WheelScroll then
            Host.DG.WheelScroll(PV.scroll, PV.child, delta)
        end
    end)
end

function PV.NewChip(parent)
    local f = CreateFrame("Button", nil, parent)
    f:SetSize(PV.CHIP, PV.CHIP)
    local it = f:CreateTexture(nil, "ARTWORK")
    it:SetAllPoints(f)
    it:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(it) end
    f.iconTex = it
    f.hover = f:CreateTexture(nil, "OVERLAY")
    f.hover:SetAllPoints(f)
    f.hover:SetColorTexture(1, 1, 1, 0.08)
    f.hover:Hide()
    f:SetScript("OnEnter", function(self)
        self.hover:Show()
        if self.__id and Host.DG and Host.DG.ShowItemTip then
            Host.DG.ShowItemTip(self, { self.__id }, self.__extra)
        end
    end)
    f:SetScript("OnLeave", function(self)
        self.hover:Hide()
        GameTooltip:Hide()
    end)
    f:SetScript("OnClick", function(self, button)
        if not self.__id then return end
        local it = self.__it or { self.__id }
        if Host.DG and Host.DG.ItemShiftClick then Host.DG.ItemShiftClick({ __it = it }, button) end
    end)
    ForwardWheel(f)
    return f
end

function PV.NewCard(parent)
    local f = CreateFrame("Button", nil, parent)
    f:SetSize(PV.CARD_W, PV.CARD_H)
    local layer = ns.hui and ns.hui.layer
    if ns.hui and ns.hui.BuildRoundedBG and layer then
        local base, border = ns.hui.BuildRoundedBG(f, 6, layer.L2, "both", true, 1)
        if ns.ForeverSkin then ns.ForeverSkin.Card(f,base,border,nil,true) end
    else
        f.edge = f:CreateTexture(nil, "BACKGROUND")
        f.edge:SetAllPoints(f)
        f.edge:SetColorTexture(1, 1, 1, 0.10)
        f.bg = f:CreateTexture(nil, "BACKGROUND", nil, 1)
        f.bg:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
        f.bg:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -1, 1)
        f.bg:SetColorTexture(_G.DF_NS.VisualComp.RGB(0x16 / 255, 0x1A / 255, 0x22 / 255, 1))
    end
    local it = f:CreateTexture(nil, "ARTWORK")
    it:SetSize(PV.CARD_ICON, PV.CARD_ICON)
    it:SetPoint("LEFT", f, "LEFT", 6, 0)
    it:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(it) end
    f.iconTex = it
    f.name = MakeFS(f, 14, C_TEXT, "LEFT")
    f.name:SetPoint("TOPLEFT", f, "TOPLEFT", PV.CARD_TX, -6)
    f.name:SetWidth(PV.CARD_W - PV.CARD_TX - 7)
    f.name:SetWordWrap(false)
    f.meta = MakeFS(f, 12, C_GREY, "LEFT")
    f.meta:SetPoint("TOPLEFT", f, "TOPLEFT", PV.CARD_TX, -PV.CARD_META_Y)
    f.meta:SetWordWrap(false)
    f.cost = MakeFS(f, PV.CARD_COST_FS, C_GOLD, "RIGHT")
    f.cost:SetPoint("TOPRIGHT", f, "TOPRIGHT", -PV.CARD_COST_X, -PV.CARD_META_Y)
    f.cost:SetWordWrap(false)
    f.hover = f:CreateTexture(nil, "OVERLAY")
    f.hover:SetAllPoints(f)
    f.hover:SetColorTexture(1, 1, 1, 0.06)
    f.hover:Hide()
    f:SetScript("OnEnter", function(self)
        self.hover:Show()
        if self.__id and Host.DG and Host.DG.ShowItemTip then
            Host.DG.ShowItemTip(self, { self.__id }, self.__extra)
        end
    end)
    f:SetScript("OnLeave", function(self)
        self.hover:Hide()
        GameTooltip:Hide()
    end)
    f:SetScript("OnClick", function(self, button)
        if not self.__id then return end
        local it = self.__it or { self.__id }
        if Host.DG and Host.DG.ItemShiftClick then Host.DG.ItemShiftClick({ __it = it }, button) end
    end)
    ForwardWheel(f)
    if ns.ForeverSkin then ns.ForeverSkin.CardMouse(f,f.hover) end
    if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(f) end
    return f
end

function PV.TakeChip(idx)
    local c = PV.chips[idx]
    if not c then
        c = PV.NewChip(PV.child)
        c:Hide()
        PV.chips[idx] = c
        if idx > PV.nChip then PV.nChip = idx end
    end
    return c
end

local function LayoutCardText(f, native)
    local width = f.name.__pw or (PV.CARD_W - PV.CARD_TX - 7)
    if native then
        f.name:SetText(f.__title)
        ns.ForeverSkin.FitLabel(f.name,width,14,12)
        local reserved = 0
        if f.cost:IsShown() then
            local cost = math.min(width - 38, math.ceil(f.cost:GetStringWidth())+2)
            f.cost:SetWidth(math.max(1,cost))
            reserved = cost + 6
        end
        ns.ForeverSkin.FitLabel(f.meta,width-reserved,12,11)
        f.__fit = true
    else
        if f.__fit then
            local path, size, flags = f.name:GetFont()
            if size ~= 14 then f.name:SetFont(path,14,flags or "") end
            path, size, flags = f.meta:GetFont()
            if size ~= 12 then f.meta:SetFont(path,12,flags or "") end
            f.meta:SetWidth(0)
            f.cost:SetWidth(0)
            f.__fit = nil
        end
        f.name:SetText(Host.DG.FitText and Host.DG.FitText(f.__title,14,width) or f.__title)
    end
end

if ns.ForeverSkin then
    ns.ForeverSkin.OnChange(function(native)
        if not (PV.built and ns.PageVisible(PV.page)) then return end
        local function refresh(pool)
            for _, f in ipairs(pool or {}) do
                if f.__title and f:IsShown() then
                    if native and f.__levelPending then
                        PV.PaintCard(f, f.__id, true)
                    else
                        f.cost:SetWidth(0)
                        LayoutCardText(f,native)
                    end
                end
            end
        end
        refresh(PV.cards)
        refresh(PV.eliteCards)
        if PV.rankPop and PV.rankPop:IsShown() then refresh(PV.rankPop.cards) end
        if PV.sealPop and PV.sealPop:IsShown() then refresh(PV.sealPop.cards) end
    end)
end

function PV.PaintCard(f, id, showLvl)
    f.__id = id
    f.__showLvl, f.__levelPending = showLvl, nil
    local nm, ok
    if Host.DG and Host.DG.ItemName then nm, ok = Host.DG.ItemName(id) end
    f.__title = (ok and nm) or format(L["物品 #%d"], id or 0)
    f.meta:SetText("")
    if ok then
        if Host.DG.QColor and Host.DG.QualOf then
            local qr, qg, qb = Host.DG.QColor(Host.DG.QualOf(id))
            if qr then f.name:SetTextColor(_G.DF_NS.VisualComp.RGB(qr, qg, qb)) end
        end
        if Host.DG and Host.DG.ItemMeta then
            local meta = Host.DG.ItemMeta(id)
            if type(meta) == "string" and meta ~= "" then f.meta:SetText(meta) end
        end
        if showLvl then
            local lv = PV.ItemLvl(id)
            if type(lv) == "number" and lv > 0 then
                local base = f.meta:GetText()
                local tag = format(L["等级%d"], lv)
                if type(base) == "string" and base ~= "" then
                    f.meta:SetText(base .. " · " .. tag)
                else
                    f.meta:SetText(tag)
                end
            end
        end
    else
        f.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
        if Host.DG and Host.DG.RequestItem then Host.DG.RequestItem(id) end
    end
    f.iconTex:SetTexture(ItemIcon(id))
    if ns.hui and ns.hui.SetIconRing then
        local qq = (Host.DG and Host.DG.QualOf) and Host.DG.QualOf(id) or nil
        ns.hui.SetIconRing(f.iconTex, qq and { ns.hui.QColor(qq) } or nil)
    end
    PV.PaintCardCost(f)
end

function PV.CurName(cid)
    if type(C_CurrencyInfo) == "table" and type(C_CurrencyInfo.GetCurrencyInfo) == "function" then
        local ok, ci = pcall(C_CurrencyInfo.GetCurrencyInfo, cid)
        if ok and type(ci) == "table" and type(ci.name) == "string" and ci.name ~= "" then
            return ci.name
        end
    end
    return format(L["货币 #%d"], cid or 0)
end

function PV.CurIcon(cid)
    if type(C_CurrencyInfo) == "table" and type(C_CurrencyInfo.GetCurrencyInfo) == "function" then
        local ok, ci = pcall(C_CurrencyInfo.GetCurrencyInfo, cid)
        if ok and type(ci) == "table" and ci.iconFileID then return ci.iconFileID end
    end
    return nil
end

function PV.ItemIconFile(id)
    local fn = GetItemInfoInstant or (C_Item and C_Item.GetItemInfoInstant)
    if type(fn) == "function" then
        local ok, _, _, _, _, icon = pcall(fn, id)
        if ok and icon then return icon end
    end
    return nil
end

function PV.CostIconTex(ic, sz)
    if not ic then return "" end
    return format("|T%d:%d:%d|t", ic, sz, sz)
end

function PV.ItemLabel(id)
    if Host.DG and Host.DG.ItemName then
        local nm, ok = Host.DG.ItemName(id)
        if ok and type(nm) == "string" and nm ~= "" then return nm end
    end
    if Host.DG and Host.DG.RequestItem then Host.DG.RequestItem(id) end
    return format(L["物品 #%d"], id or 0)
end

function PV.MarkOfSlot(slot)
    for _, m in ipairs(RD.marks or {}) do
        if m.slot == slot then return m.id end
    end
    return nil
end

function PV.RankCostLine(c, iconSz, names)
    if type(c) ~= "table" then return nil end
    local honorTxt, markTxt
    if c.honor then
        local hi = PV.CurIcon(PV.HONOR_ID)
        honorTxt = (hi and (PV.CostIconTex(hi, iconSz) .. " ") or "") .. fmtN(c.honor) .. " " .. L["荣誉"]
    end
    if c.mark and c.markN then
        if names then
            markTxt = tostring(c.markN) .. " × " .. PV.ItemLabel(c.mark)
        else
            local mi = PV.ItemIconFile(c.mark)
            markTxt = tostring(c.markN) .. " " .. (mi and PV.CostIconTex(mi, iconSz) or PV.ItemLabel(c.mark))
        end
    end
    if honorTxt and markTxt then return honorTxt .. " + " .. markTxt end
    return honorTxt or markTxt
end

function PV.RankCostSpec(id)
    local c = RD.costs and RD.costs[id]
    if type(c) ~= "table" then return nil end
    return { kind = "rank", honor = c.honor, mark = c.mark, markN = c.markN }
end

function PV.RankTipLines(rank, id)
    if not rank then return nil end
    local head = format(L["军衔 %d"], rank)
    local c = RD.costs and RD.costs[id]
    local cost = c and PV.RankCostLine(c, 16, true)
    if cost then head = head .. " · " .. cost end
    return { { head, 1, 0.82, 0 } }
end

local function FillCardCost(f)
    if not f.cost then return end
    local spec = f.__cost
    if type(spec) ~= "table" then
        f.cost:SetText("")
        f.cost:Hide()
        return
    end
    local txt
    local iconSz = 12
    if spec.kind == "rank" then
        txt = PV.RankCostLine(spec, iconSz, false)
        if txt then f.meta:SetText(txt) end
        f.cost:SetText("")
        f.cost:Hide()
        return
    end
    if spec.kind == "seal" then
        local mi = PV.ItemIconFile(spec.mark)
        local hi = PV.CurIcon(PV.HONOR_ID)
        txt = format(L["军衔 %d"], spec.rank)
        if mi then txt = txt .. " · " .. PV.CostIconTex(mi, iconSz) end
        if spec.honor then
            txt = txt .. " + " .. (hi and (PV.CostIconTex(hi, iconSz) .. " ") or "")
                .. fmtN(spec.honor) .. " " .. L["荣誉"]
        end
        f.meta:SetText(txt)
        f.cost:SetText("")
        f.cost:Hide()
        return
    end
    if spec.kind == "blue" then
        local hi = PV.CurIcon(PV.HONOR_ID)
        local mi = PV.ItemIconFile(spec.mark)
        txt = PV.CostIconTex(hi, iconSz) .. " " .. fmtN(spec.honor)
            .. (mi and ("  " .. PV.CostIconTex(mi, iconSz)) or (" " .. PV.ItemLabel(spec.mark))) .. " ×" .. tostring(spec.markN)
    else
        local mi = PV.ItemIconFile(spec.mark)
        txt = (mi and (PV.CostIconTex(mi, iconSz) .. " ") or "") .. PV.ItemLabel(spec.mark)
    end
    f.cost:SetText(txt)
    f.cost:Show()
end

function PV.PaintCardCost(f)
    if not f.cost then return end
    local native = ns.ForeverSkin and ns.ForeverSkin.IsActive()
    if native then f.cost:SetWidth(0) end
    FillCardCost(f)
    if f.__title then LayoutCardText(f,native) end
end

function PV.SetCardCost(tier, k, blueId)
    local slot = PV.SET_SLOT_ORDER[k]
    if not slot then return nil end
    if tier == "blue" then
        local c = PV.BLUE_COST[slot]
        if not c then return nil end
        return { kind = "blue", honor = c[1], mark = c[2], markN = c[3] }
    end
    return { kind = "epic", mark = PV.MarkOfSlot(slot), blueId = blueId }
end

local pvpSrcIdx
local function PvpSrcMap()
    if pvpSrcIdx then return pvpSrcIdx end
    pvpSrcIdx = {}
    local sets = SD and SD.sets or {}
    for si = 1, #sets do
        local rec = sets[si]
        for _, side in ipairs({ "A", "H" }) do
            local blue = rec.blue and rec.blue[side] or {}
            local epic = rec.epic and rec.epic[side] or {}
            for k = 1, 6 do
                local slot = PV.SET_SLOT_ORDER[k]
                local c = slot and PV.BLUE_COST[slot]
                local bid = blue[k]
                local eid = epic[k]
                if c and bid then
                    pvpSrcIdx[bid] = { kind = "blue", honor = c[1], mark = c[2], markN = c[3] }
                end
                if slot and eid then
                    local mid = PV.MarkOfSlot(slot)
                    if mid then pvpSrcIdx[eid] = { kind = "epic", mark = mid } end
                end
            end
        end
    end
    return pvpSrcIdx
end

function PV.SourceOf(id)
    if type(id) ~= "number" then return nil end
    local rec = PvpSrcMap()[id]
    if not rec then return nil end
    local txt
    if rec.kind == "blue" then
        local hi = PV.CurIcon(PV.HONOR_ID)
        local mi = PV.ItemIconFile(rec.mark)
        txt = PV.CostIconTex(hi, 16) .. " " .. fmtN(rec.honor)
            .. (mi and ("  " .. PV.CostIconTex(mi, 16)) or "") .. " ×" .. tostring(rec.markN)
    else
        local mi = PV.ItemIconFile(rec.mark)
        txt = (mi and PV.CostIconTex(mi, 16) or "")
    end
    return { { L["兑换"], txt } }
end

local function MakeScrollBar(sc, ch, host)
    local HUI = ns.hui
    local bar = CreateFrame("Frame", nil, host)
    local tp
    if HUI and HUI.BuildCapsule then
        HUI.BuildCapsule(bar, 3, HUI.layer.L2)
    else
        local t = bar:CreateTexture(nil, "BACKGROUND")
        t:SetAllPoints(); t:SetColorTexture(0, 0, 0, 0.25)
    end
    bar:SetWidth(PV.ELITE_BAR_W)
    bar:SetFrameLevel((sc:GetFrameLevel() or 0) + 10)
    bar:Hide()
    local thumb = CreateFrame("Button", nil, bar)
    thumb:SetWidth(5)
    thumb:EnableMouse(true)
    local tpr
    if HUI and HUI.BuildCapsule then
        tpr = HUI.BuildCapsule(thumb, 2, HUI.layer.L4)
    else
        local tx = thumb:CreateTexture(nil, "OVERLAY")
        tx:SetAllPoints(); tx:SetColorTexture(1, 1, 1, 0.30)
        tpr = { tx }
    end
    thumb:SetScript("OnEnter", function()
        local c5 = HUI and HUI.layer and HUI.layer.L5
        if not (tpr and c5) then return end
        for _, t in ipairs(tpr) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(c5[1], c5[2], c5[3])) end
    end)
    thumb:SetScript("OnLeave", function()
        local c4 = HUI and HUI.layer and HUI.layer.L4
        if not (tpr and c4) then return end
        for _, t in ipairs(tpr) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(c4[1], c4[2], c4[3])) end
    end)
    thumb:SetPoint("TOP", bar, "TOP", 0, -1)
    local function Update()
        if not sc:IsShown() then bar:Hide() return end
        local viewH = sc.GetHeight and sc:GetHeight() or 0
        local contentH = ch.GetHeight and ch:GetHeight() or 0
        if not (viewH and contentH) or contentH <= viewH + 2 or viewH <= 0 then
            bar:Hide()
            return
        end
        bar:Show()
        local trackH = bar:GetHeight() - 2
        local maxScroll = contentH - viewH
        local v = sc.GetVerticalScroll and sc:GetVerticalScroll() or 0
        if type(v) ~= "number" then v = 0 end
        local frac = math.min(1, math.max(0, v / maxScroll))
        local th = math.max(24, trackH * viewH / contentH)
        thumb:SetHeight(th)
        thumb:ClearAllPoints()
        thumb:SetPoint("TOP", bar, "TOP", 0, -1 - frac * (trackH - th))
    end
    thumb:SetScript("OnMouseDown", function(self, btn)
        if btn ~= "LeftButton" then return end
        local scale = UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale() or 1
        local cy0 = select(2, GetCursorPosition()) / scale
        local sc0 = sc.GetVerticalScroll and sc:GetVerticalScroll() or 0
        if type(sc0) ~= "number" then sc0 = 0 end
        self:SetScript("OnUpdate", function(self)
            local cy = select(2, GetCursorPosition()) / scale
            local trackH = bar:GetHeight() - 2
            local span = trackH - thumb:GetHeight()
            if span <= 0 then return end
            local contentH = ch.GetHeight and ch:GetHeight() or 0
            local viewH = sc.GetHeight and sc:GetHeight() or 0
            local maxScroll = contentH - viewH
            if maxScroll <= 0 then return end
            sc:SetVerticalScroll(math.min(maxScroll, math.max(0, sc0 + (cy0 - cy) / span * maxScroll)))
        end)
    end)
    thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    thumb:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    if ns.ForeverSkin then ns.ForeverSkin.Scroll(bar, thumb) end
    return bar, Update
end

function PV.TakeCard(idx)
    local c = PV.cards[idx]
    if not c then
        c = PV.NewCard(PV.child)
        c:Hide()
        PV.cards[idx] = c
        if idx > PV.nCard then PV.nCard = idx end
    end
    return c
end

local function TakeEliteCard(idx)
    if not PV.eliteCards then PV.eliteCards = {}; PV.nEliteCard = 0 end
    local c = PV.eliteCards[idx]
    if not c then
        c = PV.NewCard(PV.eliteChild)
        c:Hide()
        PV.eliteCards[idx] = c
        if idx > PV.nEliteCard then PV.nEliteCard = idx end
    end
    return c
end

local function TakeLvlBtn(idx)
    local b = PV.lvlBtns[idx]
    if not b then
        b = NewButton(PV.child, "", LVL_BTN_W, 20, 13)
        b:Hide()
        b:SetScript("OnClick", function(self)
            if not self.__sec then return end
            PV.selLvl[self.__sec] = self.__lvl
            PV.Render()
        end)
        PV.lvlBtns[idx] = b
        if idx > PV.nLvlBtn then PV.nLvlBtn = idx end
    end
    return b
end

local function TakeLvlLabel(idx)
    local l = PV.lvlLabels[idx]
    if not l then
        l = MakeFS(PV.child, 13, C_GREY, "RIGHT")
        l:Hide()
        PV.lvlLabels[idx] = l
        if idx > PV.nLvlLbl then PV.nLvlLbl = idx end
    end
    return l
end

function PV.LvlBar(secKey, tiers, y)
    if #tiers == 0 then return end
    local cursor = PV.__lvlCursor or 1
    local anchor
    local gap, join = -20, "LEFT"
    for i = #tiers, 1, -1 do
        local lv = tiers[i]
        local b = TakeLvlBtn(cursor)
        b:ClearAllPoints()
        b.__sec = secKey
        b.__lvl = lv
        b:SetText(format("%d", lv))
        SetButtonSelected(b, PV.selLvl[secKey] == lv)
        if not anchor then
            b:SetPoint("TOPRIGHT", PV.child, "TOPRIGHT", gap, -(y - 2))
        else
            b:SetPoint("RIGHT", anchor, join, gap, 0)
        end
        b:Show()
        anchor = b
        gap = -LVL_BTN_GAP
        cursor = cursor + 1
    end
    local lb = TakeLvlLabel(cursor)
    lb:ClearAllPoints()
    lb:SetText(L["等级"])
    lb:SetPoint("RIGHT", anchor, "LEFT", -6, 0)
    lb:Show()
    cursor = cursor + 1
    PV.__lvlCursor = cursor
end

function PV.OnItemData(itemID)
    if not PV.built then return end
    local native = ns.ForeverSkin and ns.ForeverSkin.IsActive()
    if native and not ns.PageVisible(PV.page) then return end
    for i = 1, PV.nChip do
        local c = PV.chips[i]
        if c and c.__id == itemID and c:IsShown() then
            c.iconTex:SetTexture(ItemIcon(itemID))
            if ns.hui and ns.hui.SetIconRing then
                local cq = (Host.DG and Host.DG.QualOf) and Host.DG.QualOf(itemID) or nil
                ns.hui.SetIconRing(c.iconTex, cq and { ns.hui.QColor(cq) } or nil)
            end
        end
    end
    for i = 1, PV.nCard do
        local f = PV.cards[i]
        if f and f:IsShown() then
            local cs = f.__cost
            if f.__id == itemID then
                local level = f.__showLvl
                PV.PaintCard(f, itemID, native and level)
                if level and not native then f.__showLvl, f.__levelPending = true, true end
            elseif type(cs) == "table" and (cs.mark == itemID or cs.blueId == itemID) then
                PV.PaintCardCost(f)
            end
        end
    end
    for i = 1, (PV.nEliteCard or 0) do
        local f = PV.eliteCards and PV.eliteCards[i]
        if f and f.__id == itemID and f:IsShown() then PV.PaintCard(f, itemID) end
    end
    local pop = PV.rankPop
    if pop then
        for i = 1, (pop.nCard or 0) do
            local f = pop.cards[i]
            if f and f.__id == itemID and f:IsShown() then PV.PaintCard(f, itemID) end
        end
    end
    local sp = PV.sealPop
    if sp then
        for i = 1, (sp.nCard or 0) do
            local f = sp.cards[i]
            if f and f:IsShown() then
                if f.__id == itemID then
                    PV.PaintCard(f, itemID)
                elseif type(f.__cost) == "table" and f.__cost.kind == "seal" and f.__cost.mark == itemID then
                    PV.PaintCardCost(f)
                end
            end
        end
    end
end

function PV.Build(page)
    if PV.built or PV.building then return end
    PV.building = true
    ns.PvPPhased(57, coroutine.create(function()
    PV.page = page
    PV.tabs = {}
    PV.chips = {}
    PV.cards = {}
    PV.nChip = 0
    PV.nCard = 0
    PV.rankRows = {}
    PV.capRows = {}
    PV.setRows = {}
    PV.taskRows = {}
    PV.legacyRows = {}
    PV.markChips = {}
    PV.repBtns = {}
    PV.battleBtns = {}
    PV.spRows = {}
    PV.goalBtns = {}
    PV.simBtns = {}
    PV.mileTicks = {}
    PV.mileLabels = {}
    PV.labels = {}
    PV.faction = MyFaction()
    PV.selSet = 1
    PV.selRep = "spear"
    PV.selLvl = {}
    PV.selEliteClass = ""
    PV.lvlBtns = {}
    PV.lvlLabels = {}
    PV.nLvlBtn = 0
    PV.nLvlLbl = 0
    PV.goal = 14
    PV.simRank = nil
    coroutine.yield()

    local headCard = CreateFrame("Frame", nil, page)
    headCard:SetSize(PV.W, PV.HEAD_H)
    headCard:SetPoint("TOPLEFT", page, "TOPLEFT", PV.X, -PV.HEAD_TOP)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        local headFill = ns.hui.BuildRoundedBG(headCard, 6, ns.hui.layer.L1, "both", false)
        local headBorder, headCovers
        if ns.hui.BuildRoundBorder then
            headBorder, headCovers = ns.hui.BuildRoundBorder(headCard, 6, ns.hui.CARD_BORDER, headCard, "OVERLAY", "both", 1)
        end
        if ns.ForeverSkin and headFill then
            ns.ForeverSkin.Card(headCard, headFill, headBorder, nil, true)
            ns.ForeverSkin.Suppress(headCard, headCovers)
            ns.ForeverSkin.Chamfer(headCard, 6)
        end
    else
        headCard.edge = headCard:CreateTexture(nil, "BACKGROUND")
        headCard.edge:SetAllPoints(headCard)
        headCard.edge:SetColorTexture(1, 1, 1, 0.10)
        headCard.bg = headCard:CreateTexture(nil, "BACKGROUND", nil, 1)
        headCard.bg:SetPoint("TOPLEFT", headCard, "TOPLEFT", 1, -1)
        headCard.bg:SetPoint("BOTTOMRIGHT", headCard, "BOTTOMRIGHT", -1, 1)
        headCard.bg:SetColorTexture(_G.DF_NS.VisualComp.RGB(0x10 / 255, 0x13 / 255, 0x1A / 255, 1))
    end
    headCard.art = headCard:CreateTexture(nil, "BACKGROUND")
    headCard.art:SetDrawLayer("BACKGROUND", 2)
    local function LayoutHeadArt(native)
        if native == nil and ns.ForeverSkin then native = ns.ForeverSkin.IsActive() end
        headCard.art:ClearAllPoints()
        if native and headCard.__dfLook and headCard.__dfLook.role == "card" then
            headCard.art:SetPoint("TOPLEFT", headCard, "TOPLEFT", 6, -6)
            headCard.art:SetPoint("BOTTOMRIGHT", headCard, "BOTTOMRIGHT", -6, 6)
        else
            headCard.art:SetAllPoints(headCard)
        end
    end
    LayoutHeadArt()
    if ns.ForeverSkin then ns.ForeverSkin.OnChange(LayoutHeadArt) end
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(headCard.art) end
    headCard.art:SetTexture(PV.HEAD_ART)
    headCard.art:SetTexCoord(PV.HEAD_TEX[1], PV.HEAD_TEX[2], PV.HEAD_TEX[3], PV.HEAD_TEX[4])
    headCard.dim = headCard:CreateTexture(nil, "ARTWORK")
    headCard.dim:SetAllPoints(headCard)
    headCard.dim:SetColorTexture(0, 0, 0, 0.45)
    PV.headCard = headCard
    PV.headUI = CreateFrame("Frame", nil, headCard)
    PV.headUI:SetAllPoints(headCard)

    local title = MakeFS(PV.headUI, 16, C_WHITE, "LEFT")
    title:SetPoint("TOPLEFT", PV.headUI, "TOPLEFT", PV.HEAD_PAD, -PV.TITLE_Y)
    title:SetText(L["PvP"])
    local count = MakeFS(PV.headUI, 14, C_GREY, "RIGHT")
    count:SetPoint("TOPRIGHT", PV.headUI, "TOPRIGHT", -PV.HEAD_PAD, -PV.TITLE_Y)
    count:SetText(format(L["共 14 级军衔 · 每阵营 15 套 · 更新于 %s"], SD.updated))
    local note = MakeFS(PV.headUI, 14, C_GREY, "LEFT")
    note:SetPoint("TOPLEFT", PV.headUI, "TOPLEFT", PV.HEAD_PAD, -PV.NOTE_Y)
    note:SetText(L["军衔点数来自战场与加基森 PvP 任务，荣誉另来自荣誉击杀（上限 25,000）"])
    PV.title, PV.count, PV.note = title, count, note

    for i, def in ipairs(TAB_DEFS) do
        local bt = NewButton(headCard, def.text, PV.TAB_W, PV.TAB_H, 14)
        bt:SetPoint("TOPLEFT", headCard, "TOPLEFT", PV.HEAD_PAD + (i - 1) * PV.TAB_STEP, -PV.TAB_Y)
        SetButtonSelected(bt, def.key == (PV.cur or "ranks"))
        bt:SetScript("OnClick", function() PV.SetTab(def.key) end)
        PV.tabs[def.key] = bt
    end
    coroutine.yield()

    local scroll = CreateFrame("ScrollFrame", nil, page)
    scroll:SetPoint("TOPLEFT", page, "TOPLEFT", PV.X, -PV.TOP)
    scroll:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -4, PV.X)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(_, delta)
        if Host.DG and Host.DG.WheelScroll then
            Host.DG.WheelScroll(PV.scroll, PV.child, delta)
        end
    end)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(PV.W, 10)
    scroll:SetScrollChild(child)
    PV.scroll, PV.child = scroll, child
    coroutine.yield()
    local function NewRoundCard(w, h, inner)
        local f = CreateFrame("Frame", nil, child)
        f:SetSize(w, h)
        local layer = ns.hui and ns.hui.layer
        local r1, g1, b1 = 0x10, 0x13, 0x1A
        if inner then r1, g1, b1 = 0x16, 0x1A, 0x22 end
        if ns.hui and ns.hui.BuildRoundedBG and layer then
            local base, border = ns.hui.BuildRoundedBG(f, 6, inner and layer.L2 or layer.L1, "both", true, 1)
            if ns.ForeverSkin then
                ns.ForeverSkin.Card(f,base,border,nil,true)
                if not inner then ns.ForeverSkin.Chamfer(f,6) end
                if inner and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(f) end
            end
        else
            f.edge = f:CreateTexture(nil, "BACKGROUND")
            f.edge:SetAllPoints(f)
            f.edge:SetColorTexture(1, 1, 1, 0.10)
            f.bg = f:CreateTexture(nil, "BACKGROUND", nil, 1)
            f.bg:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
            f.bg:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -1, 1)
            f.bg:SetColorTexture(_G.DF_NS.VisualComp.RGB(r1 / 255, g1 / 255, b1 / 255, 1))
        end
        return f
    end
    PV.rankCard = NewRoundCard(500, 532)
    PV.capCard = NewRoundCard(PV.W - 512, 532)
    PV.weekBig = NewRoundCard(PV.W, 100)
    PV.weekCard1 = NewRoundCard(PV.WEEK_CARD_W, 100, true)
    PV.weekCard2 = NewRoundCard(PV.WEEK_CARD_W, 100, true)
    PV.repCard = NewRoundCard(PV.W, 100)
    PV.setsLeftCard = NewRoundCard(PV.SETS_LIST_W, 100)
    PV.setsRightCard = NewRoundCard(PV.W - 264, 100)
    coroutine.yield()
    local baseLvl = (child.GetFrameLevel and type(child:GetFrameLevel()) == "number") and child:GetFrameLevel() or 0
    if baseLvl > 0 then
        for _, f in ipairs({ PV.weekCard1, PV.weekCard2, PV.repCard, PV.setsLeftCard, PV.setsRightCard }) do
            if f.SetFrameLevel then f:SetFrameLevel(baseLvl - 1) end
        end
        if baseLvl > 2 and PV.weekBig.SetFrameLevel then PV.weekBig:SetFrameLevel(baseLvl - 2) end
    end
    coroutine.yield()
    PV.rankUI = CreateFrame("Frame", nil, PV.rankCard)
    PV.rankUI:SetAllPoints(PV.rankCard)
    PV.capUI = CreateFrame("Frame", nil, PV.capCard)
    PV.capUI:SetAllPoints(PV.capCard)

    coroutine.yield()

    for i = 1, 14 do
        local r = CreateFrame("Button", nil, child)
        r:SetSize(476, 34)
        r.zebra = PV.rankCard:CreateTexture(nil, "BACKGROUND", nil, 2)
        r.zebra:SetAllPoints(r)
        r.zebra:SetColorTexture(1, 1, 1, 0.06)
        r.zebra:SetShown(i % 2 == 0)
        r.badge = r:CreateTexture(nil, "ARTWORK")
        r.badge:SetSize(24, 24)
        r.badge:SetPoint("TOPLEFT", r, "TOPLEFT", 0, -5)
        if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(r.badge) end
        r.name = MakeFS(r, 14, C_GOLD, "LEFT")
        r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 32, -9)
        r.name:SetWidth(152)
        r.name:SetWordWrap(false)
        r.pts = MakeFS(r, 14, C_TEXT, "RIGHT")
        r.pts:SetPoint("TOPRIGHT", r, "TOPLEFT", 210, -9)
        r.cum = MakeFS(r, 14, C_GREY, "RIGHT")
        r.cum:SetPoint("TOPRIGHT", r, "TOPLEFT", 280, -9)
        r.more = NewButton(r, "", PV.MORE_BTN_W, 24, 14)
        r.more:SetPoint("RIGHT", r, "RIGHT", 0, 0)
        r.more:SetScript("OnEnter", function(self)
            if self.__seal and SetTip then
                SetTip(self, L["查看该军衔印记可兑换的套装"])
            elseif self.__rank and self.__total and self.__total > 4 and SetTip then
                SetTip(self, format(L["查看全部 %d 件奖励"], self.__total))
            end
        end)
        r.more:SetScript("OnClick", function(self)
            if self.__seal then
                PV.OpenSealPop(self.__rank)
            elseif self.__total and self.__total > 4 then
                PV.OpenRankPop(self.__rank)
            end
        end)
        r.sep = r:CreateTexture(nil, "BACKGROUND")
        r.sep:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 0, 0)
        r.sep:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", 0, 0)
        r.sep:SetHeight(1)
        r.sep:SetColorTexture(1, 1, 1, 0.06)
        ForwardWheel(r)
        PV.rankRows[i] = r
        if i % 2 == 0 then coroutine.yield() end
    end

    PV.rankHead = {
        lvl = MakeFS(PV.rankUI, 14, C_GOLD, "LEFT"),
        pts = MakeFS(PV.rankUI, 14, C_GOLD, "RIGHT"),
        cum = MakeFS(PV.rankUI, 14, C_GOLD, "RIGHT"),
        week = MakeFS(PV.rankUI, 14, C_GOLD, "RIGHT"),
        rew = MakeFS(PV.rankUI, 14, C_GOLD, "LEFT"),
    }
    PV.rankHead.lvl:SetText(L["等级"])
    PV.rankHead.pts:SetText(L["点数"])
    PV.rankHead.cum:SetText(L["累计"])
    PV.rankHead.week:SetText(L["最早解锁"])
    PV.rankHead.rew:SetText(L["奖励"])
    PV.rankBadge = child:CreateTexture(nil, "ARTWORK")
    PV.rankBadge:SetSize(24, 24)
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(PV.rankBadge) end
    coroutine.yield()

    local capColW = floor((PV.WEEK_CARD_W - 24) / 2) - 16
    for i = 1, 10 do
        local r = CreateFrame("Frame", nil, child)
        r:SetSize(capColW, 30)
        r.week = MakeFS(r, 14, C_TEXT, "LEFT")
        r.week:SetPoint("TOPLEFT", r, "TOPLEFT", 4, -7)
        r.rank = MakeFS(r, 14, C_GOLD, "LEFT")
        r.rank:SetPoint("TOPLEFT", r, "TOPLEFT", 64, -7)
        r.barBG = r:CreateTexture(nil, "BACKGROUND")
        r.barBG:SetPoint("TOPLEFT", r, "TOPLEFT", 116, -9)
        r.barBG:SetSize(110, 10)
        r.bar = r:CreateTexture(nil, "ARTWORK")
        r.bar:SetPoint("TOPLEFT", r.barBG, "TOPLEFT", 0, 0)
        r.bar:SetHeight(10)
        local acb = (ns.hui and ns.hui.ACCENT) or { 0.27, 0.75, 0.45 }
        r.bar:SetColorTexture(_G.DF_NS.VisualComp.RGB(acb[1], acb[2], acb[3], 0.85))
        r.cum = MakeFS(r, 14, C_TEXT, "RIGHT")
        r.cum:SetPoint("TOPRIGHT", r, "TOPLEFT", capColW - 56, -7)
        r.inc = MakeFS(r, 14, C_GREY, "RIGHT")
        r.inc:SetPoint("TOPRIGHT", r, "TOPLEFT", capColW - 4, -7)
        r.sep = r:CreateTexture(nil, "BACKGROUND")
        r.sep:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 2, 0)
        r.sep:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -2, 0)
        r.sep:SetHeight(1)
        r.sep:SetColorTexture(1, 1, 1, 0.06)
        PV.capRows[i] = r
    end
    coroutine.yield()
    PV.wkRows = {}
    for i = 1, 10 do
        local r = CreateFrame("Frame", nil, child)
        r:SetSize(400, 44)
        r.zebra = PV.capCard:CreateTexture(nil, "BACKGROUND", nil, 2)
        r.zebra:SetAllPoints(r)
        r.zebra:SetColorTexture(1, 1, 1, 0.06)
        r.zebra:SetShown(i % 2 == 0)
        r.week = MakeFS(r, 14, C_GREY, "LEFT")
        r.week:SetPoint("TOPLEFT", r, "TOPLEFT", 0, -13)
        r.week:SetWordWrap(false)
        r.badge = r:CreateTexture(nil, "ARTWORK")
        r.badge:SetSize(20, 20)
        r.badge:SetPoint("TOPLEFT", r, "TOPLEFT", 62, -12)
        if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(r.badge) end
        r.rank = MakeFS(r, 14, C_GOLD, "LEFT")
        r.rank:SetPoint("TOPLEFT", r, "TOPLEFT", 88, -13)
        r.rank:SetWordWrap(false)
        r.cum = MakeFS(r, 14, C_TEXT, "RIGHT")
        r.cum:SetPoint("TOPRIGHT", r, "TOPLEFT", 292, -13)
        r.inc = MakeFS(r, 14, C_GREY, "RIGHT")
        r.inc:SetPoint("TOPRIGHT", r, "TOPLEFT", 368, -13)
        r.inc:SetTextColor(_G.DF_NS.VisualComp.RGB(0.27, 0.75, 0.45, 1))
        r.sep = r:CreateTexture(nil, "BACKGROUND")
        r.sep:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 0, 0)
        r.sep:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", 0, 0)
        r.sep:SetHeight(1)
        r.sep:SetColorTexture(1, 1, 1, 0.06)
        ForwardWheel(r)
        PV.wkRows[i] = r
        if i % 2 == 0 then coroutine.yield() end
    end

    PV.capHead = {
        week = MakeFS(PV.capUI, 14, C_GREY, "LEFT"),
        rank = MakeFS(PV.capUI, 14, C_GREY, "LEFT"),
        cum = MakeFS(PV.capUI, 14, C_GREY, "RIGHT"),
        inc = MakeFS(PV.capUI, 14, C_GREY, "RIGHT"),
    }
    PV.capHead.week:SetText(L["周"])
    PV.capHead.rank:SetText(L["达到军衔"])
    PV.capHead.cum:SetText(L["累计上限"])
    PV.capHead.inc:SetText(L["本周增量"])
    PV.capNote = MakeFS(PV.capUI, 14, C_GREY, "LEFT")
    PV.capNote:SetWidth(400)
    PV.capNote:SetWordWrap(false)
    PV.labels.capNote = PV.capNote
    coroutine.yield()

    for i = 1, #SD.sets do
        local bt = CreateFrame("Button", nil, child)
        bt:SetSize(228, PV.ROW_H)
        local ic = bt:CreateTexture(nil, "ARTWORK")
        ic:SetSize(20, 20)
        ic:SetPoint("TOPLEFT", bt, "TOPLEFT", 8, -5)
        ic:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(ic) end
        bt.iconTex = ic
        bt.name = MakeFS(bt, 14, C_TEXT, "LEFT")
        bt.name:SetPoint("TOPLEFT", bt, "TOPLEFT", 36, -6)
        bt.name:SetWordWrap(false)
        bt.count = MakeFS(bt, 14, C_GREY, "RIGHT")
        bt.count:SetPoint("TOPRIGHT", bt, "TOPRIGHT", -8, -8)
        local hlayer = ns.hui and ns.hui.layer
        if ns.hui and ns.hui.BuildRoundedBG and hlayer then
            local fill, border = ns.hui.BuildRoundedBG(bt, 6, hlayer.L2, "both", true, 1)
            bt.__huiCard = { fill = fill, border = border }
            if ns.hui.BuildCapsule then
                local hp = ns.hui.BuildCapsule(bt, 6, hlayer.L4, 1, 2)
                for _, t in ipairs(hp) do t:Hide() end
                bt.__hov = hp
            end
        else
            bt.bg = bt:CreateTexture(nil, "BACKGROUND")
            bt.bg:SetAllPoints(bt)
            bt.bg:SetColorTexture(1, 1, 1, 0.04)
        end
        bt.hover = bt:CreateTexture(nil, "OVERLAY")
        bt.hover:SetAllPoints(bt)
        bt.hover:SetColorTexture(1, 1, 1, 0.06)
        bt.hover:Hide()
        bt:SetScript("OnEnter", function(self)
            if self.__sel then return end
            if self.__dfLook and self.__dfLook.role=="sideRow" and ns.ForeverSkin.IsActive() then return end
            if self.__hov then
                for _, t in ipairs(self.__hov) do t:Show() end
            elseif self.hover then
                self.hover:Show()
            end
        end)
        bt:SetScript("OnLeave", function(self)
            if self.__dfLook and self.__dfLook.role=="sideRow" and ns.ForeverSkin.IsActive() then return end
            if self.__sel then
                if ns.hui and ns.hui.HuiCardState then ns.hui.HuiCardState(self, "norm") end
                return
            end
            if self.__hov then
                for _, t in ipairs(self.__hov) do t:Hide() end
            elseif self.hover then
                self.hover:Hide()
            end
        end)
        bt.__idx = i
        bt:SetScript("OnClick", function(self)
            PV.selSet = self.__idx
            PV.Render()
        end)
        ForwardWheel(bt)
        if ns.ForeverSkin and bt.__huiCard then
            ns.ForeverSkin.SideRow(bt)
            ns.ForeverSkin.Suppress(bt,bt.__huiCard.fill,bt.__huiCard.border,bt.__hov)
        end
        PV.setRows[i] = bt
        if i % 4 == 0 then coroutine.yield() end
    end

    PV.markArrows = {}
    for i = 1, 8 do
        local m = RD.marks[i]
        local bt = CreateFrame("Button", nil, child)
        bt:SetSize(PV.MARK_IN_W, PV.MARK_IN_H)
        local ic = bt:CreateTexture(nil, "ARTWORK")
        ic:SetSize(PV.MARK_ICON, PV.MARK_ICON)
        ic:SetPoint("TOPLEFT", bt, "TOPLEFT", PV.MARK_PAD_X, -PV.MARK_PAD_Y)
        ic:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(ic) end
        bt.iconTex = ic
        bt.rank = MakeFS(bt, 14, C_GOLD, "LEFT")
        bt.rank:SetPoint("TOPLEFT", bt, "TOPLEFT",
            PV.MARK_PAD_X + PV.MARK_ICON + PV.MARK_TXT_GAP,
            -((PV.MARK_IN_H - PV.MARK_RANK_H) / 2 + PV.MARK_RANK_DY))
        bt.__id = m.id
        ForwardWheel(bt)
        local hlayer = ns.hui and ns.hui.layer
        if ns.hui and ns.hui.BuildRoundedBG and hlayer then
            local fill, border = ns.hui.BuildRoundedBG(bt, 6, hlayer.L2, "both", true, 1)
            bt.__huiCard = { fill = fill, border = border }
            if ns.hui.BuildCapsule then
                local hp = ns.hui.BuildCapsule(bt, 6, hlayer.L4, 1, 2)
                for _, t in ipairs(hp) do t:Hide() end
                bt.__hov = hp
            end
        else
            bt.bg = bt:CreateTexture(nil, "BACKGROUND")
            bt.bg:SetAllPoints(bt)
            bt.bg:SetColorTexture(1, 1, 1, 0.04)
        end
        bt:SetScript("OnEnter", function(self)
            if self.__hov then
                for _, t in ipairs(self.__hov) do t:Show() end
            elseif self.bg then
                self.bg:SetColorTexture(1, 1, 1, 0.10)
            end
            if Host.DG and Host.DG.ShowItemTip then
                Host.DG.ShowItemTip(self, { self.__id }, self.__extra)
            end
        end)
        bt:SetScript("OnLeave", function(self)
            if self.__hov then
                for _, t in ipairs(self.__hov) do t:Hide() end
            elseif self.bg then
                self.bg:SetColorTexture(1, 1, 1, 0.04)
            end
            GameTooltip:Hide()
        end)
        if ns.ForeverSkin and bt.__huiCard then
            ns.ForeverSkin.Card(bt,bt.__huiCard.fill,bt.__huiCard.border,bt.__hov,true)
            ns.ForeverSkin.CardMouse(bt)
            if ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(bt) end
        end
        PV.markChips[i] = bt
    end
    local arHost = CreateFrame("Frame", nil, child)
    local markBaseLvl = (child.GetFrameLevel and type(child:GetFrameLevel()) == "number")
        and child:GetFrameLevel() or 0
    if markBaseLvl > 0 and arHost.SetFrameLevel then arHost:SetFrameLevel(markBaseLvl + 1) end
    for i = 1, 7 do
        local ar = arHost:CreateTexture(nil, "ARTWORK")
        ar:SetSize(PV.MARK_ARROW, PV.MARK_ARROW)
        ar:SetTexture(PV.MARK_ARROW_TEX)
        ar:SetVertexColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GOLD)))
        ar:Hide()
        PV.markArrows[i] = ar
    end
    coroutine.yield()

    for i = 1, 2 do
        local bt = NewButton(headCard, i == 1 and L["联盟"] or L["部落"], PV.TAB_W, PV.TAB_H, 14)
        local bfs = bt:GetFontString()
        if bfs then
            if i == 1 then
                bfs:SetTextColor(_G.DF_NS.VisualComp.RGB(0.40, 0.62, 1.00, 1))
            else
                bfs:SetTextColor(_G.DF_NS.VisualComp.RGB(1.00, 0.36, 0.26, 1))
            end
            bfs:ClearAllPoints()
            bfs:SetPoint("TOPLEFT", bt, "TOPLEFT", 7 + 16 + 3, 0)
            bfs:SetPoint("BOTTOMRIGHT", bt, "BOTTOMRIGHT", -2, 0)
            bfs:SetJustifyH("CENTER")
        end
        bt.__huiKeepTextColor = true
        local bic = bt:CreateTexture(nil, "OVERLAY")
        bic:SetTexture(i == 1 and PV.FAC_ICON.a or PV.FAC_ICON.h)
        bic:SetSize(16, 16)
        bic:SetPoint("LEFT", bt, "LEFT", 7, 0)
        if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(bic) end
        bt.__fac = (i == 1) and "A" or "H"
        bt:SetScript("OnClick", function(self)
            PV.faction = self.__fac
            PV.Render()
            if PV.sealPop and PV.sealPop:IsShown() then PV.RenderSealPop() end
        end)
        PV["facBtn" .. i] = bt
    end
    function PV.PaintFac()
        for i = 1, 2 do
            local bt = PV["facBtn" .. i]
            if bt then
                local on = (i == 1 and PV.faction == "A") or (i == 2 and PV.faction == "H")
                SetButtonSelected(bt, on)
                local fs = bt:GetFontString()
                if fs then
                    if i == 1 then
                        fs:SetTextColor(_G.DF_NS.VisualComp.RGB(0.40, 0.62, 1.00))
                    else
                        fs:SetTextColor(_G.DF_NS.VisualComp.RGB(1.00, 0.36, 0.26))
                    end
                end
            end
        end
    end
    coroutine.yield()

    for i, def in ipairs(REP_DEFS) do
        local bt = NewButton(child, def.text, 120, 24, 14)
        bt.__rep = def.key
        bt:SetScript("OnClick", function(self)
            PV.selRep = self.__rep
            PV.Render()
        end)
        PV.repBtns[i] = bt
    end
    coroutine.yield()

    for i, bg in ipairs(BATTLE_BGS) do
        local bt = NewButton(child, bg.label, 120, 24, 14)
        bt.__rep = bg.key
        bt:SetScript("OnClick", function(self)
            PV.selRep = self.__rep
            PV.Render()
        end)
        PV.battleBtns[i] = bt
    end
    coroutine.yield()

    for i = 1, #TASK_TEXTS do
        local r = CreateFrame("Frame", nil, child)
        r:SetSize(PV.W - 24, 24)
        r.dot = MakeFS(r, 14, C_GOLD, "LEFT")
        r.dot:SetPoint("TOPLEFT", r, "TOPLEFT", 10, -4)
        r.dot:SetText("·")
        r.txt = MakeFS(r, 14, C_TEXT, "LEFT")
        r.txt:SetPoint("TOPLEFT", r, "TOPLEFT", 28, -4)
        r.txt:SetText(TASK_TEXTS[i])
        PV.taskRows[i] = r
    end
    coroutine.yield()

    for i = 1, #LEGACY_TEXTS do
        local r = CreateFrame("Frame", nil, child)
        r:SetSize(PV.W - 24, 24)
        r.dot = MakeFS(r, 14, C_GOLD, "LEFT")
        r.dot:SetPoint("TOPLEFT", r, "TOPLEFT", 10, -4)
        r.dot:SetText("·")
        r.txt = MakeFS(r, 14, C_TEXT, "LEFT")
        r.txt:SetPoint("TOPLEFT", r, "TOPLEFT", 28, -4)
        r.txt:SetText(LEGACY_TEXTS[i])
        PV.legacyRows[i] = r
    end
    coroutine.yield()

    local secSpecs = {
        { key = "ranksHead", fs = 14, col = C_GOLD },
        { key = "ranksFoot", fs = 14, col = C_GREY, wrap = true },
        { key = "capsFoot",  fs = 14, col = C_GREY, wrap = true },
        { key = "weekCaps",  fs = 14, col = C_GOLD },
        { key = "setsMarks", fs = 14, col = C_GOLD },
        { key = "setsBlue",  fs = 14, col = C_GOLD },
        { key = "setsEpic",  fs = 14, col = C_GOLD },
        { key = "setsNote",  fs = 14, col = C_GREY, wrap = true },
        { key = "bfHead",    fs = 14, col = C_GOLD },
        { key = "bfFoot",    fs = 14, col = C_GREY, wrap = true },
        { key = "taskHead",  fs = 14, col = C_GOLD },
        { key = "legHead",   fs = 14, col = C_GOLD },
        { key = "spHead",    fs = 14, col = C_GOLD },
        { key = "spRule",    fs = 14, col = C_TEXT },
        { key = "spNote",    fs = 14, col = C_GREY, wrap = true },
        { key = "sprHead",   fs = 14, col = C_GOLD },
        { key = "sprState",  fs = 14, col = C_TEXT },
        { key = "sprMile",   fs = 14, col = C_GOLD },
        { key = "sprScene",  fs = 14, col = C_GOLD },
        { key = "sprGoal",   fs = 14, col = C_TEXT },
        { key = "sprSim",    fs = 14, col = C_TEXT },
        { key = "sprPath1",  fs = 14, col = C_GOLD },
        { key = "sprPath2",  fs = 14, col = C_TEXT },
        { key = "sprNote",   fs = 14, col = C_GREY, wrap = true },
        { key = "setDetailName", fs = 16, col = C_WHITE },
        { key = "setDetailSpec", fs = 14, col = C_GREY },
    }
    for i = 1, 3 do
        secSpecs[#secSpecs + 1] = { key = "bHead" .. i, fs = 14, col = C_GOLD }
        secSpecs[#secSpecs + 1] = { key = "bRule" .. i, fs = 14, col = C_TEXT }
        secSpecs[#secSpecs + 1] = { key = "bDesc" .. i, fs = 14, col = C_GREY, wrap = true }
        secSpecs[#secSpecs + 1] = { key = "bAch" .. i, fs = 14, col = C_TEXT }
    end
    for i = 1, 4 do
        secSpecs[#secSpecs + 1] = { key = "bSec" .. i, fs = 14, col = C_GOLD }
    end
    for _, sp in ipairs(secSpecs) do
        local fs = MakeFS(child, sp.fs, sp.col, "LEFT")
        if sp.wrap then
            fs:SetWordWrap(true)
            fs:SetWidth(PV.W - 32)
        end
        PV.labels[sp.key] = fs
    end
    coroutine.yield()

    PV.cur = "ranks"
    PV.RenderRanks()
    PV.PaintFac()
    coroutine.yield()

    coroutine.yield()
    PV.setDetailIcon = child:CreateTexture(nil, "ARTWORK")
    PV.setDetailIcon:SetSize(24, 24)
    PV.setDetailIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(PV.setDetailIcon) end

    if SetTip then
        SetTip(PV.title, L["军衔不会衰减：没有任何东西会扣点数，等级是一条只增不减的进度条"])
    end

    PV.badge = child:CreateTexture(nil, "ARTWORK")
    PV.badge:SetSize(40, 40)
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(PV.badge) end

    PV.mileBG = child:CreateTexture(nil, "BACKGROUND")
    PV.mileBG:SetColorTexture(1, 1, 1, 0.08)
    PV.mileRed = child:CreateTexture(nil, "ARTWORK")
    PV.mileRed:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.85, 0.3, 0.25, 0.5))
    PV.mileMark = child:CreateTexture(nil, "OVERLAY")
    PV.mileMark:SetColorTexture(_G.DF_NS.VisualComp.RGB(1, 0.82, 0, 0.95))
    coroutine.yield()
    for i = 1, 4 do
        PV.mileTicks[i] = child:CreateTexture(nil, "OVERLAY")
        PV.mileTicks[i]:SetColorTexture(1, 1, 1, 0.35)
        PV.mileLabels[i] = MakeFS(child, 14, C_GREY, "CENTER")
    end
    coroutine.yield()

    for i = 1, 5 do
        local r = CreateFrame("Frame", nil, child)
        r:SetSize(PV.W - 24, 26)
        r.sit = MakeFS(r, 14, C_GOLD, "LEFT")
        r.sit:SetPoint("TOPLEFT", r, "TOPLEFT", 6, -4)
        r.need = MakeFS(r, 14, C_TEXT, "RIGHT")
        r.need:SetPoint("TOPRIGHT", r, "TOPLEFT", 330, -4)
        r.rem = MakeFS(r, 14, C_GREY, "RIGHT")
        r.rem:SetPoint("TOPRIGHT", r, "TOPLEFT", 460, -4)
        r.res = MakeFS(r, 14, C_TEXT, "RIGHT")
        r.res:SetPoint("TOPRIGHT", r, "TOPLEFT", 690, -4)
        r.sep = r:CreateTexture(nil, "BACKGROUND")
        r.sep:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 4, 0)
        r.sep:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -4, 0)
        r.sep:SetHeight(1)
        r.sep:SetColorTexture(1, 1, 1, 0.06)
        ForwardWheel(r)
        PV.spRows[i] = r
    end
    coroutine.yield()

    for i = 1, 13 do
        local bt = NewButton(child, format("R%d", i + 1), 34, 24, 14)
        bt.__goal = i + 1
        bt:SetScript("OnClick", function(self)
            PV.goal = self.__goal
            PV.Render()
        end)
        PV.goalBtns[i] = bt
    end
    coroutine.yield()
    for i = 1, 14 do
        local bt = NewButton(child, format("R%d", i), 34, 24, 14)
        bt.__sim = i
        bt:SetScript("OnClick", function(self)
            if PV.simRank == self.__sim then
                PV.simRank = nil
            else
                PV.simRank = self.__sim
            end
            PV.Render()
        end)
        PV.simBtns[i] = bt
    end

    coroutine.yield()

    local POP_W, POP_H = PV.W - 40, 372
    local pop = CreateFrame("Frame", "DungeonsForeverPvPRankPop", page, "BackdropTemplate")
    pop:SetSize(POP_W, POP_H)
    pop:SetPoint("CENTER", page, "CENTER", 0, 0)
    pop:SetFrameStrata("DIALOG")
    pop:SetFrameLevel(page:GetFrameLevel() + 30)
    pop:EnableMouse(true)
    local popFill
    if ns.hui and ns.huiTheme == "hui" and ns.hui.SkinPopup and ns.hui.layer then
        popFill = ns.hui.SkinPopup(pop, 8, "both", ns.hui.layer.L1)
        if ns.hui.SkinShadow then ns.hui.SkinShadow(pop, nil, nil, 8) end
    elseif ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        ns.hui.BuildRoundedBG(pop, 8, ns.hui.layer.L1, "both", true, 1)
    else
        local b = pop:CreateTexture(nil, "BACKGROUND")
        b:SetAllPoints(pop)
        b:SetColorTexture(_G.DF_NS.VisualComp.RGB(0x0A/255, 0x0C/255, 0x10/255, 0.97))
    end
    if ns.ForeverSkin and ns.ForeverSkin.Register then
        if popFill then pop.__dfWindowFill = popFill end
        ns.ForeverSkin.Register(pop, "hudWindow")
    end
    pop.title = MakeFS(pop, 16, C_GOLD, "LEFT")
    pop.title:SetPoint("TOPLEFT", pop, "TOPLEFT", 12, -12)
    pop.sub = MakeFS(pop, 14, C_GREY, "LEFT")
    pop.sub:SetPoint("TOPLEFT", pop, "TOPLEFT", 12, -36)
    pop.pageTx = MakeFS(pop, 14, C_TEXT, "RIGHT")
    local close = NewButton(pop, L["关闭"], 60, 24, 14)
    close:SetPoint("TOPRIGHT", pop, "TOPRIGHT", -12, -8)
    close:SetScript("OnClick", function() pop:Hide() end)
    pop.cards = {}
    pop.nCard = 0
    pop.next = NewButton(pop, L["下一页"], 70, 24, 14)
    pop.next:SetPoint("BOTTOMRIGHT", pop, "BOTTOMRIGHT", -12, 12)
    pop.next:SetScript("OnClick", function() PV.PopPage(PV.popPage + 1) end)
    pop.prev = NewButton(pop, L["上一页"], 70, 24, 14)
    pop.prev:SetPoint("BOTTOMRIGHT", pop, "BOTTOMRIGHT", -12 - 70 - 8, 12)
    pop.prev:SetScript("OnClick", function() PV.PopPage(PV.popPage - 1) end)
    pop.pageTx:SetPoint("RIGHT", pop.prev, "LEFT", -8, 0)
    pop:EnableMouseWheel(true)
    pop:SetScript("OnMouseWheel", function(_, d)
        PV.PopPage(PV.popPage + (d > 0 and -1 or 1))
    end)

    page:HookScript("OnHide", function()
        if pop:IsShown() then pop:Hide() end
    end)

    ns.RegisterSpecialFrame("DungeonsForeverPvPRankPop")

    pop:Hide()
    PV.rankPop = pop

    local spop = CreateFrame("Frame", "DungeonsForeverPvPSealPop", page, "BackdropTemplate")
    spop:SetSize(PV.W - 40, 190)
    spop:SetPoint("CENTER", page, "CENTER", 0, 0)
    spop:SetFrameStrata("DIALOG")
    spop:SetFrameLevel(page:GetFrameLevel() + 30)
    spop:EnableMouse(true)
    local spopFill
    if ns.hui and ns.huiTheme == "hui" and ns.hui.SkinPopup and ns.hui.layer then
        spopFill = ns.hui.SkinPopup(spop, 8, "both", ns.hui.layer.L1)
        if ns.hui.SkinShadow then ns.hui.SkinShadow(spop, nil, nil, 8) end
    elseif ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        ns.hui.BuildRoundedBG(spop, 8, ns.hui.layer.L1, "both", true, 1)
    else
        local sb = spop:CreateTexture(nil, "BACKGROUND")
        sb:SetAllPoints(spop)
        sb:SetColorTexture(_G.DF_NS.VisualComp.RGB(0x0A / 255, 0x0C / 255, 0x10 / 255, 0.97))
    end
    if ns.ForeverSkin and ns.ForeverSkin.Register then
        if spopFill then spop.__dfWindowFill = spopFill end
        ns.ForeverSkin.Register(spop, "hudWindow")
    end
    spop.title = MakeFS(spop, 16, C_GOLD, "LEFT")
    spop.title:SetPoint("TOPLEFT", spop, "TOPLEFT", 12, -12)
    spop.sub = MakeFS(spop, 14, C_GREY, "LEFT")
    spop.sub:SetPoint("TOPLEFT", spop, "TOPLEFT", 12, -36)
    local sclose = NewButton(spop, L["关闭"], 60, 24, 14)
    sclose:SetPoint("TOPRIGHT", spop, "TOPRIGHT", -12, -8)
    sclose:SetScript("OnClick", function() spop:Hide() end)
    spop.classBtns = {}
    local scx = 12
    for di = 3, #ELITE_CLASS_DEFS do
        local def = ELITE_CLASS_DEFS[di]
        local bt = NewButton(spop, def.text, def.w, 24, 13)
        bt:SetPoint("TOPLEFT", spop, "TOPLEFT", scx, -58)
        bt.__cls = def.key
        local sic = bt:CreateTexture(nil, "OVERLAY")
        sic:SetTexture(CLASS_ICON_DIR .. CLASS_ICON_FILE[def.key])
        sic:SetSize(16, 16)
        sic:SetPoint("LEFT", bt, "LEFT", 6, 0)
        if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(sic) end
        local sbf = bt:GetFontString()
        if sbf then
            sbf:ClearAllPoints()
            sbf:SetPoint("TOPLEFT", bt, "TOPLEFT", 26, 0)
            sbf:SetPoint("BOTTOMRIGHT", bt, "BOTTOMRIGHT", -2, 0)
            sbf:SetJustifyH("CENTER")
        end
        bt:SetScript("OnClick", function(self)
            PV.sealClass = self.__cls
            PV.RenderSealPop()
        end)
        spop.classBtns[#spop.classBtns + 1] = bt
        scx = scx + def.w + 6
    end
    spop.cards = {}
    for i = 1, 6 do
        local c = PV.NewCard(spop)
        c:Hide()
        spop.cards[i] = c
    end
    spop.nCard = 6
    spop:Hide()
    PV.sealPop = spop
    page:HookScript("OnHide", function()
        if spop:IsShown() then spop:Hide() end
    end)
    ns.RegisterSpecialFrame("DungeonsForeverPvPSealPop")

    local eliteCard = NewRoundCard(PV.W, PV.VIEW_H)
    eliteCard:SetPoint("TOPLEFT", child, "TOPLEFT", 0, 0)
    local eliteBar2 = CreateFrame("Frame", nil, eliteCard)
    eliteBar2:SetPoint("TOPLEFT", eliteCard, "TOPLEFT", PV.ELITE_PAD, -PV.ELITE_PAD)
    eliteBar2:SetPoint("TOPRIGHT", eliteCard, "TOPRIGHT", -PV.ELITE_PAD - PV.ELITE_BAR_W - 2, -PV.ELITE_PAD)
    eliteBar2:SetHeight(PV.ELITE_TOOL_H - PV.ELITE_PAD)
    PV.eliteClassBar = eliteBar2
    PV.eliteClassBtns = {}
    PV.eliteClassBtnN = 0
    local _ex = PV.ELITE_PAD
    for _i, _def in ipairs(ELITE_CLASS_DEFS) do
        local bt = NewButton(eliteBar2, _def.text, _def.w, 22, 13)
        bt:SetPoint("LEFT", eliteBar2, "LEFT", _ex - PV.ELITE_PAD, 0)
        bt.__eliteKey = _def.key
        if _def.icon then
            local ic = bt:CreateTexture(nil, "OVERLAY")
            ic:SetTexture(CLASS_ICON_DIR .. CLASS_ICON_FILE[_def.key])
            ic:SetSize(PV.ELITE_CLASS_ICON, PV.ELITE_CLASS_ICON)
            ic:SetPoint("LEFT", bt, "LEFT", 7, 0)
            if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(ic) end
            bt.__eliteIcon = ic
            local bfs = bt:GetFontString()
            if bfs then
                bfs:ClearAllPoints()
                bfs:SetPoint("TOPLEFT", bt, "TOPLEFT", 7 + PV.ELITE_CLASS_ICON + 3, 0)
                bfs:SetPoint("BOTTOMRIGHT", bt, "BOTTOMRIGHT", -2, 0)
                bfs:SetJustifyH("CENTER")
            end
        end
        bt:SetScript("OnClick", function(self)
            local k = self.__eliteKey
            PV.selEliteClass = (PV.selEliteClass == k) and "" or k
            PV.Render()
        end)
        PV.eliteClassBtns[_i] = bt
        PV.eliteClassBtnN = _i
        _ex = _ex + _def.w + 8
    end
    local eliteScroll = CreateFrame("ScrollFrame", nil, eliteCard)
    eliteScroll:SetPoint("TOPLEFT", eliteCard, "TOPLEFT", PV.ELITE_PAD, -(PV.ELITE_PAD + PV.ELITE_TOOL_H))
    eliteScroll:SetPoint("BOTTOMRIGHT", eliteCard, "BOTTOMRIGHT", -PV.ELITE_PAD, PV.ELITE_PAD)
    eliteScroll:EnableMouseWheel(true)
    local eliteChild = CreateFrame("Frame", nil, eliteScroll)
    eliteChild:SetSize(PV.W - 2 * PV.ELITE_PAD - PV.ELITE_BAR_W - 2, 10)
    eliteScroll:SetScrollChild(eliteChild)
    local ebar, ebarUpdate = MakeScrollBar(eliteScroll, eliteChild, eliteCard)
    ebar:SetPoint("TOPRIGHT", eliteScroll, "TOPRIGHT", PV.ELITE_BAR_W, -2)
    ebar:SetPoint("BOTTOMRIGHT", eliteScroll, "BOTTOMRIGHT", PV.ELITE_BAR_W, 2)
    eliteScroll:SetScript("OnVerticalScroll", function() ebarUpdate() end)
    eliteScroll:SetScript("OnMouseWheel", function(_, delta)
        local maxScroll = (eliteChild:GetHeight() or 0) - (eliteScroll:GetHeight() or 0)
        if maxScroll > 0 and Host.DG and Host.DG.WheelScroll then
            Host.DG.WheelScroll(eliteScroll, eliteChild, delta)
        end
    end)
    eliteCard:Hide()
    PV.eliteCard, PV.eliteScroll, PV.eliteChild = eliteCard, eliteScroll, eliteChild
    PV.eliteBar, PV.eliteBarUpdate = ebar, ebarUpdate

    PV.built = true
    PV.building = false
    end))
end

local function PY()
    if coroutine.running and coroutine.running() then coroutine.yield() end
end

function PV.RequestRender()
    if not PV.built then return end
    if not (ns.PvPPaint and ns.PvPIdle) then
        PV.Render()
        return
    end
    if ns.PvPPaint.Active("PvP") then
        PV.__pend = true
        return
    end
    ns.PvPPaint.Run("PvP", function() PV.Render() end, function()
        if PV.__pend then
            PV.__pend = false
            PV.RequestRender()
        end
    end)
end

PV.popRank = nil
PV.popPage = 1
PV.POP_COLS = 4
PV.POP_ROWS = 5
PV.POP_PER = PV.POP_COLS * PV.POP_ROWS

function PV.PopItems()
    if not PV.popRank or not RD.ranks[PV.popRank] then return {} end
    local rec = RD.ranks[PV.popRank]
    local own = (PV.faction == "H") and rec.h or rec.a
    local all = {}
    for _, id in ipairs(own) do all[#all + 1] = id end
    for _, id in ipairs(rec.s) do all[#all + 1] = id end
    local seen, uniq = {}, {}
    for i = 1, #all do
        local id = all[i]
        if not seen[id] then seen[id] = true; uniq[#uniq + 1] = id end
    end
    return uniq
end

function PV.PopPage(page)
    local pop = PV.rankPop
    if not pop then return end
    local items = PV.PopItems()
    local pages = math.max(1, math.ceil(#items / PV.POP_PER))
    PV.popPage = math.min(pages, math.max(1, page))
    pop.pageTx:SetText(format(L["%d / %d 页"], PV.popPage, pages))
    pop.prev:SetEnabled(PV.popPage > 1)
    pop.next:SetEnabled(PV.popPage < pages)
    local start = (PV.popPage - 1) * PV.POP_PER + 1
    local cw = floor((pop:GetWidth() - 24 - (PV.POP_COLS - 1) * PV.CARD_GAP) / PV.POP_COLS)
    for i = 1, PV.POP_PER do
        local card = pop.cards[i]
        if not card then
            card = PV.NewCard(pop)
            pop.cards[i] = card
            if i > pop.nCard then pop.nCard = i end
        end
        local id = items[start + i - 1]
        if id then
            card:SetWidth(cw)
            card.name:SetWidth(cw - PV.CARD_TX - 7)
            card.name.__pw = cw - PV.CARD_TX - 7
            card.__cost = PV.RankCostSpec(id)
            card.__extra = PV.RankTipLines(PV.popRank, id)
            PV.PaintCard(card, id)
            local col = (i - 1) % PV.POP_COLS
            local rowi = floor((i - 1) / PV.POP_COLS)
            card:SetPoint("TOPLEFT", pop, "TOPLEFT", 12 + col * (cw + PV.CARD_GAP), -(58 + rowi * (PV.CARD_H + 8)))
            card:Show()
            if Host.DG and Host.DG.RequestItem then Host.DG.RequestItem(id) end
        else
            card:Hide()
        end
    end
end

function PV.OpenRankPop(rank)
    local pop = PV.rankPop
    if not pop or not rank then return end
    PV.popRank = rank
    local items = PV.PopItems()
    local nm = RANK_NAMES[rank]
    pop.title:SetText(format(L["R%d · %s · 全部奖励"], rank, PV.faction == "H" and nm.h or nm.a))
    pop.sub:SetText(format(L["该等级可兑换的全部奖励 · 共 %d 件"], #items))
    PV.PopPage(1)
    pop:Show()
end

function PV.SealPieces(rank, cls, side)
    local out = {}
    if type(rank) ~= "number" or not cls then return out end
    local marks = {}
    for _, m in ipairs(RD.marks or {}) do
        if m.rank == rank then marks[#marks + 1] = m end
    end
    if #marks == 0 then return out end
    local seen = {}
    for i = 1, #SD.sets do
        local rec = SD.sets[i]
        if rec.class == cls then
            for _, m in ipairs(marks) do
                local id
                if m.slot == "wrist" or m.slot == "waist" then
                    local ex = rec.extra and rec.extra[side]
                    id = ex and ex[m.slot]
                else
                    local k = SET_SLOT_INDEX[m.slot]
                    local ep = k and rec.epic[side]
                    id = ep and ep[k]
                end
                if id and not seen[id] then
                    seen[id] = true
                    local cost = RD.costs and RD.costs[m.id]
                    out[#out + 1] = { id = id, rank = m.rank, seal = m.id,
                        honor = cost and cost.honor, spec = rec.spec }
                end
            end
        end
    end
    return out
end

function PV.RenderSealPop()
    local pop = PV.sealPop
    if not pop or not PV.sealRank then return end
    local rank = PV.sealRank
    local side = PV.faction
    local cls = PV.sealClass or "WARRIOR"
    local nm = RANK_NAMES[rank]
    if not nm then return end
    local pieces = PV.SealPieces(rank, cls, side)
    pop.title:SetText(format(L["R%d · %s · 印记兑换"], rank, side == "H" and nm.h or nm.a))
    pop.sub:SetText(L["选择职业查看该军衔印记可兑换的套装部件"])
    for i = 1, #pop.classBtns do
        local bt = pop.classBtns[i]
        bt:Show()
        SetButtonSelected(bt, bt.__cls == cls)
    end
    local cols = 3
    local cardW = floor((PV.W - 40 - 24 - (cols - 1) * PV.CARD_GAP) / cols)
    local top = 96
    local markN, maxSets = 0, 0
    local perClass = {}
    for _, m in ipairs(RD.marks or {}) do
        if m.rank == rank then markN = markN + 1 end
    end
    for i = 1, #SD.sets do
        local c = SD.sets[i].class
        perClass[c] = (perClass[c] or 0) + 1
        if perClass[c] > maxSets then maxSets = perClass[c] end
    end
    local rows = math.max(1, ceil(markN * maxSets / cols))
    pop:SetHeight(top + rows * (PV.CARD_H + 8) + 14)
    for i = 1, pop.nCard do
        local card = pop.cards[i]
        if i <= #pieces then
            local p = pieces[i]
            card:SetWidth(cardW)
            card.name:SetWidth(cardW - PV.CARD_TX - 7)
            card.name.__pw = cardW - PV.CARD_TX - 7
            card.__cost = { kind = "seal", rank = p.rank, mark = p.seal, honor = p.honor }
            card.__extra = nil
            PV.PaintCard(card, p.id)
            local col = (i - 1) % cols
            local rowi = floor((i - 1) / cols)
            card:ClearAllPoints()
            card:SetPoint("TOPLEFT", pop, "TOPLEFT",
                12 + col * (cardW + PV.CARD_GAP), -(top + rowi * (PV.CARD_H + 8)))
            card:Show()
        else
            card:Hide()
        end
    end
end

function PV.OpenSealPop(rank)
    local pop = PV.sealPop
    if not pop or not rank then return end
    local _, cls = UnitClass("player")
    PV.sealRank = rank
    PV.sealClass = cls or "WARRIOR"
    PV.RenderSealPop()
    pop:Show()
end

function PV.SetTab(key)
    if not PV.built then return end
    local ok
    for _, def in ipairs(TAB_DEFS) do
        if def.key == key then ok = true end
    end
    if not ok then key = "ranks" end
    if PV.rankPop and PV.rankPop:IsShown() then PV.rankPop:Hide() end
    if PV.sealPop and PV.sealPop:IsShown() then PV.sealPop:Hide() end
    PV.cur = key
    for _, def in ipairs(TAB_DEFS) do
        local bt = PV.tabs[def.key]
        if bt then SetButtonSelected(bt, def.key == key) end
    end
    PV.RequestRender()
end

function PV.Open()
    if PV.built then PV.RequestRender() end
end

function PV.Refresh()
    if PV.built then PV.RequestRender() end
end

local function HideAll()
    for i = 1, PV.nChip do
        PV.chips[i]:Hide()
        if ns.hui and ns.hui.SetIconRing then ns.hui.SetIconRing(PV.chips[i].iconTex, nil) end
    end
    for i = 1, PV.nCard do PV.cards[i]:Hide() end
    for i = 1, 14 do
        PV.rankRows[i]:Hide()
    end
    for i = 1, 10 do PV.capRows[i]:Hide() end
    for i = 1, 10 do PV.wkRows[i]:Hide() end
    PV.rankCard:Hide()
    PV.capCard:Hide()
    PV.weekBig:Hide()
    PV.weekCard1:Hide()
    PV.weekCard2:Hide()
    PV.repCard:Hide()
    PV.setsLeftCard:Hide()
    PV.setsRightCard:Hide()
    for i = 1, #SD.sets do PV.setRows[i]:Hide() end
    for i = 1, 8 do PV.markChips[i]:Hide() end
    for i = 1, 7 do PV.markArrows[i]:Hide() end
    for i = 1, #REP_DEFS do PV.repBtns[i]:Hide() end
    for i = 1, #BATTLE_BGS do PV.battleBtns[i]:Hide() end
    for i = 1, (PV.nLvlBtn or 0) do if PV.lvlBtns[i] then PV.lvlBtns[i]:Hide() end end
    for i = 1, (PV.nLvlLbl or 0) do if PV.lvlLabels[i] then PV.lvlLabels[i]:Hide() end end
    PV.__lvlCursor = 1
    for i = 1, #TASK_TEXTS do PV.taskRows[i]:Hide() end
    for i = 1, #LEGACY_TEXTS do PV.legacyRows[i]:Hide() end
    for k in pairs(PV.labels) do PV.labels[k]:Hide() end
    if PV.eliteLabels then for i = 1, #PV.eliteLabels do if PV.eliteLabels[i] then PV.eliteLabels[i]:Hide() end end end
    for i = 1, (PV.nEliteCard or 0) do if PV.eliteCards and PV.eliteCards[i] then PV.eliteCards[i]:Hide() end end
    if PV.eliteCard then PV.eliteCard:Hide() end
    if PV.eliteBar then PV.eliteBar:Hide() end
    if PV.eliteClassBar then PV.eliteClassBar:Hide() end
    PV.setDetailIcon:Hide()
    PV.facBtn1:Hide()
    PV.facBtn2:Hide()
    for i = 1, 5 do PV.spRows[i]:Hide() end
    PV.badge:Hide()
    PV.rankBadge:Hide()
    for _, fs in pairs(PV.rankHead or {}) do fs:Hide() end
    for _, fs in pairs(PV.capHead or {}) do fs:Hide() end
    PV.mileBG:Hide()
    PV.mileRed:Hide()
    PV.mileMark:Hide()
    for i = 1, 4 do
        PV.mileTicks[i]:Hide()
        PV.mileLabels[i]:Hide()
    end
    for i = 1, 13 do PV.goalBtns[i]:Hide() end
    for i = 1, 14 do PV.simBtns[i]:Hide() end
end

function PV.Render()
    if not PV.built then return end
    HideAll()
    if PV.cur == "week" then
        PV.RenderWeek()
    elseif PV.cur == "rep" then
        PV.RenderRep()
    elseif PV.cur == "sets" then
        PV.RenderSets()
    elseif PV.cur == "elite" then
        PV.RenderElite()
    else
        PV.RenderRanks()
    end
    PV.PaintFac()
end

function PV.RenderRanks()
    local LW, RH = 500, 28
    local function T(k) return L[k] or k end
    PV.rankCard:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 0, 0)
    PV.capCard:SetPoint("TOPLEFT", PV.child, "TOPLEFT", LW + 12, 0)
    PV.rankCard:Show()
    PV.capCard:Show()
    PY()
    local head = PV.labels.ranksHead
    head:SetPoint("TOPLEFT", PV.rankCard, "TOPLEFT", 12, -8)
    head:SetParent(PV.rankUI)
    head:SetText(T("军衔阶梯"))
    head:Show()
    if SetTip then
        SetTip(head, L["达到军衔后，在暴风城的勇士大厅 / 奥格瑞玛的传说大厅购买奖励；点数按赛季累计，升级不消耗"])
    end
    PV.facBtn1:ClearAllPoints()
    PV.facBtn1:SetPoint("TOPRIGHT", PV.headCard, "TOPRIGHT", -PV.HEAD_PAD, -PV.TAB_Y)
    PV.facBtn2:ClearAllPoints()
    PV.facBtn2:SetPoint("TOPRIGHT", PV.facBtn1, "TOPLEFT", -8, 0)
    PV.facBtn1:Show()
    PV.facBtn2:Show()
    local lv, lp = LiveState()
    if lv and lv >= 1 then
        PV.rankBadge:SetTexture(format("Interface\\PvPRankBadges\\PvPRank%02d", lv))
        PV.rankBadge:SetPoint("TOPRIGHT", PV.rankCard, "TOPRIGHT", -12, -4)
        PV.rankBadge:Show()
        if SetTip then
            SetTip(PV.rankBadge, format(L["当前军衔：R%d · %.0f%%"], lv, (lp or 0) * 100))
        end
    end
    local rh = PV.rankHead
    rh.lvl:SetText(L["军衔"])
    rh.lvl:SetPoint("TOPLEFT", PV.rankCard, "TOPLEFT", 12, -(RH + 5))
    rh.pts:SetPoint("TOPRIGHT", PV.rankCard, "TOPLEFT", 222, -(RH + 5))
    rh.cum:SetPoint("TOPRIGHT", PV.rankCard, "TOPLEFT", 292, -(RH + 5))
    rh.rew:SetPoint("TOPLEFT", PV.rankCard, "TOPLEFT", 304, -(RH + 5))
    for _, fs in pairs(rh) do fs:Show() end
    rh.week:Hide()
    local y0 = RH + 26
    local cursor = 1
    for i = 1, 14 do
        local rec = RD.ranks[i]
        local row = PV.rankRows[i]
        local nm = RANK_NAMES[i]
        row.badge:SetTexture(format("Interface\\PvPRankBadges\\PvPRank%02d", i))
        row.name:SetText(PV.faction == "H" and nm.h or nm.a)
        if i == 14 then
            row.name:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.5, 0, 1))
        else
            row.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GOLD)))
        end
        row.pts:SetText(format("%d", rec.pts))
        row.cum:SetText(format("%d", rec.cum))
        row:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 12, -(y0 + (i - 1) * 34))
        row:Show()
        if i % 2 == 0 then PY() end
        local all = {}
        local own = (PV.faction == "H") and rec.h or rec.a
        for _, id in ipairs(own) do all[#all + 1] = id end
        for _, id in ipairs(rec.s) do all[#all + 1] = id end
        local shown = (#all <= 4) and #all or 3
        for k = 1, shown do
            local chip = PV.TakeChip(cursor)
            cursor = cursor + 1
            chip.__id = all[k]
            chip.__extra = PV.RankTipLines(i, all[k])
            chip.iconTex:SetTexture(ItemIcon(all[k]))
            if ns.hui and ns.hui.SetIconRing then
                local rq = (Host.DG and Host.DG.QualOf) and Host.DG.QualOf(all[k]) or nil
                ns.hui.SetIconRing(chip.iconTex, rq and { ns.hui.QColor(rq) } or nil)
            end
            chip:SetPoint("TOPLEFT", PV.child, "TOPLEFT",
                304 + (k - 1) * (PV.CHIP + 4), -(y0 + (i - 1) * 34 + 4))
            chip:Show()
            if Host.DG and Host.DG.RequestItem then Host.DG.RequestItem(all[k]) end
            chip:SetParent(row)
        end
        row.more.__rank = i
        row.more.__total = #all
        row.more.__seal = (i == 8 or i == 9 or i == 10 or i == 12 or i == 13)
        if row.more.__seal then
            row.more:SetText(L["详情"])
            row.more:Show()
        elseif #all > 4 then
            row.more:SetText(format(L["详情(%d)"], #all - 3))
            row.more:Show()
        else
            row.more:Hide()
        end
        if i % 4 == 0 then PY() end
    end
    local capHead = PV.labels.weekCaps
    capHead:SetPoint("TOPLEFT", PV.capCard, "TOPLEFT", 12, -8)
    capHead:SetParent(PV.capUI)
    capHead:SetText(T("每周上限"))
    capHead:Show()
    PV.capNote:SetPoint("TOPLEFT", PV.capCard, "TOPLEFT", 12, -(RH + 2))
    PV.capNote:SetText(T("荣誉逐周累计，第 10 周封顶大元帅；增量为本周需打满的荣誉"))
    PV.capNote:Show()
    local ch = PV.capHead
    ch.week:SetPoint("TOPLEFT", PV.capCard, "TOPLEFT", 12, -(RH + 24))
    ch.rank:SetPoint("TOPLEFT", PV.capCard, "TOPLEFT", 74, -(RH + 24))
    ch.cum:SetPoint("TOPRIGHT", PV.capCard, "TOPLEFT", 304, -(RH + 24))
    ch.inc:SetPoint("TOPRIGHT", PV.capCard, "TOPLEFT", 380, -(RH + 24))
    for _, fs in pairs(ch) do fs:Show() end
    PY()
    for i = 1, 10 do
        local rec = RD.caps[i]
        local row = PV.wkRows[i]
        local nm = RANK_NAMES[rec.rank]
        row.week:SetText(format(L["第 %d 周"], i))
        row.badge:SetTexture(format("Interface\\PvPRankBadges\\PvPRank%02d", rec.rank))
        row.rank:SetText(format("R%d %s", rec.rank, PV.faction == "H" and nm.h or nm.a))
        row.cum:SetText(format("%d", rec.cum))
        row.inc:SetText(format("+%d", rec.inc))
        row:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 512 + 12, -(RH + 46 + (i - 1) * 44))
        row:Show()
        if i % 2 == 0 then PY() end
    end
    PV.child:SetHeight(532)
end

local function PaintSetRow(row)
    local bp = row.__huiCard
    if type(bp) ~= "table" or type(bp.fill) ~= "table" then return end
    if not (ns.hui and ns.hui.GlassPaint and ns.hui.layer and ns.hui.ACCENT) then return end
    if row.__tintOn == row.__sel then return end
    row.__tintOn = row.__sel
    local L2 = ns.hui.layer.L2
    local ACC = ns.hui.ACCENT
    local col = L2
    if row.__sel then
        col = {
            L2[1] + (ACC[1] - L2[1]) * 0.28,
            L2[2] + (ACC[2] - L2[2]) * 0.28,
            L2[3] + (ACC[3] - L2[3]) * 0.28,
            1,
        }
    end
    for i = 1, #bp.fill do
        local t = bp.fill[i]
        if t and t.__huiGlass then
            t.__huiGlass.c = col
            ns.hui.GlassPaint(t)
        end
    end
end

local function RepaintSetRows()
    for i = 1, #(PV.setRows or {}) do
        local row = PV.setRows[i]
        if row then
            row.__tintOn = nil
            PaintSetRow(row)
        end
    end
end
if ns.hui and ns.hui.OnThemeChange then ns.hui.OnThemeChange(RepaintSetRows) end

function PV.RenderSets()
    local rx = PV.SETS_LIST_W + 12
    local rw = PV.W - rx
    local detX = PV.SETS_DET_X
    PV.setsLeftCard:ClearAllPoints()
    PV.setsLeftCard:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 0, 0)
    PV.setsLeftCard:Show()
    PV.setsRightCard:ClearAllPoints()
    PV.setsRightCard:SetPoint("TOPLEFT", PV.child, "TOPLEFT", rx, 0)
    PV.setsRightCard:Show()

    local y = 12
    for i = 1, #SD.sets do
        local rec = SD.sets[i]
        local row = PV.setRows[i]
        local file = CLASS_ICON_FILE[rec.class]
        if file then
            row.iconTex:SetTexture(CLASS_ICON_DIR .. file)
        else
            row.iconTex:SetTexture(Host.FALLBACK_ICON)
        end
        row.name:SetText(format("%s · %s",
            (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[rec.class]) or rec.class,
            SPEC_LABEL[rec.spec] or rec.spec))
        row.count:SetText(format("%d", #(rec.blue.A) + #(rec.epic.A)))
        row:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 12,
            -(y + (i - 1) * (PV.ROW_H + PV.ROW_GAP)))
        row.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack((PV.selSet == i) and C_WHITE or C_TEXT)))
        row.__sel = (PV.selSet == i)
        if ns.ForeverSkin then ns.ForeverSkin.Select(row,row.__sel) end
        PaintSetRow(row)
        if ns.hui and ns.hui.PaintRowSelect then
            ns.hui.PaintRowSelect(row, row.__sel)
            if row.__huiRowSelTex then row.__huiRowSelTex:Hide() end
        end
        if row.__dfLook and row.__dfLook.role=="sideRow" and ns.ForeverSkin.IsActive() then
            ns.ForeverSkin.Suppress(row,row.__huiCard.fill,row.__huiCard.border,row.__hov)
        elseif ns.hui and ns.hui.HuiCardState then
            ns.hui.HuiCardState(row, "norm")
        end
        row:Show()
        if i % 4 == 0 then PY() end
    end
    local n = #SD.sets
    local listBottom = y + n * PV.ROW_H + (n - 1) * PV.ROW_GAP + 12
    PV.setsLeftCard:SetHeight(math.max(listBottom, PV.VIEW_H))

    local mx = detX
    for i = 1, 8 do
        local m = RD.marks[i]
        local chip = PV.markChips[i]
        chip.__id = m.id
        chip.__extra = PV.RankTipLines(m.rank, m.id)
        chip.iconTex:SetTexture(ItemIcon(m.id))
        if ns.hui and ns.hui.SetIconRing then
            local mq = (Host.DG and Host.DG.QualOf) and Host.DG.QualOf(m.id) or nil
            ns.hui.SetIconRing(chip.iconTex, mq and { ns.hui.QColor(mq) } or nil)
        end
        chip.rank:SetText(format("R%d", m.rank))
        chip:SetPoint("TOPLEFT", PV.child, "TOPLEFT", mx, -PV.MARK_TOP)
        chip:Show()
        if i < 8 then
            local ar = PV.markArrows[i]
            ar:SetPoint("TOPLEFT", PV.child, "TOPLEFT",
                mx + PV.MARK_ARROW_DX, -PV.MARK_TOP + PV.MARK_ARROW_DY)
            ar:Show()
        end
        mx = mx + PV.MARK_IN_W + PV.MARK_STEP_GAP
    end
    PV.facBtn2:ClearAllPoints()
    PV.facBtn2:SetPoint("TOPRIGHT", PV.facBtn1, "TOPLEFT", -8, 0)
    PV.facBtn2:Show()
    PV.facBtn1:ClearAllPoints()
    PV.facBtn1:SetPoint("TOPRIGHT", PV.headCard, "TOPRIGHT", -PV.HEAD_PAD, -PV.TAB_Y)
    PV.facBtn1:Show()

    local selRec = SD.sets[PV.selSet] or SD.sets[1]
    local selRowY = PV.MARK_TOP + PV.MARK_IN_H + PV.CARD_GAP

    local dIcon = PV.setDetailIcon
    local file = CLASS_ICON_FILE[selRec.class]
    dIcon:SetTexture(file and (CLASS_ICON_DIR .. file) or Host.FALLBACK_ICON)
    dIcon:SetPoint("TOPLEFT", PV.child, "TOPLEFT", detX, -(selRowY + 4))
    dIcon:Show()
    local dName = PV.labels.setDetailName
    dName:SetPoint("TOPLEFT", PV.child, "TOPLEFT", detX + 32, -(selRowY + 2))
    dName:SetText((LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[selRec.class]) or selRec.class)
    dName:Show()
    local dSpec = PV.labels.setDetailSpec
    dSpec:SetPoint("TOPLEFT", PV.child, "TOPLEFT", detX + 32 + TextW(dName) + 12, -(selRowY + 5))
    dSpec:SetText(SPEC_LABEL[selRec.spec] or selRec.spec)
    dSpec:Show()

    local cy = selRowY + 34
    local innerW = rw - 24
    local cardW = floor((innerW - 16 - PV.CARD_GAP) / PV.CARD_COLS)
    local groups = {
        { key = "setsBlue", offset = 0, tier = "blue",
          label = L["蓝色 · 装等60 · 55 级荣誉直购，不需要军衔"], ids = selRec.blue[PV.faction] },
        { key = "setsEpic", offset = 6, tier = "epic",
          label = L["史诗 · 装等65 · 60 级 + 蓝装 + 对应部位无畏印记"], ids = selRec.epic[PV.faction] },
    }
    local blueIds = selRec.blue[PV.faction] or {}
    for _, g in ipairs(groups) do
        local lb = PV.labels[g.key]
        lb:SetPoint("TOPLEFT", PV.child, "TOPLEFT", detX, -cy)
        lb:SetText(g.label)
        lb:Show()
        cy = cy + 24
        for k = 1, 6 do
            local card = PV.TakeCard(g.offset + k)
            card:SetWidth(cardW)
            card.name:SetWidth(cardW - PV.CARD_TX - 7)
            card.name.__pw = cardW - PV.CARD_TX - 7
            card.__cost = PV.SetCardCost(g.tier, k, blueIds[k])
            PV.PaintCard(card, g.ids[k])
            local col = (k - 1) % PV.CARD_COLS
            local rowi = floor((k - 1) / PV.CARD_COLS)
            card:SetPoint("TOPLEFT", PV.child, "TOPLEFT",
                detX + 8 + col * (cardW + PV.CARD_GAP), -(cy + rowi * (PV.CARD_H + 8)))
            card:Show()
        end
        cy = cy + 3 * (PV.CARD_H + 8) + 8
    end

    local note = PV.labels.setsNote
    note:SetPoint("TOPLEFT", PV.child, "TOPLEFT", detX, -(cy + 4))
    note:SetWidth(innerW - 8)
    note:SetText(L["印记门槛：手腕 / 腰部 R8 · 脚 R9 · 手 R10 · 腿 / 肩 R12 · 胸 / 头 R13；每套另有非套装的护腕与腰带"])
    note:Show()
    local noteH = FSHeight(note, 14)
    local rightBottom = cy + 4 + noteH + 12
    PV.setsRightCard:SetHeight(math.max(rightBottom, PV.VIEW_H))
    PV.child:SetHeight(math.max(listBottom, rightBottom, PV.VIEW_H))
end

PV.eliteLabels = PV.eliteLabels or {}

function PV.RenderElite()
    local ec, esc, ech = PV.eliteCard, PV.eliteScroll, PV.eliteChild
    if not ec then return end
    ec:Show()
    PV.child:SetHeight(PV.VIEW_H)

    if PV.eliteClassBar and PV.eliteClassBtns then
        PV.eliteClassBar:Show()
        local sel = PV.selEliteClass or ""
        for i = 1, PV.eliteClassBtnN do
            local bt = PV.eliteClassBtns[i]
            if bt then
                bt:Show()
                SetButtonSelected(bt, (bt.__eliteKey or "") == sel)
            end
        end
    end

    PV.facBtn1:ClearAllPoints()
    PV.facBtn1:SetPoint("TOPRIGHT", PV.headCard, "TOPRIGHT", -PV.HEAD_PAD, -PV.TAB_Y)
    PV.facBtn1:Show()
    PV.facBtn2:ClearAllPoints()
    PV.facBtn2:SetPoint("TOPRIGHT", PV.facBtn1, "TOPLEFT", -8, 0)
    PV.facBtn2:Show()

    local selKey = PV.selEliteClass or ""
    local groups = EliteGroups()
    local innerW = ech:GetWidth() or (PV.W - 32)
    local cardW = floor((innerW - 16 - (PV.REP_COLS - 1) * PV.CARD_GAP) / PV.REP_COLS)
    local y = 8
    local cursor = 1
    local shownAny = false
    for gi = 1, #groups do
        local g = groups[gi]
        local ids = {}
        local remain = 0
        for k = 1, #g.ids do
            local id = g.ids[k]
            if PV.MatchElite(id, selKey) then
                remain = remain + 1
                ids[remain] = id
            end
        end
        if remain > 0 then
            shownAny = true
            local lb = PV.eliteLabels[gi]
            if not lb then
                lb = MakeFS(ech, 14, C_GOLD, "LEFT")
                PV.eliteLabels[gi] = lb
            end
            lb:SetPoint("TOPLEFT", ech, "TOPLEFT", 8, -y)
            lb:SetText(format(L["%s · %d 件"], g.title, remain))
            lb:Show()
            y = y + 26
            for k = 1, remain do
                local id = ids[k]
                local card = TakeEliteCard(cursor)
                cursor = cursor + 1
                card:SetWidth(cardW)
                card.name:SetWidth(cardW - PV.CARD_TX - 7)
                card.name.__pw = cardW - PV.CARD_TX - 7
                card.__cost = nil
                PV.PaintCard(card, id)
                local col = (k - 1) % PV.REP_COLS
                local rowi = floor((k - 1) / PV.REP_COLS)
                card:SetPoint("TOPLEFT", ech, "TOPLEFT", 8 + col * (cardW + PV.CARD_GAP), -(y + rowi * (PV.CARD_H + 8)))
                card:Show()
            end
            y = y + math.ceil(remain / PV.REP_COLS) * (PV.CARD_H + 8) + 14
            if gi % 3 == 0 then PY() end
        else
            local lb = PV.eliteLabels[gi]
            if lb then lb:Hide() end
        end
    end
    if not shownAny then
        local lb = PV.eliteLabels[1]
        if not lb then
            lb = MakeFS(ech, 14, C_GREY, "LEFT")
            PV.eliteLabels[1] = lb
        end
        lb:SetPoint("TOPLEFT", ech, "TOPLEFT", 8, -y)
        lb:SetText(L["没有符合当前过滤的散件"])
        lb:Show()
        y = y + 26
    end
    ech:SetHeight(math.max(y + 12, (esc:GetHeight() or PV.VIEW_H) + 2))
    PV.eliteBarUpdate()
end

function PV.RenderHonorBody(y)
    local taskHead = PV.labels.taskHead
    taskHead:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 16, -y)
    taskHead:SetText(L["荣誉之地 · 每赛季 10 个每周任务（给荣誉与等级点数，已知目标）"])
    taskHead:Show()
    y = y + 26
    for i = 1, #TASK_TEXTS do
        PV.taskRows[i]:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 12, -y)
        PV.taskRows[i]:Show()
        y = y + 24
    end
    y = y + 8
    local legHead = PV.labels.legHead
    legHead:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 16, -y)
    legHead:SetText(L["传承点数 · PvP 侧共 12 点"])
    legHead:Show()
    y = y + 26
    for i = 1, #LEGACY_TEXTS do
        PV.legacyRows[i]:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 12, -y)
        PV.legacyRows[i]:Show()
        y = y + 24
    end
    return y + 4
end

function PV.RenderRep()
    PV.repCard:ClearAllPoints()
    PV.repCard:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 0, 0)
    PV.repCard:Show()
    local y = 12
    PV.facBtn1:ClearAllPoints()
    PV.facBtn1:SetPoint("TOPRIGHT", PV.headCard, "TOPRIGHT", -PV.HEAD_PAD, -PV.TAB_Y)
    PV.facBtn2:ClearAllPoints()
    PV.facBtn2:SetPoint("TOPRIGHT", PV.facBtn1, "TOPLEFT", -8, 0)
    PV.facBtn1:Show()
    PV.facBtn2:Show()
    local row = {
        { btn = PV.repBtns[1], key = "spear" },
    }
    for i, bg in ipairs(BATTLE_BGS) do
        row[#row + 1] = { btn = PV.battleBtns[i], key = bg.key }
    end
    row[#row + 1] = { btn = PV.repBtns[2], key = "honor" }
    for i, d in ipairs(row) do
        d.btn:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 12 + (i - 1) * 128, -y)
        SetButtonSelected(d.btn, PV.selRep == d.key)
        d.btn:Show()
    end
    y = y + 30
    if PV.selRep == "honor" then
        y = PV.RenderHonorBody(y)
    elseif BATTLE_KEYS[PV.selRep] then
        y = PV.RenderBattleBody(y)
    else
        y = PV.RenderSpearBody(y)
    end
    PV.repCard:SetHeight(math.max(y + 12, PV.VIEW_H))
    PV.child:SetHeight(math.max(y + 12 + 8, PV.VIEW_H))
end

function PV.RenderBattleBody(y)
    local innerW = PV.W - 24
    local cardW = floor((innerW - 16 - PV.CARD_GAP) / PV.REP_COLS)

    local selKey = PV.selRep or "ab"
    local bg, bi
    for i, b in ipairs(BATTLE_BGS) do
        if b.key == selKey then bg, bi = b, i break end
    end
    bg = bg or BATTLE_BGS[1]
    local meta = BATTLE_META[bg.key]
    local bfByKey = {}
    for _, b in ipairs(RD.battlefields) do bfByKey[b.key] = b end
    local cursor = 1

    local head = PV.labels["bHead" .. bi]
    head:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 16, -y)
    head:SetText(bg.label)
    head:Show()
    y = y + 26
    local bf = bfByKey[bg.key]
    local rule = PV.labels["bRule" .. bi]
    rule:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 16, -y)
    rule:SetText(format(L["%d 对 %d · %d–%d 级"], bf.size, bf.size, bf.minLevel, bf.maxLevel))
    rule:Show()
    y = y + 24
    local desc = PV.labels["bDesc" .. bi]
    desc:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 16, -y)
    desc:SetText(meta[PV.faction] or "")
    desc:Show()
    y = y + FSHeight(desc, 14) + 8
    local items = SD.battle and SD.battle[bg.key]
    if items then
        for si, st in ipairs({ "friendly", "honored", "revered", "exalted" }) do
            local side = items[st]
            local allIds = side and (side[PV.faction] or side.A)
            if allIds and #allIds > 0 then
                local lb = PV.labels["bSec" .. si]
                lb:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 16, -y)
                lb:Show()
                local tiers = LvlTiers(allIds)
                local secKey = bg.key .. ":" .. st
                local selLvl = PV.SelTier(secKey, tiers)
                local ids = FilterByTier(allIds, selLvl)
                lb:SetText(format(L["%s · %d 件"], STANDING_LABEL[st], #ids))
                if #tiers >= 2 then PV.LvlBar(secKey, tiers, y) end
                y = y + 26
                for k, id in ipairs(ids) do
                    local card = PV.TakeCard(cursor)
                    cursor = cursor + 1
                    card:SetWidth(cardW)
                    card.name:SetWidth(cardW - PV.CARD_TX - 7)
                    card.name.__pw = cardW - PV.CARD_TX - 7
                    card.__cost = nil
                    PV.PaintCard(card, id, true)
                    local col = (k - 1) % PV.REP_COLS
                    local rowi = floor((k - 1) / PV.REP_COLS)
                    card:SetPoint("TOPLEFT", PV.child, "TOPLEFT",
                        20 + col * (cardW + PV.CARD_GAP), -(y + rowi * (PV.CARD_H + 8)))
                    card:Show()
                end
                y = y + ceil(#ids / PV.REP_COLS) * (PV.CARD_H + 8) + 10
            end
        end
    else
        local ach = PV.labels["bAch" .. bi]
        ach:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 16, -y)
        ach:SetText(meta.ach or "")
        ach:Show()
        y = y + 24
    end
    return y
end

function PV.RenderSpearBody(y)
    local head = PV.labels.spHead
    head:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 16, -y)
    head:SetText(L["暗矛群岛 · 新战场"])
    head:Show()
    y = y + 26
    local rule = PV.labels.spRule
    rule:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 16, -y)
    rule:SetText(format("%s · %s", L["15 对 15 · 30–60 级"], L["四个据点加中立旗帜，先到 2,000 分获胜"]))
    rule:Show()
    y = y + 24
    local note = PV.labels.spNote
    note:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 16, -y)
    note:SetText(L["排队：主城战场军官 / 贫瘠之地北方城堡（传送门直达商旅海岸）· 声望：塞拉摩远征军 / 暗矛突袭者 · 30–39 级 3 枚奖章换 30 点荣誉与声望，崇拜送战袍"])
    note:Show()
    y = y + FSHeight(note, 14) + 12
    local cardW = floor((PV.W - 24 - 16 - PV.CARD_GAP) / PV.REP_COLS)
    local cursor = 1
    for si, st in ipairs({ "friendly", "honored", "revered", "exalted" }) do
        local side = SD.spear and SD.spear[st]
        local allIds = side and (side[PV.faction] or side.A)
        if allIds and #allIds > 0 then
            local lb = PV.labels["bSec" .. si]
            lb:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 16, -y)
            lb:Show()
            local tiers = LvlTiers(allIds)
            local selKey = "spear:" .. st
            local selLvl = PV.SelTier(selKey, tiers)
            local ids = FilterByTier(allIds, selLvl)
            lb:SetText(format(L["%s · %d 件"], STANDING_LABEL[st], #ids))
            if #tiers >= 2 then PV.LvlBar(selKey, tiers, y) end
            y = y + 26
            for k, id in ipairs(ids) do
                local card = PV.TakeCard(cursor)
                cursor = cursor + 1
                card:SetWidth(cardW)
                card.name:SetWidth(cardW - PV.CARD_TX - 7)
                card.name.__pw = cardW - PV.CARD_TX - 7
                card.__cost = nil
                PV.PaintCard(card, id, true)
                local col = (k - 1) % PV.REP_COLS
                local rowi = floor((k - 1) / PV.REP_COLS)
                card:SetPoint("TOPLEFT", PV.child, "TOPLEFT",
                    20 + col * (cardW + PV.CARD_GAP), -(y + rowi * (PV.CARD_H + 8)))
                card:Show()
            end
            y = y + ceil(#ids / PV.REP_COLS) * (PV.CARD_H + 8) + 10
        end
    end
    return y
end

LiveState = function()
    local rank, prog, honor, hk = 0, 0, 0, 0
    if type(UnitPVPRank) == "function" and type(GetPVPRankInfo) == "function" then
        local pvpr = UnitPVPRank("player")
        if type(pvpr) == "number" and pvpr > 0 then
            local _, r = GetPVPRankInfo(pvpr)
            if type(r) == "number" then rank = r end
        end
    end
    if type(GetPVPRankProgress) == "function" then
        local p = GetPVPRankProgress()
        if type(p) == "number" then prog = p end
    end
    if type(GetPVPThisWeekStats) == "function" then
        local k, hon = GetPVPThisWeekStats()
        hk = k or 0
        honor = hon or 0
    end
    return rank, prog, honor, hk
end

function PV.RenderWeek()
    local IW = PV.WEEK_CARD_W - 24
    local liveRank, liveProg, honor, hk = LiveState()
    local rank = PV.simRank or liveRank
    local prog = PV.simRank and 0 or liveProg
    if rank == 0 then rank = 1 end

    PV.weekBig:ClearAllPoints()
    PV.weekBig:SetPoint("TOPLEFT", PV.child, "TOPLEFT", 0, 0)
    PV.weekBig:Show()
    PV.weekCard1:ClearAllPoints()
    PV.weekCard1:SetPoint("TOPLEFT", PV.child, "TOPLEFT", PV.WEEK_PAD, -PV.WEEK_PAD)
    PV.weekCard1:Show()
    local y = PV.WEEK_PAD + 12

    local head = PV.labels.sprHead
    head:SetPoint("TOPLEFT", PV.child, "TOPLEFT", PV.WEEK_PAD + 16, -y)
    head:SetText(format("%s · %s", L["本周荣誉"], L["每周结算模型"]))
    head:Show()
    y = y + 26

    PV.badge:SetPoint("TOPLEFT", PV.child, "TOPLEFT", PV.WEEK_PAD + 16, -(y + 4))
    if rank >= 1 then
        PV.badge:SetTexture(format("Interface\\PvPRankBadges\\PvPRank%02d", rank))
        PV.badge:Show()
    end
    local st = PV.labels.sprState
    st:SetPoint("TOPLEFT", PV.child, "TOPLEFT", PV.WEEK_PAD + 66, -y)
    local line1 = (rank >= 2)
        and format(L["军衔 %d · 进度 %.1f%%"], rank, prog * 100)
        or L["军衔 1 及以下无需荣誉：本周 15 次荣誉击杀即可晋级"]
    local line2 = format(L["本周荣誉 %s · 荣誉击杀 %d"], fmtN(honor), hk)
    if PV.simRank then
        line2 = line2 .. " · " .. format(L["模拟中：从 R%d 0%% 起跑（再点一次取消）"], PV.simRank)
    end
    if type(GetSecondsUntilWeeklyReset) == "function" then
        local s = GetSecondsUntilWeeklyReset() or 0
        if s > 0 then
            line2 = line2 .. " · " .. format(L["距每周重置 %d 天 %02d 小时"],
                floor(s / 86400), floor((s % 86400) / 3600))
        end
    end
    st:SetText(line1 .. "\n" .. line2)
    st:Show()
    y = y + 50

    if rank >= 2 and HD.milestones[rank] then
        local mh = PV.labels.sprMile
        mh:SetPoint("TOPLEFT", PV.child, "TOPLEFT", PV.WEEK_PAD + 16, -y)
        mh:SetText(format(L["本周荣誉里程碑（军衔 %d）"], rank))
        mh:Show()
        y = y + 26
        local ms = HD.milestones[rank]
        local bw = IW - 8
        local lastM = ms[#ms]
        PV.mileBG:SetPoint("TOPLEFT", PV.child, "TOPLEFT", PV.WEEK_PAD + 16, -(y + 4))
        PV.mileBG:SetWidth(bw)
        PV.mileBG:SetHeight(12)
        PV.mileBG:Show()
        local x1 = PV.WEEK_PAD + 16 + bw * ms[1] / lastM
        PV.mileRed:SetPoint("TOPLEFT", PV.child, "TOPLEFT", PV.WEEK_PAD + 16, -(y + 4))
        PV.mileRed:SetWidth(math.max(x1 - (PV.WEEK_PAD + 16), 1))
        PV.mileRed:SetHeight(12)
        PV.mileRed:Show()
        for i, m in ipairs(ms) do
            local tx = PV.WEEK_PAD + 16 + bw * m / lastM
            PV.mileTicks[i]:SetPoint("TOPLEFT", PV.child, "TOPLEFT", tx - 1, -(y + 2))
            PV.mileTicks[i]:SetWidth(2)
            PV.mileTicks[i]:SetHeight(16)
            PV.mileTicks[i]:Show()
            local lb = PV.mileLabels[i]
            lb:SetText(fmtN(m))
            lb:SetPoint("TOPLEFT", PV.child, "TOPLEFT",
                math.min(math.max(tx - 32, PV.WEEK_PAD + 16), PV.WEEK_PAD + 16 + IW - 64), -(y + 20))
            lb:Show()
        end
        local mx = PV.WEEK_PAD + 16 + bw * math.min(honor, lastM) / lastM
        PV.mileMark:SetPoint("TOPLEFT", PV.child, "TOPLEFT", mx - 1, -y)
        PV.mileMark:SetWidth(2)
        PV.mileMark:SetHeight(20)
        PV.mileMark:Show()
        y = y + 44
    end

    local gl = PV.labels.sprGoal
    gl:SetPoint("TOPLEFT", PV.child, "TOPLEFT", PV.WEEK_PAD + 16, -(y + 4))
    gl:SetText(L["冲刺目标"])
    gl:Show()
    for i = 1, 13 do
        local bt = PV.goalBtns[i]
        bt:SetPoint("TOPLEFT", PV.child, "TOPLEFT", PV.WEEK_PAD + 122 + (i - 1) * 42, -y)
        SetButtonSelected(bt, PV.goal == i + 1)
        bt:Show()
    end
    y = y + 32

    local sl = PV.labels.sprSim
    sl:SetPoint("TOPLEFT", PV.child, "TOPLEFT", PV.WEEK_PAD + 16, -(y + 4))
    sl:SetText(L["起点模拟 0%"])
    sl:Show()
    for i = 1, 14 do
        local bt = PV.simBtns[i]
        bt:SetPoint("TOPLEFT", PV.child, "TOPLEFT", PV.WEEK_PAD + 122 + (i - 1) * 42, -y)
        SetButtonSelected(bt, PV.simRank == i)
        bt:Show()
    end
    y = y + 32

    local goal = PV.goal or 14
    local start = PV.simRank or rank
    local startProg = PV.simRank and 0 or prog
    local p1 = PV.labels.sprPath1
    local p2 = PV.labels.sprPath2
    p1:SetPoint("TOPLEFT", PV.child, "TOPLEFT", PV.WEEK_PAD + 16, -y)
    if start >= goal then
        p1:SetText(L["已达该军衔"])
        p2:SetText("")
    else
        local total, weeks, fNeed, fRank, fProg = SimplePath(start, startProg, goal)
        if weeks == 0 or not fNeed then
            p1:SetText(L["路径卡住：当前进度无法继续推进"])
            p2:SetText("")
        else
            p1:SetText(format(L["达到 %s：约 %d 周 · 共 %s 荣誉"],
                format("R%d", goal), weeks, fmtN(total)))
            p2:SetText(format(L["本周先打 %s 荣誉 → 重置后 %s"],
                fmtN(fNeed), format("R%d · %.0f%%", fRank, (fProg or 0) * 100)))
        end
    end
    p1:Show()
    p2:SetPoint("TOPLEFT", p1, "TOPRIGHT", 12, 0)
    p2:Show()
    y = y + 28
    PV.weekCard1:SetHeight(y + 12 - PV.WEEK_PAD)
    local h1 = y + 12 - PV.WEEK_PAD

    local card2Top = PV.WEEK_PAD + h1 + PV.WEEK_PAD
    PV.weekCard2:ClearAllPoints()
    PV.weekCard2:SetPoint("TOPLEFT", PV.child, "TOPLEFT", PV.WEEK_PAD, -card2Top)
    PV.weekCard2:Show()
    y = card2Top + 12

    local capsHead = PV.labels.weekCaps
    capsHead:SetParent(PV.child)
    capsHead:SetPoint("TOPLEFT", PV.child, "TOPLEFT", PV.WEEK_PAD + 16, -y)
    capsHead:SetText(L["周上限 · 按赛季累计点数"])
    capsHead:Show()
    y = y + 26
    local maxCum = RD.caps[10].cum
    local halfW = floor(IW / 2) - 16
    for i = 1, 10 do
        local rec = RD.caps[i]
        local row = PV.capRows[i]
        local col = (i - 1) % 2
        local rowi = floor((i - 1) / 2)
        row.week:SetText(format(L["第 %d 周"], i))
        row.rank:SetText(format("R%d", rec.rank))
        row.bar:SetWidth(floor(110 * rec.cum / maxCum))
        row.cum:SetText(format("%d", rec.cum))
        row.inc:SetText(format("+%d", rec.inc))
        row:SetPoint("TOPLEFT", PV.child, "TOPLEFT", PV.WEEK_PAD + 12 + col * (halfW + 32), -(y + rowi * 30))
        row:Show()
    end
    y = y + 5 * 30
    local cfoot = PV.labels.capsFoot
    cfoot:SetPoint("TOPLEFT", PV.child, "TOPLEFT", PV.WEEK_PAD + 16, -(y + 6))
    cfoot:SetText(L["等级 4 和 10 永远不是某周的上限；第 7 周一次跳两级（等级 11 与黑色战争坐骑）；上限按赛季累计点数计算，晚开始可直接冲级"])
    cfoot:Show()
    local cfootH = FSHeight(cfoot, 14)
    local h2 = y + 6 + cfootH + 12 - card2Top
    h2 = math.max(h2, PV.VIEW_H - card2Top - PV.WEEK_PAD)
    PV.weekCard2:SetHeight(h2)
    local bigH = math.max(card2Top + h2 + PV.WEEK_PAD, PV.VIEW_H)
    PV.weekBig:SetHeight(bigH)
    PV.child:SetHeight(bigH)
end

if ns.hui and ns.hui.OnThemeChange then
    ns.hui.OnThemeChange(function()
        local ac = (ns.hui and ns.hui.ACCENT) or { 0.27, 0.75, 0.45 }
        for _, r in ipairs(PV.capRows or {}) do
            if r and r.bar then r.bar:SetColorTexture(_G.DF_NS.VisualComp.RGB(ac[1], ac[2], ac[3], 0.85)) end
        end
    end)
end
