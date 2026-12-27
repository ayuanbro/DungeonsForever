local ns = _G.DF_NS or {}

if not ns.IsTitan then return end

local NP = {}
NP.viewMode = 'live'
ns.NativeTalentPage = NP

local L = ns.L
local TD = ns.TalentTrees
local TP = ns.TalentPlans

local MAX_PT = 51
local COLW, GX, TOP = 303, 41, 50
local GRID_Y, ROW_STEP, NODE_SIZE = 200, 60, 40
local BODY_W, BODY_H = 1212, 595
local BODY_EXT = 44
local LIST_W, LIST_ROW, LIST_STEP = 220, 22, 25
local LIST_DROP = 20
local BRAND_LIFT = 5
local PLAN_ROWS, SKILL_ROWS = 7, 6
local MAX_MENU_ROWS = ns.ClassMaxBuilds or 40

local U0, U1, V0, V1 = 0.00049, 0.99951, 0.00049, 0.57520

local ART = {
    warrior = 'Interface\\TalentFrame\\TalentBackgroundWarrior',
    paladin = 'Interface\\TalentFrame\\TalentBackgroundPaladin',
    hunter = 'Interface\\TalentFrame\\TalentBackgroundHunter',
    rogue = 'Interface\\TalentFrame\\TalentBackgroundRogue',
    priest = 'Interface\\TalentFrame\\TalentBackgroundPriest',
    shaman = 'Interface\\TalentFrames\\TalentBackgroundShaman',
    mage = 'Interface\\TalentFrame\\TalentBackgroundMage',
    warlock = 'Interface\\TalentFrame\\TalentBackgroundWarlock',
    druid = 'Interface\\TalentFrame\\TalentBackgroundDruid',
}

local NODE_ART = {
    learned = 'talents-node-square-yellow',
    available = 'talents-node-square-green',
    locked = 'talents-node-square-locked',
    disabled = 'talents-node-square-gray',
}

local WHITE = 'Interface\\Buttons\\WHITE8x8'
local BRAND = 'Interface\\AddOns\\DungeonsForever\\Media\\Brand\\DungeonsForever'
local TAB_LOGO = '|TInterface\\AddOns\\DungeonsForever\\Media\\Brand\\DungeonsForever.blp:17:17:0:0:128:128:0:128:0:128|t '

local CT, Traits = _G.C_ClassTalents, _G.C_Traits

local function InCombat()
    return type(InCombatLockdown) == 'function' and InCombatLockdown() and true or false
end
NP.InCombat = InCombat

local BASE_S = 'HIGH'
local BASE_L = 2

local function LayerScan()
    local pf = _G.PlayerSpellsFrame
    local T = pf and pf.TalentsFrame
    if not (pf and T) then return nil end
    local lo, hi, medAll, seen = nil, nil, nil, 0
    local function scan(f, depth)
        if depth > 12 or seen > 30000 then return end
        local kids = { f:GetChildren() }
        for i = 1, #kids do
            seen = seen + 1
            if seen > 30000 then return end
            local c = kids[i]
            if not c.__dfMine then
                local s, l = c:GetFrameStrata(), c:GetFrameLevel() or 0
                if s == 'MEDIUM' or s == 'HIGH' then
                    local tag = (s == 'HIGH') and (10000 + l) or l
                    if not lo or tag < lo then lo = tag end
                    if not hi or tag > hi then hi = tag end
                    if s == 'MEDIUM' and (not medAll or l > medAll) then medAll = l end
                end
                scan(c, depth + 1)
            end
        end
    end
    scan(pf, 0)
    NP.nativeLo, NP.nativeHi, NP.nativeMedAll = lo, hi, medAll
    return BASE_S, BASE_L
end
NP.LayerScan = LayerScan

local function Layer()
    if NP.layerDirty then
        NP.layerDirty = nil
        LayerScan()
    end
    return BASE_S, BASE_L
end
NP.Layer = Layer

local body, strip, planTitle, planRows, skillTitle, skillRows, noteMeasure, planScroll, planChild, noteScroll, noteChild
local headers, nodes = {}, {}
local function Mine()
    return NP.ours == true and body ~= nil
end
NP.Mine = Mine

local function TalentPageOn()
    local pf = _G.PlayerSpellsFrame
    if not (pf and pf.IsShown and pf:IsShown()) then return false end
    local id = pf.GetTab and pf:GetTab()
    if id ~= nil and pf.talentTabID then return id == pf.talentTabID end
    local tf = pf.TalentsFrame
    return (tf and tf.IsShown and tf:IsShown()) and true or false
end
NP.TalentPageOn = TalentPageOn
local PtsCopy
local applyBtn, resetBtn, viewBtn, seqBtn, planHeader, skillHeader
local needCard, needAmount, spentCard, spentAmount
local LinkOK, LinkBlockName
local badgeLayer
local skinFacade, skinBtns = nil, {}
local skinRegistered = false

local euiBG = { 0.05, 0.05, 0.06, 0.62 }

local function SkinButtonEUI(b)
    if not b or b.__dfSkin then return end
    b.__dfSkin = true
    for _, k in ipairs({ 'Left', 'Middle', 'Right', 'LeftSeparator', 'RightSeparator' }) do
        local r = b[k]
        if r and r.SetAlpha then r:SetAlpha(0) end
    end
    for _, g in ipairs({ 'GetNormalTexture', 'GetPushedTexture', 'GetDisabledTexture', 'GetHighlightTexture' }) do
        local fn = b[g]
        local t = fn and fn(b)
        if t and t.SetAlpha then t:SetAlpha(0) end
    end
    local bg = b:CreateTexture(nil, 'BACKGROUND')
    bg:SetColorTexture(_G.DF_NS.VisualComp.RGB(euiBG[1], euiBG[2], euiBG[3], euiBG[4]))
    bg:SetAllPoints()
    b.__dfBg = bg
    local hl = b:CreateTexture(nil, 'HIGHLIGHT')
    hl:SetColorTexture(1, 1, 1, 0.10)
    hl:SetAllPoints()
    local PP = _G.EllesmereUI and _G.EllesmereUI.PanelPP
    if PP and PP.CreateBorder then
        pcall(PP.CreateBorder, b, 0.30, 0.30, 0.30, 0.85, 1, 'OVERLAY', 7)
    end
end

local function NativeTabSkinned()
    local T = NP.frame or (_G.PlayerSpellsFrame and _G.PlayerSpellsFrame.TalentsFrame)
    local ts = T and T.TabSystem
    local t = ts and ts.tabs and ts.tabs[1]
    if not t then return false end
    local Left = t.Left
    if type(Left) == 'table' and type(Left.GetTexture) == 'function' then
        local ok, tex = pcall(Left.GetTexture, Left)
        return ok and (tex == nil or tex == '' or tex == 0)
    end
    local okFuncs = t.GetRegions
    if type(okFuncs) == 'function' then
        local ok, regions = pcall(t.GetRegions, t)
        if ok and type(regions) == 'table' then
            for i = 1, #regions do
                local r = regions[i]
                if type(r) == 'table' and type(r.GetTexture) == 'function' then
                    local ok2, tex = pcall(r.GetTexture, r)
                    if ok2 and (tex == nil or tex == '' or tex == 0) then return true end
                end
            end
        end
    end
    return false
end

local function SkinTabEUI()
    local b = NP.tab
    if not (b and skinFacade and skinFacade.Tab) then return false end
    if not NativeTabSkinned() then return false end
    local ok = pcall(skinFacade.Tab, b, { darkActive = true })
    if ok and skinFacade.SetTabSelection then
        pcall(skinFacade.SetTabSelection, b, b.__check == true)
    end
    return ok
end

local function ScheduleTabSkin()
    if C_Timer and C_Timer.After then
        C_Timer.After(0.3, SkinTabEUI)
        C_Timer.After(1.0, SkinTabEUI)
        C_Timer.After(2.0, SkinTabEUI)
        C_Timer.After(3.5, SkinTabEUI)
    else
        SkinTabEUI()
    end
end

local function TrySkinRegister()
    if skinRegistered then return true end
    local E = _G.EllesmereUI
    if not (E and E.RegisterSkin) then return false end
    skinRegistered = true
    E.RegisterSkin('DungeonsForeverTalent', function(S)
        skinFacade = S
        if S.GetPanelColor then
            local ok, r, g, bl, a = pcall(S.GetPanelColor)
            if ok and tonumber(r) and tonumber(g) and tonumber(bl) then
                euiBG = { r, g, bl, tonumber(a) or 0.62 }
            end
        end
        for i = 1, #skinBtns do
            local b = skinBtns[i]
            if b then
                SkinButtonEUI(b)
                if b.__dfBg then b.__dfBg:SetColorTexture(_G.DF_NS.VisualComp.RGB(euiBG[1], euiBG[2], euiBG[3], euiBG[4])) end
            end
        end
        SkinTabEUI()
    end)
    return true
end

local function Skinnable(b)
    if not b then return b end
    if TrySkinRegister() then SkinButtonEUI(b) end
    skinBtns[#skinBtns + 1] = b
    if b.__dfBg then b.__dfBg:SetColorTexture(_G.DF_NS.VisualComp.RGB(euiBG[1], euiBG[2], euiBG[3], euiBG[4])) end
    return b
end

local function DB()
    if ns.TalentBuildStore then return ns.TalentBuildStore() end
    local t = ns.ClassDB().talentSim
    if not t then
        t = {}
        ns.ClassDB().talentSim = t
    end
    if not t.builds then t.builds = {} end
    return t
end

local function ClassKey()
    local _, token = UnitClass('player')
    local key = token and string.lower(token)
    if key and TD and TD[string.upper(token)] then return key end
    return nil
end

local function Data()
    local cls = NP.cls
    return cls and TD and TD[string.upper(cls)]
end

local function Plans()
    local cls = NP.cls
    return cls and TP and TP[string.upper(cls)]
end

function NP.RecPlan()
    local list = Plans() or {}
    if NP.recPlan and NP.recPlanCls == NP.cls then return NP.recPlan end
    local pick = list[1]
    for i = 1, #list do
        if list[i].seq and list[i].name then
            pick = list[i]
            break
        end
    end
    NP.recPlan, NP.recPlanCls = pick, NP.cls
    return pick
end

local function SimSig()
    local out = {}
    for t = 1, 3 do
        local ks = {}
        for i, v in pairs(NP.pts[t] or {}) do
            local n = tonumber(v) or 0
            if n > 0 then ks[#ks + 1] = i .. ':' .. n end
        end
        table.sort(ks)
        out[t] = table.concat(ks, ',')
    end
    return table.concat(out, '|')
end

local function SaveSim()
    if not NP.cls or not NP.pts then return end
    local sig = SimSig() .. '|' .. tostring(NP.planIdx) .. '|' .. tostring(NP.viewMode)
    if NP.simSig == sig then return end
    NP.simSig = sig
    local pts = { {}, {}, {} }
    for t = 1, 3 do
        for i, v in pairs(NP.pts[t] or {}) do
            local n = tonumber(v) or 0
            if n > 0 then pts[t][i] = n end
        end
    end
    DB().sim = { cls = NP.cls, pts = pts, view = NP.viewMode, pi = NP.planIdx }
end

local function AllocSame(a, b)
    for t = 1, 3 do
        local x, y = a[t] or {}, b[t] or {}
        for i, v in pairs(x) do if (y[i] or 0) ~= v then return false end end
        for i, v in pairs(y) do if (x[i] or 0) ~= v then return false end end
    end
    return true
end

local function RestoreSim()
    local s = DB().sim
    if type(s) ~= 'table' or s.cls ~= NP.cls then return false end
    if s.view then NP.viewMode = s.view end
    if type(s.pts) ~= 'table' then return false end
    local pts, any = { {}, {}, {} }, false
    for t = 1, 3 do
        for i, v in pairs(s.pts[t] or {}) do
            local n = tonumber(v) or 0
            if n > 0 then
                pts[t][i] = n
                any = true
            end
        end
    end
    if not any then return false end
    NP.pts = pts
    local pl = Plans() or {}
    local idx = DB().cur
    if idx and pl[idx] then
        NP.plan, NP.planIdx = pl[idx], idx
        NP.curSeen = idx
        NP.planVsBuild = nil
        NP.selPts = PtsCopy(pts)
        NP.seqFor, NP.seqCache = nil, nil
        return true
    end
    if idx == nil then
        for i = 1, #pl do
            if AllocSame(pts, pl[i].alloc or {}) then
                DB().cur = i
                NP.plan, NP.planIdx = pl[i], i
                NP.curSeen = i
                NP.planVsBuild = nil
                NP.selPts = PtsCopy(pts)
                NP.seqFor, NP.seqCache = nil, nil
                return true
            end
        end
    end
    NP.plan, NP.planIdx = nil, nil
    NP.planVsBuild = nil
    return true
end

local function PlanMatched()
    local idx = NP.planIdx
    local pl = idx and (Plans() or {})[idx]
    if not pl then return nil end
    if not AllocSame(NP.pts, pl.alloc) then return false end
    return pl
end

local function SyncPlanTag()
    if NP.planIdx then
        local list = Plans() or {}
        if not list[NP.planIdx] then
            NP.plan, NP.planIdx, NP.planVsBuild = nil, nil, nil
            DB().cur = nil
            NP.curSeen = nil
            NP.seqFor, NP.seqCache = nil, nil
        end
    end
    local hit = PlanMatched()
    if hit then
        if NP.plan ~= hit or NP.planIdx ~= DB().cur or DB().cur ~= NP.planIdx then
            NP.plan, NP.planIdx = hit, DB().cur
            NP.curSeen = DB().cur
            NP.planVsBuild = nil
            NP.seqFor, NP.seqCache = nil, nil
        end
        return
    end
    if NP.plan and not NP.planVsBuild then
        NP.planVsBuild = NP.plan
        NP.seqFor, NP.seqCache = nil, nil
    end
end
function NP.SyncPlanTag()
    SyncPlanTag()
end

local function MaxPoints()
    return MAX_PT
end

local POINT_START_SPELL = 1225474

local function StartLv()
    local plv = (UnitLevel and UnitLevel('player')) or 0
    local now = (GetTime and GetTime()) or 0
    local c = NP.startLv
    if c and c.plv == plv and (now - c.at) < 10 then return c.v end
    local v = 10
    if IsPlayerSpell and IsPlayerSpell(POINT_START_SPELL) then
        local tx
        if C_Spell and C_Spell.GetSpellDescription then
            local ok, d = pcall(C_Spell.GetSpellDescription, POINT_START_SPELL)
            if ok and type(d) == 'string' then tx = d end
        end
        if not tx and C_TooltipInfo and C_TooltipInfo.GetSpellByID then
            local ok, data = pcall(C_TooltipInfo.GetSpellByID, POINT_START_SPELL)
            if ok and type(data) == 'table' and data.lines then
                for i = 1, #data.lines do
                    local t2 = data.lines[i] and data.lines[i].leftText
                    if t2 and t2 ~= '' and t2 ~= '被动' then tx = t2 end
                end
            end
        end
        local n = tx and (tx:match('从(%d+)级开始') or tx:match('[Ll]evel%s*(%d+)'))
        if n then v = tonumber(n) or 10 end
    end
    if v < 1 or v > 10 then v = 10 end
    NP.startLv = { plv = plv, at = now, v = v }
    return v
end

local function LivePoints()
    local lv = UnitLevel('player') or 0
    return math.min(MAX_PT, math.max(0, lv - (StartLv() - 1)))
end

local function TreeSpent(t)
    local s = 0
    local p = NP.pts and NP.pts[t]
    if p then
        for _, v in pairs(p) do s = s + v end
    end
    return s
end

local function TotalSpent()
    return TreeSpent(1) + TreeSpent(2) + TreeSpent(3)
end

local function RowAbove(t)
    local d = Data()
    local tree = d and d.trees and d.trees[t]
    local out = {}
    if not tree then return out end
    local per = {}
    for i = 1, #tree.nodes do
        local nd = tree.nodes[i]
        local p = (NP.pts[t] or {})[i] or 0
        if p > 0 then per[nd.row] = (per[nd.row] or 0) + p end
    end
    local cum = 0
    for r = 1, 8 do
        out[r] = cum
        cum = cum + (per[r] or 0)
    end
    return out
end

local function GateOK(t, row, above)
    if row <= 1 then return true end
    above = above or RowAbove(t)
    return (above[row] or 0) >= (row - 1) * 5
end

local function NodeOf(t, i)
    local d = Data()
    local tree = d and d.trees and d.trees[t]
    return tree and tree.nodes and tree.nodes[i]
end

local Refresh
local LiveBase
local ShowPlanMenu, SaveBuild

local function NewText(parent, size, r, g, b, anchor)
    local fs = parent:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
    fs:SetFont(ns.FONT, size, '')
    fs:SetJustifyH(anchor or 'LEFT')
    fs:SetTextColor(_G.DF_NS.VisualComp.RGB(r, g, b))
    return fs
end

local function TipBegin(owner, anchor)
    GameTooltip:SetOwner(owner, anchor or 'ANCHOR_RIGHT')
end

local function BuildBackground(b)
    local d = Data()
    local art = d and ART[d.key] or ART.rogue
    local base = b:CreateTexture(nil, 'BACKGROUND')
    base:SetAllPoints(b)
    base:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.05, 0.04, 0.03, 1))
    for i = 1, 4 do
        local t = b:CreateTexture(nil, 'OVERLAY', nil, 1)
        t:SetPoint('TOPLEFT', b, 'TOPLEFT', (i - 1) * COLW, 0)
        t:SetSize(COLW, BODY_H + BODY_EXT)
        t:SetTexture(art)
        local a, c = U0 + (U1 - U0) * (i - 1) / 3, U0 + (U1 - U0) * i / 3
        if i == 4 then
            t:SetTexCoord(c, a, V0, V1)
            t:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.62, 0.62, 0.62, 1))
        else
            t:SetTexCoord(a, c, V0, V1)
        end
    end
    for i = 1, 3 do
        local dv = b:CreateTexture(nil, 'OVERLAY', nil, 3)
        dv:SetAtlas('Talents-divider-vertical-c60')
        dv:SetSize(2, 468)
        dv:SetPoint('TOPLEFT', b, 'TOPLEFT', i * COLW - 1, -88)
    end
    local bl = b:CreateTexture(nil, 'OVERLAY', nil, 4)
    bl:SetAtlas('Talents-divider-left-c60')
    bl:SetSize(591, 56)
    bl:SetPoint('TOPLEFT', b, 'TOPLEFT', 15, 0)
    local br = b:CreateTexture(nil, 'OVERLAY', nil, 4)
    br:SetAtlas('Talents-divider-right-c60')
    br:SetSize(595, 56)
    br:SetPoint('TOPLEFT', b, 'TOPLEFT', 606, 0)
    local bd = b:CreateTexture(nil, 'OVERLAY', nil, 6)
    bd:SetAtlas('Talents-inner-frame-c60')
    bd:SetPoint('TOPLEFT', b, 'TOPLEFT', -2, 4)
    bd:SetSize(1216, 603)
end

local function BuildHeader(idx, icon, name, withPoints)
    local h = CreateFrame('Frame', nil, body, 'ClassTalentTreeHeaderTemplate')
    h:SetPoint('TOPLEFT', body, 'TOPLEFT', (idx - 1) * COLW + GX + 21, -72)
    h.Icon:SetTexture(icon)
    h.Name:SetText(name)
    h.Divider:ClearAllPoints()
    h.Divider:SetPoint('TOPLEFT', body, 'TOPLEFT', (idx - 1) * COLW + 18, -76)
    h.Divider:SetSize(266, 48)
    if not withPoints then
        h.MainRing:Hide()
        h.TextBackground:Hide()
        h.Text:Hide()
    else
        h.Text:SetText('0')
    end
    h:Show()
    headers[idx] = h
    return h
end

local function BuildNode(t, i, nd)
    local b = CreateFrame('Button', nil, body)
    b:SetSize(NODE_SIZE, NODE_SIZE)
    b:SetPoint('TOPLEFT', body, 'TOPLEFT',
        (t - 1) * COLW + GX + (nd.col - 1) * ROW_STEP,
        -(GRID_Y + (nd.row - 1) * ROW_STEP - TOP))
    b:RegisterForClicks('LeftButtonUp', 'RightButtonUp')

    local shadow = b:CreateTexture(nil, 'BACKGROUND')
    shadow:SetAtlas('talents-node-square-shadow')
    shadow:SetSize(78, 78)
    shadow:SetPoint('CENTER')

    local icon = b:CreateTexture(nil, 'ARTWORK')
    icon:SetSize(34, 34)
    icon:SetPoint('CENTER')
    icon:SetTexture('Interface\\Icons\\' .. tostring(nd.icon))
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local ring = b:CreateTexture(nil, 'OVERLAY')
    ring:SetAtlas(NODE_ART.locked)
    ring:SetSize(NODE_SIZE, NODE_SIZE)
    ring:SetPoint('CENTER')

    local hl = b:CreateTexture(nil, 'HIGHLIGHT')
    hl:SetTexture(WHITE)
    hl:SetVertexColor(1, 1, 1, 0.12)
    hl:SetAllPoints()

    local rk = b:CreateFontString(nil, 'OVERLAY')
    rk:SetFont(ns.FONT, 16, 'OUTLINE, THICKOUTLINE')
    rk:SetJustifyH('CENTER')
    rk:SetTextColor(_G.DF_NS.VisualComp.RGB(0.10, 1.00, 0.10))
    rk:SetPoint('BOTTOM', b, 'BOTTOM', 11, 4)

    local plus = b:CreateTexture(nil, 'OVERLAY', nil, 2)
    plus:SetAtlas('talents-icon-learnableplus')
    plus:SetSize(19, 18)
    plus:SetPoint('BOTTOMLEFT', b, 'BOTTOMLEFT', -3, -3)

    if not badgeLayer then
        badgeLayer = CreateFrame('Frame', nil, body)
        badgeLayer:SetAllPoints(body)
        badgeLayer:SetFrameLevel(body:GetFrameLevel() + 8)
    end
    local badgeBg = badgeLayer:CreateTexture(nil, 'OVERLAY')
    badgeBg:SetTexture(WHITE)
    badgeBg:SetVertexColor(0, 0, 0, 0.72)
    badgeBg:SetPoint('BOTTOM', b, 'TOP', 0, 3)
    badgeBg:SetSize(22, 12)
    badgeBg:Hide()

    local badge = badgeLayer:CreateFontString(nil, 'OVERLAY', nil, 1)
    badge:SetFont('Fonts\\ARKai_T.ttf', 11, 'OUTLINE')
    badge:SetTextColor(_G.DF_NS.VisualComp.RGB(0.10, 1.00, 0.10))
    badge:SetPoint('BOTTOM', badgeBg, 'BOTTOM', 0, 1)
    badge:Hide()
    b.badge, b.badgeBg = badge, badgeBg
    plus:Hide()

    b.nd = nd
    b.tree = t
    b.idx = i
    b.ring = ring
    b.rank = rk
    b.plus = plus
    b.icon = icon

    b:SetScript('OnClick', function(self, button)
        local pts = NP.pts[self.tree]
        local cur = pts[self.idx] or 0
        if button == 'RightButton' then
            if cur > 0 then
                pts[self.idx] = cur - 1
                if pts[self.idx] <= 0 then pts[self.idx] = nil end
                if NP.plan and not NP.planVsBuild and not PlanMatched() then NP.planVsBuild = NP.plan end
                if NP.plan then NP.selPts = PtsCopy(NP.pts) end
                Refresh()
                if ns.ReliveTalentTip then ns.ReliveTalentTip(pts[self.idx] or 0) end
            end
            return
        end
        if cur >= self.nd.max then return end
        local blocker = LinkBlockName and LinkBlockName(self.tree, self.idx)
        if blocker then
            print((_G.DF_NS.VisualComp.Code("46bf72") .. '[天赋]|r ') .. string.format(L['需先点满 %s'], blocker))
            return
        end
        if not GateOK(self.tree, self.nd.row) then
            local need = (self.nd.row - 1) * 5
            local have = RowAbove(self.tree)[self.nd.row] or 0
            print((_G.DF_NS.VisualComp.Code("46bf72") .. '[天赋]|r ') .. string.format(L['本系第 %d 行需先投入 %d 点，还差 %d 点'], self.nd.row, need, need - have))
            return
        end
        if TotalSpent() >= MaxPoints() then
            print((_G.DF_NS.VisualComp.Code("46bf72") .. '[天赋]|r ') .. string.format(L['模拟已满 %d 点'], MaxPoints()))
            return
        end
        pts[self.idx] = cur + 1
        if NP.plan and not NP.planVsBuild and not PlanMatched() then NP.planVsBuild = NP.plan end
        if NP.plan then NP.selPts = PtsCopy(NP.pts) end
        Refresh()
        if ns.ReliveTalentTip then ns.ReliveTalentTip(pts[self.idx] or 0) end
    end)

    b:SetScript('OnEnter', function(self)
        local p = (NP.pts[self.tree] or {})[self.idx] or 0
        local need = 0
        if not GateOK(self.tree, self.nd.row) then
            need = (self.nd.row - 1) * 5 - (RowAbove(self.tree)[self.nd.row] or 0)
        end
        local blocker = LinkBlockName and LinkBlockName(self.tree, self.idx)
        local d = Data()
        local tname = d and d.trees[self.tree] and d.trees[self.tree].name or ''
        if ns.TalentTip then
            ns.TalentTip(self, self.nd, p, tname, need, blocker ~= nil)
        end
    end)
    b:SetScript('OnLeave', function() GameTooltip:Hide() end)

    return b
end

local nodeStates = { {}, {}, {} }
local edgeLayer, edgeObjs, edgeList, edgeIn, preOf

local function SyncEdges()
    edgeList, edgeIn = {}, { {}, {}, {} }
    preOf = { {}, {}, {} }
    NP.edgeList, NP.edgeIn = edgeList, edgeIn
    if type(CT) ~= 'table' or type(Traits) ~= 'table' then return end
    local d = Data()
    if not d then return end
    for t = 1, 3 do
        local nl = d.trees[t] and d.trees[t].nodes or {}
        for i = 1, #nl do
            local nd = nl[i]
            if nd.req and nl[nd.req] then preOf[t][i] = nd.req end
        end
    end
    local ok, cfg = pcall(CT.GetActiveConfigID)
    if not ok or not cfg then return end
    local ok2, ci = pcall(Traits.GetConfigInfo, cfg)
    if not ok2 or type(ci) ~= 'table' or type(ci.treeIDs) ~= 'table' or not ci.treeIDs[1] then return end
    local ok3, list = pcall(Traits.GetTreeNodes, ci.treeIDs[1])
    if not ok3 or type(list) ~= 'table' then return end
    local byName = {}
    for t = 1, 3 do
        local nodeList = d.trees[t] and d.trees[t].nodes or {}
        for i = 1, #nodeList do byName[nodeList[i].n] = { t = t, i = i } end
    end
    local cache = {}
    local function nameOf(nodeID)
        local hit = cache[nodeID]
        if hit ~= nil then return hit or nil end
        local out = false
        local okn, info = pcall(Traits.GetNodeInfo, cfg, nodeID)
        if okn and type(info) == 'table' and info.entryIDs and info.entryIDs[1] then
            local oke, ent = pcall(Traits.GetEntryInfo, cfg, info.entryIDs[1])
            if oke and type(ent) == 'table' and ent.definitionID then
                local okd, def = pcall(Traits.GetDefinitionInfo, ent.definitionID)
                if okd and type(def) == 'table' and def.spellID then
                    local oks, sp = pcall(C_Spell.GetSpellInfo, def.spellID)
                    if oks and type(sp) == 'table' and sp.name then out = sp.name end
                end
            end
        end
        cache[nodeID] = out
        return out or nil
    end
    for _, nid in ipairs(list) do
        local okn, info = pcall(Traits.GetNodeInfo, cfg, nid)
        if okn and type(info) == 'table' and info.visibleEdges then
            local a = byName[nameOf(nid) or '']
            if a then
                for _, e in ipairs(info.visibleEdges) do
                    local b = byName[nameOf(e.targetNode) or '']
                    if b and b.t == a.t then
                        local na = d.trees[a.t] and d.trees[a.t].nodes[a.i]
                        local nb = d.trees[b.t] and d.trees[b.t].nodes[b.i]
                        if na and nb and (nb.row or 0) >= (na.row or 0) then
                            edgeList[#edgeList + 1] = { t = a.t, from = a.i, to = b.i }
                            local ins = edgeIn[a.t][b.i]
                            if not ins then
                                ins = {}
                                edgeIn[a.t][b.i] = ins
                            end
                            ins[#ins + 1] = a.i
                        end
                    end
                end
            end
        end
    end
end

local function ApplyEdgeAtlas(obj, on)
    local ign = _G.TextureKitConstants and _G.TextureKitConstants.IgnoreAtlasSize or 1
    pcall(obj.line.SetAtlas, obj.line, on and 'talents-arrow-line-yellow' or 'talents-arrow-line-gray', ign)
    pcall(obj.arrow.SetAtlas, obj.arrow, on and 'talents-arrow-head-yellow' or 'talents-arrow-head-gray')
end

local function UpdateEdgeStates()
    if not edgeList or not edgeObjs or #edgeObjs == 0 then return end
    for k = 1, #edgeList do
        local e = edgeList[k]
        local obj = edgeObjs[k]
        local st = nodeStates[e.t] and nodeStates[e.t][e.to]
        if obj and obj.line then
            ApplyEdgeAtlas(obj, st ~= nil and st ~= 'locked')
        end
    end
end

local function DrawEdges()
    if not edgeList then return end
    if not edgeLayer then
        edgeLayer = CreateFrame('Frame', nil, body)
        edgeLayer:SetAllPoints(body)
        edgeLayer:SetFrameLevel(body:GetFrameLevel() + 5)
    end
    edgeObjs = edgeObjs or {}
    local idx = 0
    for k = 1, #edgeList do
        local e = edgeList[k]
        local fromBtn = nodes[e.t] and nodes[e.t][e.from]
        local toBtn = nodes[e.t] and nodes[e.t][e.to]
        if fromBtn and toBtn then
            idx = idx + 1
            local obj = edgeObjs[idx]
            if not obj then
                obj = CreateFrame('Frame', nil, edgeLayer)
                obj:SetAllPoints(edgeLayer)
                obj.line = obj:CreateLine()
                obj.line:SetThickness(6)
                obj.arrow = obj:CreateTexture(nil, 'OVERLAY', nil, 2)
                obj.arrow:SetSize(12, 12)
                edgeObjs[idx] = obj
            end
            local scx, scy = fromBtn:GetCenter()
            local tcx, tcy = toBtn:GetCenter()
            local angle = math.atan2((scy or 0) - (tcy or 0), (scx or 0) - (tcx or 0))
            local xo = (toBtn:GetWidth() / 2) * math.cos(angle)
            local yo = (toBtn:GetHeight() / 2) * math.sin(angle)
            local sxo = -(fromBtn:GetWidth() / 2) * math.cos(angle)
            local syo = -(fromBtn:GetHeight() / 2) * math.sin(angle)
            obj.line:SetStartPoint('CENTER', fromBtn, sxo, syo)
            obj.line:SetEndPoint('CENTER', toBtn, xo, yo)
            obj.arrow:SetPoint('CENTER', toBtn, 'CENTER', xo, yo)
            obj.arrow:SetRotation(angle - math.pi / 2)
            obj:Show()
        end
    end
    for i = idx + 1, #edgeObjs do edgeObjs[i]:Hide() end
    UpdateEdgeStates()
end

LinkOK = function(t, i)
    local r = preOf and preOf[t] and preOf[t][i]
    if not r then return true end
    local nd = NodeOf(t, r)
    if not nd then return true end
    return ((NP.pts[t] or {})[r] or 0) >= nd.max
end

LinkBlockName = function(t, i)
    local r = preOf and preOf[t] and preOf[t][i]
    if not r then return nil end
    local nd = NodeOf(t, r)
    if nd and ((NP.pts[t] or {})[r] or 0) < nd.max then return nd.n end
    return nil
end

local function BuildNodes()
    local d = Data()
    if not d then return end
    for t = 1, 3 do
        nodes[t] = {}
        local list = d.trees[t] and d.trees[t].nodes or {}
        for i = 1, #list do
            local nd = list[i]
            if nd.row and nd.col then
                nodes[t][i] = BuildNode(t, i, nd)
            end
        end
    end
    SyncEdges()
    DrawEdges()
end

local function BuildList(parent, y, rows, mode)
    local out = {}
    local plan = mode ~= 'skill'
    for i = 1, rows do
        local r = CreateFrame('Frame', nil, parent)
        r:SetSize(LIST_W, LIST_ROW)
        r:SetPoint('TOPLEFT', parent, 'TOPLEFT', 3 * COLW + GX, -(y + (i - 1) * LIST_STEP - TOP))
        local bg = r:CreateTexture(nil, 'BACKGROUND')
        bg:SetAllPoints()
        bg:SetTexture(WHITE)
        bg:SetVertexColor(1, 1, 1, 0.05)
        r.ic = r:CreateTexture(nil, 'ARTWORK')
        r.ic:SetPoint('LEFT', r, 'LEFT', plan and 18 or 3, 0)
        r.ic:SetSize(16, 16)
        r.ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        if plan then
            r.seq = NewText(r, 14, 0.72, 0.76, 0.82, 'LEFT')
            r.seq:SetPoint('LEFT', r, 'LEFT', -2, 0)
            r.seq:SetWidth(16)
        end
        r.nm = NewText(r, 14, 0.92, 0.92, 0.92, 'LEFT')
        r.nm:SetPoint('LEFT', r, 'LEFT', plan and 38 or 22, 0)
        r.nm:SetWidth(plan and 80 or 92)
        r.nm:SetWordWrap(false)
        r.lv = NewText(r, 14, 0.62, 0.68, 0.78, 'RIGHT')
        r.lv:SetPoint('RIGHT', r, 'RIGHT', plan and -66 or -62, 0)
        r.lv:SetWidth(30)
        r.rk = NewText(r, 14, 1, 1, 1, 'RIGHT')
        r.rk:SetPoint('RIGHT', r, 'RIGHT', -4, 0)
        out[i] = r
    end
    return out
end

local function MakeScroll(parent, x, y, w, h)
    local sc = CreateFrame('ScrollFrame', nil, parent)
    sc:SetPoint('TOPLEFT', parent, 'TOPLEFT', x, y)
    sc:SetSize(w, h)
    sc:EnableMouseWheel(true)
    local ch = CreateFrame('Frame', nil, sc)
    ch:SetSize(w, h)
    sc:SetScrollChild(ch)
    sc:SetScript('OnMouseWheel', function(self, delta)
        local mx = math.max(0, (ch:GetHeight() or 0) - (self:GetHeight() or 0))
        self:SetVerticalScroll(math.max(0, math.min(mx, (self:GetVerticalScroll() or 0) - delta * 40)))
    end)
    sc.child = ch
    return sc, ch
end

local function BuildScrollRows(child, count, mode)
    local out = {}
    local plan = mode ~= 'skill'
    for i = 1, count do
        local r = CreateFrame('Frame', nil, child)
        r:SetSize(LIST_W, LIST_ROW)
        r:SetPoint('TOPLEFT', child, 'TOPLEFT', 0, -((i - 1) * LIST_STEP))
        local bg = r:CreateTexture(nil, 'BACKGROUND')
        bg:SetAllPoints()
        bg:SetTexture(WHITE)
        bg:SetVertexColor(1, 1, 1, 0.05)
        r.ic = r:CreateTexture(nil, 'ARTWORK')
        r.ic:SetPoint('LEFT', r, 'LEFT', plan and 18 or 3, 0)
        r.ic:SetSize(16, 16)
        r.ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        if plan then
            r.seq = NewText(r, 14, 0.72, 0.76, 0.82, 'LEFT')
            r.seq:SetPoint('LEFT', r, 'LEFT', -2, 0)
            r.seq:SetWidth(16)
        end
        r.nm = NewText(r, 14, 0.92, 0.92, 0.92, 'LEFT')
        r.nm:SetPoint('LEFT', r, 'LEFT', plan and 38 or 22, 0)
        r.nm:SetWidth(plan and 80 or 92)
        r.nm:SetWordWrap(false)
        r.lv = NewText(r, 14, 0.62, 0.68, 0.78, 'RIGHT')
        r.lv:SetPoint('RIGHT', r, 'RIGHT', plan and -66 or -62, 0)
        r.lv:SetWidth(30)
        r.rk = NewText(r, 14, 1, 1, 1, 'RIGHT')
        r.rk:SetPoint('RIGHT', r, 'RIGHT', -4, 0)
        out[i] = r
    end
    return out
end

local function BuildHeaderRow(y, cols)
    local out = {}
    for i = 1, #cols do
        local c = cols[i]
        local t = NewText(body, 14, 0.55, 0.58, 0.62, (c.right or c.rx) and 'RIGHT' or 'LEFT')
        if c.rx then
            t:SetPoint('TOPRIGHT', body, 'TOPLEFT', 3 * COLW + GX + c.rx, -(y - TOP))
        elseif c.right then
            t:SetPoint('TOPRIGHT', body, 'TOPLEFT', 3 * COLW + GX + LIST_W - 4, -(y - TOP))
        else
            t:SetPoint('TOPLEFT', body, 'TOPLEFT', 3 * COLW + GX + c.x, -(y - TOP))
        end
        t:SetText(c.text)
        out[#out + 1] = t
    end
    return out
end

local function PlanName()
    local p = NP.plan or NP.RecPlan()
    if not p then return L['未选择方案'] end
    local nm
    if p.name and p.name ~= '' then nm = p.name else nm = string.format(L['方案%d'], NP.planIdx or 1) end
    if NP.plan and (NP.planVsBuild or (NP.planIdx and not PlanMatched())) then
        return nm .. (' ' .. _G.DF_NS.VisualComp.Code("b0b0b0")) .. L['（已修改）'] .. '|r'
    end
    return nm
end

local function BuildLists()
    planTitle = NewText(body, 14, 1, 0.82, 0, 'LEFT')
    planTitle:SetPoint('TOPLEFT', body, 'TOPLEFT', 3 * COLW + GX - 2, -(GRID_Y - 45 + LIST_DROP - TOP))
    planTitle:SetText(L['加点计划'])

    planHeader = BuildHeaderRow(GRID_Y - 15 + LIST_DROP, {
        { x = -2, text = L['序号'] },
        { x = 38, text = L['天赋'] },
        { rx = LIST_W - 66, text = L['等级'] },
        { right = true, text = L['进度'] },
    })

    viewBtn = CreateFrame('Button', 'DungeonsForeverTalentViewBtn', body, 'UIPanelButtonNoTooltipTemplate')
    viewBtn:SetSize(56, 18)
    viewBtn:SetPoint('RIGHT', body, 'TOPLEFT', 3 * COLW + GX + LIST_W, -(GRID_Y - 37 + LIST_DROP - TOP))
    viewBtn:SetText(L['实时'])
    Skinnable(viewBtn)
    viewBtn:SetScript('OnClick', function()
        NP.viewMode = (NP.viewMode == 'plan') and 'live' or 'plan'
        Refresh()
    end)
    viewBtn:SetScript('OnEnter', function(self)
        TipBegin(self, 'ANCHOR_RIGHT')
        GameTooltip:SetText(L['加点计划视图'], 1, 1, 1)
        _G.DF_NS.VisualComp.AddLine(GameTooltip, L['实时：从当前进度继续'], 0.9, 0.9, 0.9, true)
        _G.DF_NS.VisualComp.AddLine(GameTooltip, L['总览：按等级从头列出'], 0.9, 0.9, 0.9, true)
        GameTooltip:Show()
    end)
    viewBtn:SetScript('OnLeave', function() GameTooltip:Hide() end)

    planScroll, planChild = MakeScroll(body, 3 * COLW + GX, -(GRID_Y + LIST_DROP - TOP), LIST_W, PLAN_ROWS * LIST_STEP)
    planRows = BuildScrollRows(planChild, 64, 'plan')

    local sep = body:CreateTexture(nil, 'OVERLAY')
    sep:SetPoint('TOPLEFT', body, 'TOPLEFT', 3 * COLW + GX, -(GRID_Y + PLAN_ROWS * LIST_STEP + 8 + LIST_DROP - TOP))
    sep:SetSize(LIST_W, 1)
    sep:SetTexture(WHITE)
    sep:SetVertexColor(1, 1, 1, 0.14)

    skillTitle = NewText(body, 14, 1, 0.82, 0, 'LEFT')
    skillTitle:SetPoint('TOPLEFT', body, 'TOPLEFT', 3 * COLW + GX - 2, -(GRID_Y + PLAN_ROWS * LIST_STEP + 17 + LIST_DROP - TOP))
    skillTitle:SetText('方案说明')
    noteScroll, noteChild = MakeScroll(body, 3 * COLW + GX, -(GRID_Y + PLAN_ROWS * LIST_STEP + 40 + LIST_DROP - TOP), LIST_W, 205)
    noteMeasure = NewText(body, 13, 1, 1, 1, 'LEFT')
    noteMeasure:SetWidth(2000)
    noteMeasure:Hide()
end

local function MakeButton(parent, w, text, x, y)
    local b = CreateFrame('Button', nil, parent, 'UIPanelButtonNoTooltipTemplate')
    b:SetSize(w, 22)
    b:SetPoint('TOPLEFT', parent, 'TOPLEFT', x, y)
    b:SetText(text)
    return Skinnable(b)
end

local function PlanList()
    local plans = Plans() or {}
    local out = {}
    for i = 1, #plans do
        local p = plans[i]
        local nm = p.name or string.format(L['方案%d'], i)
        local cat = 'other'
        if string.find(nm, '·升级', 1, true) then cat = 'leveling'
        elseif string.find(nm, '·PvE', 1, true) then cat = 'pve'
        elseif string.find(nm, '·PvP', 1, true) then cat = 'pvp' end
        out[#out + 1] = { label = nm, plan = p, idx = i, cat = cat }
    end
    local bl = DB().builds[NP.cls] or {}
    local bn = #bl
    if bn > MAX_MENU_ROWS then bn = MAX_MENU_ROWS end
    for i = 1, bn do
        out[#out + 1] = { label = bl[i].name, alloc = bl[i].alloc, idx = #plans + i, blIdx = i, cat = 'custom' }
    end
    return out
end

local function ApplyAlloc(alloc)
    NP.pts = { {}, {}, {} }
    if type(alloc) ~= 'table' then return end
    for t = 1, 3 do
        local src = alloc[t] or {}
        for i, v in pairs(src) do
            local nd = NodeOf(t, i)
            local r = tonumber(v) or 0
            if nd and r > 0 then
                NP.pts[t][i] = math.min(r, nd.max)
            end
        end
    end
end

local function PtsAlloc()
    local a = { {}, {}, {} }
    for t = 1, 3 do
        for i, v in pairs(NP.pts[t] or {}) do a[t][i] = v end
    end
    return a
end

PtsCopy = function(src)
    local a = { {}, {}, {} }
    if type(src) ~= 'table' then return a end
    for t = 1, 3 do
        for i, v in pairs(src[t] or {}) do a[t][i] = v end
    end
    return a
end

local function SaveSelPts()
    if NP.plan or NP.planIdx then
        NP.selPts = PtsCopy(NP.pts)
    else
        NP.selPts = nil
    end
end

local function RestoreSelPts()
    if NP.selPts then
        NP.pts = PtsCopy(NP.selPts)
        return true
    end
    return false
end

local function SyncCur()
    local c = DB().cur
    if c == NP.curSeen then return end
    NP.curSeen = c
    local pl = (type(c) == 'number') and (Plans() or {})[c] or nil
    if pl then
        NP.plan, NP.planIdx = pl, c
        NP.planVsBuild = nil
        ApplyAlloc(pl.alloc)
        NP.selPts = PtsCopy(NP.pts)
    else
        NP.plan, NP.planIdx = nil, nil
        NP.selPts = nil
    end
    NP.seqFor, NP.seqCache = nil, nil
end

local function Encode()
    local segs = { '', '', '' }
    for t = 1, 3 do
        local pts = NP.pts[t]
        local maxI = 0
        for i in pairs(pts) do if i > maxI then maxI = i end end
        local parts = {}
        for i = 1, maxI do parts[i] = tostring(pts[i] or 0) end
        while #parts > 0 and parts[#parts] == '0' do parts[#parts] = nil end
        segs[t] = table.concat(parts)
    end
    return segs[1] .. '-' .. segs[2] .. '-' .. segs[3]
end

local function Decode(str)
    local segs = { strsplit('-', tostring(str or '')) }
    local alloc = { {}, {}, {} }
    for t = 1, 3 do
        local s = tostring(segs[t] or '')
        for i = 1, #s do
            local d = tonumber(s:sub(i, i))
            if d and d > 0 then alloc[t][i] = d end
        end
    end
    return alloc
end

local function SeqFromAlloc(alloc)
    local d = Data()
    if not (alloc and d) then return nil end
    local order = {}
    for t = 1, 3 do
        local pts = 0
        for _, v in pairs(alloc[t] or {}) do pts = pts + (tonumber(v) or 0) end
        order[#order + 1] = { t = t, pts = pts }
    end
    table.sort(order, function(a, b)
        if a.pts ~= b.pts then return a.pts > b.pts end
        return a.t < b.t
    end)
    local out, stuck = {}, {}
    for _, item in ipairs(order) do
        local t = item.t
        local tree = d.trees[t]
        local nodes = tree and tree.nodes or {}
        local want, have, rowPts, left = {}, {}, {}, 0
        for i = 1, #nodes do
            want[i] = tonumber((alloc[t] or {})[i]) or 0
            have[i] = 0
            left = left + want[i]
        end
        local function above(row)
            local n = 0
            for r = 1, row - 1 do n = n + (rowPts[r] or 0) end
            return n
        end
        while left > 0 do
            local pick
            for i = 1, #nodes do
                local nd = nodes[i]
                if have[i] < want[i] and above(nd.row) >= (nd.row - 1) * 5 then
                    pick = i
                    break
                end
            end
            if not pick then break end
            have[pick] = have[pick] + 1
            rowPts[nodes[pick].row] = (rowPts[nodes[pick].row] or 0) + 1
            left = left - 1
            out[#out + 1] = { t, pick }
        end
        for i = 1, #nodes do
            for _ = have[i] + 1, want[i] do stuck[#stuck + 1] = { t, i } end
        end
    end
    table.sort(stuck, function(a, b)
        if a[1] ~= b[1] then return a[1] < b[1] end
        return a[2] < b[2]
    end)
    for i = 1, #stuck do out[#out + 1] = stuck[i] end
    return #out > 0 and out or nil
end

local function SeqOf(plan)
    if plan and plan.seq then return plan.seq end
    if plan and plan.alloc then
        if NP.seqFor == plan and NP.seqCache then return NP.seqCache end
        local s = SeqFromAlloc(plan.alloc)
        if s then
            NP.seqFor, NP.seqCache = plan, s
            return s
        end
    end
    return nil
end

local function PendingSeq(base, liveOnly)
    local seq = SeqOf(NP.plan or NP.RecPlan())
    local out = {}
    if not seq then return out end
    local need = {}
    local k = 0
    local have = (base and base.have) or NP.pts
    local baseSpent = (base and base.spent) or TotalSpent()
    local capLv = (base and base.lv) or 60
    local overview = (not liveOnly) and (NP.viewMode == 'plan' or (base and base.all) or false)
    local early, late = {}, {}
    local baseLvOff = StartLv() - 1
    for i = 1, #seq do
        local it = seq[i]
        local nd = NodeOf(it[1], it[2])
        if nd then
            local key = it[1] * 100 + it[2]
            local n = (need[key] or 0) + 1
            need[key] = n
            local cur = (have[it[1]] or {})[it[2]] or 0
            if overview or n > cur then
                k = k + 1
                local lv = baseLvOff + (overview and k or (baseSpent + k))
                local item = { t = it[1], i = it[2], nd = nd, lv = lv, target = n,
                    have = cur, over = lv > capLv, first = n == 1 }
                if overview or not item.over then
                    early[#early + 1] = item
                else
                    late[#late + 1] = item
                end
            end
        end
    end
    for i = 1, #early do out[#out + 1] = early[i] end
    for i = 1, #late do out[#out + 1] = late[i] end
    return out
end

local function BuildSpentCard()
    local T = NP.frame
    local cd = T and T.ClassCurrencyDisplay
    if not (cd and body) or spentCard then return end
    local f = CreateFrame('Frame', 'DungeonsForeverTalentSpentCard', body)
    f.__dfMine = true
    f:SetSize(158, 45)
    f:SetPoint('RIGHT', cd, 'RIGHT', 0, 0)

    local bg = f:CreateTexture(nil, 'BACKGROUND')
    bg:SetAtlas('Talents-Square-Box-c60')
    bg:SetSize(125, 45)
    bg:SetPoint('RIGHT', f, 'RIGHT', 0, 0)

    local box = CreateFrame('Frame', nil, f)
    box:SetSize(48, 36)
    box:SetPoint('RIGHT', f, 'RIGHT', -4, 0)
    box:SetFrameLevel(f:GetFrameLevel() + 1)

    spentAmount = box:CreateFontString(nil, 'OVERLAY')
    spentAmount:SetFont('Fonts\\ARKai_T.ttf', 32, '')
    spentAmount:SetTextColor(_G.DF_NS.VisualComp.RGB(0.10, 1.00, 0.10))
    spentAmount:SetPoint('CENTER')
    spentAmount:SetText('0')

    local label = f:CreateFontString(nil, 'OVERLAY')
    label:SetFont('Fonts\\ARKai_T.ttf', 15, '')
    label:SetTextColor(1, 1, 1)
    label:SetText(L['已投入天赋'])
    label:SetPoint('RIGHT', box, 'LEFT', -6, 0)

    f:Hide()
    spentCard = f
end

local function BuildNeedCard()
    local T = NP.frame
    local cd = T and T.ClassCurrencyDisplay
    if not cd or needCard then return end
    local f = CreateFrame('Frame', 'DungeonsForeverTalentNeedCard', body or _G.UIParent)
    f:SetSize(157, 45)
    f:SetPoint('RIGHT', cd, 'LEFT', -10, 0)
    f:SetFrameStrata(cd:GetFrameStrata())
    f:SetFrameLevel((cd:GetFrameLevel() or 1) + 2)

    local bg = f:CreateTexture(nil, 'BACKGROUND')
    bg:SetAtlas('Talents-Square-Box-c60')
    bg:SetSize(125, 45)
    bg:SetPoint('RIGHT', f, 'RIGHT', 0, 0)

    local label = f:CreateFontString(nil, 'OVERLAY')
    label:SetFont('Fonts\\ARKai_T.ttf', 15, '')
    label:SetTextColor(1, 1, 1)
    label:SetText(L['等级'])
    label:SetPoint('RIGHT', f, 'RIGHT', -60, 0)

    local box = CreateFrame('Frame', nil, f)
    box:SetSize(48, 36)
    box:SetPoint('RIGHT', f, 'RIGHT', -4, 0)
    box:SetFrameLevel(f:GetFrameLevel() + 1)

    needAmount = box:CreateFontString(nil, 'OVERLAY')
    needAmount:SetFont('Fonts\\ARKai_T.ttf', 32, '')
    needAmount:SetTextColor(_G.DF_NS.VisualComp.RGB(0.10, 1.00, 0.10))
    needAmount:SetPoint('CENTER')
    needAmount:SetText('0')

    f:EnableMouse(true)
    f:SetScript('OnEnter', function(self)
        TipBegin(self, 'ANCHOR_LEFT')
        GameTooltip:SetText(L['等级'], 1, 1, 1)
        _G.DF_NS.VisualComp.AddLine(GameTooltip, string.format(L['角色 %d 级起每级 1 点：需要等级 = 已投入点数 + %d'], StartLv(), StartLv() - 1), 0.9, 0.9, 0.9, true)
        GameTooltip:Show()
    end)
    f:SetScript('OnLeave', function() GameTooltip:Hide() end)

    f:Hide()
    needCard = f
end

local function CurrencyCard(on)
    local T = NP.frame
    local cd = T and T.ClassCurrencyDisplay
    if not cd then return end
    if NP.cdAlpha == nil then NP.cdAlpha = cd:GetAlpha() end
    BuildSpentCard()
    BuildNeedCard()
    pcall(cd.SetAlpha, cd, on and 0 or NP.cdAlpha)
    local spent = TotalSpent()
    if spentCard then
        spentCard:SetShown(on and true or false)
        if on and spentAmount then spentAmount:SetText(spent) end
    end
    if needCard then
        needCard:SetShown(on and spent > 0 or false)
        if on and needAmount then needAmount:SetText(StartLv() - 1 + spent) end
    end
end

local function SeqMap(pending)
    local map = { {}, {}, {} }
    for i = 1, #pending do
        local p = pending[i]
        local m = map[p.t]
        local list = m[p.i]
        if not list then
            list = {}
            m[p.i] = list
        end
        list[#list + 1] = i
    end
    return map
end

local function SeqText(list)
    if not list or #list == 0 then return nil end
    local parts = {}
    local i = 1
    while i <= #list do
        local j = i
        local same = true
        while j < #list and (list[j + 1] == list[j] + 1 or list[j + 1] == list[j]) do
            if list[j + 1] ~= list[j] then same = false end
            j = j + 1
        end
        if j > i and not same then
            parts[#parts + 1] = list[i] .. '-' .. list[j]
        else
            parts[#parts + 1] = tostring(list[i])
        end
        i = j + 1
    end
    return table.concat(parts, ',')
end

local function NativeSpellName(btn)
    local ok, sid = pcall(btn.GetSpellID, btn)
    if not ok or not sid then return nil end
    local ok2, sp = pcall(C_Spell.GetSpellInfo, sid)
    if ok2 and type(sp) == 'table' then return sp.name end
    return nil
end

local function BuildSeqMap(pending)
    if NP.seqOn == nil then NP.seqOn = DB().seqOn ~= false end
    if not NP.seqOn or not NP.cls or not (NP.plan or NP.RecPlan()) then
        NP.seqMap = nil
        NP.seqMapLive = nil
        NP.nextPending = nil
        return nil
    end
    pending = pending or PendingSeq()
    NP.seqMap = SeqMap(pending)
    local live = PendingSeq(LiveBase(true), true)
    NP.seqMapLive = SeqMap(live)
    local first = live[1]
    NP.nextPending = first and { t = first.t, i = first.i } or nil
    return NP.seqMap
end

local function SeqLayer()
    local PF = _G.PlayerSpellsFrame
    local TF = PF and PF.TalentsFrame
    if not TF then return nil end
    local L = NP.seqLayer
    if L then return L end
    L = CreateFrame('Frame', nil, _G.UIParent)
    L:SetAllPoints(TF)
    local layS, layL = Layer()
    L:SetFrameStrata(layS)
    L:SetFrameLevel(layL + 2)
    NP.seqLayer = L
    return L
end

local function SeqBadge(btn)
    local L = SeqLayer()
    if not L then return nil, nil end
    local fs, bg = btn.__dfSeq, btn.__dfSeqBg
    if fs and fs:GetParent() == L then return fs, bg end
    if fs then
        fs:Hide()
        bg:Hide()
    end
    bg = L:CreateTexture(nil, 'OVERLAY')
    bg:SetColorTexture(0, 0, 0, 0.72)
    bg:SetSize(26, 12)
    bg:SetPoint('BOTTOM', btn, 'TOP', 0, 2)
    fs = L:CreateFontString(nil, 'OVERLAY')
    local font = (GameFontNormalSmall and GameFontNormalSmall:GetFont()) or STANDARD_TEXT_FONT
    fs:SetFont(font, 10, 'OUTLINE')
    fs:SetPoint('CENTER', bg, 'CENTER', 0, 0)
    fs:SetTextColor(_G.DF_NS.VisualComp.RGB(0.55, 0.95, 0.55))
    fs:Hide()
    bg:Hide()
    btn.__dfSeq, btn.__dfSeqBg = fs, bg
    return fs, bg
end

function NP.SeqGlow(btn)
    local lay = SeqLayer()
    if not lay then return nil end
    local tx, ag = btn.__dfGlow, btn.__dfGlowAg
    if tx and tx:GetParent() == lay then return tx, ag end
    tx = lay:CreateTexture(nil, 'OVERLAY')
    if tx.SetAtlas then tx:SetAtlas('talents-node-square-greenglow', false) end
    local w = (btn.GetWidth and btn:GetWidth()) or 40
    if type(w) ~= 'number' or w <= 0 then w = 40 end
    tx:SetSize(w * 2.1, w * 2.1)
    tx:SetPoint('CENTER', btn, 'CENTER', 0, 0)
    tx:SetBlendMode('ADD')
    tx:SetAlpha(0)
    ag = tx:CreateAnimationGroup()
    ag:SetLooping('BOUNCE')
    local a = ag:CreateAnimation('Alpha')
    a:SetFromAlpha(0.30)
    a:SetToAlpha(0.95)
    a:SetDuration(1.4)
    a:SetSmoothing('IN_OUT')
    btn.__dfGlow, btn.__dfGlowAg = tx, ag
    return tx, ag
end

function NP.SeqGlowStop()
    local b = NP.glowBtn
    if not b then return end
    if b.__dfGlowAg then b.__dfGlowAg:Stop() end
    if b.__dfGlow then b.__dfGlow:SetAlpha(0) end
    NP.glowBtn = nil
end

function NP.SeqGlowTo(btn)
    if NP.glowBtn == btn then return end
    NP.SeqGlowStop()
    if not btn then return end
    local tx, ag = NP.SeqGlow(btn)
    if tx then tx:SetAlpha(0.30) end
    if ag then ag:Play() end
    NP.glowBtn = btn
end

local function RefreshNativeSeq()
    local PF = _G.PlayerSpellsFrame
    local TF = PF and PF.TalentsFrame
    local map = TF and TF.nodeIDToButton
    local byName = NP.byName
    if not (map and byName) then
        NP.SeqGlowStop()
        return
    end
    local nos = NP.seqMapLive
    local L = SeqLayer()
    if L then
        local T = NP.frame
        local mine = Mine()
        local tfOn = (T and T.IsShown and T:IsShown()) and true or false
        L:SetShown(not mine and tfOn)
        local _, layL = Layer()
        local peak = (layL or 100) + 2
        for _, btn in pairs(map) do
            local lv = btn:GetFrameLevel()
            if lv and lv + 10 > peak then peak = lv + 10 end
        end
        if L:GetFrameLevel() ~= peak then L:SetFrameLevel(peak) end
    end
    local nextBtn
    local nxt = NP.nextPending
    for _, btn in pairs(map) do
        local fs, bg = SeqBadge(btn)
        local txt, list
        if nos and fs then
            local pos = byName[NativeSpellName(btn) or '']
            if pos then
                list = nos[pos.t] and nos[pos.t][pos.i]
                if list and #list > 0 then txt = SeqText(list) end
                if nxt and pos.t == nxt.t and pos.i == nxt.i then nextBtn = btn end
            end
        end
        if txt then
            fs:SetText(txt)
            bg:SetWidth(math.max(20, fs:GetStringWidth() + 6))
            fs:Show()
            bg:Show()
            if list and list[1] == 1 then nextBtn = btn end
        elseif fs then
            fs:Hide()
            bg:Hide()
        end
    end
    if Mine() then nextBtn = nil end
    NP.SeqGlowTo(nextBtn)
end

function NP.RefreshNativeSeq()
    RefreshNativeSeq()
end

local function HookNativeTalents()
    if InCombat() then return false end
    RefreshNativeSeq()
    return true
end

local function NativeSeqWatch()
    if NP.seqWatch then return end
    local f = CreateFrame('Frame')
    NP.seqWatch = f
    local acc, tries = 0, 0
    f:SetScript('OnUpdate', function(self, dt)
        if InCombat() then
            acc = 0
            return
        end
        acc = acc + (dt or 0)
        if acc < 0.3 then return end
        acc = 0
        tries = tries + 1
        if HookNativeTalents() or tries > 60 then
            NP.seqWatch = nil
            self:SetScript('OnUpdate', nil)
        end
    end)
end

local function LiveCached()
    local now = (GetTime and GetTime()) or 0
    local c = NP.liveCache
    if c and (now - c.at) < 1.0 then return c.read end
    if InCombat() then return c and c.read or nil end
    local read = NP.LiveRead and NP.LiveRead() or nil
    NP.liveCache = { at = now, read = read }
    return read
end

LiveBase = function(force)
    if not force and NP.viewMode == 'plan' then return nil end
    local read = LiveCached()
    if not read then return nil end
    local c = NP.liveBaseCache
    if c and c.read == read then return c.base end
    local d = Data()
    local have = { {}, {}, {} }
    for t = 1, 3 do
        local list = d and d.trees[t] and d.trees[t].nodes or {}
        for i = 1, #list do
            local live = read.byName[list[i].n]
            if live and (live.rank or 0) > 0 then
                have[t][i] = live.rank
            end
        end
    end
    local base = {
        have = have,
        spent = read.spent or 0,
        lv = (UnitLevel and UnitLevel('player')) or 60,
    }
    NP.liveBaseCache = { read = read, base = base }
    return base
end

local function OutOfPlan()
    local alloc = NP.plan and NP.plan.alloc
    if not alloc then return {} end
    local read = LiveCached()
    if not read then return {} end
    local d = Data()
    local out = {}
    for t = 1, 3 do
        local tree = d and d.trees[t]
        local list = tree and tree.nodes or {}
        for i = 1, #list do
            local nd = list[i]
            local live = read.byName[nd.n]
            local have = (live and live.rank) or 0
            local want = tonumber((alloc[t] or {})[i]) or 0
            if have > want then
                out[#out + 1] = { t = t, i = i, nd = nd, extra = have - want }
            end
        end
    end
    return out
end

local function SpellAvail()
    local lv = (UnitLevel and UnitLevel('player')) or 0
    local c = NP.spellAvail
    if c and c.lv == lv then return c.list end
    local st = ns.SpellTraining
    local groups = st and st.Rows and st.Rows()
    local list = (groups and groups.available) or {}
    NP.spellAvail = { lv = lv, list = list }
    return list
end

local noteTextPool, noteTalentPool = {}, {}
local noteGlowLayer, noteGlowTx

local function NoteGlowLayer()
    if not noteGlowLayer then
        noteGlowLayer = CreateFrame('Frame', nil, body)
        noteGlowLayer:SetAllPoints(body)
        noteGlowLayer:SetFrameLevel(body:GetFrameLevel() + 9)
    end
    return noteGlowLayer
end

local function NoteTalentMap()
    local d = Data()
    if not d then return nil end
    if NP.noteMapCls == NP.cls and NP.noteMap then return NP.noteMap end
    local map = {}
    for t = 1, 3 do
        local tr = d.trees[t]
        local list = tr and tr.nodes
        if list then
            for i = 1, #list do
                local nd = list[i]
                if nd and nd.n and nd.n ~= '' and map[nd.n] == nil then
                    map[nd.n] = { t = t, i = i, nd = nd }
                end
            end
        end
    end
    NP.noteMap, NP.noteMapCls = map, NP.cls
    return map
end

local NOTE_PUNCT = { '，', '、', '；', '。', '：', '！', '？', ',', '.', ';', ':', '!', '?', ' ' }

local function ChunkText(s)
    local out = {}
    local pos = 1
    while pos <= #s do
        local best
        for _, p in ipairs(NOTE_PUNCT) do
            local a = string.find(s, p, pos, true)
            if a and (not best or a < best) then best = a end
        end
        if not best then
            out[#out + 1] = s:sub(pos)
            break
        end
        local plen = 1
        for _, p in ipairs(NOTE_PUNCT) do
            if s:sub(best, best + #p - 1) == p then plen = #p; break end
        end
        out[#out + 1] = s:sub(pos, best + plen - 1)
        pos = best + plen
    end
    return out
end

local function ParseNote(str)
    local out = {}
    local map = NoteTalentMap()
    local pos = 1
    while pos <= #str do
        local a, b = str:find('{{', pos, true)
        if not a then
            out[#out + 1] = { kind = 'text', text = str:sub(pos) }
            break
        end
        if a > pos then out[#out + 1] = { kind = 'text', text = str:sub(pos, a - 1) } end
        local c, d = str:find('}}', b + 1, true)
        if not c then
            out[#out + 1] = { kind = 'text', text = str:sub(a) }
            break
        end
        local nm = str:sub(b + 1, c - 1)
        local hit = map and map[nm]
        if hit then
            out[#out + 1] = { kind = 'talent', name = nm, t = hit.t, i = hit.i, nd = hit.nd }
        else
            out[#out + 1] = { kind = 'text', text = nm }
        end
        pos = d + 1
    end
    return out
end

local function NoteGlow(t, i, on)
    local b = nodes[t] and nodes[t][i]
    if on and b then
        local lay = NoteGlowLayer()
        if not noteGlowTx then
            noteGlowTx = lay:CreateTexture(nil, 'OVERLAY')
            if noteGlowTx.SetAtlas then noteGlowTx:SetAtlas('talents-node-square-greenglow', false) end
            noteGlowTx:SetBlendMode('ADD')
            noteGlowTx:SetAlpha(0.9)
        end
        local w = (b.GetWidth and b:GetWidth()) or NODE_SIZE
        if type(w) ~= 'number' or w <= 0 then w = NODE_SIZE end
        noteGlowTx:SetSize(w * 2.1, w * 2.1)
        noteGlowTx:ClearAllPoints()
        noteGlowTx:SetPoint('CENTER', b, 'CENTER', 0, 0)
        noteGlowTx:Show()
    elseif noteGlowTx then
        noteGlowTx:Hide()
    end
end

local function RebuildNote(str)
    if not noteMeasure then return end
    local items = {}
    for _, seg in ipairs(ParseNote(str or '')) do
        if seg.kind == 'text' then
            for _, piece in ipairs(ChunkText(seg.text)) do
                items[#items + 1] = { kind = 'text', text = piece }
            end
        else
            items[#items + 1] = seg
        end
    end
    local baseX = 0
    local topY = 0
    local maxW = LIST_W
    local lineH = 17
    local x, y = 0, 0
    local ti, ki = 0, 0
    local function measure(s)
        noteMeasure:SetText(s)
        return noteMeasure:GetStringWidth() or 0
    end
    for _, it in ipairs(items) do
        if it.kind == 'text' then
            if it.text ~= '' then
                local w = measure(it.text)
                if x > 0 and x + w > maxW then x = 0; y = y + lineH end
                ti = ti + 1
                local fs = noteTextPool[ti]
                if not fs then
                    fs = NewText(noteChild, 13, 0.86, 0.90, 0.96, 'LEFT')
                    noteTextPool[ti] = fs
                end
                fs:ClearAllPoints()
                fs:SetPoint('TOPLEFT', noteChild, 'TOPLEFT', baseX + x, -(topY + y))
                fs:SetText(it.text)
                fs:Show()
                x = x + w
            end
        else
            local w = 16 + 3 + measure(it.name)
            if x > 0 and x + w > maxW then x = 0; y = y + lineH end
            ki = ki + 1
            local b = noteTalentPool[ki]
            if not b then
                b = CreateFrame('Button', nil, noteChild)
                b:SetHeight(lineH)
                local ic = b:CreateTexture(nil, 'ARTWORK')
                ic:SetSize(14, 14)
                ic:SetPoint('LEFT', b, 'LEFT', 0, 0)
                ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                b.ic = ic
                local fs = NewText(b, 13, 1, 0.86, 0.35, 'LEFT')
                fs:SetPoint('LEFT', b, 'LEFT', 17, 0)
                b.fs = fs
                b:SetScript('OnEnter', function(self)
                    local d = Data()
                    local tr = d and d.trees[self.t]
                    local rk = (NP.pts and NP.pts[self.t] and NP.pts[self.t][self.i]) or 0
                    if ns.TalentTip then
                        ns.TalentTip(self, self.nd, rk, tr and tr.name)
                    else
                        GameTooltip:SetOwner(self, 'ANCHOR_RIGHT')
                        GameTooltip:SetText(self.nd and self.nd.n or '')
                        GameTooltip:Show()
                    end
                    NoteGlow(self.t, self.i, true)
                end)
                b:SetScript('OnLeave', function(self)
                    GameTooltip:Hide()
                    NoteGlow(self.t, self.i, false)
                end)
                b:EnableMouseWheel(true)
                b:SetScript('OnMouseWheel', function(_, delta)
                    if noteScroll and noteChild then
                        local mx = math.max(0, (noteChild:GetHeight() or 0) - (noteScroll:GetHeight() or 0))
                        noteScroll:SetVerticalScroll(math.max(0, math.min(mx, (noteScroll:GetVerticalScroll() or 0) - delta * 40)))
                    end
                end)
                noteTalentPool[ki] = b
            end
            b:ClearAllPoints()
            b:SetPoint('TOPLEFT', noteChild, 'TOPLEFT', baseX + x, -(topY + y))
            b:SetWidth(w)
            b.t, b.i, b.nd = it.t, it.i, it.nd
            b.ic:SetTexture('Interface\\Icons\\' .. tostring(it.nd and it.nd.icon or 'INV_Misc_QuestionMark'))
            b.fs:SetText(it.name)
            b:Show()
            x = x + w + 2
        end
    end
    for k = ti + 1, #noteTextPool do noteTextPool[k]:Hide() end
    for k = ki + 1, #noteTalentPool do noteTalentPool[k]:Hide() end
    if noteChild then noteChild:SetHeight(math.max(1, y + lineH)) end
    if noteScroll and NP.noteShownPlan ~= NP.plan then
        noteScroll:SetVerticalScroll(0)
        NP.noteShownPlan = NP.plan
    end
end

local function UpdateLists(pending)
    local base = LiveBase()
    if not pending then pending = PendingSeq(base) end
    local oop = base and OutOfPlan() or {}
    local shownRows = 0
    for i = 1, #oop do
        if shownRows >= #planRows then break end
        shownRows = shownRows + 1
        local row = planRows[shownRows]
        local it = oop[i]
        if row.seq then row.seq:SetText('◇') end
        row.ic:SetTexture('Interface\\Icons\\' .. tostring(it.nd.icon))
        row.ic:SetDesaturated(true)
        row.lv:SetText('')
        row.nm:SetText(it.nd.n)
        row.rk:SetText(string.format(L['方案外 ×%d'], it.extra))
        row.rk:SetTextColor(_G.DF_NS.VisualComp.RGB(1.00, 0.62, 0.32))
        row.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(1.00, 0.82, 0.45))
        row:Show()
    end
    local seqNo = 0
    for i = 1, #pending do
        if shownRows >= #planRows then break end
        shownRows = shownRows + 1
        seqNo = seqNo + 1
        local row = planRows[shownRows]
        local p = pending[i]
        if row.seq then row.seq:SetText(tostring(seqNo)) end
        row.ic:SetDesaturated(false)
        row.ic:SetTexture('Interface\\Icons\\' .. tostring(p.nd.icon))
        if NP.viewMode == 'plan' or p.over then
            row.lv:SetText(tostring(p.lv))
        else
            row.lv:SetText('')
        end
        row.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(0.92, 0.92, 0.92))
        row.nm:SetText(p.nd.n)
        row.rk:SetTextColor(1, 1, 1)
        if p.over then
            row.rk:SetText(L['点不够'])
        else
            row.rk:SetText(p.have .. '/' .. p.nd.max)
        end
        row:Show()
    end
    if shownRows == 0 and (not NP.plan or NP.viewMode ~= 'plan') then
        local row = planRows[1]
        if row.seq then row.seq:SetText('') end
        row.ic:SetTexture('')
        row.ic:SetDesaturated(false)
        row.lv:SetText('')
        row.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(0.55, 0.58, 0.62))
        row.nm:SetText(NP.plan and L['与当前方案一致'] or L['未选择方案'])
        row.rk:SetTextColor(_G.DF_NS.VisualComp.RGB(0.55, 0.58, 0.62))
        row.rk:SetText('')
        row:Show()
        shownRows = 1
    end
    for i = shownRows + 1, #planRows do planRows[i]:Hide() end
    if planChild then planChild:SetHeight(math.max(1, shownRows * LIST_STEP)) end
    if planTitle then
        planTitle:SetText(PlanName())
    end
    if viewBtn then viewBtn:SetText(NP.viewMode == 'plan' and L['总览'] or L['实时']) end

    if skillTitle then skillTitle:SetText('方案说明') end
    local np = NP.plan
    local note = np and np.note
    if type(note) ~= 'string' or note == '' then
        note = np and '该方案暂无说明' or '选择方案后在此显示说明'
    end
    RebuildNote(note)
end

function NP.SyncPlan()
    if not body then return end
    NP.liveCache = nil
    NP.liveBaseCache = nil
    local pending = PendingSeq(LiveBase())
    BuildSeqMap(pending)
    UpdateLists(pending)
    HookNativeTalents()
end

Refresh = function()
    if not body then return end
    SyncCur()
    SyncPlanTag()
    NP.SyncPlan()
    local unspent = MaxPoints() - TotalSpent()
    local smap = NP.seqMap
    for t = 1, 3 do
        local d = Data()
        local tree = d and d.trees[t]
        local above = RowAbove(t)
        if headers[t] then
            headers[t].Name:SetText(tree and tree.name or '')
            headers[t].Text:SetText(TreeSpent(t))
            headers[t].Icon:SetTexture('Interface\\Icons\\' .. tostring(tree and tree.icon or 'INV_Misc_QuestionMark'))
        end
        local list = nodes[t] or {}
        for i = 1, #list do
            local b = list[i]
            if b then
                local p = (NP.pts[t] or {})[i] or 0
                local gate = GateOK(t, b.nd.row, above) and LinkOK(t, i)
                local state
                if not gate then
                    state = 'locked'
                elseif p >= b.nd.max then
                    state = 'max'
                elseif unspent > 0 then
                    state = 'selectable'
                elseif p > 0 then
                    state = 'normal'
                else
                    state = 'locked'
                end
                nodeStates[t][i] = state
                if p > 0 then
                    b.rank:SetText(p)
                    b.rank:Show()
                else
                    b.rank:Hide()
                end
                if state == 'selectable' then
                    b.rank:SetTextColor(_G.DF_NS.VisualComp.RGB(0.10, 1.00, 0.10))
                    b.ring:SetAtlas(NODE_ART.available)
                elseif state == 'locked' then
                    b.rank:SetTextColor(_G.DF_NS.VisualComp.RGB(0.50, 0.50, 0.50))
                    b.ring:SetAtlas(NODE_ART.locked)
                else
                    b.rank:SetTextColor(_G.DF_NS.VisualComp.RGB(1.00, 0.82, 0.00))
                    b.ring:SetAtlas(NODE_ART.learned)
                end
                b.icon:SetDesaturated(state == 'locked')
                b.plus:SetShown(state == 'selectable' and p < b.nd.max)
                if b.badge and b.badgeBg then
                    local txt = smap and smap[t] and smap[t][i] and SeqText(smap[t][i])
                    if txt then
                        b.badge:SetText(txt)
                        b.badgeBg:SetWidth(math.max(20, b.badge:GetStringWidth() + 6))
                        b.badge:Show()
                        b.badgeBg:Show()
                    else
                        b.badge:Hide()
                        b.badgeBg:Hide()
                    end
                end
            end
        end
    end
    UpdateEdgeStates()
    CurrencyCard(true)
    SaveSim()
end
local function LiveRead()
    if type(CT) ~= 'table' or type(Traits) ~= 'table' then return nil end
    local ok, configID = pcall(CT.GetActiveConfigID)
    if not ok or not configID then return nil end
    local ok2, ci = pcall(Traits.GetConfigInfo, configID)
    if not ok2 or type(ci) ~= 'table' or not ci.treeIDs or not ci.treeIDs[1] then return nil end
    local ok3, list = pcall(Traits.GetTreeNodes, ci.treeIDs[1])
    if not ok3 or type(list) ~= 'table' or #list == 0 then return nil end
    local byName, spent = {}, 0
    for _, nodeID in ipairs(list) do
        local ok4, n = pcall(Traits.GetNodeInfo, configID, nodeID)
        if ok4 and type(n) == 'table' then
            spent = spent + (tonumber(n.ranksPurchased) or 0)
            local eid = n.entryIDs and n.entryIDs[1]
            if eid then
                local ok5, entry = pcall(Traits.GetEntryInfo, configID, eid)
                if ok5 and type(entry) == 'table' and entry.definitionID then
                    local ok6, def = pcall(Traits.GetDefinitionInfo, entry.definitionID)
                    if ok6 and type(def) == 'table' then
                        local name = def.overrideName
                        if not name and def.spellID and C_Spell and C_Spell.GetSpellInfo then
                            local ok7, sp = pcall(C_Spell.GetSpellInfo, def.spellID)
                            if ok7 and type(sp) == 'table' then name = sp.name end
                        end
                        if name and not byName[name] then
                            byName[name] = { id = nodeID, rank = tonumber(n.ranksPurchased) or 0 }
                        end
                    end
                end
            end
        end
    end
    return { configID = configID, byName = byName, spent = spent }
end

NP.LiveRead = LiveRead

local function SeedFromRead(read)
    if not read then return false end
    local d = Data()
    if not d then return false end
    NP.pts = { {}, {}, {} }
    for t = 1, 3 do
        local list = d.trees[t].nodes
        for i = 1, #list do
            local live = read.byName[list[i].n]
            if live and live.rank > 0 then
                NP.pts[t][i] = live.rank
            end
        end
    end
    return true
end

function NP.ResetSim()
    NP.pts = { {}, {}, {} }
    NP.seeded = true
    if NP.plan and not NP.planVsBuild then NP.planVsBuild = NP.plan end
    NP.selPts = NP.plan and PtsCopy(NP.pts) or nil
    Refresh()
end

function NP.SyncFromLive()
    if RestoreSelPts() then return true end
    return SeedFromRead(LiveRead())
end

local function DoApply(read, queue, cap)
    if InCombat() then
        print((_G.DF_NS.VisualComp.Code("46bf72") .. '[天赋]|r ') .. L['战斗中无法更改天赋'])
        return
    end
    local purchased, failed = 0, nil
    for _, it in ipairs(queue) do
        if purchased >= cap then break end
        local live = read.byName[it.nd.n]
        if live then
            local left = it.want - live.rank
            for _ = 1, left do
                if purchased >= cap then break end
                local ok, r = pcall(Traits.PurchaseRank, read.configID, live.id)
                if not ok or r == false then
                    failed = it.nd.n
                    break
                end
                purchased = purchased + 1
            end
        end
        if failed then break end
    end
    if failed then
        pcall(Traits.RollbackConfig, read.configID)
        print((_G.DF_NS.VisualComp.Code("ff5040") .. '[天赋]|r ') .. string.format(L['学习 %s 失败（已回滚）'], failed))
        return
    end
    local ok, r = pcall(Traits.CommitConfig, read.configID)
    if not ok or r == false then
        pcall(Traits.RollbackConfig, read.configID)
        print((_G.DF_NS.VisualComp.Code("ff5040") .. '[天赋]|r ') .. L['提交失败（已回滚）'])
        return
    end
    print((_G.DF_NS.VisualComp.Code("46bf72") .. '[天赋]|r ') .. string.format(L['已应用到角色，本次 %d 点'], purchased))
    NP.SyncFromLive()
    Refresh()
end

function NP.ApplyLive()
    if InCombat() then
        print((_G.DF_NS.VisualComp.Code("46bf72") .. '[天赋]|r ') .. L['战斗中无法更改天赋'])
        return
    end
    local read = LiveRead()
    if not read then
        print((_G.DF_NS.VisualComp.Code("46bf72") .. '[天赋]|r ') .. L['拿不到角色天赋配置（先打开一次游戏内天赋界面）'])
        return
    end
    local queue, planned = {}, 0
    local seq = SeqOf(NP.plan)
    local seen = {}
    if seq then
        for _, it in ipairs(seq) do
            local nd = NodeOf(it[1], it[2])
            local key = nd and (it[1] .. ':' .. it[2])
            if nd and key and not seen[key] then
                seen[key] = true
                local want = (NP.pts[it[1]] or {})[it[2]] or 0
                local live = read.byName[nd.n]
                local have = live and live.rank or 0
                if want > have then
                    queue[#queue + 1] = { nd = nd, want = want }
                    planned = planned + (want - have)
                end
            end
        end
    end
    for t = 1, 3 do
        local d = Data()
        local list = d and d.trees[t].nodes or {}
        for i = 1, #list do
            local key = t .. ':' .. i
            if not seen[key] then
                seen[key] = true
                local want = (NP.pts[t] or {})[i] or 0
                local live = read.byName[list[i].n]
                local have = live and live.rank or 0
                if want > have then
                    queue[#queue + 1] = { nd = list[i], want = want }
                    planned = planned + (want - have)
                end
            end
        end
    end
    if planned <= 0 then
        print((_G.DF_NS.VisualComp.Code("46bf72") .. '[天赋]|r ') .. L['当前方案与角色天赋一致，没有需要学习的点'])
        return
    end
    local cap = LivePoints() - read.spent
    if cap <= 0 then
        print((_G.DF_NS.VisualComp.Code("46bf72") .. '[天赋]|r ') .. L['当前没有可用的天赋点'])
        return
    end
    local n = math.min(planned, cap)
    local msg = string.format(L['将向角色学习 %d 点天赋（可用 %d / 计划 %d）。'], n, cap, planned)
    if n < planned then
        msg = msg .. '\n' .. string.format(L['其余 %d 点需升级后再点「一键加点」。'], planned - n)
    end
    StaticPopupDialogs['DF_TALENT_SIM_APPLY'] = {
        text = msg,
        button1 = L['确定'],
        button2 = L['取消'],
        OnShow = function(self)
            if ns.SkinPopupFont then ns.SkinPopupFont(self) end
        end,
        OnAccept = function() DoApply(read, queue, n) end,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        preferredIndex = 3,
    }
    StaticPopup_Show('DF_TALENT_SIM_APPLY')
end

local function PlanTabHighlight(btn, on)
    if not btn then return end
    local fs = btn.GetFontString and btn:GetFontString()
    if fs then
        if on then fs:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0.2))
        else fs:SetTextColor(_G.DF_NS.VisualComp.RGB(0.72, 0.76, 0.82)) end
    end
    if btn.__dfBg then
        if on then btn.__dfBg:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.45, 0.37, 0.13, 0.9))
        else btn.__dfBg:SetColorTexture(_G.DF_NS.VisualComp.RGB(euiBG[1], euiBG[2], euiBG[3], euiBG[4])) end
    end
end

ShowPlanMenu = function(anchor)
    local menu = MenuUtil and MenuUtil.CreateContextMenu and nil
    local rows = PlanList()
    NP.planMenuAnchor = anchor
    if NP.planMenu then NP.planMenu:Hide() end
    local hasCat = { leveling = false, pve = false, pvp = false, custom = false }
    for i = 1, #rows do
        local c = rows[i].cat
        if hasCat[c] ~= nil then hasCat[c] = true end
    end
    local tabs = { { key = 'all', text = L['全部'] } }
    if hasCat.leveling then tabs[#tabs + 1] = { key = 'leveling', text = L['升级'] } end
    if hasCat.pve then tabs[#tabs + 1] = { key = 'pve', text = 'PvE' } end
    if hasCat.pvp then tabs[#tabs + 1] = { key = 'pvp', text = 'PvP' } end
    if hasCat.custom then tabs[#tabs + 1] = { key = 'custom', text = L['自定义'] } end
    local cat = DB().planCat or 'all'
    local valid = false
    for i = 1, #tabs do
        if tabs[i].key == cat then valid = true break end
    end
    if not valid then cat = 'all' end
    DB().planCat = cat
    local view = {}
    for i = 1, #rows do
        if cat == 'all' or rows[i].cat == cat then view[#view + 1] = rows[i] end
    end
    local TAB_TOP, TAB_H, TAB_GAP, TAB_W = 4, 22, 4, 50
    local ROW_TOP = TAB_TOP + TAB_H + 6
    rows = view
    local f = CreateFrame('Frame', 'DungeonsForeverTalentPlanMenu', UIParent, 'BackdropTemplate')
    f:SetSize(352, ROW_TOP + (#rows + 1) * 24 + 6)
    f:SetPoint('TOPLEFT', anchor, 'BOTTOMLEFT', 0, -2)
    f:SetFrameStrata('FULLSCREEN_DIALOG')
    f:SetFrameLevel(200)
    f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    f:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.05, 0.05, 0.06, 0.96))
    f:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(0.7, 0.6, 0.3, 1))
    local tx = 6
    for i = 1, #tabs do
        local tb = MakeButton(f, TAB_W, tabs[i].text, tx, -TAB_TOP)
        local tfs = tb:GetFontString()
        if tfs then tfs:SetFont(ns.FONT, 12, '') end
        PlanTabHighlight(tb, tabs[i].key == cat)
        local cc = tabs[i].key
        tb:SetScript('OnClick', function()
            if DB().planCat ~= cc then
                DB().planCat = cc
                if NP.planMenu and NP.planMenuAnchor then ShowPlanMenu(NP.planMenuAnchor) end
            end
        end)
        tx = tx + TAB_W + TAB_GAP
    end

    local catcher = CreateFrame('Frame', nil, UIParent)
    catcher:SetAllPoints(UIParent)
    catcher:SetFrameStrata('FULLSCREEN_DIALOG')
    catcher:SetFrameLevel(199)
    catcher:EnableMouse(true)
    catcher:SetScript('OnMouseDown', function() f:Hide() end)
    NP.planCatcher = catcher
    local d = Data()
    for i = 1, #rows do
        local r = CreateFrame('Button', nil, f)
        r:SetSize(340, 24)
        r:SetPoint('TOPLEFT', f, 'TOPLEFT', 6, -(ROW_TOP + (i - 1) * 24))
        r:SetHighlightTexture(WHITE, 'ADD')
        local hl = r:GetHighlightTexture()
        hl:SetVertexColor(1, 1, 1, 0.1)
        local fs = NewText(r, 14, 0.92, 0.92, 0.92, 'LEFT')
        fs:SetPoint('LEFT', r, 'LEFT', 22, 0)
        fs:SetWidth(92)
        fs:SetJustifyH('LEFT')
        fs:SetWordWrap(false)
        fs:SetText(rows[i].label)
        local rawAlloc = rows[i].alloc or (rows[i].plan and rows[i].plan.alloc)
        local alloc = rawAlloc or {}
        if rawAlloc then
            local bi, best = 1, -1
            for t = 1, 3 do
                local s = 0
                for _, v in pairs(alloc[t] or {}) do s = s + (tonumber(v) or 0) end
                if s > best then best = s bi = t end
            end
            local specIdx = bi
            if string.upper(NP.cls or '') == 'DRUID' and bi == 3 then specIdx = 4 end
            local specs = ns.ClassTier and ns.ClassTier.specs and ns.ClassTier.specs[string.upper(NP.cls or '')]
            local sp = specs and specs[specIdx]
            local iconPath = sp and sp.icon
            if not iconPath then
                local tree = d and d.trees and d.trees[bi]
                if tree and tree.icon then iconPath = 'Interface\\Icons\\' .. tostring(tree.icon) end
            end
            if iconPath then
                local ic = r:CreateTexture(nil, 'ARTWORK')
                ic:SetSize(16, 16)
                ic:SetPoint('LEFT', r, 'LEFT', 3, 0)
                ic:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                ic:SetTexture(iconPath)
            end
        end
        local total, x = 0, 120
        for t = 1, 3 do
            local tree = d and d.trees[t]
            local pts = 0
            for _, v in pairs(alloc[t] or {}) do pts = pts + v end
            total = total + pts
            if tree then
                local ic = r:CreateTexture(nil, 'ARTWORK')
                ic:SetSize(14, 14)
                ic:SetPoint('LEFT', r, 'LEFT', x, 0)
                ic:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                ic:SetTexture('Interface\\Icons\\' .. tostring(tree.icon))
                local pv = NewText(r, 14, 1, 0.82, 0, 'LEFT')
                pv:SetPoint('LEFT', r, 'LEFT', x + 16, 0)
                pv:SetText(pts)
            end
            if t < 3 then
                local sl = NewText(r, 14, 0.62, 0.68, 0.78, 'LEFT')
                sl:SetPoint('LEFT', r, 'LEFT', x + 30, 0)
                sl:SetText('/')
            end
            x = x + 40
        end
        local lv = NewText(r, 14, 0.62, 0.68, 0.78, 'RIGHT')
        lv:SetPoint('RIGHT', r, 'RIGHT', -2, 0)
        lv:SetText(string.format(L['需要等级 %d'], total + StartLv() - 1))
        if rows[i].blIdx then
            local bi = rows[i].blIdx
            local ren = CreateFrame('Button', nil, r)
            ren:SetSize(18, 18)
            ren:SetPoint('TOPLEFT', r, 'TOPLEFT', 80, -3)
            ren:SetText('改')
            local rt = ren:GetFontString()
            if rt then
                rt:SetFont(ns.FONT, 11, '')
                rt:SetTextColor(_G.DF_NS.VisualComp.RGB(0.6, 0.8, 1, 1))
            end
            ren:SetHighlightTexture(WHITE, 'ADD')
            local rhl = ren:GetHighlightTexture()
            if rhl then rhl:SetVertexColor(1, 1, 1, 0.12) end
            ren:SetScript('OnClick', function()
                StaticPopupDialogs['DF_TALENT_SIM_REN'] = {
                    text = L['输入新的方案名'],
                    button1 = L['确定'],
                    button2 = L['取消'],
                    hasEditBox = true,
                    editBoxWidth = 260,
                    maxLetters = 24,
                    OnShow = function(self)
                        if ns.SkinPopupFont then ns.SkinPopupFont(self) end
                        local e = self.EditBox or self.editBox
                        if e then
                            e:SetText(rows[i].label)
                            e:HighlightText()
                            e:SetFocus()
                        end
                    end,
                    OnAccept = function(self)
                        local e = self.EditBox or self.editBox
                        local nm = e and e:GetText() or ''
                        nm = nm and nm:gsub('^%s+', ''):gsub('%s+$', '') or ''
                        if nm ~= '' then
                            local list = DB().builds[NP.cls]
                            if list and list[bi] then list[bi].name = nm end
                            if NP.planMenu and NP.planMenuAnchor then ShowPlanMenu(NP.planMenuAnchor) end
                        end
                    end,
                    EditBoxOnEnterPressed = function(self)
                        local p = self:GetParent()
                        if p.button1 then p.button1:Click() end
                    end,
                    EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
                    timeout = 0,
                    whileDead = true,
                    hideOnEscape = true,
                    preferredIndex = 3,
                }
                StaticPopup_Show('DF_TALENT_SIM_REN')
            end)
            local del = CreateFrame('Button', nil, r)
            del:SetSize(18, 18)
            del:SetPoint('TOPLEFT', r, 'TOPLEFT', 98, -3)
            del:SetText('X')
            local dt = del:GetFontString()
            if dt then
                dt:SetFont(ns.FONT, 11, '')
                dt:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.4, 0.35, 1))
            end
            del:SetHighlightTexture(WHITE, 'ADD')
            local dhl = del:GetHighlightTexture()
            if dhl then dhl:SetVertexColor(1, 1, 1, 0.12) end
            del:SetScript('OnClick', function()
                StaticPopupDialogs['DF_TALENT_SIM_DEL'] = {
                    text = string.format(L['删除方案「%s」？'], rows[i].label),
                    button1 = L['确定'],
                    button2 = L['取消'],
                    OnShow = function(self)
                        if ns.SkinPopupFont then ns.SkinPopupFont(self) end
                    end,
                    OnAccept = function()
                        local list = DB().builds[NP.cls]
                        if list and list[bi] then table.remove(list, bi) end
                        if NP.planMenu and NP.planMenuAnchor then ShowPlanMenu(NP.planMenuAnchor) end
                        Refresh()
                    end,
                    timeout = 0,
                    whileDead = true,
                    hideOnEscape = true,
                    preferredIndex = 3,
                }
                StaticPopup_Show('DF_TALENT_SIM_DEL')
            end)
        end
        r:SetScript('OnClick', function()
            NP.plan = rows[i].plan or { name = rows[i].label, alloc = alloc }
            NP.planIdx = rows[i].idx
            NP.planVsBuild = nil
            DB().cur = rows[i].plan and rows[i].idx or nil
            NP.curSeen = DB().cur
            NP.seqFor, NP.seqCache = nil, nil
            ApplyAlloc(alloc)
            NP.selPts = PtsCopy(NP.pts)
            f:Hide()
            Refresh()
        end)
    end
    local add = CreateFrame('Button', nil, f)
    add:SetSize(340, 24)
    add:SetPoint('TOPLEFT', f, 'TOPLEFT', 6, -(ROW_TOP + #rows * 24))
    add:SetHighlightTexture(WHITE, 'ADD')
    local ahl = add:GetHighlightTexture()
    if ahl then ahl:SetVertexColor(1, 1, 1, 0.1) end
    local afs = NewText(add, 14, 1, 0.82, 0, 'LEFT')
    afs:SetPoint('LEFT', add, 'LEFT', 3, 0)
    afs:SetText('+ ' .. L['保存当前加点为新方案'])
    add:SetScript('OnClick', function()
        f:Hide()
        SaveBuild()
    end)
    f:EnableMouse(true)
    f:SetScript('OnHide', function()
        catcher:Hide()
        NP.planMenu = nil
        NP.planCatcher = nil
    end)
    if UISpecialFrames then
        local nm = f:GetName()
        local found = false
        for i = 1, #UISpecialFrames do
            if UISpecialFrames[i] == nm then found = true break end
        end
        if not found then UISpecialFrames[#UISpecialFrames + 1] = nm end
    end
    NP.planMenu = f
    f:Show()
end

local function ImportDialog()
    StaticPopupDialogs['DF_TALENT_SIM_IMPORT'] = {
        text = L['粘贴天赋串（形如 05-2505-123）：'],
        button1 = L['确定'],
        button2 = L['取消'],
        hasEditBox = true,
        editBoxWidth = 280,
        maxLetters = 240,
        OnShow = function(self)
            if ns.SkinPopupFont then ns.SkinPopupFont(self) end
        end,
        OnAccept = function(self)
            local e = self.EditBox or self.editBox
            local str = e and e:GetText() or ''
            if str ~= '' then
                ApplyAlloc(Decode(str))
                NP.plan = { name = L['导入方案'], alloc = PtsAlloc() }
                NP.planIdx = nil
                NP.planVsBuild = nil
                DB().cur = nil
                NP.curSeen = nil
                NP.selPts = PtsCopy(NP.pts)
                Refresh()
            end
        end,
    }
    StaticPopup_Show('DF_TALENT_SIM_IMPORT')
end

local function ExportBox()
    StaticPopupDialogs['DF_TALENT_SIM_EXPORT'] = {
        text = L['当前天赋串（可直接复制）：'],
        button1 = L['关闭'],
        hasEditBox = true,
        editBoxWidth = 280,
        OnShow = function(self)
            if ns.SkinPopupFont then ns.SkinPopupFont(self) end
            local e = self.EditBox or self.editBox
            if e then
                e:SetText(Encode())
                e:HighlightText()
                e:SetFocus()
            end
        end,
        EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        preferredIndex = 3,
    }
    StaticPopup_Show('DF_TALENT_SIM_EXPORT')
end

SaveBuild = function()
    StaticPopupDialogs['DF_TALENT_SIM_SAVE'] = {
        text = L['输入方案名'],
        button1 = L['确定'],
        button2 = L['取消'],
        hasEditBox = true,
        editBoxWidth = 240,
        maxLetters = 24,
        OnShow = function(self)
            if ns.SkinPopupFont then ns.SkinPopupFont(self) end
            local e = self.EditBox or self.editBox
            if e then e:SetText(L['我的方案']) end
        end,
        OnAccept = function(self)
            local e = self.EditBox or self.editBox
            local name = e and e:GetText() or ''
            if name == '' then return end
            local cls = NP.cls
            if not cls then return end
            local db = DB()
            db.builds[cls] = db.builds[cls] or {}
            local list = db.builds[cls]
            if #list >= MAX_MENU_ROWS then
                print((_G.DF_NS.VisualComp.Code("46bf72") .. '[天赋]|r ') .. string.format(L['方案数量已达上限 %d 条'], MAX_MENU_ROWS))
                return
            end
            list[#list + 1] = { name = name, alloc = PtsAlloc() }
            print((_G.DF_NS.VisualComp.Code("46bf72") .. '[天赋]|r ') .. string.format(L['已保存方案「%s」'], name))
            if NP.planMenu and NP.planMenuAnchor then ShowPlanMenu(NP.planMenuAnchor) end
        end,
    }
    StaticPopup_Show('DF_TALENT_SIM_SAVE')
end

local function BuildStrip()
    strip = CreateFrame('Frame', nil, body)
    strip:SetPoint('TOPLEFT', body, 'TOPLEFT', 0, -(66 - TOP))
    strip:SetSize(760, 22)
    strip:SetFrameLevel(body:GetFrameLevel() + 12)

    local bPlan = MakeButton(strip, 96, L['方案'], 40, 0)
    bPlan:SetScript('OnClick', function(self) ShowPlanMenu(self) end)

    local bSave = MakeButton(strip, 96, L['保存'], 144, 0)
    bSave:SetScript('OnClick', function() SaveBuild() end)

    local bImp = MakeButton(strip, 96, L['导入'], 248, 0)
    bImp:SetScript('OnClick', function() ImportDialog() end)

    local bExp = MakeButton(strip, 96, L['导出'], 352, 0)
    bExp:SetScript('OnClick', function() ExportBox() end)

    local bGet = MakeButton(strip, 110, L['获取当前天赋'], 456, 0)
    bGet:SetScript('OnClick', function()
        if SeedFromRead(LiveRead()) then
            NP.seeded = true
            NP.plan = { name = L['当前天赋'], alloc = PtsAlloc() }
            NP.planIdx = nil
            NP.planVsBuild = nil
            DB().cur = nil
            NP.curSeen = nil
            NP.selPts = PtsCopy(NP.pts)
            Refresh()
            print((_G.DF_NS.VisualComp.Code("46bf72") .. '[天赋]|r ') .. L['已读取角色当前天赋'])
        else
            print((_G.DF_NS.VisualComp.Code("46bf72") .. '[天赋]|r ') .. L['读取失败（先打开一次游戏内天赋界面）'])
        end
    end)

    if NP.seqOn == nil then NP.seqOn = DB().seqOn ~= false end
    seqBtn = CreateFrame('Button', 'DungeonsForeverTalentSeqBtn', strip, 'UIPanelButtonNoTooltipTemplate')
    seqBtn:SetSize(124, 22)
    seqBtn:SetPoint('TOPLEFT', strip, 'TOPLEFT', 574, 0)
    seqBtn:SetText(NP.seqOn and L['加点顺序显示:开'] or L['加点顺序显示:关'])
    Skinnable(seqBtn)
    seqBtn:SetScript('OnClick', function()
        NP.seqOn = not NP.seqOn
        DB().seqOn = NP.seqOn
        if seqBtn then
            seqBtn:SetText(NP.seqOn and L['加点顺序显示:开'] or L['加点顺序显示:关'])
        end
        Refresh()
    end)

end

local function BuildApplyButton(T)
    applyBtn = Skinnable(CreateFrame('Button', nil, body, 'UIPanelButtonNoTooltipTemplate'))
    applyBtn.__dfMine = true
    applyBtn:SetSize(164, 22)
    applyBtn:SetPoint('TOPLEFT', body, 'TOPLEFT', 524, -601)
    applyBtn:SetFrameLevel(body:GetFrameLevel() + 13)
    applyBtn:SetText(L['一键加点'])
    applyBtn:SetScript('OnClick', function() NP.ApplyLive() end)
    applyBtn:Hide()

    resetBtn = CreateFrame('Button', 'DungeonsForeverTalentReset', body)
    resetBtn.__dfMine = true
    resetBtn:SetSize(25, 25)
    resetBtn:SetPoint('TOPLEFT', body, 'TOPLEFT', 702, -600)
    resetBtn:SetFrameLevel(body:GetFrameLevel() + 13)
    local ic = resetBtn:CreateTexture(nil, 'ARTWORK')
    ic:SetAtlas('talents-button-undo')
    ic:SetSize(21, 20)
    ic:SetPoint('CENTER')
    local hl = resetBtn:CreateTexture(nil, 'HIGHLIGHT')
    hl:SetAtlas('talents-button-undo')
    hl:SetSize(21, 20)
    hl:SetPoint('CENTER')
    hl:SetBlendMode('ADD')
    resetBtn:SetScript('OnClick', function()
        NP.ResetSim()
    end)
    resetBtn:SetScript('OnEnter', function(self)
        TipBegin(self, 'ANCHOR_RIGHT')
        GameTooltip:SetText(L['重置模拟加点'], 1, 1, 1)
        GameTooltip:Show()
    end)
    resetBtn:SetScript('OnLeave', function() GameTooltip:Hide() end)
    resetBtn:Hide()
end

local function TabMark(tab, on)
    if not tab then return end
    if tab.SetTabSelected then pcall(tab.SetTabSelected, tab, on and true or false) end
    if NativeTabSkinned() and skinFacade and skinFacade.SetTabSelection then pcall(skinFacade.SetTabSelection, tab, on and true or false) end
end

local function NativeTabSelect(on)
    local ts = NP.frame and NP.frame.TabSystem
    local tabs = ts and ts.tabs
    if not (tabs and NativeTabSkinned() and skinFacade and skinFacade.SetTabSelection) then return end
    for i = 1, #tabs do
        local t = tabs[i]
        if t then
            if on then
                pcall(skinFacade.SetTabSelection, t, false)
            else
                pcall(skinFacade.SetTabSelection, t, nil)
            end
        end
    end
end

local CHECK_MARK = ' |A:Talents-Checkmark-c60:15:20:0:0|a '

local function TabCheck(btn, on)
    if not (btn and NP.TabLabel) then return end
    btn.__check = on and true or false
    btn:SetText(NP.TabLabel() .. (on and CHECK_MARK or ''))
end

local TabMasks = {}
NP.TabMasks = TabMasks

local function TabPlain(tab)
    local fs = tab and tab.Text
    local s = (fs and fs.GetText and fs:GetText()) or ''
    s = s:gsub('|A:.-|a', '')
    return s
end

local function TabMask(tab)
    local mk = TabMasks[tab]
    if mk then return mk end
    local ts = NP.frame and NP.frame.TabSystem
    local tmpl = (ts and ts.tabTemplate) or 'TabSystemButtonTemplate'
    local ok, b = pcall(CreateFrame, 'Button', nil, _G.UIParent, tmpl)
    if not (ok and b) then return nil end
    b.__dfMine = true
    local layS, layL = Layer()
    b:SetFrameStrata(layS)
    b:SetFrameLevel(layL + 18)
    b:SetAllPoints(tab)
    b:EnableMouse(false)
    b.isTabOnTop = tab.isTabOnTop
    if b.HandleRotation then pcall(b.HandleRotation, b) end
    if b.SetTabSelected then pcall(b.SetTabSelected, b, false) end
    b:Hide()
    TabMasks[tab] = b
    return b
end

local function NativeMask(on)
    local T = NP.frame
    local ts = T and T.TabSystem
    local tabs = ts and ts.tabs
    if not tabs then return end
    NP.tabAlpha = NP.tabAlpha or {}
    for i = 1, #tabs do
        local tab = tabs[i]
        if tab then
            if on then
                local mk = TabMask(tab)
                if mk then
                    if NP.tabAlpha[tab] == nil then NP.tabAlpha[tab] = tab:GetAlpha() end
                    if mk.Text then mk.Text:SetText(TabPlain(tab)) end
                    pcall(tab.SetAlpha, tab, 0)
                    mk:Show()
                end
            else
                local mk = TabMasks[tab]
                if mk then mk:Hide() end
                if NP.tabAlpha[tab] ~= nil then
                    pcall(tab.SetAlpha, tab, NP.tabAlpha[tab])
                    NP.tabAlpha[tab] = nil
                end
            end
        end
    end
end

local function CardLayer(on)
    local T = NP.frame
    if not T then return end
    local layS, layL = Layer()
    local base = layL + 20
    if spentCard then
        pcall(spentCard.SetFrameStrata, spentCard, layS)
        pcall(spentCard.SetFrameLevel, spentCard, base)
    end
    if needCard then
        pcall(needCard.SetFrameStrata, needCard, layS)
        pcall(needCard.SetFrameLevel, needCard, base + 2)
    end
end

local function Relayer()
    if not body then return end
    local layS, layL = Layer()
    local old = body:GetFrameLevel() or 0
    body:SetFrameStrata(layS)
    local d = layL - old
    local floorL = layL + 1
    local function shift(f, depth)
        if depth > 5 then return end
        local kids = { f:GetChildren() }
        for i = 1, #kids do
            local c = kids[i]
            local cl = c:GetFrameLevel()
            if cl then
                local nl = cl + d
                if nl < floorL then nl = floorL end
                pcall(c.SetFrameLevel, c, nl)
            end
            pcall(c.SetFrameStrata, c, layS)
            shift(c, depth + 1)
        end
    end
    shift(body, 0)
    body:SetFrameLevel(layL)
    for _, b in ipairs({ applyBtn, resetBtn }) do
        if b then
            local bl = b:GetFrameLevel()
            if bl then pcall(b.SetFrameLevel, b, bl + d) end
            pcall(b.SetFrameStrata, b, layS)
        end
    end
    local tb = NP.tab
    if tb then
        pcall(tb.SetFrameStrata, tb, layS)
        pcall(tb.SetFrameLevel, tb, layL + 20)
    end
end
NP.Relayer = Relayer

local function NativeTabsPaint(on)
    local T = NP.frame
    local ts = T and T.TabSystem
    if not (ts and ts.tabs) then return end
    for _, tab in ipairs(ts.tabs) do
        if tab and tab ~= NP.tab then
            local sel = (not on) and tab.IsSelected and tab:IsSelected() and true or false
            for _, r in ipairs({ tab:GetRegions() }) do
                if r and r.GetAtlas then
                    local ok, a = pcall(r.GetAtlas, r)
                    if ok and type(a) == 'string' then
                        if string.find(a, 'activetab', 1, true) then
                            pcall(r.SetShown, r, sel)
                        elseif string.find(a, 'uiframe-tab', 1, true) then
                            local oka, al = pcall(r.GetAlpha, r)
                            if oka and type(al) == 'number' and al >= 0.99 then
                                pcall(r.SetShown, r, not sel)
                            end
                        end
                    end
                end
            end
        end
    end
end
NP.NativeTabsPaint = NativeTabsPaint

local function SyncTabs(on)
    if not on then CardLayer(false) end
    NP.layerDirty = true
    Relayer()
    if on then CardLayer(true) end
    if not NP.tab then return end
    if not InCombat() then NativeTabsPaint(on) end
    TabMark(NP.tab, on and true or false)
    TabCheck(NP.tab, on and true or false)
    NativeTabSelect(on)
    local c = NP.catcher
    if c then
        if on then
            local layS, layL = Layer()
            pcall(c.SetFrameStrata, c, layS)
            pcall(c.SetFrameLevel, c, layL + 16)
        end
        pcall(c.EnableMouse, c, on and true or false)
    end
end

local function NativeAlpha(f, show)
    if not f then return end
    local o = NP.alphaOrig
    if not o then
        o = {}
        NP.alphaOrig = o
    end
    if o[f] == nil then o[f] = (f.GetAlpha and f:GetAlpha()) or 1 end
    pcall(f.SetAlpha, f, show and o[f] or 0)
end
NP.NativeAlpha = NativeAlpha

local function NativeMouse(f, show)
    if not f or not f.EnableMouse then return end
    if InCombat() then return end
    pcall(f.EnableMouse, f, show and true or false)
end

local function PaintNative(on)
    local T = NP.frame
    if not T then return end
    if on and T.SetDisabledOverlayShown then pcall(T.SetDisabledOverlayShown, T, false) end
    SyncTabs(on)
end

local function ApplyState(on)
    local T = NP.frame
    if not (T and body) then return end
    if on then
        if not NP.pts then NP.pts = { {}, {}, {} } end
        local firstSeed = not NP.seeded
        if firstSeed then
            NP.seeded = true
            local how = 'none'
            if InCombat() then
                SeedFromRead(LiveCached())
                how = 'combat'
            else
                NP.SyncFromLive()
                how = 'sync'
            end
            local pl = Plans() or {}
            local idx = DB().cur
            if idx and pl[idx] then
                NP.plan, NP.planIdx, NP.curSeen = pl[idx], idx, idx
                NP.planVsBuild = nil
                if not AllocSame(NP.pts, pl[idx].alloc) then ApplyAlloc(pl[idx].alloc) end
                NP.selPts = PtsCopy(NP.pts)
            else
                if idx ~= nil and not pl[idx] then
                    DB().cur = nil
                    NP.curSeen = nil
                    NP.plan, NP.planIdx, NP.planVsBuild = nil, nil, nil
                end
                if not NP.plan then
                    for i = 1, #pl do
                        if AllocSame(NP.pts, pl[i].alloc or {}) then
                            DB().cur = i
                            NP.plan, NP.planIdx, NP.curSeen = pl[i], i, i
                            NP.planVsBuild = nil
                            break
                        end
                    end
                end
            end
            NP.seededHow = how
        else
            SyncPlanTag()
        end
        body:Show()
        if NP.seqLayer then NP.seqLayer:Hide() end
        if applyBtn then applyBtn:Show() end
        if viewBtn then viewBtn:Show() end
        if seqBtn then seqBtn:Show() end
        if resetBtn then resetBtn:Show() end
    else
        body:Hide()
        if NP.seqLayer then NP.seqLayer:Show() end
        if applyBtn then applyBtn:Hide() end
        if viewBtn then viewBtn:Hide() end
        if seqBtn then seqBtn:Hide() end
        if resetBtn then resetBtn:Hide() end
    end
    if InCombat() then
        NP.paintPending = on and true or false
    else
        NP.paintPending = nil
    end
    PaintNative(on)
    if not on then CurrencyCard(false) end
end

NP.ApplyState = ApplyState

local function FlushCombat()
    if InCombat() then
        if not NP.flushWait then
            NP.flushWait = true
            if C_Timer and C_Timer.After then
                C_Timer.After(0.5, function()
                    NP.flushWait = nil
                    FlushCombat()
                end)
            end
        end
        return
    end
    NP.flushWait = nil
    if NP.needBuild then
        NP.needBuild = nil
        if NP.Init then NP.Init() end
    end
    local T = NP.frame
    if NP.tabBack then
        NP.tabBack = nil
        local PF = _G.PlayerSpellsFrame
        local panelShown = PF and PF.IsShown and PF:IsShown()
        if not panelShown and Mine() then
            NP.Leave()
        end
    end
    if NP.paintPending ~= nil then
        local on = NP.paintPending
        NP.paintPending = nil
        ApplyState(on and Mine() or false)
    end
    HookNativeTalents()
    if Mine() then
        CurrencyCard(true)
        Refresh()
    end
end
NP.FlushCombat = FlushCombat

local function RequestNativeTab()
    if not Mine() then return end
    NP.tabBack = true
    if InCombat() then
        NP.Leave()
        return
    end
    if C_Timer and C_Timer.After then
        C_Timer.After(0, FlushCombat)
    else
        FlushCombat()
    end
end
NP.RequestNativeTab = RequestNativeTab

function NP.SyncShow()
    local T = NP.frame
    if not (T and body) then return end
    local on = Mine()
    ApplyState(on)
    if on then
        Refresh()
    else
        RefreshNativeSeq()
    end
end

function NP.Enter()
    if not body or not NP.frame then return end
    if not TalentPageOn() then
        if C_Timer and C_Timer.After then
            C_Timer.After(0, function()
                if TalentPageOn() then NP.Enter() end
            end)
        end
        return
    end
    NP.ours = true
    NP.paintPending = nil
    if NP.selPts then NP.pts = PtsCopy(NP.selPts) end
    ApplyState(true)
    Refresh()
end

function NP.Leave()
    if not NP.ours then return end
    NP.ours = false
    NP.paintPending = nil
    ApplyState(false)
    RefreshNativeSeq()
end

function NP.Build(T)
    if body then return end
    NP.frame = T
    NP.cls = ClassKey()
    if not NP.cls or not Data() then return end
    NP.pts = { {}, {}, {} }
    NP.plan = nil
    NP.planIdx = nil
    NP.planVsBuild = nil
    NP.curSeen = nil
    NP.selPts = nil
    if RestoreSim() then NP.seeded = true end
    SyncCur()
    SyncPlanTag()

    body = CreateFrame('Frame', 'DungeonsForeverTalentPage', _G.UIParent)
    body.__dfMine = true
    body:SetSize(BODY_W, BODY_H + BODY_EXT)
    body:EnableMouse(true)
    local layS, layL = Layer()
    body:SetFrameStrata(layS)
    body:SetFrameLevel(layL)
    body:SetPoint('TOPLEFT', T, 'TOPLEFT', 0, -TOP)
    body:Hide()

    BuildBackground(body)

    local d = Data()
    for t = 1, 3 do
        local tree = d.trees[t]
        BuildHeader(t, 'Interface\\Icons\\' .. tostring(tree.icon), tree.name or '', true)
    end
    BuildHeader(4, BRAND, L['加点计划'], false)
    if headers[4] and headers[4].Icon then
        headers[4].Icon:ClearAllPoints()
        headers[4].Icon:SetPoint('CENTER', headers[4], 'CENTER', -3, 3 + BRAND_LIFT)
    end

    BuildNodes()
    NP.byName = {}
    for t = 1, 3 do
        local list = d.trees[t] and d.trees[t].nodes or {}
        for i = 1, #list do
            if list[i].n then NP.byName[list[i].n] = { t = t, i = i } end
        end
    end
    BuildLists()
    BuildStrip()
    BuildApplyButton(T)

    if not NP.guard then
        local g = CreateFrame('Frame')
        g:RegisterEvent('PLAYER_TALENT_UPDATE')
        g:RegisterEvent('TRAIT_CONFIG_UPDATED')
        g:RegisterEvent('TRAIT_CONFIG_CREATED')
        g:RegisterEvent('CHARACTER_POINTS_CHANGED')
        g:RegisterEvent('SPELLS_CHANGED')
        g:RegisterEvent('PLAYER_LEVEL_UP')
        g:RegisterEvent('PLAYER_REGEN_ENABLED')
        g:SetScript('OnEvent', function(_, event)
            if event == 'PLAYER_REGEN_ENABLED' then
                FlushCombat()
                return
            end
            if not body then return end
            SyncCur()
            if Mine() then
                ApplyState(true)
                Refresh()
            else
                if NP.viewMode ~= 'plan' then NP.SyncFromLive() end
                NP.SyncPlan()
            end
            if C_Timer and C_Timer.After and not NP.planDefer then
                NP.planDefer = true
                C_Timer.After(0.25, function()
                    NP.planDefer = nil
                    if body then NP.SyncPlan() end
                end)
            end
        end)
        NP.guard = g
        if hooksecurefunc then
            hooksecurefunc(T, 'RefreshTreeHeaders', function()
                if Mine() then ApplyState(true) end
            end)
            hooksecurefunc(T, 'InitializeActiveSpec', function()
                if Mine() then ApplyState(true) end
            end)
            if T.ClassCurrencyDisplay then
                hooksecurefunc(T.ClassCurrencyDisplay, 'SetAmount', function()
                    if Mine() then CurrencyCard(true) end
                end)
            end
        end
    end

    if not NP.hooked then
        NP.hooked = true
        if hooksecurefunc then
            hooksecurefunc(T, 'SetTab', function()
                if NP.ours then NP.Leave() end
                HookNativeTalents()
            end)
        end
    end

    NP.SyncShow()
    if not Mine() then NP.SyncPlan() end
    NativeSeqWatch()
    if NP.BuildTabHook then NP.BuildTabHook(T) end
end

local function TabLabel()
    return TAB_LOGO .. L['天赋模拟']
end
NP.TabLabel = TabLabel

local function BuildCatcher(ts)
    local c = CreateFrame('Button', nil, _G.UIParent)
    c.__dfMine = true
    local layS, layL = Layer()
    c:SetFrameStrata(layS)
    c:SetFrameLevel(layL + 16)
    c:SetPoint('TOPLEFT', ts, 'TOPLEFT', -2, 8)
    c:SetPoint('BOTTOMRIGHT', ts, 'BOTTOMRIGHT', 2, -8)
    c:RegisterForClicks('AnyUp')
    c:EnableMouse(false)
    c:SetScript('OnClick', function()
        if NP.ours then NP.Leave() end
    end)
    NP.catcher = c
end

local function FitTab(btn, ts)
    if not (btn and ts) then return end
    local ref = ts.tabs and ts.tabs[1]
    btn.isTabOnTop = ref and ref.isTabOnTop or false
    if btn.HandleRotation then pcall(btn.HandleRotation, btn) end
    TabCheck(btn, btn.__check)
    local w = ref and ref.GetWidth and ref:GetWidth() or 150
    if w and w > 0 then
        btn:SetWidth(w)
        local fs = btn.Text
        if type(fs) == 'table' and fs.SetWidth then fs:SetWidth(w - 10) end
    end
end

local function PendingFit(btn)
    if not (btn and NP.frame) then return end
    local ts = NP.frame.TabSystem
    if type(ts) ~= 'table' then return end
    FitTab(btn, ts)
end

local function HookTalentTabs(T)
    if NP.tabHooked or not T then return end
    NP.tabHooked = true
    local ts = T.TabSystem
    if type(hooksecurefunc) == 'function' and type(ts) == 'table' and type(ts.SetTabVisuallySelected) == 'function' then
        hooksecurefunc(ts, 'SetTabVisuallySelected', function()
            if NP.tab then
                local s, l = Layer()
                pcall(NP.tab.SetFrameStrata, NP.tab, s)
                pcall(NP.tab.SetFrameLevel, NP.tab, l + 20)
                PendingFit(NP.tab)
            end
        end)
    end
    if type(T.HookScript) == 'function' then
        pcall(T.HookScript, T, 'OnShow', function()
            if NP.tab then
                local s, l = Layer()
                pcall(NP.tab.SetFrameStrata, NP.tab, s)
                pcall(NP.tab.SetFrameLevel, NP.tab, l + 20)
                PendingFit(NP.tab)
            end
        end)
    end
end
NP.HookTalentTabs = HookTalentTabs
NP.BuildTabHook = HookTalentTabs

local function BuildTab(ts)
    local tmpl = ts.tabTemplate or 'TabSystemButtonTemplate'
    local ok, btn = pcall(CreateFrame, 'Button', 'DungeonsForeverTalentTab', _G.UIParent, tmpl)
    if not (ok and btn) then
        ok, btn = pcall(CreateFrame, 'Button', 'DungeonsForeverTalentTab', _G.UIParent, 'TabSystemButtonTemplate')
    end
    if not (ok and btn) then return false end
    local layS, layL = Layer()
    PendingFit(btn)
    btn:SetFrameStrata(layS)
    btn:SetFrameLevel(layL + 20)
    btn:SetPoint('LEFT', ts, 'RIGHT', 1, 0)
    btn:SetScript('OnClick', function()
        if NP.ours then NP.Leave() else NP.Enter() end
    end)
    FitTab(btn, ts)
    TabMark(btn, false)
    if not NP.catcher then BuildCatcher(ts) end
    if C_Timer and C_Timer.After then
        C_Timer.After(0, function() FitTab(btn, ts) end)
        C_Timer.After(0.3, function() FitTab(btn, ts) end)
    end
    btn.__dfMine = true
    NP.tab = btn
    SkinTabEUI()
    ScheduleTabSkin()
    return true
end

local function TabOn()
    if NP.tab then
        return NP.tab.IsShown and NP.tab:IsShown() and true or false
    end
    local T = NP.frame or (_G.PlayerSpellsFrame and _G.PlayerSpellsFrame.TalentsFrame)
    local tf = T and T.IsShown and T:IsShown()
    local ts = T and T.TabSystem
    return (tf and ts) and true or false
end

local function TabShown()
    if NP.tab then
        local show = TalentPageOn()
        if NP.tab:IsShown() ~= show then NP.tab:SetShown(show) end
        if NP.catcher then
            local cs = show or TabOn()
            if NP.catcher:IsShown() ~= cs then NP.catcher:SetShown(cs) end
        end
        return
    end
    if not NP.tabRetry then NP.tabRetry = 0 end
    local ok = false
    if NP.Init then ok = NP.Init() end
    if ok then
        NP.tabRetry = nil
    else
        NP.tabRetry = NP.tabRetry + 1
    end
end

local function Follow()
    if NP.follow then return end
    local f = CreateFrame('Frame')
    f:SetScript('OnUpdate', function()
        local pf = _G.PlayerSpellsFrame
        local pfShown = (pf and pf.IsShown and pf:IsShown()) and true or false
        if NP.pfWas == nil then NP.pfWas = pfShown end
        if NP.pfWas ~= pfShown then
            NP.pfWas = pfShown
            if pfShown then
                if NP.needBuild and NP.Init then NP.Init() end
                if NP.ours then NP.SyncShow() end
                ScheduleTabSkin()
            elseif NP.RequestNativeTab then
                NP.RequestNativeTab()
            end
        end
        local liveSpent = LiveCached()
        local spentNow = liveSpent and liveSpent.spent or nil
        if spentNow and spentNow ~= NP.liveSpentSeen then
            NP.liveSpentSeen = spentNow
            if not Mine() then
                if NP.viewMode ~= 'plan' then NP.SyncFromLive() end
                NP.SyncPlan()
            end
        end
        local T = NP.frame
        local tfShown = (T and T.IsShown and T:IsShown()) and true or false
        if NP.tfWas == nil then NP.tfWas = tfShown end
        if NP.tfWas ~= tfShown then
            NP.tfWas = tfShown
            if tfShown and NP.SyncPlan then NP.SyncPlan() end
        end
        local shown = TalentPageOn()
        TabShown()
        if not shown then
            if body and body:IsShown() then body:Hide() end
            if NP.seqLayer and NP.seqLayer:IsShown() then NP.seqLayer:Hide() end
            if NP.ours and not InCombat() then NP.Leave() end
        end
    end)
    NP.follow = f
end

local function Init()
    if InCombat() then
        if not NP.tab then NP.needBuild = true end
        return false
    end
    TrySkinRegister()
    if ns.TalentEnhOn and not ns.TalentEnhOn() then return false end
    local T = _G.PlayerSpellsFrame and _G.PlayerSpellsFrame.TalentsFrame
    if not T then return false end
    NP.nativeTabID = NP.nativeTabID or 1
    if not body then NP.Build(T) end
    if not body then return false end
    if not NP.tab then
        local ts = T.TabSystem
        if ts then BuildTab(ts) end
    end
    if not NP.tab then return false end
    NP.tabRetry = nil
    HookTalentTabs(T)
    if not NP.tab:IsShown() then NP.tab:Show() end
    if NP.catcher and T.TabSystem then
        local c = NP.catcher
        c:ClearAllPoints()
        c:SetPoint('TOPLEFT', T.TabSystem, 'TOPLEFT', -2, 8)
        c:SetPoint('BOTTOMRIGHT', T.TabSystem, 'BOTTOMRIGHT', 2, -8)
    end
    Follow()
    NP.SyncShow()
    return NP.tab ~= nil
end

NP.Init = Init

ns.Init(function()
    if IsLoggedIn and IsLoggedIn() then C_Timer.After(1.5, function() pcall(Init) end) end
    if EventUtil and EventUtil.ContinueOnAddOnLoaded then
        EventUtil.ContinueOnAddOnLoaded('Blizzard_PlayerSpells', function() Init() end)
    end
    TrySkinRegister()
    local reg = CreateFrame('Frame')
    reg:RegisterEvent('PLAYER_LOGIN')
    reg:RegisterEvent('ADDON_LOADED')
    reg:SetScript('OnEvent', function(self)
        if TrySkinRegister() then
            self:UnregisterEvent('PLAYER_LOGIN')
            self:UnregisterEvent('ADDON_LOADED')
        end
    end)

    local boot = CreateFrame('Frame')
    boot:RegisterEvent('PLAYER_ENTERING_WORLD')
    boot:SetScript('OnEvent', function(self)
        self:UnregisterEvent('PLAYER_ENTERING_WORLD')
        Init()
        if C_Timer and C_Timer.After then
            C_Timer.After(1.0, function() Init() end)
            C_Timer.After(3.0, function() Init() end)
        end
    end)

    local regen = CreateFrame('Frame')
    regen:RegisterEvent('PLAYER_REGEN_ENABLED')
    regen:SetScript('OnEvent', function()
        if NP.needBuild then FlushCombat() end
    end)
end)
