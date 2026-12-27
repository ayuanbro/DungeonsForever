local ns = _G.DF_NS or {}
local S = ns.GlobalSearch
local skin = ns.ForeverSkin
if not S or not S.frame or not S.edit then return end

local L = ns.L
local T = {}
ns.TopSearch = T
T.providers = {}
function T.RegisterProvider(p)
    if type(p) == "table" and p.key and type(p.search) == "function" then
        T.providers[#T.providers + 1] = p
    end
end

local MAX = 10
local ROW_H = 26
local TYPE_X = 6
local TYPE_W = 88
local ICON_X = TYPE_X + TYPE_W + 4
local NAME_X = ICON_X + 16 + 6
local PAD = 6
local RADIUS = 12
local DROP_BG = { 0x10 / 255, 0x13 / 255, 0x1A / 255, 0.98 }
local COL_SUB = { 0.48, 0.53, 0.60 }
local WARM_SUB = { 0.78, 0.70, 0.55 }
local COL_TEXT = { 0.90, 0.92, 0.95 }

local function AccentRGB()
    local h = ns.hui and ns.hui.ACCENT
    if h then return h[1], h[2], h[3] end
    return 0x46 / 255, 0xbf / 255, 0x72 / 255
end

local KINDS = {
    { key = "quest", sub = L["任务"], cap = 16 },
    { key = "item", sub = L["物品"], cap = 16 },
    { key = "npc", sub = L["NPC"], cap = 12 },
    { key = "object", sub = L["物体"], cap = 8 },
}
local KIND_LABEL = { quest = L["任务"], item = L["物品"], npc = L["NPC"], object = L["物体"], dungeon = L["副本"] }
local KIND_PRIO = { quest = 1, item = 2, npc = 3, object = 4, dungeon = 0 }
local TARGET_SEARCH = L["搜索页"]
local TARGET_DUNGEON = L["副本详情"]
local TARGET_W = 92
local DIST_W = 88
local DIST_GAP = 8

local drop = CreateFrame("Frame", "DungeonsForever_TopSearchDrop", S.frame, "BackdropTemplate")
drop:SetPoint("TOPLEFT", S.frame, "BOTTOMLEFT", 0, -6)
drop:SetPoint("TOPRIGHT", S.frame, "BOTTOMRIGHT", 0, -6)
drop:SetFrameStrata("FULLSCREEN_DIALOG")
drop:SetFrameLevel(900)
drop:SetHeight(PAD * 2 + MAX * ROW_H)
drop:EnableMouse(true)
drop:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
drop:SetBackdropColor(_G.DF_NS.VisualComp.RGB(DROP_BG[1], DROP_BG[2], DROP_BG[3], 1))
if ns.hui and ns.hui.BuildRoundedBG then
    local fill,border,covers = ns.hui.BuildRoundedBG(drop, RADIUS, DROP_BG, "both", true)
    if skin then
        skin.Menu(drop,fill)
        skin.Suppress(drop,border,covers)
    end
end
drop:Hide()

function T.SetDropDirection(dir)
    drop:ClearAllPoints()
    if S.compact then
        -- 标题栏中只缩短输入框，结果仍有半窗宽，完整保留类型、距离和目标列。
        drop:SetWidth(S.frame:GetParent():GetWidth()/2)
        drop:SetPoint("TOPRIGHT",S.frame,"BOTTOMRIGHT",0,-6)
    elseif dir == "up" then
        drop:SetPoint("BOTTOMLEFT", S.frame, "TOPLEFT", 0, 6)
        drop:SetPoint("BOTTOMRIGHT", S.frame, "TOPRIGHT", 0, 6)
    else
        drop:SetPoint("TOPLEFT", S.frame, "BOTTOMLEFT", 0, -6)
        drop:SetPoint("TOPRIGHT", S.frame, "BOTTOMRIGHT", 0, -6)
    end
    if T.SyncChrome and drop:IsVisible() then T.SyncChrome(true) end
end

local function HideResultTip(r)
    if not r.__dfTip then return end
    r.__dfTip = nil
    local tip = _G.GameTooltip
    if tip and tip:GetOwner() == r then tip:Hide() end
end

-- 没有距离提示的结果可以将这一列让给长名称，目标列始终对齐。
local function PlaceName(r, native, e)
    local free = native and e and (not e.dist or e.dist == "") or false
    if (not not r.__dfFree) == free then return end
    r.__dfFree = free
    local edge = TARGET_W + 12 + (free and 0 or DIST_W + DIST_GAP)
    r.name:SetPoint("RIGHT",r,"RIGHT",-edge,0)
end

local rows = {}
for i = 1, MAX do
    local r = CreateFrame("Button", nil, drop)
    r:SetHeight(ROW_H)
    r:SetPoint("TOPLEFT", drop, "TOPLEFT", PAD, -(PAD + (i - 1) * ROW_H))
    r:SetPoint("TOPRIGHT", drop, "TOPRIGHT", -PAD, -(PAD + (i - 1) * ROW_H))
    r.sel = r:CreateTexture(nil, "BACKGROUND")
    r.sel:SetAllPoints()
    r.sel:Hide()
    r.type = r:CreateFontString(nil, "OVERLAY")
    r.type:SetFont(ns.FONT, 14, "")
    r.type:SetPoint("LEFT", r, "LEFT", TYPE_X, 0)
    r.type:SetWidth(TYPE_W)
    r.type:SetJustifyH("LEFT")
    if r.type.SetWordWrap then r.type:SetWordWrap(false) end
    if r.type.SetMaxLines then r.type:SetMaxLines(1) end
    r.type:SetTextColor(_G.DF_NS.VisualComp.RGB(COL_SUB[1], COL_SUB[2], COL_SUB[3]))
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(16, 16)
    r.icon:SetPoint("LEFT", r, "LEFT", ICON_X, 0)
    r.icon:Hide()
    r.iconMark = r:CreateTexture(nil, "OVERLAY")
    r.iconMark:SetAllPoints(r.icon)
    r.iconMark:Hide()
    r.name = r:CreateFontString(nil, "OVERLAY")
    r.name:SetFont(ns.FONT, 14, "")
    r.name:SetPoint("LEFT", r, "LEFT", NAME_X, 0)
    r.name:SetPoint("RIGHT", r, "RIGHT", -(TARGET_W + DIST_W + DIST_GAP + 12), 0)
    r.name:SetJustifyH("LEFT")
    r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(COL_TEXT[1], COL_TEXT[2], COL_TEXT[3]))
    r.dist = r:CreateFontString(nil, "OVERLAY")
    r.dist:SetFont(ns.FONT, 11, "")
    r.dist:SetPoint("RIGHT", r, "RIGHT", -(TARGET_W + 12), 0)
    r.dist:SetWidth(DIST_W)
    r.dist:SetJustifyH("RIGHT")
    if r.dist.SetWordWrap then r.dist:SetWordWrap(false) end
    if r.dist.SetMaxLines then r.dist:SetMaxLines(1) end
    r.dist:SetTextColor(_G.DF_NS.VisualComp.RGB(COL_SUB[1], COL_SUB[2], COL_SUB[3]))
    r.target = r:CreateFontString(nil, "OVERLAY")
    r.target:SetFont(ns.FONT, 11, "")
    r.target:SetPoint("RIGHT", r, "RIGHT", -6, 0)
    r.target:SetWidth(TARGET_W)
    r.target:SetJustifyH("RIGHT")
    if r.target.SetWordWrap then r.target:SetWordWrap(false) end
    if r.target.SetMaxLines then r.target:SetMaxLines(1) end
    r.target:SetTextColor(_G.DF_NS.VisualComp.RGB(COL_SUB[1], COL_SUB[2], COL_SUB[3]))
    r:SetScript("OnEnter", function()
        T.sel = i
        T.Render()
        if skin and skin.IsActive() and r.name:IsTruncated() then
            local tip = _G.GameTooltip
            tip:SetOwner(r,"ANCHOR_RIGHT")
            tip:SetText(r.name:GetText(),1,0.82,0,1,true)
            tip:Show()
            r.__dfTip = true
        end
    end)
    r:SetScript("OnClick", function()
        if T.results and T.results[i] then T.Run(T.results[i]) end
    end)
    if skin then
        skin.SideRow(r)
        r:HookScript("OnLeave",HideResultTip)
        r:HookScript("OnHide",HideResultTip)
    end
    r:Hide()
    rows[i] = r
end

local function PaintResults()
    local native = skin and skin.IsActive()
    local sub = native and WARM_SUB or COL_SUB
    drop:SetBackdropColor(_G.DF_NS.VisualComp.RGB(DROP_BG[1], DROP_BG[2], DROP_BG[3], native and 0 or 1))
    for i = 1, #rows do
        local r = rows[i]
        r.type:SetTextColor(_G.DF_NS.VisualComp.RGB(sub[1], sub[2], sub[3]))
        r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(COL_TEXT[1], COL_TEXT[2], COL_TEXT[3]))
        r.dist:SetTextColor(_G.DF_NS.VisualComp.RGB(sub[1], sub[2], sub[3]))
        r.target:SetTextColor(_G.DF_NS.VisualComp.RGB(sub[1], sub[2], sub[3]))
        if skin then
            r.name:SetWordWrap(not native)
            PlaceName(r,native,T.results and T.results[i])
            if not native then HideResultTip(r) end
        end
    end
end
_G.DF_NS.VisualComp.OnRefresh(PaintResults)
if skin then
    skin.OnChange(PaintResults)
    if skin.IsActive() then PaintResults() end
end

local function itemIcon(id)
    local f = C_Item and C_Item.GetItemInfoInstant
    if type(f) ~= "function" then return nil end
    local ok, a, b, c, d, icon = pcall(f, id)
    if ok and type(icon) == "number" then return icon end
    return nil
end

local Host = ns.ProfHost
local DG = Host and Host.DG
local CHECK_DISC = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc"
local Q_MARK = {
    done = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark",
    ready = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkTurnIn",
    active = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk",
    rep = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk",
    todo = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkExcl",
}
local Q_INK = {
    done = { 0.043, 0.239, 0.102 },
    ready = { 0.020, 0.180, 0.172 },
    active = { 0.227, 0.165, 0 },
    rep = { 0.18, 0.14, 0.26 },
    todo = { 0.102, 0.102, 0.102 },
}
local function qColor(st)
    if DG then
        if st == "done" and DG.Q_OV_DONE then return DG.Q_OV_DONE end
        if st == "ready" and DG.Q_OV_READY then return DG.Q_OV_READY end
        if st == "active" and DG.Q_OV_ACT then return DG.Q_OV_ACT end
        if st == "rep" and DG.Q_OV_REP then return DG.Q_OV_REP end
        if DG.Q_OV_TODO then return DG.Q_OV_TODO end
    end
    return { 0.55, 0.55, 0.55, 1 }
end

function T.Render()
    local txt = S.edit:GetText() or ""
    if txt == "" or not T.results or #T.results == 0 then
        drop:Hide()
        return
    end
    local ar, ag, ab = AccentRGB()
    local n = #T.results
    for i = 1, MAX do
        local r = rows[i]
        local e = T.results[i]
        if r.__dfTip and (not e or r.name:GetText() ~= e.name) then HideResultTip(r) end
        if e then
            r:Show()
            r.type:SetText(e.sub or KIND_LABEL[e.kind] or "")
            r.name:SetText(e.name or "")
            if skin then PlaceName(r,skin.IsActive(),e) end
            r.dist:SetText(e.dist or "")
            r.target:SetText(e.target or "")
            if e.kind == "quest" then
                local st = "todo"
                if DG and type(DG.QuestBadgeState) == "function" then
                    local ok, v = pcall(DG.QuestBadgeState, e.id)
                    if ok and type(v) == "string" then st = v end
                end
                local c = qColor(st)
                r.icon:SetTexture(CHECK_DISC)
                r.icon:SetVertexColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3], 1))
                r.icon:Show()
                local ink = Q_INK[st] or Q_INK.todo
                r.iconMark:SetTexture(Q_MARK[st] or Q_MARK.todo)
                r.iconMark:SetVertexColor(_G.DF_NS.VisualComp.RGB(ink[1], ink[2], ink[3], 1))
                r.iconMark:Show()
            elseif e.kind == "item" then
                local ic = e.icon or itemIcon(e.id)
                e.icon = ic
                if ic then
                    r.icon:SetTexture(ic)
                    r.icon:SetVertexColor(1, 1, 1, 1)
                    r.icon:Show()
                else
                    r.icon:Hide()
                end
                r.iconMark:Hide()
            else
                r.icon:Hide()
                r.iconMark:Hide()
            end
            if skin then skin.Select(r,i == T.sel) end
            if i == T.sel and not (skin and skin.IsActive()) then
                r.sel:SetColorTexture(_G.DF_NS.VisualComp.RGB(ar, ag, ab, 0.20))
                r.sel:Show()
            else
                r.sel:Hide()
            end
        else
            r:Hide()
        end
    end
    local height = PAD * 2 + n * ROW_H
    local resized = drop:GetHeight() ~= height
    drop:SetHeight(height)
    if resized and skin and skin.IsActive() and T.SyncChrome and drop:IsVisible() then T.SyncChrome(true) end
    drop:Show()
end

function T.Search(q)
    q = tostring(q or "")
    q = q:gsub("^%s+", ""):gsub("%s+$", "")
    if q:find("[\128-\255]") then q = q:gsub("%s+", "") end
    if q == "" then
        T.results = {}
        T.sel = nil
        return
    end
    local ql = string.lower(q)
    local res = {}
    local LDB = ns.LocalQuestDB
    local token = (T.__searchToken or 0) + 1
    T.__searchToken = token
    local jobs = {}
    if LDB and type(LDB.ScanKind) == "function" then
        for _, k in ipairs(KINDS) do jobs[#jobs + 1] = k end
    end
    local ji = 0
    local function finish()
        local DD = ns.DungeonData
        if type(DD) == "table" and type(DD.dungeons) == "table" then
            for _, d in ipairs(DD.dungeons) do
                local best, bestSc = nil, -1
                local cand = { d.name, d.nameEn }
                for ci = 1, 2 do
                    local nm = cand[ci]
                    if type(nm) == "string" and nm ~= "" then
                        local lnm = string.lower(nm)
                        local pos = string.find(lnm, ql, 1, true)
                        if pos then
                            local sc
                            if lnm == ql then
                                sc = 100
                            elseif pos == 1 then
                                sc = 94
                            else
                                sc = 66
                            end
                            if sc > bestSc then
                                bestSc = sc
                                best = d.name or nm
                            end
                        end
                    end
                end
                if best then
                    res[#res + 1] = { kind = "dungeon", id = d.id, name = best, score = bestSc, len = #best, sub = L["副本"], target = TARGET_DUNGEON, prio = 1 }
                end
            end
        end
        for _, p in ipairs(T.providers) do
            local ok, arr = pcall(p.search, q, p.cap or 12)
            if ok and type(arr) == "table" then
                for j = 1, #arr do
                    local e = arr[j]
                    if type(e) == "table" and e.name ~= nil then
                        res[#res + 1] = { kind = p.key, id = e.id, name = e.name, score = e.score or 60, len = #tostring(e.name), sub = e.sub or p.label, prio = p.prio or 8, open = e.open or p.open, target = e.target or p.target, dist = e.dist }
                    end
                end
            end
        end
        local numeric = tonumber(q)
        if numeric and numeric > 0 then
            local has = false
            for i = 1, #res do
                if res[i].id == numeric and (res[i].kind == "item" or res[i].kind == "quest") then has = true break end
            end
            if not has then
                local inm
                if C_Item and type(C_Item.GetItemNameByID) == "function" then
                    local okn, vn = pcall(C_Item.GetItemNameByID, numeric)
                    if okn and type(vn) == "string" and vn ~= "" then inm = vn end
                end
                if inm then
                    res[#res + 1] = { kind = "item", id = numeric, name = inm, score = 95, len = #inm, sub = L["物品"], target = TARGET_SEARCH, fallback = true }
                end
                local qnm
                if C_QuestLog and type(C_QuestLog.GetTitleForQuestID) == "function" then
                    local okq, vq = pcall(C_QuestLog.GetTitleForQuestID, numeric)
                    if okq and type(vq) == "string" and vq ~= "" then qnm = vq end
                end
                if qnm then
                    res[#res + 1] = { kind = "quest", id = numeric, name = qnm, score = 94, len = #qnm, sub = L["任务"], target = TARGET_SEARCH, fallback = true }
                end
            end
        end
        local seen = {}
        local ded = {}
        for i = 1, #res do
            local e = res[i]
            local cls = (e.kind == "gear" or e.kind == "bis") and "item" or e.kind
            local key = cls .. "|" .. tostring(e.id)
            if not seen[key] then
                seen[key] = true
                ded[#ded + 1] = e
            end
        end
        res = ded
        local qlc = string.lower(tostring(q or ""))
        local function rankOf(e)
            if qlc == "" then return 3 end
            if e.kind == "nl" then return 0 end
            local n = string.lower(tostring(e.name or ""))
            if e.kind == "matrecipe" then
                if n == qlc then return 0 end
                if string.find(n, qlc, 1, true) then return 2 end
                return 3
            end
            if n == qlc then return 0 end
            if string.sub(n, 1, #qlc) == qlc then return 1 end
            if string.find(n, qlc, 1, true) then return 2 end
            return 3
        end
        local MSET = nil
        local function matSet()
            if MSET then return MSET end
            MSET = {}
            local R = ns.QSMatRecipes
            if type(R) == "table" then
                for w in string.gmatch(R.ids or "", "%S+") do MSET[tonumber(w)] = true end
            end
            return MSET
        end
        local recent = T.recent
        for i = 1, #res do
            local e = res[i]
            local bonus = 0
            if e.kind == "item" and matSet()[tonumber(e.id)] then bonus = bonus + 5 end
            if recent and recent[tostring(e.kind) .. "|" .. tostring(e.id)] then bonus = bonus + 10 end
            if bonus > 0 then e.score = (e.score or 0) + bonus end
            e.rank = rankOf(e)
        end
        local KIND_RANK = { item = 0, recipe = 0, gear = 0, bis = 0, matrecipe = 0, profession = 0, quest = 1, npc = 1, object = 1 }
        table.sort(res, function(a, b)
            if a.rank ~= b.rank then return a.rank < b.rank end
            if a.score ~= b.score then return a.score > b.score end
            if a.len ~= b.len then return a.len < b.len end
            local ka, kb = KIND_RANK[a.kind] or 2, KIND_RANK[b.kind] or 2
            if ka ~= kb then return ka < kb end
            local fa, fb = (a.fallback and 1 or 0), (b.fallback and 1 or 0)
            if fa ~= fb then return fa < fb end
            local pa, pb = a.prio or KIND_PRIO[a.kind] or 9, b.prio or KIND_PRIO[b.kind] or 9
            if pa ~= pb then return pa < pb end
            return tostring(a.name) < tostring(b.name)
        end)
        local out = {}
        for i = 1, #res do
            if i > MAX then break end
            out[i] = res[i]
        end
        T.results = out
        T.sel = (#out > 0) and 1 or nil
        if T.Render then pcall(T.Render) end
    end
    local function step()
        if T.__searchToken ~= token then return end
        local t0 = debugprofilestop and debugprofilestop() or 0
        while ji < #jobs do
            ji = ji + 1
            local k = jobs[ji]
            local arr = LDB.ScanKind(k.key, q, k.cap)
            for j = 1, #arr do
                local e = arr[j]
                res[#res + 1] = { kind = k.key, id = e.id, name = e.name, score = e.score, len = e.len, sub = k.sub, target = TARGET_SEARCH, fallback = true }
            end
            if debugprofilestop and (debugprofilestop() - t0) >= 1.2 then break end
        end
        if ji < #jobs then
            if C_Timer and type(C_Timer.After) == "function" then
                C_Timer.After(0, step)
            else
                step()
            end
            return
        end
        finish()
    end
    step()
end

function T.Run(e)
    if not e then return end
    T.recent = T.recent or {}
    T.recent[tostring(e.kind) .. "|" .. tostring(e.id)] = (type(time) == "function") and time() or 0
    T.runText = S.edit and (S.edit:GetText() or nil) or nil
    drop:Hide()
    if type(e.open) == "function" then
        pcall(e.open, e)
        if S.edit then S.edit:ClearFocus() end
        return
    end
    if e.kind == "dungeon" then
        if type(ns.ShowDungeonDetail) == "function" then pcall(ns.ShowDungeonDetail, e.id) end
    else
        if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "QuestSearch") end
        local QS = ns.QuestSearchModule
        if QS and type(QS.OpenAt) == "function" then
            local __id, __kind, __name = e.id, e.kind, e.name
            if C_Timer and type(C_Timer.After) == "function" then
                C_Timer.After(0, function()
                    local Q2 = ns.QuestSearchModule
                    if Q2 and type(Q2.OpenAt) == "function" then pcall(Q2.OpenAt, __id, __kind, __name) end
                end)
            else
                pcall(QS.OpenAt, e.id, e.kind, e.name)
            end
        end
    end
    if S.edit then S.edit:ClearFocus() end
end

function T.Close()
    drop:Hide()
    T.sel = nil
end

local token = 0
local debTimer = nil
local function isImeComposing()
    local eb = S.edit
    if eb and eb.IsInIMECompositionMode then
        local ok, v = pcall(eb.IsInIMECompositionMode, eb)
        if ok then return v == true end
    end
    return T._imeComposing == true
end

local function cancelDebounce()
    if debTimer and debTimer.Cancel then
        pcall(debTimer.Cancel, debTimer)
    end
    debTimer = nil
end

local function schedule()
    cancelDebounce()
    token = token + 1
    local my = token
    if C_Timer and type(C_Timer.NewTimer) == "function" then
        local fired = false
        local t = C_Timer.NewTimer(0.14, function()
            fired = true
            debTimer = nil
            if my ~= token then return end
            if isImeComposing() then return end
            if T.runText ~= nil and (S.edit:GetText() or "") == T.runText then return end
            T.Search(S.edit:GetText() or "")
            T.Render()
        end)
        if not fired then debTimer = t end
    else
        C_Timer.After(0.14, function()
            if my ~= token then return end
            if isImeComposing() then return end
            if T.runText ~= nil and (S.edit:GetText() or "") == T.runText then return end
            T.Search(S.edit:GetText() or "")
            T.Render()
        end)
    end
end

local function isImeMode()
    local eb = S.edit
    if eb and eb.IsInIMECompositionMode then
        local ok, v = pcall(eb.IsInIMECompositionMode, eb)
        if ok then return v == true end
    end
    return nil
end

S.edit:HookScript("OnCharComposition", function(eb, compText)
    local comp = (compText ~= nil and compText ~= "")
    T._imeComposing = comp
    if comp then
        cancelDebounce()
    elseif isImeMode() == true then
        T._imeComposing = true
    else
        T._imeComposing = false
    end
    if T._imeComposing then cancelDebounce() end
end)

S.edit:HookScript("OnTextChanged", function()
    local txt = S.edit:GetText() or ""
    if T.runText ~= nil and txt == T.runText then return end
    T.runText = nil
    if isImeComposing() then
        cancelDebounce()
        return
    end
    if txt == "" then
        cancelDebounce()
        T.results = {}
        T.Render()
        return
    end
    schedule()
end)
S.edit:HookScript("OnEditFocusGained", function()
    T.runText = nil
    local txt = S.edit:GetText() or ""
    if txt ~= "" and not isImeComposing() then
        T.Search(txt)
        T.Render()
    end
end)
S.edit:HookScript("OnEditFocusLost", function()
    C_Timer.After(0.15, function()
        if not drop:IsMouseOver() then drop:Hide() end
    end)
end)
S.edit:HookScript("OnEscapePressed", function()
    T.Close()
end)
S.edit:SetScript("OnArrowPressed", function(self, key)
    if not drop:IsShown() then return end
    local n = T.results and #T.results or 0
    if n == 0 then return end
    if key == "UP" then
        T.sel = (T.sel or 1) - 1
        if T.sel < 1 then T.sel = n end
    elseif key == "DOWN" then
        T.sel = (T.sel or 0) + 1
        if T.sel > n then T.sel = 1 end
    else
        return
    end
    T.Render()
    return true
end)
S.OnSubmit = function(text)
    cancelDebounce()
    token = token + 1
    local q = tostring(text or (S.edit and S.edit:GetText()) or "")
    T.Search(q)
    local e = T.results and T.results[T.sel or 1]
    if e then T.Run(e) end
end

if ns.DB then
    local ok, db = pcall(ns.DB)
    if ok and type(db) == "table" then T.SetDropDirection(S.dropOverride or db.gsDrop or "down") end
end

local hostFrame = S.frame:GetParent()
local chrome, hidden = {}, {}
if hostFrame then
    local fr = hostFrame:GetRight() or 0
    local ftop = hostFrame:GetTop() or 0
    for _, c in ipairs({ hostFrame:GetChildren() }) do
        local w = c:GetWidth() or 0
        local h = c:GetHeight() or 0
        local role = c.__dfLook and c.__dfLook.role
        -- 原版仍按原有的尺寸和位置选取按钮，额外识别缩小后的无限皮肤图标。
        if role == "close" or role == "icon" then chrome[c] = false end
        if w >= 28 and w <= 36 and h >= 28 and h <= 36 then
            local cr = c:GetRight() or 0
            local ct = c:GetTop() or 0
            if cr >= fr - 140 and ct >= ftop - 90 then
                chrome[c] = true
            end
        end
    end
end
-- 手册贴边换位时下拉框可能仍然开着。只还原由本下拉框隐藏的按钮。
function T.SyncChrome(open)
    local native = skin and skin.IsActive()
    local left, right, top, bottom
    if native and open and not S.compact then
        left, right, top, bottom = drop:GetLeft(), drop:GetRight(), drop:GetTop(), drop:GetBottom()
    end
    for c, original in pairs(chrome) do
        local cover = not native and original and open
        if left and right and top and bottom then
            local l, r, t, b = c:GetLeft(), c:GetRight(), c:GetTop(), c:GetBottom()
            cover = l and r and t and b and l < right and r > left and t > bottom and b < top
        end
        if cover and c:IsShown() then
            hidden[c] = true
            c:Hide()
        elseif not cover and (hidden[c] or (not native and original and not open)) then
            hidden[c] = nil
            c:Show()
        end
    end
end
drop:SetScript("OnShow", function() T.SyncChrome(true) end)
drop:SetScript("OnHide", function() T.SyncChrome(false) end)

if ns.hui and ns.hui.AddRepaint then
    ns.hui.AddRepaint(drop, function()
        if drop:IsShown() then T.Render() end
    end)
end
