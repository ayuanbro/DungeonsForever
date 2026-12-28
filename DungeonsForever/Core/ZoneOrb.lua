local _, ns = ...

local L = ns.L or function(k) return k end
local O = {}
ns.ZoneOrb = O

local ORB_SIZE = 48
local PANEL_W = 288
local PAD = 12
local CARD_H = 52
local HEAD_H = 20
local ROW_H = 44
local ROW_GAP = 6
local ROW_MAX = 8
local GAP = 8
local SLIDE = 26
local CLOSE_S = 36
local SIDE_S = 29
local STATUS_CARD_H = 84

local FOOD_CUE = "Interface\\AddOns\\DungeonsForever\\Media\\Voice\\todo_food.ogg"
local RESTED_CUE = "Interface\\AddOns\\DungeonsForever\\Media\\Voice\\todo_rested.ogg"
local ON_CUE = "Interface\\AddOns\\DungeonsForever\\Media\\Voice\\prof_voice_on.ogg"
local OFF_CUE = "Interface\\AddOns\\DungeonsForever\\Media\\Voice\\todo_voice_off.ogg"
local MANAGE_S = 23
local GLYPH = 0xA0 / 255
local TOP_Y = -48
local TEXT = { 0.95, 0.96, 0.98 }
local DIM = { 0.63, 0.65, 0.68 }
local FAINT = { 0.50, 0.51, 0.53 }
local ACC = (ns.hui and ns.hui.ACCENT) or { 0x46 / 255, 0xbf / 255, 0x72 / 255 }
local GRAY = (ns.hui and ns.hui.TEXT and ns.hui.TEXT[3]) or DIM

local orb, panel, badge, badgeText, tweener, icon, disc, ring, voiceBtn
local cards, heads, subRows, row, btnOpen, btnSkip, btnBlock, manage, moreText
local bossLoot, PaintBossLootRows
local bw, coinStr, fmtNum
local Tip, HideTip
local EnsureOffOverlay, SetOffOverlay
local findDungeonRec
local closeBtn, gear, opts, optCbs
local foodMenu, foodRows, foodCatch, FoodMenuClose = nil, {}, nil, nil
local job = nil
local current = nil
local hovered = false
local lastFood, lastRested = false, false
local openedAt = 0
local hideToken = 0
local closePending = false
local instThrottleNext = 0
local INST_THROTTLE = 1.0
local lastN = -1
local pulseFrame, pulseT = nil, 0
local orbSizeDirty = false
O.rareList = {}
local function StatusCardH()
    return STATUS_CARD_H
end

local function Cfg()
    return ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG() or {}
end

local function StatusName()
    local db = ns.DB and ns.DB()
    if db and db.ui and db.ui.statusCard and type(db.ui.statusCard.targetName) == "string" then
        return db.ui.statusCard.targetName
    end
    return ""
end

local function PingMacroFor(name)
    return "/cleartarget\n/target " .. name .. "\n/stopmacro [noexists][dead]\n/ping [@target] Attack"
end

function O.SyncPing()
    if not orb then return end
    local name = StatusName()
    orb.pingTarget = name
    orb.pingMacro = (name ~= "" and PingMacroFor(name)) or nil
    if type(InCombatLockdown) == "function" and InCombatLockdown() then
        orb.pingDirty = true
        return
    end
    orb.pingDirty = nil
    if orb.SetAttribute then orb:SetAttribute("macrotext", orb.pingMacro) end
end

function O.CurDungeonId()
    if type(GetInstanceInfo) ~= "function" then return nil end
    local ok, nm, itype, _, _, _, _, _, iid = pcall(GetInstanceInfo)
    if not ok then return nil end
    local inside = (type(itype) == "string" and itype ~= "none") or (type(iid) == "number" and iid > 0)
    if not inside and type(IsInInstance) == "function" then
        local ok2, v = pcall(IsInInstance)
        if ok2 and v then inside = true end
    end
    if not inside then return nil end
    local dd = ns.DungeonData and ns.DungeonData.dungeons
    if type(dd) ~= "table" then return nil end
    local same = (ns.ZoneHint and ns.ZoneHint.SameName) or function(a, b) return a == b end
    if type(nm) == "string" and nm ~= "" then
        for i = 1, #dd do
            local d = dd[i]
            if type(d) == "table" and d.id and (same(nm, d.name) or same(nm, d.nameEn)) then return d.id end
        end
    end
    local slug = ns.MapCalib and ns.MapCalib.CurrentSlug and ns.MapCalib.CurrentSlug()
    if type(slug) == "string" and slug ~= "" then
        for i = 1, #dd do
            local d = dd[i]
            if type(d) == "table" and d.id == slug then return slug end
        end
    end
    if type(nm) ~= "string" or nm == "" then return nil end
    local pref
    for i = 1, #dd do
        local d = dd[i]
        if type(d) == "table" and d.id then
            if not pref and type(d.name) == "string" and #nm >= 2 and string.find(d.name, nm, 1, true) == 1 then pref = d.id end
        end
    end
    return pref
end

function O.RareNamesFor(id)
    local out = {}
    if not id or not (ns.MapModule and ns.MapModule.BossesFor) then return out end
    local bs = ns.MapModule.BossesFor(id)
    if type(bs) ~= "table" then return out end
    for i = 1, #bs do
        local b = bs[i]
        if b and b.rare and type(b.zh) == "string" and b.zh ~= "" then out[#out + 1] = b.zh end
    end
    return out
end

function O.RotateRare()
    if #O.rareList == 0 then return end
    local db = ns.DB and ns.DB()
    if not db then return end
    db.ui = db.ui or {}
    db.ui.statusCard = db.ui.statusCard or {}
    local sc = db.ui.statusCard
    local cur = sc.targetName or ""
    local idx
    for i = 1, #O.rareList do
        if O.rareList[i] == cur then idx = i break end
    end
    if not (cur == "" or idx) then return end
    local ni = (idx or 0) % #O.rareList + 1
    O.FillRare(O.rareList[ni])
end

local function RareDispFor(name)
    local function enIn(did)
        local list = ns.MapModule and ns.MapModule.BossesFor and ns.MapModule.BossesFor(did)
        if list then
            for i = 1, #list do
                local b = list[i]
                if b and b.zh == name then return b.en end
            end
        end
    end
    local id = O.CurDungeonId()
    if id and ns.BossModelDisplay and ns.BossModelDisplay[id] then
        local en = enIn(id)
        if en and ns.BossModelDisplay[id][en] then return ns.BossModelDisplay[id][en] end
    end
    for did, row in pairs(ns.BossModelDisplay or {}) do
        local en = enIn(did)
        if en and row[en] then return row[en] end
    end
end

function O.FillRare(name)
    if type(name) ~= "string" or name == "" then return end
    local db = ns.DB and ns.DB()
    if db then
        db.ui = db.ui or {}
        db.ui.statusCard = db.ui.statusCard or {}
        local sc = db.ui.statusCard
        sc.targetName = name
        local idx = 0
        if type(O.rareList) == "table" then
            for i = 1, #O.rareList do
                if O.rareList[i] == name then idx = i break end
            end
        end
        if idx > 0 then sc.rareIdx = idx end
        local disp = RareDispFor(name)
        if disp then
            sc.iconKind = "disp"
            sc.iconDisp = disp
            sc.iconUnit = nil
            sc.iconGuid = nil
        else
            sc.iconKind = nil
            sc.iconDisp = nil
            sc.iconUnit = nil
            sc.iconGuid = nil
        end
    end
    if O.SyncPing then O.SyncPing() end
    if O.Refresh then O.Refresh() end
    if ns.MainFrame and ns.MainFrame.SyncZoneHintCard then ns.MainFrame.SyncZoneHintCard() end
end

function O.ImportTarget(name)
    if type(name) ~= "string" or name == "" then return end
    local db = ns.DB and ns.DB()
    if db then
        db.ui = db.ui or {}
        db.ui.statusCard = db.ui.statusCard or {}
        local sc = db.ui.statusCard
        sc.targetName = name
        sc.iconKind = "guid"
        sc.iconGuid = (type(UnitGUID) == "function") and UnitGUID("target") or nil
        sc.iconUnit = name
        sc.iconDisp = nil
    end
    if O.SyncPing then O.SyncPing() end
    if O.Refresh then O.Refresh() end
    if ns.MainFrame and ns.MainFrame.SyncZoneHintCard then ns.MainFrame.SyncZoneHintCard() end
end

local function InCombat()
    return type(InCombatLockdown) == "function" and InCombatLockdown()
end
O.InCombat = InCombat

local function IsEditingText()
    if type(cards) ~= "table" then return false end
    for i = 1, #cards do
        local c = cards[i]
        if c and c.edit and c.edit.HasFocus and c.edit:HasFocus() then return true end
    end
    return false
end

local VOICE_SEC = {
    ["todo_food.ogg"] = 1.45,
    ["todo_rested.ogg"] = 1.45,
    ["prof_voice_on.ogg"] = 1.05,
    ["todo_voice_off.ogg"] = 0.95,
    ["prof_next_item.ogg"] = 1.35,
    ["prof_not_learned.ogg"] = 1.12,
    ["prof_skill_cap.ogg"] = 1.40,
}

local vq, vUntil, vTimer, vHandle = {}, 0, nil, nil

local function Now()
    return (GetTime and GetTime()) or 0
end

local vBootHold = Now() + 30
local VOICE_CD = 300
local vLast = {}

local function VoiceDrain()
    if #vq == 0 then return end
    local hold = (vUntil > vBootHold) and vUntil or vBootHold
    if Now() < hold then
        if not vTimer and type(C_Timer) == "table" and type(C_Timer.After) == "function" then
            vTimer = true
            C_Timer.After(hold - Now() + 0.04, function()
                vTimer = nil
                VoiceDrain()
            end)
        end
        return
    end
    local it = table.remove(vq, 1)
    if it.check then
        local okc, yes = pcall(it.check)
        if not okc or yes ~= true then
            VoiceDrain()
            return
        end
    end
    if not it.force and Cfg().voice ~= true then
        vq = {}
        return
    end
    if type(PlaySoundFile) ~= "function" then
        vq = {}
        return
    end
    local ok, _, h = pcall(PlaySoundFile, it.path, "Master")
    vHandle = (ok and h) or nil
    vLast[it.path] = Now()
    local f = string.match(it.path, "([^\\]+)$") or ""
    vUntil = Now() + (VOICE_SEC[f] or 1.5) + 0.05
    if #vq > 0 then VoiceDrain() end
end

function O.SayVoice(path, urgent, check)
    if type(path) ~= "string" then return end
    if urgent == true then
        if vHandle and type(StopSound) == "function" then pcall(StopSound, vHandle) end
        vHandle, vUntil, vBootHold = nil, 0, 0
        vq = {}
    else
        if Cfg().voice ~= true then return end
        local last = vLast[path]
        if last and Now() - last < VOICE_CD then return end
        for i = 1, #vq do
            if vq[i].path == path then return end
        end
        if #vq >= 4 then return end
    end
    vq[#vq + 1] = { path = path, force = (urgent == true), check = check }
    VoiceDrain()
end

local function ApplyOrbSize()
    if not orb then return end
    if InCombat() then
        orbSizeDirty = true
        return
    end
    orbSizeDirty = false
    local cfg = Cfg()
    local sz = tonumber(cfg.icon) or 32
    if sz < 12 then sz = 12 end
    if sz > 44 then sz = 44 end
    local scal = 10
    if cfg.badgeSizeOn ~= false then scal = tonumber(cfg.badgeScale) or 10 end
    if scal < 8 then scal = 8 end
    if scal > 20 then scal = 20 end
    O.__orbSizeApplied = sz .. ":" .. scal
    local orbSz = sz + 16
    orb:SetSize(orbSz, orbSz)
    local shown = sz * 1.25
    local ringSz = shown * 55 / 36
    if icon then icon:SetSize(shown, shown) end
    if disc then disc:SetSize(ringSz * 0.80, ringSz * 0.80) end
    if ring then ring:SetSize(ringSz, ringSz) end
    if badge then
        local bs = math.floor(sz * 0.625 * scal / 10 + 0.5)
        if bs < 12 then bs = 12 end
        if bs > 36 then bs = 36 end
        badge:SetSize(bs, bs)
    end
    if badgeText then
        local fs = math.floor(sz * 0.34 * scal / 10 + 0.5)
        if fs < 8 then fs = 8 end
        if fs > 20 then fs = 20 end
        badgeText:SetFont(ns.FONT, fs, "OUTLINE")
    end
end

local function PaintRing(n)
    if not ring then return end
    if hovered then
        ring:SetDesaturated(false)
        ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(1, 0.95, 0.65, 1))
    elseif (n or 0) > 0 then
        ring:SetDesaturated(false)
        ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(1, 0.85, 0.4, 1))
    else
        ring:SetDesaturated(true)
        ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.58, 0.58, 0.58, 1))
    end
end

local function PaintVoiceBtn()
    if not (voiceBtn and voiceBtn.tex) then return end
    local muted = Cfg().voice ~= true
    if muted then
        voiceBtn.tex:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Prof\\prof_mute.tga")
        voiceBtn.tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.95, 0.32, 0.32, 0.98))
    else
        voiceBtn.tex:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Prof\\prof_voice_on.tga")
        if ns.ForeverSkin and ns.ForeverSkin.IsActive() then
            voiceBtn.tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.80, 0.69, 0.51, 1))
        else
            voiceBtn.tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(GLYPH, GLYPH, GLYPH, 1))
        end
    end
end

local function TextW(fs, dflt)
    local w = fs and fs.GetStringWidth and fs:GetStringWidth()
    if type(w) == "number" then return w end
    local t = fs and fs.GetText and fs:GetText()
    if type(t) == "string" and #t > 0 then return #t * 7 end
    return dflt or 0
end

local function SavePos()
    if not orb then return end
    local c = Cfg()
    local p, _, rp, x, y = orb:GetPoint(1)
    if p then
        c.orb = { p = p, rp = rp or p, x = x or 0, y = y or 0 }
    end
end

local function ApplyPos()
    if InCombat() then return end
    local c = Cfg()
    local o = c.orb
    orb:ClearAllPoints()
    if type(o) == "table" and o.p then
        orb:SetPoint(o.p, UIParent, o.rp or o.p, o.x or 0, o.y or 0)
    else
        orb:SetPoint("LEFT", UIParent, "LEFT", 12, 0)
    end
end

local function StartTween(dur, apply, done)
    job = { t = 0, dur = dur, apply = apply, done = done }
    if tweener then tweener:Show() end
end

function O.ArmGhost()
    if not orb or not orb:IsShown() or orb:GetAlpha() == 0 then return end
    if orb.ghostPending then return end
    orb.ghostPending = true
    orb.ghostTok = (orb.ghostTok or 0) + 1
    local my = orb.ghostTok
    if type(C_Timer) ~= "table" or type(C_Timer.After) ~= "function" then return end
    C_Timer.After(2.5, function()
        orb.ghostPending = false
        if my ~= orb.ghostTok then return end
        if orb:IsMouseOver() or (panel and panel:IsShown()) or (opts and opts:IsShown()) then return end
        local c = Cfg()
        if c.on == false or not c.onlyTodo then return end
        if current and (current.total or 0) > 0 then return end
        if orb:GetAlpha() ~= 0 then orb:SetAlpha(0) end
        orb.revealed = false
    end)
end

local function CombatHide()
    if not panel then return end
    closePending = true
    hideToken = hideToken + 1
    job = nil
    if tweener then tweener:Hide() end
    if panel.escProxy and panel.escProxy:IsShown() then panel.escProxy:Hide() end
    if panel:IsShown() then
        panel:SetAlpha(0)
        if panel.hoverCatch then panel.hoverCatch:EnableMouse(false) end
    end
end

local function Close()
    if IsEditingText() then return end
    if not panel or not panel:IsShown() then
        closePending = false
        return
    end
    if InCombat() then
        CombatHide()
        return
    end
    closePending = false
    if FoodMenuClose then FoodMenuClose() end
    hideToken = hideToken + 1
    StartTween(0.12, function(e)
        panel:SetAlpha(1 - e)
    end, function()
        panel:Hide()
        panel:SetAlpha(1)
        if panel.hoverCatch then panel.hoverCatch:EnableMouse(true) end
    end)
end

local function FlushClose()
    if not closePending then return end
    if InCombat() then
        if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
            C_Timer.After(0.2, FlushClose)
        end
        return
    end
    closePending = false
    hideToken = hideToken + 1
    job = nil
    if tweener then tweener:Hide() end
    if panel then
        if panel:IsShown() then panel:Hide() end
        panel:SetAlpha(1)
        if panel.hoverCatch then panel.hoverCatch:EnableMouse(true) end
    end
end

local function PanelHover()
    if not (panel and panel:IsShown()) then return false end
    if not _G.MouseIsOver then return false end
    local ok, on = pcall(_G.MouseIsOver, panel)
    return ok and on and true or false
end

local function StartHideTimer(keep)
    hideToken = hideToken + 1
    local my = hideToken
    local d = keep and 40 or (tonumber(Cfg().dur) or 12)
    if d <= 0 then return end
    if type(C_Timer) ~= "table" or type(C_Timer.After) ~= "function" then return end
    C_Timer.After(d, function()
        if my ~= hideToken then return end
        if foodMenu and foodMenu:IsShown() then return end
        if opts and opts:IsShown() then return end
        if type(StaticPopup_FindVisible) == "function" and StaticPopup_FindVisible("DF_LEGACY_CD_REMOVE") then return end
        if IsEditingText() then return end
        if panel and panel:IsShown() and not hovered and not PanelHover() then Close() end
    end)
end

local function HoverOn()
    hovered = true
    hideToken = hideToken + 1
end

local function HoverOff()
    hovered = false
    StartHideTimer()
end

local function SubText(s)
    local parts = {}
    if s.learn then parts[#parts + 1] = string.format(L["%d 级可学"], s.learn) end
    if s.rank then parts[#parts + 1] = string.format(L["第 %d 阶"], s.rank) end
    if #parts == 0 then
        if s.tab and s.tab ~= "" then return s.tab end
        return L["可学"]
    end
    return table.concat(parts, " · ")
end

local function FitBtn(bt, text, fixedW)
    if not (bt and text and text ~= "") then return end
    bt:SetText(text)
    if fixedW then
        bt:SetWidth(fixedW)
        return
    end
    local fs = bt:GetFontString()
    local w = 0
    if fs then
        fs:SetText(text)
        w = fs:GetStringWidth() or 0
    end
    w = math.floor(w + 24)
    if w < 60 then w = 60 end
    bt:SetWidth(w)
end

local function BtnTextW(bt, text)
    if not (bt and text and text ~= "") then return 0 end
    local fs = bt:GetFontString()
    if not fs then return 0 end
    fs:SetText(text)
    return fs:GetStringWidth() or 0
end

local function UniformW(bt, a, b, c)
    local m = BtnTextW(bt, a)
    local w = BtnTextW(bt, b)
    if w > m then m = w end
    w = BtnTextW(bt, c)
    if w > m then m = w end
    m = math.floor(m + 16)
    if m < 62 then m = 62 end
    if m > 78 then m = 78 end
    return m
end

local function MakeRareBtn(card)
    if card.rareBtn then return end
    local b = CreateFrame("Button", nil, card, "BackdropTemplate")
    b:SetSize(40, 30)
    b:SetPoint("TOP", card.icon, "BOTTOM", 0, -3)
    b:SetFrameLevel(card:GetFrameLevel() + 4)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        ns.hui.BuildRoundedBG(b, 5, ns.hui.layer.L1, "both", true, 1)
    end
    b.t1 = b:CreateFontString(nil, "OVERLAY")
    b.t1:SetFont(ns.FONT, 10, "")
    b.t1:SetPoint("TOP", b, "TOP", 0, -4)
    b.t1:SetTextColor(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3]))
    b.t1:SetText("导入")
    b.t2 = b:CreateFontString(nil, "OVERLAY")
    b.t2:SetFont(ns.FONT, 10, "")
    b.t2:SetPoint("BOTTOM", b, "BOTTOM", 0, 4)
    b.t2:SetTextColor(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3]))
    b.t2:SetText("稀有")
    b:SetScript("OnEnter", function()
        local hasRare = type(O.rareList) == "table" and #O.rareList > 0
        if hasRare then Tip(b, "稀有", "选择本副本的稀有名称填入标记目标") else Tip(b, "目标", "把当前选中的目标名字填入标记目标") end
    end)
    b:SetScript("OnLeave", HideTip)
    b:SetScript("OnClick", function()
        ns.PlaySound(1)
        local list = O.rareList
        if not (type(list) == "table" and #list > 0) then
            local tn = (type(UnitName) == "function") and UnitName("target") or nil
            tn = tostring(tn or ""):match("^%s*(.-)%s*$") or ""
            if tn ~= "" then
                O.ImportTarget(tn)
            else
                print((_G.DF_NS.VisualComp.Code("46bf72") .. "[无限副本手册]|r 请先选中一个目标再导入"))
            end
            return
        end
        if #list == 1 then
            O.FillRare(list[1])
            return
        end
        if not (ns.hui and ns.hui.ShowMenu) then return end
        local cur = StatusName()
        local items = {}
        for i = 1, #list do
            local nm = list[i]
            items[i] = { text = nm, checked = (nm == cur), func = function() O.FillRare(nm) end }
        end
        ns.hui.ShowMenu(items, { owner = card, rightOf = card })
    end)
    b:Hide()
    card.rareBtn = b
end

O.MakeCard = function(i, parent, bg)
    if type(cards) ~= "table" then cards = {} end
    local card = cards[i]
    if card then return card end
    local host = parent or panel
    card = CreateFrame("Frame", nil, host, "BackdropTemplate")
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
        ns.hui.SkinPopup(card, 8, "both", bg or ns.hui.layer.L1)
    end
    if ns.ForeverSkin and ns.ForeverSkin.Register then
        if host == UIParent then
            ns.ForeverSkin.Register(card, "hudWindow")
        else
            ns.ForeverSkin.Register(card, "card", { plain = true })
            if ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(card) end
            if ns.ForeverSkin.WardrobeEdge then ns.ForeverSkin.WardrobeEdge(card, 3) end
        end
    end
    card.icon = card:CreateTexture(nil, "ARTWORK")
    card.icon:SetSize(32, 32)
    card.icon:SetPoint("TOPLEFT", card, "TOPLEFT", 10, -10)
    card.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    card.icon:Hide()
    card.title = card:CreateFontString(nil, "OVERLAY")
    card.title:SetFont(ns.FONT, 14, "")
    card.title:SetPoint("TOPLEFT", card, "TOPLEFT", 50, -9)
    card.title:SetJustifyH("LEFT")
    card.title:SetWidth(PANEL_W - PAD * 2 - 60)
    card.title:SetWordWrap(false)
    card.title:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
    card.name = card:CreateFontString(nil, "OVERLAY")
    card.name:SetFont(ns.FONT, 12, "")
    card.name:SetPoint("LEFT", card.title, "RIGHT", 6, -1)
    card.name:SetJustifyH("LEFT")
    card.name:SetWordWrap(false)
    card.name:SetTextColor(_G.DF_NS.VisualComp.RGB(GRAY[1], GRAY[2], GRAY[3]))
    card.text = card:CreateFontString(nil, "OVERLAY")
    card.text:SetFont(ns.FONT, 12, "")
    card.text:SetPoint("TOPLEFT", card, "TOPLEFT", 50, -27)
    card.text:SetJustifyH("LEFT")
    card.text:SetTextColor(_G.DF_NS.VisualComp.RGB(DIM[1], DIM[2], DIM[3]))
    card.text:SetWidth(PANEL_W - PAD * 2 - 60)
    card.text:SetWordWrap(false)
    if ns.hui and ns.hui.MakeSolidChip then
        card.chip = ns.hui.MakeSolidChip(card, host:GetFrameLevel() + 3)
        card.chip:SetPoint("TOPRIGHT", card, "TOPRIGHT", -8, -7)
    end
    card.act = ns.CreateButton(card)
    card.act:SetSize(74, 22)
    card.act:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -8, 8)
    card.act:SetScript("OnClick", function()
        ns.PlaySound(1)
        if card.onAct then card.onAct() end
        if O.Refresh then O.Refresh() end
    end)
    card.act:SetScript("OnEnter", function()
        if card.hint then Tip(card.act, card.hint, nil) end
    end)
    card.act:SetScript("OnLeave", HideTip)
    card.act:Hide()
    card.act2 = ns.CreateButton(card)
    card.act2:SetSize(74, 22)
    card.act2:SetPoint("BOTTOMRIGHT", card.act, "BOTTOMLEFT", -6, 0)
    card.act2:SetScript("OnClick", function()
        ns.PlaySound(1)
        if card.onAct2 then card.onAct2() end
        if O.Refresh then O.Refresh() end
    end)
    card.act2:SetScript("OnEnter", function()
        if card.hint2 then Tip(card.act2, card.hint2, nil) end
    end)
    card.act2:SetScript("OnLeave", HideTip)
    card.act2:Hide()
    card.act3 = ns.CreateButton(card)
    card.act3:SetSize(74, 22)
    card.act3:SetScript("OnClick", function()
        ns.PlaySound(1)
        if card.onAct3 then card.onAct3() end
        if O.Refresh then O.Refresh() end
    end)
    card.act3:SetScript("OnEnter", function()
        if card.hint3 then Tip(card.act3, card.hint3, nil) end
    end)
    card.act3:SetScript("OnLeave", HideTip)
    card.act3:Hide()
    card.stat = card:CreateFontString(nil, "OVERLAY")
    card.stat:SetFont(ns.FONT, 12, "")
    card.stat:SetPoint("RIGHT", card.act, "LEFT", -8, 0)
    card.stat:SetJustifyH("RIGHT")
    card.stat:SetWordWrap(false)
    card.stat:SetWidth(150)
    card.stat:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
    card.stat:Hide()
    card.status = card:CreateFontString(nil, "OVERLAY")
    card.status:SetFont(ns.FONT, 14, "")
    card.status:SetPoint("LEFT", card.title, "RIGHT", 8, 0)
    card.status:SetJustifyH("LEFT")
    card.status:SetWordWrap(false)
    card.status:SetWidth(150)
    card.status:SetTextColor(_G.DF_NS.VisualComp.RGB(DIM[1], DIM[2], DIM[3]))
    card.status:Hide()
    card.editField = CreateFrame("Frame", nil, card, "BackdropTemplate")
    card.editField:SetHeight(22)
    card.editField:SetPoint("TOPLEFT", card, "TOPLEFT", 50, -30)
    card.editField:SetPoint("TOPRIGHT", card, "TOPRIGHT", -10, -30)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        ns.hui.BuildRoundedBG(card.editField, 5, ns.hui.layer.L2, "both", true, 1)
    end
    card.edit = CreateFrame("EditBox", nil, card.editField)
    card.edit:SetAllPoints(card.editField)
    card.edit:SetAutoFocus(false)
    card.edit:SetFont(ns.FONT, 12, "")
    card.edit:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
    card.edit:SetTextInsets(6, 6, 0, 0)
    card.edit.ph = card.editField:CreateFontString(nil, "OVERLAY")
    card.edit.ph:SetFont(ns.FONT, 12, "")
    card.edit.ph:SetPoint("LEFT", card.editField, "LEFT", 8, 0)
    card.edit.ph:SetTextColor(_G.DF_NS.VisualComp.RGB(DIM[1], DIM[2], DIM[3]))
    card.edit.ph:SetText(L["输入目标名字"])
    card.edit:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    card.edit:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    card.edit:SetScript("OnTextChanged", function(self)
        if self.__dfSet then return end
        local name = (self:GetText() or ""):match("^%s*(.-)%s*$") or ""
        if name == "" then self.ph:Show() else self.ph:Hide() end
        if card.__dfStatusShown and card.status then
            card.status:SetText((name ~= "" and name) or L["未设置"])
        end
        local db = ns.DB and ns.DB()
        if db then
            db.ui = db.ui or {}
            db.ui.statusCard = db.ui.statusCard or {}
            db.ui.statusCard.targetName = name
            db.ui.statusCard.iconKind = nil
            db.ui.statusCard.iconDisp = nil
            db.ui.statusCard.iconUnit = nil
            db.ui.statusCard.iconGuid = nil
            db.ui.statusCard.iconDispTried = nil
        end
        if O.SyncPing then O.SyncPing() end
    end)
    if ns.ForeverSkin and ns.ForeverSkin.Register then
        ns.ForeverSkin.Register(card.editField, "search", { edit = card.edit })
        if ns.ForeverSkin.SearchIcon then ns.ForeverSkin.SearchIcon(card.editField, card.edit, card.edit.ph) end
    end
    card.editField:Hide()
    card.guide = card:CreateFontString(nil, "OVERLAY")
    card.guide:SetFont(ns.FONT, 12, "")
    card.guide:SetPoint("TOPLEFT", card, "TOPLEFT", 50, -56)
    card.guide:SetJustifyH("LEFT")
    card.guide:SetWordWrap(false)
    card.guide:SetWidth(PANEL_W - PAD * 2 - 60)
    card.guide:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
    card.guide:Hide()
    MakeRareBtn(card)
    cards[i] = card
    return card
end

local function PaintStatusCard(card, it)
    if card.editField then card.editField:Show() end
    local eb = card.edit
    if eb and eb.HasFocus and eb:HasFocus() then
        eb:Show()
        return StatusCardH()
    end
    card.title:SetText(it.title or L["状态卡"])
    card.text:SetText("")
    card.text:Hide()
    card.name:SetText("")
    card.name:Hide()
    if card.chip then card.chip:Hide() end
    card.act:Hide()
    card.act2:Hide()
    card.act3:Hide()
    card.stat:Hide()
    card.onAct, card.onAct2, card.onAct3 = nil, nil, nil
    card.hint, card.hint2, card.hint3 = nil, nil, nil
    card.cardHint = nil
    card.__dfStatusShown = true
    card:EnableMouse(false)
    card:SetScript("OnEnter", nil)
    card:SetScript("OnLeave", nil)
    local hasRare = type(O.rareList) == "table" and #O.rareList > 0
    if it.icon then
        card.icon:ClearAllPoints()
        card.icon:SetPoint("TOPLEFT", card, "TOPLEFT", 10, -10)
        local db = ns.DB and ns.DB()
        local sc = db and db.ui and db.ui.statusCard
        local kind = sc and sc.iconKind
        local disp = sc and sc.iconDisp
        if (not kind) and sc and type(sc.targetName) == "string" and sc.targetName ~= "" and sc.iconDispTried ~= sc.targetName then
            sc.iconDispTried = sc.targetName
            local d = RareDispFor(sc.targetName)
            if d then
                sc.iconKind = "disp"
                sc.iconDisp = d
                kind = "disp"
                disp = d
            end
        end
        if (not kind) and sc and type(sc.targetName) == "string" and sc.targetName ~= "" then
            local okg, g = pcall(function()
                if UnitExists("target") and UnitName("target") == sc.targetName then return UnitGUID("target") end
            end)
            if okg and g then
                sc.iconKind = "guid"
                sc.iconGuid = g
                kind = "guid"
            end
        end
        local shownPortrait = false
        if (kind == "disp") and disp and type(SetPortraitTextureFromCreatureDisplayID) == "function" then
            card.icon:SetTexCoord(0, 1, 0, 1)
            shownPortrait = pcall(SetPortraitTextureFromCreatureDisplayID, card.icon, disp)
        elseif (kind == "guid") and sc and sc.iconGuid and type(UnitTokenFromGUID) == "function" and type(SetPortraitTexture) == "function" then
            local ok2, tok = pcall(UnitTokenFromGUID, sc.iconGuid)
            if ok2 and tok then
                card.icon:SetTexCoord(0, 1, 0, 1)
                shownPortrait = pcall(SetPortraitTexture, card.icon, tok)
            end
            if not shownPortrait and card.__dfPortrait then shownPortrait = true end
        end
        if shownPortrait then
            card.__dfPortrait = true
        else
            card.__dfPortrait = false
            card.icon:SetTexture(it.icon)
            card.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        end
        card.icon:Show()
    else
        card.icon:Hide()
    end
    local name = StatusName()
    local tw = card.title:GetStringWidth() or 40
    card.title:SetWidth(tw + 4)
    card.status:ClearAllPoints()
    card.status:SetPoint("LEFT", card.title, "RIGHT", 8, 0)
    local avail = (PANEL_W - PAD * 2) - (50 + tw + 4 + 8) - 10
    if avail < 40 then avail = 40 end
    card.status:SetWidth(avail)
    card.status:SetText((name ~= "" and name) or L["未设置"])
    card.status:Show()
    if card.guide then
        card.guide:SetText(L["填好名字后，右键待办圆球"])
        card.guide:Show()
    end
    eb.__dfSet = true
    eb:SetText(name)
    eb.__dfSet = false
    if name == "" then eb.ph:Show() else eb.ph:Hide() end
    eb:Show()
    if card.rareBtn then
        if card.rareBtn.t2 then card.rareBtn.t2:SetText(hasRare and "稀有" or "目标") end
        card.rareBtn:Show()
    end
    SetOffOverlay(card, card.icon, "statusCard", nil, L["已永久关闭该提醒"])
    return StatusCardH()
end

local INSTANCE_CARD_H = 138

local BOSS_CELL = 24
local BOSS_GAP = 5
local BOSS_LOOT_ROWS = 5
local BOSS_LOOT_RH = 20

O.BossFallbackIcon = function(cn)
    cn = tostring(cn or "")
    if cn:find("图纸", 1, true) or cn:find("配方", 1, true) or cn:find("设计", 1, true) or cn:find("图样", 1, true) then
        return "Interface\\Icons\\INV_Scroll_03"
    end
    if cn:find("小怪", 1, true) or cn:find("动物", 1, true) or cn:find("小猪", 1, true) or cn:find("野兽", 1, true) then
        return "Interface\\Icons\\Ability_Hunter_Pet_Boar"
    end
    return nil
end

O.BossKindOf = function(cn, lv)
    cn = tostring(cn or "")
    lv = tostring(lv or "")
    if lv:find("稀有", 1, true) or lv:find("Rare", 1, true) then return "rare" end
    if lv:find("副本内任意敌人", 1, true) or cn:find("小怪", 1, true) or cn:find("动物", 1, true) or cn:find("小猪", 1, true) or cn:find("野兽", 1, true) then return "trash" end
    if lv:find("宝箱或物件", 1, true) or cn:find("图纸", 1, true) or cn:find("配方", 1, true) or cn:find("设计", 1, true) or cn:find("图样", 1, true) then return "plans" end
    if lv:find("任务召唤", 1, true) or lv:find("共享", 1, true) then return "other" end
    return "boss"
end

O.BossGroupSplit = function(list)
    local main, rest = {}, {}
    for i = 1, #list do
        local b = list[i]
        if b.kind == "boss" then main[#main + 1] = b else rest[#rest + 1] = b end
    end
    return main, rest
end

local function BossCardList(id)
    local src = ns.DungeonLoot and ns.DungeonLoot[id]
    if type(src) ~= "table" then return nil end
    local models = ns.BossModelDisplay and ns.BossModelDisplay[id]
    local out = {}
    for i = 1, #src do
        local b = src[i]
        if type(b) == "table" and b[1] then
            local en = b[1]
            local disp = models and models[en] or tonumber(b[4]) or nil
            if not disp and O.BossFallbackIcon then disp = O.BossFallbackIcon(b[2] or en) end
            out[#out + 1] = {
                en = en, cn = b[2] or en, lv = b[3] or "", disp = disp,
                drops = b[5] or {},
                kind = O.BossKindOf(b[2], b[3]),
            }
        end
    end
    if #out == 0 then return nil end
    return out
end

local function InstanceCardH()
    local add = 0
    if O.__bossOpen and O.BossRowsH and O.CardInnerW then
        local cid = O.CurdungeonId and O.CurdungeonId()
        local bl = cid and BossCardList and BossCardList(cid)
        if bl then
            local main, rest = O.BossGroupSplit(bl)
            local h1 = (main and #main > 0) and O.BossRowsH(O.CardInnerW(O.__instCardFrame), #main) or 0
            local h2 = (rest and #rest > 0) and O.BossRowsH(O.CardInnerW(O.__instCardFrame), #rest) or 0
            add = h1 + h2 + ((h1 > 0 and h2 > 0) and 6 or 0) + 6
        end
    end
    return INSTANCE_CARD_H + add
end

O.BossLayout = function(n)
    n = n or 1
    local innerW = PANEL_W - PAD * 2 - 20
    local g = 6
    local MINC, MAXC = 14, 48
    local forced = tonumber(Cfg().bossCols) or 8
    if forced < 1 then forced = 8 end
    local cols
    if forced >= 1 then
        cols = math.min(forced, n)
    else
        local maxCols = 1
        while true do
            local c = maxCols + 1
            local cell = (innerW - (c + 1) * g) / c
            if cell < MINC or c > n then break end
            maxCols = c
        end
        cols = math.min(n, maxCols)
    end
    if cols < 1 then cols = 1 end
    local cell = (innerW - (cols + 1) * g) / cols
    if cell > MAXC then cell = MAXC end
    if cell < MINC then cell = MINC end
    local rowW = cols * cell + (cols - 1) * g
    local startX = 10 + (innerW - rowW) / 2
    return cell, cols, g, startX, (cell + g)
end

O.CardInnerW = function(card)
    local w = nil
    if card and card.GetWidth then
        local ok, v = pcall(card.GetWidth, card)
        if ok and type(v) == "number" and v > 0 then w = v end
    end
    if not w then w = PANEL_W - PAD * 2 end
    return w - 20
end

O.BossColsFor = function(innerW)
    local cols = math.max(1, math.floor((innerW + BOSS_GAP) / (BOSS_CELL + BOSS_GAP)))
    return cols
end

local function BossSecHeadH()
    return 16
end

local function BossSecRowsH(rows)
    if rows < 1 then rows = 1 end
    return BossSecHeadH() + rows * BOSS_CELL + (rows - 1) * BOSS_GAP
end

O.BossRowsH = function(innerW, n)
    n = tonumber(n) or 1
    if n < 1 then n = 1 end
    local cols = O.BossColsFor(innerW or (PANEL_W - PAD * 2 - 20))
    return BossSecRowsH(math.ceil(n / cols))
end

O.BossCols = function(n)
    local _, cols = O.BossLayout(n or 99)
    return cols
end

O.BossSecH = function(n, innerW)
    n = tonumber(n) or 1
    if n < 1 then n = 1 end
    local cols = O.BossColsFor(innerW or (PANEL_W - PAD * 2 - 20))
    return BossSecRowsH(math.ceil(n / cols)) + 6
end

local function BossPortraitSet(tex, disp)
    if not tex then return false end
    tex:SetTexCoord(0, 1, 0, 1)
    if type(disp) == "string" then
        tex:SetTexture(disp)
        tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        return true
    end
    if disp and type(SetPortraitTextureFromCreatureDisplayID) == "function" then
        if pcall(SetPortraitTextureFromCreatureDisplayID, tex, disp) then return true end
    end
    tex:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    return false
end

O.BossRoundMask = function(tex)
    if not tex or tex.__bossMask then return end
    local f = tex:GetParent()
    if not f or not f.CreateMaskTexture then return end
    local ok, m = pcall(f.CreateMaskTexture, f, "OVERLAY")
    if not ok or not m then return end
    pcall(m.SetTexture, m, "Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    pcall(m.SetAllPoints, m, tex)
    if pcall(tex.AddMaskTexture, tex, m) then tex.__bossMask = m end
end

O.BossAvatarRing = function(av)
    if not (av and av.legacyRing) then return end
    if ns.ForeverSkin and ns.ForeverSkin.IsActive() then
        if av.ring then av.ring:Hide() end
        av.legacyRing:SetSize((av:GetWidth() or BOSS_CELL) + 4, (av:GetHeight() or BOSS_CELL) + 4)
        av.legacyRing:SetAlpha(1)
        av.legacyRing:Show()
    else
        av.legacyRing:Hide()
        if av.ring then av.ring:Show() end
    end
end

O.PaintBossSection = function(card, slug, bosses, topOffset)
    if not card.bossSec then
        local sec = CreateFrame("Frame", nil, card)
        sec:SetPoint("TOPLEFT", card, "TOPLEFT", 0, 0)
        sec:SetPoint("TOPRIGHT", card, "TOPRIGHT", 0, 0)
        sec:SetFrameLevel(card:GetFrameLevel() + 2)
        card.bossSec = sec
        sec.avs = {}
        sec.head = sec:CreateFontString(nil, "OVERLAY")
        sec.head:SetFont(ns.FONT, 11, "")
        sec.head:SetJustifyH("LEFT")
        sec.head:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
        sec.tail = sec:CreateFontString(nil, "OVERLAY")
        sec.tail:SetFont(ns.FONT, 11, "")
        sec.tail:SetJustifyH("RIGHT")
        sec.tail:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
        sec.tail:SetText(L["点头像看掉落"])
        sec.head2 = sec:CreateFontString(nil, "OVERLAY")
        sec.head2:SetFont(ns.FONT, 11, "")
        sec.head2:SetJustifyH("LEFT")
        sec.head2:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
    end
    local sec = card.bossSec
    local cell = BOSS_CELL
    local gap = BOSS_GAP
    local headH = BossSecHeadH()
    local innerW = card.__dfInnerW or O.CardInnerW(card)
    local cols = O.BossColsFor(innerW)
    local main, rest = O.BossGroupSplit(bosses)
    local n1, n2 = #main, #rest
    local rows1 = n1 > 0 and math.ceil(n1 / cols) or 0
    local rows2 = n2 > 0 and math.ceil(n2 / cols) or 0
    local h = 0
    if rows1 > 0 then h = h + BossSecRowsH(rows1) end
    if rows2 > 0 then h = h + (rows1 > 0 and 6 or 0) + BossSecRowsH(rows2) end
    sec:ClearAllPoints()
    sec:SetPoint("TOPLEFT", card, "TOPLEFT", 10, -topOffset)
    sec:SetPoint("TOPRIGHT", card, "TOPRIGHT", -10, -topOffset)
    sec:SetHeight(h)
    sec:Show()
    local kd = (ns.MapModule and ns.MapModule.BossKilled) or nil
    local killed = 0
    for i = 1, n1 do
        if kd and kd(slug, main[i].en) then killed = killed + 1 end
    end
    local function placeHead(fs, text, y)
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", sec, "TOPLEFT", 0, y)
        fs:SetJustifyH("LEFT")
        fs:SetWordWrap(false)
        fs:SetText(text)
        fs:SetWidth(innerW)
        fs:Show()
    end
    local y = 0
    if rows1 > 0 then
        placeHead(sec.head, string.format(L["Boss %d / %d 已击杀"], killed, n1), y)
        y = y - BossSecRowsH(rows1)
        if rows2 > 0 then y = y - 6 end
    else
        sec.head:Hide()
    end
    if rows2 > 0 then
        placeHead(sec.head2, L["稀有 · 小怪 · 图纸"], y)
        y = y - BossSecRowsH(rows2)
    else
        sec.head2:Hide()
    end
    local tailY = 0
    if rows2 > 0 then tailY = y + BossSecRowsH(rows2) end
    if rows1 == 0 and rows2 == 0 then
        sec.tail:Hide()
    else
        sec.tail:ClearAllPoints()
        sec.tail:SetPoint("TOPRIGHT", sec, "TOPRIGHT", 0, tailY)
        sec.tail:SetJustifyH("RIGHT")
        sec.tail:SetWordWrap(false)
        sec.tail:SetWidth(innerW * 0.45)
        sec.tail:Show()
    end
    local idx = 0
    local function placeAv(boss, col, row, yBase)
        idx = idx + 1
        local av = sec.avs[idx]
        if not av then
            av = CreateFrame("Button", nil, sec)
            av.ring = av:CreateTexture(nil, "BACKGROUND")
            av.ring:SetAllPoints(av)
            av.ring:SetColorTexture(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3], 0.45))
            O.BossRoundMask(av.ring)
            av.portrait = av:CreateTexture(nil, "ARTWORK")
            av.portrait:SetPoint("TOPLEFT", av, "TOPLEFT", 1, -1)
            av.portrait:SetPoint("BOTTOMRIGHT", av, "BOTTOMRIGHT", -1, 1)
            av.portrait:SetTexCoord(0, 1, 0, 1)
            O.BossRoundMask(av.portrait)
            av.legacyRing = av:CreateTexture(nil, "ARTWORK", nil, 1)
            av.legacyRing:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\DFLegacyRing.tga")
            av.legacyRing:SetPoint("CENTER", av, "CENTER", 0, 0)
            av.legacyRing:SetSize(cell + 4, cell + 4)
            av.legacyRing:Hide()
            av.kill = av:CreateTexture(nil, "OVERLAY")
            av.kill:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CrossMark")
            av.kill:SetPoint("CENTER", av, "CENTER", 0, 0)
            av.kill:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.95, 0.15, 0.15))
            av.kill:Hide()
            av:SetScript("OnEnter", function(self)
                self.ring:SetColorTexture(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3], 0.95))
                if self.boss then Tip(self, self.boss.cn, L["点击头像查看该 Boss 的掉落"]) end
            end)
            av:SetScript("OnLeave", function(self)
                self.ring:SetColorTexture(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3], 0.45))
                HideTip()
            end)
            av:SetScript("OnClick", function(self)
                ns.PlaySound(1)
                if self.boss and O.OpenBossLoot then O.OpenBossLoot(self.boss) end
            end)
            sec.avs[idx] = av
        end
        av.boss = boss
        av:SetSize(cell, cell)
        av.kill:SetSize(cell - 4, cell - 4)
        BossPortraitSet(av.portrait, boss.disp)
        av.ring:SetColorTexture(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3], 0.45))
        O.BossAvatarRing(av)
        if kd and kd(slug, boss.en) then
            av.kill:Show()
            av.portrait:SetDesaturated(true)
            av.portrait:SetAlpha(0.55)
        else
            av.kill:Hide()
            av.portrait:SetDesaturated(false)
            av.portrait:SetAlpha(1)
        end
        av:ClearAllPoints()
        av:SetPoint("TOPLEFT", sec, "TOPLEFT", col * (cell + gap), -(headH + row * (cell + gap) + yBase))
        av:Show()
    end
    local yOff = 0
    if rows1 > 0 then
        for i = 1, n1 do
            placeAv(main[i], (i - 1) % cols, math.floor((i - 1) / cols), yOff)
        end
        yOff = BossSecRowsH(rows1) + 6
    end
    if rows2 > 0 then
        for i = 1, n2 do
            placeAv(rest[i], (i - 1) % cols, math.floor((i - 1) / cols), yOff)
        end
    end
    for i = idx + 1, #sec.avs do sec.avs[i]:Hide() end
    return h + 6
end

O.RefreshBossRings = function()
    if type(cards) ~= "table" then return end
    for _, card in pairs(cards) do
        local sec = card and card.bossSec
        if sec and sec.avs then
            for _, av in ipairs(sec.avs) do
                if av.legacyRing then O.BossAvatarRing(av) end
            end
        end
    end
end

if ns.ForeverSkin and ns.ForeverSkin.OnChange then
    ns.ForeverSkin.OnChange(function() O.RefreshBossRings() end)
end

fmtNum = function(n)
    n = math.floor(tonumber(n) or 0)
    local s = tostring(n)
    local k
    repeat
        s, k = s:gsub("^(%d+)(%d%d%d)", "%1,%2")
    until k == 0
    return s
end

local GOLD_ICON = "Interface\\MoneyFrame\\UI-GoldIcon"
local SILVER_ICON = "Interface\\MoneyFrame\\UI-SilverIcon"
local COPPER_ICON = "Interface\\MoneyFrame\\UI-CopperIcon"
coinStr = function(c)
    c = math.floor(tonumber(c) or 0)
    if c < 0 then c = 0 end
    local g = math.floor(c / 10000)
    local s = math.floor((c % 10000) / 100)
    local b = c % 100
    local out
    if g > 0 then
        out = g .. "|T" .. GOLD_ICON .. ":14:14:0:0|t" .. s .. "|T" .. SILVER_ICON .. ":14:14:0:0|t"
    elseif s > 0 then
        out = s .. "|T" .. SILVER_ICON .. ":14:14:0:0|t" .. b .. "|T" .. COPPER_ICON .. ":14:14:0:0|t"
    else
        out = b .. "|T" .. COPPER_ICON .. ":14:14:0:0|t"
    end
    return out
end

O.coinShort = function(c)
    c = math.floor(tonumber(c) or 0)
    if c < 0 then c = 0 end
    local g = math.floor(c / 10000)
    local s = math.floor((c % 10000) / 100)
    local b = c % 100
    if g > 0 then
        if s > 0 then return g .. "|T" .. GOLD_ICON .. ":12:12:0:0|t" .. s .. "|T" .. SILVER_ICON .. ":12:12:0:0|t" end
        return g .. "|T" .. GOLD_ICON .. ":12:12:0:0|t"
    elseif s > 0 then
        if b > 0 then return s .. "|T" .. SILVER_ICON .. ":12:12:0:0|t" .. b .. "|T" .. COPPER_ICON .. ":12:12:0:0|t" end
        return s .. "|T" .. SILVER_ICON .. ":12:12:0:0|t"
    end
    return b .. "|T" .. COPPER_ICON .. ":12:12:0:0|t"
end

EnsureOffOverlay = function(host)
    if not host.__offBtn then
        local b = CreateFrame("Button", nil, host, "BackdropTemplate")
        b:SetFrameLevel((host:GetFrameLevel() or 1) + 8)
        b:Hide()
        if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
            ns.hui.BuildRoundedBG(b, 5, ns.hui.layer.L1, "both", true, 1)
        end
        b.t1 = b:CreateFontString(nil, "OVERLAY")
        b.t1:SetFont(ns.FONT, 10, "")
        b.t1:SetPoint("TOP", b, "TOP", 0, -3)
        b.t1:SetTextColor(_G.DF_NS.VisualComp.RGB(0.92, 0.34, 0.32))
        b.t1:SetText(L["永久"])
        b.t2 = b:CreateFontString(nil, "OVERLAY")
        b.t2:SetFont(ns.FONT, 10, "")
        b.t2:SetPoint("BOTTOM", b, "BOTTOM", 0, 3)
        b.t2:SetTextColor(_G.DF_NS.VisualComp.RGB(0.92, 0.34, 0.32))
        b.t2:SetText(L["关闭"])
        b:SetScript("OnClick", function()
            ns.PlaySound(1)
            if b.ownerAction then
                b.ownerAction()
            elseif b.ownerKey then
                local zc = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
                if zc then zc[b.ownerKey] = false end
            end
            O.ShowToastMsg(b.msg or L["已永久关闭该提醒"])
            if O.Refresh then O.Refresh() end
        end)
        b:SetScript("OnEnter", function()
            b:Show()
            Tip(b, L["永久关闭"], L["永久关闭该提醒，可在待办设置里重新开启"])
        end)
        b:SetScript("OnLeave", function()
            HideTip()
            if not host:IsMouseOver() then b:Hide() end
        end)
        host.__offBtn = b
        host:HookScript("OnEnter", function()
            if host.__offBtn and host.__offBtn.__on then host.__offBtn:Show() end
        end)
        host:HookScript("OnLeave", function()
            if host.__offBtn and not host.__offBtn:IsMouseOver() then host.__offBtn:Hide() end
        end)
        host.__offT = 0
        host:HookScript("OnUpdate", function(_, el)
            local ob = host.__offBtn
            if not ob or not ob.__on or not host:IsShown() then return end
            host.__offT = (host.__offT or 0) + (tonumber(el) or 0)
            if host.__offT < 0.1 then return end
            host.__offT = 0
            if host:IsMouseOver() or ob:IsMouseOver() then ob:Show() else ob:Hide() end
        end)
    end
    return host.__offBtn
end

SetOffOverlay = function(host, icon, key, action, msg)
    local b = EnsureOffOverlay(host)
    local changed = (b.ownerKey ~= key) or (b.ownerAction ~= action)
    b.ownerKey = key
    b.ownerAction = action
    b.msg = msg
    b.__on = (key ~= nil) or (action ~= nil)
    if b.__on then
        b:ClearAllPoints()
        b:SetAllPoints(icon)
        if host:IsMouseOver() or b:IsMouseOver() then b:Show() elseif changed then b:Hide() end
    else
        b:Hide()
    end
end

local function durStr(sec)
    sec = math.floor(tonumber(sec) or 0)
    if sec < 0 then sec = 0 end
    local m = math.floor(sec / 60)
    local s = sec % 60
    if m >= 60 then
        return string.format("%d小时%d分", math.floor(m / 60), m % 60)
    end
    return string.format("%d分%02d秒", m, s)
end

local CLAB = (_G.DF_NS.VisualComp.Code("f2f5fa"))
_G.DF_NS.VisualComp.OnRefresh(function()
    CLAB = _G.DF_NS.VisualComp.Text(CLAB)
end)
local function ThemeHex()
    local c = ACC or { 0x46 / 255, 0xbf / 255, 0x72 / 255 }
    return _G.DF_NS.VisualComp.CodeRGB(c[1] or 0, c[2] or 0, c[3] or 0)
end
local TOGGLE_DIM = { 0.63, 0.65, 0.68 }
local function PaintToggle(bb, on)
    if not (bb and bb.t1) then return end
    local c = on and ACC or TOGGLE_DIM
    bb.t1:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
    bb.t2:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
end
O.PaintToggle = PaintToggle

local function MakeToggle(card, text, kind)
    local bb = ns.CreateButton(card)
    bb.cs = (bb.GetFontString and bb:GetFontString()) or nil
    if bb.cs then bb.cs:Hide() end
    bb.t1 = bb:CreateFontString(nil, "OVERLAY")
    bb.t1:SetFont(ns.FONT, 11, "")
    bb.t1:SetPoint("CENTER", bb, "CENTER", 0, 0)
    bb.t1:SetJustifyH("CENTER")
    bb.t2 = bb.t1
    bb.t1:SetText(text)
    bb.kind = kind
    bb:SetFrameLevel(card:GetFrameLevel() + 6)
    PaintToggle(bb, false)
    return bb
end

O.EnsureWinToggle = function(card)
    if card.winBtn then return card.winBtn end
    local bb = MakeToggle(card, L["独立窗口"], "win")
    bb:SetScript("OnClick", function()
        ns.PlaySound(1)
        O.ToggleBossWin(not O.__bossWinOn)
    end)
    bb:SetScript("OnEnter", function() Tip(bb, L["独立窗口"], L["点击打开或收起独立的副本追踪窗口"]) end)
    bb:SetScript("OnLeave", HideTip)
    card.winBtn = bb
    return bb
end

O.EnsureBossToggle = function(card)
    if card.bossBtn then return card.bossBtn end
    local bb = MakeToggle(card, L["Boss 详情"], "boss")
    bb:SetScript("OnClick", function()
        ns.PlaySound(1)
        O.__bossOpen = not O.__bossOpen
        if O.Refresh then O.Refresh() end
        if bw and bw:IsShown() then O.PaintBossWin() end
    end)
    bb:SetScript("OnEnter", function() Tip(bb, L["Boss 详情"], L["点击展开或收起本副本的 Boss 掉落"]) end)
    bb:SetScript("OnLeave", HideTip)
    card.bossBtn = bb
    return bb
end

O.EnsureLogToggle = function(card)
    if card.logBtn then return card.logBtn end
    local bb = MakeToggle(card, L["副本记录"], "log")
    bb:SetScript("OnClick", function()
        ns.PlaySound(1)
        if O.OpenInstanceLog then O.OpenInstanceLog() end
    end)
    bb:SetScript("OnEnter", function() Tip(bb, L["副本记录"], L["查看副本记录"]) end)
    bb:SetScript("OnLeave", HideTip)
    card.logBtn = bb
    return bb
end

O.HideInstanceExtras = function(card)
    if not card then return end
    local g = card.s2
    if g then
        if g.sub then g.sub:Hide() end
        if g.barBg then g.barBg:Hide() end
        if g.bar then g.bar:Hide() end
        if g.capL then g.capL:Hide() end
        if g.capR then g.capR:Hide() end
        if g.boxFrame then
            g.boxFrame:Hide()
            for i = 1, 4 do
                local c = g.cells and g.cells[i]
                if c then
                    c.lab:Hide()
                    c.val:Hide()
                    c.sep:Hide()
                end
            end
        end
    end
    if card.bossBtn then card.bossBtn:Hide() end
    if card.winBtn then card.winBtn:Hide() end
    if card.logBtn then card.logBtn:Hide() end
    if card.bossSec then card.bossSec:Hide() end
    if card.winClose then card.winClose:Hide() end
end

O.PaintInstanceCard = function(card, it)
    local s = it.snap or {}
    if not it.win then O.__instCardFrame = card end
    O.HideInstanceExtras(card)
    local PADX = 10
    local innerW = O.CardInnerW(card)
    card.__dfInnerW = innerW
    local greenOn = { 0x46 / 255, 0xbf / 255, 0x72 / 255 }
    local redOn = { 0.89, 0.33, 0.31 }

    card.title:SetText(s.name or L["副本"])
    if O.SetRowArt then O.SetRowArt(card.icon, s.name, s.slug) else card.icon:SetTexture("Interface\\Icons\\INV_Misc_Map_01") end
    local iconSz = 36
    card.icon:SetSize(iconSz, iconSz)
    card.icon:ClearAllPoints()
    card.icon:SetPoint("TOPLEFT", card, "TOPLEFT", PADX, -10)
    card.icon:Show()

    if card.chip then card.chip:Hide() end
    local hideAll = { "text", "lockL", "lockR", "bL", "bV", "bDiv", "rLab", "rBig", "rCd", "rCol", "dur", "gear", "stat", "status", "guide", "edit", "act", "act2", "act3" }
    for i = 1, #hideAll do
        local f = card[hideAll[i]]
        if f then f:Hide() end
    end
    if card.ichips then
        for q = 1, #card.ichips do card.ichips[q]:Hide() end
    end

    if not card.s2 then
        local g = {}
        g.sub = card:CreateFontString(nil, "OVERLAY")
        g.sub:SetFont(ns.FONT, 14, "")
        g.sub:SetJustifyH("LEFT")
        g.sub:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
        if ns.hui and ns.hui.BuildCapsule then
            g.barBg = CreateFrame("Frame", nil, card)
            ns.hui.BuildCapsule(g.barBg, 3, { 1, 1, 1, 0.10 })
            g.bar = CreateFrame("Frame", nil, card)
            g.barPieces = ns.hui.BuildCapsule(g.bar, 3, { 0x46 / 255, 0xbf / 255, 0x72 / 255, 1 })
        else
            g.barBg = card:CreateTexture(nil, "ARTWORK")
            g.barBg:SetColorTexture(1, 1, 1, 0.10)
            g.bar = card:CreateTexture(nil, "OVERLAY")
        end
        g.capL = card:CreateFontString(nil, "OVERLAY")
        g.capL:SetFont(ns.FONT, 14, "")
        g.capL:SetJustifyH("LEFT")
        g.capL:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
        g.capR = card:CreateFontString(nil, "OVERLAY")
        g.capR:SetFont(ns.FONT, 14, "")
        g.capR:SetJustifyH("RIGHT")
        g.boxFrame = CreateFrame("Frame", nil, card)
        if ns.hui and ns.hui.BuildRoundedBG then
            ns.hui.BuildRoundedBG(g.boxFrame, 6, ns.hui.layer.L1, "both", false)
        else
            local t = g.boxFrame:CreateTexture(nil, "BACKGROUND")
            t:SetAllPoints(g.boxFrame)
            t:SetColorTexture(1, 1, 1, 0.04)
        end
        g.cells = {}
        for i = 1, 4 do
            local c = {}
            c.lab = g.boxFrame:CreateFontString(nil, "OVERLAY")
            c.lab:SetFont(ns.FONT, 14, "")
            c.lab:SetJustifyH("CENTER")
            c.lab:SetWordWrap(false)
            c.lab:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
            c.val = g.boxFrame:CreateFontString(nil, "OVERLAY")
            c.val:SetFont(ns.FONT, 14, "")
            c.val:SetJustifyH("CENTER")
            c.val:SetWordWrap(false)
            c.val:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
            c.sep = g.boxFrame:CreateTexture(nil, "ARTWORK")
            c.sep:SetColorTexture(1, 1, 1, 0.08)
            g.cells[i] = c
        end
        card.s2 = g
    end
    local g = card.s2

    local dl = s.diffLabel or ""
    local dlTxt = ""
    if dl == "H" then
        dlTxt = (_G.DF_NS.VisualComp.Code("ff5a5a") .. "H|r")
    elseif dl == "M" then
        dlTxt = (_G.DF_NS.VisualComp.Code("a335ee") .. "M|r")
    end
    card.title:ClearAllPoints()
    card.title:SetPoint("TOPLEFT", card, "TOPLEFT", PADX + iconSz + 10, -11)
    card.title:SetText(s.name or L["副本"])
    card.title:SetWidth(innerW - iconSz - 10 - 44)
    if dlTxt ~= "" then
        card.name:SetText(dlTxt)
        card.name:ClearAllPoints()
        card.name:SetPoint("LEFT", card.title, "RIGHT", 6, 0)
        card.name:Show()
    end
    if card.name then card.name:SetText("") card.name:Hide() end

    local secs = tonumber(s.seconds) or 0
    local timeTxt = string.format("%d:%02d", math.floor(secs / 60), secs % 60)
    g.sub:ClearAllPoints()
    g.sub:SetPoint("TOPRIGHT", card, "TOPRIGHT", -PADX, -12)
    g.sub:SetJustifyH("RIGHT")
    g.sub:SetWidth(40)
    g.sub:SetText(timeTxt)
    g.sub:Show()

    local hc = tonumber(s.hourCount) or 0
    local hl = tonumber(s.hourLimit) or 1
    if hl < 1 then hl = 1 end
    local full = hc >= hl
    local frac = hc / hl
    if frac > 1 then frac = 1 end
    local barY = -(10 + iconSz) - 2
    g.barBg:ClearAllPoints()
    g.barBg:SetPoint("TOPLEFT", card, "TOPLEFT", PADX, barY)
    g.barBg:SetPoint("TOPRIGHT", card, "TOPRIGHT", -PADX, barY)
    g.barBg:SetHeight(6)
    g.barBg:Show()
    g.bar:ClearAllPoints()
    g.bar:SetPoint("TOPLEFT", g.barBg, "TOPLEFT", 0, 0)
    g.bar:SetHeight(6)
    if g.barPieces then
        if frac <= 0 then
            g.bar:Hide()
        else
            g.bar:SetWidth(math.max(6, innerW * frac))
            g.bar:Show()
        end
        local c = full and redOn or greenOn
        for _, t in ipairs(g.barPieces) do
            t:SetVertexColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
            t:SetAlpha(1)
        end
    else
        g.bar:SetWidth(math.max(0.01, innerW * frac))
        if full then
            g.bar:SetColorTexture(_G.DF_NS.VisualComp.RGB(redOn[1], redOn[2], redOn[3], 1))
        else
            g.bar:SetColorTexture(_G.DF_NS.VisualComp.RGB(greenOn[1], greenOn[2], greenOn[3], 1))
        end
        g.bar:Show()
    end

    local capY = -(10 + 16) - 4
    g.capL:ClearAllPoints()
    g.capL:SetPoint("TOPLEFT", card, "TOPLEFT", PADX + iconSz + 10, capY)
    g.capL:SetWidth(innerW - iconSz - 10 - 80)
    g.capL:SetText(string.format(L["本小时 %d / %d 次"], hc, hl))
    g.capL:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
    g.capL:Show()
    g.capR:ClearAllPoints()
    g.capR:SetPoint("TOPRIGHT", card, "TOPRIGHT", -PADX, capY)
    g.capR:SetWidth(innerW * 0.4)
    if s.canEnter then
        g.capR:SetText(L["现在可进"])
        g.capR:SetTextColor(_G.DF_NS.VisualComp.RGB(greenOn[1], greenOn[2], greenOn[3]))
    else
        local na = tonumber(s.nextAvail) or 0
        local cd
        if na >= 60 then
            cd = tostring(math.ceil(na / 60)) .. L["分后可进"]
        else
            cd = tostring(na) .. L["秒后可进"]
        end
        g.capR:SetText(cd)
        g.capR:SetTextColor(_G.DF_NS.VisualComp.RGB(redOn[1], redOn[2], redOn[3]))
    end
    g.capR:Show()

    local zc = Cfg()
    local bossSlug = s.slug
    local cur = O.CurDungeonId and O.CurDungeonId()
    if cur and type(ns.DungeonLoot and ns.DungeonLoot[cur]) == "table" then
        bossSlug = cur
    else
        local drec = s.name and findDungeonRec(s.name) or nil
        if drec and drec.id and type(ns.DungeonLoot and ns.DungeonLoot[drec.id]) == "table" then
            bossSlug = drec.id
        end
    end
    local bosses = zc.bossDrop ~= false and bossSlug and BossCardList(bossSlug) or nil

    local lvNow = (type(UnitLevel) == "function") and (UnitLevel("player") or 0) or 0
    local capLv = 60
    if type(GetMaxPlayerLevel) == "function" then
        local okCap, vCap = pcall(GetMaxPlayerLevel)
        if okCap and type(vCap) == "number" and vCap > 0 then capLv = vCap end
    end
    local cells = {}
    cells[#cells + 1] = { L["击杀"], tostring(tonumber(s.kills) or 0) }
    if lvNow < capLv then
        cells[#cells + 1] = { L["经验"], "+" .. fmtNum(s.xp) }
    end
    cells[#cells + 1] = { L["金币"], O.coinShort(s.money) }
    local drec2 = (O.FindDungeon and O.FindDungeon(s.name)) or nil
    local dropsReal = drec2 and drec2.id and ns.RealTrack and ns.RealTrack.DungeonDropsReal and ns.RealTrack.DungeonDropsReal(drec2.id)
    if dropsReal then
        cells[#cells + 1] = { L["雷亚尔"], tostring(tonumber(s.real) or 0) }
    end
    local nCell = #cells
    card.__nCell = nCell
    local cellW = innerW / nCell
    local boxY = barY - 10
    local boxH = 40
    g.boxFrame:ClearAllPoints()
    g.boxFrame:SetPoint("TOPLEFT", card, "TOPLEFT", PADX, boxY)
    g.boxFrame:SetPoint("TOPRIGHT", card, "TOPRIGHT", -PADX, boxY)
    g.boxFrame:SetHeight(boxH)
    g.boxFrame:Show()
    for i = 1, nCell do
        local c = g.cells[i]
        local x = (i - 1) * cellW
        c.lab:ClearAllPoints()
        c.lab:SetPoint("TOP", g.boxFrame, "TOPLEFT", x + cellW / 2, -6)
        c.lab:SetWidth(cellW - 4)
        c.lab:SetText(cells[i][1] or "")
        c.lab:Show()
        c.val:ClearAllPoints()
        c.val:SetPoint("TOP", g.boxFrame, "TOPLEFT", x + cellW / 2, -20)
        c.val:SetWidth(cellW - 2)
        c.val:SetText(cells[i][2] or "")
        c.val:Show()
        c.sep:ClearAllPoints()
        if i > 1 then
            c.sep:SetPoint("TOPLEFT", g.boxFrame, "TOPLEFT", x, -6)
            c.sep:SetSize(1, boxH - 12)
            c.sep:Show()
        else
            c.sep:Hide()
        end
    end
    for i = nCell + 1, 4 do
        local c = g.cells[i]
        if c then
            c.lab:Hide()
            c.val:Hide()
            c.sep:Hide()
        end
    end

    local ch = (-boxY) + boxH + 10

    local bb, lb, wb
    if bosses then
        bb = O.EnsureBossToggle(card)
        bb:Show()
    elseif card.bossBtn then
        card.bossBtn:Hide()
    end
    lb = O.EnsureLogToggle(card)
    lb:Show()
    wb = O.EnsureWinToggle(card)
    wb:Show()

    if bosses and O.__bossOpen then
        ch = ch + (O.PaintBossSection(card, bossSlug, bosses, ch) or 0)
    elseif card.bossSec then
        card.bossSec:Hide()
    end

    local btns = {}
    if bb then btns[#btns + 1] = bb end
    btns[#btns + 1] = lb
    btns[#btns + 1] = wb
    local nBtn = #btns
    local gap = 6
    local bw = (innerW - (nBtn - 1) * gap) / nBtn
    local bh = 20
    for i = 1, nBtn do
        local b = btns[i]
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", card, "TOPLEFT", PADX + (i - 1) * (bw + gap), -ch)
        b:SetSize(bw, bh)
        if b == bb then
            PaintToggle(b, O.__bossOpen and true or false)
        elseif b == wb then
            local on = O.__bossWinOn and true or false
            local c = on and { 1.00, 0.78, 0.30 } or TOGGLE_DIM
            b.t1:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
        else
            PaintToggle(b, false)
        end
        b:Show()
    end
    ch = ch + bh + 10

    SetOffOverlay(card, card.icon, "instCard", nil, L["已永久关闭副本追踪卡"])
    return ch
end

function O.RefreshInstanceCard()
    local card = O.__instCardFrame
    local IT = ns.InstanceTrack
    if not IT then return false end
    if card and card.IsShown and card:IsShown() then
        local snap = IT.Snapshot()
        if not snap or not snap.has then return false end
        if current and type(current.items) == "table" then
            for i = 1, #current.items do
                local it = current.items[i]
                if it and it.kind == "instancecard" and it.snap then
                    it.snap = snap
                    it.canWithdraw = snap.canWithdraw
                end
            end
        end
        if O.PaintDynamicCard(card, snap) == false then
            if current then O.Update(current) elseif O.Refresh then O.Refresh() end
            return true
        end
        return true
    end
    if bw and bw:IsShown() then
        local snap = IT.Snapshot()
        if snap and snap.has then O.PaintDynamicCard(bw, snap) end
        return true
    end
    return false
end

function O.PaintDynamicCard(card, snap)
    if not (card and snap and card.s2) then return end
    local g = card.s2
    local secs = tonumber(snap.seconds) or 0
    local timeTxt = string.format("%d:%02d", math.floor(secs / 60), secs % 60)
    if g.sub then
        g.sub:SetText(timeTxt)
    end
    if g.capR then
        if snap.canEnter then
            g.capR:SetText(L["现在可进"])
            g.capR:SetTextColor(_G.DF_NS.VisualComp.RGB(0x46 / 255, 0xbf / 255, 0x72 / 255))
        else
            local na = tonumber(snap.nextAvail) or 0
            local cd
            if na >= 60 then
                cd = tostring(math.ceil(na / 60)) .. L["分后可进"]
            else
                cd = tostring(na) .. L["秒后可进"]
            end
            g.capR:SetText(cd)
            g.capR:SetTextColor(_G.DF_NS.VisualComp.RGB(0.89, 0.33, 0.31))
        end
    end
    local hc = tonumber(snap.hourCount) or 0
    local hl = tonumber(snap.hourLimit) or 1
    if hl < 1 then hl = 1 end
    local full = hc >= hl
    local frac = hc / hl
    if frac > 1 then frac = 1 end
    local innerW = card.__dfInnerW or O.CardInnerW(card)
    if g.bar then
        if g.barPieces then
            if frac <= 0 then
                g.bar:Hide()
            else
                g.bar:SetWidth(math.max(6, innerW * frac))
                g.bar:Show()
            end
            local r, gg, b = 0x46 / 255, 0xbf / 255, 0x72 / 255
            if full then r, gg, b = 0.89, 0.33, 0.31 end
            for _, t in ipairs(g.barPieces) do
                t:SetVertexColor(_G.DF_NS.VisualComp.RGB(r, gg, b))
                t:SetAlpha(1)
            end
        else
            g.bar:SetWidth(math.max(0.01, innerW * frac))
            if full then
                g.bar:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.89, 0.33, 0.31, 1))
            else
                g.bar:SetColorTexture(_G.DF_NS.VisualComp.RGB(0x46 / 255, 0xbf / 255, 0x72 / 255, 1))
            end
        end
    end
    if g.capL then g.capL:SetText(string.format(L["本小时 %d / %d 次"], hc, hl)) end
    if g.cells then
        local lvNow = (type(UnitLevel) == "function") and (UnitLevel("player") or 0) or 0
        local capLv = 60
        if type(GetMaxPlayerLevel) == "function" then
            local okCap, vCap = pcall(GetMaxPlayerLevel)
            if okCap and type(vCap) == "number" and vCap > 0 then capLv = vCap end
        end
        local cells = { tostring(tonumber(snap.kills) or 0) }
        if lvNow < capLv then cells[#cells + 1] = "+" .. fmtNum(snap.xp) end
        cells[#cells + 1] = O.coinShort(snap.money)
        local drec2 = (O.FindDungeon and O.FindDungeon(snap.name)) or nil
        if drec2 and drec2.id and ns.RealTrack and ns.RealTrack.DungeonDropsReal and ns.RealTrack.DungeonDropsReal(drec2.id) then
            cells[#cells + 1] = tostring(tonumber(snap.real) or 0)
        end
        if card.__nCell ~= #cells then return false end
        for i = 1, #cells do
            local c = g.cells[i]
            if c and c.val then c.val:SetText(cells[i]) end
        end
    end
    return true
end

local BL_W = 280
local BL_VIS = 8
local BL_RH = 34
local BL_GAP = 5
local BL_TOP = 68
local function BuildBossLoot()
    if bossLoot then return bossLoot end
    bossLoot = CreateFrame("Frame", "DFBossLootPanel", UIParent, "BackdropTemplate")
    bossLoot:SetSize(BL_W, BL_TOP + BL_VIS * (BL_RH + BL_GAP) + 34)
    bossLoot:SetFrameStrata("DIALOG")
    bossLoot:SetFrameLevel(panel and panel:GetFrameLevel() + 12 or 412)
    bossLoot:SetClampedToScreen(true)
    bossLoot:SetMovable(true)
    bossLoot:RegisterForDrag("LeftButton")
    bossLoot:EnableMouse(true)
    bossLoot:SetScript("OnDragStart", bossLoot.StartMoving)
    bossLoot:SetScript("OnDragStop", bossLoot.StopMovingOrSizing)
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
        ns.hui.SkinPopup(bossLoot, 10, "both", ns.hui.layer.L0)
        if ns.hui.SkinShadow then ns.hui.SkinShadow(bossLoot, nil, nil, 10) end
    end
    bossLoot:SetPoint("CENTER", UIParent, "CENTER", 0, 0)

    local cdBar = bossLoot:CreateTexture(nil, "OVERLAY", nil, 7)
    cdBar:SetColorTexture(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3], 0.9))
    cdBar:SetPoint("TOPLEFT", bossLoot, "TOPLEFT", 8, -2.5)
    cdBar:SetHeight(3)
    cdBar:SetWidth(BL_W - 16)
    bossLoot.cdBar = cdBar
    bossLoot.__cd = 30
    bossLoot:SetScript("OnUpdate", function(self, el)
        if not self:IsShown() then return end
        self.__acc = (self.__acc or 0) + (tonumber(el) or 0)
        if self.__acc < 0.1 then return end
        local dt = self.__acc
        self.__acc = 0
        if self:IsMouseOver() then
            self.__cd = 30
        else
            self.__cd = (self.__cd or 30) - dt
        end
        if self.__cd <= 0 then
            self.__cd = 0
            cdBar:SetWidth(0.01)
            self:Hide()
            return
        end
        cdBar:SetWidth(math.max(1, ((self:GetWidth() or BL_W) - 16) * (self.__cd / 30)))
    end)
    bossLoot:HookScript("OnShow", function(self)
        self.__cd = 30
        self.__acc = 0
        cdBar:SetWidth((self:GetWidth() or BL_W) - 16)
    end)

    bossLoot.portrait = bossLoot:CreateTexture(nil, "ARTWORK")
    bossLoot.portrait:SetSize(40, 40)
    bossLoot.portrait:SetPoint("TOPLEFT", bossLoot, "TOPLEFT", 14, -12)
    bossLoot.portrait:SetTexCoord(0, 1, 0, 1)

    local head = bossLoot:CreateFontString(nil, "OVERLAY")
    head:SetFont(ns.FONT, 16, "")
    head:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
    head:SetPoint("TOPLEFT", bossLoot, "TOPLEFT", 64, -12)
    bossLoot.head = head

    local cnt = bossLoot:CreateFontString(nil, "OVERLAY")
    cnt:SetFont(ns.FONT, 12, "")
    cnt:SetTextColor(_G.DF_NS.VisualComp.RGB(DIM[1], DIM[2], DIM[3]))
    cnt:SetPoint("LEFT", head, "RIGHT", 10, 0)
    bossLoot.cnt = cnt

    local close = CreateFrame("Button", nil, bossLoot, "BackdropTemplate")
    close:SetSize(22, 22)
    close:SetPoint("TOPRIGHT", bossLoot, "TOPRIGHT", -12, -12)
    close:SetFrameLevel(bossLoot:GetFrameLevel() + 3)
    if ns.hui and ns.hui.SkinButton then ns.hui.SkinButton(close, { noFrame = true }) end
    local ct = close:CreateTexture(nil, "ARTWORK")
    ct:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\textures\\YY_close")
    ct:SetSize(22, 22)
    ct:SetPoint("CENTER", close, "CENTER", 0, 0)
    ct:SetVertexColor(_G.DF_NS.VisualComp.RGB(GLYPH, GLYPH, GLYPH))
    close:SetScript("OnClick", function() bossLoot:Hide() end)
    close:SetScript("OnEnter", function() ct:SetVertexColor(1, 1, 1) end)
    close:SetScript("OnLeave", function() ct:SetVertexColor(_G.DF_NS.VisualComp.RGB(GLYPH, GLYPH, GLYPH)) end)
    bossLoot.closeBtn = close

    local filters = {}
    local fdefs = {
        { key = "all", text = L["全部"] },
        { key = "equip", text = L["装备"] },
        { key = "mat", text = L["材料"] },
    }
    local function TabStyle()
        if not bossLoot.filterButtons then return end
        for _, bt in ipairs(bossLoot.filterButtons) do
            if ns.hui and ns.hui.SetButtonSelected then
                ns.hui.SetButtonSelected(bt, bt.filterKey == bossLoot.filter, "main")
            end
        end
    end
    bossLoot.tabStyle = TabStyle
    for i = 1, #fdefs do
        local b = ns.CreateButton(bossLoot)
        b:SetSize(64, 22)
        b:SetPoint("TOPLEFT", bossLoot, "TOPLEFT", 64 + (i - 1) * 72, -38)
        b:SetText(fdefs[i].text)
        local bfs = b.GetFontString and b:GetFontString()
        if bfs then bfs:SetFont(ns.FONT, 13, "") end
        b.filterKey = fdefs[i].key
        b:SetScript("OnClick", function()
            ns.PlaySound(1)
            bossLoot.filter = b.filterKey
            bossLoot.offset = 0
            TabStyle()
            PaintBossLootRows()
        end)
        filters[#filters + 1] = b
    end
    bossLoot.filters = filters
    bossLoot.filterButtons = filters
    if bossLoot.filter == nil then bossLoot.filter = "all" end
    TabStyle()

    local grid = CreateFrame("Frame", nil, bossLoot)
    grid:SetPoint("TOPLEFT", bossLoot, "TOPLEFT", 8, -BL_TOP)
    grid:SetSize(BL_W - 16, BL_VIS * (BL_RH + BL_GAP) - BL_GAP)
    grid:EnableMouseWheel(true)
    grid:SetScript("OnMouseWheel", function(_, delta) O.ScrollBossLoot(delta) end)
    bossLoot.grid = grid

    local trackH = BL_VIS * (BL_RH + BL_GAP) - BL_GAP
    local track = CreateFrame("Frame", nil, bossLoot, "BackdropTemplate")
    if ns.hui and ns.hui.BuildCapsule then
        ns.hui.BuildCapsule(track, 3, ns.hui.layer.L2)
    else
        track:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        track:SetBackdropColor(0, 0, 0, 0.25)
        track:SetBackdropBorderColor(1, 1, 1, 0.08)
    end
    track:SetWidth(7)
    track:SetHeight(trackH)
    track:SetPoint("TOPRIGHT", bossLoot, "TOPRIGHT", -0.5, -BL_TOP)
    track:SetFrameLevel(bossLoot:GetFrameLevel() + 10)
    track:EnableMouseWheel(true)
    track:SetScript("OnMouseWheel", function(_, d) O.ScrollBossLoot(d) end)
    local thumb = CreateFrame("Button", nil, track)
    thumb:SetWidth(5)
    thumb:EnableMouse(true)
    local thTex
    if ns.hui and ns.hui.BuildCapsule then
        thTex = ns.hui.BuildCapsule(thumb, 2, ns.hui.layer.L4)
    else
        thTex = thumb:CreateTexture(nil, "OVERLAY")
        thTex:SetAllPoints()
        thTex:SetColorTexture(1, 1, 1, 0.30)
    end
    thumb:SetScript("OnEnter", function()
        if type(thTex) == "table" then
            local L5 = ns.hui.layer.L5
            for _, t in ipairs(thTex) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(L5[1], L5[2], L5[3])) end
        elseif thTex then thTex:SetColorTexture(1, 1, 1, 0.45) end
    end)
    thumb:SetScript("OnLeave", function()
        if type(thTex) == "table" then
            local L4 = ns.hui.layer.L4
            for _, t in ipairs(thTex) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(L4[1], L4[2], L4[3])) end
        elseif thTex then thTex:SetColorTexture(1, 1, 1, 0.30) end
    end)
    thumb:SetScript("OnMouseDown", function(self, b)
        if b ~= "LeftButton" or (bossLoot.maxOff or 0) <= 0 then return end
        local scale = track:GetEffectiveScale() or 1
        local cy0 = select(2, GetCursorPosition()) / scale
        local st0 = bossLoot.offset or 0
        self:SetScript("OnUpdate", function(s)
            local _, down = pcall(IsMouseButtonDown, "LeftButton")
            if down == false then s:SetScript("OnUpdate", nil); return end
            local cy = select(2, GetCursorPosition()) / scale
            local span = track:GetHeight() - 2 - thumb:GetHeight()
            if span <= 0 then return end
            local off = math.floor(st0 + (cy0 - cy) / span * (bossLoot.maxOff or 0) + 0.5)
            if off < 0 then off = 0 end
            if off > (bossLoot.maxOff or 0) then off = bossLoot.maxOff end
            if off ~= bossLoot.offset then bossLoot.offset = off; PaintBossLootRows() end
        end)
    end)
    thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    thumb:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    thumb:Hide()
    track:Hide()
    bossLoot.track = track
    bossLoot.thumb = thumb

    bossLoot.rows = {}
    bossLoot.filter = "all"
    bossLoot:Hide()
    O.__bossLoot = bossLoot
    return bossLoot
end

local function ItemIsEquip(id)
    local DG = ns.DungeonDG
    if not DG or not DG.ItemInfoInstant then return false end
    local _, _, _, _, _, classID = DG.ItemInfoInstant(id)
    return classID == 2 or classID == 4
end

O.ScrollBossLoot = function(delta)
    local f = O.__bossLoot
    if not f then return end
    local maxOff = f.maxOff or 0
    local off = (f.offset or 0) - delta * 2
    if off < 0 then off = 0 end
    if off > maxOff then off = maxOff end
    if off ~= f.offset then
        f.offset = off
        PaintBossLootRows()
    end
end

PaintBossLootRows = function()
    local f = O.__bossLoot
    if not f or not f.boss then return end
    local DG = ns.DungeonDG
    local drops = f.boss.drops or {}
    local vis = {}
    for i = 1, #drops do
        local it = drops[i]
        local id = it and it[1]
        if id then
            local eq = ItemIsEquip(id)
            local show = (f.filter == "all") or (f.filter == "equip" and eq) or (f.filter == "mat" and not eq)
            if show then vis[#vis + 1] = it end
        end
    end
    local total = #vis
    local shown = total
    if shown > BL_VIS then shown = BL_VIS end
    if shown < 1 then shown = 1 end
    local maxOff = total - BL_VIS
    if maxOff < 0 then maxOff = 0 end
    if not f.offset then f.offset = 0 end
    if f.offset > maxOff then f.offset = maxOff end
    if f.offset < 0 then f.offset = 0 end
    f.maxOff = maxOff

    local rowsArea = shown * (BL_RH + BL_GAP) - BL_GAP
    local bottomPad = 12
    local popH = BL_TOP + rowsArea + bottomPad
    f:SetHeight(popH)
    if f.grid then f.grid:SetSize(BL_W - 16, rowsArea) end

    local cw = BL_W - 16
    local rows = f.rows
    local grid = f.grid
    for i = 1, BL_VIS do
        local r = rows[i]
        if not r then
            r = CreateFrame("Button", nil, grid, "BackdropTemplate")
            r:SetSize(cw, BL_RH)
            r:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
            local okCard = false
            if ns.hui and ns.hui.HuiCardFX then okCard = ns.hui.HuiCardFX(r, 6, 1) end
            r.__okCard = okCard
            r.icon = r:CreateTexture(nil, "ARTWORK")
            r.icon:SetSize(26, 26)
            r.icon:SetPoint("LEFT", r, "LEFT", 6, 0)
            r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(r.icon) end
            r.name = r:CreateFontString(nil, "OVERLAY")
            r.name:SetFont(ns.FONT, 13, "")
            r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 40, -4)
            r.name:SetWidth(cw - 46)
            r.name:SetJustifyH("LEFT")
            r.name:SetWordWrap(false)
            r.meta = r:CreateFontString(nil, "OVERLAY")
            r.meta:SetFont(ns.FONT, 11, "")
            r.meta:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 40, 5)
            r.meta:SetWidth(cw - 46)
            r.meta:SetJustifyH("LEFT")
            r.meta:SetWordWrap(false)
            r:SetScript("OnEnter", function(self)
                if self.__okCard and ns.hui and ns.hui.HuiCardState then
                    ns.hui.HuiCardState(self, "hover")
                else
                    self:SetBackdropColor(1, 1, 1, 0.09)
                    self:SetBackdropBorderColor(1, 1, 1, 0.16)
                end
                if self.__it and DG and DG.ShowItemTip then DG.ShowItemTip(self, self.__it) end
            end)
            r:SetScript("OnLeave", function(self)
                if self.__okCard and ns.hui and ns.hui.HuiCardState then
                    ns.hui.HuiCardState(self, "norm")
                else
                    self:SetBackdropColor(1, 1, 1, 0.03)
                    self:SetBackdropBorderColor(1, 1, 1, 0.05)
                end
                HideTip()
            end)
            r:SetScript("OnClick", function(self, button)
                if DG and DG.ItemShiftClick then DG.ItemShiftClick(self, button) end
            end)
            rows[i] = r
        end
        local it = vis[f.offset + i]
        if it then
            local id = it[1]
            r.__it = it
            if r.__okCard and ns.hui and ns.hui.HuiCardState then
                ns.hui.HuiCardState(r, "norm")
            else
                r:SetBackdropColor(1, 1, 1, 0.03)
                r:SetBackdropBorderColor(1, 1, 1, 0.05)
            end
            r.icon:SetTexture(DG and DG.ItemIcon and DG.ItemIcon(id) or "Interface\\Icons\\INV_Misc_QuestionMark")
            if ns.hui and ns.hui.SetIconRing and DG then
                ns.hui.SetIconRing(r.icon, { ns.hui.QColor(DG.QualOf(id)) })
            end
            local nm, has = tostring(id), false
            if DG and DG.ItemName then nm, has = DG.ItemName(id) end
            r.name:SetText(nm or tostring(id))
            if has and DG then
                local cr, cg, cb = DG.QColor(DG.QualOf(id))
                r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb))
            else
                r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(0.55, 0.55, 0.55))
            end
            r.meta:SetText(DG and DG.ItemMeta and DG.ItemMeta(id) or "")
            r.meta:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", grid, "TOPLEFT", 0, -(i - 1) * (BL_RH + BL_GAP))
            r:Show()
        else
            r:Hide()
        end
    end
    for i = BL_VIS + 1, #rows do rows[i]:Hide() end

    if f.track and f.thumb then
        if total > BL_VIS and maxOff > 0 then
            f.track:ClearAllPoints()
            f.track:SetPoint("TOPRIGHT", f, "TOPRIGHT", -0.5, -BL_TOP)
            f.track:SetHeight(rowsArea)
            local trackH = rowsArea
            local thumbH = trackH * BL_VIS / total
            if thumbH < 18 then thumbH = 18 end
            if thumbH > trackH - 2 then thumbH = trackH - 2 end
            f.thumb:SetHeight(thumbH)
            local span = trackH - 2 - thumbH
            local frac = maxOff > 0 and (f.offset / maxOff) or 0
            f.thumb:ClearAllPoints()
            f.thumb:SetPoint("TOP", f.track, "TOP", 0, -(1 + frac * span))
            f.thumb:Show()
            f.track:Show()
        else
            f.thumb:Hide()
            f.track:Hide()
        end
    end
    f.cnt:SetText(tostring(total) .. " " .. L["掉落"])
end

O.AskBossLootItems = function()
    if not bossLoot or not bossLoot.boss then return end
    local DG = ns.DungeonDG
    local drops = bossLoot.boss.drops or {}
    local missing = false
    for i = 1, #drops do
        local id = drops[i] and drops[i][1]
        if id then
            local nm
            if DG and DG.ItemName then nm = DG.ItemName(id) end
            if nm == nil or nm == L["暂时没有客户端数据"] then
                missing = true
                if DG and DG.RequestItem then
                    DG.RequestItem(id)
                elseif C_Item and C_Item.RequestLoadItemDataByID then
                    pcall(C_Item.RequestLoadItemDataByID, id)
                end
                local fn = GetItemInfo or (C_Item and C_Item.GetItemInfo)
                if type(fn) == "function" then pcall(fn, id) end
            end
        end
    end
    if not missing then return end
    if not O.__bossItemEvt then
        local ev = CreateFrame("Frame")
        ev:RegisterEvent("GET_ITEM_INFO_RECEIVED")
        pcall(ev.RegisterEvent, ev, "ITEM_DATA_LOAD_RESULT")
        ev:SetScript("OnEvent", function()
            if bossLoot and bossLoot:IsShown() then
                if O.__bossItemT then return end
                O.__bossItemT = true
                if C_Timer and C_Timer.After then
                    C_Timer.After(0.05, function()
                        O.__bossItemT = nil
                        if bossLoot and bossLoot:IsShown() then PaintBossLootRows(); O.AskBossLootItems() end
                    end)
                else
                    O.__bossItemT = nil
                    PaintBossLootRows()
                end
            end
        end)
        O.__bossItemEvt = ev
    end
end

O.PlaceBossLoot = function(keepY)
    if not bossLoot then return end
    local sw = (UIParent.GetWidth and UIParent:GetWidth()) or 1920
    local sh = (UIParent.GetHeight and UIParent:GetHeight()) or 1080
    local w = bossLoot:GetWidth() or 560
    local h = bossLoot:GetHeight() or 424
    local M = 8
    local usePanel = panel and panel:IsShown()
    local anchor = usePanel and panel or orb
    if not anchor then
        bossLoot:ClearAllPoints()
        bossLoot:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        return
    end
    local al = anchor.GetLeft and anchor:GetLeft()
    local ar = anchor.GetRight and anchor:GetRight()
    local at = anchor.GetTop and anchor:GetTop()
    local ab = anchor.GetBottom and anchor:GetBottom()
    if not (al and ar and at and ab) then
        bossLoot:ClearAllPoints()
        bossLoot:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        return
    end
    local x = ar + M
    local left = false
    if x + w > sw - M then
        local x2 = al - M - w
        if x2 >= M then x = x2; left = true end
    end
    if x < M then x = M end
    local topY
    if keepY and bossLoot.GetTop then
        topY = bossLoot:GetTop()
    end
    if not topY then topY = at end
    if topY > sh - M then topY = sh - M end
    if topY - h < M then topY = M + h end
    if topY > sh - M then topY = sh - M end
    bossLoot:ClearAllPoints()
    bossLoot:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, topY)
end

function O.OpenBossLoot(boss)
    if not boss then return end
    BuildBossLoot()
    if O.EnsurePopupHooks then O.EnsurePopupHooks() end
    bossLoot.boss = boss
    bossLoot.filter = "all"
    bossLoot.offset = 0
    BossPortraitSet(bossLoot.portrait, boss.disp)
    bossLoot.head:SetText(boss.cn)
    if bossLoot.tabStyle then bossLoot.tabStyle() end
    PaintBossLootRows()
    bossLoot:Show()
    O.PlaceBossLoot()
    O.AskBossLootItems()
end

local LOG_W = 740
local LOG_VIS = 9
local LOG_RH = 34
local LOG_GAP = 5
local LOG_TOP = 72
local logWin, logRows, logSumR, logHeads, logOffset, logTab, logTabLock, logTabHist, logTabSet, logTrack, logThumb, logMaxOff
local logSetLabel, logSetVal, logSetMinus, logSetPlus, logSetHint

local function mmss(sec)
    sec = math.floor(tonumber(sec) or 0)
    if sec < 0 then sec = 0 end
    return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end

local function coinText(c)
    c = math.floor(tonumber(c) or 0)
    if c < 0 then c = 0 end
    local g = math.floor(c / 10000)
    local s = math.floor((c % 10000) / 100)
    local b = c % 100
    local o = ""
    if g > 0 then o = o .. g .. "金" end
    if s > 0 then o = o .. s .. "银" end
    if b > 0 then o = o .. b .. "铜" end
    if o == "" then o = "0" end
    return o
end

local function fmtTime(ts)
    ts = tonumber(ts) or 0
    if ts <= 0 then return "" end
    local ok, s = pcall(date, "%Y年%m月%d日%H:%M:%S", ts)
    if ok and s then return s end
    return ""
end

function findDungeonRec(name)
    local list = ns.DungeonData and ns.DungeonData.dungeons
    if not list or type(name) ~= "string" then return nil end
    for i = 1, #list do
        local d = list[i]
        if d.name == name or d.nameEn == name then return d end
    end
    local best
    for i = 1, #list do
        local d = list[i]
        if d.name and d.name ~= "" and (d.name:sub(1, #name) == name or name:sub(1, #d.name) == d.name) then
            if not best or (#d.name < #best.name) then best = d end
        end
    end
    return best
end

function O.FindDungeon(name)
    return findDungeonRec(name)
end

function O.SetRowArt(tex, name, slug)
    local DG = ns.DungeonDG or (ns.ProfHost and ns.ProfHost.DG)
    local list = ns.DungeonData and ns.DungeonData.dungeons
    local d
    if slug and list then
        for i = 1, #list do
            if list[i].id == slug then d = list[i] break end
        end
    end
    if not d then d = findDungeonRec(name) end
    local art
    if DG and DG.ArtOf and d then art = DG.ArtOf(d, "hero") end
    if art then
        tex:SetTexture(art)
        tex:SetTexCoord(0.376, 0.624, 0.30, 0.74)
    else
        tex:SetTexture("Interface\\Icons\\INV_Misc_Map_01")
        tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    end
end

local function logBuild()
    local f = CreateFrame("Frame", "DFInstLogPanel", UIParent, "BackdropTemplate")
    f:SetSize(LOG_W, LOG_TOP + LOG_VIS * (LOG_RH + LOG_GAP) + 48)
    f:SetFrameStrata("DIALOG")
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer then ns.hui.SkinPopup(f, 10, "both", ns.hui.layer.L0) end
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    local title = f:CreateFontString(nil, "OVERLAY")
    title:SetFont(ns.FONT, 16, "")
    title:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -12)
    title:SetText(L["副本记录"])
    title:SetTextColor(_G.DF_NS.VisualComp.RGB(0.95, 0.96, 0.98))
    logSumR = f:CreateFontString(nil, "OVERLAY")
    logSumR:SetFont(ns.FONT, 12, "")
    logSumR:SetPoint("TOPRIGHT", f, "TOPRIGHT", -12, -14)
    logSumR:SetJustifyH("RIGHT")
    logSumR:SetWidth(380)
    logSumR:SetTextColor(_G.DF_NS.VisualComp.RGB(DIM[1], DIM[2], DIM[3]))
    logHeads = {}
    local hx = { 36, 160, 314, 366, 404, 488, 588 }
    local hw = { 120, 150, 48, 34, 80, 96, 64 }
    local hj = { "CENTER", "CENTER", "CENTER", "CENTER", "CENTER", "CENTER", "CENTER" }
    for i = 1, 7 do
        local h = f:CreateFontString(nil, "OVERLAY")
        h:SetFont(ns.FONT, 14, "")
        h:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
        h:SetPoint("TOP", f, "TOPLEFT", hx[i] + hw[i] / 2, -44)
        h:SetWidth(hw[i])
        h:SetJustifyH(hj[i])
        logHeads[i] = h
    end
    local function TabStyle()
        local function paint(btn, on)
            if btn and btn.fs then
                if on then
                    btn.fs:SetTextColor(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3]))
                else
                    btn.fs:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
                end
            end
        end
        paint(logTabLock, logTab == "lock")
        paint(logTabHist, logTab == "hist")
        paint(logTabSet, logTab == "set")
    end
    logTab = logTab or "lock"
    logTabLock = CreateFrame("Button", nil, f, "BackdropTemplate")
    logTabLock:SetSize(110, 22)
    logTabLock:SetPoint("LEFT", title, "RIGHT", 10, 0)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then ns.hui.BuildRoundedBG(logTabLock, 6, ns.hui.layer.L1, "both", true, 1) end
    logTabLock.fs = logTabLock:CreateFontString(nil, "OVERLAY")
    logTabLock.fs:SetFont(ns.FONT, 13, "")
    logTabLock.fs:SetPoint("CENTER")
    logTabLock.fs:SetText(L["当前小时锁定"])
    logTabLock:SetScript("OnClick", function()
        ns.PlaySound(1)
        logTab = "lock"
        logOffset = 0
        TabStyle()
        O.RefreshInstLog()
    end)
    logTabHist = CreateFrame("Button", nil, f, "BackdropTemplate")
    logTabHist:SetSize(90, 22)
    logTabHist:SetPoint("LEFT", logTabLock, "RIGHT", 8, 0)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then ns.hui.BuildRoundedBG(logTabHist, 6, ns.hui.layer.L1, "both", true, 1) end
    logTabHist.fs = logTabHist:CreateFontString(nil, "OVERLAY")
    logTabHist.fs:SetFont(ns.FONT, 13, "")
    logTabHist.fs:SetPoint("CENTER")
    logTabHist.fs:SetText(L["历史记录"])
    logTabHist:SetScript("OnClick", function()
        ns.PlaySound(1)
        logTab = "hist"
        logOffset = 0
        TabStyle()
        O.RefreshInstLog()
    end)
    logTabSet = CreateFrame("Button", nil, f, "BackdropTemplate")
    logTabSet:SetSize(64, 22)
    logTabSet:SetPoint("LEFT", logTabHist, "RIGHT", 8, 0)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then ns.hui.BuildRoundedBG(logTabSet, 6, ns.hui.layer.L1, "both", true, 1) end
    logTabSet.fs = logTabSet:CreateFontString(nil, "OVERLAY")
    logTabSet.fs:SetFont(ns.FONT, 13, "")
    logTabSet.fs:SetPoint("CENTER")
    logTabSet.fs:SetText(L["设置"])
    logTabSet:SetScript("OnClick", function()
        ns.PlaySound(1)
        logTab = "set"
        logOffset = 0
        TabStyle()
        O.RefreshInstLog()
    end)
    logSetLabel = f:CreateFontString(nil, "OVERLAY")
    logSetLabel:SetFont(ns.FONT, 14, "")
    logSetLabel:SetPoint("TOPLEFT", f, "TOPLEFT", 20, -72)
    logSetLabel:SetTextColor(_G.DF_NS.VisualComp.RGB(0.9, 0.93, 0.97))
    logSetLabel:SetText(L["历史记录存储上限"])
    local function applyCap(delta)
        local zc = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
        if not zc then return end
        local c = (tonumber(zc.instLogCap) or 100) + delta
        if c < 10 then c = 10 end
        if c > 1000 then c = 1000 end
        zc.instLogCap = c
        if ns.InstanceTrack and ns.InstanceTrack.TrimCap then ns.InstanceTrack.TrimCap() end
        O.RefreshInstLog()
        if O.Refresh then O.Refresh() end
    end
    logSetMinus = ns.CreateButton(f)
    logSetMinus:SetSize(26, 20)
    logSetMinus:SetPoint("LEFT", logSetLabel, "RIGHT", 16, 0)
    logSetMinus:SetText("－")
    logSetMinus:SetScript("OnClick", function() ns.PlaySound(1); applyCap(-10) end)
    logSetVal = f:CreateFontString(nil, "OVERLAY")
    logSetVal:SetFont(ns.FONT, 14, "")
    logSetVal:SetPoint("LEFT", logSetMinus, "RIGHT", 8, 0)
    logSetVal:SetWidth(60)
    logSetVal:SetJustifyH("CENTER")
    logSetVal:SetTextColor(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3]))
    logSetPlus = ns.CreateButton(f)
    logSetPlus:SetSize(26, 20)
    logSetPlus:SetPoint("LEFT", logSetVal, "RIGHT", 8, 0)
    logSetPlus:SetText("＋")
    logSetPlus:SetScript("OnClick", function() ns.PlaySound(1); applyCap(10) end)
    logSetHint = f:CreateFontString(nil, "OVERLAY")
    logSetHint:SetFont(ns.FONT, 12, "")
    logSetHint:SetPoint("TOPLEFT", f, "TOPLEFT", 20, -100)
    logSetHint:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
    logSetHint:SetText(L["范围 10–1000，超出上限会自动丢弃最旧记录"])
    logSetLabel:Hide(); logSetVal:Hide(); logSetMinus:Hide(); logSetPlus:Hide(); logSetHint:Hide()
    f.TabStyle = TabStyle
    local trackH = LOG_VIS * (LOG_RH + LOG_GAP) - LOG_GAP
    logTrack = CreateFrame("Frame", nil, f, "BackdropTemplate")
    if ns.hui and ns.hui.BuildCapsule then
        ns.hui.BuildCapsule(logTrack, 3, ns.hui.layer.L2)
    else
        logTrack:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        logTrack:SetBackdropColor(0, 0, 0, 0.25)
        logTrack:SetBackdropBorderColor(1, 1, 1, 0.08)
    end
    logTrack:SetWidth(7)
    logTrack:SetHeight(trackH)
    logTrack:SetPoint("TOPRIGHT", f, "TOPRIGHT", -4, -LOG_TOP)
    logTrack:SetFrameLevel(f:GetFrameLevel() + 10)
    logTrack:EnableMouseWheel(true)
    logTrack:SetScript("OnMouseWheel", function(_, d) O.ScrollInstLog(d) end)
    logThumb = CreateFrame("Button", nil, logTrack)
    logThumb:SetWidth(5)
    logThumb:EnableMouse(true)
    local thTex
    if ns.hui and ns.hui.BuildCapsule then
        thTex = ns.hui.BuildCapsule(logThumb, 2, ns.hui.layer.L4)
    else
        thTex = logThumb:CreateTexture(nil, "OVERLAY")
        thTex:SetAllPoints()
        thTex:SetColorTexture(1, 1, 1, 0.30)
    end
    logThumb:SetScript("OnEnter", function()
        if type(thTex) == "table" then
            local L5 = ns.hui.layer.L5
            for _, t in ipairs(thTex) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(L5[1], L5[2], L5[3])) end
        elseif thTex then
            thTex:SetColorTexture(1, 1, 1, 0.45)
        end
    end)
    logThumb:SetScript("OnLeave", function()
        if type(thTex) == "table" then
            local L4 = ns.hui.layer.L4
            for _, t in ipairs(thTex) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(L4[1], L4[2], L4[3])) end
        elseif thTex then
            thTex:SetColorTexture(1, 1, 1, 0.30)
        end
    end)
    logThumb:SetScript("OnMouseDown", function(self, b)
        if b ~= "LeftButton" or (logMaxOff or 0) <= 0 then return end
        local scale = logTrack:GetEffectiveScale() or 1
        local cy0 = select(2, GetCursorPosition()) / scale
        local sc0 = logOffset
        self:SetScript("OnUpdate", function(s)
            local okDown, down = pcall(IsMouseButtonDown, "LeftButton")
            if okDown and down == false then
                s:SetScript("OnUpdate", nil)
                return
            end
            local cy = select(2, GetCursorPosition()) / scale
            local span = logTrack:GetHeight() - 2 - logThumb:GetHeight()
            if span <= 0 then return end
            local off = math.floor(sc0 + (cy0 - cy) / span * logMaxOff + 0.5)
            if off < 0 then off = 0 end
            if off > logMaxOff then off = logMaxOff end
            if off ~= logOffset then
                logOffset = off
                O.RefreshInstLog()
            end
        end)
    end)
    logThumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    logThumb:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    logThumb:Hide()
    logTrack:Hide()
    local clear = CreateFrame("Button", nil, f, "BackdropTemplate")
    clear:SetSize(90, 24)
    clear:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 14, 12)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then ns.hui.BuildRoundedBG(clear, 6, ns.hui.layer.L1, "both", true, 1) end
    local clt = clear:CreateFontString(nil, "OVERLAY")
    clt:SetFont(ns.FONT, 13, "")
    clt:SetPoint("CENTER")
    clt:SetText(L["清空记录"])
    clt:SetTextColor(_G.DF_NS.VisualComp.RGB(0.85, 0.55, 0.55))
    clear:SetScript("OnClick", function()
        ns.PlaySound(1)
        if ns.InstanceTrack and ns.InstanceTrack.ClearLog then ns.InstanceTrack.ClearLog() end
        O.RefreshInstLog()
    end)
    local done = CreateFrame("Button", nil, f, "BackdropTemplate")
    done:SetSize(80, 24)
    done:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -14, 12)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then ns.hui.BuildRoundedBG(done, 6, ns.hui.layer.L1, "both", true, 1) end
    local dt = done:CreateFontString(nil, "OVERLAY")
    dt:SetFont(ns.FONT, 13, "")
    dt:SetPoint("CENTER")
    dt:SetText(L["关闭"])
    dt:SetTextColor(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3]))
    done:SetScript("OnClick", function() f:Hide() end)
    logRows = {}
    for i = 1, LOG_VIS do
        local r = CreateFrame("Frame", nil, f, "BackdropTemplate")
        r:SetSize(LOG_W - 28, LOG_RH)
        r:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -LOG_TOP - (i - 1) * (LOG_RH + LOG_GAP))
        r:EnableMouse(true)
        r:EnableMouseWheel(true)
        r:SetScript("OnMouseWheel", function(_, d) O.ScrollInstLog(d) end)
        local fx = ns.hui and ns.hui.HuiCardFX and ns.hui.HuiCardFX(r, 6, 1)
        if not fx and ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then ns.hui.BuildRoundedBG(r, 8, ns.hui.layer.L1, "both", true, 1) end
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(22, 22)
        r.icon:SetPoint("LEFT", r, "LEFT", 8, 0)
        r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        r.icon:SetTexture("Interface\\Icons\\INV_Misc_Map_01")
        local function cell(x, w, jus)
            local c = r:CreateFontString(nil, "OVERLAY")
            c:SetFont(ns.FONT, 12, "")
            c:SetPoint("CENTER", r, "LEFT", x + w / 2, 0)
            c:SetWidth(w)
            c:SetJustifyH(jus)
            c:SetWordWrap(false)
            return c
        end
        r.c1 = cell(36, 120, "CENTER"); r.c1:SetFont(ns.FONT, 13, ""); r.c1:SetTextColor(_G.DF_NS.VisualComp.RGB(0.95, 0.96, 0.98))
        r.c2 = cell(160, 150, "CENTER"); r.c2:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
        r.c3 = cell(314, 48, "CENTER"); r.c3:SetTextColor(_G.DF_NS.VisualComp.RGB(DIM[1], DIM[2], DIM[3]))
        r.c4 = cell(366, 34, "CENTER"); r.c4:SetTextColor(_G.DF_NS.VisualComp.RGB(DIM[1], DIM[2], DIM[3]))
        r.c5 = cell(404, 80, "CENTER"); r.c5:SetTextColor(_G.DF_NS.VisualComp.RGB(DIM[1], DIM[2], DIM[3]))
        r.c6 = cell(488, 96, "CENTER"); r.c6:SetTextColor(_G.DF_NS.VisualComp.RGB(DIM[1], DIM[2], DIM[3]))
        r.c7 = cell(588, 64, "CENTER"); r.c7:SetTextColor(_G.DF_NS.VisualComp.RGB(DIM[1], DIM[2], DIM[3]))
        r.del = CreateFrame("Button", nil, r)
        r.del:SetSize(24, 24)
        r.del:SetPoint("RIGHT", r, "RIGHT", -6, 0)
        r.delT = r.del:CreateFontString(nil, "OVERLAY")
        r.delT:SetFont(ns.FONT, 18, "")
        r.delT:SetPoint("CENTER")
        r.delT:SetText("×")
        r.delT:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
        r.del:SetScript("OnEnter", function() r.delT:SetTextColor(_G.DF_NS.VisualComp.RGB(0.89, 0.30, 0.29)) end)
        r.del:SetScript("OnLeave", function() r.delT:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3])) end)
        r:Hide()
        logRows[i] = r
    end
    f:EnableMouseWheel(true)
    f:SetScript("OnMouseWheel", function(_, d) O.ScrollInstLog(d) end)
    f:Hide()
    logWin = f
    logOffset = 0
end

function O.RefreshInstLog()
    if not logWin then logBuild() end
    local IT = ns.InstanceTrack
    local lock = (IT and IT.Lockout) and IT.Lockout() or nil
    local cur = (IT and IT.Current) and IT.Current() or nil
    local log = (IT and IT.Log) and IT.Log() or {}
    if logTab == "set" then
        if logSumR then logSumR:SetText("") end
        for i = 1, LOG_VIS do if logRows[i] then logRows[i]:Hide() end end
        for i = 1, 7 do if logHeads[i] then logHeads[i]:Hide() end end
        if logTrack then logTrack:Hide() end
        if logThumb then logThumb:Hide() end
        if logSetLabel then
            local zc = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
            local cap = (zc and tonumber(zc.instLogCap)) or 100
            logSetVal:SetText(tostring(cap))
            logSetLabel:Show(); logSetVal:Show(); logSetMinus:Show(); logSetPlus:Show(); logSetHint:Show()
        end
        if logWin and logWin.TabStyle then logWin.TabStyle() end
        return
    end
    if logSetLabel then logSetLabel:Hide(); logSetVal:Hide(); logSetMinus:Hide(); logSetPlus:Hide(); logSetHint:Hide() end
    if lock and logSumR then
        local na = tonumber(lock.nextAvail) or 0
        logSumR:SetText(string.format(L["本小时 %d 次 · 24小时 %d 次 · 下一个可进 %s"],
            tonumber(lock.hourAll) or 0, tonumber(lock.day24) or 0,
            (na <= 0) and L["现在"] or (durStr(na) .. L["后"])))
    end
    local histMode = (logTab == "hist")
    local labels, geo
    if histMode then
        labels = { L["副本"], L["开始时间"], L["时长"], L["击杀"], L["经验"], L["金币"], L["雷亚尔"] }
        geo = { { 36, 120 }, { 160, 150 }, { 314, 48 }, { 366, 34 }, { 404, 80 }, { 488, 96 }, { 588, 64 } }
    else
        labels = { L["副本"], L["开始时间"], L["剩余"] }
        geo = { { 36, 120 }, { 160, 150 }, { 314, 200 } }
    end
    for i = 1, 7 do
        local h = logHeads[i]
        if h then
            local g = geo[i]
            if labels[i] and g then
                h:ClearAllPoints()
                h:SetPoint("TOP", logWin, "TOPLEFT", g[1] + g[2] / 2, -44)
                h:SetWidth(g[2])
                h:SetJustifyH("CENTER")
                h:SetText(labels[i])
                h:Show()
            else
                h:Hide()
            end
        end
    end
    local items = {}
    if histMode then
        local hist = {}
        if cur then hist[#hist + 1] = { active = true, name = cur.name, diffLabel = cur.diffLabel, seconds = cur.seconds, kills = cur.kills, xp = cur.xp, money = cur.money, real = cur.real } end
        for i = 1, #log do hist[#hist + 1] = log[i] end
        for i = 1, #hist do items[#items + 1] = { kind = "hist", e = hist[i] } end
        if #items == 0 then items[#items + 1] = { kind = "empty", text = L["暂无副本记录"] } end
    else
        if lock and lock.entries and #lock.entries > 0 then
            for i = 1, #lock.entries do
                local e = lock.entries[i]
                items[#items + 1] = { kind = "lock", name = e.name, diffLabel = e.diffLabel, remain = e.remain, t = e.t }
            end
        else
            items[#items + 1] = { kind = "empty", text = L["本小时没有进入锁定"] }
        end
    end
    local maxOff = #items - LOG_VIS
    if maxOff < 0 then maxOff = 0 end
    if logOffset > maxOff then logOffset = maxOff end
    if logOffset < 0 then logOffset = 0 end
    logMaxOff = maxOff
    if logWin and logTrack and logThumb then
        local total = #items
        if total > LOG_VIS and maxOff > 0 then
            local trackH = logTrack:GetHeight() or 1
            local thumbH = trackH * LOG_VIS / total
            if thumbH < 18 then thumbH = 18 end
            if thumbH > trackH - 2 then thumbH = trackH - 2 end
            logThumb:SetHeight(thumbH)
            local span = trackH - 2 - thumbH
            local frac = (maxOff > 0) and (logOffset / maxOff) or 0
            logThumb:ClearAllPoints()
            logThumb:SetPoint("TOP", logTrack, "TOP", 0, -(1 + frac * span))
            logThumb:Show()
            logTrack:Show()
        else
            logThumb:Hide()
            logTrack:Hide()
        end
    end
    for i = 1, LOG_VIS do
        local r = logRows[i]
        local it = items[logOffset + i]
        if it then
            r.c1:Show(); r.c2:Show(); r.c3:Show(); r.c4:Show(); r.c5:Show(); r.c6:Show(); r.c7:Show()
            if it.kind == "empty" then
                r.icon:Hide()
                r.c1:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
                r.c1:SetText(it.text or "")
                r.c2:SetText(""); r.c3:SetText(""); r.c4:SetText(""); r.c5:SetText(""); r.c6:SetText(""); r.c7:SetText("")
                r.del:Hide()
            else
                r.icon:Show()
                O.SetRowArt(r.icon, (it.kind == "lock") and it.name or (it.e and it.e.name), it.e and it.e.slug)
                r.c1:SetTextColor(_G.DF_NS.VisualComp.RGB(0.95, 0.96, 0.98))
                if it.kind == "lock" then
                    local dl = (it.diffLabel and it.diffLabel ~= "") and (" (" .. it.diffLabel .. ")") or ""
                    local nm = it.name
                    if not nm or nm == "" or nm == "?" then nm = L["未知副本"] end
                    r.c1:SetText(nm .. dl)
                    r.c2:SetText(fmtTime(it.t))
                    r.c3:SetJustifyH("CENTER"); r.c3:SetWidth(200); r.c3:SetPoint("CENTER", r, "LEFT", 314 + 100, 0)
                    r.c3:SetText(L["剩余 "] .. durStr(it.remain or 0))
                    r.c4:SetText(""); r.c5:SetText(""); r.c6:SetText(""); r.c7:SetText("")
                    r.c4:Hide(); r.c5:Hide(); r.c6:Hide(); r.c7:Hide()
                    r.del:Show()
                    local tt = it.t
                    r.del:SetScript("OnClick", function()
                        ns.PlaySound(1)
                        if ns.InstanceTrack and ns.InstanceTrack.RemoveEntry then ns.InstanceTrack.RemoveEntry(tt) end
                        O.RefreshInstLog()
                        if O.Refresh then O.Refresh() end
                    end)
                else
                    local e = it.e
                    local dl = (e.diffLabel and e.diffLabel ~= "") and (" (" .. e.diffLabel .. ")") or ""
                    local nm = (e.name or "") .. dl
                    if e.active then nm = nm .. "  " .. L["（进行中）"] end
                    r.c1:SetText(nm)
                    local st
                    if e.endedAt then
                        st = (tonumber(e.endedAt) or 0) - (tonumber(e.seconds) or 0)
                    else
                        st = (type(time) == "function" and time() or 0) - (tonumber(e.seconds) or 0)
                    end
                    r.c2:SetText(fmtTime(st))
                    r.c3:SetJustifyH("CENTER"); r.c3:SetWidth(48); r.c3:SetPoint("CENTER", r, "LEFT", 314 + 24, 0)
                    r.c3:SetText(mmss(e.seconds))
                    r.c4:SetText(tostring(tonumber(e.kills) or 0))
                    r.c5:SetText("+" .. fmtNum(e.xp))
                    r.c6:SetText(coinStr(e.money))
                    r.c7:SetText(tostring(tonumber(e.real) or 0))
                    r.del:Show()
                    if e.active then
                        r.del:SetScript("OnClick", function()
                            ns.PlaySound(1)
                            if ns.InstanceTrack then ns.InstanceTrack.Withdraw() end
                            O.RefreshInstLog()
                            if O.Refresh then O.Refresh() end
                        end)
                    else
                        local et = e.endedAt
                        r.del:SetScript("OnClick", function()
                            ns.PlaySound(1)
                            if ns.InstanceTrack and ns.InstanceTrack.RemoveLog then ns.InstanceTrack.RemoveLog(et) end
                            O.RefreshInstLog()
                            if O.Refresh then O.Refresh() end
                        end)
                    end
                end
            end
            r:Show()
        else
            r:Hide()
        end
    end
    if logWin and logWin.TabStyle then logWin.TabStyle() end
end

function O.ScrollInstLog(d)
    logOffset = (logOffset or 0) - (tonumber(d) or 0)
    if logOffset < 0 then logOffset = 0 end
    O.RefreshInstLog()
end

function O.OpenInstanceLog()
    if not logWin then logBuild() end
    O.RefreshInstLog()
    logWin:Show()
end

local function NowT()
    local t = (GetTime and GetTime()) or 0
    return tonumber(t) or 0
end

local function InstShown()
    local p, w, l = panel, bw, logWin
    return (p ~= nil and p:IsShown() and true or false) or (w ~= nil and w:IsShown() and true or false) or (l ~= nil and l:IsShown() and true or false)
end

function O.InstTick()
    local nowT = NowT()
    if nowT < instThrottleNext then return end
    instThrottleNext = nowT + INST_THROTTLE
    if not InstShown() then
        O.__parkInstTick()
        return
    end
    local logShown = logWin ~= nil and logWin:IsShown() and true or false
    local winShown = bw ~= nil and bw:IsShown() and true or false
    local panelShown = panel ~= nil and panel:IsShown() and true or false
    if ns.InstanceTrack and ns.InstanceTrack.Ensure then ns.InstanceTrack.Ensure() end
    if logShown and O.RefreshInstLog then O.RefreshInstLog() end
    if winShown then O.PaintBossWin() end
    if panelShown then
        if O.RefreshInstanceCard and O.RefreshInstanceCard() then
        elseif current then
            O.Update(current)
        elseif O.Refresh then
            O.Refresh()
        end
    end
end

function O.__armInstTick()
    if not O.__instTickFrame then return end
    if not O.__instTickArmed then
        O.__instTickArmed = true
        instThrottleNext = 0
    end
    O.__instTickFrame:SetScript("OnUpdate", O.InstTick)
end

function O.__parkInstTick()
    O.__instTickArmed = false
    if O.__instTickFrame then O.__instTickFrame:SetScript("OnUpdate", nil) end
end

function O.InstThrottleBump()
    instThrottleNext = 0
    if O.__instTickFrame and not O.__instTickArmed then
        O.__armInstTick()
    elseif O.__instTickArmed then
        O.__armInstTick()
    end
end

function O.__instParkIfIdle()
    if not InstShown() and O.__parkInstTick then O.__parkInstTick() end
end

local BW_PAD = 4

O.SaveBossWinPos = function()
    if not bw then return end
    local left = bw.GetLeft and bw:GetLeft()
    local top = bw.GetTop and bw:GetTop()
    if left and top then Cfg().bossWinPos = { l = left, t = top } end
end

O.PaintBossWin = function()
    local card = bw
    if not card then return end
    local zc = Cfg()
    if zc.instCard == false then
        if card:IsShown() then card:Hide() end
        return
    end
    local IT = ns.InstanceTrack
    if not IT or not IT.Snapshot then return end
    local snap = IT.Snapshot()
    if not snap or not snap.has then
        if card:IsShown() then card:Hide() end
        return
    end
    local h = O.PaintInstanceCard(card, { snap = snap, canWithdraw = snap.canWithdraw, win = true })
    if h and h > 0 and math.abs((card.__winH or 0) - h) > 0.5 then
        card.__winH = h
        card:SetHeight(h)
    end
end

local function BossWinBuild()
    if bw then return bw end
    local card = O.MakeCard(0, UIParent, ns.hui and ns.hui.layer and ns.hui.layer.L0 or nil)
    if not card then return nil end
    card:SetSize(PANEL_W - PAD * 2, 138)
    card:SetFrameStrata("DIALOG")
    card:SetClampedToScreen(true)
    card:SetMovable(true)
    card:RegisterForDrag("LeftButton")
    card:SetScript("OnDragStart", card.StartMoving)
    card:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        O.SaveBossWinPos()
    end)
    local close = CreateFrame("Button", nil, card)
    close:SetSize(16, 16)
    close:SetPoint("TOPRIGHT", card, "TOPRIGHT", -2, -2)
    close:SetFrameLevel(card:GetFrameLevel() + 9)
    local ct = close:CreateTexture(nil, "ARTWORK")
    ct:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\textures\\YY_close")
    ct:SetSize(14, 14)
    ct:SetPoint("CENTER")
    ct:SetVertexColor(_G.DF_NS.VisualComp.RGB(GLYPH, GLYPH, GLYPH))
    close:SetScript("OnClick", function()
        ns.PlaySound(1)
        O.SetBossWin(false)
    end)
    close:SetScript("OnEnter", function() ct:SetVertexColor(1, 1, 1) end)
    close:SetScript("OnLeave", function() ct:SetVertexColor(_G.DF_NS.VisualComp.RGB(GLYPH, GLYPH, GLYPH)) end)
    card.winClose = close
    card:SetScript("OnShow", function()
        if card.winClose then card.winClose:Show() end
        O.__armInstTick()
        if O.__armPopupDriver then O.__armPopupDriver() end
        O.PaintBossWin()
    end)
    card:HookScript("OnHide", function()
        local ps = panel ~= nil and panel:IsShown() and true or false
        local ls = logWin ~= nil and logWin:IsShown() and true or false
        if not ps and not ls and O.__parkInstTick then O.__parkInstTick() end
    end)
    card:Hide()
    bw = card
    return card
end

O.EnsureBossWin = function()
    if type(cards) ~= "table" then return nil end
    if not bw then BossWinBuild() end
    return bw
end

O.SetBossWin = function(on)
    on = (on ~= false)
    local db = ns.DB and ns.DB()
    if on and Cfg().instCard == false then on = false end
    if on and not O.EnsureBossWin() then
        O.__bossWinOn = false
        return
    end
    if on then
        O.__bossWinOn = true
        if not bw.__placed then
            bw.__placed = true
            local wo = Cfg().bossWinPos
            if type(wo) == "table" and wo.l and wo.t then
                bw:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", wo.l, wo.t)
            else
                bw:SetPoint("CENTER", UIParent, "CENTER", 280, 0)
            end
        end
        bw:Show()
        O.PaintBossWin()
        O.__armInstTick()
        HideTip()
    else
        O.__bossWinOn = false
        if bw then bw:Hide() end
        HideTip()
    end
    if db then
        db.ui = db.ui or {}
        db.ui.cardWin = on and true or false
        db.ui.bossWin = nil
    end
    if panel and panel:IsShown() and O.Update and current then O.Update(current) end
end

O.ToggleBossWin = function(on)
    if on == nil then on = not (O.__bossWinOn and true or false) end
    O.SetBossWin(on)
end

O.IsBossWinShown = function()
    return (bw and bw:IsShown()) and true or false
end

local function MakeHead(i)
    local h = heads[i]
    if h then return h end
    h = CreateFrame("Frame", nil, panel)
    h.label = h:CreateFontString(nil, "OVERLAY")
    h.label:SetFont(ns.FONT, 14, "")
    h.label:SetPoint("LEFT", h, "LEFT", 2, 0)
    h.label:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
    h.cnt = h:CreateFontString(nil, "OVERLAY")
    h.cnt:SetFont(ns.FONT, 14, "")
    h.cnt:SetPoint("RIGHT", h, "RIGHT", -2, 0)
    h.cnt:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
    h.arr = h:CreateTexture(nil, "OVERLAY")
    h.arr:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\textures\\arrow.tga")
    h.arr:SetSize(12, 12)
    h.arr:Hide()
    h.hit = CreateFrame("Button", nil, panel)
    h.hit:SetFrameLevel(panel:GetFrameLevel() + 6)
    h.hit:RegisterForClicks("LeftButtonUp")
    h.hit:Hide()
    heads[i] = h
    return h
end

HideTip = function()
    if GameTooltip then GameTooltip:Hide() end
end

local function AddGray(text)
    if text and text ~= "" then
        _G.DF_NS.VisualComp.AddLine(GameTooltip, text, 0.82, 0.86, 0.90, true)
    end
end

local function AddAccent(text)
    if text and text ~= "" then
        _G.DF_NS.VisualComp.AddLine(GameTooltip, text, ACC[1], ACC[2], ACC[3], true)
    end
end

Tip = function(owner, title, desc, foot)
    if not (GameTooltip and owner) then return end
    hovered = true
    hideToken = hideToken + 1
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    GameTooltip:AddLine(title or "", 1, 1, 1, true)
    AddGray(desc)
    if type(foot) == "table" then
        for i = 1, #foot do
            _G.DF_NS.VisualComp.AddLine(GameTooltip, foot[i], 0.82, 0.86, 0.90, true)
        end
    else
        AddAccent(foot)
    end
    GameTooltip:Show()
end

local function ItemTip(owner, id, name, desc, foot)
    if not (GameTooltip and owner) then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    local ok = false
    if id and GameTooltip.SetItemByID then
        ok = pcall(GameTooltip.SetItemByID, GameTooltip, id)
        if ok then ok = (GameTooltip:NumLines() or 0) > 0 end
    end
    if not ok then
        GameTooltip:ClearLines()
        GameTooltip:AddLine(name or "", 1, 1, 1, true)
    end
    AddGray(desc)
    AddAccent(foot)
    GameTooltip:Show()
end

local function SpellTip(owner, id, name, sub, foot)
    if not (GameTooltip and owner) then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    local ok = false
    if id and GameTooltip.SetSpellByID then
        ok = pcall(GameTooltip.SetSpellByID, GameTooltip, id)
        if ok then ok = (GameTooltip:NumLines() or 0) > 0 end
    end
    if not ok then
        GameTooltip:ClearLines()
        GameTooltip:AddLine(name or "", 1, 1, 1, true)
    end
    AddGray(sub)
    AddAccent(foot)
    GameTooltip:Show()
end

local function OpenQuestPage(qid, slug)
    if not qid then return false end
    local U = ns.DungeonUI
    if not U then return false end
    if slug and ns.ShowDungeonDetail then
        if not pcall(ns.ShowDungeonDetail, slug) then return false end
    elseif ns.Open then
        pcall(ns.Open)
    end
    if U.SetDungeonTab then pcall(U.SetDungeonTab, U, "quest") end
    if U.SelectDungeonQuest then U:SelectDungeonQuest(qid) end
    if ns.MapModule and ns.MapModule.QuestScrollTo then pcall(ns.MapModule.QuestScrollTo, qid) end
    return true
end

local function MarkOnMap(it)
    if not it then return false end
    local EG = ns.ExploreModule
    if it.areaID and it.x and it.y and EG and EG.MarkPoint then
        local ok = pcall(EG.MarkPoint, it.areaID, it.x, it.y)
        if ok then return true end
    end
    local mapID = it.mapID or (current and current.ctx and current.ctx.mapID)
    if mapID and it.x and it.y and C_Map and C_Map.SetUserWaypoint and _G.CreateVector2D then
        local pt = { uiMapID = mapID, position = _G.CreateVector2D(it.x / 100, it.y / 100) }
        pcall(C_Map.SetUserWaypoint, pt)
        if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
            pcall(C_SuperTrack.SetSuperTrackedUserWaypoint, false)
        end
        ns.OpenWorldMapSafe(mapID)
        return true
    end
    if it.qid and ns.MapModule and ns.MapModule.GotoQuest then
        pcall(ns.MapModule.GotoQuest, it.qid, false)
        return true
    end
    return false
end

local function TalentClick(r)
    if r.talentClick or InCombatLockdown() then return r.talentClick end
    local click = CreateFrame("Button", nil, r, "SecureActionButtonTemplate,SecureHandlerStateTemplate")
    click:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0)
    click:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -34, 0)
    click:SetFrameLevel(r:GetFrameLevel() + 4)
    click:SetAttribute("type", "click")
    click:SetAttribute("clickbutton", _G.TalentMicroButton)
    click:SetAttribute("useOnKeyDown", false)
    click:RegisterForClicks("AnyUp", "AnyDown")
    click:SetScript("OnEnter", function() local f = r:GetScript("OnEnter"); if f then f(r) end end)
    click:SetScript("OnLeave", function() local f = r:GetScript("OnLeave"); if f then f(r) end end)
    if RegisterStateDriver then
        RegisterStateDriver(click, "combatlock", "[combat] combat; nocombat")
        click:SetAttribute("_onstate-combatlock", [[
            if newstate == 'combat' then
                self:SetAttribute('type', nil)
            else
                self:SetAttribute('type', 'click')
            end
        ]])
    end
    click:Hide()
    r.talentClick = click
    return click
end

local function NewRowFrame(parent, interactive)
    local r = CreateFrame("Button", nil, parent, "BackdropTemplate")
    if not InCombatLockdown() then r:SetFrameLevel(parent:GetFrameLevel() + 2) end
    local fx = ns.hui and ns.hui.HuiCardFX and ns.hui.HuiCardFX(r, 6, 1)
    if not fx and ns.hui and ns.hui.SkinPopup and ns.hui.layer then
        ns.hui.SkinPopup(r, 8, "both", ns.hui.layer.L1)
    end
    if parent == panel and ns.ForeverSkin and ns.ForeverSkin.Register then
        ns.ForeverSkin.Register(r, "card", { plain = true })
        if ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(r) end
        if ns.ForeverSkin.WardrobeEdge then ns.ForeverSkin.WardrobeEdge(r, 3) end
    end
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(32, 32)
    r.icon:SetPoint("TOPLEFT", r, "TOPLEFT", 8, -6)
    r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    r.sym = r:CreateTexture(nil, "OVERLAY")
    r.sym:SetAllPoints(r.icon)
    r.sym:Hide()
    r.name = r:CreateFontString(nil, "OVERLAY")
    r.name:SetFont(ns.FONT, 14, "")
    r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 48, -6)
    r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
    r.name:SetWidth(PANEL_W - PAD * 2 - 82)
    r.name:SetWordWrap(false)
    r.name:SetJustifyH("LEFT")
    r.sub = r:CreateFontString(nil, "OVERLAY")
    r.sub:SetFont(ns.FONT, 12, "")
    r.sub:SetPoint("TOPLEFT", r, "TOPLEFT", 48, -26)
    r.sub:SetTextColor(_G.DF_NS.VisualComp.RGB(DIM[1], DIM[2], DIM[3]))
    r.sub:SetWidth(PANEL_W - PAD * 2 - 82)
    r.sub:SetWordWrap(true)
    r.sub:SetJustifyH("LEFT")
    r.btn = CreateFrame("Button", nil, r)
    r.btn:SetSize(24, 24)
    r.btn:SetPoint("RIGHT", r, "RIGHT", -6, 0)
    r.btn:SetFrameLevel(r:GetFrameLevel() + 6)
    r.xt = r.btn:CreateFontString(nil, "OVERLAY")
    r.xt:SetFont(ns.FONT, 18, "")
    r.xt:SetPoint("CENTER", r.btn, "CENTER", 0, 0)
    r.xt:SetText("×")
    r.xt:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
    if not interactive then
        r.btn:EnableMouse(false)
        r.xt:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
        r:RegisterForClicks("LeftButtonUp")
    end
    return r
end

local function MakeRow(i)
    local r = subRows[i]
    if r then return r end
    r = NewRowFrame(panel, true)
    r.btn:SetScript("OnEnter", function()
        HoverOn()
        r.xt:SetTextColor(_G.DF_NS.VisualComp.RGB(0.89, 0.30, 0.29))
        if r.delAct then
            Tip(r.btn, r.delTipTitle or L["删除角色"], r.delTip or L["从潜心研究中删除该角色（只删除这一条记录）"])
        elseif r.cfgKey then
            Tip(r.btn, L["隐藏此卡片"], L["以后进入副本不再显示，可在提醒设置里重新开启"])
        else
            Tip(r.btn, L["忽略此条"], L["以后不再提醒这一条"], L["可在管理忽略里恢复"])
        end
    end)
    r.btn:SetScript("OnLeave", function()
        HoverOff()
        r.xt:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
        HideTip()
    end)
    r.btn:SetScript("OnClick", function()
        ns.PlaySound(1)
        if r.delAct then
            r.delAct()
            return
        end
        if r.cfgKey then
            local c = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
            if c then c[r.cfgKey] = false end
        elseif r.ikey and ns.ZoneHint and ns.ZoneHint.IgnoreItem then
            ns.ZoneHint.IgnoreItem(r.ikind, r.iid, r.ilabel)
        end
        O.Refresh()
    end)
    r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    r:SetScript("OnClick", function(_, btn)
        if btn == "RightButton" and r.onItemRight then r.onItemRight() return end
        if r.onItemClick then r.onItemClick(btn) return end
        if not r.jump then return end
        if ns.ZoneHint and ns.ZoneHint.IsSim and ns.ZoneHint.IsSim() then return end
        if btn == "RightButton" then
            if r.ikind ~= "quest" then return end
            if OpenQuestPage(r.qid or r.iid, r.slug) then Close() end
            return
        end
        ns.PlaySound(1)
        Close()
        r.jump()
    end)
    r:SetScript("OnEnter", function()
        HoverOn()
        if ns.ForeverSkin and ns.ForeverSkin.IsActive() and ns.ForeverSkin.CardState then
            ns.ForeverSkin.CardState(r, "hover")
        elseif ns.hui and ns.hui.HuiCardState then
            ns.hui.HuiCardState(r, "hover")
        end
        r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3]))
        if r.tipFn then r.tipFn(r) return end
        local sub = r.sub:GetText()
        if r.ikind == "turnin" then
            ItemTip(r, r.iid, r.ilabel, r.idesc or sub, L["点击在地图上定位上交 NPC"])
        elseif r.ikind == "book" or r.ikind == "collect" or r.ikind == "rested" or r.ikind == "equip" or r.ikind == "mount" then
            local desc = sub
            if r.idesc and r.idesc ~= "" then
                desc = (sub ~= "" and (sub .. " · " .. r.idesc)) or r.idesc
            end
            ItemTip(r, r.iid, r.ilabel, desc, r.jumpTip or L["点击在地图标出位置"])
        elseif r.ikind == "quest" then
            Tip(r, r.ilabel, r.idesc or sub, L["左键在地图上定位，右键查看任务详情"])
        elseif r.ikind == "talent" then
            Tip(r, r.ilabel, r.idesc or sub, r.jumpTip or L["点击打开天赋界面"])
        else
            SpellTip(r, r.itipid or r.iid, r.ilabel, r.subBase or sub, r.tipHint or r.discTip)
        end
    end)
    r:SetScript("OnLeave", function()
        HoverOff()
        if ns.ForeverSkin and ns.ForeverSkin.IsActive() and ns.ForeverSkin.CardState then
            ns.ForeverSkin.CardState(r, "norm")
        elseif ns.hui and ns.hui.HuiCardState then
            ns.hui.HuiCardState(r, "norm")
        end
        r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
        HideTip()
    end)
    if not InCombatLockdown() then
        TalentClick(r)
    end
    subRows[i] = r
    return r
end

local function ActBtn(host, key)
    if not host.actBtns then host.actBtns = {} end
    local b = host.actBtns[key]
    if b then return b end
    if InCombatLockdown() then return nil end
    local okc, btn = pcall(CreateFrame, "Button", "DFZoneOrbAct_" .. key, host, "SecureActionButtonTemplate")
    if not okc or not btn then return nil end
    btn:RegisterForClicks("AnyUp", "AnyDown")
    btn:SetAttribute("useOnKeyDown", (GetCVarBool and GetCVarBool("ActionButtonUseKeyDown")) or false)
    btn:SetScript("PreClick", function(self, mouse)
        if mouse == "LeftButton" then
            if self.actKind == "item" then
                self:SetAttribute("type", "item")
                self:SetAttribute("macrotext", nil)
                self:SetAttribute("item", self.actValue)
            elseif self.actKind == "macro" then
                self:SetAttribute("type", "macro")
                self:SetAttribute("item", nil)
                self:SetAttribute("macrotext", self.actValue)
            end
        elseif self:GetAttribute("type") then
            self:SetAttribute("type", nil)
        end
    end)
    btn:SetScript("OnEnter", function(self)
        HoverOn()
        if self.tipText then Tip(self, self.tipText, nil) end
    end)
    btn:SetScript("OnLeave", function() HoverOff() HideTip() end)
    btn:HookScript("OnClick", function(self, mouse, down)
        if down then return end
        if mouse == "RightButton" and self.onRight then self.onRight() end
    end)
    host.actBtns[key] = btn
    return btn
end

local function ActPlace(btn, target, tipText, kind, value, h, inset, onRight)
    if not (btn and target) or InCombatLockdown() then return false end
    btn.tipText = tipText
    btn.onRight = onRight
    btn:SetAttribute("type1", nil)
    btn:SetAttribute("item1", nil)
    btn:SetAttribute("macrotext1", nil)
    if value then
        if kind == "item" then
            btn.actKind, btn.actValue = "item", value
            btn:SetAttribute("type", "item")
            btn:SetAttribute("macrotext", nil)
            btn:SetAttribute("item", value)
        else
            btn.actKind, btn.actValue = "macro", value
            btn:SetAttribute("type", "macro")
            btn:SetAttribute("item", nil)
            btn:SetAttribute("macrotext", value)
        end
    else
        btn.actKind, btn.actValue = nil, nil
        btn:SetAttribute("type", nil)
        btn:SetAttribute("item", nil)
        btn:SetAttribute("macrotext", nil)
    end
    local d = inset or 0
    btn:ClearAllPoints()
    btn:SetPoint("TOPLEFT", target, "TOPLEFT", d, -d)
    btn:SetPoint("TOPRIGHT", target, "TOPRIGHT", -d, -d)
    btn:SetHeight(h or (target:GetHeight() - d * 2))
    btn:SetFrameLevel(target:GetFrameLevel() + 3)
    btn:Show()
    btn.usedNow = true
    return true
end

local MT_OFF_INK = { 0.23, 0.24, 0.27, 1 }
local function MountChipHide(r, idx)
    if type(r.mtChips) == "table" and r.mtChips[idx] then
        r.mtChips[idx]:Hide()
        if r.mtChips[idx].btn then r.mtChips[idx].btn:Hide() end
    end
end

local function MountChip(r, idx, label, ink, tipTitle, tipDesc, fn)
    if InCombatLockdown() then return nil end
    if not (ns.hui and ns.hui.MakeSolidChip and ns.hui.PaintSolidChip) then return nil end
    if not r.mtChips then r.mtChips = {} end
    local c = r.mtChips[idx]
    if not c then
        c = ns.hui.MakeSolidChip(r, r:GetFrameLevel() + 3, 20)
        local b = CreateFrame("Button", nil, r)
        b:SetFrameLevel(c:GetFrameLevel() + 1)
        b:SetScript("OnClick", function(self)
            ns.PlaySound(1)
            if self.chipFn then self.chipFn() end
        end)
        b:SetScript("OnEnter", function(self)
            HoverOn()
            if self.chipTip then Tip(self, self.chipTip, self.chipTipDesc) end
        end)
        b:SetScript("OnLeave", function()
            HoverOff()
            HideTip()
        end)
        c.btn = b
        b:ClearAllPoints()
        b:SetAllPoints(c)
        r.mtChips[idx] = c
    end
    ns.hui.PaintSolidChip(c, label, ink, 40, 12)
    c:Show()
    local b = c.btn
    b.chipFn = fn
    b.chipTip = tipTitle
    b.chipTipDesc = tipDesc
    b:Show()
    return c
end

local function MountRowChips(r, s)
    if not (s and s.autoKey) then
        MountChipHide(r, 1)
        MountChipHide(r, 2)
        return
    end
    local CT = ns.ZoneHint and (s.argentAct and ns.ZoneHint.ArgentSwap or ns.ZoneHint.MountSwap)
    if not CT then return end
    local itName = s.name or ""
    local auto
    if s.autoOn then
        auto = MountChip(r, 2, L["自动"], ns.hui.ACCENT, L["自动换装：开"], L["点击关闭；骑着马关闭会当场换回原饰品"], function()
            CT.ToggleAuto()
            O.Refresh()
        end)
    else
        auto = MountChip(r, 2, L["自动"], MT_OFF_INK, L["自动换装：关"], L["点击恢复自动换上"], function()
            CT.ToggleAuto()
            O.Refresh()
        end)
    end
    if auto then
        auto:ClearAllPoints()
        auto:SetPoint("TOPRIGHT", r, "TOPRIGHT", -32, -4)
    end
    if s.mountAct == "restore" or s.argentAct == "restore" then
        local c1 = MountChip(r, 1, L["换回"], ns.hui.ACCENT, L["换回"], L["点击立即换回原饰品"], function()
            CT.ManualRestore()
            O.Refresh()
        end)
        if c1 then
            c1:ClearAllPoints()
            if auto then
                c1:SetPoint("TOPRIGHT", auto, "TOPLEFT", -4, 0)
            else
                c1:SetPoint("TOPRIGHT", r, "TOPRIGHT", -32, -4)
            end
        end
    elseif s.mountAct == "equip" or s.argentAct == "equip" then
        local c1 = MountChip(r, 1, L["换上"], ns.hui.ACCENT, L["换上"], L["点击立即换上"] .. "「" .. itName .. "」", function()
            CT.ManualEquip()
            O.Refresh()
        end)
        if c1 then
            c1:ClearAllPoints()
            if auto then
                c1:SetPoint("TOPRIGHT", auto, "TOPLEFT", -4, 0)
            else
                c1:SetPoint("TOPRIGHT", r, "TOPRIGHT", -32, -4)
            end
        end
    else
        MountChipHide(r, 1)
    end
end

FoodMenuClose = function()
    if foodMenu then foodMenu:Hide() end
    if foodCatch then foodCatch:Hide() end
    _G.DFFoodMenuUp = nil
end

local function PickFood(self)
    if not self or not self.foodID then return end
    if not foodMenu then return end
    _G.DFMenuLog = "pick:" .. tostring(self.foodID) .. ":" .. tostring(self.tok)
    if foodMenu.tok == nil or self.tok ~= foodMenu.tok then return end
    foodMenu.tok = -1
    local c = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
    if c then c.preferFood = self.foodID end
    if ns.PlaySound then ns.PlaySound(1) end
    FoodMenuClose()
    local res = O.Refresh and O.Refresh()
    _G.DFMenuLog = _G.DFMenuLog .. "/pref=" .. tostring(c and c.preferFood) .. "/panel=" .. tostring(panel and panel:IsShown())
    if panel and not panel:IsShown() then
        if res then O.ForceOpen(res) elseif current then O.ForceOpen(current) end
    end
end

O.FoodMenuRow = function(i)
    local r = foodRows[i]
    if r then return r end
    r = CreateFrame("Button", nil, foodMenu, "BackdropTemplate")
    r:SetBackdrop({ edgeFile = "Interface/ChatFrame/ChatFrameBackground", edgeSize = 1 })
    r:SetBackdropBorderColor(0, 0, 0, 1)
    r.tex = r:CreateTexture(nil, "ARTWORK")
    r.tex:SetSize(16, 16)
    r.tex:SetPoint("LEFT", r, "LEFT", 6, 0)
    r.tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    r.lab = r:CreateFontString(nil, "OVERLAY")
    r.lab:SetFont(ns.FONT, 12, "")
    r.lab:SetPoint("LEFT", r.tex, "RIGHT", 6, 0)
    r.lab:SetPoint("RIGHT", r, "RIGHT", -8, 0)
    r.lab:SetJustifyH("LEFT")
    r.lab:SetWordWrap(false)
    r.lab:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
    r.hi = r:CreateTexture(nil, "HIGHLIGHT")
    r.hi:SetAllPoints()
    r.hi:SetColorTexture(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3], 0.18))
    r:SetScript("OnEnter", function(self)
        if self.foodName then Tip(self, self.foodName, nil) end
    end)
    r:SetScript("OnLeave", function() HideTip() end)
    r:SetScript("OnMouseDown", function(self, mouse)
        if mouse == "LeftButton" then
            _G.DFMenuRowDown = "row:" .. tostring(self.foodID) .. ":" .. tostring(self.tok) .. ":" .. tostring(foodMenu.tok)
            PickFood(self)
        end
    end)
    r:SetScript("OnMouseUp", function(self, mouse)
        if mouse == "LeftButton" then PickFood(self) end
    end)
    r:SetScript("OnClick", function(self) PickFood(self) end)
    foodRows[i] = r
    return r
end

function O.FoodMenu()
    if foodMenu and foodMenu:IsShown() then FoodMenuClose() return end
    local list = (ns.ZoneHint and ns.ZoneHint.FoodList and ns.ZoneHint.FoodList()) or {}
    if #list == 0 then return end
    if not panel then return end
    if not foodCatch then
        foodCatch = CreateFrame("Frame", "DFZoneOrbFoodCatch", UIParent)
        foodCatch:SetAllPoints(UIParent)
        foodCatch:SetFrameStrata("FULLSCREEN_DIALOG")
        foodCatch:EnableMouse(true)
        foodCatch:SetScript("OnMouseDown", function()
            _G.DFMenuCatch = tostring((GetTime and GetTime()) or 0)
            FoodMenuClose()
        end)
        foodCatch:Hide()
    end
    if not foodMenu then
        foodMenu = CreateFrame("Frame", "DFZoneOrbFoodMenu", UIParent, "BackdropTemplate")
        foodMenu:SetFrameStrata("FULLSCREEN_DIALOG")
        foodMenu:SetFrameLevel(200)
        if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
            ns.hui.SkinPopup(foodMenu, 8, "both", ns.hui.layer.L2)
        end
        foodMenu:EnableMouse(true)
        foodMenu:SetScript("OnMouseDown", function() end)
        foodMenu:SetScript("OnMouseUp", function() end)
        foodMenu.title = foodMenu:CreateFontString(nil, "OVERLAY")
        foodMenu.title:SetFont(ns.FONT, 12, "")
        foodMenu.title:SetPoint("TOPLEFT", foodMenu, "TOPLEFT", 10, -8)
        foodMenu.title:SetTextColor(_G.DF_NS.VisualComp.RGB(GRAY[1], GRAY[2], GRAY[3]))
        foodMenu.title:SetText(L["选择食物"])
    end
    local shown = #list > 8 and 8 or #list
    local tok = (tonumber(foodMenu.tok) or 0) + 1
    if tok < 1 then tok = 1 end
    foodMenu.tok = tok
    local y = -26
    for i = 1, shown do
        local e = list[i]
        local r = O.FoodMenuRow(i)
        r.foodID, r.foodName = e.id, e.name
        r.tok = tok
        r.tex:SetTexture(e.icon)
        r.lab:SetText(string.format("%s ×%d", e.name, e.count))
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", foodMenu, "TOPLEFT", 6, y)
        r:SetPoint("TOPRIGHT", foodMenu, "TOPRIGHT", -6, y)
        r:SetHeight(22)
        r:SetFrameLevel(foodMenu:GetFrameLevel() + 2)
        r:Show()
        y = y - 23
    end
    for i = shown + 1, #foodRows do foodRows[i]:Hide() end
    local w = 150
    if not foodMenu.meas then
        foodMenu.meas = foodMenu:CreateFontString(nil, "OVERLAY")
        foodMenu.meas:SetFont(ns.FONT, 12, "")
        foodMenu.meas:SetWordWrap(false)
        foodMenu.meas:Hide()
    end
    for i = 1, shown do
        foodMenu.meas:SetText(foodRows[i].lab:GetText() or "")
        local tw = TextW(foodMenu.meas, 100) + 52
        if tw > w then w = tw end
    end
    if w > 320 then w = 320 end
    foodMenu:SetSize(w, -y + 4)
    foodMenu:ClearAllPoints()
    local uiW = (UIParent and UIParent:GetWidth()) or 1920
    local rx = (panel:GetRight() or 0)
    if rx > 0 and rx + 8 + w > uiW - 10 then
        foodMenu:SetPoint("RIGHT", panel, "LEFT", -8, 0)
    else
        foodMenu:SetPoint("LEFT", panel, "RIGHT", 8, 0)
    end
    foodMenu.shownAt = (GetTime and GetTime()) or 0
    foodCatch:SetFrameLevel(foodMenu:GetFrameLevel() - 1)
    foodCatch:Show()
    foodMenu:Show()
    _G.DFFoodMenuUp = true
    _G.DFMenuOpen = string.format("%s/%.0f,%.0f %.0fx%.0f/lvl%s/rows%d",
        tostring(foodMenu:GetParent() and foodMenu:GetParent():GetName() or "?"),
        foodMenu:GetLeft() or -1, foodMenu:GetBottom() or -1,
        foodMenu:GetWidth() or -1, foodMenu:GetHeight() or -1,
        tostring(foodMenu:GetFrameLevel()), shown)
end

function O.QuestFold()
    local db = ns.DB and ns.DB()
    if db and db.ui and db.ui.zoneQuestFold == true then return true end
    return false
end

function O.SetQuestFold(v)
    local db = ns.DB and ns.DB()
    if not db then return end
    db.ui = db.ui or {}
    if v then db.ui.zoneQuestFold = true else db.ui.zoneQuestFold = nil end
end

function O.QuestGroupProgress(it)
    local DG = ns.DungeonDG or (ns.ProfHost and ns.ProfHost.DG)
    if not (DG and DG.QuestProgress) then return nil end
    local dd = ns.DungeonData and ns.DungeonData.dungeons
    local function recById(id)
        if type(id) ~= "string" or id == "" or type(dd) ~= "table" then return nil end
        for j = 1, #dd do
            if dd[j].id == id then return dd[j] end
        end
    end
    local cid
    local okIn, inInst = pcall(IsInInstance)
    if okIn and inInst then
        if ns.InstanceTrack and ns.InstanceTrack.Snapshot then
            local okS, snap = pcall(ns.InstanceTrack.Snapshot)
            if okS and type(snap) == "table" and type(snap.slug) == "string" and snap.slug ~= "" then cid = snap.slug end
        end
    end
    if not cid and O.CurdungeonId then cid = O.CurdungeonId() end
    local cur = recById(cid)
    if cur then
        local ok, d, t = pcall(DG.QuestProgress, cur)
        if ok and (tonumber(t) or 0) > 0 then return tonumber(d) or 0, tonumber(t) or 0 end
    end
    local list = type(it) == "table" and it.list or nil
    if type(list) ~= "table" then return nil end
    local seen, done, total = {}, 0, 0
    for i = 1, #list do
        local row = list[i]
        local slug = type(row) == "table" and row.slug or nil
        if type(slug) == "string" and slug ~= "" and not seen[slug] then
            seen[slug] = true
            local rec = recById(slug)
            if rec then
                local ok, d, t = pcall(DG.QuestProgress, rec)
                if ok then
                    done = done + (tonumber(d) or 0)
                    total = total + (tonumber(t) or 0)
                end
            end
        end
    end
    if total <= 0 then return nil end
    return done, total
end

function O.QuestSummaryItem(it)
    local done, total = O.QuestGroupProgress(it)
    local txt
    if done and total and total > 0 then
        txt = string.format(L["已完成 %d / %d"], done, total)
    elseif type(it.text) == "string" and it.text ~= "" then
        txt = it.text
    else
        txt = string.format(L["%d 个"], it.n or 0)
    end
    return {
        kind = "questsummary",
        title = it.title or L["副本 · 任务"],
        text = txt,
        n = it.n,
        noChip = true,
        icon = "Interface\\Icons\\INV_Misc_QuestionMark",
    }
end

local function PaintSubRow(r, s, it, env)
    local iconSz, rowH, textLeft, textW = env.iconSz, env.rowH, env.textLeft, env.textW
    local contentW = env.contentW or (PANEL_W - PAD * 2)
    local ri, interactive = env.ri, env.interactive
    if s.discTex then
        r.icon:SetTexture(s.discTex)
        r.icon:SetTexCoord(0, 1, 0, 1)
        local dc = s.discCol
        if dc then
            r.icon:SetVertexColor(_G.DF_NS.VisualComp.RGB(dc[1], dc[2], dc[3]))
        else
            r.icon:SetVertexColor(1, 1, 1)
        end
        r.sym:SetTexture(s.sym)
        local sc = s.symCol
        if sc then
            r.sym:SetVertexColor(_G.DF_NS.VisualComp.RGB(sc[1], sc[2], sc[3]))
        else
            r.sym:SetVertexColor(1, 1, 1)
        end
        r.sym:Show()
    else
        r.sym:Hide()
        r.icon:SetVertexColor(1, 1, 1)
        r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        r.icon:SetTexture(s.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    end
    r.icon:SetSize(iconSz, iconSz)
    local groupKey = (it.kind == "talent" and "talent") or (it.kind == "spell" and "spell") or (it.kind == "weapon" and "weapon") or nil
    local offKey = groupKey or (s.ikind == "talent" and "talent") or (s.ikind == "spell" and "spell") or (s.ikind == "weapon" and "weapon") or nil
    SetOffOverlay(r, r.icon, offKey, nil, L["已永久关闭该提醒"])
    local actID = s.foodID or s.useItem
    local actMacro = (not actID) and s.useMacro or nil
    r.name:ClearAllPoints()
    r.name:SetPoint("LEFT", r, "TOPLEFT", textLeft, -14)
    r.name:SetWidth(textW)
    r.sub:ClearAllPoints()
    r.sub:SetPoint("TOPLEFT", r, "TOPLEFT", textLeft, -26)
    r.sub:SetWidth(textW)
    r.name:SetText(s.name or "")
    local subBase = s.sub or SubText(s)
    if s.disc then
        r.sub:SetText(subBase .. " · " .. s.disc)
        local wide = (r.sub:GetStringWidth() or 0) > (textW + 2)
        r.sub:SetText(wide and (subBase .. "\n" .. s.disc) or (subBase .. " · " .. s.disc))
    else
        r.sub:SetText(subBase)
    end
    r.subBase = subBase
    r.discTip = s.discTip
    local subH = r.sub:GetStringHeight() or 16
    local rowHi = rowH
    if 26 + subH + 4 > rowHi then rowHi = 26 + subH + 4 end
    r.icon:ClearAllPoints()
    r.icon:SetPoint("TOPLEFT", r, "TOPLEFT", 8, -((rowHi - iconSz) / 2))
    local nameW = TextW(r.name, 14)
    if nameW > textW - 30 then nameW = textW - 30 end
    local tailX = textLeft + nameW
    if s.note then
        if not r.note then
            r.note = r:CreateFontString(nil, "OVERLAY")
            r.note:SetFont(ns.FONT, 12, "")
            r.note:SetTextColor(_G.DF_NS.VisualComp.RGB(DIM[1], DIM[2], DIM[3]))
            r.note:SetWordWrap(false)
            r.note:SetJustifyH("LEFT")
        end
        r.note:SetText(string.format(L["（%s）"], s.note))
        r.note:ClearAllPoints()
        r.note:SetPoint("LEFT", r.name, "LEFT", nameW + 3, 0)
        r.note:Show()
        tailX = tailX + 3 + TextW(r.note, 12)
    elseif r.note then
        r.note:Hide()
    end
    r.btn:ClearAllPoints()
    r.btn:SetPoint("RIGHT", r, "RIGHT", -6, 0)
    r.btn:SetFrameLevel(r:GetFrameLevel() + 6)
    if s.hideX then r.btn:Hide() else r.btn:Show() end
    do
        local DG = ns.DungeonDG or (ns.ProfHost and ns.ProfHost.DG)
        if s.badge and DG and DG.MakeBadge and DG.BadgeTint then
            if not r.badge then r.badge = DG.MakeBadge(r) end
            DG.BadgeTint(r.badge, s.badge.col)
            r.badge.lab:SetText(s.badge.t or "")
            local bw = TextW(r.badge.lab, 20) + (DG.Q_BADGE_PAD or 5) * 2
            if bw < (DG.Q_BADGE_MIN_W or 24) then bw = DG.Q_BADGE_MIN_W or 24 end
            if ns.hui and ns.hui.PaintSolidChip then
                ns.hui.PaintSolidChip(r.badge, s.badge.t or "", s.badge.col, bw)
            else
                r.badge:SetWidth(bw)
            end
            r.badge:ClearAllPoints()
            if s.note then
                r.badge:SetPoint("TOPLEFT", r.note, "TOPRIGHT", 6, -1)
            else
                r.badge:SetPoint("TOPLEFT", r.name, "TOPLEFT", nameW + 6, -1)
            end
            r.badge:Show()
        elseif r.badge then
            r.badge:Hide()
        end
    end
    if (actID or actMacro or s.actLabel) and ns.hui and ns.hui.MakeSolidChip and ns.hui.PaintSolidChip then
        if not r.actChip then r.actChip = ns.hui.MakeSolidChip(r, r:GetFrameLevel() + 2, 20) end
        ns.hui.PaintSolidChip(r.actChip, s.actLabel or L["使用"], ns.hui.ACCENT, nil, 12)
        local cw = r.actChip:GetWidth() or 44
        local chipX = tailX + 6
        local chipMax = contentW - 40 - cw
        if chipX > chipMax then chipX = chipMax end
        if chipX < textLeft then chipX = textLeft end
        r.actChip:ClearAllPoints()
        r.actChip:SetPoint("LEFT", r, "TOPLEFT", chipX, -14)
        r.actChip:Show()
        if interactive then
            if actID then
                ActPlace(ActBtn(panel, "row" .. ri), r, s.actTip, "item", "item:" .. actID,
                    rowH, nil, s.foodID and function() O.FoodMenu() end or nil)
            elseif actMacro then
                ActPlace(ActBtn(panel, "row" .. ri), r, s.actTip, "macro", actMacro, rowH, nil, nil)
            end
        end
    else
        if r.actChip then r.actChip:Hide() end
    end
    if interactive then MountRowChips(r, s) else MountRowChips(r, nil) end
    r.ikey = s.ikey
    r.cfgKey = s.cfgKey
    r.ikind = s.ikind or it.kind
    r.iid = s.base or s.id
    r.itipid = s.id
    r.qid = s.qid
    r.slug = s.slug
    r.idesc = s.desc
    r.ilabel = s.name
    r.jumpTip = s.jumpTip
    if interactive then
        if not r.talentClick then TalentClick(r) end
        if r.talentClick then
            local yes = (r.ikind == "talent") and _G.TalentMicroButton ~= nil
            if not InCombatLockdown() then
                r.talentClick:SetShown(yes)
                r.talentClick:EnableMouse(yes)
            end
        end
    end
    if s.jump then
        r.jump = s.jump
    elseif s.areaID or s.qid or (s.mapID and s.x and s.y) then
        r.jump = function() return MarkOnMap(s) end
    else
        r.jump = nil
    end
    r.onItemClick = s.onItemClick
    r.onItemRight = s.onItemRight
    r.tipFn = s.tipFn
    r.tipHint = s.tipHint
    r.delAct = type(s.del) == "table" and type(s.del.act) == "function" and s.del.act or nil
    r.delTipTitle = type(s.del) == "table" and s.del.title or nil
    r.delTip = type(s.del) == "table" and s.del.desc or nil
    return rowHi
end

function O.PreviewRow(parent, s, it, x, y, w, iconSz)
    local r = NewRowFrame(parent, false)
    local rowH = ROW_H
    if iconSz + 12 > rowH then rowH = iconSz + 12 end
    local textLeft = iconSz + 16
    local textW = w - textLeft - 36
    local rowHi = PaintSubRow(r, s, it, { iconSz = iconSz, rowH = rowH, textLeft = textLeft, textW = textW, contentW = w, ri = 0, interactive = false })
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    r:SetWidth(w)
    r:SetHeight(rowHi)
    r:Show()
    return r, rowHi
end

local function Layout(res)
    if InCombat() then return end
    local list = (res and res.items) or {}
    local n = #list
    local ci, hi, ri = 0, 0, 0
    if moreText then moreText:Hide() end

    local want = {}
    for i = 1, n do
        local subs = list[i].list
        if type(subs) == "table" and #subs > 0 and not (list[i].kind == "quest" and O.QuestFold()) then want[i] = #subs end
    end

    local iconSz = tonumber(Cfg().icon) or 32
    if iconSz < 12 then iconSz = 12 end
    if iconSz > 44 then iconSz = 44 end
    local rowH = ROW_H
    if iconSz + 12 > rowH then rowH = iconSz + 12 end
    local textLeft = iconSz + 16
    local textW = PANEL_W - PAD * 2 - textLeft - 36

    local function SubExtraH(s)
        local t = s and s.sub
        if type(t) ~= "string" then return 0 end
        local nl = 0
        for _ in t:gmatch("\n") do nl = nl + 1 end
        return nl * 16
    end

    local function HeightFor(cap)
        local h = 0
        for i = 1, n do
            local c = want[i]
            if c and c > 0 then
                local shown = c > cap and cap or c
                local ex = 0
                local sl = list[i].list
                if sl then
                    for k = 1, math.min(shown, #sl) do ex = ex + SubExtraH(sl[k]) end
                end
                h = h + HEAD_H + 2 + shown * (rowH + ROW_GAP) + ex
                if c > shown then h = h + 18 end
            else
                local cardH = CARD_H
                if list[i] and list[i].statuscard then cardH = StatusCardH()
                elseif list[i] and list[i].instancecard then cardH = InstanceCardH()
                elseif list[i] and list[i].btn then cardH = CARD_H + 26 end
                h = h + cardH + GAP
            end
        end
        return h
    end

    local maxH = ((UIParent and UIParent:GetHeight()) or 900) - 120
    local cap = ROW_MAX
    while cap > 1 and HeightFor(cap) > maxH do cap = cap - 1 end

    local y = TOP_Y
    local contentBottom = nil
    for i = 1, n do
        local it = list[i]
        local subs = it.list
        local qCollapsed = (it.kind == "quest") and type(subs) == "table" and #subs > 0 and O.QuestFold()
        if type(subs) == "table" and #subs > 0 and not qCollapsed then
            hi = hi + 1
            local h = MakeHead(hi)
            h:ClearAllPoints()
            h:SetPoint("TOPLEFT", panel, "TOPLEFT", PAD, y)
            h:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -PAD, y)
            h:SetHeight(HEAD_H)
            h.label:SetText(it.title or "")
            h.cnt:SetText(it.cntText or string.format(L["%d 个"], #subs))
            h:Show()
            if it.kind == "quest" then
                h.arr:ClearAllPoints()
                h.arr:SetPoint("LEFT", h, "LEFT", 2, 0)
                h.arr:SetRotation(math.pi)
                h.arr:Show()
                h.label:ClearAllPoints()
                h.label:SetPoint("LEFT", h, "LEFT", 18, 0)
                h.hit:ClearAllPoints()
                h.hit:SetPoint("TOPLEFT", h, "TOPLEFT", 0, 0)
                h.hit:SetPoint("BOTTOMRIGHT", h, "BOTTOMRIGHT", 0, 0)
                h.hit:SetScript("OnClick", function() O.ToggleQuestFold() end)
                h.hit:SetScript("OnEnter", function()
                    if panel.hoverCatch then
                        local f = panel.hoverCatch:GetScript("OnEnter")
                        if f then f(panel.hoverCatch) end
                    end
                    Tip(h, L["点击折叠 / 展开该组"], nil)
                end)
                h.hit:SetScript("OnLeave", function()
                    if panel.hoverCatch then
                        local f = panel.hoverCatch:GetScript("OnLeave")
                        if f then f(panel.hoverCatch) end
                    end
                    HideTip()
                end)
                h.hit:Show()
            else
                if h.arr then h.arr:Hide() end
                h.hit:Hide()
                h.label:ClearAllPoints()
                h.label:SetPoint("LEFT", h, "LEFT", 2, 0)
            end
            y = y - (HEAD_H + 2)
            local shown = #subs > cap and cap or #subs
            for k = 1, shown do
                local s = subs[k]
                ri = ri + 1
                local r = MakeRow(ri)
                local rowHi = PaintSubRow(r, s, it, { iconSz = iconSz, rowH = rowH, textLeft = textLeft, textW = textW, contentW = PANEL_W - PAD * 2, ri = ri, interactive = true })
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", panel, "TOPLEFT", PAD, y)
                r:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -PAD, y)
                r:SetHeight(rowHi)
                r:Show()
                contentBottom = y - rowHi
                y = y - (rowHi + ROW_GAP)
            end
            if #subs > shown and moreText then
                local more = string.format(L["还有 %d 个，打开手册查看"], #subs - shown)
                if it.kind == "legacycd" then more = string.format(L["还有 %d 个角色未显示"], #subs - shown) end
                moreText:SetText(more)
                moreText:ClearAllPoints()
                moreText:SetPoint("TOPLEFT", panel, "TOPLEFT", PAD + 4, contentBottom - 4)
                moreText:Show()
                y = contentBottom - 20
                contentBottom = y + 2
            end
        else
            ci = ci + 1
            local card = O.MakeCard(ci)
            if qCollapsed then it = O.QuestSummaryItem(it) end
            if not (it and it.instancecard) then
                if O.__instCardFrame == card then O.__instCardFrame = nil end
                O.HideInstanceExtras(card)
                if card.dur then card.dur:Hide() end
                if card.lockL then card.lockL:Hide() end
                if card.lockR then card.lockR:Hide() end
                if card.text then card.text:Hide() end
                if card.bL then card.bL:Hide() end
                if card.bV then card.bV:Hide() end
                if card.rLab then card.rLab:Hide() end
                if card.rBig then card.rBig:Hide() end
                if card.rCd then card.rCd:Hide() end
                if card.bDiv then card.bDiv:Hide() end
                if card.rCol then card.rCol:Hide() end
                if card.gear then card.gear:Hide() end
                if card.__offBtn then
                    card.__offBtn.__on = nil
                    card.__offBtn.ownerKey = nil
                    card.__offBtn.ownerAction = nil
                    card.__offBtn:Hide()
                end
                if card.ichips then
                    for z2 = 1, #card.ichips do card.ichips[z2]:Hide() end
                end
            end
            card.__dfStatusShown = nil
            if card.editField and not (it and it.statuscard) then card.editField:Hide() end
            if card.status and not (it and it.statuscard) then card.status:Hide() end
            if card.guide and not (it and it.statuscard) then card.guide:Hide() end
            if card.title and not (it and it.statuscard) then card.title:SetWidth(PANEL_W - PAD * 2 - 60) end
            if card.text and not (it and it.statuscard) then card.text:Show() end
            card.title:SetText(it.title or "")
            card.text:SetText(it.text or "")
            local textH = 14
            if it.btn then
                card.text:SetWordWrap(true)
                card.text:SetWidth(PANEL_W - PAD * 2 - 60)
                textH = card.text:GetStringHeight() or 14
                if textH < 14 then textH = 14 end
            else
                card.text:SetWordWrap(false)
                card.text:SetWidth(PANEL_W - PAD * 2 - 60)
            end
            if it.icon then
                if not it.statuscard then
                    card.icon:SetTexture(it.icon)
                    card.icon:ClearAllPoints()
                    card.icon:SetPoint("TOPLEFT", card, "TOPLEFT", 10, -(9 + (18 + textH) / 2 - 16))
                end
                card.icon:Show()
            else
                card.icon:Hide()
            end
            if it.name and it.name ~= "" then
                card.name:SetText(it.name)
                local tw = (card.title:GetStringWidth() or 40) + 6
                local nx = 50 + tw
                local nw = PANEL_W - PAD * 2 - nx - 10
                if nw < 40 then nw = 40 end
                card.name:ClearAllPoints()
                card.name:SetPoint("TOPLEFT", card, "TOPLEFT", nx, -10)
                card.name:SetWidth(nw)
                card.name:Show()
            else
                card.name:SetText("")
                card.name:Hide()
            end
            if card.chip and ns.hui and ns.hui.PaintSolidChip then
                local chip = it.chipText or tostring(it.n or 0)
                if it.noChip then chip = "" end
                ns.hui.PaintSolidChip(card.chip, chip, ns.hui.ACCENT, 32)
            end
            local ch = CARD_H
            if it.bagcleanup then
                SetOffOverlay(card, card.icon, nil, function()
                    local BC = ns.BagCleanup
                    if BC and BC.DB then BC.DB().on = false end
                end, L["已永久关闭背包清理提醒"])
                card.act:Hide()
                card.act2:Hide()
                card.act3:Hide()
                card.stat:Hide()
                card.onAct = nil
                card.onAct2 = nil
                card.onAct3 = nil
                card.hint = nil
                card.hint2 = nil
                card.hint3 = nil
                local vis = {}
                if it.btn3 and it.btn3 ~= "" then vis[#vis + 1] = { b = card.act3, label = it.btn3, w = 78, on = it.onClick3, hint = it.hint3 } end
                if it.btn2 and it.btn2 ~= "" then vis[#vis + 1] = { b = card.act2, label = it.btn2, w = 52, on = it.onClick2, hint = it.hint2 } end
                if it.btn and it.btn ~= "" then vis[#vis + 1] = { b = card.act, label = it.btn, w = 98, on = it.onClick, hint = it.hint } end
                local anchorBt
                for vi = #vis, 1, -1 do
                    local v = vis[vi]
                    v.b:SetText(v.label)
                    v.b:SetWidth(v.w)
                    v.b:SetHeight(22)
                    v.b:ClearAllPoints()
                    if anchorBt then
                        v.b:SetPoint("RIGHT", anchorBt, "LEFT", -6, 0)
                    else
                        v.b:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -8, 8)
                    end
                    v.b:Show()
                    anchorBt = v.b
                end
                if it.btn and it.btn ~= "" then card.onAct = it.onClick; card.hint = it.hint end
                if it.btn2 and it.btn2 ~= "" then card.onAct2 = it.onClick2; card.hint2 = it.hint2 end
                if it.btn3 and it.btn3 ~= "" then card.onAct3 = it.onClick3; card.hint3 = it.hint3 end
                ch = 27 + textH + 6 + 22 + 8
            elseif it.btn then
                ch = 27 + textH + 6 + 22 + 8
                local has2 = it.btn2 and it.btn2 ~= ""
                local has3 = it.btn3 and it.btn3 ~= ""
                local bw
                if has2 or has3 then
                    bw = UniformW(card.act, it.btn, it.btn2, it.btn3)
                    FitBtn(card.act, it.btn, bw)
                else
                    FitBtn(card.act, it.btn)
                end
                card.onAct = it.onClick
                card.hint = it.hint
                card.act:Show()
                if has2 then
                    FitBtn(card.act2, it.btn2, bw)
                    card.onAct2 = it.onClick2
                    card.hint2 = it.hint2
                    card.act2:ClearAllPoints()
                    card.act2:SetPoint("BOTTOM", card, "BOTTOM", 0, 8)
                    card.act2:Show()
                else
                    card.onAct2 = nil
                    card.hint2 = nil
                    card.act2:Hide()
                end
                if has3 then
                    FitBtn(card.act3, it.btn3, bw)
                    card.hint3 = it.hint3
                    card.act3:ClearAllPoints()
                    card.act3:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 8, 8)
                    card.act3:Show()
                    local scc = (ns.CampWatch and ns.CampWatch.SitCmd and ns.CampWatch.SitCmd()) or "/sit"
                    local sb = ActBtn(panel, "card" .. ci .. "sit")
                    if sb then
                        sb.actKind, sb.actValue = "macro", scc
                        sb:SetAttribute("type", "macro")
                        sb:SetAttribute("macrotext", scc)
                        sb.tipText = it.hint3
                        sb:ClearAllPoints()
                        sb:SetPoint("BOTTOMLEFT", card.act3, "BOTTOMLEFT", 0, 0)
                        sb:SetPoint("TOPRIGHT", card.act3, "TOPRIGHT", 0, 0)
                        sb:SetHeight(22)
                        sb:SetFrameLevel(card:GetFrameLevel() + 6)
                        sb:Show()
                        sb.usedNow = true
                    end
                else
                    card.hint3 = nil
                    card.act3:Hide()
                end
                if it.stat and it.stat ~= "" then
                    local sc = it.statOn and ACC or DIM
                    card.stat:SetText(it.stat)
                    card.stat:SetTextColor(_G.DF_NS.VisualComp.RGB(sc[1], sc[2], sc[3]))
                    card.stat:ClearAllPoints()
                    card.stat:SetPoint("RIGHT", card.act, "LEFT", -8, 0)
                    card.stat:SetJustifyH("RIGHT")
                    card.stat:SetWidth(150)
                    card.stat:Show()
                else
                    card.stat:Hide()
                end
            else
                card.onAct = nil
                card.hint = nil
                card.onAct2 = nil
                card.hint2 = nil
                card.hint3 = nil
                card.act:Hide()
                card.act2:Hide()
                card.act3:Hide()
                card.stat:Hide()
            end
            if it.statuscard then
                ch = PaintStatusCard(card, it)
            else
                if card.rareBtn then card.rareBtn:Hide() end
                card.__dfPortrait = false
                if it.instancecard then ch = O.PaintInstanceCard(card, it) end
            end
            local cardAct = it.onCard or it.useMacro or it.useItem
            card:SetScript("OnMouseUp", nil)
            if cardAct then
                card:EnableMouse(true)
                card.cardHint = it.cardHint
                card:SetScript("OnEnter", function()
                    if card.cardHint then Tip(card, card.cardHint, nil) end
                end)
                card:SetScript("OnLeave", function()
                    HideTip()
                end)
            else
                card:EnableMouse(false)
                card.cardHint = nil
                card:SetScript("OnEnter", nil)
                card:SetScript("OnLeave", nil)
            end
            if it.onCard then
                local cmd = (ns.CampWatch and ns.CampWatch.SitCmd and ns.CampWatch.SitCmd()) or "/sit"
                ActPlace(ActBtn(panel, "card" .. ci), card, it.cardHint, "macro", cmd,
                    ch - (it.btn and 30 or 0) - 1, 1)
            elseif cardAct then
                ActPlace(ActBtn(panel, "card" .. ci), card, it.cardHint,
                    it.useItem and "item" or "macro",
                    it.useItem and ("item:" .. it.useItem) or it.useMacro,
                    ch - (it.btn and 30 or 0) - 1, 1)
            end
            if qCollapsed then
                if not card.hit then
                    card.hit = CreateFrame("Button", nil, panel)
                    card.hit:RegisterForClicks("LeftButtonUp")
                end
                card.hit:SetFrameLevel(card:GetFrameLevel() + 10)
                card.hit:ClearAllPoints()
                card.hit:SetPoint("TOPLEFT", card, "TOPLEFT", 0, 0)
                card.hit:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", 0, 0)
                card.hit:SetScript("OnClick", function() O.ToggleQuestFold() end)
                card.hit:SetScript("OnEnter", function()
                    if panel.hoverCatch then
                        local f = panel.hoverCatch:GetScript("OnEnter")
                        if f then f(panel.hoverCatch) end
                    end
                    Tip(card, L["点击折叠 / 展开该组"], nil)
                end)
                card.hit:SetScript("OnLeave", function()
                    if panel.hoverCatch then
                        local f = panel.hoverCatch:GetScript("OnLeave")
                        if f then f(panel.hoverCatch) end
                    end
                    HideTip()
                end)
                card.hit:Show()
            elseif card.hit then
                card.hit:Hide()
            end
            card:ClearAllPoints()
            card:SetPoint("TOPLEFT", panel, "TOPLEFT", PAD, y)
            card:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -PAD, y)
            card:SetHeight(ch)
            card:Show()
            contentBottom = y - ch
            y = y - (ch + GAP)
        end
    end
    for i = ci + 1, #cards do cards[i]:Hide(); if cards[i].hit then cards[i].hit:Hide() end end
    if panel.actBtns then
        for _, b in pairs(panel.actBtns) do
            if b.usedNow then
                b.usedNow = nil
            elseif not InCombatLockdown() then
                b:Hide()
            end
        end
    end
    for i = hi + 1, #heads do heads[i]:Hide(); if heads[i].hit then heads[i].hit:Hide() end end
    if not InCombatLockdown() then
        for i = ri + 1, #subRows do subRows[i]:Hide() end
    end

    local btY = (contentBottom or (TOP_Y + 4)) - GAP
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", panel, "TOPLEFT", PAD, btY)
    row:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -PAD, btY)
    row:SetHeight(24)
    row:Show()
    if not (InCombatLockdown and InCombatLockdown()) then
        panel:SetHeight(-btY + 24 + PAD)
    end
end

function O.ToggleQuestFold()
    if InCombat and InCombat() then return end
    O.SetQuestFold(not O.QuestFold())
    if panel and panel:IsShown() then Layout(current) end
end

local function Open(keep)
    if not panel or panel:IsShown() then return end
    if InCombat() then return end
    if opts then opts:Hide() end
    if O.RefreshInstanceCard then O.RefreshInstanceCard() end
    do
        local MWm = ns.MapWindowModule
        if MWm and MWm.MinioCardWanted and MWm.MinioCardWanted() then O.Refresh() end
    end
    Layout(current)
    panel:SetAlpha(0)
    if panel.hoverCatch then panel.hoverCatch:EnableMouse(true) end
    local function apply(e)
        if InCombat() then return end
        panel:ClearAllPoints()
        panel:SetPoint("LEFT", orb, "RIGHT", 8 - SLIDE * (1 - e), 0)
        panel:SetAlpha(e)
    end
    apply(0)
    panel:Show()
    openedAt = (GetTime and GetTime()) or 0
    StartTween(0.18, apply)
    StartHideTimer(keep)
    if O.InstThrottleBump then O.InstThrottleBump() end
end

local function CbTipBody()
    local parts = {}
    local items = current and current.items
    if type(items) == "table" then
        for _, it in ipairs(items) do
            if #parts >= 8 then break end
            local s = it.name
            if type(s) == "string" and s ~= "" then parts[#parts + 1] = "· " .. s end
        end
    end
    return table.concat(parts, "\n")
end

local function Toggle()
    if panel and panel:IsShown() then
        Close()
    elseif InCombatLockdown and InCombatLockdown() then
        O.CbPreviewToggle()
    else
        Open()
    end
end

O.__pendShow = {}

local function WantShow(f, want)
    local pendShow = O.__pendShow
    if not f then return end
    if want then
        if f:IsShown() then
            pendShow[f] = nil
            return
        end
        if InCombat() then
            pendShow[f] = true
            return
        end
        pendShow[f] = nil
        f:Show()
        return
    end
    pendShow[f] = nil
    if f:IsShown() then f:Hide() end
end

local function Pulse()
    if InCombat() then return end
    if not badge or not badge:IsShown() then return end
    pulseT = 0
    if pulseFrame then pulseFrame:Show() end
end

local function RowPresent(ikind)
    local res = current
    if type(res) ~= "table" or type(res.items) ~= "table" then return false end
    for i = 1, #res.items do
        local it = res.items[i]
        if it.kind == "buff" and type(it.list) == "table" then
            for k = 1, #it.list do
                if it.list[k].ikind == ikind then return true end
            end
        end
    end
    return false
end

local function RowShownNow(ikind)
    return panel ~= nil and panel:IsShown() and not InCombat() and RowPresent(ikind)
end

function O.Update(res)
    do
        local MWm = ns.MapWindowModule
        local showMapCard = (Cfg().mapCard ~= false)
        if MWm and MWm.MinioCardWanted and MWm.MinioCardWanted() and MWm.TodoCard and showMapCard then
            local g = MWm.TodoCard()
            if g and g.list then
                res = res or {}
                res.items = res.items or {}
                if not res.__dfMapCard then
                    table.insert(res.items, 1, g)
                    res.__dfMapCard = true
                end
            end
        elseif res and type(res.items) == "table" and res.__dfMapCard then
            for i = #res.items, 1, -1 do
                local it = res.items[i]
                if type(it) == "table" and it.kind == "mapcard" then table.remove(res.items, i) end
            end
            res.__dfMapCard = false
        end
    end
    do
        local BCM = ns.BagCleanup
        if res and type(res.items) == "table" then
            for i = #res.items, 1, -1 do
                local it = res.items[i]
                if it and it.kind == "bagcleanup" then table.remove(res.items, i) end
            end
            local cards = (BCM and BCM.Card) and BCM.Card() or nil
            if cards and ns.BagCleanup and ns.BagCleanup.DB and ns.BagCleanup.DB().hideEmpty == true then local b = cards[1]; if b and b.bagcleanup and not b.icon then cards = nil end end
            if cards then
                for i = #cards, 1, -1 do table.insert(res.items, 1, cards[i]) end
                res.__bagActive = true
            else
                res.__bagActive = false
            end
        end
    end
    do
        if res and type(res.items) == "table" then
            local _sc = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG() or {}
            local _show = (_sc.statusCard ~= false)
            res.__statusActive = _show
            O.rareList = {}
            if _show then
                local _cid = O.CurDungeonId()
                if _cid and (_sc.rareTarget ~= false) then O.rareList = O.RareNamesFor(_cid) else O.rareList = {} end
                local db = ns.DB and ns.DB()
                if db then
                    db.ui = db.ui or {}
                    db.ui.statusCard = db.ui.statusCard or {}
                    local sc = db.ui.statusCard
                    if #O.rareList > 0 then
                        local cur = sc.targetName or ""
                        local idx
                        for i = 1, #O.rareList do
                            if O.rareList[i] == cur then idx = i break end
                        end
                        if cur == "" then
                            sc.targetName = O.rareList[1]
                            sc.rareIdx = 1
                        elseif idx then
                            sc.rareIdx = idx
                        end
                    else
                        sc.rareIdx = 0
                    end
                end
            else
                local db = ns.DB and ns.DB()
                if db and db.ui and db.ui.statusCard then db.ui.statusCard.rareIdx = 0 end
            end
            for i = #res.items, 1, -1 do
                local it = res.items[i]
                if it and it.kind == "statuscard" then table.remove(res.items, i) end
            end
            if _show then
                table.insert(res.items, 1, {
                    kind = "statuscard",
                    statuscard = true,
                    title = L["状态卡"],
                    icon = "Interface\\Icons\\INV_Misc_QuestionMark",
                    noChip = true,
                })
            end
        end
    end
    do
        if res and type(res.items) == "table" and ns.InstanceTrack then
            for i = #res.items, 1, -1 do
                if res.items[i] and res.items[i].kind == "instancecard" then table.remove(res.items, i) end
            end
            local zc = (ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()) or {}
            if zc.instCard ~= false and not (O.__bossWinOn and bw and bw:IsShown()) then
                local snap = ns.InstanceTrack.Snapshot()
                if snap and snap.has then
                    table.insert(res.items, 1, {
                        kind = "instancecard",
                        instancecard = true,
                        snap = snap,
                        canWithdraw = snap.canWithdraw,
                        noChip = true,
                    })
                end
            end
        end
    end
    do
        local cid = O.CurDungeonId and O.CurDungeonId()
        if cid ~= O.__bossDropSlug then
            O.__bossDropSlug = cid
            O.__bossSel = 1
        end
        local db = ns.DB and ns.DB()
        local savedWin = db and db.ui and db.ui.cardWin
        if savedWin == nil then savedWin = db and db.ui and db.ui.bossWin end
        if savedWin ~= nil then O.__bossWinOn = (savedWin == true) end
        if O.__bossOpen == nil then O.__bossOpen = true end
        if O.__bossWinOn and Cfg().bossWin ~= false and Cfg().instCard ~= false and not (bw and bw:IsShown()) then
            if InCombatLockdown() then
                O.__pendingBossWin = true
            else
                O.SetBossWin(true)
            end
        end
    end
    if type(res) == "table" then
        res.__cntN = (ns.ZoneHint and ns.ZoneHint.CountN and ns.ZoneHint.CountN(res)) or res.total or 0
    end
    current = res
    do
        local zc = Cfg()
        local wantSz = tonumber(zc.icon) or 32
        if wantSz < 12 then wantSz = 12 end
        if wantSz > 44 then wantSz = 44 end
        local wantScal = 10
        if zc.badgeSizeOn ~= false then wantScal = tonumber(zc.badgeScale) or 10 end
        if wantScal < 8 then wantScal = 8 end
        if wantScal > 20 then wantScal = 20 end
        if O.__orbSizeApplied ~= (wantSz .. ":" .. wantScal) then ApplyOrbSize() end
    end
    if O.SyncPing then O.SyncPing() end
    if not badge then return end
    local onc = Cfg()
    local n = (res and res.total) or 0
    local cn = (res and res.__cntN) or 0
    local settingsOpen = opts and opts.IsShown and opts:IsShown() or false
    local wantOrb = onc.on ~= false
    if orb then
        local ghost = wantOrb and (onc.onlyTodo and not settingsOpen) and n == 0 and not (res and res.__bagActive)
        WantShow(orb, wantOrb)
        if ghost then
            if orb:IsMouseOver() or (panel and panel:IsShown()) then
                if orb:GetAlpha() ~= 1 then orb:SetAlpha(1) end
            elseif orb.revealed then
                O.ArmGhost()
            else
                if orb:GetAlpha() ~= 0 then orb:SetAlpha(0) end
            end
        elseif orb:IsShown() then
            if orb:GetAlpha() ~= 1 then orb:SetAlpha(1) end
        end
    end
    PaintRing(cn)
    if cn > 0 then
        if badgeText then badgeText:SetText(cn > 9 and "9+" or tostring(cn)) end
        WantShow(badge, true)
        if lastN ~= cn then Pulse() end
        lastN = cn
    else
        WantShow(badge, false)
        lastN = 0
    end
    local sawFood, sawRested = false, false
    for _, it in ipairs(res and res.items or {}) do
        if it.kind == "buff" and it.list then
            for _, r in ipairs(it.list) do
                if r.ikind == "food" then sawFood = true
                elseif r.ikind == "rested" then sawRested = true end
            end
        end
    end
    local cueVisible = panel ~= nil and panel:IsShown() and not InCombat()
    if onc.on ~= false and cueVisible then
        if sawFood and not lastFood and onc.voice == true and onc.foodVoice ~= false then
            O.SayVoice(FOOD_CUE, nil, function() return RowShownNow("food") end)
        end
        if sawRested and not lastRested and onc.voice == true and onc.restedVoice ~= false then
            O.SayVoice(RESTED_CUE, nil, function() return RowShownNow("rested") end)
        end
    end
    lastFood, lastRested = sawFood, sawRested
    if panel ~= nil and panel:IsShown() then Layout(res) end
end

function O.Reveal(res, reason)
    O.Update(res)
    local mode = Cfg().mode or "auto"
    if mode == "silent" or mode == "badge" then return end
    if Cfg().noAutoPopup ~= false then return end
    if reason == "tent" then
        if panel and panel:IsShown() then StartHideTimer(true) else Open(true) end
    elseif reason == "login" or reason == "zone" or reason == "manual" then
        Open()
    end
end

function O.IsShown()
    return panel ~= nil and panel:IsShown()
end

function O.Hide()
    Close()
    if orb then
        if type(InCombatLockdown) == "function" and InCombatLockdown() then
            orb.hidePending = true
        else
            orb:Hide()
        end
    end
end

local function InitVoiceBtn()
    voiceBtn = CreateFrame("Button", nil, panel, "BackdropTemplate")
    voiceBtn:SetSize(SIDE_S, SIDE_S)
    voiceBtn:SetPoint("CENTER", panel, "TOPRIGHT", -100, -22)
    voiceBtn:SetFrameLevel(panel:GetFrameLevel() + 4)
    if ns.hui and ns.hui.SkinButton then ns.hui.SkinButton(voiceBtn, { noFrame = true }) end
    voiceBtn.hover = false
    voiceBtn.tex = voiceBtn:CreateTexture(nil, "ARTWORK")
    voiceBtn.tex:SetSize(19, 19)
    voiceBtn.tex:SetPoint("CENTER", voiceBtn, "CENTER", 0, 0)
    voiceBtn.tex:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Prof\\prof_mute.tga")
    voiceBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        local c = Cfg()
        c.voice = not (c.voice == true)
        PaintVoiceBtn()
        O.SayVoice((c.voice == true) and ON_CUE or OFF_CUE, true)
        if voiceBtn:IsMouseOver() then
            Tip(voiceBtn, L["语音"], (c.voice == true) and L["语音提示：开启（点击静音）"] or L["语音提示：已静音（点击恢复）"])
        end
    end)
    voiceBtn:SetScript("OnEnter", function()
        local c = Cfg()
        Tip(voiceBtn, L["语音"], (c.voice ~= true) and L["语音提示：已静音（点击恢复）"] or L["语音提示：开启（点击静音）"])
    end)
    voiceBtn:SetScript("OnLeave", function()
        HideTip()
    end)
    if ns.ForeverSkin and ns.ForeverSkin.Register then ns.ForeverSkin.Register(voiceBtn, "icon") end
    PaintVoiceBtn()
end

O.PaintTodoHeader = function()
    local native = ns.ForeverSkin and ns.ForeverSkin.IsActive()
    local function place(bt, size, x, y, hit, center)
        if not bt then return end
        bt:SetSize(size, size)
        bt:SetHitRectInsets(hit, hit, hit, hit)
        bt:ClearAllPoints()
        if center then
            bt:SetPoint("CENTER", panel, "TOPRIGHT", x, y)
        else
            bt:SetPoint("TOPRIGHT", panel, "TOPRIGHT", x, y)
        end
    end
    if native then
        place(closeBtn, 28, 0, 3, 0, false)
        place(manage, 20, -30, -1, -1, false)
        place(gear, 20, -60, -1, -1, false)
        place(voiceBtn, 20, -90, -1, -1, false)
    else
        place(closeBtn, CLOSE_S, -22, -22, -3, true)
        place(manage, MANAGE_S, -48, -22, -3, true)
        place(gear, SIDE_S, -74, -22, -3, true)
        place(voiceBtn, SIDE_S, -100, -22, -3, true)
    end
    if closeBtn and closeBtn.tex then closeBtn.tex:SetShown(not native) end
    local gs = native and 14 or 19
    if gear and gear.tex then
        gear.tex:SetSize(gs, gs)
        if gear:IsMouseOver() then
            gear.tex:SetVertexColor(1, 1, 1)
        elseif native then
            gear.tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.80, 0.69, 0.51, 1))
        else
            gear.tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(GLYPH, GLYPH, GLYPH, 1))
        end
    end
    if voiceBtn and voiceBtn.tex then voiceBtn.tex:SetSize(gs, gs) end
    if manage and manage.paint then manage.paint((manage:IsMouseOver() and 1) or GLYPH) end
    if panel and panel.title then
        panel.title:SetFont(ns.FONT, native and 15 or 16, "")
        panel.title:ClearAllPoints()
        panel.title:SetPoint("TOPLEFT", panel, "TOPLEFT", PAD, native and -5 or -12)
    end
    PaintVoiceBtn()
end

function O.Init()
    if orb then
        ApplyPos()
        return
    end

    orb = CreateFrame("Button", "DFZoneOrb", UIParent, "SecureActionButtonTemplate")
    orb:SetSize(ORB_SIZE, ORB_SIZE)
    orb:SetFrameStrata("MEDIUM")
    orb:SetFrameLevel(300)
    orb:SetClampedToScreen(true)
    orb:SetMovable(true)
    orb:RegisterForDrag("LeftButton")
    orb:EnableMouse(true)
    ApplyPos()

    disc = orb:CreateTexture(nil, "BACKGROUND")
    disc:SetPoint("CENTER", orb, "CENTER", 0, 0)
    disc:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
    disc:SetVertexColor(_G.DF_NS.VisualComp.RGB(0x10 / 255, 0x13 / 255, 0x1A / 255, 1))

    ring = orb:CreateTexture(nil, "BORDER")
    ring:SetPoint("CENTER", orb, "CENTER", 0, 0)
    ring:SetAtlas("Talents-Main-Ring-c60")

    icon = orb:CreateTexture(nil, "ARTWORK")
    icon:SetSize(30, 30)
    icon:SetPoint("CENTER", orb, "CENTER", 0, 0)
    icon:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Brand\\DungeonsForever")

    badge = CreateFrame("Frame", nil, orb)
    badge:SetSize(20, 20)
    badge:SetPoint("TOPRIGHT", orb, "TOPRIGHT", 4, 4)
    badge:SetFrameLevel(orb:GetFrameLevel() + 5)
    local disc2 = badge:CreateTexture(nil, "BACKGROUND")
    disc2:SetAllPoints(badge)
    disc2:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
    disc2:SetVertexColor(_G.DF_NS.VisualComp.RGB(0x7F / 255, 0x1F / 255, 0x1F / 255, 1))
    badgeText = badge:CreateFontString(nil, "OVERLAY")
    badgeText:SetFont(ns.FONT, 11, "OUTLINE")
    badgeText:SetPoint("CENTER", badge, "CENTER", 0, 0)
    badgeText:SetTextColor(1, 1, 1)
    badge:Hide()

    pulseFrame = CreateFrame("Frame")
    pulseFrame:Hide()
    pulseFrame:SetScript("OnUpdate", function(_, dt)
        pulseT = pulseT + dt
        local k = pulseT / 0.32
        if k >= 1 then
            pulseFrame:Hide()
            if badge then badge:SetScale(1) end
            return
        end
        if badge then badge:SetScale(1 + 0.32 * math.sin(k * math.pi)) end
    end)

    tweener = CreateFrame("Frame")
    tweener:Hide()
    tweener:SetScript("OnUpdate", function(_, dt)
        if not job then
            tweener:Hide()
            return
        end
        if O.InCombat() then
            job = nil
            tweener:Hide()
            Close()
            return
        end
        job.t = job.t + dt
        local k = job.t / job.dur
        if k > 1 then k = 1 end
        local e = 1 - (1 - k) * (1 - k) * (1 - k)
        job.apply(e)
        if k >= 1 then
            local done = job.done
            job = nil
            tweener:Hide()
            if done then done() end
        end
    end)

    panel = CreateFrame("Frame", "DFZoneOrbPanel", UIParent, "BackdropTemplate")
    panel:SetSize(PANEL_W, 120)
    panel:SetPoint("LEFT", orb, "RIGHT", 8, 0)
    panel:SetFrameStrata("MEDIUM")
    panel:SetFrameLevel(400)
    panel:SetClampedToScreen(true)
    panel:EnableMouse(false)
    panel.escProxy = CreateFrame("Frame", "DFZoneOrbEscProxy", UIParent)
    panel.escProxy:Hide()
    panel.escProxy:SetScript("OnHide", function()
        if panel and panel:IsShown() then Close() end
    end)
    panel:HookScript("OnShow", function()
        if panel.escProxy and not panel.escProxy:IsShown() then panel.escProxy:Show() end
    end)
    panel:HookScript("OnHide", function()
        if panel.escProxy and panel.escProxy:IsShown() then panel.escProxy:Hide() end
        if opts and opts:IsShown() then opts:Hide() end
    end)
    panel:Hide()
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
        local fill = ns.hui.SkinPopup(panel, 10, "both", ns.hui.layer.L0)
        if fill then panel.__dfWindowFill = fill end
    end
    if ns.ForeverSkin and ns.ForeverSkin.Register then
        ns.ForeverSkin.Register(panel, "window")
    end

    panel.hoverCatch = CreateFrame("Frame", nil, panel)
    panel.hoverCatch:SetAllPoints(panel)
    panel.hoverCatch:SetFrameLevel(panel:GetFrameLevel() + 1)
    panel.hoverCatch:EnableMouse(true)
    panel.hoverCatch:SetScript("OnEnter", function()
        hovered = true
        hideToken = hideToken + 1
    end)
    panel.hoverCatch:SetScript("OnLeave", function()
        hovered = false
        StartHideTimer()
    end)

    panel.title = panel:CreateFontString(nil, "OVERLAY")
    panel.title:SetFont(ns.FONT, 16, "")
    panel.title:SetPoint("TOPLEFT", panel, "TOPLEFT", PAD, -12)
    panel.title:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))

    panel.count = panel:CreateFontString(nil, "OVERLAY")
    panel.count:SetFont(ns.FONT, 14, "")
    panel.count:SetPoint("LEFT", panel.title, "RIGHT", 8, 0)
    panel.count:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))

    moreText = panel:CreateFontString(nil, "OVERLAY")
    moreText:SetFont(ns.FONT, 14, "")
    moreText:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
    moreText:Hide()

    closeBtn = CreateFrame("Button", nil, panel, "BackdropTemplate")
    closeBtn:SetSize(CLOSE_S, CLOSE_S)
    closeBtn:SetPoint("CENTER", panel, "TOPRIGHT", -22, -22)
    closeBtn:SetFrameLevel(panel:GetFrameLevel() + 4)
    if ns.hui and ns.hui.SkinButton then ns.hui.SkinButton(closeBtn, { noFrame = true }) end
    local ct = closeBtn:CreateTexture(nil, "ARTWORK")
    ct:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\textures\\YY_close")
    ct:SetSize(32, 32)
    ct:SetPoint("CENTER", closeBtn, "CENTER", 0, 0.4)
    ct:SetVertexColor(_G.DF_NS.VisualComp.RGB(GLYPH, GLYPH, GLYPH))
    closeBtn.tex = ct
    closeBtn:SetScript("OnClick", function()
        if InCombatLockdown and InCombatLockdown() then
            print((_G.DF_NS.VisualComp.Code("46bf72") .. "[无限副本手册]|r ") .. L["战斗中无法关闭，脱战后自动收起"])
        end
        Close()
    end)
    closeBtn:SetScript("OnEnter", function()
        ct:SetVertexColor(1, 1, 1)
        Tip(closeBtn, L["关闭"], L["收起抽屉，角标继续显示待办数"], nil)
    end)
    closeBtn:SetScript("OnLeave", function()
        ct:SetVertexColor(_G.DF_NS.VisualComp.RGB(GLYPH, GLYPH, GLYPH))
        HideTip()
    end)

    row = CreateFrame("Frame", nil, panel)
    row:SetFrameLevel(panel:GetFrameLevel() + 2)

    local function MakeBtn(text)
        local b = ns.CreateButton(row)
        b:SetSize(82, 24)
        b:SetText(text)
        return b
    end

    btnOpen = MakeBtn(L["打开手册"])
    btnOpen:SetPoint("LEFT", row, "LEFT", 0, 0)
    btnSkip = MakeBtn(L["本次忽略"])
    btnSkip:SetPoint("CENTER", row, "CENTER", 0, 0)
    btnBlock = MakeBtn(L["永久忽略"])
    btnBlock:SetPoint("RIGHT", row, "RIGHT", 0, 0)

    btnOpen:HookScript("OnEnter", function()
        Tip(btnOpen, L["打开手册"], L["查看完整的地图待办、副本与探索清单"], nil)
    end)
    btnOpen:HookScript("OnLeave", HideTip)
    btnSkip:HookScript("OnEnter", function()
        Tip(btnSkip, L["本次忽略"], L["本次登录内不再提醒这张地图"], L["重新登录或重载后恢复"])
    end)
    btnSkip:HookScript("OnLeave", HideTip)
    btnBlock:HookScript("OnEnter", function()
        Tip(btnBlock, L["永久忽略"], L["加入黑名单，以后进入这张地图都不再提醒"], L["可在管理忽略里恢复"])
    end)
    btnBlock:HookScript("OnLeave", HideTip)

    manage = CreateFrame("Button", nil, panel, "BackdropTemplate")
    manage:SetSize(MANAGE_S, MANAGE_S)
    manage:SetPoint("CENTER", panel, "TOPRIGHT", -48, -22)
    manage:SetFrameLevel(panel:GetFrameLevel() + 4)
    if ns.hui and ns.hui.SkinButton then ns.hui.SkinButton(manage, { noFrame = true }) end
    manage.tex = {}
    local function paintManage(v)
        local r, g, b = v, v, v
        if v ~= 1 and ns.ForeverSkin and ns.ForeverSkin.IsActive() then
            r, g, b = 0.80, 0.69, 0.51
        end
        for i = 1, #manage.tex do manage.tex[i]:SetColorTexture(_G.DF_NS.VisualComp.RGB(r, g, b, 1)) end
    end
    manage.paint = paintManage
    do
        local g = GLYPH
        for i = 1, 3 do
            local yy = 4.5 - (i - 1) * 4.5
            local dot = manage:CreateTexture(nil, "ARTWORK")
            dot:SetColorTexture(_G.DF_NS.VisualComp.RGB(g, g, g, 1))
            dot:SetSize(2.2, 2.2)
            dot:SetPoint("CENTER", manage, "CENTER", -4.2, yy)
            manage.tex[#manage.tex + 1] = dot
            local bar = manage:CreateTexture(nil, "ARTWORK")
            bar:SetColorTexture(_G.DF_NS.VisualComp.RGB(g, g, g, 1))
            bar:SetSize(7.2, 1.5)
            bar:SetPoint("CENTER", manage, "CENTER", 0.8, yy)
            manage.tex[#manage.tex + 1] = bar
        end
    end
    manage:SetScript("OnEnter", function()
        paintManage(1)
        Tip(manage, L["管理忽略"], L["查看与恢复已忽略的地图和小项"])
    end)
    manage:SetScript("OnLeave", function()
        paintManage(GLYPH)
        HideTip()
    end)
    manage:SetScript("OnClick", function()
        ns.PlaySound(1)
        Close()
        if ns.ZoneHintList and ns.ZoneHintList.Open then ns.ZoneHintList.Open() end
    end)

    gear = CreateFrame("Button", "DFZoneOrbGear", panel, "BackdropTemplate")
    gear:SetSize(SIDE_S, SIDE_S)
    gear:SetPoint("CENTER", panel, "TOPRIGHT", -74, -22)
    gear:SetFrameLevel(panel:GetFrameLevel() + 4)
    if ns.hui and ns.hui.SkinButton then ns.hui.SkinButton(gear, { noFrame = true }) end
    local gt = gear:CreateTexture(nil, "ARTWORK")
    gt:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\textures\\DF_Settings")
    gt:SetSize(19, 19)
    gt:SetPoint("CENTER")
    gt:SetVertexColor(_G.DF_NS.VisualComp.RGB(GLYPH, GLYPH, GLYPH, 1))
    gear.tex = gt

    InitVoiceBtn()
    if ns.ForeverSkin and ns.ForeverSkin.Register then
        ns.ForeverSkin.Register(closeBtn, "close")
        if ns.ForeverSkin.Suppress then ns.ForeverSkin.Suppress(closeBtn, closeBtn.tex) end
        ns.ForeverSkin.Register(manage, "icon")
        ns.ForeverSkin.Register(gear, "icon")
        if ns.ForeverSkin.OnChange then ns.ForeverSkin.OnChange(function() O.PaintTodoHeader() end) end
    end
    if O.PaintTodoHeader then O.PaintTodoHeader() end
    opts = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    O.__opts = opts
    opts:SetSize(750, 330)
    opts:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -8, -40)
    opts:SetFrameStrata("DIALOG")
    opts:SetFrameLevel(panel:GetFrameLevel() + 8)
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
        ns.hui.SkinPopup(opts, 8, "both", ns.hui.layer.L2)
        if ns.hui.SkinShadow then ns.hui.SkinShadow(opts, nil, nil, 8) end
    end
    opts:EnableMouse(true)
    opts:SetScript("OnEnter", function()
        hovered = true
        hideToken = hideToken + 1
    end)
    opts:SetScript("OnLeave", function()
        hovered = false
        StartHideTimer()
    end)
    opts:Hide()

    local OPTS_MARGIN = 8
    local function PlaceOpts()
        local sw = (UIParent.GetWidth and UIParent:GetWidth()) or 1920
        local sh = (UIParent.GetHeight and UIParent:GetHeight()) or 1080
        local pr = (panel.GetRight and panel:GetRight()) or sw
        local pl = (panel.GetLeft and panel:GetLeft()) or 0
        local pt = (panel.GetTop and panel:GetTop()) or sh
        local w = opts:GetWidth() or 620
        local h = opts:GetHeight() or 330
        local ty = pt - 46
        if ty < h + OPTS_MARGIN then ty = h + OPTS_MARGIN end
        if ty > sh - OPTS_MARGIN then ty = sh - OPTS_MARGIN end
        opts:ClearAllPoints()
        local right = pr - 8
        if right - w >= OPTS_MARGIN then
            opts:SetPoint("TOPRIGHT", UIParent, "BOTTOMLEFT", right, ty)
        else
            local left = pl + 8
            if left + w > sw - OPTS_MARGIN then left = math.max(OPTS_MARGIN, sw - OPTS_MARGIN - w) end
            opts:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, ty)
        end
    end

    local oph = opts:CreateFontString(nil, "OVERLAY")
    oph:SetFont(ns.FONT, 14, "")
    oph:SetPoint("TOPLEFT", opts, "TOPLEFT", 10, -8)
    oph:SetText(L["提醒内容"])
    oph:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))

    optCbs = {}

    local COL_STEP = 152
    local colRow = { 0, 0, 0, 0 }
    local function ColX(col)
        local x = 10
        for c = 1, col - 1 do
            x = x + COL_STEP + ((c == 2 or c == 3) and 33 or 0)
        end
        return x
    end
    local function CtrlOff(col)
        if col == 2 or col == 3 then return 168 end
        return 132
    end
    local function ColNext(col)
        local y = -34 - colRow[col] * 22
        colRow[col] = colRow[col] + 1
        return y
    end
    local function ColHead(col, text)
        local y = ColNext(col)
        local h = opts:CreateFontString(nil, "OVERLAY")
        h:SetFont(ns.FONT, 14, "")
        h:SetPoint("TOPLEFT", opts, "TOPLEFT", ColX(col), y - 4)
        h:SetText(text)
        h:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
    end

    local function OptRow(col, label, key, tip, vkey, rightAlign)
        local y = ColNext(col)
        local bx = ColX(col)
        local t = opts:CreateFontString(nil, "OVERLAY")
        t:SetFont(ns.FONT, 14, "")
        t:SetPoint("TOPLEFT", opts, "TOPLEFT", bx, y - 4)
        t:SetText(label)
        t:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
        if vkey then
            local vb = CreateFrame("Button", nil, opts)
            vb:SetSize(28, 22)
            vb:SetPoint("TOPRIGHT", opts, "TOPLEFT", bx + 81, y + 1)
            vb.tex = vb:CreateTexture(nil, "ARTWORK")
            vb.tex:SetSize(21, 21)
            vb.tex:SetPoint("CENTER", vb, "CENTER", 0, 0)
            vb.tex:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Prof\\prof_mute.tga")
            local cue = (vkey == "foodVoice") and FOOD_CUE or RESTED_CUE
            local function paint()
                local c = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG() or {}
                if c[vkey] == false then
                    vb.tex:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Prof\\prof_mute.tga")
                    vb.tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(0xC6 / 255, 0xCB / 255, 0xD4 / 255, 1))
                else
                    vb.tex:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Prof\\prof_voice_on.tga")
                    vb.tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3], 1))
                end
            end
            vb.PaintVoice = paint
            vb:SetScript("OnClick", function()
                ns.PlaySound(1)
                local c = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
                if c then c[vkey] = (c[vkey] == false) and true or false end
                paint()
                O.SayVoice(((c and c[vkey] ~= false) and cue) or OFF_CUE, true)
                if vb:IsMouseOver() then
                    Tip(vb, L["语音"], (c and c[vkey] == false) and L["语音提示：已静音（点击恢复）"] or L["语音提示：开启（点击静音）"])
                end
            end)
            vb:SetScript("OnEnter", function()
                local c = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG() or {}
                Tip(vb, L["语音"], (c[vkey] == false) and L["语音提示：已静音（点击恢复）"] or L["语音提示：开启（点击静音）"])
            end)
            vb:SetScript("OnLeave", function()
                HideTip()
            end)
            paint()
            optCbs[vkey] = vb
        end
        local cb = CreateFrame("CheckButton", nil, opts)
        cb:SetSize(36, 20)
        if rightAlign then
            cb:SetPoint("TOPRIGHT", opts, "TOPRIGHT", -12, y + 1)
        else
            cb:SetPoint("TOPRIGHT", opts, "TOPLEFT", bx + CtrlOff(col), y + 1)
        end
        if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(cb) end
        cb:SetScript("OnClick", function(self)
            ns.PlaySound(1)
            local c = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
            if not c then return end
            local nv = not (c[key] ~= false)
            c[key] = nv
            if self.SetChecked then self:SetChecked(nv) end
            if C_Timer and C_Timer.After then
                C_Timer.After(0, function()
                    local c2 = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
                    if c2 and self.SetChecked then self:SetChecked(c2[key] ~= false) end
                end)
            end
            O.Refresh()
            if ns.MainFrame and ns.MainFrame.SyncZoneHintCard then ns.MainFrame.SyncZoneHintCard() end
        end)
        cb:SetScript("OnEnter", function()
            Tip(cb, label, tip)
        end)
        cb:SetScript("OnLeave", HideTip)
        optCbs[key] = cb
        return cb
    end

    ColHead(1, L["探索"])
    OptRow(1, L["书籍提醒"], "book", L["本图还有未收集的书时提示"])
    OptRow(1, L["书籍上交提醒"], "turnin", L["在幽暗城且背包有可上交的书时提示"])
    OptRow(1, L["睡袋提醒"], "bag", L["本图有睡袋任务链的一步时提示"])
    OptRow(1, L["火炬提醒"], "torch", L["本图有守夜人火炬可拾取时提示"])
    OptRow(1, L["旗帜提醒"], "banner", L["进入血色修道院副本后，有未拾取的血色旗帜时提示"])
    ColHead(1, L["职业"])
    OptRow(1, L["技能提醒"], "spell", L["主城有训练师且技能可学时提示"])
    OptRow(1, L["武器技能提醒"], "weapon", L["本城有武器训练师且还有武器技能可学时提示"])
    OptRow(1, L["天赋提醒"], "talent", L["有未分配的天赋点时提示，点击可直接打开天赋界面"])
    ColHead(1, L["专业"])
    OptRow(1, L["冷却可做提醒"], "profcd", L["本账号任意角色的冷却配方可再做时，在待办里提示"])
    OptRow(1, L["传承技能冷却"], "legacycd", L["已点出「潜心研究」且冷却就绪时，在待办里提示"])

    ColHead(2, L["副本"])
    OptRow(2, L["必备物品提醒"], "keyitem", L["在副本里且背包没有该副本要用的物品时提示"])
    OptRow(2, L["副本地图快捷入口"], "mapCard", L["在副本内的地图待办里显示「打开副本地图」快捷卡片"])
    ColHead(2, L["副本任务"])
    OptRow(2, L["未接任务提醒"], "quest", L["本图有可接的副本任务时提示"])
    OptRow(2, L["已接任务提醒"], "questTaken", L["在副本里列出已接任务，并显示每条任务的完成进度"])
    OptRow(2, L["任务难度灰色不显示"], "questGrey", L["任务难度对当前等级呈灰色时，不列入地图待办"])

    OptRow(2, L["显示副本追踪卡"], "instCard", L["在地图待办里显示副本追踪卡（时长/击杀/经验/金币/进入限制）"])
    OptRow(2, L["Boss 详情"], "bossDrop", L["在副本追踪卡里显示 Boss 详情按钮与掉落"])
    OptRow(2, L["独立窗口"], "bossWin", L["副本追踪卡下方的按钮打开独立的副本追踪窗口（内容与卡片一致）"])
    OptRow(2, L["新副本提示"], "instToast", L["进入新副本时在待办圆球上方提示，可点关闭按钮撤回本次记录"])
    local cdY = ColNext(2)
    local cdX = ColX(2)
    local cdLabel = opts:CreateFontString(nil, "OVERLAY")
    cdLabel:SetFont(ns.FONT, 14, "")
    cdLabel:SetPoint("TOPLEFT", opts, "TOPLEFT", cdX, cdY - 4)
    cdLabel:SetText(L["弹窗倒计时"])
    cdLabel:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
    local cdBtn = CreateFrame("Button", nil, opts, "BackdropTemplate")
    cdBtn:SetSize(56, 20)
    cdBtn:SetPoint("TOPRIGHT", opts, "TOPLEFT", cdX + 168, cdY + 1)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        ns.hui.BuildRoundedBG(cdBtn, 6, ns.hui.layer.L2, "both", true, 1)
    end
    local cdText = cdBtn:CreateFontString(nil, "OVERLAY")
    cdText:SetFont(ns.FONT, 13, "")
    cdText:SetPoint("CENTER", cdBtn, "CENTER", 0, 0)
    cdText:SetTextColor(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3]))
    local function cdPaint()
        local c = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG() or {}
        local v = tonumber(c.instToastSec) or 60
        if v ~= 15 and v ~= 30 and v ~= 60 then v = 60 end
        cdText:SetText(v .. L["秒"])
    end
    cdPaint()
    cdBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        local c = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
        if not c then return end
        local v = tonumber(c.instToastSec) or 60
        if v == 15 then v = 30 elseif v == 30 then v = 60 else v = 15 end
        c.instToastSec = v
        cdPaint()
        O.Refresh()
    end)
    cdBtn:SetScript("OnEnter", function()
        Tip(cdBtn, L["弹窗倒计时"], L["点击在 15 / 30 / 60 秒之间切换"])
    end)
    cdBtn:SetScript("OnLeave", HideTip)
    OptRow(2, L["雷亚尔拾取提示"], "realToast", L["击杀雷亚尔首领后，在待办窗口上方提示别忘了拾取"])

    ColHead(3, L["增益"])
    OptRow(3, L["食物提醒"], "food", L["没吃食物、缺少经验加成时提示"], "foodVoice")
    OptRow(3, L["睡袋提醒"], "rested", L["背包有睡袋且未休息或 buff 快到期时提示"], "restedVoice")
    OptRow(3, L["露营提醒"], "camp", L["在营火旁且没有强化休息时提示"])
    OptRow(3, L["到期提醒"], "renew", L["强化休息快到期时提示回营地续一次"])
    OptRow(3, L["蹭帐篷卡片"], "tent", L["找到营地玩家且自己还没有强化休息时，在待办里弹出卡片"])
    OptRow(3, L["有帐篷时不提示"], "tentOwn", L["自己已有帐篷时，不再在待办里弹出蹭帐篷卡片"])

    local ttY = ColNext(3)
    local ttBX = ColX(3)
    local ttLabel = opts:CreateFontString(nil, "OVERLAY")
    ttLabel:SetFont(ns.FONT, 14, "")
    ttLabel:SetPoint("TOPLEFT", opts, "TOPLEFT", ttBX, ttY - 4)
    ttLabel:SetText(L["蹭帐篷密语"])
    ttLabel:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))

    local ttBtn = CreateFrame("Button", nil, opts, "BackdropTemplate")
    ttBtn:SetSize(56, 20)
    ttBtn:SetPoint("TOPRIGHT", opts, "TOPLEFT", ttBX + 168, ttY + 1)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        ns.hui.BuildRoundedBG(ttBtn, 6, ns.hui.layer.L2, "both", true, 1)
    end
    local ttText = ttBtn:CreateFontString(nil, "OVERLAY")
    ttText:SetFont(ns.FONT, 13, "")
    ttText:SetPoint("CENTER", ttBtn, "CENTER", 0, 0)
    ttText:SetTextColor(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3]))

    local function CampTexts()
        local CW = ns.CampWatch
        if CW and CW.Texts then
            local ok, v = pcall(CW.Texts)
            if ok and type(v) == "table" then return v end
        end
        return {}
    end

    local function SyncTentText()
        local c = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG() or {}
        local i = tonumber(c.tentText) or 1
        ttText:SetText(string.format(L["第 %d 句"], i))
    end

    ttBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        local texts = CampTexts()
        if #texts == 0 then return end
        local c0 = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG() or {}
        local cur = tonumber(c0.tentText) or 1
        local items = {}
        for i = 1, #texts do
            items[i] = {
                text = texts[i],
                checked = (i == cur),
                func = function()
                    local c2 = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
                    if c2 then c2.tentText = i end
                    SyncTentText()
                    O.Refresh()
                    if ns.MainFrame and ns.MainFrame.SyncZoneHintCard then ns.MainFrame.SyncZoneHintCard() end
                end,
            }
        end
        if ns.hui and ns.hui.ShowMenu then ns.hui.ShowMenu(items, { anchor = ttBtn, up = true }) end
    end)
    ttBtn:SetScript("OnEnter", function()
        local texts = CampTexts()
        local c0 = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG() or {}
        local i = tonumber(c0.tentText) or 1
        Tip(ttBtn, L["蹭帐篷密语"], (texts[i] or "") .. "\n" .. L["点击选择另外两句"])
    end)
    ttBtn:SetScript("OnLeave", HideTip)
    SyncTentText()

    ColHead(3, L["状态卡"])
    local scy = ColNext(3)
    local scLabel = opts:CreateFontString(nil, "OVERLAY")
    scLabel:SetFont(ns.FONT, 14, "")
    scLabel:SetPoint("TOPLEFT", opts, "TOPLEFT", ColX(3), scy - 4)
    scLabel:SetText(L["显示标记目标卡"])
    scLabel:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
    local scCb = CreateFrame("CheckButton", nil, opts)
    scCb:SetSize(36, 20)
    scCb:SetPoint("TOPRIGHT", opts, "TOPLEFT", ColX(3) + 168, scy + 1)
    if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(scCb) end
    scCb:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        local c = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
        if c then
            c.statusCard = not (c.statusCard ~= false)
            if self.SetChecked then self:SetChecked(c.statusCard ~= false) end
        end
        O.Refresh()
    end)
    scCb:SetScript("OnEnter", function()
        Tip(scCb, L["显示标记目标卡"], L["在地图待办里显示标记目标卡片，填目标名后右键待办圆球即可选中并 ping"])
    end)
    scCb:SetScript("OnLeave", HideTip)

    local rty = ColNext(3)
    local rtLabel = opts:CreateFontString(nil, "OVERLAY")
    rtLabel:SetFont(ns.FONT, 14, "")
    rtLabel:SetPoint("TOPLEFT", opts, "TOPLEFT", ColX(3), rty - 4)
    rtLabel:SetText(L["副本稀有目标"])
    rtLabel:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
    local rareCb = CreateFrame("CheckButton", nil, opts)
    rareCb:SetSize(36, 20)
    rareCb:SetPoint("TOPRIGHT", opts, "TOPLEFT", ColX(3) + 168, rty + 1)
    if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(rareCb) end
    rareCb:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        local c = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
        if c then
            c.rareTarget = not (c.rareTarget ~= false)
            if self.SetChecked then self:SetChecked(c.rareTarget ~= false) end
        end
        O.Refresh()
    end)
    rareCb:SetScript("OnEnter", function()
        Tip(rareCb, L["副本稀有目标"], L["开启后进入副本时自动把目标填成本副本稀有怪名字，右键待办圆球可切换下一个稀有"])
    end)
    rareCb:SetScript("OnLeave", HideTip)

    local mtHeadY = ColNext(3)
    local mtHeadX = ColX(3)
    local mtHead = opts:CreateFontString(nil, "OVERLAY")
    mtHead:SetFont(ns.FONT, 14, "")
    mtHead:SetPoint("TOPLEFT", opts, "TOPLEFT", mtHeadX, mtHeadY - 4)
    mtHead:SetText(L["坐骑"])
    mtHead:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
    mtHead:Hide()
    local mtRowY = ColNext(3)
    local mtLbl = opts:CreateFontString(nil, "OVERLAY")
    mtLbl:SetFont(ns.FONT, 14, "")
    mtLbl:SetPoint("TOPLEFT", opts, "TOPLEFT", mtHeadX, mtRowY - 4)
    mtLbl:SetText(L["胡萝卜提醒"])
    mtLbl:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
    mtLbl:Hide()
    local mtCb = CreateFrame("CheckButton", nil, opts)
    mtCb:SetSize(36, 20)
    mtCb:SetPoint("TOPRIGHT", opts, "TOPLEFT", mtHeadX + 168, mtRowY + 1)
    if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(mtCb) end
    mtCb:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        local CT = ns.ZoneHint and ns.ZoneHint.MountSwap
        if CT and CT.ToggleMaster then CT.ToggleMaster() end
        local c = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG() or {}
        if self.SetChecked then self:SetChecked(c.carrot ~= false) end
        O.Refresh()
    end)
    mtCb:SetScript("OnEnter", function()
        Tip(mtCb, L["胡萝卜提醒"], L["关闭后不显示胡萝卜状态卡，上马也不再自动换装；我们换上的会在下马时换回"])
    end)
    mtCb:SetScript("OnLeave", HideTip)
    mtCb:Hide()
    optCbs.carrot = mtCb

    local agHeadY = ColNext(3)
    local agLbl = opts:CreateFontString(nil, "OVERLAY")
    agLbl:SetFont(ns.FONT, 14, "")
    agLbl:SetPoint("TOPLEFT", opts, "TOPLEFT", mtHeadX, agHeadY - 4)
    agLbl:SetText(L["银色黎明徽章提醒"])
    agLbl:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
    agLbl:Hide()
    local agCb = CreateFrame("CheckButton", nil, opts)
    agCb:SetSize(36, 20)
    agCb:SetPoint("TOPRIGHT", opts, "TOPLEFT", mtHeadX + 168, agHeadY + 1)
    if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(agCb) end
    agCb:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        local AT = ns.ZoneHint and ns.ZoneHint.ArgentSwap
        if AT and AT.ToggleMaster then AT.ToggleMaster() end
        local c = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG() or {}
        if self.SetChecked then self:SetChecked(c.argent ~= false) end
        O.Refresh()
    end)
    agCb:SetScript("OnEnter", function()
        Tip(agCb, L["银色黎明徽章提醒"], L["关闭后不显示银色黎明徽章状态卡，进入副本与瘟疫之地也不再自动换装；我们换上的会在离开时换回"])
    end)
    agCb:SetScript("OnLeave", HideTip)
    agCb:Hide()
    optCbs.argent = agCb
    local function SyncMountOpts()
        local CT = ns.ZoneHint and ns.ZoneHint.MountSwap
        local owned = (CT and CT.Owned and CT.Owned()) and true or false
        if owned then
            mtHead:Show()
            mtLbl:Show()
            mtCb:Show()
            if mtCb.SetChecked then mtCb:SetChecked(ns.ZoneHint.CFG().carrot ~= false) end
        else
            mtHead:Hide()
            mtLbl:Hide()
            mtCb:Hide()
        end
        local AT = ns.ZoneHint and ns.ZoneHint.ArgentSwap
        local agOwned = (AT and AT.Owned and AT.Owned()) and true or false
        if agOwned then
            agLbl:Show()
            agCb:Show()
            if agCb.SetChecked then agCb:SetChecked(ns.ZoneHint.CFG().argent ~= false) end
        else
            agLbl:Hide()
            agCb:Hide()
        end
    end

    ColHead(4, L["窗口"])
    OptRow(4, L["仅有待办时显示"], "onlyTodo", L["没有待办时隐藏圆形按钮"], nil, true)
    OptRow(4, L["进新场景不弹窗"], "noZonePopup", L["进入新的场景时不再自动弹出待办窗口，可点击圆球查看"], nil, true)

    local SIZES = { 12, 16, 20, 24, 28, 32, 36, 40 }

    local szY = ColNext(4)
    local szBX = ColX(4)
    local szLabel = opts:CreateFontString(nil, "OVERLAY")
    szLabel:SetFont(ns.FONT, 14, "")
    szLabel:SetPoint("TOPLEFT", opts, "TOPLEFT", szBX, szY - 4)
    szLabel:SetText(L["待办图标大小"])
    szLabel:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))

    local szBtn = CreateFrame("Button", nil, opts, "BackdropTemplate")
    szBtn:SetSize(36, 20)
    szBtn:SetPoint("TOPRIGHT", opts, "TOPRIGHT", -12, szY + 1)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        ns.hui.BuildRoundedBG(szBtn, 6, ns.hui.layer.L2, "both", true, 1)
    end
    local szt = szBtn:CreateFontString(nil, "OVERLAY")
    szt:SetFont(ns.FONT, 14, "")
    szt:SetPoint("CENTER", szBtn, "CENTER", 0, 0)
    szt:SetTextColor(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3]))

    local function SyncSize()
        szt:SetText(tostring(tonumber(Cfg().icon) or 32))
    end

    szBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        local c = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
        if not c then return end
        local cur = tonumber(c.icon) or 32
        local idx = 1
        for i = 1, #SIZES do
            if SIZES[i] == cur then idx = i end
        end
        c.icon = SIZES[idx % #SIZES + 1]
        SyncSize()
        ApplyOrbSize()
        if current then
            O.Update(current)
        else
            O.Refresh()
        end
    end)
    szBtn:SetScript("OnEnter", function()
        Tip(szBtn, L["待办图标大小"], L["点击切换待办圆球与条目的图标尺寸"])
    end)
    szBtn:SetScript("OnLeave", HideTip)

    local BSZ_VALS = { 8, 10, 12, 14, 16, 18, 20 }
    local bszCb, bszLabel, bszBtn, bszText
    local function SyncBadgeSize()
        if bszLabel then bszLabel:SetAlpha(Cfg().badgeSizeOn == false and 0.40 or 1) end
        if not bszText then return end
        if Cfg().badgeSizeOn == false then
            bszText:SetText(L["关"])
            if bszBtn then bszBtn:SetAlpha(0.40) end
        else
            local v = tonumber(Cfg().badgeScale) or 10
            if v < 8 then v = 8 end
            if v > 20 then v = 20 end
            bszText:SetText(tostring(v * 10) .. "%")
            if bszBtn then bszBtn:SetAlpha(1) end
        end
    end
    local function RefreshBadgeSize()
        SyncBadgeSize()
        ApplyOrbSize()
        if current then O.Update(current) else O.Refresh() end
    end

    local bsy = ColNext(4)
    local bsBlkY = bsy - 4
    ColNext(4)
    local bszBX = ColX(4)
    bszCb = CreateFrame("CheckButton", nil, opts)
    bszCb:SetSize(36, 20)
    bszCb:SetPoint("TOPRIGHT", opts, "TOPRIGHT", -12, bsBlkY + 1)
    if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(bszCb) end
    bszCb:SetChecked(Cfg().badgeSizeOn ~= false)
    bszCb:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        local c = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
        if not c then return end
        c.badgeSizeOn = not (c.badgeSizeOn ~= false)
        if self.SetChecked then self:SetChecked(c.badgeSizeOn) end
        RefreshBadgeSize()
    end)
    bszCb:SetScript("OnEnter", function()
        Tip(bszCb, L["可调整徽章数字大小"], L["开启后可用下面的数值调整待办圆球右上角数字的大小"])
    end)
    bszCb:SetScript("OnLeave", HideTip)
    bszLabel = opts:CreateFontString(nil, "OVERLAY")
    bszLabel:SetFont(ns.FONT, 14, "")
    bszLabel:SetPoint("TOPLEFT", opts, "TOPLEFT", bszBX, bsBlkY)
    bszLabel:SetText(L["可调整徽章数字大小"])
    bszLabel:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))

    bszBtn = CreateFrame("Button", nil, opts, "BackdropTemplate")
    bszBtn:SetSize(48, 20)
    bszBtn:SetPoint("TOPRIGHT", opts, "TOPRIGHT", -12, bsBlkY - 22)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        ns.hui.BuildRoundedBG(bszBtn, 6, ns.hui.layer.L2, "both", true, 1)
    end
    bszText = bszBtn:CreateFontString(nil, "OVERLAY")
    bszText:SetFont(ns.FONT, 12, "")
    bszText:SetPoint("CENTER", bszBtn, "CENTER", 0, 0)
    bszText:SetTextColor(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3]))
    bszBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        local c = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
        if not c then return end
        if c.badgeSizeOn == false then return end
        local cur = tonumber(c.badgeScale) or 10
        local idx = 1
        for i = 1, #BSZ_VALS do
            if BSZ_VALS[i] == cur then idx = i end
        end
        c.badgeScale = BSZ_VALS[idx % #BSZ_VALS + 1]
        RefreshBadgeSize()
    end)
    bszBtn:SetScript("OnEnter", function()
        Tip(bszBtn, L["徽章数字大小"], Cfg().badgeSizeOn == false and L["先开启「可调整徽章数字大小」"] or L["点击切换待办圆球右上角数字的大小"])
    end)
    bszBtn:SetScript("OnLeave", HideTip)
    SyncBadgeSize()

    ColHead(4, L["背包清理"])
    local bcy = ColNext(4)
    local bcLabel = opts:CreateFontString(nil, "OVERLAY")
    bcLabel:SetFont(ns.FONT, 14, "")
    bcLabel:SetPoint("TOPLEFT", opts, "TOPLEFT", ColX(4), bcy - 4)
    bcLabel:SetText(L["背包清理卡"])
    bcLabel:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
    local bcCb = CreateFrame("CheckButton", nil, opts)
    bcCb:SetSize(36, 20)
    bcCb:SetPoint("TOPRIGHT", opts, "TOPRIGHT", -12, bcy + 1)
    if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(bcCb) end
    bcCb:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        local on = ns.BagCleanup and ns.BagCleanup.ToggleOn and ns.BagCleanup.ToggleOn()
        if self.SetChecked then self:SetChecked(on and true or false) end
        O.Refresh()
    end)
    bcCb:SetScript("OnEnter", function()
        Tip(bcCb, L["背包清理卡"], L["背包快满时在地图待办里显示可摧毁的灰色物品与卖店价值"])
    end)
    bcCb:SetScript("OnLeave", HideTip)
    optCbs.bagCleanup = bcCb

    local hey = ColNext(4)
    local heLabel = opts:CreateFontString(nil, "OVERLAY")
    heLabel:SetFont(ns.FONT, 14, "")
    heLabel:SetPoint("TOPLEFT", opts, "TOPLEFT", ColX(4), hey - 4)
    heLabel:SetText(L["没有可摧毁的物品时隐藏"])
    heLabel:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
    local heCb = CreateFrame("CheckButton", nil, opts)
    heCb:SetSize(36, 20)
    heCb:SetPoint("TOPRIGHT", opts, "TOPRIGHT", -12, hey + 1)
    if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(heCb) end
    heCb:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        local b = ns.BagCleanup and ns.BagCleanup.DB and ns.BagCleanup.DB()
        if b then
            b.hideEmpty = not b.hideEmpty
            if heCb.SetChecked then heCb:SetChecked(b.hideEmpty == true) end
        end
        O.Refresh()
    end)
    heCb:SetScript("OnEnter", function()
        Tip(heCb, L["没有可摧毁的物品时隐藏"], L["没有可摧毁的灰色物品时，不显示背包清理卡"])
    end)
    heCb:SetScript("OnLeave", HideTip)

    local ddy = ColNext(4)
    local ddLabel = opts:CreateFontString(nil, "OVERLAY")
    ddLabel:SetFont(ns.FONT, 14, "")
    ddLabel:SetPoint("TOPLEFT", opts, "TOPLEFT", ColX(4), ddy - 4)
    ddLabel:SetText(L["双击摧毁"])
    ddLabel:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
    local ddCb = CreateFrame("CheckButton", nil, opts)
    ddCb:SetSize(36, 20)
    ddCb:SetPoint("TOPRIGHT", opts, "TOPRIGHT", -12, ddy + 1)
    if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(ddCb) end
    ddCb:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        local b = ns.BagCleanup and ns.BagCleanup.DB and ns.BagCleanup.DB()
        if b then
            b.dblDestroy = not (b.dblDestroy == true)
            if self.SetChecked then self:SetChecked(b.dblDestroy == true) end
        end
    end)
    ddCb:SetScript("OnEnter", function()
        Tip(ddCb, L["双击摧毁"], L["开启后需双击「摧毁」按钮才会摧毁物品，防止误点（默认关闭）"])
    end)
    ddCb:SetScript("OnLeave", HideTip)

    local mvy = ColNext(4)
    local mvLabel = opts:CreateFontString(nil, "OVERLAY")
    mvLabel:SetFont(ns.FONT, 14, "")
    mvLabel:SetPoint("TOPLEFT", opts, "TOPLEFT", ColX(4), mvy - 4)
    mvLabel:SetText(L["不提示摧毁金额"])
    mvLabel:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
    local mvUnit = opts:CreateFontString(nil, "OVERLAY")
    mvUnit:SetFont(ns.FONT, 14, "")
    mvUnit:SetText(L["金"])
    mvUnit:SetTextColor(_G.DF_NS.VisualComp.RGB(FAINT[1], FAINT[2], FAINT[3]))
    mvUnit:SetJustifyH("RIGHT")
    local mvEdit = ns.CreateEditBox(opts, 58)
    mvEdit:SetSize(58, 20)
    mvEdit:SetMaxLetters(12)
    mvEdit:SetPoint("TOPRIGHT", opts, "TOPRIGHT", -12, mvy + 1)
    mvUnit:SetPoint("RIGHT", mvEdit, "LEFT", -3, 0)
    local function GoldText(c)
        c = math.floor(tonumber(c) or 0)
        if c < 0 then c = 0 end
        local g = math.floor(c / 10000)
        local rem = c % 10000
        if rem <= 0 then return tostring(g) end
        local frac = string.format("%04d", rem):gsub("0+$", "")
        return tostring(g) .. "." .. frac
    end
    local function SyncMinValue()
        local v = (ns.BagCleanup and ns.BagCleanup.MinValue and ns.BagCleanup.MinValue()) or 10000
        if mvEdit then mvEdit:SetText(GoldText(v)) end
    end
    local function CommitMinValue()
        local txt = (mvEdit:GetText() or ""):gsub("[^%d%.]", "")
        local g = tonumber(txt)
        if not g or g < 0 then SyncMinValue() return end
        local copper = math.floor(g * 10000 + 0.5)
        if ns.BagCleanup and ns.BagCleanup.SetMinValue then ns.BagCleanup.SetMinValue(copper) end
        SyncMinValue()
        O.Refresh()
    end
    mvEdit:SetScript("OnEnterPressed", function(self) CommitMinValue(); self:ClearFocus() end)
    mvEdit:SetScript("OnEscapePressed", function(self) SyncMinValue(); self:ClearFocus() end)
    mvEdit:SetScript("OnEnter", function()
        Tip(mvEdit, L["不提示摧毁金额"], L["价值不低于此金额（金）的灰色物品不提示摧毁、不进入摧毁名单；填 0 表示不限制，回车确认"])
    end)
    mvEdit:SetScript("OnLeave", HideTip)
    SyncMinValue()

    local thy = ColNext(4)
    local thLabel = opts:CreateFontString(nil, "OVERLAY")
    thLabel:SetFont(ns.FONT, 14, "")
    thLabel:SetPoint("TOPLEFT", opts, "TOPLEFT", ColX(4), thy - 4)
    thLabel:SetText(L["剩余格提醒"])
    thLabel:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
    local thBtn = CreateFrame("Button", nil, opts, "BackdropTemplate")
    thBtn:SetSize(36, 20)
    thBtn:SetPoint("TOPRIGHT", opts, "TOPRIGHT", -12, thy + 1)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        ns.hui.BuildRoundedBG(thBtn, 6, ns.hui.layer.L2, "both", true, 1)
    end
    local thText = thBtn:CreateFontString(nil, "OVERLAY")
    thText:SetFont(ns.FONT, 14, "")
    thText:SetPoint("CENTER", thBtn, "CENTER", 0, 0)
    thText:SetTextColor(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3]))
    local THRESH = { 5, 10, 15, 20, 30 }
    local function SyncTh()
        thText:SetText(tostring(ns.BagCleanup and ns.BagCleanup.MinFree() or 10))
    end
    thBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        local cur = ns.BagCleanup and ns.BagCleanup.MinFree() or 10
        local idx = 1
        for i = 1, #THRESH do
            if THRESH[i] == cur then idx = i end
        end
        local nv = THRESH[idx % #THRESH + 1]
        if ns.BagCleanup and ns.BagCleanup.SetMinFree then ns.BagCleanup.SetMinFree(nv) end
        SyncTh()
        O.Refresh()
    end)
    thBtn:SetScript("OnEnter", function()
        Tip(thBtn, L["剩余格提醒"], L["背包剩余格数低于此值时显示背包清理卡"])
    end)
    thBtn:SetScript("OnLeave", HideTip)
    SyncTh()

    local clry = ColNext(4)
    local clrLabel = opts:CreateFontString(nil, "OVERLAY")
    clrLabel:SetFont(ns.FONT, 14, "")
    clrLabel:SetPoint("TOPLEFT", opts, "TOPLEFT", ColX(4), clry - 4)
    clrLabel:SetText(L["保留名单"])
    clrLabel:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
    local clrBtn = CreateFrame("Button", nil, opts, "BackdropTemplate")
    clrBtn:SetSize(72, 20)
    clrBtn:SetPoint("TOPRIGHT", opts, "TOPRIGHT", -12, clry + 1)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        ns.hui.BuildRoundedBG(clrBtn, 6, ns.hui.layer.L2, "both", true, 1)
    end
    local clrText = clrBtn:CreateFontString(nil, "OVERLAY")
    clrText:SetFont(ns.FONT, 13, "")
    clrText:SetPoint("CENTER", clrBtn, "CENTER", 0, 0)
    clrText:SetTextColor(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3]))
    clrText:SetText(L["清空保留"])
    clrBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        if ns.BagCleanup and ns.BagCleanup.ClearKeep then ns.BagCleanup.ClearKeep() end
        O.Refresh()
    end)
    clrBtn:SetScript("OnEnter", function()
        Tip(clrBtn, L["清空保留名单"], L["之前右键保留的物品会重新出现在可摧毁清单里"])
    end)
    clrBtn:SetScript("OnLeave", HideTip)

    gear:SetScript("OnClick", function()
        ns.PlaySound(1)
        if InCombatLockdown and InCombatLockdown() then return end
        local SW = ns.SettingsWindow
        if SW and type(SW.Open) == "function" then
            Close()
            pcall(SW.Open)
            if type(SW.Select) == "function" then pcall(SW.Select, "reminders") end
            return
        end
        if opts:IsShown() then
            if mvEdit and mvEdit.ClearFocus then mvEdit:ClearFocus() end
            opts:Hide()
            if current then O.Update(current) end
        else
            local c = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG() or {}
            for k, cb in pairs(optCbs) do
                if cb.SetChecked then cb:SetChecked(c[k] and true or false)
                elseif cb.PaintVoice then cb:PaintVoice() end
            end
            if ns.BagCleanup then
                if bcCb and bcCb.SetChecked then bcCb:SetChecked(ns.BagCleanup.On()) end
                if heCb and heCb.SetChecked then heCb:SetChecked(ns.BagCleanup.DB and ns.BagCleanup.DB().hideEmpty == true) end
                if ddCb and ddCb.SetChecked then ddCb:SetChecked((ns.BagCleanup.DblDestroy and ns.BagCleanup.DblDestroy()) and true or false) end
                SyncTh()
                SyncMinValue()
            end
            if scCb and scCb.SetChecked then
                local sc = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG() or {}
                scCb:SetChecked(sc.statusCard ~= false)
            end
            if rareCb and rareCb.SetChecked then rareCb:SetChecked((ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG() or {}).rareTarget ~= false) end
            SyncSize()
            SyncTentText()
            SyncMountOpts()
            PlaceOpts()
            opts:Show()
        end
    end)
    gear:SetScript("OnEnter", function()
        gt:SetVertexColor(1, 1, 1)
        Tip(gear, L["提醒设置"], L["选择要提醒的内容"])
    end)
    gear:SetScript("OnLeave", function()
        if ns.ForeverSkin and ns.ForeverSkin.IsActive() then
            gt:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.80, 0.69, 0.51))
        else
            gt:SetVertexColor(_G.DF_NS.VisualComp.RGB(GLYPH, GLYPH, GLYPH))
        end
        HideTip()
    end)

    btnOpen:SetScript("OnClick", function()
        ns.PlaySound(1)
        Close()
        if ns.Open then ns.Open() end
    end)

    btnSkip:SetScript("OnClick", function()
        ns.PlaySound(1)
        if ns.ZoneHint and ns.ZoneHint.IsSim and ns.ZoneHint.IsSim() then Close() return end
        local key = current and current.key
        if key and ns.ZoneHint then ns.ZoneHint.SkipSession(key) end
        if badge then badge:Hide() end
        lastN = 0
        Close()
    end)

    btnBlock:SetScript("OnClick", function()
        ns.PlaySound(1)
        if ns.ZoneHint and ns.ZoneHint.IsSim and ns.ZoneHint.IsSim() then Close() return end
        local key = current and current.key
        if key and ns.ZoneHint then
            local name = current and current.ctx and current.ctx.zone or key
            ns.ZoneHint.Block(key, name, "all")
        end
        if badge then badge:Hide() end
        lastN = 0
        Close()
        if ns.MainFrame and ns.MainFrame.SyncZoneHintCard then ns.MainFrame.SyncZoneHintCard() end
    end)

    ApplyOrbSize()
    orb:RegisterForClicks("AnyUp", "AnyDown")
    orb:SetAttribute("useOnKeyDown", (GetCVarBool and GetCVarBool("ActionButtonUseKeyDown")) or false)
    orb:SetScript("PreClick", function(self, mouse)
        if mouse == "RightButton" then
            if type(IsShiftKeyDown) == "function" and IsShiftKeyDown() then
                self:SetAttribute("type", nil)
                return
            end
            local name = self.pingTarget or ""
            if name == "" then
                self:SetAttribute("type", nil)
                return
            end
            self:SetAttribute("macrotext", self.pingMacro or PingMacroFor(name))
            self:SetAttribute("type", "macro")
        elseif self:GetAttribute("type") then
            self:SetAttribute("type", nil)
        end
    end)
    orb:HookScript("OnClick", function(self, btn, down)
        if down then return end
        ns.PlaySound(1)
        if btn == "RightButton" then
            if type(IsShiftKeyDown) == "function" and IsShiftKeyDown() then
                local c = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
                if c then c.on = false end
                Close()
                if orb then
                    if type(InCombatLockdown) == "function" and InCombatLockdown() then
                        orb.hidePending = true
                    else
                        orb:Hide()
                    end
                end
                if ns.MainFrame and ns.MainFrame.SyncZoneHintCard then ns.MainFrame.SyncZoneHintCard() end
                return
            end
            local name = (orb and orb.pingTarget) or ""
            if name == "" then
                print((_G.DF_NS.VisualComp.Code("46bf72") .. "[无限副本手册]|r ") .. L["请先在状态卡填写目标名"])
            elseif #O.rareList > 0 then
                O.RotateRare()
            end
            return
        end
        Toggle()
    end)
    if not orb.dfRegen then
        local regen = CreateFrame("Frame")
        regen:RegisterEvent("PLAYER_REGEN_ENABLED")
        regen:SetScript("OnEvent", function()
            if orb and orb.pingDirty then O.SyncPing() end
            if orb and orb.hidePending then
                orb.hidePending = nil
                orb:Hide()
            end
        end)
        orb.dfRegen = regen
    end
    O.SyncPing()

    orb:SetScript("OnEnter", function()
        hovered = true
        hideToken = hideToken + 1
        orb.revealed = true
        orb.ghostPending = false
        orb.ghostTok = (orb.ghostTok or 0) + 1
        if orb:GetAlpha() ~= 1 then orb:SetAlpha(1) end
        PaintRing((current and current.__cntN) or 0)
        if icon then icon:SetVertexColor(1, 1, 1, 1) end
        local zone = (current and current.ctx and current.ctx.zone) or ""
        local n = (current and current.__cntN) or 0
        local desc
        if n > 0 then
            desc = string.format(L["本图待办 %d"], n)
        else
            desc = L["本图暂无待办"]
        end
        Tip(orb, zone ~= "" and zone or L["当前地图"], desc, { L["左键展开　　拖拽移动"], L["右键标记目标并Ping"], L["Shift+右键永久关闭"] })
    end)

    orb:SetScript("OnLeave", function()
        hovered = false
        PaintRing((current and current.__cntN) or 0)
        local gc = Cfg()
        if gc.on ~= false and gc.onlyTodo and (current and (current.total or 0) == 0) and not (opts and opts:IsShown()) and not (panel and panel:IsShown()) then
            O.ArmGhost()
        end
        if icon then icon:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.92, 0.93, 0.95, 1)) end
        if not O.CbTipHold() then HideTip() end
        if panel and panel:IsShown() then StartHideTimer() end
    end)
    orb:SetScript("OnDragStart", function()
        if type(InCombatLockdown) == "function" and InCombatLockdown() then return end
        orb:StartMoving()
    end)

    orb:SetScript("OnDragStop", function()
        orb:StopMovingOrSizing()
        SavePos()
        if O.InCombat() then return end
        if panel and panel:IsShown() then
            panel:ClearAllPoints()
            panel:SetPoint("LEFT", orb, "RIGHT", 8, 0)
        end
    end)

    panel:SetScript("OnEnter", function()
        hovered = true
        hideToken = hideToken + 1
    end)

    panel:SetScript("OnLeave", function()
        hovered = false
        StartHideTimer()
    end)

    local watcher = CreateFrame("Frame")
    watcher:RegisterEvent("GLOBAL_MOUSE_DOWN")
    watcher:SetScript("OnEvent", function()
        local now = (GetTime and GetTime()) or 0
        if not panel or not panel:IsShown() then return end
        if now - openedAt < 0.2 then return end
        if _G.DFFoodMenuUp then return end
        if type(StaticPopup_FindVisible) == "function" and StaticPopup_FindVisible("DF_LEGACY_CD_REMOVE") then return end
        if panel:IsMouseOver() then return end
        if IsEditingText() then return end
        if type(cards) == "table" then
            for i = 1, #cards do
                local c = cards[i]
                if c and c.edit and c.edit.IsMouseOver and c.edit:IsMouseOver() then return end
            end
        end
        if opts and opts:IsShown() and opts:IsMouseOver() then return end
        if orb:IsMouseOver() then return end
        Close()
    end)

    if UISpecialFrames and not (type(InCombatLockdown) == "function" and InCombatLockdown()) then
        for i = #UISpecialFrames, 1, -1 do
            local n = UISpecialFrames[i]
            if n == "DFZoneOrbPanel" or n == "DFZoneOrbEscProxy" then table.remove(UISpecialFrames, i) end
        end
    end
    ns.RegisterSpecialFrame("DFZoneOrbEscProxy")
    panel:HookScript("OnHide", function()
        if FoodMenuClose then FoodMenuClose() end
        O.ArmGhost()
    end)

    if panel.title then panel.title:SetText("") end
    cards, heads, subRows = {}, {}, {}
    if ns.InstanceTrack then
        ns.InstanceTrack.OnNew = function(p) if O.ShowNewInstance then O.ShowNewInstance(p) end end
        ns.InstanceTrack.Init()
    end
    if not O.__instTickFrame then
        local tk = CreateFrame("Frame")
        O.__instTickFrame = tk
        if panel and panel.HookScript then
            panel:HookScript("OnShow", function() if O.__armInstTick then O.__armInstTick() end end)
            panel:HookScript("OnHide", function()
                if O.__instParkIfIdle then O.__instParkIfIdle() end
            end)
        end
        if logWin and logWin.HookScript then
            logWin:HookScript("OnShow", function() if O.__armInstTick then O.__armInstTick() end end)
            logWin:HookScript("OnHide", function()
                if O.__instParkIfIdle then O.__instParkIfIdle() end
            end)
        end
    end
    panel:EnableMouse(false)
end

function O.SaySwap()
    if not orb then return end
    local swapBox = O.__swapBox
    if not swapBox then
        swapBox = CreateFrame("Frame", nil, UIParent)
        swapBox:SetHeight(40)
        swapBox:SetClampedToScreen(true)
        if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
            local fill = ns.hui.SkinPopup(swapBox, 8, "both", ns.hui.layer.L1)
            if fill then swapBox.__dfWindowFill = fill end
        end
        if ns.ForeverSkin and ns.ForeverSkin.Register then ns.ForeverSkin.Register(swapBox, "hudWindow") end
        local fs = swapBox:CreateFontString(nil, "OVERLAY")
        fs:SetFont(ns.FONT, 14, "")
        fs:SetPoint("CENTER", swapBox, "CENTER", 0, 0)
        fs:SetTextColor(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3]))
        fs:SetText(L["换装成功"])
        swapBox.fs = fs
        swapBox:Hide()
        O.__swapBox = swapBox
        swapBox:SetScript("OnUpdate", function(self, el)
            self.swT = (self.swT or 0) + (tonumber(el) or 0)
            if self.swT >= 1.5 then
                self:Hide()
            elseif self.swT > 0.7 then
                self:SetAlpha(1 - (self.swT - 0.7) / 0.8)
            end
        end)
    end
    local w = (swapBox.fs:GetStringWidth() or 60) + 60
    if w < 120 then w = 120 end
    swapBox:SetWidth(w)
    swapBox:ClearAllPoints()
    swapBox:SetPoint("BOTTOM", orb, "TOP", 0, 10)
    swapBox:SetAlpha(1)
    swapBox.swT = 0
    swapBox:Show()
end

function O.ShowToastMsg(text)
    if not orb then return end
    if not O.__toastBox then
        local b = CreateFrame("Frame", nil, UIParent)
        b:SetHeight(28)
        b:SetClampedToScreen(true)
        if ns.hui and ns.hui.SkinPopup and ns.hui.layer then ns.hui.SkinPopup(b, 8, "both", ns.hui.layer.L1) end
        local fs = b:CreateFontString(nil, "OVERLAY")
        fs:SetFont(ns.FONT, 13, "")
        fs:SetPoint("CENTER", b, "CENTER", 0, 0)
        fs:SetTextColor(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3]))
        b.fs = fs
        b:SetScript("OnUpdate", function(self, el)
            self.swT = (self.swT or 0) + (tonumber(el) or 0)
            if self.swT >= 1.5 then
                self:Hide()
            elseif self.swT > 0.7 then
                self:SetAlpha(1 - (self.swT - 0.7) / 0.8)
            end
        end)
        b:Hide()
        O.__toastBox = b
    end
    local b = O.__toastBox
    b.fs:SetText(text or "")
    local w = (b.fs:GetStringWidth() or 60) + 30
    if w < 90 then w = 90 end
    b:SetWidth(w)
    b:SetAlpha(1)
    b.swT = 0
    b:Show()
    if O.LayoutPopups then O.LayoutPopups() end
    if O.__armPopupDriver then O.__armPopupDriver() end
end

function O.ShowNewInstance(p)
    if not orb then return end
    local zc = (ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()) or {}
    if zc.instToast == false then return end
    if O.EnsurePopupHooks then O.EnsurePopupHooks() end
    local newInstBox = O.__newInstBox
    if not newInstBox then
        local b = CreateFrame("Frame", "DFNewInstBox", UIParent)
        b:SetSize(PANEL_W + 60, 56)
        b:SetClampedToScreen(true)
        if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
            local fill = ns.hui.SkinPopup(b, 8, "both", ns.hui.layer.L1)
            if fill then b.__dfWindowFill = fill end
        end
        if ns.ForeverSkin and ns.ForeverSkin.Register then ns.ForeverSkin.Register(b, "hudWindow") end
        b.icon = b:CreateTexture(nil, "ARTWORK")
        b.icon:SetSize(36, 36)
        b.icon:SetPoint("TOPLEFT", b, "TOPLEFT", 10, -10)
        b.icon:SetTexture("Interface\\Icons\\INV_Misc_Map_01")
        b.t1 = b:CreateFontString(nil, "OVERLAY")
        b.t1:SetFont(ns.FONT, 12, "")
        b.t1:SetPoint("TOPLEFT", b, "TOPLEFT", 58, -10)
        b.t1:SetJustifyH("LEFT")
        b.t1:SetWidth(PANEL_W + 60 - 56)
        b.t1:SetWordWrap(false)
        b.t1:SetTextColor(_G.DF_NS.VisualComp.RGB(TEXT[1], TEXT[2], TEXT[3]))
        b.t2 = b:CreateFontString(nil, "OVERLAY")
        b.t2:SetFont(ns.FONT, 12, "")
        b.t2:SetPoint("TOPLEFT", b, "TOPLEFT", 12, -36)
        b.t2:SetJustifyH("LEFT")
        b.t2:SetWidth(96)
        b.t2:SetWordWrap(false)
        b.t2:SetTextColor(_G.DF_NS.VisualComp.RGB(DIM[1], DIM[2], DIM[3]))
        b.t2:SetText(L["是新副本吗？"])
        local yes = ns.CreateButton(b)
        yes:SetSize(62, 18)
        yes:SetPoint("LEFT", b.t2, "RIGHT", 8, 0)
        yes:SetText(L["是"])
        yes:SetScript("OnClick", function()
            ns.PlaySound(1)
            b:Hide()
            if O.Refresh then O.Refresh() end
        end)
        yes:SetScript("OnEnter", function()
            Tip(yes, L["是"], L["这是一个新副本，保留本次记录"])
        end)
        yes:SetScript("OnLeave", HideTip)
        b.yes = yes
        local no = ns.CreateButton(b)
        no:SetSize(46, 18)
        no:SetPoint("LEFT", yes, "RIGHT", 6, 0)
        no:SetText(L["不是"])
        no:SetScript("OnClick", function()
            ns.PlaySound(1)
            if ns.InstanceTrack then ns.InstanceTrack.Withdraw() end
            b:Hide()
            O.ShowToastMsg(L["已撤回本次记录"])
            if O.Refresh then O.Refresh() end
        end)
        no:SetScript("OnEnter", function()
            Tip(no, L["不是新副本"], L["点此从记录中删除本次"])
        end)
        no:SetScript("OnLeave", HideTip)
        b.no = no
        local off = ns.CreateButton(b)
        off:SetSize(76, 18)
        off:SetPoint("LEFT", no, "RIGHT", 6, 0)
        off:SetText(L["永久关闭"])
        off:SetScript("OnClick", function()
            ns.PlaySound(1)
            local zc = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
            if zc then zc.instToast = false end
            b:Hide()
            O.ShowToastMsg(L["已永久关闭新副本提示"])
            if O.Refresh then O.Refresh() end
            if logWin and logWin:IsShown() and O.RefreshInstLog then O.RefreshInstLog() end
        end)
        off:SetScript("OnEnter", function()
            Tip(off, L["永久关闭"], L["以后不再弹出“是新副本吗？”提示（可在副本记录-设置里重新开启）"])
        end)
        off:SetScript("OnLeave", HideTip)
        b.off = off
        no:ClearAllPoints()
        yes:ClearAllPoints()
        off:ClearAllPoints()
        off:SetPoint("TOPLEFT", b, "TOPLEFT", 58, -28)
        no:SetPoint("TOPRIGHT", b, "TOPRIGHT", -10, -28)
        yes:SetPoint("TOPRIGHT", no, "TOPLEFT", -6, 0)
        if b.t2 then b.t2:Hide() end
        b:SetScript("OnUpdate", function(self, el)
            self.swT = (self.swT or 0) + (tonumber(el) or 0)
            local total = self.swTotal or 60
            local left = total - self.swT
            if left < 0 then left = 0 end
            if self.yes then self.yes:SetText(L["是"] .. " " .. math.ceil(left) .. "s") end
            if self.swT >= total then
                self:Hide()
            elseif self.swT > total - 1 then
                self:SetAlpha(1 - (self.swT - (total - 1)))
            end
        end)
        b:Hide()
        newInstBox = b
        O.__newInstBox = b
    end
    local dl = p.diffLabel or ""
    local dlTxt = ""
    if dl ~= "" then dlTxt = "（" .. dl .. "）" end
    newInstBox.t1:SetText((p.name or "") .. dlTxt .. L["是新副本吗？"] .. " (" .. string.format(L["本小时第 %d 次"], tonumber(p.hourIndex) or 1) .. ")")
    local sec = tonumber(zc.instToastSec) or 60
    if sec ~= 15 and sec ~= 30 and sec ~= 60 then sec = 60 end
    local titleW = 58 + (newInstBox.t1:GetStringWidth() or 180) + 10
    local rowW = 58 + 76 + 16 + 62 + 6 + 46 + 10
    local boxW = math.max(titleW, rowW)
    newInstBox:SetWidth(boxW)
    newInstBox.t1:SetWidth(boxW - 58 - 10)
    if O.SetRowArt then O.SetRowArt(newInstBox.icon, p.name, p.slug) end
    if newInstBox.yes then newInstBox.yes:SetText(L["是"] .. " " .. sec .. "s") end
    if newInstBox.no then newInstBox.no:SetText(L["不是"]) end
    newInstBox:SetAlpha(1)
    newInstBox.swTotal = sec
    newInstBox.swT = 0
    newInstBox:Show()
    if O.LayoutPopups then O.LayoutPopups() end
    if O.__armPopupDriver then O.__armPopupDriver() end
end

function O.SayReal(kind, bossName, qty)
    if not orb then return end
    local realBox = O.__realBox
    local zc = (ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()) or {}
    if zc.realToast == false then
        if realBox and realBox:IsShown() then realBox:Hide() end
        return
    end
    if O.EnsurePopupHooks then O.EnsurePopupHooks() end
    if not realBox then
        local b = CreateFrame("Frame", nil, UIParent)
        b:SetSize(PANEL_W + 60, 56)
        b:SetClampedToScreen(true)
        if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
            local fill = ns.hui.SkinPopup(b, 8, "both", ns.hui.layer.L1)
            if fill then b.__dfWindowFill = fill end
        end
        if ns.ForeverSkin and ns.ForeverSkin.Register then ns.ForeverSkin.Register(b, "hudWindow") end
        b.icon = b:CreateTexture(nil, "ARTWORK")
        b.icon:SetSize(36, 36)
        b.icon:SetPoint("TOPLEFT", b, "TOPLEFT", 10, -10)
        b.t1 = b:CreateFontString(nil, "OVERLAY")
        b.t1:SetFont(ns.FONT, 12, "")
        b.t1:SetPoint("TOPLEFT", b, "TOPLEFT", 58, -10)
        b.t1:SetJustifyH("LEFT")
        b.t1:SetWidth(PANEL_W)
        b.t1:SetWordWrap(false)
        b.t2 = b:CreateFontString(nil, "OVERLAY")
        b.t2:SetFont(ns.FONT, 12, "")
        b.t2:SetPoint("TOPLEFT", b, "TOPLEFT", 58, -30)
        b.t2:SetJustifyH("LEFT")
        b.t2:SetWidth(PANEL_W)
        b.t2:SetWordWrap(false)
        b.t2:SetTextColor(_G.DF_NS.VisualComp.RGB(DIM[1], DIM[2], DIM[3]))
        local once = ns.CreateButton(b)
        once:SetSize(76, 18)
        once:SetPoint("TOPLEFT", b, "TOPLEFT", 140, -28)
        once:SetText(L["本次关闭"])
        once:SetScript("OnClick", function()
            ns.PlaySound(1)
            b.fadeAt = nil
            b.swT = 0
            b:Hide()
        end)
        once:SetScript("OnEnter", function()
            Tip(once, L["本次关闭"], L["只关闭这一次提示，不改变设置，下次击杀仍会提醒"])
        end)
        once:SetScript("OnLeave", HideTip)
        b.onceBtn = once
        local close = ns.CreateButton(b)
        close:SetSize(76, 18)
        close:SetPoint("TOPLEFT", b, "TOPLEFT", 58, -28)
        close:SetText(L["不再提示"])
        close:SetScript("OnClick", function()
            ns.PlaySound(1)
            local c = ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()
            if c then c.realToast = false end
            b:Hide()
            if O.ShowToastMsg then O.ShowToastMsg(L["已关闭雷亚尔拾取提示，可在设置重新开启"]) end
        end)
        close:SetScript("OnEnter", function()
            Tip(close, L["不再提示"], L["永久关闭雷亚尔拾取提示，可在设置重新开启"])
        end)
        close:SetScript("OnLeave", HideTip)
        b.closeBtn = close
        b:SetScript("OnUpdate", function(self, el)
            if not self.fadeAt then return end
            self.swT = (self.swT or 0) + (tonumber(el) or 0)
            if self.swT >= self.fadeAt + 0.6 then
                self:Hide()
                self.fadeAt = nil
                self.swT = 0
            elseif self.swT >= self.fadeAt then
                self:SetAlpha(1 - (self.swT - self.fadeAt) / 0.6)
            end
        end)
        b:Hide()
        realBox = b
        O.__realBox = b
    end
    local f = realBox
    local title, sub, r, g, bc, showBtn, fadeAt
    local cname = (ns.RealTrack and ns.RealTrack.CurName and ns.RealTrack.CurName()) or L["雷亚尔"]
    local icon = (ns.RealTrack and ns.RealTrack.CurIcon and ns.RealTrack.CurIcon()) or "Interface\\Icons\\INV_Misc_Coin_02"
    if kind == "ok" then
        title = L["已拾取"] .. " " .. cname
        if qty and tonumber(qty) and tonumber(qty) > 0 then title = title .. " +" .. tostring(tonumber(qty)) end
        local qc = (ns.RealTrack and ns.RealTrack.CurQuantity and ns.RealTrack.CurQuantity()) or 0
        local qm = (ns.RealTrack and ns.RealTrack.CurMax and ns.RealTrack.CurMax()) or 0
        sub = tostring(qc or 0) .. "/" .. tostring(qm or 0)
        r, g, bc = 0.25, 0.85, 0.35
        showBtn = false
        fadeAt = 1.6
    else
        if type(bossName) == "string" and bossName ~= "" then
            title = L["拾取"] .. "“" .. bossName .. "”" .. cname
        else
            title = L["拾取"] .. cname
        end
        sub = ""
        r, g, bc = 1, 0.82, 0
        showBtn = true
        fadeAt = nil
    end
    if type(icon) == "number" and icon > 0 then
        f.icon:SetTexture(icon)
    else
        f.icon:SetTexture(tostring(icon))
    end
    f.t1:SetText(title)
    f.t1:SetTextColor(_G.DF_NS.VisualComp.RGB(r, g, bc))
    f.t1:SetWidth(400)
    local tw = f.t1:GetStringWidth() or 120
    local boxW
    if showBtn then
        f.t2:Hide()
        f.closeBtn:Show()
        f.onceBtn:Show()
        boxW = math.max(58 + tw + 10, 58 + 76 + 6 + 76 + 10)
    else
        f.t2:SetText(sub)
        f.t2:Show()
        f.t2:SetWidth(400)
        f.closeBtn:Hide()
        f.onceBtn:Hide()
        local sw = f.t2:GetStringWidth() or 40
        boxW = math.max(58 + tw + 10, 58 + sw + 10)
    end
    if boxW < 180 then boxW = 180 end
    f:SetWidth(boxW)
    f.t1:SetWidth(boxW - 58 - 10)
    f.t2:SetWidth(boxW - 58 - 10)
    f.fadeAt = fadeAt
    f.swT = 0
    f:SetAlpha(1)
    f:SetHeight(56)
    f:Show()
    if O.LayoutPopups then O.LayoutPopups() end
    if O.__armPopupDriver then O.__armPopupDriver() end
end

O.LayoutPopups = function()
    local target = (panel and panel:IsShown()) and panel or orb
    if not target then return end
    local y = 10
    local boxes = {}
    if O.__newInstBox and O.__newInstBox:IsShown() then boxes[#boxes + 1] = O.__newInstBox end
    if O.__realBox and O.__realBox:IsShown() then boxes[#boxes + 1] = O.__realBox end
    if O.__toastBox and O.__toastBox:IsShown() then boxes[#boxes + 1] = O.__toastBox end
    for i = 1, #boxes do
        local b = boxes[i]
        b:ClearAllPoints()
        b:SetPoint("BOTTOM", target, "TOP", 0, y)
        y = y + (b:GetHeight() or 0) + 8
    end
end

function O.EnsurePopupHooks()
    if O.__popupHooked then return end
    if panel and panel.HookScript then
        panel:HookScript("OnShow", O.LayoutPopups)
        panel:HookScript("OnHide", O.LayoutPopups)
        panel:HookScript("OnShow", function() if bossLoot and bossLoot:IsShown() then O.PlaceBossLoot(true) end end)
        panel:HookScript("OnHide", function() if bossLoot and bossLoot:IsShown() then O.PlaceBossLoot(true) end end)
    end
    if not O.__popupDriver then
        local drv = CreateFrame("Frame")
        local acc = 0
        O.__popupTick = function(_, el)
            acc = (tonumber(acc) or 0) + (tonumber(el) or 0)
            if acc >= 0.2 then
                acc = 0
                O.LayoutPopups()
                local any = (O.__newInstBox and O.__newInstBox:IsShown())
                    or (O.__realBox and O.__realBox:IsShown())
                    or (O.__toastBox and O.__toastBox:IsShown())
                if not any then
                    drv:SetScript("OnUpdate", nil)
                    O.__popupArmed = false
                end
            end
        end
        O.__popupDriver = drv
    end
    O.__popupHooked = true
end

function O.__armPopupDriver()
    if O.__popupDriver and O.__popupTick and not O.__popupArmed then
        O.__popupArmed = true
        O.__popupDriver:SetScript("OnUpdate", O.__popupTick)
    end
end

function O.RealHide()
    local realBox = O.__realBox
    if realBox and realBox:IsShown() then realBox:Hide() end
end

function O.Refresh()
    if not (ns.ZoneHint and ns.ZoneHint.Collect) then return nil end
    local ctx = ns.ZoneHint.Context()
    local res = ns.ZoneHint.Collect(ctx)
    res.key = ns.ZoneHint.Key(ctx)
    O.Update(res)
    if (res.total or 0) == 0 and not res.__bagActive and not res.__statusActive then
        lastN = 0
        if badge then badge:Hide() end
        if not (opts and opts:IsShown()) then Close() end
    end
    return res
end

function O.RefreshBag()
    if current then O.Update(current) end
end

function O.ForceOpen(res)
    O.Update(res)
    Open()
end

function O.SetHeader(res)
    if not panel then return end
    local ctx = res and res.ctx
    local zone = ctx and ctx.zone or ""
    if zone == "" then zone = L["当前地图"] end
    if #zone > 12 then zone = zone:sub(1, 12) .. "..." end
    panel.title:SetText(zone)
    local n = (res and res.total) or 0
    local cn = (res and res.__cntN) or 0
    if n > 0 then
        panel.count:SetText(string.format(L["本图待办 %d"], cn))
    elseif res and res.__bagActive then
        panel.count:SetText(L["背包待清理"])
    else
        panel.count:SetText(L["本图暂无待办"])
    end
end

do
    local baseLayout = Layout
    Layout = function(res)
        if InCombatLockdown and InCombatLockdown() then return end
        baseLayout(res)
        O.SetHeader(res)
    end
end

function O.CbTipHold()
    local cbPanel = O.__cbPanel
    return cbPanel ~= nil and cbPanel:IsShown()
end

function O.CbPreviewToggle()
    local cbPanel = O.__cbPanel
    if not orb then return end
    if cbPanel and cbPanel:IsShown() then
        cbPanel:Hide()
        return
    end
    if InCombat() and not cbPanel then return end
    if not cbPanel then
        local f = CreateFrame("Frame", nil, orb, "BackdropTemplate")
        f:SetWidth(248)
        f:SetBackdrop({
            bgFile = "Interface\\Tooltips\\TooltipBackground",
            edgeFile = "Interface\\Tooltips\\TooltipBorder",
            edgeSize = 12,
            insets = { left = 4, right = 4, top = 4, bottom = 4 },
        })
        f:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.06, 0.07, 0.09, 0.96))
        f:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(0.25, 0.27, 0.31, 1))
        f:SetPoint("LEFT", orb, "RIGHT", 8, 0)
        f:SetFrameLevel(orb:GetFrameLevel() + 10)
        f.title = f:CreateFontString(nil, "OVERLAY")
        f.title:SetFont(ns.FONT, 14, "")
        f.title:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -10)
        f.title:SetTextColor(1, 1, 1)
        f.title:SetJustifyH("LEFT")
        f.count = f:CreateFontString(nil, "OVERLAY")
        f.count:SetFont(ns.FONT, 12, "")
        f.count:SetPoint("TOPRIGHT", f, "TOPRIGHT", -12, -11)
        f.count:SetTextColor(_G.DF_NS.VisualComp.RGB(ACC[1], ACC[2], ACC[3]))
        f.count:SetJustifyH("RIGHT")
        f.body = f:CreateFontString(nil, "OVERLAY")
        f.body:SetFont(ns.FONT, 12, "")
        f.body:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -32)
        f.body:SetTextColor(_G.DF_NS.VisualComp.RGB(0.85, 0.88, 0.92))
        f.body:SetWidth(224)
        f.body:SetJustifyH("LEFT")
        f.body:SetJustifyV("TOP")
        cbPanel = f
        O.__cbPanel = f
    end
    if cbPanel:IsShown() then
        cbPanel:Hide()
        return
    end
    local ctx = current and current.ctx
    local zone = (ctx and ctx.zone) or ""
    if zone == "" then zone = L["当前地图"] end
    local n = (current and current.__cntN) or 0
    cbPanel.title:SetText(zone)
    cbPanel.count:SetText(string.format(L["本图待办 %d"], n))
    local body = CbTipBody()
    if body == "" then body = L["本图暂无待办"] end
    cbPanel.body:SetText(body)
    local lines = select(2, body:gsub("\n", "")) + 1
    if not InCombat() then cbPanel:SetHeight(46 + lines * 17) end
    cbPanel:Show()
end

local regenWatch = CreateFrame("Frame")
regenWatch.RegisterEvent(regenWatch, "PLAYER_REGEN_ENABLED")
regenWatch.RegisterEvent(regenWatch, "PLAYER_REGEN_DISABLED")
regenWatch:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_DISABLED" then
        local cbp = O.__cbPanel
        if cbp and cbp:IsShown() then cbp:Hide() end
        if FoodMenuClose then FoodMenuClose() end
        if panel and panel:IsShown() then CombatHide() end
        return
    end
    if orb and orb:GetNumPoints() == 0 then ApplyPos() end
    if orbSizeDirty then orbSizeDirty = false; ApplyOrbSize() end
    for f in pairs(O.__pendShow) do
        O.__pendShow[f] = nil
        if not f:IsShown() then f:Show() end
    end
    if closePending then
        FlushClose()
    elseif panel and panel:IsShown() and current then
        Layout(current)
    end
    if O.__pendingBossWin then
        O.__pendingBossWin = nil
        if O.SetBossWin then O.SetBossWin(true) end
    end
end)
