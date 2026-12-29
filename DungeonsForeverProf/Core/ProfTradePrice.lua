local _, ns = ...
if type(ns) ~= "table" then ns = _G.DF_NS or {} end
local gns = _G.DF_NS

local TP = ns.ProfTradePrice or (type(gns) == "table" and gns.ProfTradePrice) or {}
ns.ProfTradePrice = TP
if type(gns) == "table" and gns ~= ns then
    gns.ProfTradePrice = TP
end

local format = string.format

TP.TAX_RATE = 0.05
TP.TAX_LABEL = "5"
TP.LINE_H = 17
TP.LINE_COUNT = 5
TP.LINE_GAP = 1
TP.BOTTOM_GAP = 4
TP.LEFT_GAP = 4
TP.FS = 14
TP.COL_W = 114
TP.VAL_W = 120
TP.MAX_W = 430
TP.MIN_W = 180
TP.RIGHT_GAP = 8
TP.ALIGN_TEXT = "材料："
TP.MAT_GAP = 12
TP.MAT_X = 50
TP.MAT_RIGHT = 6
TP.MAT_RIGHT_ABS = 15
TP.MAT_OUT_GAP = 14
TP.TIME_GAP = 4

local DIFF_HEX = {
    [1] = (_G.DF_NS.VisualComp.Code("ff5040")),
    [2] = (_G.DF_NS.VisualComp.Code("ffd100")),
    [3] = (_G.DF_NS.VisualComp.Code("40d940")),
    [4] = (_G.DF_NS.VisualComp.Code("9d9d9d")),
}
_G.DF_NS.VisualComp.OnRefresh(function()
    local VC = _G.DF_NS.VisualComp
    for i = 1, #DIFF_HEX do DIFF_HEX[i] = VC.Text(DIFF_HEX[i]) end
end)

function TP.DifficultyOf(recipe)
    if type(recipe) ~= "table" then return nil end
    local spellID = recipe.spell or recipe.spellID or recipe.recipeID
    local ds = ns.ProfDataStore or (type(gns) == "table" and gns.ProfDataStore) or nil
    local rec = nil
    if type(spellID) == "number" and spellID > 0 and ds and type(ds.Recipe) == "function" then
        local ok, r = pcall(ds.Recipe, spellID)
        if ok then rec = r end
    end
    if type(rec) ~= "table" then
        local learn = recipe.learn or recipe.learnedAt
        local yellow = recipe.yellow
        local green = recipe.green
        local grey = recipe.grey
        if learn or yellow or green or grey then
            rec = { learnedAt = learn, yellow = yellow, green = green, grey = grey }
        end
    end
    if type(rec) ~= "table" then return nil end
    local learn = tonumber(rec.learnedAt or rec.learn or rec.orange)
    local yellow = tonumber(rec.yellow)
    local green = tonumber(rec.green)
    local grey = tonumber(rec.grey)
    if not (learn or yellow or green or grey) then return nil end
    return learn, yellow, green, grey
end

function TP.DifficultyText(...)
    local learn, yellow, green, grey = ...
    if not (learn or yellow or green or grey) then return nil end
    local function seg(hex, v)
        if v then return hex .. tostring(v) .. "|r" end
        return (_G.DF_NS.VisualComp.Code("666666") .. "—|r")
    end
    return seg(DIFF_HEX[1], learn) .. " " .. seg(DIFF_HEX[2], yellow)
        .. " " .. seg(DIFF_HEX[3], green) .. " " .. seg(DIFF_HEX[4], grey)
end

local ROW_C = { 1, 1, 1 }
local AH_C = { 1, 1, 1 }
local VENDOR_C = { 1, 1, 1 }
local COST_C = { 1, 1, 1 }
local PROFIT_C = { 1, 1, 1 }
local PROFIT_NEG_C = { 1, 1, 1 }
local ZERO_C = { 1, 1, 1 }
local NONE_C = { 1, 1, 1 }

local DASH = "\226\128\148"

local function getRA()
    return ns.ProfRouteAuto or (type(gns) == "table" and gns.ProfRouteAuto) or nil
end

local function getSettings()
    local s = ns.ProfSettings or ns.ProfDB
    if type(s) == "table" then return s end
    return (type(gns) == "table" and (gns.ProfSettings or gns.ProfDB)) or nil
end

local function ensureDB()
    local db = ns.ProfDB or (type(gns) == "table" and gns.ProfDB) or nil
    if type(db) ~= "table" then return nil end
    local sub = db.Prof or db.prof
    if type(sub) ~= "table" then return nil end
    if type(sub.tradePrice) ~= "table" then sub.tradePrice = {} end
    return sub.tradePrice
end

local hideAll
local hideAllMatPrices
local craftTimeEnabled
local timeFS
local paintCraftTime
local hideCraftTime

local function isLive(frame)
    if type(frame) ~= "table" then return false end
    local ok, v = pcall(frame.IsShown, frame)
    return ok and v ~= nil
end

function TP.Enabled()
    local main = (type(gns) == "table" and type(gns.TradePriceOn) == "function") and gns
        or ((type(ns) == "table" and type(ns.TradePriceOn) == "function") and ns or nil)
    if main then
        local ok, v = pcall(main.TradePriceOn)
        if ok then return v and true or false end
    end
    return false
end

function TP.MatEnabled()
    local main = (type(gns) == "table" and type(gns.TradeMatPriceOn) == "function") and gns
        or ((type(ns) == "table" and type(ns.TradeMatPriceOn) == "function") and ns or nil)
    if main then
        local ok, v = pcall(main.TradeMatPriceOn)
        if ok then return v and true or false end
    end
    return false
end

function TP.ApplyEnabled()
    local on, matOn = TP.Enabled(), TP.MatEnabled()
    if not on and not matOn and not craftTimeEnabled() then
        if hideAll then hideAll() end
        if hideAllMatPrices then hideAllMatPrices() end
        if hideCraftTime then hideCraftTime() end
        return
    end
    pcall(TP.Install)
    pcall(TP.Refresh)
end

local function money(copper)
    local n = tonumber(copper)
    if type(n) ~= "number" or not (n > -math.huge and n < math.huge) then return "0" end
    n = math.floor(n)
    if n < 0 then n = 0 end
    local ra = getRA()
    if ra and type(ra.MoneyStr) == "function" then
        local ok, s = pcall(ra.MoneyStr, n, "copper")
        if ok and type(s) == "string" then return s end
    end
    return format("%d", n)
end

local function pickCtx()
    local out = {}
    local C = _G.C_ProfessionInfo
    if type(C) == "table" and type(C.GetProfessionInfo) == "function" then
        local ok, info = pcall(C.GetProfessionInfo)
        if ok and type(info) == "table" then
            if info.professionID then out.skillLines = { info.professionID } end
        end
    end
    return out
end

function TP.Amounts(mats, productID)
    local ra = getRA()
    local res = { ah = nil, ahQty = nil, vendor = nil, cost = nil,
                  costKnown = false, missing = 0, total = 0, profit = nil }
    if type(productID) == "number" and productID > 0 then
        if ra and type(ra.LowestPriceOf) == "function" then
            local ok, v = pcall(ra.LowestPriceOf, productID)
            if ok and type(v) == "number" and v > 0 and v < math.huge then res.ah = v end
        end
        if not res.ah and ra and type(ra.AHPriceOf) == "function" then
            local ok, v = pcall(ra.AHPriceOf, productID)
            if ok and type(v) == "number" and v > 0 and v < math.huge then res.ah = v end
        end
        local bridge = ns.ProfAuctionScanner or (type(gns) == "table" and gns.ProfAuctionScanner) or nil
        if bridge and type(bridge.GetAuctionSupply) == "function" then
            local ok, sup = pcall(bridge.GetAuctionSupply, productID)
            if ok and type(sup) == "table" then
                local q = tonumber(sup.quantity)
                if q and q >= 0 and q < math.huge and q == math.floor(q) then res.ahQty = q end
            end
        end
    end
    if type(productID) == "number" and productID > 0 and ra and type(ra.NPCSellPriceOf) == "function" then
        local ok, v = pcall(ra.NPCSellPriceOf, productID)
        if ok and type(v) == "number" and v > 0 and v < math.huge then res.vendor = v end
    end
    if type(mats) == "table" and #mats > 0 then
        res.total = #mats
        if ra and type(ra.MatListCost) == "function" then
            local ok, total, unpriced = pcall(ra.MatListCost, mats, pickCtx())
            if ok and type(total) == "number" and total >= 0 then
                res.cost = total
                res.missing = tonumber(unpriced) or 0
                res.costKnown = total > 0 and res.missing < #mats
            end
        end
    else
        res.cost = 0
        res.costKnown = true
    end
    if res.ah and res.costKnown and res.cost then
        res.profit = math.floor(res.ah * (1 - TP.TAX_RATE) - res.cost)
    end
    return res
end

local function costText(res)
    if res.costKnown and res.cost then
        if res.missing and res.missing > 0 then
            return (("~%s (" .. _G.DF_NS.VisualComp.Code("ff7f7f") .. "%d|r)")):format(money(res.cost), res.missing), COST_C
        end
        return money(res.cost), COST_C
    end
    if res.total and res.total > 0 and res.missing > 0 then
        return format(("%s (" .. _G.DF_NS.VisualComp.Code("ff7f7f") .. "%d/%d|r)"), DASH, res.missing, res.total), NONE_C
    end
    return DASH, NONE_C
end

local function idFromHyperlink(link)
    if type(link) ~= "string" then return nil end
    local id = link:match("item:(%d+)")
    if id and tonumber(id) and tonumber(id) > 0 then return tonumber(id) end
    return nil
end

local function outputItemIDOf(ri)
    if type(ri) ~= "table" then return nil end
    if type(ri.outputItemID) == "number" and ri.outputItemID > 0 then return ri.outputItemID end
    if type(ri.itemID) == "number" and ri.itemID > 0 then return ri.itemID end
    local derived = ri.derivedOutputItemID
    if type(derived) == "number" and derived > 0 then return derived end
    local rid = ri.recipeID
    if type(rid) == "number" then
        local ctui = _G.C_TradeSkillUI
        if type(ctui) == "table" and type(ctui.GetRecipeOutputItemData) == "function" then
            local ok, data = pcall(ctui.GetRecipeOutputItemData, rid)
            if ok and type(data) == "table" then
                if type(data.itemID) == "number" and data.itemID > 0 then return data.itemID end
                local fromData = idFromHyperlink(data.hyperlink)
                if fromData then return fromData end
            end
        end
    end
    return idFromHyperlink(ri.hyperlink)
end

function TP.BuildLines(recipe)
    if type(recipe) ~= "table" then return nil end
    local mats = recipe.reagents or recipe.mats or recipe.materials
    local productID = recipe.productID or recipe.outputID
    if type(productID) ~= "number" or productID <= 0 then
        productID = outputItemIDOf(recipe)
    end
    local res = TP.Amounts(mats, productID)
    local lines = {}
    local pfx = format("收益（扣除%s%%）：", TP.TAX_LABEL)
    local p, pc
    if res.profit and res.profit > 0 then
        p, pc = money(res.profit), PROFIT_C
    elseif res.profit and res.profit < 0 then
        p, pc = "-" .. money(-res.profit), PROFIT_NEG_C
    elseif res.profit == 0 then
        p, pc = "0", ZERO_C
    elseif not res.ah then
        p, pc = DASH .. " 无拍卖价", NONE_C
    elseif res.missing and res.missing > 0 then
        p, pc = format("%s 缺%d样材料价", DASH, res.missing), NONE_C
    else
        p, pc = DASH .. " 缺材料价", NONE_C
    end
    local ct, cc = costText(res)
    local dText = TP.DifficultyText(TP.DifficultyOf(recipe))
    lines[1] = {
        label = "配方难度：",
        labelColor = ROW_C,
        value = dText or DASH,
        valueColor = ROW_C,
    }
    lines[2] = { label = "制造总成本：", labelColor = ROW_C, value = ct, valueColor = cc }
    local ahText = res.ah and money(res.ah) or DASH
    if res.ah and res.ahQty then
        ahText = ahText .. format((" " .. _G.DF_NS.VisualComp.Code("8c8c8c") .. "(%d 件)|r"), res.ahQty)
    end
    lines[3] = {
        label = "拍卖行价格：",
        labelColor = ROW_C,
        value = ahText,
        valueColor = res.ah and AH_C or NONE_C,
    }
    lines[4] = {
        label = "卖商人价格：",
        labelColor = ROW_C,
        value = res.vendor and money(res.vendor) or DASH,
        valueColor = res.vendor and VENDOR_C or NONE_C,
    }
    lines[5] = { label = pfx, labelColor = ROW_C, value = p, valueColor = pc }
    return lines, res
end

local FONT_PATHS = {
    "Fonts\\ARKai_T.ttf",
    "Fonts\\FRIZQT__.TTF",
}
local fallbackFont = nil

local function probeFont()
    if fallbackFont then return fallbackFont end
    local gf = _G.GameFontNormal
    if type(gf) == "table" and type(gf.GetFont) == "function" then
        local ok, path = pcall(gf.GetFont, gf)
        if ok and type(path) == "string" and path ~= "" then
            fallbackFont = path
            return path
        end
    end
    for i = 1, #FONT_PATHS do
        fallbackFont = FONT_PATHS[i]
        return fallbackFont
    end
    return FONT_PATHS[1]
end

local function fontOf(fs)
    if type(fs) ~= "table" or type(fs.GetFont) ~= "function" then return nil end
    local ok, path, _, flags = pcall(fs.GetFont, fs)
    if ok and type(path) == "string" and path ~= "" then return path, flags end
    return nil
end

local function applyFont(fs, sourceList)
    for i = 1, #sourceList do
        local path, flags = fontOf(sourceList[i])
        if path then
            local ok = pcall(fs.SetFont, fs, path, TP.FS, flags or "")
            if ok then return true end
        end
    end
    local ok = pcall(fs.SetFont, fs, probeFont(), TP.FS, "")
    return ok
end

local function findLabelFrame(root, text)
    if type(root) ~= "table" or type(root.GetChildren) ~= "function" then return nil end
    local seen = 0
    local function scan(f, depth)
        if depth > 7 or seen > 4000 then return nil end
        local okr, regs = pcall(function() return { f:GetRegions() } end)
        if okr then
            for i = 1, #regs do
                local r = regs[i]
                if r and type(r.GetObjectType) == "function" and r:GetObjectType() == "FontString" then
                    local okt, t = pcall(r.GetText, r)
                    if okt and t == text then return r end
                end
            end
        end
        local okc, kids = pcall(function() return { f:GetChildren() } end)
        if not okc then return nil end
        for i = 1, #kids do
            seen = seen + 1
            local hit = scan(kids[i], depth + 1)
            if hit then return hit end
        end
        return nil
    end
    return scan(root, 0)
end

local function safeRightEdge(sf)
    local tr = sf and sf.TrackRecipeCheckbox
    if type(tr) == "table" and type(tr.GetLeft) == "function" then
        local ok, l = pcall(tr.GetLeft, tr)
        if ok and type(l) == "number" then return l - TP.RIGHT_GAP end
    end
    local sl = sf:GetLeft()
    if sl then return sl + TP.MAX_W end
    return nil
end

local function layoutCard(card)
    local sf = card and card.sf
    if not sf then return end
    local right = safeRightEdge(sf)
    if not right then
        card.holder:SetWidth(TP.MAX_W)
        return
    end
    local left = card.labelLeft
    if type(left) ~= "number" then
        local ok, l = pcall(card.holder.GetLeft, card.holder)
        left = ok and l or nil
    end
    local w = TP.MAX_W
    if type(left) == "number" then
        local avail = right - left
        if avail < TP.MIN_W then avail = TP.MIN_W end
        if avail < w then w = avail end
    end
    if card.width and math.abs(card.width - w) < 0.5 then return end
    card.width = w
    card.holder:SetWidth(w)
end

local function buildCard(sf)
    if type(sf) ~= "table" then return nil end
    local sources = { sf.Description, sf.OutputSubText, sf.RequiredTools, sf.Cooldown }
    local holder = CreateFrame("Frame", nil, sf)
    holder:SetFrameStrata("HIGH")
    holder:SetFrameLevel(sf:GetFrameLevel() + 40)
    holder:SetPoint("BOTTOMLEFT", sf, "BOTTOMLEFT", TP.LEFT_GAP, TP.BOTTOM_GAP)
    holder:SetHeight(TP.LINE_H * TP.LINE_COUNT + TP.LINE_GAP * (TP.LINE_COUNT - 1))
    holder:SetWidth(TP.MAX_W)
    holder:EnableMouse(false)
    local rows = {}
    local last = TP.LINE_COUNT
    for i = 1, last do
        local base = holder:CreateFontString(nil, "OVERLAY")
        if not applyFont(base, sources) then return nil end
        pcall(base.SetJustifyH, base, "LEFT")
        pcall(base.SetWordWrap, base, false)
        base:SetHeight(TP.LINE_H)
        local val = holder:CreateFontString(nil, "OVERLAY")
        if not applyFont(val, sources) then return nil end
        pcall(val.SetJustifyH, val, "RIGHT")
        pcall(val.SetWordWrap, val, false)
        val:SetHeight(TP.LINE_H)
        val:SetText(" ")
        rows[i] = { base = base, val = val }
    end
    rows[last].base:SetPoint("BOTTOMLEFT", holder, "BOTTOMLEFT", 0, 0)
    for i = last - 1, 1, -1 do
        rows[i].base:SetPoint("BOTTOMLEFT", rows[i + 1].base, "TOPLEFT", 0, TP.LINE_GAP)
    end
    for i = 1, last do
        local row = rows[i]
        row.val:SetPoint("RIGHT", holder, "RIGHT", 0, 0)
        row.val:SetPoint("BOTTOM", row.base, "BOTTOM", 0, 0)
    end
    holder.__dfTpRows = {}
    for i = 1, last do holder.__dfTpRows[i] = rows[i].base end
    return { holder = holder, rows = rows, sf = sf, sources = sources, bottom = holder }
end

local function alignToLabel(card)
    local sf = card and card.sf
    if not sf then return end
    local label = findLabelFrame(_G.ProfessionsFrame, TP.ALIGN_TEXT)
    card.holder:ClearAllPoints()
    if label then
        card.holder:SetPoint("BOTTOMLEFT", sf, "BOTTOMLEFT", 0, TP.BOTTOM_GAP)
        card.holder:SetPoint("LEFT", label, "LEFT", 0, 0)
        local okl, l = pcall(label.GetLeft, label)
        if okl and type(l) == "number" then card.labelLeft = l end
        return
    end
    if TP.lastAlignDX then
        card.holder:SetPoint("BOTTOMLEFT", sf, "BOTTOMLEFT", TP.lastAlignDX, TP.BOTTOM_GAP)
        return
    end
    card.holder:SetPoint("BOTTOMLEFT", sf, "BOTTOMLEFT", TP.LEFT_GAP, TP.BOTTOM_GAP)
end

local function rememberAlign(card)
    local sf = card and card.sf
    if not sf then return end
    local l, sl = card.holder:GetLeft(), sf:GetLeft()
    if l and sl then TP.lastAlignDX = l - sl end
end

local card = nil

local function destroyCard()
    local c = card
    card = nil
    if c and c.holder then
        pcall(c.holder.ClearAllPoints, c.holder)
        pcall(c.holder.Hide, c.holder)
        c.holder.__dfTpDead = true
    end
end

local function looksLikeCard(k)
    if type(k) ~= "table" then return false end
    local okn, nm = pcall(k.GetName, k)
    if okn and nm ~= nil then return false end
    local okh, h = pcall(k.GetHeight, k)
    local okw, w = pcall(k.GetWidth, k)
    if not (okh and okw and type(h) == "number" and type(w) == "number") then return false end
    local expectH = TP.LINE_H * TP.LINE_COUNT
    if math.abs(h - expectH) > 3 then return false end
    if w < TP.MIN_W - 10 or w > TP.MAX_W + 10 then return false end
    local okr, regs = pcall(function() return { k:GetRegions() } end)
    if not okr then return false end
    local c = 0
    for i = 1, #regs do
        local r = regs[i]
        local okt, t = pcall(r.GetText, r)
        if okt and type(t) == "string" and t ~= "" then c = c + 1 end
    end
    return c >= TP.LINE_COUNT
end

local function killFrame(k)
    if type(k) ~= "table" then return end
    pcall(k.ClearAllPoints, k)
    pcall(k.Hide, k)
    local okr, regs = pcall(function() return { k:GetRegions() } end)
    if okr then
        for i = 1, #regs do
            pcall(regs[i].SetText, regs[i], "")
        end
    end
end

local function sweepOrphans(sf)
    if type(sf) ~= "table" or type(sf.GetChildren) ~= "function" then return end
    local ok, kids = pcall(function() return { sf:GetChildren() } end)
    if not ok then return end
    for i = 1, #kids do
        local k = kids[i]
        if k and not rawequal(k, card and card.holder) then
            if k.__dfTpDead or looksLikeCard(k) then killFrame(k) end
        end
    end
end

hideAll = function()
    if not card then return end
    for i = 1, #card.rows do
        local r = card.rows[i]
        if r then
            if r.base and isLive(r.base) then r.base:SetText("") end
            if r.val and isLive(r.val) then r.val:SetText("") end
        end
    end
    card.holder:Hide()
end

local function findSchematic()
    local pf = _G.ProfessionsFrame
    if type(pf) ~= "table" then return nil end
    local cp = pf.CraftingPage
    if type(cp) ~= "table" then return nil end
    return cp.SchematicForm
end

local function findRecipe(sf)
    if type(sf) ~= "table" then return nil end
    if type(sf.GetRecipeInfo) == "function" then
        local ok, ri = pcall(sf.GetRecipeInfo, sf)
        if ok and type(ri) == "table" then return ri end
    end
    return nil
end

local function craftCastMS(recipeID)
    if type(recipeID) ~= "number" or recipeID <= 0 then return nil end
    local sp = _G.C_Spell
    if type(sp) ~= "table" or type(sp.GetSpellInfo) ~= "function" then return nil end
    local ok, si = pcall(sp.GetSpellInfo, recipeID)
    if not ok or type(si) ~= "table" then return nil end
    local ct = tonumber(si.castTime)
    if not ct or ct <= 0 then return nil end
    return ct
end

local function craftableCount(recipeID)
    if type(recipeID) ~= "number" or recipeID <= 0 then return nil end
    local ctui = _G.C_TradeSkillUI
    if type(ctui) ~= "table" or type(ctui.GetCraftableCount) ~= "function" then return nil end
    local ok, n = pcall(ctui.GetCraftableCount, recipeID)
    if not ok then return nil end
    n = tonumber(n)
    if not n or n < 0 then return nil end
    return n
end

function TP.DurationText(ms)
    local n = tonumber(ms)
    if type(n) ~= "number" or n <= 0 then return nil end
    n = math.floor(n / 1000)
    if n < 60 then return format("%d 秒", n) end
    local m = math.floor(n / 60)
    local s = n - m * 60
    if m < 60 then
        if s == 0 then return format("%d 分钟", m) end
        return format("%d 分 %d 秒", m, s)
    end
    local h = math.floor(m / 60)
    m = m - h * 60
    if m == 0 and s == 0 then return format("%d 小时", h) end
    if s == 0 then return format("%d 小时 %d 分", h, m) end
    return format("%d 小时 %d 分 %d 秒", h, m, s)
end

function TP.Durations(recipeID)
    local ms = craftCastMS(recipeID)
    if not ms then return nil end
    local count = craftableCount(recipeID)
    if not count or count <= 0 then
        return { per = ms, count = 0, total = nil, text = nil, perText = TP.DurationText(ms) }
    end
    local total = ms * count
    return {
        per = ms,
        count = count,
        total = total,
        perText = TP.DurationText(ms),
        totalText = TP.DurationText(total),
    }
end

local function schematicOf(ri)
    if type(ri) ~= "table" then return nil end
    if type(ri.schematic) == "table" then return ri.schematic end
    local rid = ri.recipeID
    local ctui = _G.C_TradeSkillUI
    if type(rid) ~= "number" or type(ctui) ~= "table" then return nil end
    if type(ctui.GetRecipeSchematic) ~= "function" then return nil end
    local ok, sch = pcall(ctui.GetRecipeSchematic, rid, false)
    if ok and type(sch) == "table" then return sch end
    return nil
end

local function fromRecipeInfo(ri)
    if type(ri) ~= "table" then return nil end
    local out = {}
    out.recipeID = ri.recipeID
    out.spellID = ri.recipeID
    out.productID = outputItemIDOf(ri)
    local mats = nil
    local sch = schematicOf(ri)
    if type(sch) == "table" then
        local rs = sch.reagentSlotSchematics
        if type(rs) == "table" then
            mats = {}
            for i = 1, #rs do
                local slot = rs[i]
                if type(slot) == "table" then
                    local rid = slot.reagents and slot.reagents[1]
                    local q = slot.quantityRequired
                    local iid = nil
                    if type(rid) == "table" then
                        iid = rid.itemID or rid[1]
                    end
                    if type(iid) == "number" and type(q) == "number" and q > 0 then
                        mats[#mats + 1] = { iid, q }
                    end
                end
            end
            if #mats == 0 then mats = nil end
        end
    end
    if not mats and type(ri.reagents) == "table" then mats = ri.reagents end
    out.reagents = mats
    return out
end

local function ensureCard(sf)
    if card and card.sf == sf then
        if not isLive(card.holder) then
            destroyCard()
        else
            pcall(alignToLabel, card)
            return card
        end
    end
    destroyCard()
    sweepOrphans(sf)
    local ok, c = pcall(buildCard, sf)
    if not ok or not c then return nil end
    card = c
    pcall(alignToLabel, card)
    return card
end

local function paintLines(lines)
    if not card then return false end
    card.holder:Hide()
    for i = 1, TP.LINE_COUNT do
        local r = card.rows[i]
        local ln = lines[i]
        if r and ln then
            r.base:SetText(ln.label or "")
            local lc = ln.labelColor or ln.color or ROW_C
            r.base:SetTextColor(_G.DF_NS.VisualComp.RGB(lc[1], lc[2], lc[3], 1))
            r.val:SetText(ln.value or "")
            local vc = ln.valueColor or lc
            r.val:SetTextColor(_G.DF_NS.VisualComp.RGB(vc[1], vc[2], vc[3], 1))
        end
    end
    for i = 1, TP.LINE_COUNT do
        local r = card.rows[i]
        if r and r.val then
            pcall(r.val.GetStringWidth, r.val)
        end
    end
    layoutCard(card)
    card.holder:Show()
    return true
end

local matPool = {}

local function matSlotID(sf, slot)
    if type(sf) ~= "table" or type(slot) ~= "table" then return nil end
    local oki, idx = pcall(slot.GetSlotIndex, slot)
    if not oki or type(idx) ~= "number" then return nil end
    local ri = findRecipe(sf)
    local rid = type(ri) == "table" and ri.recipeID or nil
    if type(rid) ~= "number" then return nil end
    local ctui = _G.C_TradeSkillUI
    if type(ctui) ~= "table" or type(ctui.GetRecipeSchematic) ~= "function" then return nil end
    local ok, sch = pcall(ctui.GetRecipeSchematic, rid, false)
    if not ok or type(sch) ~= "table" or type(sch.reagentSlotSchematics) ~= "table" then return nil end
    local rs = sch.reagentSlotSchematics
    for i = 1, #rs do
        local entry = rs[i]
        if type(entry) == "table" and entry.slotIndex == idx then
            local first = type(entry.reagents) == "table" and entry.reagents[1] or nil
            if type(first) == "table" then
                local id = first.itemID or first[1]
                if type(id) == "number" and id > 0 then
                    local qty = tonumber(entry.quantityRequired) or 1
                    if qty < 1 then qty = 1 end
                    return id, qty
                end
            end
        end
    end
    return nil
end

local function matPriceText(itemID, qty)
    if type(itemID) ~= "number" or itemID <= 0 then return nil end
    local ra = getRA()
    if not ra then return nil end
    local p
    if type(ra.MatPriceOf) == "function" then
        local ok, v = pcall(ra.MatPriceOf, itemID)
        if ok and type(v) == "number" and v > 0 and v < math.huge then p = v end
    end
    if not p and type(ra.AHPriceOf) == "function" then
        local ok, v = pcall(ra.AHPriceOf, itemID)
        if ok and type(v) == "number" and v > 0 and v < math.huge then p = v end
    end
    if not p then return nil end
    local n = tonumber(qty) or 1
    if n < 1 then n = 1 end
    local unit = money(p)
    if n <= 1 then return unit end
    local total = math.floor(p * n)
    return format("%d × %s = %s", n, unit, money(total))
end

hideAllMatPrices = function()
    for i = 1, #matPool do
        local e = matPool[i]
        if e and isLive(e.fs) then e.fs:SetText("") end
    end
    matPool = {}
end

local function sweepSlotPrices(slot)
    if type(slot) ~= "table" then return end
    local okr, regs = pcall(function() return { slot:GetRegions() } end)
    if not okr then return end
    for i = 1, #regs do
        local r = regs[i]
        if r and r.__dfTpMat then
            pcall(r.Hide, r)
            pcall(r.SetText, r, "")
            r.__dfTpMat = nil
        end
    end
end

local function slotNameFS(slot)
    local best, bestW = nil, -1
    local okr, regs = pcall(function() return { slot:GetRegions() } end)
    if not okr then return nil end
    for i = 1, #regs do
        local r = regs[i]
        if r and not r.__dfTpMat and type(r.GetText) == "function" and isLive(r) then
            local okt, t = pcall(r.GetText, r)
            if okt and type(t) == "string" and t ~= "" then
                local oks, sw = pcall(r.GetStringWidth, r)
                if oks and type(sw) == "number" and sw > bestW then
                    best, bestW = r, sw
                end
            end
        end
    end
    return best
end

local function paintMatPrices(sf)
    if type(sf) ~= "table" or type(sf.GetSlots) ~= "function" then
        hideAllMatPrices()
        return
    end
    local ok, slots = pcall(sf.GetSlots, sf)
    if not ok or type(slots) ~= "table" then
        hideAllMatPrices()
        return
    end
    local live = {}
    for i = 1, #slots do live[slots[i]] = true end
    for j = #matPool, 1, -1 do
        local e = matPool[j]
        if not e or not live[e.slot] or not isLive(e.fs) then
            if e and isLive(e.fs) then
                pcall(e.fs.Hide, e.fs)
                pcall(e.fs.SetText, e.fs, "")
            end
            table.remove(matPool, j)
        end
    end
    local anchorRight = nil
    local sfRight = sf:GetRight()
    if type(sfRight) == "number" then anchorRight = sfRight - TP.MAT_RIGHT_ABS end
    if not anchorRight then
        for i = 1, #slots do
            local slot = slots[i]
            if type(slot) == "table" and isLive(slot) then
                local r = slot:GetRight()
                if type(r) == "number" and (not anchorRight or r > anchorRight) then anchorRight = r end
            end
        end
    end
    for i = 1, #slots do
        local slot = slots[i]
        if type(slot) == "table" and isLive(slot) then
            local iid, qty = matSlotID(sf, slot)
            local txt = matPriceText(iid, qty)
            local entry = nil
            for j = 1, #matPool do
                if rawequal(matPool[j].slot, slot) then entry = matPool[j] break end
            end
            if txt then
                local fs = entry and entry.fs or nil
                if not isLive(fs) then
                    sweepSlotPrices(slot)
                    fs = sf:CreateFontString(nil, "OVERLAY")
                    if applyFont(fs, { sf.Description, sf.OutputSubText }) then
                        pcall(fs.SetJustifyH, fs, "RIGHT")
                        pcall(fs.SetWordWrap, fs, false)
                        fs.__dfTpMat = true
                    else
                        fs = nil
                    end
                end
                if fs then
                    fs:ClearAllPoints()
                    fs:SetPoint("RIGHT", sf, "RIGHT", anchorRight - (sf:GetRight() or anchorRight), 0)
                    fs:SetPoint("CENTER", slot, "CENTER", 0, 0)
                    fs:SetText(txt)
                    fs:SetTextColor(1, 1, 1, 1)
                    fs:Show()
                    if not entry then
                        entry = { slot = slot, fs = fs }
                        matPool[#matPool + 1] = entry
                    end
                end
            elseif entry then
                pcall(entry.fs.Hide, entry.fs)
                pcall(entry.fs.SetText, entry.fs, "")
            end
        end
    end
end

function TP.MatRows()
    local out = {}
    for i = 1, #matPool do
        local e = matPool[i]
        local fs = e and e.fs
        if isLive(fs) then
            local ok, t = pcall(fs.GetText, fs)
            out[#out + 1] = {
                text = ok and t or "",
                shown = fs:IsShown(),
                left = fs:GetLeft(),
                right = (fs:GetLeft() or 0) + (fs:GetStringWidth() or 0),
                slotRight = (e.slot and isLive(e.slot)) and e.slot:GetRight() or nil,
            }
        end
    end
    return out
end

local function tpPageVisible()
    local ok, vis = pcall(function()
        local pf = _G.ProfessionsFrame
        local cp = pf and pf.CraftingPage
        local sf = findSchematic()
        if not (pf and cp and sf) then return false end
        if not (pf:IsShown() and cp:IsShown()) then return false end
        if type(sf.IsVisible) == "function" then return sf:IsVisible() and true or false end
        return sf:IsShown() and true or false
    end)
    return ok and vis and true or false
end

local visWatch = CreateFrame("Frame")
visWatch:Hide()
visWatch:SetScript("OnUpdate", function(self, e)
    local dt = (self.__acc or 0) + (e or 0)
    if dt < 0.1 then self.__acc = dt return end
    self.__acc = 0
    if not tpPageVisible() or not (TP.Enabled() or TP.MatEnabled() or craftTimeEnabled()) then
        hideAll()
        hideAllMatPrices()
        if hideCraftTime then hideCraftTime() end
        self:Hide()
    end
end)

function TP.Refresh()
    local on, matOn = TP.Enabled(), TP.MatEnabled()
    if not on then hideAll() end
    local sf = findSchematic()
    if not sf or not sf:IsShown() then
        hideAll()
        hideAllMatPrices()
        if hideCraftTime then hideCraftTime() end
        return
    end
    visWatch:Show()
    pcall(paintCraftTime, sf)
    if matOn then
        pcall(paintMatPrices, sf)
    else
        hideAllMatPrices()
    end
    if not on then return end
    if not ensureCard(sf) then hideAll() return end
    local recipe = fromRecipeInfo(findRecipe(sf))
    if not recipe then hideAll() return end
    local lines = TP.BuildLines(recipe)
    if not lines then hideAll() return end
    paintLines(lines)
end

function TP.RenderTest(sf, recipe)
    if type(sf) ~= "table" then sf = findSchematic() end
    if not sf then return false, "no schematic form" end
    if not ensureCard(sf) then return false, "build failed" end
    local lines = TP.BuildLines(recipe)
    if not lines then return false, "no lines" end
    return paintLines(lines)
end

function TP.Rows()
    if not card then return nil end
    local out = {}
    for i = 1, #card.rows do
        local r = card.rows[i]
        out[i] = {
            text = r.base:GetText(),
            shown = r.base:IsShown(),
        }
    end
    return out, card.holder:IsShown(), card.holder
end

local timeOwner = nil

craftTimeEnabled = function()
    local main = (type(gns) == "table" and type(gns.CraftTimeOn) == "function") and gns
        or ((type(ns) == "table" and type(ns.CraftTimeOn) == "function") and ns or nil)
    if main then
        local ok, v = pcall(main.CraftTimeOn)
        if ok then return v and true or false end
    end
    return false
end

hideCraftTime = function()
    if isLive(timeFS) then
        pcall(timeFS.Hide, timeFS)
        pcall(timeFS.SetText, timeFS, "")
    end    local sf = findSchematic()
    if type(sf) ~= "table" then return end
    local okr, regs = pcall(function() return { sf:GetRegions() } end)
    if not okr then return end
    for i = 1, #regs do
        local r = regs[i]
        if r and r.__dfTpTime then
            pcall(r.Hide, r)
            pcall(r.SetText, r, "")
            r.__dfTpTime = nil
        end
    end
end

paintCraftTime = function(sf)
    if not craftTimeEnabled() then
        hideCraftTime()
        return
    end
    if type(sf) ~= "table" then return end
    local ri = findRecipe(sf)
    local rid = type(ri) == "table" and ri.recipeID or nil
    local d = TP.Durations(rid)
    local txt
    if not d then return end
    if d.count and d.count > 0 and d.totalText then
        txt = format("制作时间 %s · 可造 %d 件 · 共 %s", d.perText or "?", d.count, d.totalText)
    else
        txt = format("制作时间 %s · 材料不足", d.perText or "?")
    end
    local okr, regs = pcall(function() return { sf:GetRegions() } end)
    if okr then
        for i = 1, #regs do
            local r = regs[i]
            if r and not rawequal(r, timeFS) and type(r.GetText) == "function" then
                local okt, t = pcall(r.GetText, r)
                local drop = false
                if r.__dfTpTime then
                    drop = true
                elseif okt and type(t) == "string" then
                    if t:find("制作时间", 1, true) then
                        drop = true
                    elseif t:find("可造", 1, true) and (t:find("件", 1, true) or t:find("材料不足", 1, true)) then
                        local el = r:GetLeft()
                        local ot = isLive(sf.OutputText) and sf.OutputText:GetLeft() or nil
                        if type(el) == "number" and type(ot) == "number" and math.abs(el - ot) < 1 then
                            drop = true
                        end
                    end
                end
                if drop then
                    pcall(r.Hide, r)
                    pcall(r.SetText, r, "")
                    r.__dfTpTime = nil
                end
            end
        end
    end
    if not isLive(timeFS) or not rawequal(timeOwner, sf) then
        local nfs = sf:CreateFontString(nil, "OVERLAY")
        if not applyFont(nfs, { sf.OutputText, sf.OutputSubText, sf.Description }) then
            if hideCraftTime then hideCraftTime() end
            return
        end
        pcall(nfs.SetJustifyH, nfs, "LEFT")
        pcall(nfs.SetWordWrap, nfs, false)
        nfs.__dfTpTime = true
        timeFS = nfs
        timeOwner = sf
    end
    timeFS:ClearAllPoints()
    if isLive(sf.OutputText) then
        local anchorBottom = sf.OutputText:GetBottom() or 0
        if isLive(sf.RequiredTools) and sf.RequiredTools:IsShown() then
            local t = sf.RequiredTools:GetBottom()
            if type(t) == "number" and t < anchorBottom then anchorBottom = t end
        end
        if isLive(sf.OutputSubText) and sf.OutputSubText:IsShown() then
            local b = sf.OutputSubText:GetBottom()
            if type(b) == "number" and b < anchorBottom then anchorBottom = b end
        end
        local dy = anchorBottom - (sf.OutputText:GetBottom() or 0) - TP.TIME_GAP
        timeFS:SetPoint("TOPLEFT", sf.OutputText, "BOTTOMLEFT", 0, dy)
    else
        timeFS:SetPoint("TOPLEFT", sf, "TOPLEFT", 28, -TP.TIME_GAP - 40)
    end
    timeFS:SetText(txt)
    timeFS:SetTextColor(1, 1, 1, 1)
    timeFS:Show()
end

function TP.CraftTimeText()
    local sf = findSchematic()
    if type(sf) ~= "table" then return nil end
    local ri = findRecipe(sf)
    local rid = type(ri) == "table" and ri.recipeID or nil
    local d = TP.Durations(rid)
    if not d then return nil end
    if d.count and d.count > 0 and d.totalText then
        return format("制作时间 %s · 可造 %d 件 · 共 %s", d.perText or "?", d.count, d.totalText)
    end
    return format("制作时间 %s · 材料不足", d.perText or "?")
end

local tradePriceHookedPf
function TP.Install()
    local pf = _G.ProfessionsFrame
    if type(pf) ~= "table" then return false end
    local sf = findSchematic()
    if type(sf) ~= "table" then return false end
    if tradePriceHookedPf == pf then return true end
    tradePriceHookedPf = pf
    if type(sf.Update) == "function" then
        hooksecurefunc(sf, "Update", function() pcall(TP.Refresh) end)
    end
    if type(sf.Init) == "function" then
        hooksecurefunc(sf, "Init", function() pcall(TP.Refresh) end)
    end
    return true
end

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("TRADE_SKILL_LIST_UPDATE")
f:RegisterEvent("TRADE_SKILL_DATA_SOURCE_CHANGED")
f:RegisterEvent("SKILL_LINES_CHANGED")
f:RegisterEvent("NEW_RECIPE_LEARNED")
f:SetScript("OnEvent", function(self, evt, arg1)
    if evt == "ADDON_LOADED" then
        if arg1 == "Blizzard_Professions" or arg1 == "Blizzard_ProfessionsTemplates" then
            pcall(TP.Install)
        end
    else
        pcall(TP.Refresh)
    end
end)

function TP.Reset()
    destroyCard()
    local sf = findSchematic()
    if sf then sweepOrphans(sf) end
end
