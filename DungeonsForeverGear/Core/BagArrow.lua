local ns = _G.DF_NS or {}

if not ns.LoadForeverPages then return end

local L = ns.L

local A = {}
ns.BagArrow = A

local SCROLL_TAG = {
    [274947] = { "火伤", "黑色" },
    [275067] = { "减速", "黑色" },
    [275069] = { "魔宠", "黑色" },
    [277490] = { "合成", "橙色" },
    [277489] = { "火冲", "绿色" },
    [277488] = { "冻结", "绿色" },
    [277485] = { "冰伤", "绿色" },
    [277486] = { "飞弹", "绿色" },
    [277487] = { "火炕", "绿色" },
    [277483] = { "魔宠", "绿色" },
    [277484] = { "减伤", "绿色" },
    [277498] = { "法力", "蓝色" },
    [277494] = { "命中", "蓝色" },
    [277495] = { "魔杖", "蓝色" },
    [277496] = { "冰抗", "蓝色" },
    [277497] = { "火伤", "蓝色" },
    [277491] = { "法伤", "蓝色" },
    [277492] = { "开锁", "蓝色" },
    [277493] = { "魔宠", "蓝色" },
    [277504] = { "合成", "橙色" },
    [277499] = { "AOE", "紫色" },
    [277500] = { "火伤", "紫色" },
    [277501] = { "冰伤", "紫色" },
    [277502] = { "法爆", "紫色" },
    [277503] = { "火伤", "紫色" },
    [213548] = { "传送", "紫色" },
    [213550] = { "变形", "绿色" },
    [213564] = { "唤醒", "绿色" },
    [215257] = { "理解", "绿色" },
    [217495] = { "AOE", "绿色" },
    [217496] = { "合成", "橙色" },
}

local SCROLL_TAG_COLOR = {
    ["黑色"] = { 0, 0, 0 },
    ["橙色"] = { 1, 0.5, 0 },
    ["绿色"] = { 0, 0.4, 0 },
    ["蓝色"] = { 0, 0.44, 0.87 },
    ["紫色"] = { 0.64, 0.21, 0.93 },
}

local SCROLL_OUTLINE_OFFSETS = {
    { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 },
    { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 },
}

A.SCROLL_TAG = SCROLL_TAG
A.SCROLL_TAG_COLOR = SCROLL_TAG_COLOR
A.SCROLL_OUTLINE_OFFSETS = SCROLL_OUTLINE_OFFSETS

local cache, queued = {}, {}
local coinCache = {}
local coinCfgStamp = nil
local coinHooked = false
local pumping = false
local cooling = false
local cacheGen = nil
local Pump
local YuiRefresh
local yuiRefreshing = false
local yuiRefreshPending = false
local yuiView, yuiWrapper
local yuiBadgeMoved = setmetatable({}, { __mode = "k" })
local nativeRefreshing = false

local function ResetCoinCache()
    coinCache = {}
end

local function DB()
    local db = ns.GearDB()
    local s = db.gear
    if type(s) ~= "table" then
        s = {}
        db.gear = s
    end
    local a = s.arrow
    if type(a) ~= "table" then
        a = {}
        s.arrow = a
    end
    return a
end

local SCROLL_TAG_BASE = {}
for id, tag in pairs(SCROLL_TAG) do
    SCROLL_TAG_BASE[id] = { tag[1], tag[2] }
end

local function ScrollTagState()
    local a = DB()
    if type(a.scrollTagText) ~= "table" then a.scrollTagText = {} end
    if type(a.scrollTagCustom) ~= "table" then a.scrollTagCustom = {} end
    if type(a.scrollTagColor) ~= "table" then a.scrollTagColor = {} end
    if type(a.scrollTagRemoved) ~= "table" then a.scrollTagRemoved = {} end
    return a.scrollTagText, a.scrollTagCustom, a.scrollTagColor, a.scrollTagRemoved
end

function A.SyncScrollTags()
    local texts, custom, colors, removed = ScrollTagState()
    for id in pairs(SCROLL_TAG) do
        if not SCROLL_TAG_BASE[id] then SCROLL_TAG[id] = nil end
    end
    for id, base in pairs(SCROLL_TAG_BASE) do
        local t = SCROLL_TAG[id]
        if type(t) ~= "table" then t = {}; SCROLL_TAG[id] = t end
        t[1] = base[1]
        t[2] = base[2]
    end
    for i = 1, #custom do
        local id = tonumber(custom[i])
        if id and not SCROLL_TAG_BASE[id] then
            local t = SCROLL_TAG[id]
            if type(t) ~= "table" then t = {}; SCROLL_TAG[id] = t end
            local text = texts[id]
            t[1] = type(text) == "string" and text or ""
            t[2] = "黑色"
        end
    end
    for id, text in pairs(texts) do
        local nid = tonumber(id)
        local t = nid and SCROLL_TAG[nid] or nil
        if t and type(text) == "string" then t[1] = text end
    end
    for id, name in pairs(colors) do
        local nid = tonumber(id)
        local t = nid and SCROLL_TAG[nid] or nil
        if type(name) == "string" and name == "白色" then name = "黑色"; colors[nid] = name end
        if t and type(name) == "string" and SCROLL_TAG_COLOR[name] then t[2] = name end
    end
    for id, flag in pairs(removed) do
        if flag then
            local nid = tonumber(id)
            if nid then SCROLL_TAG[nid] = nil end
        end
    end
    return SCROLL_TAG
end

function A.ScrollTagLength(s)
    if type(s) ~= "string" then return 0 end
    if type(string.utf8len) == "function" then
        local ok, n = pcall(string.utf8len, s)
        if ok and type(n) == "number" then return n end
    end
    local n = 0
    for _ in string.gmatch(s, "[%z\1-\127\194-\244][\128-\191]*") do n = n + 1 end
    return n
end

function A.ScrollTagText(id)
    local texts = ScrollTagState()
    if type(texts[id]) == "string" then return texts[id] end
    local base = SCROLL_TAG_BASE[id]
    if base then return base[1] end
    return nil
end

function A.ScrollTagList(kind)
    A.SyncScrollTags()
    local texts, custom = ScrollTagState()
    local out, seen = {}, {}
    for i = 1, #custom do
        local id = tonumber(custom[i])
        local tag = id and SCROLL_TAG[id] or nil
        if tag and not seen[id] then
            seen[id] = true
            out[#out + 1] = { id = id, text = tag[1] or "", color = tag[2] or "黑色", custom = not SCROLL_TAG_BASE[id] }
        end
    end
    local ids = {}
    for id in pairs(SCROLL_TAG_BASE) do ids[#ids + 1] = id end
    table.sort(ids)
    for i = 1, #ids do
        local id = ids[i]
        if not seen[id] and SCROLL_TAG[id] then
            local tag = SCROLL_TAG[id]
            out[#out + 1] = { id = id, text = tag and tag[1] or texts[id] or "", color = tag and tag[2] or "黑色", custom = false }
        end
    end
    if kind == "custom" or kind == "scroll" then
        local only = {}
        for i = 1, #out do
            if (out[i].custom == true) == (kind == "custom") then only[#only + 1] = out[i] end
        end
        return only
    end
    return out
end

function A.SetScrollTagText(id, text)
    id = tonumber(id)
    if not id then return false end
    text = text == nil and "" or tostring(text)
    if A.ScrollTagLength(text) > 2 and text ~= "AOE" then return false end
    local texts = ScrollTagState()
    texts[id] = text
    A.SyncScrollTags()
    A.Refresh()
    if YuiRefresh then YuiRefresh(true) end
    return true
end

function A.SetScrollTagColor(id, name)
    id = tonumber(id)
    if name == "白色" then name = "黑色" end
    if not id or type(name) ~= "string" or not SCROLL_TAG_COLOR[name] then return false end
    if not SCROLL_TAG[id] then return false end
    local _, _, colors = ScrollTagState()
    colors[id] = name
    A.SyncScrollTags()
    A.Refresh()
    if YuiRefresh then YuiRefresh(true) end
    return true
end

function A.AddScrollTagID(id)
    id = tonumber(id)
    if not id or id <= 0 or id ~= math.floor(id) then return false, "bad_id" end
    A.SyncScrollTags()
    if SCROLL_TAG[id] then return false, "exists" end
    local texts, custom, colors, removed = ScrollTagState()
    if SCROLL_TAG_BASE[id] and removed[id] then
        removed[id] = nil
        A.SyncScrollTags()
        A.Refresh()
        if YuiRefresh then YuiRefresh(true) end
        return true
    end
    table.insert(custom, 1, id)
    if type(texts[id]) ~= "string" then texts[id] = "" end
    A.SyncScrollTags()
    A.Refresh()
    if YuiRefresh then YuiRefresh(true) end
    return true
end

function A.RemoveScrollTagID(id)
    id = tonumber(id)
    if not id then return false end
    A.SyncScrollTags()
    local texts, custom, colors, removed = ScrollTagState()
    local found = false
    for i = 1, #custom do
        if tonumber(custom[i]) == id then table.remove(custom, i); found = true; break end
    end
    if not found and not SCROLL_TAG[id] then return false end
    if SCROLL_TAG_BASE[id] then removed[id] = true end
    texts[id] = nil
    colors[id] = nil
    A.SyncScrollTags()
    A.Refresh()
    if YuiRefresh then YuiRefresh(true) end
    return true
end

function A.ResetScrollTags()
    local a = DB()
    a.scrollTagText = nil
    a.scrollTagCustom = nil
    a.scrollTagColor = nil
    a.scrollTagRemoved = nil
    A.SyncScrollTags()
    A.Refresh()
    if YuiRefresh then YuiRefresh(true) end
end

local function MinPct()
    local v = tonumber(DB().min)
    if not v or v < 0 or v > 999 then v = 1 end
    return v
end

function A.On()
    return DB().on ~= false
end

function A.CoinOn()
    return DB().coin ~= false
end

function A.ScrollTagOn()
    return DB().scrollTag == true
end

function A.YuiOn()
    return DB().yui == true
end

function A.Scope()
    local s = DB().scope
    if s == "all" or s == "manual" then return s end
    return "spec"
end

local function YuiView()
    local Y = _G.YUI
    if type(Y) ~= "table" then return nil end
    local YB = Y.YBags
    if type(YB) ~= "table" then return nil end
    local V = YB.View
    if type(V) ~= "table" then return nil end
    return V, YB
end

function A.YuiBagOn()
    local V, YB = YuiView()
    if not V or not YB then return false end
    if YB.active == true or YB.pendingEnable then return true end
    if YB.conflict then return false end
    if YB.active ~= nil then return YB.active == true end
    if type(YB.IsEnabled) == "function" then
        local ok, v = pcall(YB.IsEnabled, YB)
        if ok then return v == true end
    end
    return false
end

local function NativeFrames()
    local out = {}
    local EF = _G.ContainerFrameUtil_EnumerateContainerFrames
    if type(EF) == "function" then
        pcall(function()
            for _, f in EF() do
                if type(f) == "table" then out[#out + 1] = f end
            end
        end)
        if #out > 0 then return out end
    end
    for _, nm in ipairs({ "ContainerFrameCombinedBags", "ContainerFrame1", "ContainerFrame2", "ContainerFrame3", "ContainerFrame4", "ContainerFrame5", "ContainerFrame6", "ContainerFrame7" }) do
        local f = _G[nm]
        if type(f) == "table" then out[#out + 1] = f end
    end
    return out
end

local function NativeOpen()
    for _, f in ipairs(NativeFrames()) do
        if type(f.IsShown) == "function" then
            local ok, shown = pcall(f.IsShown, f)
            if ok and shown then return true end
        end
    end
    return false
end

local nativeShown = setmetatable({}, { __mode = "k" })
local nativeOverlays = setmetatable({}, { __mode = "k" })
local nativeHookedFrames = setmetatable({}, { __mode = "k" })

local nativeWarmDeferred = false
local function NativeInCombat()
    return type(InCombatLockdown) == "function" and InCombatLockdown() == true
end

local function NativeLink(bag, slot)
    if not bag or not slot then return nil end
    local C = _G.C_Container
    if type(C) ~= "table" then return nil end
    if type(C.GetContainerItemLink) == "function" then
        local ok, l = pcall(C.GetContainerItemLink, bag, slot)
        if ok and type(l) == "string" and l ~= "" then return l end
    end
    if type(C.GetContainerItemInfo) == "function" then
        local ok, info = pcall(C.GetContainerItemInfo, bag, slot)
        if ok and type(info) == "table" and type(info.hyperlink) == "string" and info.hyperlink ~= "" then return info.hyperlink end
    end
    return nil
end

local function NativeOverlay(button)
    if type(button) ~= "table" or type(CreateFrame) ~= "function" then return nil end
    local o = nativeOverlays[button]
    if o then return o end
    if NativeInCombat() then
        nativeWarmDeferred = true
        return nil
    end
    local ok, frame = pcall(CreateFrame, "Frame", nil, button)
    if not ok or type(frame) ~= "table" then return nil end
    if type(frame.SetAllPoints) == "function" then pcall(frame.SetAllPoints, frame, button) end
    if type(frame.SetFrameLevel) == "function" and type(button.GetFrameLevel) == "function" then
        local okl, lv = pcall(button.GetFrameLevel, button)
        if okl then
            local okn, n = pcall(function() return lv + 3 end)
            if okn and type(n) == "number" then pcall(frame.SetFrameLevel, frame, n) end
        end
    end
    if type(frame.EnableMouse) == "function" then pcall(frame.EnableMouse, frame, false) end
    o = { button = button, frame = frame }
    pcall(frame.Hide, frame)
    nativeOverlays[button] = o
    return o
end

local function SyncNativeOverlay(button)
    local o = nativeOverlays[button]
    if not o then return end
    local on = o.arrowOn or o.coinOn or o.scrollOn
    if on then
        if type(o.frame.Show) == "function" then pcall(o.frame.Show, o.frame) end
    elseif type(o.frame.Hide) == "function" then
        pcall(o.frame.Hide, o.frame)
    end
end

function A.NativeFrame(button)
    local o = nativeOverlays[button]
    return o and o.frame or nil
end

local function NativeArrow(button)
    local o = NativeOverlay(button)
    if not o then return nil end
    if o.arrow then return o.arrow end
    if NativeInCombat() then
        nativeWarmDeferred = true
        return nil
    end
    if type(o.frame.CreateTexture) ~= "function" then return nil end
    local ok, tex = pcall(o.frame.CreateTexture, o.frame, nil, "OVERLAY")
    if not ok or type(tex) ~= "table" then return nil end
    if type(tex.SetTexture) == "function" then pcall(tex.SetTexture, tex, "Interface\\AddOns\\DungeonsForever\\Media\\Common\\ArrowUp") end
    if type(tex.SetPoint) == "function" then
        pcall(tex.SetPoint, tex, "BOTTOMLEFT", o.frame, "CENTER", 2, 2)
        pcall(tex.SetPoint, tex, "TOPRIGHT", o.frame, "TOPRIGHT", -2, -2)
    end
    if type(tex.Hide) == "function" then pcall(tex.Hide, tex) end
    o.arrow = tex
    return tex
end

local function NativeCoin(button)
    local o = NativeOverlay(button)
    if not o then return nil end
    if o.coin then return o.coin end
    if NativeInCombat() then
        nativeWarmDeferred = true
        return nil
    end
    if type(o.frame.CreateTexture) ~= "function" then return nil end
    local ok, tex = pcall(o.frame.CreateTexture, o.frame, nil, "OVERLAY", nil, 6)
    if not ok or type(tex) ~= "table" then return nil end
    if type(tex.SetTexture) == "function" then pcall(tex.SetTexture, tex, "Interface\\MoneyFrame\\UI-GoldIcon") end
    if type(tex.SetSize) == "function" then pcall(tex.SetSize, tex, 16, 16) end
    if type(tex.SetPoint) == "function" then pcall(tex.SetPoint, tex, "TOPLEFT", o.frame, "TOPLEFT", 2, -2) end
    if type(tex.Hide) == "function" then pcall(tex.Hide, tex) end
    o.coin = tex
    return tex
end

local function NativeCoinUpdate(button, show)
    local o = nativeOverlays[button]
    local tex = o and o.coin
    if not show and not tex then return end
    if show and not tex then
        tex = NativeCoin(button)
        if not tex then return end
        o = nativeOverlays[button]
    end
    if o then o.coinOn = show and true or false end
    if show then
        if type(tex.Show) == "function" then pcall(tex.Show, tex) end
    elseif type(tex.Hide) == "function" then
        pcall(tex.Hide, tex)
    end
    SyncNativeOverlay(button)
end

local function NativeScrollText(button)
    local o = NativeOverlay(button)
    if not o then return nil, nil end
    if o.scroll then return o.scroll, o.outlines end
    if NativeInCombat() then
        nativeWarmDeferred = true
        return nil, nil
    end
    if type(o.frame.CreateFontString) ~= "function" then return nil, nil end
    local outs = {}
    for i = 1, #SCROLL_OUTLINE_OFFSETS do
        local off = SCROLL_OUTLINE_OFFSETS[i]
        local ok2, g = pcall(o.frame.CreateFontString, o.frame, nil, "OVERLAY")
        if ok2 and type(g) == "table" then
            if type(g.SetFont) == "function" then pcall(g.SetFont, g, ns.FONT or "Fonts\\FRIZQT__.TTF", 12, "") end
            if type(g.SetPoint) == "function" then pcall(g.SetPoint, g, "TOP", o.frame, "TOP", off[1], -3 + off[2]) end
            if type(g.SetJustifyH) == "function" then pcall(g.SetJustifyH, g, "CENTER") end
            if type(g.SetWordWrap) == "function" then pcall(g.SetWordWrap, g, false) end
            if type(g.SetDrawLayer) == "function" then pcall(g.SetDrawLayer, g, "ARTWORK") end
            if type(g.Hide) == "function" then pcall(g.Hide, g) end
            outs[#outs + 1] = g
        end
    end
    local ok, f = pcall(o.frame.CreateFontString, o.frame, nil, "OVERLAY")
    if not ok or type(f) ~= "table" then
        for i = 1, #outs do if type(outs[i].Hide) == "function" then pcall(outs[i].Hide, outs[i]) end end
        return nil, nil
    end
    if type(f.SetFont) == "function" then pcall(f.SetFont, f, ns.FONT or "Fonts\\FRIZQT__.TTF", 12, "") end
    if type(f.SetPoint) == "function" then pcall(f.SetPoint, f, "TOP", o.frame, "TOP", 0, -3) end
    if type(f.SetJustifyH) == "function" then pcall(f.SetJustifyH, f, "CENTER") end
    if type(f.SetWordWrap) == "function" then pcall(f.SetWordWrap, f, false) end
    if type(f.Hide) == "function" then pcall(f.Hide, f) end
    o.scroll = f
    o.outlines = outs
    return f, outs
end

local function NativeScrollTextUpdate(button, tag)
    local o = nativeOverlays[button]
    if not tag or not A.ScrollTagOn() then
        if not o then return end
        o.scrollOn = false
        local fs = o.scroll
        local outs = o.outlines
        if fs and type(fs.Hide) == "function" then pcall(fs.Hide, fs) end
        if outs then for i = 1, #outs do if type(outs[i].Hide) == "function" then pcall(outs[i].Hide, outs[i]) end end end
        SyncNativeOverlay(button)
        return
    end
    local fs, outs = NativeScrollText(button)
    if not fs then return end
    o = nativeOverlays[button]
    pcall(fs.SetText, fs, tag[1])
    if type(fs.SetTextColor) == "function" then pcall(fs.SetTextColor, fs, _G.DF_NS.VisualComp.RGB(1, 1, 1)) end
    local c = SCROLL_TAG_COLOR[tag[2]] or SCROLL_TAG_COLOR["黑色"]
    if c and outs then
        for i = 1, #outs do
            local g = outs[i]
            pcall(g.SetText, g, tag[1])
            if type(g.SetTextColor) == "function" then pcall(g.SetTextColor, g, _G.DF_NS.VisualComp.RGB(c[1], c[2], c[3])) end
            if type(g.Show) == "function" then pcall(g.Show, g) end
        end
    end
    if type(fs.Show) == "function" then pcall(fs.Show, fs) end
    if o then o.scrollOn = true end
    SyncNativeOverlay(button)
end

local function NativeUpdate(button)
    local s = nativeShown[button]
    if not s then return end
    local link = s.link
    local id = type(link) == "string" and tonumber(string.match(link, "item:(%d+)")) or nil
    local up = false
    if id and A.On() then
        local ok, v = pcall(A.Want, id, link)
        up = ok and v == true
    end
    local rec = false
    if id and A.CoinOn() then
        local okc, vc = pcall(A.CoinWant, id, link)
        rec = okc and vc == true
    end
    NativeCoinUpdate(button, rec)
    local tag = id and SCROLL_TAG[id] or nil
    NativeScrollTextUpdate(button, tag)
    local o = nativeOverlays[button]
    if up then
        local tex = NativeArrow(button)
        if tex then
            if type(tex.Show) == "function" then pcall(tex.Show, tex) end
            o = nativeOverlays[button]
            if o then o.arrowOn = true end
        end
    elseif o then
        o.arrowOn = false
        if o.arrow and type(o.arrow.Hide) == "function" then pcall(o.arrow.Hide, o.arrow) end
    end
    SyncNativeOverlay(button)
end

local function NativePaint(button, link)
    if type(button) ~= "table" then return end
    local s = nativeShown[button]
    if not s then
        s = {}
        nativeShown[button] = s
    end
    s.link = link
    NativeUpdate(button)
end

local function NativePaintFrame(frame)
    if type(frame) ~= "table" then return end
    local function One(btn)
        if type(btn) ~= "table" then return end
        local bag, slot
        if type(btn.GetBagID) == "function" then
            local ok, v = pcall(btn.GetBagID, btn)
            if ok then bag = v end
        end
        if not bag and type(btn.GetParent) == "function" then
            local ok, p = pcall(btn.GetParent, btn)
            if ok and type(p) == "table" and type(p.GetID) == "function" then
                local ok2, v = pcall(p.GetID, p)
                if ok2 then bag = v end
            end
        end
        if type(btn.GetID) == "function" then
            local ok, v = pcall(btn.GetID, btn)
            if ok then slot = v end
        end
        NativePaint(btn, NativeLink(bag, slot))
    end
    if type(frame.EnumerateValidItems) == "function" then
        pcall(function()
            for _, btn in frame:EnumerateValidItems() do One(btn) end
        end)
        return
    end
    local items = type(frame.Items) == "table" and frame.Items or {}
    for _, btn in ipairs(items) do
        if type(btn) == "table" then One(btn) end
    end
end

local function NativeScan()
    for _, f in ipairs(NativeFrames()) do
        if type(f.IsShown) == "function" then
            local ok, shown = pcall(f.IsShown, f)
            if ok and shown then NativePaintFrame(f) end
        end
    end
end

local function NativeRepaint()
    for btn in pairs(nativeShown) do NativeUpdate(btn) end
end

local function NativeRefresh()
    if nativeRefreshing then return end
    nativeRefreshing = true
    pcall(NativeScan)
    pcall(NativeRepaint)
    nativeRefreshing = false
end

local function HookNativeFrame(frame)
    if type(frame) ~= "table" then return false end
    if nativeHookedFrames[frame] then return true end
    if type(frame.UpdateItems) ~= "function" or type(hooksecurefunc) ~= "function" then return false end
    local ok = pcall(hooksecurefunc, frame, "UpdateItems", function(self)
        if self ~= nil then NativePaintFrame(self) end
    end)
    if ok then nativeHookedFrames[frame] = true end
    return ok
end

function A.HookNative()
    local any = false
    if HookNativeFrame(_G.ContainerFrameCombinedBags) then any = true end
    local i = 1
    while _G["ContainerFrame" .. i] do
        if HookNativeFrame(_G["ContainerFrame" .. i]) then any = true end
        i = i + 1
    end
    return any
end

local function CacheGen()
    local BG = ns.BisModule
    local specKey = ""
    if BG and BG.DetectSpec then
        local ok, s = pcall(BG.DetectSpec)
        if ok and s ~= nil then specKey = tostring(s) end
    end
    local lv = 0
    if type(UnitLevel) == "function" then
        local ok, v = pcall(UnitLevel, "player")
        if ok and type(v) == "number" then lv = v end
    end
    return table.concat({
        A.Scope(),
        tostring(BG and BG.cls or ""),
        tostring(BG and BG.tspec or ""),
        tostring(BG and BG.spec or ""),
        tostring(BG and BG.wGen or 0),
        specKey,
        tostring(lv),
        tostring(A.On()),
    }, "|")
end

local function ResetCache()
    cache = {}
    queued = {}
    cacheGen = nil
end

local function IsBagOpen()
    local V, YB = YuiView()
    if V then
        if YB.bankOpen or YB.guildOpen then return true end
        if type(V.windows) == "table" then
            for _, w in pairs(V.windows) do
                if type(w) == "table" and type(w.root) == "table" and type(w.root.IsShown) == "function" then
                    local ok, shown = pcall(w.root.IsShown, w.root)
                    if ok and shown then return true end
                end
            end
        end
    end
    if NativeOpen() then return true end
    local B = _G.Baganator
    local api = type(B) == "table" and B.API or nil
    if type(api) == "table" and type(api.GetAllFrames) == "function" then
        local ok, frames = pcall(api.GetAllFrames)
        if ok and type(frames) == "table" then
            for _, f in pairs(frames) do
                if type(f) == "table" and f.IsShown and f:IsShown() then return true end
            end
        end
    end
    for _, nm in ipairs({ "BaganatorPanel", "Baganator_BagsPanel", "ContainerFrameCombinedBags" }) do
        local f = _G[nm]
        if type(f) == "table" and f.IsShown and f:IsShown() then return true end
    end
    return false
end

local function BtnRefresh()
    local B = _G.Baganator
    if type(B) ~= "table" or type(B.API) ~= "table" then return end
    local fn = B.API.RequestItemButtonsRefresh
    if type(fn) ~= "function" then return end
    local R = B.Constants and B.Constants.RefreshReason
    local reason = R and R.ItemWidgets
    pcall(fn, reason and { reason } or nil)
end

function A.Refresh()
    A.SyncScrollTags()
    ResetCache()
    ResetCoinCache()
    A.HookYui()
    A.HookNative()
    local ok, open = pcall(IsBagOpen)
    if ok and open then
        NativeRefresh()
        BtnRefresh()
        YuiRefresh()
        if Pump then Pump() end
    end
end

function A.Revalidate()
    if cooling then return end
    cooling = true
    if C_Timer and C_Timer.After then
        C_Timer.After(0.2, function()
            cooling = false
            local gen = CacheGen()
            if gen ~= cacheGen then ResetCache(); cacheGen = gen end
            ResetCoinCache()
            A.HookYui()
            A.HookNative()
            local ok, open = pcall(IsBagOpen)
            if ok and open then
                NativeRefresh()
                BtnRefresh()
                YuiRefresh()
                if Pump then Pump() end
            end
        end)
    else
        cooling = false
        local gen = CacheGen()
        if gen ~= cacheGen then ResetCache(); cacheGen = gen end
        ResetCoinCache()
        A.HookYui()
        A.HookNative()
        local ok, open = pcall(IsBagOpen)
        if ok and open then
            NativeRefresh()
            BtnRefresh()
            YuiRefresh()
            if Pump then Pump() end
        end
    end
end

function A.SetOn(v)
    DB().on = v and true or false
    A.Refresh()
end

function A.SetCoin(v)
    DB().coin = v and true or false
    ResetCoinCache()
    A.Refresh()
    if YuiRefresh then YuiRefresh(true) end
end

function A.SetScrollTag(v)
    DB().scrollTag = v and true or false
    A.Refresh()
    if YuiRefresh then YuiRefresh(true) end
end

function A.SetYui(v)
    DB().yui = v and true or false
    A.HookYui()
    A.Refresh()
    if not A.YuiOn() then YuiRefresh(true) end
end

function A.CycleScope()
    local s = A.Scope()
    DB().scope = (s == "spec" and "manual") or (s == "manual" and "all") or "spec"
    A.Refresh()
    return DB().scope
end

function A.Decide(id, link)
    local BG = ns.BisModule
    if not (BG and BG.ScoreVsBisAll) then return nil end
    if BG.CanEquip and not BG.CanEquip(id) then return false end
    local rows = BG.ScoreVsBisAll(id, link)
    if type(rows) ~= "table" or #rows == 0 then return false end
    local scope = A.Scope()
    local pick
    if scope == "all" then
        for i = 1, #rows do
            local r = rows[i]
            if type(r.pct) == "number" and not r.low and (not pick or r.pct > pick.pct) then pick = r end
        end
    else
        local want
        if scope == "manual" then
            want = BG.tspec
        else
            want = BG.DetectSpec and BG.DetectSpec() or nil
        end
        if want then
            for i = 1, #rows do
                if rows[i].key == want then pick = rows[i] break end
            end
        end
        if not pick then return false end
    end
    if not pick or pick.low or type(pick.pct) ~= "number" then return false end
    return pick.pct >= MinPct()
end

local function KeyOf(id, link)
    if type(link) == "string" and link ~= "" then return link end
    if type(id) == "number" then return "item:" .. tostring(id) end
    if type(id) == "string" then
        local n = tonumber(id)
        if n then return "item:" .. tostring(n) end
        if id ~= "" then return id end
    end
    return nil
end

local function Eval(key)
    local id = tonumber(string.match(key or "", "item:(%d+)"))
    if not id then return false end
    local link = key
    if type(key) == "string" and key:match("^item:%d+$") then link = nil end
    local inst = C_Item and C_Item.GetItemInfoInstant
    if type(inst) == "function" then
        local ok, _, _, _, _, _, clsID = pcall(inst, id)
        if ok and type(clsID) == "number" and clsID ~= 2 and clsID ~= 4 then return false end
    end
    local BG = ns.BisModule
    if not (BG and BG.ScoreVsBisAll) then return false end
    local prev = BG.scanBudget
    BG.scanBudget = 2
    local ok, res = pcall(A.Decide, id, link)
    BG.scanBudget = prev
    if not ok then return false end
    return res and true or false
end

Pump = function()
    if pumping then return end
    pumping = true
    local function step()
        local n = 0
        for key in pairs(queued) do
            queued[key] = nil
            local ok, v = pcall(Eval, key)
            cache[key] = (ok and v) and true or false
            n = n + 1
            if n >= 20 then break end
        end
        if next(queued) then
            if C_Timer and C_Timer.After then
                C_Timer.After(0, step)
            else
                step()
            end
        else
            pumping = false
            NativeRefresh()
            BtnRefresh()
            YuiRefresh()
        end
    end
    if C_Timer and C_Timer.After then
        C_Timer.After(0, step)
    else
        step()
    end
end

function A.Want(id, link)
    if not A.On() then return false end
    local key = KeyOf(id, link)
    if not key then return false end
    local v = cache[key]
    if v ~= nil then return v end
    if not queued[key] then
        queued[key] = true
        if Pump then Pump() end
        v = cache[key]
        if v ~= nil then return v end
    end
    return false
end

local function Should(_, details)
    if not A.On() then return false end
    local link = type(details) == "table" and details.itemLink or nil
    if type(link) ~= "string" then return false end
    return A.Want(nil, link)
end

local function CoinCfgStamp()
    local TL = ns.TipLines
    local cfg = TL and type(TL.TipCfg) == "function" and TL.TipCfg() or nil
    return (cfg and cfg.global and "1" or "0") .. (cfg and cfg.vendorRec and "1" or "0")
end

local function HookCoinPrices()
    if coinHooked then return end
    local api = type(ns.ProfAPI) == "table" and ns.ProfAPI or nil
    if not api or type(api.OnPricesChanged) ~= "function" then return end
    coinHooked = true
    local ok = pcall(api.OnPricesChanged, function()
        ResetCoinCache()
        if A.CoinOn() then A.Revalidate() end
    end)
    if not ok then coinHooked = false end
end

function A.CoinWant(id, link)
    if not A.CoinOn() then return false end
    if type(id) ~= "number" then
        id = type(link) == "string" and tonumber(string.match(link, "item:(%d+)")) or nil
    end
    if not id then return false end
    if SCROLL_TAG[id] then return false end
    local stamp = CoinCfgStamp()
    if stamp ~= coinCfgStamp then
        coinCfgStamp = stamp
        ResetCoinCache()
    end
    local v = coinCache[id]
    if v ~= nil then return v end
    local TL = ns.TipLines
    if not (TL and type(TL.VendorRec) == "function") then return false end
    local ok, res = pcall(TL.VendorRec, id)
    v = (ok and res == true) and true or false
    coinCache[id] = v
    HookCoinPrices()
    return v
end

local function YuiStrip(text)
    if type(text) ~= "string" then return "" end
    return (text:gsub("|A:bags%-greenarrow:[^|]*|a", ""))
end

local function YuiText(style, base, arrowBudget)
    local badges = type(style) == "table" and style.badges or nil
    local levelStyle = badges and badges.level
    local upgradeStyle = badges and badges.upgrade
    if (levelStyle and levelStyle.enabled == false) or upgradeStyle then
        return base, true
    end
    local budget = tonumber(arrowBudget)
    if budget then
        local Y = _G.YUI
        local YB = type(Y) == "table" and Y.YBags or nil
        local App = type(YB) == "table" and YB.Appearance or nil
        local width = 0
        if type(App) == "table" and type(App.TextWidth) == "function" then
            local ok, v = pcall(App.TextWidth, App, base, "level", style)
            if ok and type(v) == "number" then width = v end
        end
        local maxSize = type(style) == "table" and tonumber(style.arrow) or 12
        local size = math.min(maxSize, math.floor(budget - 2 - width))
        if size >= 6 then
            return base .. string.format("|A:bags-greenarrow:%d:%d:0:1|a", size, size), false
        end
        return base, false
    end
    return "|A:bags-greenarrow:0:0:2:2|a" .. base, false
end

local function YuiCombat()
    local Y = _G.YUI
    local api = type(Y) == "table" and Y.API and Y.API.Bags
    if type(api) == "table" and type(api.InCombat) == "function" then
        local ok, v = pcall(api.InCombat)
        if ok then return v == true end
    end
    return type(InCombatLockdown) == "function" and InCombatLockdown() == true
end

local function YuiBadgeShift(button, on)
    local badge = type(button) == "table" and button.badge or nil
    if type(badge) ~= "table" then return end
    if YuiCombat() then
        yuiRefreshPending = true
        return
    end
    local moved = yuiBadgeMoved[button]
    if on then
        if type(badge.GetPoint) ~= "function" or type(badge.SetPoint) ~= "function" then return end
        local ok, p, rel, relPoint, x, y = pcall(badge.GetPoint, badge, 1)
        if not ok then return end
        if moved then
            if p == "TOPLEFT" and x == 18 and y == moved.y then return end
            if p == "TOPLEFT" and (rel == (moved.rel or button) or rel == button) and type(y) == "number" then
                if type(badge.ClearAllPoints) == "function" then pcall(badge.ClearAllPoints, badge) end
                pcall(badge.SetPoint, badge, "TOPLEFT", moved.rel or button, moved.relPoint or "TOPLEFT", 18, y)
                return
            end
            yuiBadgeMoved[button] = nil
            moved = nil
        end
        if p ~= "TOPLEFT" or (rel ~= button and rel ~= nil) then return end
        if type(x) ~= "number" or type(y) ~= "number" or x > 2 or y < -2 then return end
        yuiBadgeMoved[button] = { rel = rel, relPoint = relPoint, x = x, y = y }
        if type(badge.ClearAllPoints) == "function" then pcall(badge.ClearAllPoints, badge) end
        pcall(badge.SetPoint, badge, "TOPLEFT", rel or button, relPoint or "TOPLEFT", 18, y)
        return
    end
    if not moved then return end
    yuiBadgeMoved[button] = nil
    local ok, p, rel, relPoint, x, y = pcall(badge.GetPoint, badge, 1)
    if ok and p == "TOPLEFT" and x == 18 and y == moved.y and (rel == (moved.rel or button) or rel == button) then
        if type(badge.ClearAllPoints) == "function" then pcall(badge.ClearAllPoints, badge) end
        pcall(badge.SetPoint, badge, "TOPLEFT", moved.rel or button, moved.relPoint or "TOPLEFT", moved.x, moved.y)
    end
end

local function YuiCoin(button, id, link)
    if type(button) ~= "table" then return end
    local show = false
    if A.CoinOn() and id then
        local ok, v = pcall(A.CoinWant, id, link)
        show = ok and v == true
    end
    NativeCoinUpdate(button, show)
    YuiBadgeShift(button, show)
end

local function YuiBadge(self, orig, button, w, data, item, slotSize)
    if type(data) ~= "table" then return orig(self, button, w, data, item, slotSize) end
    local on = A.YuiOn() and A.On()
    local prev = data.__dfYuiMode
    if on then
        if prev ~= 1 then
            data.levelText = nil
            data.__dfYuiMode = 1
        end
    elseif prev == 1 then
        data.levelText = nil
        data.__dfYuiMode = nil
    end
    local text = orig(self, button, w, data, item, slotSize)
    local id = type(item) == "table" and tonumber(item.itemID) or nil
    local link = type(item) == "table" and type(item.link) == "string" and item.link ~= "" and item.link or nil
    if not id and link then id = tonumber(string.match(link, "item:(%d+)")) end
    YuiCoin(button, id, link)
    local tag = id and SCROLL_TAG[id] or nil
    NativeScrollTextUpdate(button, tag)
    if not on then return text end
    local base = YuiStrip(text)
    local up = false
    if data.upgradeSlot and id then
        local ok, v = pcall(A.Want, id, link)
        up = ok and v == true
    end
    local show = false
    local out = base
    if up then
        local ok, t, s = pcall(YuiText, data.textStyle, base, data.arrowBudget)
        if ok then
            out = t
            show = s == true
        end
    end
    data.showUpgrade = show
    data.levelText = out
    if show and YuiCombat() then yuiRefreshPending = true end
    return out
end

function A.HookYui()
    local V = YuiView()
    if not V then return false end
    if yuiView == V and yuiWrapper and V.ItemBadgeText == yuiWrapper then return true end
    local orig = V.ItemBadgeText
    if type(orig) ~= "function" then return false end
    if orig == yuiWrapper then
        yuiView = V
        return true
    end
    yuiView = V
    yuiWrapper = function(self, button, w, data, item, slotSize)
        return YuiBadge(self, orig, button, w, data, item, slotSize)
    end
    V.ItemBadgeText = yuiWrapper
    return true
end

YuiRefresh = function(force)
    if not force and not A.YuiOn() and not A.CoinOn() and not A.ScrollTagOn() then return end
    if yuiRefreshing then return end
    if YuiCombat() then
        yuiRefreshPending = true
        return
    end
    local V = yuiView
    if not V then return end
    local fn = V.RefreshItemText
    if type(fn) ~= "function" then return end
    yuiRefreshing = true
    pcall(fn, V)
    yuiRefreshing = false
end

local function CoinShould(_, details)
    if not A.CoinOn() then return false end
    local link = type(details) == "table" and details.itemLink or nil
    if type(link) ~= "string" then return false end
    return A.CoinWant(nil, link)
end

local function CoinInit(itemButton)
    local tex = itemButton:CreateTexture(nil, "OVERLAY")
    tex:SetTexture("Interface\\MoneyFrame\\UI-GoldIcon")
    tex:SetSize(16, 16)
    return tex
end

function A.Register()
    local B = _G.Baganator
    if type(B) ~= "table" or type(B.API) ~= "table" then return false end
    local fn = B.API.RegisterCornerWidget
    if type(fn) ~= "function" then return false end
    local any = false
    if not A.registered then
        local ok = pcall(fn, L["背包提升箭头"], "dfbis", Should, function(itemButton)
            local tex = itemButton:CreateTexture(nil, "OVERLAY")
            tex:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\ArrowUp")
            tex:SetSize(16, 16)
            return tex
        end, { corner = "top_right", priority = 1 })
        if ok then A.registered = true; any = true end
    else
        any = true
    end
    if not A.coinRegistered then
        local ok = pcall(fn, L["推荐直接卖商人"], "dfcoin", CoinShould, CoinInit, { corner = "top_left", priority = 1 })
        if ok then A.coinRegistered = true; any = true end
    else
        any = true
    end
    return any
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("BAG_UPDATE_DELAYED")
ev:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
ev:RegisterEvent("PLAYER_LEVEL_UP")
ev:RegisterEvent("TRAIT_CONFIG_UPDATED")
ev:RegisterEvent("TRAIT_CONFIG_CREATED")
ev:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
ev:RegisterEvent("PLAYER_TALENT_UPDATE")
ev:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
ev:RegisterEvent("CHARACTER_POINTS_CHANGED")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        A.HookYui()
        A.HookNative()
        return
    end
    if event == "PLAYER_REGEN_ENABLED" then
        if yuiRefreshPending then
            yuiRefreshPending = false
            YuiRefresh(true)
        end
        if nativeWarmDeferred then
            nativeWarmDeferred = false
            NativeRefresh()
        end
        return
    end
    if event ~= "BAG_UPDATE_DELAYED" and event ~= "PLAYER_EQUIPMENT_CHANGED" then
        local BG = ns.BisModule
        if BG and BG.InvalidateSpec then BG.InvalidateSpec() end
    end
    A.Revalidate()
end)

local boot = CreateFrame("Frame")
boot:RegisterEvent("PLAYER_LOGIN")
boot:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    local hooked = A.HookYui()
    local native = A.HookNative()
    if A.Register() or hooked or native then
        A.Refresh()
    elseif C_Timer and C_Timer.After then
        C_Timer.After(5, function()
            local again = A.HookYui()
            local againNative = A.HookNative()
            if A.Register() or again or againNative then A.Refresh() end
        end)
    end
end)

local hooked = A.HookYui()
local native = A.HookNative()
if A.Register() or hooked or native then A.Revalidate() end

A.SyncScrollTags()

if ns.OnItemData then
    ns.OnItemData(function() A.Revalidate() end)
end
