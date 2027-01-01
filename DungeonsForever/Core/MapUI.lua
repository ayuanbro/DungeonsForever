local _, ns = ...
if type(ns) ~= "table" then return end

local Host = ns.ProfHost
if type(Host) ~= "table" then return end

local L = ns.L
local DG = Host.DG
local U = Host.U
local function MakeFS(parent, size, color, justify)
    if Host.MakeFS then
        local ok, fs = pcall(Host.MakeFS, parent, size, color, justify)
        if ok and fs then return fs end
    end
    local fs = parent:CreateFontString(nil, "OVERLAY")
    local path = ns.FONT or STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
    local flags = "OUTLINE"
    if ns.hui and ns.hui.FontFlags then
        local ok, f = pcall(ns.hui.FontFlags, "OUTLINE")
        if ok and type(f) == "string" then flags = f end
    end
    fs:SetFont(path, size or 12, flags)
    if color then fs:SetTextColor(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3], color[4] or 1)) end
    if justify then fs:SetJustifyH(justify) end
    return fs
end
local Unpack = Host.Unpack
local C_GREY = Host.C_GREY
local C_GOLD = Host.C_GOLD
local C_TEXT = Host.C_TEXT

local function FPath(fs)
    if not (fs and fs.GetFont) then return ns.FONT or STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF" end
    local ok, p = pcall(fs.GetFont, fs)
    if ok and type(p) == "string" and #p > 0 then return p end
    return ns.FONT or STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
end

local function FFlags(fs, dflt)
    if not (fs and fs.GetFont) then return dflt end
    local ok, _, _, fl = pcall(fs.GetFont, fs)
    if ok and type(fl) == "string" and #fl > 0 then return fl end
    return dflt
end

local M = {}
ns.MapModule = M

M.hideOtherPins = false
M.hideSelf = false

local ZM = { k = 1, x = 0, y = 0, min = 1, max = 3 }
ns.MapZoom = ZM

function ZM.Reset()
    ZM.k, ZM.x, ZM.y = 1, 0, 0
end

function ZM.Limits(bw, bh)
    local k = ZM.k
    return math.max(0, (bw * k - bw) / 2), math.max(0, (bh * k - bh) / 2)
end

function ZM.ClampTo(lx, ly)
    if ZM.x > lx then ZM.x = lx elseif ZM.x < -lx then ZM.x = -lx end
    if ZM.y > ly then ZM.y = ly elseif ZM.y < -ly then ZM.y = -ly end
    if ZM.k <= ZM.min then ZM.x, ZM.y = 0, 0 end
end

function M.PinScale()
    local z = ZM.k
    if not z or z <= 1 then return 1 end
    return 1 + (z - 1) * 0.55
end

function M.PinArt(bt, s)
    if not bt then return end
    local size = (M.PIN_SIZE or 48) * s
    if bt.entry then bt.entry:SetSize(size * 0.62, size * 0.62) end
    if bt.__glow then bt.__glow:SetSize(size * M.PIN_GLOW_K, size * M.PIN_GLOW_K) end
    if bt.__ring then bt.__ring:SetSize(size * M.PIN_RING_K, size * M.PIN_RING_K) end
    if bt.__av then bt.__av:SetSize(size * 0.5625, size * 0.5625) end
end

function M.PinPoint(bt, p, cw, ch)
    if not bt then return end
    if type(cw) ~= "number" or type(ch) ~= "number" or cw <= 0 or ch <= 0 then
        if bt.Hide then bt:Hide() end
        return
    end
    local s = M.PinScale()
    bt:SetScale(1)
    bt:SetSize((M.PIN_SIZE or 48) * s, (M.PIN_SIZE or 48) * s)
    bt:ClearAllPoints()
    bt:SetPoint("CENTER", bt:GetParent(), "TOPLEFT", (p.left / 100) * cw, -(p.top / 100) * ch)
    M.PinArt(bt, s)
end

local function cursorUI()
    local x, y = GetCursorPosition()
    local s = 1
    if UIParent and UIParent.GetEffectiveScale then
        s = UIParent:GetEffectiveScale() or 1
    end
    if not s or s <= 0 then s = 1 end
    return x / s, y / s
end

local function localPos(host)
    if not (host and host.GetLeft) then return nil end
    local l, t = host:GetLeft(), host:GetTop()
    if not (l and t) then return nil end
    local us = 1
    if UIParent and UIParent.GetEffectiveScale then
        us = UIParent:GetEffectiveScale() or 1
    end
    if not us or us <= 0 then us = 1 end
    local hs = us
    if host.GetEffectiveScale then
        hs = host:GetEffectiveScale() or us
    end
    if not hs or hs <= 0 then hs = us end
    local x, y = GetCursorPosition()
    x, y = x / us, y / us
    local k = us / hs
    return (x - l) * k, (t - y) * k
end
local function dragUpdate(self)
    local frame = M.frame
    if not (frame and frame.baseW and frame.baseH) then return end
    if type(IsMouseButtonDown) == "function" and not IsMouseButtonDown("LeftButton") then
        self.__lx, self.__ly = nil, nil
        self:SetScript("OnUpdate", nil)
        M.SetHoverMouse(frame.route, true)
        return
    end
    local x, y = cursorUI()
    local lx = self.__lx or x
    local ly = self.__ly or y
    self.__lx, self.__ly = x, y
    local dx, dy = x - lx, y - ly
    if dx == 0 and dy == 0 then return end
    local mx, my = ZM.Limits(frame.baseW, frame.baseH)
    ZM.x, ZM.y = ZM.x + dx, ZM.y + dy
    ZM.ClampTo(mx, my)
    M.PanSync()
end

function M.ZoomAt(factor)
    local frame = M.frame
    local art = frame and frame.canvas
    local clip = frame and frame.clip
    if not (art and clip and frame.baseW and frame.baseH) then return end
    local old = ZM.k
    local nk = old * factor
    if nk < ZM.min then nk = ZM.min end
    if nk > ZM.max then nk = ZM.max end
    if nk == old then return end
    local left, top = art:GetLeft(), art:GetTop()
    local w, h = art:GetWidth(), art:GetHeight()
    local vl, vt = clip:GetLeft(), clip:GetTop()
    if not (left and top and vl and vt and w and h) or w <= 0 or h <= 0 then return end
    local bw, bh = frame.baseW, frame.baseH
    local cx, cy = cursorUI()
    local u = math.max(0, math.min(1, (cx - left) / w))
    local v = math.max(0, math.min(1, (top - cy) / h))
    local k = nk / old
    local nw, nh = w * k, h * k
    local nleft, ntop = cx - u * nw, cy + v * nh
    ZM.k = nk
    ZM.x = (nleft + nw / 2) - (vl + bw / 2)
    ZM.y = (ntop - nh / 2) - (vt - bh / 2)
    local mx, my = ZM.Limits(bw, bh)
    ZM.ClampTo(mx, my)
    M.ZoomSync()
end

function M.ZoomWheel(delta)
    local frame = M.frame
    if not (frame and frame.baseW) then return end
    if M.curId == nil and not M.curD then return end
    M.ZoomAt((delta > 0) and 1.15 or (1 / 1.15))
end

function M.PanSync()
    local frame = M.frame
    local art = frame and frame.canvas
    local clip = frame and frame.clip
    if not (art and clip) then return end
    art:ClearAllPoints()
    art:SetPoint("CENTER", clip, "CENTER", ZM.x, ZM.y)
end

function M.ZoomSync()
    local frame = M.frame
    if not (frame and frame.clip) then return end
    if not (frame.baseW and frame.baseH) then return end
    M.Paint(M.curD)
end

function M.BeginDrag(host)
    local frame = M.frame
    if frame and host == frame.route then
        M.SetHoverMouse(host, false)
        local hit = frame.mapHit
        if hit then
            hit.__lx, hit.__ly = cursorUI()
            hit:SetScript("OnUpdate", dragUpdate)
        end
        return
    end
    local W = ns.MapWorldModule
    local v = W and W.view
    if v and host == v.route and W.BeginDrag then W.BeginDrag() end
end

M.COLS, M.ROWS = 4, 3
M.TILE = 256
M.ART_W, M.ART_H = 1002, 668
M.OVL_W, M.OVL_H = 1024, 768
M.N = M.COLS * M.ROWS

M.FRAME_W = Host.CONTENT_W - Host.PAGE_INSET * 2
M.FRAME_H = Host.CONTENT_H - DG.GUTTER - Host.PAGE_INSET - DG.GUIDE_TOP_Y

M.HDR_CARD_H = 50
M.HDR_GAP = 8
M.SIDE_GAP = 8
M.MAP_H = M.FRAME_H - M.HDR_CARD_H - M.HDR_GAP
M.MAP_W = math.floor(M.MAP_H * M.ART_W / M.ART_H)
M.SIDE_W = M.FRAME_W - M.MAP_W - M.SIDE_GAP
M.SIDE_PAD = 8

M.MAX_LAYERS = 10
M.LAYER_W, M.LAYER_GAP = 66, 8
M.BAR_H = 24
M.FLOOR_INSET = 6
M.PIN_BTN_W, M.PIN_BTN_MIN, M.PIN_BTN_GAP = 72, 64, 8

M.BOSS_MODEL_W = 260
M.BOSS_MODEL_H = DG.HERO_H - 8

M.MAX_PINS = 48
M.LOGO_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Brand\\DungeonsForever.blp"
M.LOGO_SIZE = 20
M.LOGO_LIFT = 0
M.PIN_BOSS_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Pins\\BossSkull"
M.PIN_QUEST_DISC_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc"
M.PIN_QUEST_SYM = {
    done = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark",
    ready = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkTurnIn",
    active = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk",
    avail = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkExcl",
    todo = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkExcl",
    lv = "Interface\\AddOns\\DungeonsForever\\Media\\Pins\\QuestSymLock",
    locked = "Interface\\AddOns\\DungeonsForever\\Media\\Pins\\QuestSymLock",
    pre = "Interface\\AddOns\\DungeonsForever\\Media\\Pins\\QuestSymPre",
}
M.PIN_QUEST_DISC = {
    done = DG.Q_OV_DONE, ready = DG.Q_OV_READY, active = DG.Q_OV_ACT,
    avail = DG.Q_OV_TODO, todo = DG.Q_OV_TODO, lv = DG.Q_OV_TODO,
    locked = DG.Q_OV_TODO, pre = DG.Q_OV_TODO,
}
M.PIN_WORLD_RIM_RGB = { 0.96, 0.77, 0.20 }
M.PIN_WORLD_DISC = {
    avail = { 0.23, 0.06, 0.05 }, pre = { 0.23, 0.06, 0.05 },
    locked = { 0.23, 0.06, 0.05 }, todo = { 0.23, 0.06, 0.05 },
    done = { 0.23, 0.06, 0.05 }, ready = { 0.23, 0.06, 0.05 },
    active = { 0.23, 0.06, 0.05 }, lv = { 0.23, 0.06, 0.05 },
}
M.PIN_WORLD_INK = {
    avail = { 0.90, 0.72, 0.19 }, pre = { 0.90, 0.72, 0.19 },
    locked = { 0.60, 0.60, 0.60 }, todo = { 0.60, 0.60, 0.60 },
    done = { 0.90, 0.72, 0.19 }, ready = { 0.90, 0.72, 0.19 },
    active = { 0.90, 0.72, 0.19 }, lv = { 0.60, 0.60, 0.60 },
}
M.PIN_WORLD_SYM = {
    avail = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkExcl",
    pre = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkExcl",
    locked = "Interface\\AddOns\\DungeonsForever\\Media\\Pins\\QuestSymLock",
    todo = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkExcl",
    done = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark",
    ready = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkTurnIn",
    active = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk",
    lv = "Interface\\AddOns\\DungeonsForever\\Media\\Pins\\QuestSymLock",
}
M.PIN_QUEST_RIM_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Pins\\QuestRim"
M.PIN_QUEST_RIM_RGB = { 0.91, 0.73, 0.19 }
M.PIN_QUEST_SIZE = 18
M.PIN_DOOR_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Pins\\MapDoor"
M.PIN_NOTE_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Pins\\NotePin"
M.PIN_STAIR_UP_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Pins\\StairsUp"
M.PIN_STAIR_DN_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Pins\\StairsDown"
M.PIN_GLOW_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Pins\\PinGlow"
M.PIN_GLOW_K = 2.1
M.PIN_GLOW_GAIN = 0.85
M.PIN_RING_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Pins\\PinRing"
M.PIN_RING_K = 2.5
M.PIN_RING_RGB = { 1.00, 0.78, 0.22 }
M.PIN_HL_RING_RGB = { 0x46 / 255, 0xbf / 255, 0x72 / 255 }
M.PIN_RING_SECS = 6
M.PIN_LINK_TOL = 2.5
M.PIN_SIZE = 48
M.PIN_MIN = 27
M.NOTE_SIZE = 21
M.STAIR_SIZE = 26
M.ROUTE_STEP, M.ROUTE_DOT, M.ROUTE_DOT_EDGE = 1.6, 4.2, 8.0
M.ROUTE_THIN_DOT, M.ROUTE_THIN_EDGE = 2.6, 5.0
M.ROUTE_FINE_DOT, M.ROUTE_FINE_EDGE = 1.8, 3.6
M.ROUTE_DASH_ON, M.ROUTE_DASH_OFF = 13, 9
M.ROUTE_DOT_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\textures\\route_dot"
M.MAX_ROUTE_DOTS = 2400
M.HIT_STEP, M.HIT_SIZE = 16, 24
M.HOVER_GUARD = 26
M.HOVER_PIN_R = 56
M.ROUTE_PALETTES = {
    { id = "rainbow", stops = {
        { 0.00, 0.961, 0.278, 0.227 },
        { 0.20, 0.961, 0.541, 0.180 },
        { 0.42, 0.961, 0.784, 0.259 },
        { 0.62, 0.494, 0.839, 0.294 },
        { 0.82, 0.247, 0.788, 0.757 },
        { 1.00, 0.290, 0.616, 0.961 },
    } },
    { id = "sunset", stops = {
        { 0.00, 0.961, 0.263, 0.608 },
        { 0.20, 0.961, 0.376, 0.290 },
        { 0.42, 0.961, 0.604, 0.180 },
        { 0.62, 0.961, 0.784, 0.259 },
        { 0.82, 0.961, 0.878, 0.353 },
        { 1.00, 1.000, 0.941, 0.627 },
    } },
    { id = "lime", stops = {
        { 0.00, 0.208, 0.910, 0.847 },
        { 0.20, 0.294, 0.878, 0.478 },
        { 0.42, 0.659, 0.910, 0.294 },
        { 0.62, 0.941, 0.894, 0.235 },
        { 0.82, 0.961, 0.725, 0.235 },
        { 1.00, 0.961, 0.522, 0.212 },
    } },
    { id = "nebula", stops = {
        { 0.00, 0.247, 0.627, 0.961 },
        { 0.20, 0.353, 0.424, 0.941 },
        { 0.42, 0.541, 0.333, 0.941 },
        { 0.62, 0.761, 0.302, 0.941 },
        { 0.82, 0.941, 0.310, 0.753 },
        { 1.00, 0.961, 0.478, 0.784 },
    } },
    { id = "aurora", stops = {
        { 0.00, 0.208, 0.878, 0.690 },
        { 0.20, 0.247, 0.714, 0.941 },
        { 0.42, 0.416, 0.435, 0.961 },
        { 0.62, 0.655, 0.361, 0.941 },
        { 0.82, 0.882, 0.361, 0.839 },
        { 1.00, 0.961, 0.545, 0.753 },
    } },
}
M.routePalette = "sunset"
local __dbDungeon = DungeonsForeverDB and DungeonsForeverDB.dungeon
M.routeThin = not (__dbDungeon and __dbDungeon.mapRouteThin == false)
M.routeStyle = (__dbDungeon and __dbDungeon.mapRouteStyle == "dots") and "dots"
    or (__dbDungeon and __dbDungeon.mapRouteStyle == "sparkle") and "sparkle"
    or "line"
M.ROUTE_STYLE_NAMES = {
    line = L["线条"],
    dots = L["圆点"],
    sparkle = L["星星"],
}
M.ROUTE_STYLE_ORDER = { "line", "dots", "sparkle" }

function M.RouteStyle()
    local s = M.routeStyle
    if s ~= "line" and s ~= "dots" and s ~= "sparkle" then s = "line" end
    return s
end

function M.SetRouteStyle(s)
    if s ~= "line" and s ~= "sparkle" and s ~= "dots" then s = "line" end
    M.routeStyle = s
    return s
end
M.ROUTE_PAL_NAMES = {
    rainbow = L["彩虹渐变"],
    sunset = L["落日渐变"],
    lime = L["青柠渐变"],
    nebula = L["蓝紫渐变"],
    aurora = L["极光渐变"],
}

function M.CycleRoutePalette()
    local list = M.ROUTE_PALETTES
    for i, p in ipairs(list) do
        if p.id == M.routePalette then
            M.routePalette = list[i % #list + 1].id
            return M.routePalette
        end
    end
    M.routePalette = list[1].id
    return M.routePalette
end

local BP_MASK_TEX = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local BP_BASE = nil

local function bpBaseColor()
    if BP_BASE then return BP_BASE end
    local l = ns.hui and ns.hui.layer and ns.hui.layer.L1
    BP_BASE = (type(l) == "table" and l[1]) and l or { 0.10, 0.12, 0.15, 1 }
    return BP_BASE
end

local function bpMask(tex)
    if tex.__bpMask ~= nil then return end
    tex.__bpMask = false
    local parent = tex.GetParent and tex:GetParent()
    if not parent or not parent.CreateMaskTexture then return end
    local ok, m = pcall(parent.CreateMaskTexture, parent)
    if not ok or not m then return end
    pcall(m.SetTexture, m, BP_MASK_TEX, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    pcall(m.SetAllPoints, m, tex)
    if pcall(tex.AddMaskTexture, tex, m) then tex.__bpMask = m end
end

local function bpFace(tex, disp)
    if not (disp and SetPortraitTextureFromCreatureDisplayID) then return false end
    if tex.__bpMask then pcall(tex.SetTexCoord, tex, 0, 1, 0, 1) end
    return (pcall(SetPortraitTextureFromCreatureDisplayID, tex, disp))
end

local function bpDisp(id, en)
    local t = ns.BossModelDisplay and ns.BossModelDisplay[id]
    return (t and en and t[en]) or nil
end

local LEGACY_RING_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\DFLegacyRing.tga"

local function bpBuild(host)
    if host.__bpBuilt then return end
    host.__bpBuilt = true
    host.avRing = host:CreateTexture(nil, "OVERLAY", nil, 1)
    host.avBase = host:CreateTexture(nil, "OVERLAY", nil, 2)
    host.avLegacyRing = host:CreateTexture(nil, "OVERLAY", nil, 3)
    host.avLegacyRing:SetTexture(LEGACY_RING_TEX)
    host.avLegacyRing:Hide()
    host.avFace = host:CreateTexture(nil, "OVERLAY", nil, 4)
    bpMask(host.avRing)
    bpMask(host.avBase)
    bpMask(host.avFace)
end

local function bpPaint(host, disp, cr, cg, cb, size)
    if not host.__bpBuilt then bpBuild(host) end
    local b = size >= 36 and 2 or 1
    local bc = bpBaseColor()
    host:SetSize(size, size)
    local native = false
    local f = host
    local owner
    while type(f) == "table" or type(f) == "userdata" do
        if f.__mapWin then owner = true break end
        if not f.GetParent then break end
        f = f:GetParent()
    end
    if owner then
        local MW = ns.MapWindowModule
        native = MW and MW.Skin and MW.Skin() == "native" and true or false
    else
        native = ns.ForeverSkin and ns.ForeverSkin.IsActive()
            and ns.ForeverSkin.InHandbook and ns.ForeverSkin.InHandbook(host) and true or false
    end
    if native then
        host.avRing:Hide()
        host.avLegacyRing:ClearAllPoints()
        host.avLegacyRing:SetPoint("CENTER", host, "CENTER", 0, 0)
        host.avLegacyRing:SetSize(size + 4, size + 4)
        host.avLegacyRing:SetAlpha(1)
        host.avLegacyRing:Show()
    else
        host.avLegacyRing:Hide()
        host.avRing:Show()
        host.avRing:SetColorTexture(_G.DF_NS.VisualComp.RGB(cr, cg, cb, 1))
        host.avRing:ClearAllPoints()
        host.avRing:SetAllPoints(host)
    end
    host.avBase:SetColorTexture(_G.DF_NS.VisualComp.RGB(bc[1], bc[2], bc[3], bc[4] or 1))
    host.avBase:ClearAllPoints()
    host.avBase:SetPoint("TOPLEFT", host, "TOPLEFT", b, -b)
    host.avBase:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", -b, b)
    host.avFace:ClearAllPoints()
    host.avFace:SetPoint("TOPLEFT", host, "TOPLEFT", b + 1, -(b + 1))
    host.avFace:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", -(b + 1), b + 1)
    host.avFace:SetVertexColor(1, 1, 1)
    if not bpFace(host.avFace, disp) then
        host.avFace:SetTexture(M.PIN_BOSS_TEX)
        host.avFace:SetVertexColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb))
        pcall(host.avFace.SetTexCoord, host.avFace, 0.08, 0.92, 0.08, 0.92)
    end
end

local DEAD_DISC_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc"
local DEAD_X_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CrossMark"
local DEAD_DISC_RGB = { 0.60, 0.10, 0.09, 0.96 }
local DEAD_X_RGB = { 1, 0.97, 0.95 }

M.DEAD_ALPHA = 0.45

local DEAD_SIZE = { r = 0.54, min = 11, max = 30, x = 0.58, off = 0.30 }
local DEAD_SIZE_MINI = { r = 0.68, min = 17, max = 46, x = 0.66, off = 0.26 }

local function bpDead(host, dead, size, mini)
    if not host then return end
    local rim, disc, mark = host.avDeadRim, host.avDead, host.avDeadX
    if not dead then
        if host.__deadBuilt then rim:Hide(); disc:Hide(); mark:Hide() end
        return
    end
    local cfg = mini and DEAD_SIZE_MINI or DEAD_SIZE
    local s = (size or M.PIN_MIN) * cfg.r
    if s < cfg.min then s = cfg.min elseif s > cfg.max then s = cfg.max end
    if not host.__deadBuilt then
        rim = host:CreateTexture(nil, "OVERLAY", nil, 5)
        rim:SetTexture(DEAD_DISC_TEX)
        rim:SetVertexColor(0, 0, 0, 0.55)
        disc = host:CreateTexture(nil, "OVERLAY", nil, 6)
        disc:SetTexture(DEAD_DISC_TEX)
        disc:SetVertexColor(_G.DF_NS.VisualComp.RGB(DEAD_DISC_RGB[1], DEAD_DISC_RGB[2], DEAD_DISC_RGB[3], DEAD_DISC_RGB[4]))
        mark = host:CreateTexture(nil, "OVERLAY", nil, 7)
        mark:SetTexture(DEAD_X_TEX)
        mark:SetVertexColor(_G.DF_NS.VisualComp.RGB(DEAD_X_RGB[1], DEAD_X_RGB[2], DEAD_X_RGB[3]))
        host.avDeadRim, host.avDead, host.avDeadX = rim, disc, mark
        host.__deadBuilt = true
    end
    local off = s * cfg.off
    disc:SetSize(s, s)
    disc:ClearAllPoints()
    disc:SetPoint("TOPRIGHT", host, "TOPRIGHT", off, off)
    disc:Show()
    rim:SetSize(s + 2.5, s + 2.5)
    rim:ClearAllPoints()
    rim:SetPoint("CENTER", disc, "CENTER", 0, 0)
    rim:Show()
    local xs = s * cfg.x
    mark:SetSize(xs, xs)
    mark:ClearAllPoints()
    mark:SetPoint("CENTER", disc, "CENTER", 0, 0)
    mark:Show()
end

M.PaintBossDead = bpDead

local function bpDim(host, a)
    if not host or not host.__bpBuilt then return end
    if host.avRing then host.avRing:SetAlpha(a) end
    if host.avBase then host.avBase:SetAlpha(a) end
    if host.avFace then host.avFace:SetAlpha(a) end
    if host.avLegacyRing then host.avLegacyRing:SetAlpha(a) end
end

M.PaintBossDim = bpDim

local function bossKilled(id, en)
    local fn = M.BossKilled
    if not fn then return false end
    return (fn(id, en)) and true or false
end

M.MAX_LIST = 30
M.SHOW_NPC_ID = true

M.BOSS_PALETTE = {
    { 0.94, 0.30, 0.28 },
    { 1.00, 0.58, 0.19 },
    { 1.00, 0.82, 0.00 },
    { 0.42, 0.88, 0.34 },
    { 0.30, 0.84, 0.84 },
    { 0.36, 0.55, 1.00 },
    { 0.70, 0.45, 0.95 },
    { 0.95, 0.42, 0.78 },
    { 0.91, 0.89, 0.82 },
    { 0.56, 0.65, 0.75 },
    { 0.79, 0.55, 0.35 },
    { 0.78, 0.90, 0.30 },
}
M.MAX_LOOT = 30
M.MAX_SKILL = 8
M.MAX_QLIST = 20
M.LIST_H = 38
M.LIST_GAP = 8

M.BLK_PAD = 8
M.BLK_HDR = 26
M.BLK_TITLE_TOP = 5
M.BLK_GAP = 8
M.ROW_GAP = 4

M.BLK_MIN_H = M.BLK_HDR
M.BLK_TITLE_X = 24
M.BLK_ARROW = 10

M.CARD_ICON = 32
M.CARD_H = 40
M.CARD_FS_NAME = 13
M.CARD_FS_META = 11

M.BLK_RADIUS = 6
M.ROW_RADIUS = 4
M.BLK_BG = 0.03

local WM = "Interface\\WorldMap\\"

local function FlattenPieces(...)
    local out = {}
    for i = 1, select("#", ...) do
        local v = select(i, ...)
        if type(v) == "table" then
            for j = 1, #v do out[#out + 1] = v[j] end
        end
    end
    return out
end

local function PiecesSetShown(t, on)
    for i = 1, #(t or {}) do t[i]:SetShown(on) end
end

local CARD_FILL = { 0.10, 0.078, 0.058, 1 }
local CARD_EDGE = { 0.42, 0.32, 0.20, 1 }

local function PairBtn(main, nat)
    local p = { main = main, nat = nat, want = true }
    function p:Apply()
        self.main:SetShown(self.want and not self.native)
        self.nat:SetShown(self.want and self.native and true or false)
    end
    function p:Show()
        self.want = true
        self:Apply()
    end
    function p:Hide()
        self.want = false
        self:Apply()
    end
    function p:SetShown(on)
        self.want = on and true or false
        self:Apply()
    end
    function p:IsShown()
        return self.want
    end
    return p
end

local function MakePair(frame, main, parent, w, h)
    if not (frame and frame.__mapWin) then return main end
    local text = main.GetText and main:GetText() or ""
    local nat = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    nat:SetSize(w, h)
    nat:SetText(text)
    local fs = nat:GetFontString()
    if fs and fs.SetFont then pcall(fs.SetFont, fs, ns.FONT or fs:GetFont(), 12, "") end
    if nat.SetPushedTextOffset then pcall(nat.SetPushedTextOffset, nat, 0, 0) end
    nat:SetScript("OnClick", main:GetScript("OnClick"))
    nat:SetScript("OnEnter", main:GetScript("OnEnter"))
    nat:SetScript("OnLeave", main:GetScript("OnLeave"))
    nat:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    local pair = PairBtn(main, nat)
    pair.native = frame.__mapSkin == "native"
    pair:Apply()
    frame.__skinBtns = frame.__skinBtns or {}
    table.insert(frame.__skinBtns, pair)
    return pair
end

function M.CardClosed()
    local ui = ns.DB().ui
    local c = ui.mapCards
    if type(c) ~= "table" then c = {} ui.mapCards = c end
    return c
end

local DM = { "DireMaul",
    { "DireMaul1_", "DireMaul2_", "DireMaul3_", "DireMaul4_", "DireMaul5_", "DireMaul6_", "DireMaul" } }
local ST = { "Stratholme", { "Stratholme1_", "Stratholme2_" } }

local SM_DIR = "ScarletMonasteryOld"
local MD = "microdungeon\\"
local SM_ENTRY = MD .. "tirisfal\\scarletmonasteryentrance\\scarletmonasteryentrance13_"
local function SMW(pre) return { SM_DIR, { pre, SM_ENTRY } } end

local SMFIX_DIR = "Interface\\AddOns\\DungeonsForever\\Media\\Maps\\SMEntry13\\"
local SM_FIX = { [3] = SMFIX_DIR .. "Block3", [4] = SMFIX_DIR .. "Block4", [8] = SMFIX_DIR .. "Block8" }
local ATALFIX_DIR = "Interface\\AddOns\\DungeonsForever\\Media\\Maps\\AtalHakkar\\"
local ATAL_FIX = { [2] = ATALFIX_DIR .. "Block2", [3] = ATALFIX_DIR .. "Block3",
                   [6] = ATALFIX_DIR .. "Block6", [7] = ATALFIX_DIR .. "Block7" }
local function AllBlocks(dir)
    local out = {}
    for i = 1, 12 do out[i] = dir .. "Block" .. i end
    return out
end
local ATAL2_FIX = AllBlocks("Interface\\AddOns\\DungeonsForever\\Media\\Maps\\AtalHakkar2\\")
local ATAL3_FIX = AllBlocks("Interface\\AddOns\\DungeonsForever\\Media\\Maps\\AtalHakkar3\\")
local WCFIX_DIR = "Interface\\AddOns\\DungeonsForever\\Media\\Maps\\WCFix\\"
local WC_FIX = { [3] = WCFIX_DIR .. "Block3", [4] = WCFIX_DIR .. "Block4",
                 [7] = WCFIX_DIR .. "Block7", [8] = WCFIX_DIR .. "Block8",
                 [11] = WCFIX_DIR .. "Block11", [12] = WCFIX_DIR .. "Block12" }
local TILE_FIX = {
    sm_graveyard = { [2] = SM_FIX },
    sm_library   = { [2] = SM_FIX },
    sm_armory    = { [2] = SM_FIX },
    sm_cathedral = { [2] = SM_FIX },
    sunken_temple = { [1] = ATAL_FIX, [2] = ATAL2_FIX, [3] = ATAL3_FIX },
    wailing_caverns = { [1] = WC_FIX },
}
M.TILE_FIX = TILE_FIX

M.OUTSIDE_LAYER = { maraudon = 3, wailing_caverns = 2 }

M.ZONE_AREA = {
    { id = "blackrock_mountain", zone = { "燃烧平原", "Burning Steppes", "灼热峡谷", "Searing Gorge" },
      sub = { "黑石山", "熔岩之桥", "禁闭室", "黑铁酒吧", "黑石塔", "暗炉城", "黑石深渊",
              "铸铁之墓", "熔火之心", "碾石场", "石匠区",
              "Blackrock Mountain", "The Molten Span", "Detention Block", "The Grim Guzzler",
              "Shadowforge City", "Blackrock Spire", "Forgewright's Tomb",
              "The Grinding Quarry", "The Mason's Quarter" },
      mark = { "黑石", "Blackrock" } },
}

M.INSTANCE_SUBZONE = ns.SubzoneWing
M.SUBZONE_LAYER = ns.SubzoneLayer

M.ZONE_MENU = {
    [1428] = { "blackrock_mountain", "blackrock_depths", "upper_blackrock_spire", "lower_blackrock_spire" },
    [1427] = { "blackrock_mountain", "blackrock_depths", "upper_blackrock_spire", "lower_blackrock_spire" },
}

local BRM = MD .. "burningsteppes\\blackrockmountain\\blackrockmountain"
local BRM14, BRM16 = BRM .. "14_", BRM .. "16_"

local ART = {
    ragefire_chasm        = { "Ragefire", { "Ragefire1_" } },
    wailing_caverns       = { "WailingCaverns",
        { "WailingCaverns1_", MD .. "barrens\\wailingcavernsbarrens\\wailingcavernsbarrens20_" } },
    the_deadmines         = { "TheDeadmines",
        { "TheDeadmines1_", "TheDeadmines2_", MD .. "westfall\\deadmineswestfall\\deadmineswestfall17_" } },
    shadowfang_keep       = { "ShadowfangKeep",
        { "ShadowfangKeep1_", "ShadowfangKeep2_", "ShadowfangKeep3_", "ShadowfangKeep4_",
          "ShadowfangKeep5_", "ShadowfangKeep6_", "ShadowfangKeep7_" } },
    blackfathom_deeps     = { "BlackfathomDeeps",
        { "BlackfathomDeeps1_", "BlackfathomDeeps2_", "BlackfathomDeeps3_" } },
    the_stockade          = { "TheStockade", { "TheStockade1_" } },
    gnomeregan            = { "Gnomeregan",
        { "Gnomeregan1_", "Gnomeregan2_", "Gnomeregan3_", "Gnomeregan4_", "Gnomeregan10_" } },
    razorfen_kraul        = { "RazorfenKraul", { "RazorfenKraul1_" } },
    razorfen_downs        = { "RazorfenDowns", { "RazorfenDowns1_" } },
    sm_graveyard          = SMW("ScarletMonastery1_"),
    sm_library            = SMW("ScarletMonastery2_"),
    sm_armory             = SMW("ScarletMonastery3_"),
    sm_cathedral          = SMW("ScarletMonastery4_"),
    uldaman               = { "Uldaman", { "Uldaman1_", "Uldaman2_", "Uldaman18_" } },
    zul_farrak            = { "ZulFarrak", { "ZulFarrak" } },
    maraudon              = { "Maraudon", { "Maraudon1_", "Maraudon2_",
        "microdungeon\\desolace\\maraudonoutside\\maraudonoutside21_",
        "microdungeon\\desolace\\maraudonoutside\\maraudonoutside22_" } },
    sunken_temple         = { "TheTempleofAtalHakkar",
        { "TheTempleofAtalHakkar1_", "TheTempleofAtalHakkar2_", "TheTempleofAtalhakkar3_" } },
    blackrock_mountain    = { "burningsteppes\\blackrockmountain", { BRM14, BRM16 } },
    blackrock_depths      = { "BlackrockDepths",
        { "BlackrockDepths1_", "BlackrockDepths2_", BRM14, BRM16 } },
    dire_maul_east        = DM,
    dire_maul_north       = DM,
    dire_maul_west        = DM,
    lower_blackrock_spire = { "BlackrockSpire",
        { "BlackrockSpire1_", "BlackrockSpire2_", "BlackrockSpire3_", "BlackrockSpire4_",
          "BlackrockSpire5_", "BlackrockSpire6_", BRM14 } },
    upper_blackrock_spire = { "UpperBlackrockSpire",
        { "UpperBlackrockSpire1_", "UpperBlackrockSpire2_", "BlackrockSpire\\BlackrockSpire7_",
          BRM14 } },
    scholomance           = { "ScholomanceOld",
        { "ScholomanceOld1_", "ScholomanceOld2_", "ScholomanceOld3_", "ScholomanceOld4_" } },
    stratholme_main       = ST,
    stratholme_service    = ST,
    city_of_dalaran       = { "Dalaran", { "Dalaran1_", "Dalaran2_" } },
    onyxias_lair          = { "OnyxiasLair", { "OnyxiasLair1_" } },
    hyjal_summit          = { "HyjalSummit", { "HyjalUpper", "HyjalLower", "HyjalFinal" } },
}
M.ART = ART

local CUSTOM = {
    hall_of_thanes      = "Interface\\AddOns\\DungeonsForever\\Media\\Maps\\HallOfThanes",
    ruins_of_lordaeron  = "Interface\\AddOns\\DungeonsForever\\Media\\Maps\\RuinsOfLordaeron",
    excavation_wetlands = "Interface\\AddOns\\DungeonsForever\\Media\\Maps\\ExcavationSite",
    the_drowned_city    = "Interface\\AddOns\\DungeonsForever\\Media\\Maps\\TheDrownedCity",
    kroldok_stronghold  = "Interface\\AddOns\\DungeonsForever\\Media\\Maps\\KroldokStronghold",
    alcaz_prison        = "Interface\\AddOns\\DungeonsForever\\Media\\Maps\\AlcazPrison",
    blackmaw_hold       = "Interface\\AddOns\\DungeonsForever\\Media\\Maps\\BlackmawHold",
    shapers_terrace     = "Interface\\AddOns\\DungeonsForever\\Media\\Maps\\ShapersTerrace",
    the_drowned_city    = "Interface\\AddOns\\DungeonsForever\\Media\\Maps\\TheDrownedCity",
    barrow_deeps        = "Interface\\AddOns\\DungeonsForever\\Media\\Maps\\BarrowDeeps",
}
M.CUSTOM = CUSTOM

local CUSTOM_FLOOR = {
    hyjal_summit = { [1] = "Interface\\AddOns\\DungeonsForever\\Media\\Maps\\HyjalUpper", [2] = "Interface\\AddOns\\DungeonsForever\\Media\\Maps\\HyjalLower", [3] = "Interface\\AddOns\\DungeonsForever\\Media\\Maps\\HyjalFinal" },
    city_of_dalaran = { [1] = "Interface\\AddOns\\DungeonsForever\\Media\\Maps\\Dalaran", [2] = "Interface\\AddOns\\DungeonsForever\\Media\\Maps\\DalaranSewer" },
}
M.CUSTOM_FLOOR = CUSTOM_FLOOR

local FLOOR_NAMES = {
    hyjal_summit = {
        { "Upper", "上层", "上層" },
        { "Lower", "下层", "下層" },
        { "Final Boss", "尾王", "尾王" },
    },
    barrow_deeps = {
        { "Barrow Deeps", "深穴", "地深獸穴" },
    },
    the_deadmines = {
        { "Deadmines", "死亡矿井", "死亡礦坑" },
        { "Ironclad Cove", "铁甲湾", "鐵甲灣" },
        { "Deadmines Outside", "死亡矿井副本外", "死亡礦坑副本外" },
    },
    wailing_caverns = {
        { "Wailing Caverns", "哀嚎洞穴", "哀嚎洞穴" },
        [2] = { "Wailing Caverns Outside", "哀嚎洞穴副本外", "哀嚎洞穴副本外" },
    },
    sm_graveyard = {
        { "Graveyard", "墓地", "墓地" },
        [2] = { "Monastery Entrance", "修道院入口", "修道院入口" },
    },
    sm_library = {
        { "Library", "图书馆", "圖書館" },
        [2] = { "Monastery Entrance", "修道院入口", "修道院入口" },
    },
    sm_armory = {
        { "Armory", "军械库", "軍械庫" },
        [2] = { "Monastery Entrance", "修道院入口", "修道院入口" },
    },
    sm_cathedral = {
        { "Cathedral", "大教堂", "大教堂" },
        [2] = { "Monastery Entrance", "修道院入口", "修道院入口" },
    },
    shadowfang_keep = {
        { "The Courtyard", "庭院", "庭院" },
        { "Dining Hall", "饭厅", "餐廳" },
        { "The Vacant Den", "空巢", "空穴之地" },
        { "Lower Observatory", "下层瞭望台", "下層觀測所" },
        { "Upper Observatory", "上层瞭望台", "上層觀測所" },
        { "Lord Godfrey's Chamber", "高弗雷勋爵的大厅", "高佛雷領主的房間" },
        { "The Wall Walk", "城墙走道", "巨牆步道" },
    },
    blackfathom_deeps = {
        { "The Pool of Ask'Ar", "阿斯卡之池", "阿斯卡之池" },
        { "Moonshrine Sanctum", "月神圣地密室", "月光神殿密室" },
        { "The Forgotten Pool", "遗忘之池", "遺忘之池" },
    },
    gnomeregan = {
        { "The Hall of Gears", "齿轮大厅", "齒輪大廳" },
        { "The Dormitory", "宿舍", "宿舍" },
        { "Launch Bay", "发射台", "發射台" },
        { "Tinkers' Court", "工匠议会", "技工議會" },
    },
    uldaman = {
        { "Hall of the Keepers", "守护者大厅", "守衛者大廳" },
        { "Khaz'Goroth's Seat", "卡兹格罗斯之座", "卡茲格羅斯的王座" },
        { "Outside Uldaman", "奥达曼副本外地图", "奧達曼副本外地圖" },
    },
    maraudon = {
        { "Caverns of Maraudon", "玛拉顿的洞穴", "瑪拉頓的洞穴" },
        { "Zaetar's Grave", "扎尔塔之墓", "札爾塔之墓" },
        { "Orange Side", "橙门", "橙門" },
        { "Purple Side", "紫门", "紫門" },
    },
    blackrock_mountain = {
        { "Blackrock Mountain", "黑石山", "黑石山" },
        { "Blackrock Depths Entrance", "黑石深渊入口", "黑石深淵入口" },
    },
    blackrock_depths = {
        { "Detention Block", "禁闭室", "拘留所" },
        { "Shadowforge City", "暗炉城", "影爐城" },
        { "Blackrock Mountain", "黑石山", "黑石山" },
        { "Blackrock Depths Entrance", "黑石深渊入口", "黑石深淵入口" },
    },
    dire_maul = {
        { "Gordok Commons", "戈多克议会", "戈多克平民區" },
        { "Capital Gardens", "中心花园", "中心花園" },
        { "Court of the Highborne", "上层精灵庭院", "精靈貴族庭院" },
        { "Prison of Immol'Thar", "伊莫塔尔的牢笼", "伊莫塔爾的牢籠" },
        { "The Hidden Path", "密径", "密徑" },
        { "Warpwood Quarter", "纽木广场", "紐木廣場" },
    },
    lower_blackrock_spire = {
        { "Tazz'Alor", "塔萨洛尔", "塔薩洛爾" },
        { "Skitterweb Tunnels", "蛛网隧道", "蛛網隧道" },
        { "Hordemar City", "霍德玛尔城", "霍德瑪爾城" },
        { "Hall of Blackhand", "黑手大厅", "黑手大廳" },
        { "Halycon's Lair", "哈雷肯之巢", "哈雷肯之巢" },
        { "Chamber of Battle", "战斗之厅", "戰鬥之廳" },
        [9] = { "Blackrock Mountain", "黑石山", "黑石山" },
    },
    upper_blackrock_spire = {
        [4] = { "Blackrock Mountain", "黑石山", "黑石山" },
    },
    scholomance = {
        { "The Reliquary", "遗骨之穴", "聖骨室" },
        { "Chamber of Summoning", "召唤大厅", "召喚之廳" },
        { "The Upper Study", "书房上层", "書房上層" },
        { "Headmaster's Study", "院长的书房", "院長的書房" },
    },
    stratholme = {
        { "Crusader's Square", "十字军广场", "十字軍廣場" },
        { "Slaughter Square", "屠杀广场", "屠殺廣場" },
    },
}

local FLOOR_KEY = {
    dire_maul_east    = "dire_maul",
    dire_maul_north   = "dire_maul",
    dire_maul_west    = "dire_maul",
    stratholme_main   = "stratholme",
    stratholme_service = "stratholme",
}

local function StripOrd(s)
    if type(s) ~= "string" or #s < 4 then return s or "" end
    if s:byte(1) == 0xE2 and s:byte(2) == 0x9D and s:byte(3) >= 0xB6 and s:byte(3) <= 0xBF then
        return s:sub(4)
    end
    return s
end

local function FloorWord(s)
    s = StripOrd(s)
    if s == "上一层入口" then return L["上楼"] end
    if s == "下一层入口" then return L["下楼"] end
    return ns.TR(s)
end

local function FloorName(id, idx)
    if not id then return nil end
    local ov = ns.FloorName
    local t0 = ov and ov[id] and ov[id][idx]
    if t0 then return ns.TR(t0) end
    local arr = FLOOR_NAMES[FLOOR_KEY[id] or id]
    local t = arr and arr[idx]
    if not t then return nil end
    local gl = (type(DF_Locale) == "function") and DF_Locale() or "zhCN"
    if gl == "enUS" then return t[1] end
    if gl == "zhTW" then return t[3] end
    return t[2]
end

function M.CustomFor(id)
    local path = id and CUSTOM[id]
    if not path then return nil end
    return path, 1
end

function M.CustomFloorFor(id, idx)
    local row = id and CUSTOM_FLOOR[id]
    if type(row) ~= "table" or type(idx) ~= "number" then return nil end
    local path = row[idx]
    if not path then return nil end
    return path, 1
end

local SHOW_FLOORS = {
    dire_maul_north = { 1 },
    dire_maul_east  = { 5, 6 },
    dire_maul_west  = { 2, 3, 4 },
    stratholme_main = { 1 },
    stratholme_service = { 2 },
    lower_blackrock_spire = { 7, 1, 2, 3, 4, 5, 6 },
    sunken_temple = { 3, 2, 1 },
}

local FLOOR_NO = {
    blackrock_mountain = { [1] = 1, [2] = 2 },
    blackrock_depths = { [1] = 1, [2] = 2, [3] = 3, [4] = 4 },
    lower_blackrock_spire = { [1] = 9, [2] = 1, [3] = 2, [4] = 3, [5] = 4, [6] = 5, [7] = 6 },
    maraudon = { [1] = 1, [2] = 2, [3] = 3, [4] = 4 },
    sunken_temple = { [1] = 3, [2] = 2, [3] = 1 },
}

local LAYER_PICK = {}

local NAME_HEAD

local function enWords(s)
    local out = {}
    for w in tostring(s):gmatch("[%a']+") do out[#out + 1] = w:lower() end
    return out
end

local function headOK(a, b, n)
    for i = 1, n do
        if a[i] ~= b[i] then return false end
    end
    return true
end

function M.NamePrefixFor(txt)
    if type(txt) ~= "string" or txt == "" then return nil end
    if not NAME_HEAD then
        local cn, en = {}, {}
        local list = ns.DungeonData and ns.DungeonData.dungeons
        if type(list) == "table" and #list > 0 then
            for i = 1, #list do
                local d = list[i]
                if type(d.name) == "string" and d.name ~= "" then
                    cn[#cn + 1] = { d.name, d.id }
                end
                if type(d.nameEn) == "string" and d.nameEn ~= "" then
                    en[#en + 1] = { enWords(d.nameEn), d.id }
                end
            end
            NAME_HEAD = { cn = cn, en = en }
        end
    end
    if not NAME_HEAD then return nil end
    local cand, seen = {}, {}
    local cnList = NAME_HEAD.cn
    for i = 1, #cnList do
        local nm, id = cnList[i][1], cnList[i][2]
        if #txt <= #nm and nm:sub(1, #txt) == txt and not seen[id] then
            seen[id] = true
            cand[#cand + 1] = id
        end
    end
    if #cand == 0 then
        local tw = enWords(txt)
        if #tw > 0 then
            local enList = NAME_HEAD.en
            for i = 1, #enList do
                local w, id = enList[i][1], enList[i][2]
                if w[1] and #w >= #tw and headOK(w, tw, #tw) and not seen[id] then
                    seen[id] = true
                    cand[#cand + 1] = id
                end
            end
        end
    end
    if #cand == 0 then return nil end
    local cur = M.curId
    if cur then
        for i = 1, #cand do
            if cand[i] == cur then return cur end
        end
    end
    if #cand > 1 then return nil end
    return cand[1]
end

function M.ArtIdx(id, idx)
    local pick = id and SHOW_FLOORS[id]
    local i = idx or 1
    if type(pick) == "table" and type(pick[i]) == "number" then return pick[i] end
    return i
end

function M.LayersFor(id)
    local row = id and ART[id]
    if not row then return nil end
    local pick = id and SHOW_FLOORS[id]
    if type(pick) ~= "table" then return row[2] end
    local c = LAYER_PICK[id]
    if c then return c end
    local out, n = {}, 0
    for i = 1, #pick do
        local lay = row[2][pick[i]]
        if lay then
            n = n + 1
            out[n] = lay
        end
    end
    if n == 0 then return row[2] end
    LAYER_PICK[id] = out
    return out
end

local function LayPath(id, lay)
    if type(lay) ~= "string" then return nil end
    if lay:find("\\", 1, true) then return WM .. lay end
    return WM .. ART[id][1] .. "\\" .. lay
end

local ART_BY_NAME, ART_FB = nil, {}
local function ArtNameIndex()
    if ART_BY_NAME then return ART_BY_NAME end
    ART_BY_NAME = {}
    if not (C_Map and C_Map.GetMapInfo) then return ART_BY_NAME end
    local function add(name, mid)
        if type(name) ~= "string" or name == "" then return end
        local l = ART_BY_NAME[name]
        if not l then l = {} ART_BY_NAME[name] = l end
        l[#l + 1] = mid
    end
    for mid = 1, 2600 do
        local ok, info = pcall(C_Map.GetMapInfo, mid)
        if ok and info and (info.mapType == 4 or info.mapType == 5) then
            add(info.name, mid)
            if C_Map.GetMapGroupID and C_Map.GetMapGroupMembersInfo then
                local okg, gid = pcall(C_Map.GetMapGroupID, mid)
                if okg and gid then
                    local okm, mem = pcall(C_Map.GetMapGroupMembersInfo, gid)
                    if okm and type(mem) == "table" then
                        for _, m in ipairs(mem) do
                            if m.mapID == mid then add(m.name, mid) end
                        end
                    end
                end
            end
        end
    end
    return ART_BY_NAME
end

function M.ArtFallback(id, idx)
    local key = tostring(id) .. ":" .. tostring(idx)
    local hit = ART_FB[key]
    if hit ~= nil then return hit or nil end
    ART_FB[key] = false
    if not (C_Map and C_Map.GetMapArtLayerTextures) then return nil end
    local fn = (M.FloorNumAt and M.FloorNumAt(id, idx)) or idx
    local row = FLOOR_NAMES[FLOOR_KEY[id] or id]
    local en = row and row[fn] and row[fn][1]
    local cands = en and ArtNameIndex()[en]
    if not cands then return nil end
    for _, mid in ipairs(cands) do
        local ok, tex = pcall(C_Map.GetMapArtLayerTextures, mid, 1)
        if ok and type(tex) == "table" and #tex > 0 then
            ART_FB[key] = tex
            return tex
        end
    end
    return nil
end

function M.SetTile(t, id, idx, path, n, fixed)
    if fixed then t:SetTexture(fixed) return end
    t:SetTexture(path .. n)
    if t:GetTexture() then return end
    local alt = path:gsub("Old\\", "\\")
    if alt ~= path then
        t:SetTexture(alt .. n)
        if t:GetTexture() then return end
    end
    local fb = M.ArtFallback(id, idx)
    if fb and fb[n] then t:SetTexture(fb[n]) end
end

function M.PathFor(id)
    local layers = M.LayersFor(id)
    if not (layers and layers[1]) then return nil end
    return LayPath(id, layers[1])
end

function M.PathAt(id, i)
    local layers = M.LayersFor(id)
    if not (layers and layers[i]) then return nil end
    return LayPath(id, layers[i])
end

function M.PosFor(id, en, floor)
    local all = id and ns.BossPos and ns.BossPos[id]
    local pts = all and en and all[en]
    if type(pts) ~= "table" or #pts == 0 then return nil end
    if floor == nil then return pts end
    local out
    for i = 1, #pts do
        local p = pts[i]
        if (p[3] or 1) == floor then
            out = out or {}
            out[#out + 1] = p
        end
    end
    return out
end

local IN_ZH_RARE = "稀有"
local RARE_INK = { 0.80, 0.66, 1.00 }

function M.BossesFor(id)
    if id == nil then return nil end
    local loot = (ns.DungeonLoot or {})[id]
    if type(loot) ~= "table" then return nil end
    local out
    for i = 1, #loot do
        local s = loot[i]
        if type(s) == "table"
           and ((s[4] and s[4] ~= "") or M.PosFor(id, s[1]) or M.GuideFor(id, s[1])) then
            out = out or {}
            local meta = s[3]
            local lv
            if type(meta) == "string" then
                local n = tonumber(meta:match("%s*(%d+)%s*级") or meta:match("%s*(%d+)%s*級"))
                if n then lv = n end
            end
            out[#out + 1] = { en = s[1], zh = s[2] or s[1], npc = s[4] or "", items = s[5] or {}, lv = lv,
                rare = type(meta) == "string" and (meta:find(IN_ZH_RARE, 1, true) ~= nil or meta:find("Rare", 1, true) ~= nil) or false }
        end
    end
    return out
end

local BOSS_ZH_ALL

local function BossZhAll()
    if BOSS_ZH_ALL then return BOSS_ZH_ALL end
    BOSS_ZH_ALL = {}
    local loot = ns.DungeonLoot
    if type(loot) == "table" then
        for _, list in pairs(loot) do
            if type(list) == "table" then
                for i = 1, #list do
                    local s = list[i]
                    if type(s) == "table" and type(s[1]) == "string"
                       and type(s[2]) == "string" then
                        BOSS_ZH_ALL[s[1]] = s[2]
                    end
                end
            end
        end
    end
    return BOSS_ZH_ALL
end

function M.RareBoss(id, en)
    if not (id and en) then return false end
    local cache = M.__rareCache
    if not cache then
        cache = {}
        M.__rareCache = cache
    end
    local set = cache[id]
    if not set then
        set = {}
        local loot = (ns.DungeonLoot or {})[id]
        if type(loot) == "table" then
            for i = 1, #loot do
                local s = loot[i]
                if type(s) == "table" and s[1] and type(s[3]) == "string"
                   and (s[3]:find(IN_ZH_RARE, 1, true) or s[3]:find("Rare", 1, true)) then
                    set[s[1]] = true
                end
            end
        end
        cache[id] = set
    end
    return set[en] == true
end

function M.PinsFor(id, floor)
    local bosses = M.BossesFor(id)
    local out
    local have
    if bosses then
        have = {}
        for i = 1, #bosses do
            local b = bosses[i]
            have[b.en] = true
            local pts = M.PosFor(id, b.en, floor)
            if pts then
                for k = 1, #pts do
                    out = out or {}
                    out[#out + 1] = {
                        en = b.en, zh = b.zh, npc = b.npc,
                        left = pts[k][1], top = pts[k][2],
                    }
                end
            end
        end
    end
    local all = id and ns.BossPos and ns.BossPos[id]
    if type(all) == "table" then
        local extra
        for en in pairs(all) do
            if not (have and have[en]) then
                extra = extra or {}
                extra[#extra + 1] = en
            end
        end
        if extra then
            table.sort(extra)
            local zhall = BossZhAll()
            for i = 1, #extra do
                local pts = M.PosFor(id, extra[i], floor)
                if pts then
                    for k = 1, #pts do
                        out = out or {}
                        out[#out + 1] = {
                            en = extra[i], zh = zhall[extra[i]] or extra[i],
                            npc = "", left = pts[k][1], top = pts[k][2],
                        }
                    end
                end
            end
        end
    end
    return out
end

function M.QuestPinsOn()
    local s = DungeonsForeverDB and DungeonsForeverDB.dungeon
    if not s then return true end
    return s.mapQuestPins ~= false
end

function M.PinsHidden()
    local s = DungeonsForeverDB and DungeonsForeverDB.dungeon
    if type(s) ~= "table" then return false end
    return s.mapPinsHidden == true
end

function M.SetPinsHidden(v)
    local db = DungeonsForeverDB
    if type(db) ~= "table" then return end
    db.dungeon = db.dungeon or {}
    db.dungeon.mapPinsHidden = v and true or false
    if M.SyncPins then pcall(M.SyncPins, M) end
    if M.SyncWorldQuestPins then pcall(M.SyncWorldQuestPins) end
    if ns.MapWorldModule and ns.MapWorldModule.ResetPins then
        pcall(ns.MapWorldModule.ResetPins)
    end
    if ns.ExploreMapRefresh then pcall(ns.ExploreMapRefresh) end
end

function M.QuestTakeableOnly()
    local s = DungeonsForeverDB and DungeonsForeverDB.dungeon
    local c = s and s.mapQuestPinsCfg
    if type(c) ~= "table" then return true end
    if type(c.scope) ~= "table" then return true end
    return c.scope.take ~= false
end

function M.SideOK(sd)
    if not sd then return true end
    if sd ~= "A" and sd ~= "H" then return true end
    local ps = DG.PlayerSide and DG.PlayerSide() or nil
    return (not ps) or ps == sd
end

function M.QuestSideOK(qid)
    if not qid then return true end
    local row = DG.QuestRowByID and DG.QuestRowByID(qid)
    local sd = (type(row) == "table") and row[2] or nil
    if sd ~= "A" and sd ~= "H" then
        local ext = ns.EnsureDungeonQuestExtInfo and ns.EnsureDungeonQuestExtInfo() or nil
        local info = (type(ext) == "table") and ext[qid] or nil
        sd = (type(info) == "table") and info.side or nil
    end
    return M.SideOK(sd)
end

function M.QuestClassOK(qid)
    local row = DG.QuestRowByID and DG.QuestRowByID(qid)
    local cls = (type(row) == "table") and row[15] or nil
    if type(cls) ~= "string" or cls == "" then return true end
    if not UnitClass then return true end
    local cn, tok = UnitClass("player")
    if not cn then return true end
    local list = DG.QClassList and DG.QClassList(cls) or nil
    if not list then
        if cn == cls then return true end
        local t = DG.QCLASS_TOKEN and DG.QCLASS_TOKEN[cls]
        return (t and tok and t == tok) and true or false
    end
    for i = 1, #list do
        local s = list[i]
        if s == cn then return true end
        local t = DG.QCLASS_TOKEN and DG.QCLASS_TOKEN[s]
        if t and tok and t == tok then return true end
    end
    return false
end

function M.QuestPinOK(qid)
    if not M.QuestSideOK(qid) then return false end
    if not M.QuestClassOK(qid) then return false end
    if DG.QuestRaceOK and not DG.QuestRaceOK(qid) then return false end
    return true
end

function M.DetailOf(id)
    local list = ns.DungeonData and ns.DungeonData.dungeons
    if type(list) == "table" then
        for i = 1, #list do
            if list[i].id == id then return list[i] end
        end
    end
    return nil
end

function M.DungeonPinName(id)
    local d = M.DetailOf(id)
    return (d and d.name) or id
end

function M.ExtraPinsFor(id, floor)
    local row = id and ns.MapPins and ns.MapPins[id]
    if type(row) ~= "table" then return nil end
    local qp = M.QuestPinsOn()
    local out
    for _, kind in ipairs({ "entrance", "prev", "next", "quest", "object", "rare", "icon", "dungeon" }) do
        if not qp and (kind == "quest" or kind == "icon" or kind == "prev" or kind == "next") then
        else
            local arr = row[kind]
            if type(arr) == "table" then
                for i = 1, #arr do
                    local p = arr[i]
                    if type(p) == "table" and p[1] and p[2] then
                        if kind == "dungeon" then
                            local pf = p[3] or 1
                            if (floor == nil or pf == floor) and type(p[4]) == "string" then
                                out = out or {}
                                out[#out + 1] = {
                                    kind = "dungeon", left = p[1], top = p[2], floor = pf,
                                    id = (p[4] ~= "") and p[4] or nil,
                                    text = (type(p[5]) == "string") and p[5] or "",
                                }
                            end
                        elseif kind == "icon" or kind == "prev" or kind == "next" then
                            local pf = p[3] or 1
                            local sd = (p[5] == "A" or p[5] == "H") and p[5] or nil
                            if (floor == nil or pf == floor) and M.SideOK(sd) then
                                out = out or {}
                                out[#out + 1] = {
                                    kind = kind, left = p[1], top = p[2], floor = pf,
                                    to = (type(p[6]) == "number") and p[6] or nil,
                                    tox = (type(p[7]) == "number") and p[7] or nil,
                                    toy = (type(p[8]) == "number") and p[8] or nil,
                                    text = (type(p[4]) == "string") and p[4] or "",
                                    side = sd,
                                }
                            end
                        else
                            local pf = p[(kind == "rare") and 5 or 4] or 1
                            if (floor == nil or pf == floor) and (kind ~= "quest" or M.QuestPinOK(p[3])) then
                                local txt
                                if kind == "quest" and type(p[5]) == "string" then
                                    txt = p[5]
                                end
                                out = out or {}
                                out[#out + 1] = {
                                    kind = kind, left = p[1], top = p[2], id = p[3],
                                    name = (kind == "rare") and p[4] or nil,
                                    to = (type(p[6]) == "number") and p[6] or nil,
                                    tox = (type(p[7]) == "number") and p[7] or nil,
                                    toy = (type(p[8]) == "number") and p[8] or nil,
                                    text = txt,
                                }
                            end
                        end
                    end
                end
            end
        end
    end
    return out
end

function M.NotePinsFor(id, floor)
    if not M.RouteOn(id) then return nil end
    local row = id and ns.DungeonRouteNote and ns.DungeonRouteNote[id]
    if type(row) ~= "table" then return nil end
    local out
    for fl, arr in pairs(row) do
        if type(arr) == "table" and (floor == nil or fl == floor) then
            for i = 1, #arr do
                local p = arr[i]
                if type(p) == "table" and p[1] and p[2]
                    and M.SideOK((p[4] == "A" or p[4] == "H") and p[4] or nil) then
                    out = out or {}
                    out[#out + 1] = {
                        kind = "note", left = p[1], top = p[2],
                        text = (type(p[3]) == "string") and ns.TR(p[3]) or "",
                    }
                end
            end
        end
    end
    return out
end

function M.HasPins(id)
    if not id then return false end
    if not (M.LayersFor(id) or M.CustomFor(id)) then return false end
    local list = M.PinsFor(id, nil)
    local n = list and #list or 0
    local ex = M.ExtraPinsFor(id, nil)
    if ex then n = n + #ex end
    return (n > 0) and true or false
end

function M.HasKindPins(id, want)
    if not id then return false end
    if not (M.LayersFor(id) or M.CustomFor(id)) then return false end
    if want == "note" then
        local nts = M.NotePinsFor(id, nil)
        return (nts and #nts > 0) and true or false
    end
    if want == "quest" then
        local n = 0
        local ex = M.ExtraPinsFor(id, nil)
        if ex then
            for i = 1, #ex do
                local k = ex[i].kind
                if k == "quest" or k == "icon" then n = n + 1 end
            end
        end
        return (n > 0) and true or false
    end
    if want == "stairs" then
        local n = 0
        local ex = M.ExtraPinsFor(id, nil)
        if ex then
            for i = 1, #ex do
                local k = ex[i].kind
                if k == "prev" or k == "next" then n = n + 1 end
            end
        end
        return (n > 0) and true or false
    end
    local n = 0
    local list = M.PinsFor(id, nil)
    if list then n = n + #list end
    local ex = M.ExtraPinsFor(id, nil)
    if ex then
        for i = 1, #ex do
            if ex[i].kind == "rare" then n = n + 1 end
        end
    end
    return (n > 0) and true or false
end

function M.HasStatePins(id, want)
    if not id or not want then return false end
    local ex = M.ExtraPinsFor(id, nil)
    if not ex then return false end
    for i = 1, #ex do
        local p = ex[i]
        if p.kind == "quest" and type(p.id) == "number" then
            local st = DG.QuestState(p.id)
            if want == "done" then
                if st == "done" then return true end
            elseif st == "active" or st == "ready" then
                return true
            end
        end
    end
    return false
end

function M.HasHiddenQuestPins(id)
    if not id then return false end
    local ex = M.ExtraPinsFor(id, nil)
    if not ex then return false end
    for i = 1, #ex do
        local p = ex[i]
        if p.kind == "icon" then return true end
        if p.kind == "quest" and type(p.id) == "number" then
            if DG.QuestState(p.id) == "todo" then return true end
        end
    end
    return false
end

function M.GuideFor(id, en)
    local g = (ns.DungeonGuide or {})[id]
    local bs = g and g.bosses
    if type(bs) ~= "table" then return nil end
    for i = 1, #bs do
        if bs[i] and bs[i].en == en then return bs[i].text end
    end
    return nil
end

function M.SkillsFor(id, en)
    local row = (ns.BossSkills or {})[id]
    local sk = row and en and row[en]
    if type(sk) ~= "table" or #sk == 0 then return nil end
    return sk
end

M.SKILL_NAME_TO_ID = {
    ["火息术"] = 18435, ["龙翼攻击"] = 18500, ["龙尾扫击"] = 15847, ["顺劈斩"] = 19983,
    ["击退"] = 19633, ["火球术"] = 18392, ["吐息"] = 17086, ["低沉咆哮"] = 22686,
}

function M.GuideSkills(id, en)
    local g = (ns.DungeonGuide or {})[id]
    local bs = g and g.bosses
    if type(bs) ~= "table" then return nil end
    local TOID = M.SKILL_NAME_TO_ID
    for i = 1, #bs do
        local b = bs[i]
        if b and b.en == en and type(b.skills) == "table" then
            local out = {}
            for k = 1, #b.skills do
                local row = b.skills[k]
                out[k] = { name = row[1], text = row[2], id = TOID[row[1]] }
            end
            return out
        end
    end
    return nil
end

local SKILL_TIP_META = {
    "码距离$", "施法时间$", "^瞬发$", "^冷却时间", "法力值$", "^%d+%.?%d*%%基础法力值$",
    " yd range$", " sec cast$", " sec cooldown$", " of base mana$", "^Instant$",
    "^法术 ID$", "^图标 ID$", "^Spell ID$", "^Icon ID$",
}
function M.SpellTipDesc(sid)
    if type(sid) ~= "number" then return nil end
    if not (GameTooltip and GameTooltip.SetSpellByID) then return nil end
    local ok = pcall(GameTooltip.SetSpellByID, GameTooltip, sid)
    if not ok then return nil end
    local out
    for i = 2, 32 do
        local fs = _G["GameTooltipTextLeft" .. i]
        if not (fs and fs.GetText) then break end
        local t = fs:GetText()
        if type(t) == "string" and t ~= "" then
            local meta = false
            for _, p in ipairs(SKILL_TIP_META) do
                if t:find(p) then meta = true break end
            end
            if not meta then out = t break end
        end
    end
    GameTooltip:ClearLines()
    return out
end

M._spellCache = {}
function M.SpellRowFor(sid, fbName, fbDesc, fbIcon)
    if type(sid) ~= "number" then return fbName, fbIcon, fbDesc end
    local c = M._spellCache[sid]
    if c == nil then
        local nm, ic
        if GetSpellInfo then
            local ok, n1, _r, n3 = pcall(GetSpellInfo, sid)
            if ok then nm, ic = ns.Dot(n1), n3 end
        end
        if not nm and C_Spell and C_Spell.GetSpellInfo then
            local ok, info = pcall(C_Spell.GetSpellInfo, sid)
            if ok and type(info) == "table" then
                nm, ic = ns.Dot(info.name), info.iconID
            end
        end
        if not ic and C_Spell and C_Spell.GetSpellTexture then
            local ok, tid = pcall(C_Spell.GetSpellTexture, sid)
            if ok then ic = tid end
        end
        if not ic and GetSpellTexture then
            local ok, tid = pcall(GetSpellTexture, sid)
            if ok then ic = tid end
        end
        local d
        if C_Spell and C_Spell.GetSpellDescription then
            local ok, t = pcall(C_Spell.GetSpellDescription, sid)
            if ok and type(t) == "string" then d = t end
        end
        if not d and GetSpellDescription then
            local ok, t = pcall(GetSpellDescription, sid)
            if ok and type(t) == "string" then d = t end
        end
        if d then
            d = d:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
            d = d:gsub("^%s+", ""):gsub("%s+$", "")
            if d == "" then d = nil end
        end
        if not d then d = M.SpellTipDesc(sid) end
        c = {
            name = (type(nm) == "string" and nm ~= "" and nm) or nil,
            icon = ((type(ic) == "string" and ic ~= "" and ic)
                    or (type(ic) == "number" and ic > 0 and ic)) or nil,
            desc = d,
        }
        M._spellCache[sid] = (c.name or c.icon or c.desc) and c or false
    end
    if c == false then return fbName, fbIcon, fbDesc end
    return c.name or fbName, c.icon or fbIcon, c.desc or fbDesc
end

function M.ShowSpellTip(owner, sid)
    if not sid then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    local native = false
    if GameTooltip.SetSpellByID then
        local ok = pcall(GameTooltip.SetSpellByID, GameTooltip, sid)
        if ok then
            GameTooltip:Show()
            local n = GameTooltip.NumLines and GameTooltip:NumLines() or 0
            native = (type(n) == "number" and n > 1)
        end
    end
    if not native and GameTooltip.SetHyperlink then
        local ok = pcall(GameTooltip.SetHyperlink, GameTooltip, "spell:" .. tostring(sid))
        if ok then
            GameTooltip:Show()
            local n = GameTooltip.NumLines and GameTooltip:NumLines() or 0
            native = (type(n) == "number" and n > 1)
        end
    end
    if native then
        GameTooltip:Show()
    else
        GameTooltip:Hide()
    end
end

function M.FitBox(aw, ah)
    if type(aw) ~= "number" or type(ah) ~= "number" or aw <= 0 or ah <= 0 then return 1, 1, 0, 0 end
    local s = math.min(aw / M.ART_W, ah / M.ART_H)
    local w = math.floor(M.ART_W * s)
    local h = math.floor(M.ART_H * s)
    if w < 1 then w = 1 end
    if h < 1 then h = 1 end
    return w, h, math.floor((aw - w) / 2), math.floor((ah - h) / 2)
end

function M.Box()
    return M.MAP_W, M.MAP_W, M.MAP_H, 0, M.HDR_CARD_H + M.HDR_GAP
end

function M.Layout(cw, ch)
    local out = {}
    if type(cw) ~= "number" or type(ch) ~= "number" or cw <= 0 or ch <= 0 then return out end
    local sx, sy = cw / M.ART_W, ch / M.ART_H
    for n = 1, M.N do
        local col = (n - 1) % M.COLS
        local row = math.floor((n - 1) / M.COLS)
        local x0, x1 = col * M.TILE, (col + 1) * M.TILE
        local y0, y1 = row * M.TILE, (row + 1) * M.TILE
        if x1 > M.ART_W then x1 = M.ART_W end
        if y1 > M.ART_H then y1 = M.ART_H end
        if x1 > x0 and y1 > y0 then
            out[#out + 1] = {
                n = n,
                x = x0 * sx, y = y0 * sy,
                w = (x1 - x0) * sx, h = (y1 - y0) * sy,
                u0 = (x0 - col * M.TILE) / M.TILE, u1 = (x1 - col * M.TILE) / M.TILE,
                v0 = (y0 - row * M.TILE) / M.TILE, v1 = (y1 - row * M.TILE) / M.TILE,
            }
        end
    end
    return out
end

function M.PaintQuestPin(bt, key, a, style)
    local world = (style == "world")
    local col = M.PIN_QUEST_DISC[key] or M.PIN_QUEST_DISC.todo
    local ink = DG.Q_MARK_INK[key] or DG.Q_MARK_INK.todo
    local rim = M.PIN_QUEST_RIM_RGB
    local sym = M.PIN_QUEST_SYM[key] or M.PIN_QUEST_SYM.todo
    if world then
        col = M.PIN_WORLD_DISC[key] or M.PIN_WORLD_DISC.todo
        ink = M.PIN_WORLD_INK[key] or M.PIN_WORLD_INK.todo
        rim = M.PIN_WORLD_RIM_RGB
        sym = M.PIN_WORLD_SYM[key] or M.PIN_WORLD_SYM.todo
    end
    a = a or 1
    bt.dot:SetShown(true)
    bt.dot:SetTexture(M.PIN_QUEST_DISC_TEX)
    bt.dot:SetVertexColor(_G.DF_NS.VisualComp.RGB(col[1], col[2], col[3], a))
    bt.rim:SetShown(true)
    bt.rim:SetTexture(M.PIN_QUEST_RIM_TEX)
    bt.rim:SetVertexColor(_G.DF_NS.VisualComp.RGB(rim[1], rim[2], rim[3], 1))
    bt.sym:SetTexture(sym)
    bt.sym:SetVertexColor(_G.DF_NS.VisualComp.RGB(ink[1], ink[2], ink[3], a))
    bt.sym:SetShown(true)
end

local function BuildPins()
    local frame = M.frame
    if not frame or frame.__pinsReady then return end
    frame.__pinsReady = true
    local pins = frame.pins
    local pinBtns = {}
    local pinText = CreateFrame("Frame", nil, pins)
    pinText:SetAllPoints()
    pinText:SetFrameLevel(pins:GetFrameLevel() + 1)
    frame.pinText = pinText
    local function makePin(idx)
        local bt = CreateFrame("Button", nil, pins)
        bt:SetSize(M.PIN_SIZE, M.PIN_SIZE)
        bt.__idx = idx
        bt.nm = MakeFS(pinText, 12, C_GOLD, "CENTER")
        bt.nm:SetFont(FPath(bt.nm), 12, "OUTLINE")
        bt.nm:SetShadowColor(0, 0, 0, 1)
        bt.nm:SetShadowOffset(1, -1)
        bt.dot = bt:CreateTexture(nil, "OVERLAY")
        bt.dot:SetPoint("CENTER", bt, "CENTER", 0, 0)
        bt.dot:SetSize(M.PIN_SIZE, M.PIN_SIZE)
        bt.dot:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Pins\\BossSkull")
        bt.dot:SetVertexColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0))
        if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(bt.dot) end
        bt.rim = bt:CreateTexture(nil, "OVERLAY", nil, 1)
        bt.rim:SetAllPoints(bt.dot)
        bt.rim:SetTexture(M.PIN_QUEST_RIM_TEX)
        bt.rim:SetVertexColor(_G.DF_NS.VisualComp.RGB(M.PIN_QUEST_RIM_RGB[1], M.PIN_QUEST_RIM_RGB[2], M.PIN_QUEST_RIM_RGB[3]))
        bt.rim:Hide()
        bt.sym = bt:CreateTexture(nil, "OVERLAY", nil, 2)
        bt.sym:SetAllPoints(bt.dot)
        bt.sym:Hide()
        bt.entry = bt:CreateTexture(nil, "ARTWORK", nil, 2)
        bt.entry:SetPoint("CENTER", bt, "CENTER", 0, 0)
        bt.entry:SetSize(M.PIN_SIZE * 0.62, M.PIN_SIZE * 0.62)
        bt.entry:SetTexture(M.PIN_DOOR_TEX)
        pcall(bt.entry.SetAtlas, bt.entry, "dungeon")
        bt.entry:Hide()
        bt.__glow = bt:CreateTexture(nil, "BACKGROUND", nil, -1)
        bt.__glow:SetTexture(M.PIN_GLOW_TEX)
        bt.__glow:SetBlendMode("ADD")
        bt.__glow:SetSize(M.PIN_SIZE * M.PIN_GLOW_K, M.PIN_SIZE * M.PIN_GLOW_K)
        bt.__glow:SetPoint("CENTER", bt, "CENTER", 0, 0)
        bt.__glow:Hide()
        bt.__ring = bt:CreateTexture(nil, "BACKGROUND", nil, -2)
        bt.__ring:SetTexture(M.PIN_RING_TEX)
        bt.__ring:SetBlendMode("ADD")
        bt.__ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(M.PIN_RING_RGB[1], M.PIN_RING_RGB[2], M.PIN_RING_RGB[3]))
        bt.__ring:SetSize(M.PIN_SIZE * M.PIN_RING_K, M.PIN_SIZE * M.PIN_RING_K)
        bt.__ring:SetPoint("CENTER", bt, "CENTER", 0, 0)
        bt.__ring:Hide()
        bt.__av = CreateFrame("Frame", nil, bt)
        bt.__av:SetSize(M.PIN_MIN, M.PIN_MIN)
        bt.__av:SetPoint("CENTER", bt, "CENTER", 0, 0)
        bpBuild(bt.__av)
        bt.__av:Hide()
        bt.nm:SetPoint("TOP", bt.dot, "BOTTOM", 0, -2)
        bt:SetScript("OnClick", function(self) M.Select(self.__en) end)
        bt:Hide()
        return bt
    end
    local function ensurePins(n)
        if n > M.MAX_PINS then n = M.MAX_PINS end
        for k = #pinBtns + 1, n do pinBtns[k] = makePin(k) end
    end
    ensurePins(16)
    frame.ensurePins = ensurePins
    frame.pinBtns = pinBtns
    if ns.MapPlayer then ns.MapPlayer.Attach(frame) end
end

local function StyleMapBossRow(r, bronze, hover)
    if not (r and r.__handbookRow) then return end
    if bronze then
        PiecesSetShown(r.__borderPieces, false)
        if r.__card then PiecesSetShown(r.__card, false) end
        if ns.ForeverSkin and ns.ForeverSkin.CardState then
            ns.ForeverSkin.CardState(r, hover and "hover" or "norm")
        end
    else
        PiecesSetShown(r.__borderPieces, true)
        local c = r.__bossColor
        if c then
            for _, t in ipairs(r.__borderPieces or {}) do
                t:SetVertexColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
            end
        end
        if ns.ForeverSkin and ns.ForeverSkin.CardState then ns.ForeverSkin.CardState(r, "norm") end
        PiecesSetShown(r.__hl, hover and true or false)
    end
end

local function BuildListRows(host)
    local frame = host or M.SideHost or M.frame
    if not frame or frame.__listReady then return end
    frame.__listReady = true
    local listChild, innerW = frame.listChild, frame.innerW
    local listRows = {}
    local function makeListRow(idx)
        local r = CreateFrame("Button", nil, listChild)
        r:SetSize(innerW, M.LIST_H)
        r.__av = CreateFrame("Frame", nil, r)
        r.__av:SetSize(32, 32)
        r.__av:SetPoint("LEFT", r, "LEFT", 6, 0)
        bpBuild(r.__av)
        r.fs = MakeFS(r, 14, C_TEXT, "LEFT")
        r.fs:SetPoint("LEFT", r.__av, "RIGHT", 6, 0)
        r.fs:SetPoint("RIGHT", r, "RIGHT", -6, 0)
        r.lvBadge = CreateFrame("Frame", nil, r)
        r.lvBadge:SetSize(18, 18)
        r.lvBadge:SetPoint("CENTER", r.__av, "BOTTOMLEFT", 6, 5)
        r.lvBadge:SetFrameLevel((r.__av:GetFrameLevel() or 1) + 6)
        r.lvBadge.bg = r.lvBadge:CreateTexture(nil, "ARTWORK")
        r.lvBadge.bg:SetAllPoints()
        r.lvBadge.bg:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\LibHUI\\HUICircle")
        r.lvBadge.bg:SetVertexColor(0, 0, 0, 0.82)
        r.lv = MakeFS(r.lvBadge, 10, C_TEXT, "CENTER")
        r.lv:SetAllPoints()
        r.lvBadge:Hide()
        r.npc = MakeFS(r, 12, C_GREY, "LEFT")
        r.npc:Hide()
        if ns.hui and ns.hui.MakeSolidChip and ns.hui.ChipH then
            r.rare = ns.hui.MakeSolidChip(r, (r:GetFrameLevel() or 0) + 2, ns.hui.ChipH(14))
            ns.hui.PaintSolidChip(r.rare, L["稀有"], RARE_INK)
            r.rare:SetPoint("RIGHT", r, "RIGHT", -6, 0)
        end
        if ns.hui and ns.hui.BuildRoundBorder then
            r.__borderPieces = ns.hui.BuildRoundBorder(r, 6, { 1, 1, 1, 0.9 }, r, "BORDER", "both", 1)
        end
        if ns.hui and ns.hui.BuildRoundedBG then
            r.__card = FlattenPieces(ns.hui.BuildRoundedBG(r, 6,
                { 0.10, 0.078, 0.058, 1 }, "both", false, nil, true))
            PiecesSetShown(r.__card, false)
            r.__hl = FlattenPieces(ns.hui.BuildRoundedBG(r, M.ROW_RADIUS,
                { 1, 1, 1, DG.LOOT_CARD_BG_HOVER }, "both"))
            PiecesSetShown(r.__hl, false)
        end
        if not frame.__mapWin and ns.ForeverSkin and ns.ForeverSkin.Register then
            ns.ForeverSkin.Register(r, "card", { plain = true })
            if ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(r) end
            r.__handbookRow = true
        end
        r.__idx = idx
        r.__frame = frame
        r:SetScript("OnClick", function(self) M.Select(self.__en, self.__frame) end)
        r:SetScript("OnEnter", function(self)
            U.dungeonMapHover = self
            self.__over = true
            if self.__handbookRow and ns.ForeverSkin then
                PiecesSetShown(self.__hl, not ns.ForeverSkin.IsActive())
                StyleMapBossRow(self, ns.ForeverSkin.IsActive(), true)
            else
                PiecesSetShown(self.__hl, true)
            end
        end)
        r:SetScript("OnLeave", function(self)
            if U.dungeonMapHover == self then U.dungeonMapHover = nil end
            self.__over = false
            PiecesSetShown(self.__hl, false)
            if self.__handbookRow and ns.ForeverSkin then StyleMapBossRow(self, ns.ForeverSkin.IsActive(), false) end
        end)
        r:Hide()
        return r
    end
    local function ensureListRows(n)
        if n > M.MAX_LIST then n = M.MAX_LIST end
        for k = #listRows + 1, n do listRows[k] = makeListRow(k) end
    end
    ensureListRows(8)
    frame.ensureListRows = ensureListRows
    if frame.qToggleOK then
        local qToggle = Host.NewButton(listChild, L["任务"], 96, 20, 14)
        qToggle:SetPoint("TOPRIGHT", listChild, "TOPRIGHT", 0, 0)
        qToggle:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:ClearLines()
            GameTooltip:AddLine(L["查看已接取的本副本任务"], 1, 1, 1, true)
            GameTooltip:Show()
        end)
        qToggle:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
        qToggle:SetScript("OnClick", function()
            if not frame then return end
            frame.sideQuests = true
            frame.__syncSig = nil
            if frame.__mapWin then frame.__detailEn = nil else M.detailEn = nil end
            ns.PlaySound(1)
            local MWm = ns.MapWindowModule
            if frame.__mapWin and MWm and MWm.Sync then MWm.Sync() else M.SyncSide(frame) end
        end)
        frame.qToggle = MakePair(frame, qToggle, listChild, 96, 22)
    end
    frame.listRows = listRows
end

local function BuildBlocks(host)
    local frame = host or M.SideHost or M.frame
    if not frame or frame.__blocksReady then return end
    frame.__blocksReady = true
    local detChild, innerW = frame.detChild, frame.innerW
    local detScroll = frame.detScroll
    local blocks = {}
    for i = 1, 3 do
        local b = CreateFrame("Frame", nil, detChild)
        b:EnableMouse(false)
        if ns.hui and ns.hui.BuildRoundedBG then
            local basePieces, baseBorder = ns.hui.BuildRoundedBG(b, M.BLK_RADIUS, { 1, 1, 1, M.BLK_BG }, "both", true, 1)
            b.__basePieces, b.__baseBorder = basePieces, baseBorder
            b.__card = FlattenPieces(ns.hui.BuildRoundedBG(b, M.BLK_RADIUS, CARD_FILL, "both", false, nil, true))
            if ns.hui.BuildRoundBorder then
                b.__cardBorder = ns.hui.BuildRoundBorder(b, M.BLK_RADIUS, CARD_EDGE, b, "BORDER", "both", 1)
            end
            PiecesSetShown(b.__card, false)
            PiecesSetShown(b.__cardBorder, false)
        end
        b.hit = CreateFrame("Button", nil, b)
        b.hit:RegisterForClicks("LeftButtonUp")
        b.hit:SetHeight(M.BLK_MIN_H)
        b.arrD = b:CreateTexture(nil, "ARTWORK")
        b.arrD:SetSize(M.BLK_ARROW, M.BLK_ARROW)
        b.arrD:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\textures\\arrow.tga")
        b.arrD:SetRotation(math.pi)
        b.arrU = b:CreateTexture(nil, "ARTWORK")
        b.arrU:SetSize(M.BLK_ARROW, M.BLK_ARROW)
        b.arrU:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\textures\\arrow.tga")
        for _, at in ipairs({ b.arrD, b.arrU }) do
            at:SetVertexColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GOLD)))
            at:SetPoint("TOPLEFT", b, "TOPLEFT", M.BLK_PAD, -(M.BLK_TITLE_TOP + 4))
        end
        b.hit:SetScript("OnClick", function(self)
            local key = self.__key
            if not key then return end
            local c = M.CardClosed()
            c[key] = not c[key] or nil
            ns.PlaySound(1)
            M.SyncSide()
        end)
        b.hit:SetScript("OnEnter", function(self)
            if not self.__key then return end
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:ClearLines()
            GameTooltip:AddLine(L["点击折叠 / 展开该组"], 1, 1, 1, true)
            GameTooltip:Show()
        end)
        b.hit:SetScript("OnLeave", function() GameTooltip:Hide() end)
        b.hit:EnableMouseWheel(true)
        b.hit:SetScript("OnMouseWheel", function(self, delta)
            M.WheelScroll(detScroll, detChild, delta)
        end)
        b:Hide()
        blocks[i] = b
    end
    local blkLoot, blkSkill, blkGuide = blocks[1], blocks[2], blocks[3]
    blkLoot.hit.__key, blkSkill.hit.__key, blkGuide.hit.__key = "loot", "skill", "guide"

    local detLtTtl = MakeFS(blkLoot, 14, C_GOLD, "LEFT")
    detLtTtl:SetText(L["掉落"])
    local detLtCnt = MakeFS(blkLoot, 14, C_GREY, "RIGHT")
    local detLtNote = MakeFS(blkLoot, 14, C_GREY, "LEFT")
    detLtNote:SetText(L["暂无掉落数据"])
    detLtNote:Hide()

    local detSkTtl = MakeFS(blkSkill, 14, C_GOLD, "LEFT")
    detSkTtl:SetText(L["boss技能"])

    local detGdTtl = MakeFS(blkGuide, 14, C_GOLD, "LEFT")
    detGdTtl:SetText(L["攻略"])
    local detGd = MakeFS(blkGuide, 14, C_TEXT, "LEFT")
    detGd:SetWidth(innerW - M.BLK_PAD * 2)
    detGd:SetWordWrap(true)
    frame.blkLoot, frame.blkSkill, frame.blkGuide = blkLoot, blkSkill, blkGuide
    frame.detLtTtl, frame.detLtCnt, frame.detLtNote = detLtTtl, detLtCnt, detLtNote
    frame.detSkTtl = detSkTtl
    frame.detGdTtl, frame.detGd = detGdTtl, detGd
    frame.blkList = blocks
end

local function ApplyBlockSkin(frame, native)
    local list = frame and frame.blkList
    if not list then return end
    for i = 1, #list do
        local b = list[i]
        if b.__card then
            PiecesSetShown(b.__basePieces, not native)
            PiecesSetShown(b.__baseBorder, not native)
            PiecesSetShown(b.__card, native)
            PiecesSetShown(b.__cardBorder, native)
        end
    end
end

local function BuildSideRows(host)
    local frame = host or M.SideHost or M.frame
    if not frame or frame.__rowsReady then return end
    frame.__rowsReady = true
    local innerW = frame.innerW
    local blkLoot, blkSkill = frame.blkLoot, frame.blkSkill
    local rowW = innerW - M.BLK_PAD * 2
    local lootRows = {}
    for i = 1, M.MAX_LOOT do
        local r = CreateFrame("Button", nil, blkLoot)
        r:SetSize(rowW, M.CARD_H)
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(M.CARD_ICON, M.CARD_ICON)
        r.icon:SetPoint("LEFT", r, "LEFT", 6, 0)
        r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(r.icon) end
        r.name = MakeFS(r, M.CARD_FS_NAME, C_TEXT, "LEFT")
        r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 6 + M.CARD_ICON + 6, -7)
        r.name:SetWordWrap(false)
        r.tp = MakeFS(r, M.CARD_FS_META, C_GREY, "LEFT")
        r.tp:SetPoint("TOPLEFT", r, "TOPLEFT", 6 + M.CARD_ICON + 6, -24)
        r.ch = MakeFS(r, M.CARD_FS_META, C_GREY, "RIGHT")
        r.ch:SetPoint("TOPRIGHT", r, "TOPRIGHT", -6, -7)
        r.tag = MakeFS(r, M.CARD_FS_META, { 0.42, 0.94, 0.62 }, "RIGHT")
        r.tag:SetText(L["新"])
        r.tag:SetPoint("TOPRIGHT", r, "TOPRIGHT", -6, -24)
        r.name:SetWidth(rowW - (6 + M.CARD_ICON + 6) - 34)
        if ns.hui and ns.hui.BuildRoundedBG then
            r.__hl = FlattenPieces(ns.hui.BuildRoundedBG(r, M.ROW_RADIUS,
                { 1, 1, 1, DG.LOOT_CARD_BG_HOVER }, "both", true, 1, true))
            PiecesSetShown(r.__hl, false)
        end
        r:SetScript("OnEnter", function(self)
            U.dungeonMapHover = self
            PiecesSetShown(self.__hl, true)
            if self.__it then DG.ShowItemTip(self, self.__it) end
        end)
        r:SetScript("OnLeave", function(self)
            if U.dungeonMapHover == self then U.dungeonMapHover = nil end
            PiecesSetShown(self.__hl, false)
            GameTooltip:Hide()
        end)
        r:SetScript("OnClick", function(self, button) DG.ItemShiftClick(self, button) end)
        r:Hide()
        lootRows[i] = r
    end

    local skW = rowW - 6
    local skillRows = {}
    for i = 1, M.MAX_SKILL do
        local r = CreateFrame("Button", nil, blkSkill)
        r:SetSize(skW, M.CARD_H)
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(M.CARD_ICON, M.CARD_ICON)
        r.icon:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0)
        r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(r.icon) end
        r.fs = MakeFS(r, 14, C_TEXT, "LEFT")
        r.fs:SetWidth(skW - M.CARD_ICON - 6)
        r.fs:SetWordWrap(true)
        r.fs:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 6, 0)
        r.ds = MakeFS(r, 14, C_TEXT, "LEFT")
        r.ds:SetWidth(skW - M.CARD_ICON - 6)
        r.ds:SetWordWrap(true)
        r.ds:SetPoint("TOPLEFT", r.fs, "BOTTOMLEFT", 0, -2)
        r:SetScript("OnEnter", function(self)
            if self.__sid then M.ShowSpellTip(self, self.__sid) end
        end)
        r:SetScript("OnLeave", function() GameTooltip:Hide() end)
        r:Hide()
        skillRows[i] = r
    end
    frame.lootRows, frame.skillRows = lootRows, skillRows
end

local function BuildQuestRows(host)
    local frame = host or M.SideHost or M.frame
    if not frame or frame.__questsReady then return end
    frame.__questsReady = true
    local listChild, innerW = frame.listChild, frame.innerW
    local qBack = Host.NewButton(listChild, L["全部首领"], 96, 20, 14)
    qBack:SetScript("OnClick", function()
        frame.sideQuests = nil
        M.ShowList(frame)
    end)
    qBack:SetPoint("TOPRIGHT", listChild, "TOPRIGHT", 0, 0)
    local qNote = MakeFS(listChild, 14, C_GREY, "LEFT")
    qNote:SetPoint("TOPLEFT", listChild, "TOPLEFT", 2, -26)
    qNote:SetWidth(innerW - 4)
    qNote:SetWordWrap(true)
    qNote:SetText(L["尚未接取与这个副本相关的任务"])
    qNote:Hide()
    local rows = {}
    local function makeQuestRow()
        local r = CreateFrame("Button", nil, listChild)
        r:SetSize(innerW, 40)
        r:RegisterForClicks("LeftButtonUp")
        if ns.hui and ns.hui.BuildRoundedBG then
            ns.hui.BuildRoundedBG(r, M.ROW_RADIUS, { 1, 1, 1, M.BLK_BG }, "both", true, 1)
            r.__card = FlattenPieces(ns.hui.BuildRoundedBG(r, M.ROW_RADIUS, CARD_FILL, "both", false, nil, true))
            if ns.hui.BuildRoundBorder then
                r.__cardBorder = ns.hui.BuildRoundBorder(r, M.ROW_RADIUS, CARD_EDGE, r, "BORDER", "both", 1)
            end
            PiecesSetShown(r.__card, false)
            PiecesSetShown(r.__cardBorder, false)
        end
        r.ic = r:CreateTexture(nil, "ARTWORK")
        r.ic:SetSize(20, 20)
        r.ic:SetPoint("LEFT", r, "LEFT", 10, 0)
        r.ic:Hide()
        r.icg = r:CreateTexture(nil, "OVERLAY")
        r.icg:SetSize(20, 20)
        r.icg:SetPoint("LEFT", r.ic, "LEFT", 0, 0)
        r.icg:Hide()
        r.name = MakeFS(r, 14, C_TEXT, "LEFT")
        r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 38, -8)
        r.name:SetWordWrap(false)
        r.name:SetWidth(innerW - 58)
        r.st = MakeFS(r, 12, C_GREY, "RIGHT")
        r.st:SetPoint("TOPRIGHT", r, "TOPRIGHT", -10, -9)
        r.st:SetWordWrap(false)
        r.st:Hide()
        r.nameSk = r:CreateTexture(nil, "OVERLAY")
        r.nameSk:SetTexture("Interface\\Buttons\\WHITE8X8")
        r.nameSk:SetHeight(1)
        r.nameSk:SetPoint("LEFT", r.name, "LEFT", 0, 0)
        r.nameSk:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.62, 0.62, 0.62, 0.9))
        r.nameSk:Hide()
        r.objs = {}
        r.objSk = {}
        for j = 1, 8 do
            local fs = MakeFS(r, 13, C_GREY, "LEFT")
            fs:SetWidth(innerW - 58)
            fs:SetWordWrap(true)
            fs:Hide()
            r.objs[j] = fs
            local sk = r:CreateTexture(nil, "OVERLAY")
            sk:SetTexture("Interface\\Buttons\\WHITE8X8")
            sk:SetHeight(1)
            sk:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.62, 0.62, 0.62, 0.9))
            sk:Hide()
            r.objSk[j] = sk
        end
        if ns.hui and ns.hui.BuildRoundedBG then
            r.__hl = FlattenPieces(ns.hui.BuildRoundedBG(r, M.ROW_RADIUS,
                { 1, 1, 1, DG.LOOT_CARD_BG_HOVER }, "both", true, 1, true))
            PiecesSetShown(r.__hl, false)
        end
        r:SetScript("OnEnter", function(self)
            PiecesSetShown(self.__hl, true)
            M.QuestPinHint(self.__qid, true)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:ClearLines()
            _G.DF_NS.VisualComp.AddLine(GameTooltip, L["点击查看任务详情"], 0.7, 0.7, 0.7, true)
            GameTooltip:Show()
        end)
        r:SetScript("OnLeave", function(self)
            PiecesSetShown(self.__hl, false)
            M.QuestPinHint(nil, false)
            GameTooltip:Hide()
        end)
        r:SetScript("OnClick", function(self)
            if self.__qid and M.GotoQuest then M.GotoQuest(self.__qid, true) end
        end)
        r:Hide()
        return r
    end
    local function ensureQuestRows(n)
        if n > M.MAX_QLIST then n = M.MAX_QLIST end
        for k = #rows + 1, n do rows[k] = makeQuestRow() end
    end
    frame.ensureQuestRows = ensureQuestRows
    frame.qBack = MakePair(frame, qBack, listChild, 96, 22)
    frame.qNote = qNote
    frame.questRows = rows
end

local function BuildFinal()
    local frame = M.frame
    if not frame or frame.__poolsReady then return end
    frame.__poolsReady = true
    if frame:IsShown() then M.Paint(M.curD) end
    if M.SyncSide then pcall(M.SyncSide, frame) end
end
M.EnsurePins = BuildPins
M.EnsureListRows = BuildListRows
M.EnsureBlocks = BuildBlocks
M.EnsureSideRows = BuildSideRows
M.EnsureQuestRows = BuildQuestRows
M.EnsureFinal = BuildFinal

function M.EnsureSideReady(frame)
    if not frame then return false end
    if not frame.__listReady then M.EnsureListRows(frame) end
    if not frame.__blocksReady then M.EnsureBlocks(frame) end
    if not frame.__rowsReady then M.EnsureSideRows(frame) end
    return (frame.__listReady and frame.__blocksReady and frame.__rowsReady) and true or false
end

local function MakeSideBar(side, scroll, child)
    if not (side and scroll and child) then return nil end
    local bar = CreateFrame("Slider", nil, side, "UIPanelScrollBarTemplate")
    bar.__scroll = scroll
    bar.__child = child
    bar:SetScript("OnValueChanged", function(self, value)
        if self.__sync then return end
        local sc = self.__scroll
        if sc and type(value) == "number" then sc:SetVerticalScroll(value) end
    end)
    bar:SetWidth(16)
    bar:SetPoint("TOPRIGHT", side, "TOPRIGHT", -3, -18)
    bar:SetPoint("BOTTOMRIGHT", side, "BOTTOMRIGHT", -3, 18)
    for _, k in ipairs({ bar:GetChildren() }) do k:Hide() end
    local track = bar:CreateTexture(nil, "BACKGROUND")
    track:SetAllPoints(bar)
    track:SetColorTexture(1, 1, 1, 0.08)
    local thumb = bar:GetThumbTexture()
    if thumb then
        thumb:SetTexture("Interface\\Buttons\\WHITE8X8")
        thumb:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.62, 0.51, 0.24, 1))
        thumb:SetSize(10, 36)
    end
    bar:SetMinMaxValues(0, 1)
    bar:SetValueStep(1)
    bar:SetValue(0)
    bar:Hide()
    scroll.__bar = bar
    scroll.__child = child
    return bar
end

function M.BuildSide(f, w, h, withBar, bgLayer, noCard, qOK)
    if not f then return end
    f.qToggleOK = qOK and true or nil
    local side = CreateFrame("Frame", nil, f, "BackdropTemplate")
    side:SetSize(w, h)
    side:EnableMouse(true)
    side:EnableMouseWheel(true)
    if not noCard then
        if ns.hui and ns.hui.BuildRoundedBG then
            ns.hui.BuildRoundedBG(side, M.BLK_RADIUS, bgLayer or ns.hui.layer.L2, "both", true, 1)
        else
            side:SetBackdrop({
                bgFile = "Interface\\Buttons\\WHITE8X8",
                edgeFile = "Interface\\Buttons\\WHITE8X8",
                edgeSize = 1,
            })
            side:SetBackdropColor(1, 1, 1, 0.03)
            side:SetBackdropBorderColor(1, 1, 1, 0.10)
        end
    end
    side:Hide()

    local barW = withBar and 16 or 0
    local innerW = w - M.SIDE_PAD * 2 - barW

    local listScroll = CreateFrame("ScrollFrame", nil, side)
    listScroll:SetPoint("TOPLEFT", side, "TOPLEFT", M.SIDE_PAD, -M.SIDE_PAD)
    listScroll:SetPoint("BOTTOMRIGHT", side, "BOTTOMRIGHT", -(M.SIDE_PAD + barW), M.SIDE_PAD)
    local listChild = CreateFrame("Frame", nil, listScroll)
    listChild:SetSize(innerW, 10)
    listScroll:SetScrollChild(listChild)
    listScroll:EnableMouseWheel(true)
    listScroll:SetScript("OnMouseWheel", function(self, delta)
        M.WheelScroll(self, listChild, delta)
    end)
    local hdrLogo = listChild:CreateTexture(nil, "ARTWORK")
    hdrLogo:SetTexture(M.LOGO_TEX)
    hdrLogo:SetSize(M.LOGO_SIZE, M.LOGO_SIZE)
    hdrLogo:SetPoint("TOPLEFT", listChild, "TOPLEFT", 0, M.LOGO_LIFT)

    local listHdr = MakeFS(listChild, 14, C_GOLD, "LEFT")
    listHdr:SetPoint("TOPLEFT", listChild, "TOPLEFT", M.LOGO_SIZE + 6, -3)
    listHdr:SetText(L["首领"])

    local listNote = MakeFS(listChild, 14, C_GREY, "LEFT")
    listNote:SetPoint("TOPLEFT", listChild, "TOPLEFT", 2, -26)
    listNote:SetWidth(innerW - 4)
    listNote:SetWordWrap(true)
    listNote:SetText(L["尚未收录这个副本的 boss 名单，数据补上后会自动出现。"])
    listNote:Hide()

    local detScroll = CreateFrame("ScrollFrame", nil, side)
    detScroll:SetPoint("TOPLEFT", side, "TOPLEFT", M.SIDE_PAD, -M.SIDE_PAD)
    detScroll:SetPoint("BOTTOMRIGHT", side, "BOTTOMRIGHT", -(M.SIDE_PAD + barW), M.SIDE_PAD)
    local detChild = CreateFrame("Frame", nil, detScroll)
    detChild:SetSize(innerW, 10)
    detScroll:SetScrollChild(detChild)
    detScroll:EnableMouseWheel(true)
    detScroll:SetScript("OnMouseWheel", function(self, delta)
        M.WheelScroll(self, detChild, delta)
    end)

    local function HostOf(region)
        local f = region
        while f do
            if f.__mapWin then return f end
            if f == M.frame then return nil end
            f = f:GetParent()
        end
        return nil
    end

    local detBack = Host.NewButton(detChild, L["全部首领"], 96, 24, 14)
    detBack:SetScript("OnClick", function(self) M.ShowList(HostOf(self)) end)
    detBack:SetPoint("TOPRIGHT", detChild, "TOPRIGHT", 0, 0)
    local backChev = detBack:CreateTexture(nil, "OVERLAY")
    backChev:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\BackChevron.tga")
    backChev:SetSize(12, 12)
    backChev:SetPoint("LEFT", detBack, "LEFT", 8, 0)
    local backFS = detBack:GetFontString()
    if backFS then
        backFS:ClearAllPoints()
        backFS:SetPoint("CENTER", detBack, "CENTER", 6, 0)
    end

    local detName = MakeFS(detChild, 16, C_GOLD, "LEFT")
    detName:SetWordWrap(false)

    if barW > 0 then
        f.listBar = MakeSideBar(side, listScroll, listChild)
        f.detBar = MakeSideBar(side, detScroll, detChild)
    end

    f.innerW = innerW
    f.side = side
    f.listScroll = listScroll
    f.listChild = listChild
    f.listHdr = listHdr
    f.hdrLogo = hdrLogo
    f.listNote = listNote
    f.detScroll = detScroll
    f.detChild = detChild
    f.detBack = MakePair(f, detBack, detChild, 96, 24)
    f.detName = detName
    f.detChildW = innerW - M.BLK_PAD * 2

    local prev = M.SideHost
    M.SideHost = f
    M.EnsureListRows()
    M.EnsureBlocks()
    M.EnsureSideRows()
    M.SideHost = prev
    return side
end

function M.Build(detail, hero)
    local frame = CreateFrame("Frame", nil, detail)
    frame:SetPoint("TOPLEFT", detail, "TOPLEFT", 0, -DG.GUIDE_TOP_Y)
    frame:SetPoint("BOTTOMRIGHT", detail, "BOTTOMRIGHT", 0, 0)
    if hero then frame:SetFrameLevel(hero:GetFrameLevel() + 1) end
    frame:Hide()

    local hdrCard = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    hdrCard:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    hdrCard:SetSize(M.MAP_W, M.HDR_CARD_H)
    hdrCard:SetFrameLevel(frame:GetFrameLevel() + 1)
    if ns.hui and ns.hui.BuildRoundedBG then
        local base, border = ns.hui.BuildRoundedBG(hdrCard, M.BLK_RADIUS, ns.hui.layer.L2, "both", true, 1)
        if ns.ForeverSkin then
            ns.ForeverSkin.Card(hdrCard, base, border, nil, true)
        end
    else
        hdrCard:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8X8",
            edgeFile = "Interface\\Buttons\\WHITE8X8",
            edgeSize = 1,
        })
        hdrCard:SetBackdropColor(1, 1, 1, 0.03)
        hdrCard:SetBackdropBorderColor(1, 1, 1, 0.10)
    end

    local clip = CreateFrame("Frame", nil, frame)
    clip:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    clip:SetSize(1, 1)
    clip:SetClipsChildren(true)
    clip:Show()

    local mapHit = CreateFrame("Button", nil, clip)
    mapHit:SetAllPoints(clip)
    mapHit:SetFrameLevel(clip:GetFrameLevel() + 1)
    mapHit:EnableMouse(true)
    mapHit:EnableMouseWheel(true)
    mapHit:SetScript("OnMouseWheel", function(_, delta) M.ZoomWheel(delta) end)
    mapHit:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" then return end
        M.SetHoverMouse(frame.route, false)
        self.__lx, self.__ly = cursorUI()
        self:SetScript("OnUpdate", dragUpdate)
    end)
    mapHit:SetScript("OnMouseUp", function(self)
        self.__lx, self.__ly = nil, nil
        self:SetScript("OnUpdate", nil)
        M.SetHoverMouse(frame.route, true)
    end)
    mapHit:SetScript("OnHide", function(self)
        self.__lx, self.__ly = nil, nil
        self:SetScript("OnUpdate", nil)
        M.SetHoverMouse(frame.route, true)
    end)

    local canvas = CreateFrame("Frame", nil, clip)
    canvas:SetPoint("TOPLEFT", clip, "TOPLEFT", 0, 0)
    canvas:SetSize(1, 1)
    canvas:SetFrameLevel(clip:GetFrameLevel() + 1)
    canvas:Hide()

    local tiles = {}
    for n = 1, M.N do
        local t = canvas:CreateTexture(nil, "ARTWORK")
        t:SetTexCoord(0, 1, 0, 1)
        t:Hide()
        tiles[n] = t
    end

    local customTex = canvas:CreateTexture(nil, "ARTWORK")
    customTex:SetTexCoord(0, 1, 0, 1)
    customTex:Hide()

    local routeLayer = CreateFrame("Frame", nil, clip)
    routeLayer:SetPoint("TOPLEFT", clip, "TOPLEFT", 0, 0)
    routeLayer:SetSize(1, 1)
    routeLayer:SetFrameLevel(clip:GetFrameLevel() + 2)
    routeLayer:Hide()

    local empty = MakeFS(frame, 14, C_GREY, "CENTER")
    empty:SetPoint("CENTER", frame, "TOPLEFT", (M.FRAME_W - M.SIDE_W - M.SIDE_GAP) / 2, -(M.HDR_CARD_H + M.HDR_GAP + M.MAP_H / 2))
    empty:SetText(L["这个副本没有客户端自带的地图。"])
    empty:Hide()

    local pins = CreateFrame("Frame", nil, clip)
    pins:SetPoint("TOPLEFT", clip, "TOPLEFT", 0, 0)
    pins:SetSize(1, 1)
    pins:SetFrameLevel(clip:GetFrameLevel() + 3)
    pins:Hide()
    local bar = CreateFrame("Frame", nil, frame)
    bar:SetHeight(M.BAR_H)
    bar:SetWidth(M.MAX_LAYERS * (M.LAYER_W + M.LAYER_GAP))
    bar:Hide()

    local btns = {}
    for i = 1, M.MAX_LAYERS do
        local bt = Host.NewButton(bar, "", M.LAYER_W, M.BAR_H, 14)
        bt:SetFrameLevel(frame:GetFrameLevel() + 2)
        bt.__idx = i
        bt:SetScript("OnClick", function(self) M.SetLayer(self.__idx) end)
        bt:Hide()
        btns[i] = bt
    end

    local bossPinBtn = Host.NewButton(frame, "", M.PIN_BTN_W, M.BAR_H, 14)
    bossPinBtn:SetFrameLevel(frame:GetFrameLevel() + 2)
    Host.SetButtonSelected(bossPinBtn, false)
    bossPinBtn:SetScript("OnClick", function() M.ShowPinMenu(bossPinBtn) end)
    bossPinBtn:Hide()

    local routePinBtn = Host.NewButton(frame, "", M.PIN_BTN_W, M.BAR_H, 14)
    routePinBtn:SetFrameLevel(frame:GetFrameLevel() + 2)
    Host.SetButtonSelected(routePinBtn, false)
    routePinBtn:SetScript("OnClick", function() M.ShowRouteMenu(routePinBtn) end)
    routePinBtn:Hide()

    if hero then
        local bossModel = CreateFrame("PlayerModel", nil, hero)
        bossModel:SetSize(M.BOSS_MODEL_W, M.BOSS_MODEL_H)
        bossModel:SetPoint("TOP", hero, "TOP", 0, -4)
        bossModel:EnableMouse(false)
        bossModel:EnableMouseWheel(false)
        if bossModel.SetKeepModelOnHide then bossModel:SetKeepModelOnHide(true) end
        bossModel:Hide()
        frame.bossModel = bossModel
    end

    local side = M.BuildSide(frame, M.SIDE_W, M.FRAME_H)
    side:SetPoint("TOPLEFT", frame, "TOPLEFT", M.FRAME_W - M.SIDE_W, 0)

    frame.canvas = canvas
    frame.clip = clip
    frame.mapHit = mapHit
    frame.hdrCard = hdrCard
    frame.tiles = tiles
    frame.customTex = customTex
    frame.empty = empty
    frame.pins = pins
    frame.bar = bar
    frame.btns = btns
    frame.route = routeLayer
    frame.bossPinBtn = bossPinBtn
    frame.routePinBtn = routePinBtn
    M.LoadMapState()
    M.frame = frame
    local queued = (type(DG) == "table" and type(DG.PushStep) == "function")
    if queued then
        DG.PushStep(BuildPins)
        DG.PushStep(function() BuildListRows(frame) end)
        DG.PushStep(function() BuildBlocks(frame) end)
        DG.PushStep(function() BuildSideRows(frame) end)
        DG.PushStep(BuildFinal)
        DG.RunSteps()
    else
        BuildPins()
        BuildListRows()
        BuildBlocks()
        BuildSideRows()
        BuildFinal()
    end
    return frame
end

function M.SyncScrollBar(scroll)
    local bar = (type(scroll) == "table") and scroll.__bar or nil
    if not bar then return end
    local child = scroll.__child
    local ch = child and child:GetHeight() or 0
    local sh = scroll:GetHeight() or 0
    if type(ch) ~= "number" or type(sh) ~= "number" then return end
    local max = math.floor(ch - sh)
    local v = scroll:GetVerticalScroll() or 0
    bar.__sync = true
    if max <= 1 then
        bar:SetMinMaxValues(0, 1)
        bar:SetValue(0)
        bar:Hide()
        if v ~= 0 then scroll:SetVerticalScroll(0) end
    else
        bar:SetMinMaxValues(0, max)
        if v < 0 then v = 0 end
        if v > max then
            v = max
            scroll:SetVerticalScroll(max)
        end
        bar:SetValue(v)
        bar:Show()
    end
    bar.__sync = nil
end

function M.WheelScroll(scroll, child, delta)
    if not (scroll and child) then return end
    local ch = child:GetHeight()
    local sh = scroll:GetHeight()
    if type(ch) ~= "number" or type(sh) ~= "number" then return end
    local maxScroll = math.max(0, ch - sh)
    scroll:SetVerticalScroll(math.max(0, math.min(maxScroll, scroll:GetVerticalScroll() - delta * 48)))
    M.SyncScrollBar(scroll)
end

function M.SyncBar(layers, cur)
    local frame = M.frame
    if not frame then return end
    local n = layers and #layers or 0
    local multi = (n > 1) or (n == 1 and SHOW_FLOORS[M.curId] ~= nil)
    frame.bar:SetShown(multi)
    if not multi then
        for i = 1, M.MAX_LAYERS do frame.btns[i]:Hide() end
        return
    end
    local GAP = M.LAYER_GAP
    local fmt = L["第 %d 层"] or "第 %d 层"
    local id = M.curId
    local wide = (n > 7)
    local pad = wide and 12 or 24
    local ws = {}
    for i = 1, n do
        local bt = frame.btns[i]
        local fn = SHOW_FLOORS[id] and M.FloorNumAt(id, i) or i
        bt:SetText(FloorName(id, fn) or fmt:format(fn))
        local fs = bt:GetFontString()
        local tw = fs and fs:GetStringWidth() or 0
        ws[i] = math.max(M.LAYER_W, math.ceil(tw) + pad)
    end
    local avail = M.FRAME_W - M.SIDE_PAD * 2
    if frame.bossPinBtn and frame.bossPinBtn:IsShown() then
        avail = avail - frame.bossPinBtn:GetWidth() - M.PIN_BTN_GAP
    end
    if frame.routePinBtn and frame.routePinBtn:IsShown() then
        avail = avail - frame.routePinBtn:GetWidth() - M.PIN_BTN_GAP
    end
    avail = avail - 12
    avail = math.max(240, math.min(avail, wide and 451 or 560))
    local yStep = (frame.btns[1] and frame.btns[1]:GetHeight()) or M.BAR_H
    local rowOf = {}
    local total = 0
    for i = 1, n do
        total = total + ws[i] + (i > 1 and GAP or 0)
    end
    if total <= avail then
        for i = 1, n do rowOf[i] = 1 end
    else
        local nBreak = n - 1
        local bestRows, bestW, bestMask
        for mask = 0, 2 ^ nBreak - 1 do
            local rows, mx, acc, cnt, ok = 1, 0, 0, 0, true
            for i = 1, n do
                cnt = cnt + 1
                acc = acc + ws[i] + (cnt > 1 and GAP or 0)
                local brk = (i < n) and (math.floor(mask / 2 ^ (i - 1)) % 2 == 1)
                if brk or i == n then
                    if acc > avail then
                        ok = false
                        break
                    end
                    if acc > mx then mx = acc end
                    if brk then
                        rows = rows + 1
                        acc, cnt = 0, 0
                    end
                end
            end
            if ok and (not bestRows or rows < bestRows or (rows == bestRows and mx < bestW)) then
                bestRows, bestW, bestMask = rows, mx, mask
            end
        end
        if bestMask then
            local r = 1
            for i = 1, n do
                rowOf[i] = r
                if i < n and math.floor(bestMask / 2 ^ (i - 1)) % 2 == 1 then r = r + 1 end
            end
        else
            for i = 1, n do rowOf[i] = i end
        end
    end
    local rows = (total <= avail) and 1 or math.max(rowOf[1], rowOf[n])
    local yBase = (rows - 1) * yStep / 2
    local i = 1
    while i <= n do
        local rr = rowOf[i]
        local j = i
        while j <= n and rowOf[j] == rr do j = j + 1 end
        local y = yBase - (rr - 1) * yStep
        local off = 0
        for k = j - 1, i, -1 do
            local bt = frame.btns[k]
            bt:ClearAllPoints()
            bt:SetPoint("TOPRIGHT", frame.bar, "TOPRIGHT", -off, y)
            bt:SetWidth(ws[k])
            local sel = (k == cur)
            Host.SetButtonSelected(bt, sel)
            bt:Show()
            off = off + ws[k] + GAP
        end
        i = j
    end
    for i = n + 1, M.MAX_LAYERS do frame.btns[i]:Hide() end
end

function M.SetLayer(i)
    local layers = M.LayersFor(M.curId)
    if not (layers and layers[i]) then return end
    if i == M.curLayer then return end
    M.curLayer = i
    ZM.Reset()
    M.Paint(M.curD)
end

local ENTRY_LAYER = {
    sunken_temple = 2,
}

function M.EntryLayer(id)
    local v = id and ENTRY_LAYER[id]
    if type(v) ~= "number" then return nil end
    local layers = M.LayersFor(id)
    if layers and v >= 1 and v <= #layers then return v end
    return nil
end

function M.LayerOf(id, floorNum)
    local layers = M.LayersFor(id)
    if not (layers and floorNum) then return nil end
    for i = 1, #layers do
        if M.FloorNumAt(id, i) == floorNum then return i end
    end
    return nil
end

function M.StepTarget(dir, to)
    local layers = M.LayersFor(M.curId)
    local cur = M.curLayer
    if not layers then
        if not (M.CUSTOM and M.CUSTOM[M.curId]) then return nil end
        layers, cur = { [1] = true }, 1
    elseif not cur then
        return nil
    end
    local i
    if to then
        if M.CUSTOM and M.CUSTOM[M.curId] then
            i = 1
        else
            i = M.LayerOf(M.curId, to)
        end
    elseif dir then
        i = cur + dir
    end
    if not i or i < 1 or i > #layers then return nil end
    if i == cur and to == nil then return nil end
    local fn = SHOW_FLOORS[M.curId] and M.FloorNumAt(M.curId, i) or i
    return i, fn, FloorName(M.curId, fn) or format(L["第 %d 层"], fn)
end

function M.StepFloor(dir, to)
    local i = M.StepTarget(dir, to)
    if not i then return false end
    M.SetLayer(i)
    return true
end

function M.CurFloorNum()
    if M.curId and M.CUSTOM and M.CUSTOM[M.curId] then return 1 end
    local idx = M.curLayer
    if not (M.curId and idx) then return nil end
    if M.LayersFor(M.curId) then return M.FloorNumAt(M.curId, idx) end
    return 1
end

local PIN_PULSE_K = M.PIN_SIZE * M.PIN_RING_K / (M.PIN_MIN + 8)

local function pulseDrv()
    if M.pulseDriver then return M.pulseDriver end
    local d = CreateFrame("Frame")
    d:SetSize(1, 1)
    d:Hide()
    d:SetScript("OnUpdate", function(self, dt)
        self.__acc = (self.__acc or 0) + (dt or 0)
        if self.__acc < 0.033 then return end
        self.__acc = 0
        local t = GetTime()
        local btn = M.pulseBtn
        local untilT = M.pulseUntil or 0
        if t >= untilT then
            if btn and btn.__ring then
                btn.__ring:SetAlpha(1)
                btn.__ring:SetScale(1)
                btn.__ring:Hide()
            end
            M.pulseBtn = nil
            M.pulseSpec = nil
            self:Hide()
            return
        end
        if not (btn and btn.__ring and btn:IsShown()) then
            if M.pulseSpec then return end
            M.pulseBtn = nil
            self:Hide()
            return
        end
        local ph = ((t - (M.pulseStart or t)) % 1.4) / 1.4
        local s = math.sin(ph * 6.2832)
        local a = 0.88 + 0.12 * math.sin(ph * 6.2832 + 1.5708)
        local left = untilT - t
        if left < 0.7 then a = a * (left / 0.7) end
        btn.__ring:SetAlpha(a)
        btn.__ring:SetScale(1 + 0.05 * s)
    end)
    M.pulseDriver = d
    return d
end

function M.HighlightPin(btn, secs)
    if not (btn and btn.__ring) then return false end
    if M.pulseBtn and M.pulseBtn ~= btn and M.pulseBtn.__ring then
        M.pulseBtn.__ring:Hide()
    end
    local base = (btn:GetWidth() or M.PIN_SIZE) * PIN_PULSE_K
    btn.__ring:SetSize(base, base)
    btn.__ring:SetAlpha(1)
    btn.__ring:SetScale(1)
    btn.__ring:Show()
    M.pulseBtn = btn
    M.pulseStart = GetTime()
    M.pulseUntil = M.pulseStart + (secs or M.PIN_RING_SECS)
    pulseDrv():Show()
    return true
end

function M.StartPinPulse(fromFloor, kind, tox, toy)
    M.pulseSpec = { from = fromFloor, kind = kind, tox = tox, toy = toy }
    M.pulseStart = GetTime()
    M.pulseUntil = M.pulseStart + M.PIN_RING_SECS
    pulseDrv():Show()
end

function M.PickArriveBtn(frame, fromFloor, kind, tox, toy, skip)
    if not (frame and frame.pinBtns and fromFloor) then return nil end
    local want = (kind == "next" and "prev") or (kind == "prev" and "next") or nil
    local paired, exact, stair, anyTo, anyKind
    local tol = M.PIN_LINK_TOL
    for i = 1, M.MAX_PINS do
        local b = frame.pinBtns[i]
        local p = b and b.__p
        if b and b ~= skip and b:IsShown() and p then
            local k = b.__kind
            if k == "prev" or k == "next" or k == "entrance" then
                if tox and toy and p.left and p.top
                    and math.abs(p.left - tox) <= tol and math.abs(p.top - toy) <= tol then
                    paired = paired or b
                elseif p.to == fromFloor then
                    if want and k == want then
                        exact = exact or b
                    elseif k == "prev" or k == "next" then
                        stair = stair or b
                    else
                        anyTo = anyTo or b
                    end
                elseif want and k == want then
                    anyKind = anyKind or b
                end
            end
        end
    end
    return paired or exact or stair or anyTo or anyKind
end

function M.ArriveAt(fromFloor, kind, tox, toy, host, skip)
    local frame = host or M.frame
    local pick = M.PickArriveBtn(frame, fromFloor, kind, tox, toy, skip)
    if pick then
        M.pendingArrive = nil
        return M.HighlightPin(pick)
    end
    return false
end

function M.RefreshPulse(host)
    local sp = M.pulseSpec
    if not sp then return end
    if (M.pulseUntil or 0) <= GetTime() then
        M.pulseSpec = nil
        return
    end
    local pick = M.PickArriveBtn(host, sp.from, sp.kind, sp.tox, sp.toy)
    M.pulseBtn = pick
    if pick and pick.__ring then
        local base = (pick:GetWidth() or M.PIN_SIZE) * PIN_PULSE_K
        if math.abs((pick.__ring:GetWidth() or 0) - base) > 0.5 then
            pick.__ring:SetSize(base, base)
        end
        pick.__ring:Show()
    end
end

function M.ResolvePendingArrive(host)
    local pa = M.pendingArrive
    if not pa then return end
    if (GetTime() - (pa.at or 0)) > 2 then
        M.pendingArrive = nil
        return
    end
    local want = pa.host or M.frame
    if want ~= host then return end
    M.pendingArrive = nil
    M.ArriveAt(pa.from, pa.kind, pa.tox, pa.toy, host)
end

local SEQ_OK = {}

local function seqOk(id, layers)
    local ok = SEQ_OK[id]
    if ok ~= nil then return ok end
    ok = true
    for k = 1, #layers do
        local n = tonumber(layers[k]:match("(%d+)_")) or k
        if n ~= k then ok = false break end
    end
    SEQ_OK[id] = ok
    return ok
end

function M.FloorNumAt(id, idx)
    local i = idx or 1
    local o = FLOOR_NO[id] and FLOOR_NO[id][i]
    if o then return o end
    local layers = M.LayersFor(id)
    local lay = layers and layers[i]
    if not lay then return i end
    local n = tonumber(lay:match("(%d+)_")) or i
    if SHOW_FLOORS[id] then return n end
    if #layers > 1 and not seqOk(id, layers) then return i end
    return n
end

function M.BossColor(id, en)
    local bs = M.BossesFor(id)
    if bs and en then
        for i = 1, #bs do
            if bs[i].en == en then
                local c = M.BOSS_PALETTE[((i - 1) % #M.BOSS_PALETTE) + 1]
                return c[1], c[2], c[3]
            end
        end
    end
    return 1, 1, 1
end

M.routeHidden = {}
M.routeOff = false

M.ROUTE_ON = { blackfathom_deeps = true, ragefire_chasm = true, wailing_caverns = true, hall_of_thanes = true, ruins_of_lordaeron = true, the_deadmines = true,
               shadowfang_keep = true, the_stockade = true,
               gnomeregan = true, city_of_dalaran = true, excavation_wetlands = true,
               razorfen_kraul = true, razorfen_downs = true, uldaman = true,
               sm_graveyard = true, sm_library = true, sm_armory = true, sm_cathedral = true,
               blackrock_depths = true, lower_blackrock_spire = true, upper_blackrock_spire = true,
               maraudon = true, zul_farrak = true, sunken_temple = true, scholomance = true,
               stratholme_main = true, stratholme_service = true,
               dire_maul_east = true, dire_maul_north = true, dire_maul_west = true,
               the_drowned_city = true, kroldok_stronghold = true,
               alcaz_prison = true, blackmaw_hold = true, shapers_terrace = true }

function M.RouteOn(id)
    return id ~= nil and M.ROUTE_ON[id] == true
end

function M.RouteSegKey(id, floor, idx)
    return tostring(id) .. ":" .. tostring(floor) .. ":" .. tostring(idx)
end

function M.SetRouteOff(v)
    M.routeOff = v and true or false
    M.SaveMapFlags()
    local MW = ns.MapWindowModule
    if MW then
        if MW.Sync then pcall(MW.Sync) end
        if MW.MiniSync then pcall(MW.MiniSync, true) end
    end
    local W = ns.MapWorldModule
    if W and W.Sync then pcall(W.Sync) end
end

function M.MapStore()
    local db = DungeonsForeverDB
    if type(db) ~= "table" then return nil end
    local s = db.dungeon
    if type(s) ~= "table" then
        s = {}
        db.dungeon = s
    end
    return s
end

local function segLabel(sg)
    if type(sg) ~= "table" or sg.from == nil or sg.to == nil then return nil end
    return tostring(sg.from) .. ">" .. tostring(sg.to)
end

function M.SaveMapFlags()
    local s = M.MapStore()
    if not s then return end
    s.mapBossHidden = M.hideBossPins or nil
    s.mapQuestHidden = M.hideQuestPins or nil
    s.mapNoteHidden = M.hideNotePins or nil
    s.mapOtherHidden = M.hideOtherPins or nil
    s.mapSelfHidden = M.hideSelf or nil
    if M.routeThin then
        s.mapRouteThin = nil
    else
        s.mapRouteThin = false
    end
    s.mapRoutePal = M.routePalette
    s.mapRouteStyle = (M.RouteStyle() ~= "line") and M.RouteStyle() or nil
    s.mapRouteOff = M.routeOff or nil
    s.mapNoSize = ns.RouteNoSize
end

function M.SaveSegHidden(id, floor)
    local s = M.MapStore()
    if not (s and id and floor) then return end
    local segs = ns.DungeonRoute and ns.DungeonRoute[id] and ns.DungeonRoute[id][floor]
    local all = s.mapSegHidden
    if type(all) ~= "table" then
        all = {}
        s.mapSegHidden = all
    end
    local dun = all[id]
    if type(dun) ~= "table" then
        dun = {}
        all[id] = dun
    end
    local keep, n = nil, 0
    if type(segs) == "table" then
        for i = 1, #segs do
            if M.routeHidden[M.RouteSegKey(id, floor, i)] then
                local k = segLabel(segs[i])
                if k then
                    if not keep then keep = {} end
                    if not keep[k] then n = n + 1 end
                    keep[k] = true
                end
            end
        end
    end
    dun[floor] = keep
    if n == 0 then
        dun[floor] = nil
        if next(dun) == nil then all[id] = nil end
        if next(all) == nil then s.mapSegHidden = nil end
    end
end

function M.LoadMapState()
    local out = {}
    local s = M.MapStore()
    if not s then
        M.routeHidden = out
        return out
    end
    M.hideBossPins = s.mapBossHidden and true or false
    M.hideQuestPins = s.mapQuestHidden and true or false
    M.hideNotePins = s.mapNoteHidden and true or false
    M.hideOtherPins = s.mapOtherHidden and true or false
    M.hideSelf = s.mapSelfHidden and true or false
    M.routeThin = not (s.mapRouteThin == false)
    M.routeStyle = (s.mapRouteStyle == "dots" or s.mapRouteStyle == "sparkle") and s.mapRouteStyle or "line"
    M.routeOff = s.mapRouteOff and true or false
    local nos = tonumber(s.mapNoSize)
    if nos and nos >= 10 and nos <= 44 then ns.RouteNoSize = nos end
    local pal = s.mapRoutePal
    if type(pal) == "string" and M.ROUTE_PAL_NAMES[pal] then M.routePalette = pal end
    local all = s.mapSegHidden
    if type(all) == "table" then
        for id, dun in pairs(all) do
            if type(dun) == "table" then
                for floor, set in pairs(dun) do
                    local segs = ns.DungeonRoute and ns.DungeonRoute[id] and ns.DungeonRoute[id][floor]
                    if type(segs) == "table" and type(set) == "table" then
                        for i = 1, #segs do
                            local k = segLabel(segs[i])
                            if k and set[k] then out[M.RouteSegKey(id, floor, i)] = true end
                        end
                    end
                end
            end
        end
    end
    M.routeHidden = out
    return out
end

function M.RouteVisibleCount(id, floor)
    if not M.RouteOn(id) then return 0, 0 end
    local segs = id and ns.DungeonRoute and ns.DungeonRoute[id] and ns.DungeonRoute[id][floor]
    if type(segs) ~= "table" then return 0, 0 end
    local vis, tot = 0, 0
    for i = 1, #segs do
        tot = tot + 1
        if not M.routeOff and not M.routeHidden[M.RouteSegKey(id, floor, i)] then
            vis = vis + 1
        end
    end
    return vis, tot
end

function M.HasRoute(id, floor)
    if not M.RouteOn(id) then return false end
    local row = id and ns.DungeonRoute and ns.DungeonRoute[id]
    if type(row) ~= "table" then return false end
    if floor then
        local segs = row[floor]
        return type(segs) == "table" and #segs > 0
    end
    for _, v in pairs(row) do
        if type(v) == "table" and #v > 0 then return true end
    end
    return false
end

function M.RouteStops()
    for _, p in ipairs(M.ROUTE_PALETTES) do
        if p.id == M.routePalette then return p.stops end
    end
    return M.ROUTE_PALETTES[1].stops
end

function M.RouteColor(t)
    local C = M.RouteStops()
    if t <= C[1][1] then return C[1][2], C[1][3], C[1][4] end
    for i = 2, #C do
        if t <= C[i][1] then
            local a, b = C[i - 1], C[i]
            local u = (t - a[1]) / (b[1] - a[1])
            return a[2] + (b[2] - a[2]) * u,
                   a[3] + (b[3] - a[3]) * u,
                   a[4] + (b[4] - a[4]) * u
        end
    end
    local z = C[#C]
    return z[2], z[3], z[4]
end

local routePool = {}

local function smoothPts(src)
    local n = #src
    if n < 3 then return src end
    local out = { { src[1][1], src[1][2] } }
    for i = 1, n - 1 do
        local p, q = src[i], src[i + 1]
        out[#out + 1] = { 0.72 * p[1] + 0.28 * q[1], 0.72 * p[2] + 0.28 * q[2] }
        out[#out + 1] = { 0.28 * p[1] + 0.72 * q[1], 0.28 * p[2] + 0.72 * q[2] }
    end
    out[#out + 1] = { src[n][1], src[n][2] }
    return out
end

local function routeTex(host, i)
    local e = routePool[i]
    if not e then
        e = {
            o = host:CreateTexture(nil, "ARTWORK"),
            c = host:CreateTexture(nil, "ARTWORK"),
        }
        e.o:SetTexture(M.ROUTE_DOT_TEX)
        e.o:SetDrawLayer("ARTWORK", 0)
        e.c:SetTexture(M.ROUTE_DOT_TEX)
        e.c:SetDrawLayer("ARTWORK", 1)
        e.o:Hide()
        e.c:Hide()
        routePool[i] = e
    end
    return e
end

local function routeDot(e, host, x, y, cr, cg, cb, si)
    local edge = M.routeThin and M.ROUTE_FINE_EDGE or M.ROUTE_THIN_EDGE
    local core = M.routeThin and M.ROUTE_FINE_DOT or M.ROUTE_THIN_DOT
    e.si = si
    e.bx, e.by = x, y
    e.br, e.bg, e.bb = cr, cg, cb
    e.bedge, e.bcore = edge, core
    e.o:SetSize(edge, edge)
    e.o:ClearAllPoints()
    e.o:SetPoint("CENTER", host, "TOPLEFT", x, -y)
    e.o:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.05, 0.04, 0.03, 1))
    e.o:Show()
    e.c:SetSize(core, core)
    e.c:ClearAllPoints()
    e.c:SetPoint("CENTER", host, "TOPLEFT", x, -y)
    e.c:SetVertexColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb))
    e.c:SetAlpha(1)
    e.c:Show()
end

local hovers = setmetatable({}, { __mode = "k" })

local function paintSeg(si, on)
    local frame = M.frame
    local host = frame and frame.route
    if not host then return end
    if ns.RouteDraw and ns.RouteDraw.SetHover then
        ns.RouteDraw.SetHover(host, si, on)
        return
    end
    local used = frame.routeUsed or 0
    for i = 1, used do
        local e = routePool[i]
        if e and e.si == si and e.bedge then
            if on then
                e.o:SetSize(e.bedge * 1.5, e.bedge * 1.5)
                e.c:SetSize(e.bcore * 1.6, e.bcore * 1.6)
                e.c:SetVertexColor(_G.DF_NS.VisualComp.RGB(math.min(1, e.br * 1.28 + 0.16),
                                   math.min(1, e.bg * 1.28 + 0.16),
                                   math.min(1, e.bb * 1.28 + 0.16)))
            else
                e.o:SetSize(e.bedge, e.bedge)
                e.c:SetSize(e.bcore, e.bcore)
                e.c:SetVertexColor(_G.DF_NS.VisualComp.RGB(e.br, e.bg, e.bb))
            end
        end
    end
end

function M.HitSizeFor(host)
    local ui = (UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()) or 1
    local he = (host and host.GetEffectiveScale and host:GetEffectiveScale()) or ui
    if not (type(ui) == "number" and ui > 0) then ui = 1 end
    if not (type(he) == "number" and he > 0) then he = ui end
    return M.HIT_SIZE * ui / he
end

function M.SyncHoverHitScale(host)
    local st = host and hovers[host]
    if not st then return end
    local shown = st.hi or 0
    local hs = M.HitSizeFor(host)
    for i = 1, shown do
        local b = st.pool[i]
        if b then b:SetSize(hs, hs) end
    end
end

function M.NewSegHover(parent, paintFn)
    local st = hovers[parent]
    if st then
        st.paint = paintFn
        return st
    end
    st = { parent = parent, paint = paintFn, pool = {}, seg = nil, leaveAt = nil, acc = 0 }
    hovers[parent] = st
    function st:Set(si)
        if si == self.seg then
            self.leaveAt = nil
            return
        end
        if self.seg then self.paint(self.seg, false) end
        self.pinAt = nil
        self.seg = si
        self.leaveAt = nil
        if si then self.paint(si, true) end
    end
    function st:HideAll()
        self:Set(nil)
        for i = 1, #self.pool do self.pool[i]:Hide() end
        self.hi = 0
    end
    function st:Build(host, arr, cnt, guards)
        local step = M.HIT_STEP
        local lvl = host:GetFrameLevel()
        local gr = M.HOVER_GUARD or 26
        local gr2 = gr * gr
        local pts = self.pts
        if not pts then
            pts = {}
            self.pts = pts
        end
        local hi, shown = 0, 0
        for si = 1, cnt do
            local line = arr[si]
            if line and #line > 1 then
                for i = 2, #line do
                    local a, b = line[i - 1], line[i]
                    local dx, dy = b[1] - a[1], b[2] - a[2]
                    local d = math.sqrt(dx * dx + dy * dy)
                    if d > 1 then
                        local k = math.max(1, math.ceil(d / step))
                        for j = 0, k - 1 do
                            local u = j / k
                            local x, y = a[1] + dx * u, a[2] + dy * u
                            hi = hi + 1
                            local h = pts[hi]
                            if not h then
                                h = {}
                                pts[hi] = h
                            end
                            h[1], h[2], h[3] = x, y, si
                            local free = true
                            if guards then
                                for gi = 1, #guards do
                                    local g = guards[gi]
                                    local gx, gy = x - g[1], y - g[2]
                                    if gx * gx + gy * gy < gr2 then
                                        free = false
                                        break
                                    end
                                end
                            end
                            if free then
                                shown = shown + 1
                                local btn = self.pool[shown]
                                if not btn then
                                    btn = CreateFrame("Button", nil, host)
                                    btn:SetSize(M.HitSizeFor(host), M.HitSizeFor(host))
                                    btn:EnableMouse(true)
                                    btn:SetScript("OnEnter", function(bb)
                                        st.leaveAt = nil
                                        st:Set(bb.si)
                                    end)
                                    btn:SetScript("OnLeave", function(bb)
                                        if st.seg == bb.si then st.leaveAt = GetTime() end
                                    end)
                                    btn:SetScript("OnMouseDown", function(_, button)
                                        if button == "LeftButton" and M.BeginDrag then M.BeginDrag(host) end
                                    end)
                                    self.pool[shown] = btn
                                end
                                if btn:GetFrameLevel() ~= lvl then btn:SetFrameLevel(lvl) end
                                btn.si = si
                                btn:ClearAllPoints()
                                btn:SetPoint("CENTER", host, "TOPLEFT", x, -y)
                                btn:Show()
                            end
                        end
                    end
                end
            end
        end
        for i = shown + 1, #self.pool do self.pool[i]:Hide() end
        self.hi = hi
        self.parent = host
        local hs = M.HitSizeFor(host)
        for i = 1, shown do self.pool[i]:SetSize(hs, hs) end
        return shown
    end
    local tick = CreateFrame("Button", nil, parent)
    tick:SetSize(1, 1)
    tick:EnableMouse(false)
    tick:SetScript("OnUpdate", function(_, el)
        st.acc = st.acc + el
        if st.acc < 0.05 then return end
        st.acc = 0
        if st.seg and st.leaveAt and (GetTime() - st.leaveAt) > 0.1 then
            st:Set(nil)
        elseif st.seg and st.pinAt and (GetTime() - st.pinAt) > 0.9 then
            st.pinAt = nil
            st:Set(nil)
        end
    end)
    return st
end

function M.SetHoverMouse(host, on)
    local st = host and hovers[host]
    if not st then return end
    for i = 1, #st.pool do
        st.pool[i]:EnableMouse(on and true or false)
    end
end

function M.HoverFromPin(bt)
    if not (bt and bt.GetCenter and bt.GetParent) then return end
    local frame = M.frame
    local W = ns.MapWorldModule
    local v = W and W.view
    local pins = bt:GetParent()
    local host, canvas
    if frame and pins == frame.pins then
        host, canvas = frame.route, frame.canvas
    elseif v and pins == v.pins then
        host, canvas = v.route, v.canvas
    end
    if not host then return end
    local st = hovers[host]
    if not (st and st.pts and st.hi and st.hi > 0) then return end
    local cx, cy = bt:GetCenter()
    local cl = canvas and canvas:GetLeft()
    local ct = canvas and canvas:GetTop()
    if not (cx and cy and cl and ct) then return end
    local px, py = cx - cl, ct - cy
    local best, seg = 1e12, nil
    for i = 1, st.hi do
        local p = st.pts[i]
        local dx, dy = px - p[1], py - p[2]
        local d = dx * dx + dy * dy
        if d < best then
            best, seg = d, p[3]
        end
    end
    local rad = M.HOVER_PIN_R or 56
    if seg and best < rad * rad then
        st.leaveAt = nil
        st:Set(seg)
        if st.seg == seg then st.pinAt = GetTime() end
    end
end

local function eachPinHost(fn)
    local seen = {}
    local function one(h)
        if h and h.pinBtns and not seen[h] then
            seen[h] = true
            fn(h)
        end
    end
    one(M.frame)
    one(M.SideHost)
    local Wm = ns.MapWorldModule
    one(Wm and Wm.view)
end

function M.QuestPinHint(qid, on)
    M.hoverQuestId = (on and qid) or nil
    eachPinHost(function(host)
        local btns = host.pinBtns
        for i = 1, #btns do
            local bt = btns[i]
            if bt and bt.__ring and bt.__kind == "quest" and bt.__p then
                local hit = M.hoverQuestId and bt.__p.id == M.hoverQuestId
                    and bt:IsShown()
                if hit then
                    local c = M.PIN_HL_RING_RGB
                    bt.__ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
                    bt.__ring:Show()
                else
                    bt.__ring:Hide()
                end
            end
        end
    end)
end

function M.SyncRoute(id, floor, cw, ch)
    local frame = M.frame
    local host = frame and frame.route
    if not host then return end
    local used = frame.routeUsed or 0
    local n = 0
    local hv = M.NewSegHover(host, paintSeg)
    if hv.seg then hv:Set(nil) end
    if ns.RouteDraw and ns.RouteDraw.ClearHover then ns.RouteDraw.ClearHover(host) end
    local built = 0
    local cwOk = type(cw) == "number" and cw > 0 and type(ch) == "number" and ch > 0
    local rd = ns.RouteDraw
    local segs = floor and ns.DungeonRoute and ns.DungeonRoute[id] and ns.DungeonRoute[id][floor]
    if cwOk and M.RouteOn(id) and not M.routeOff and type(segs) == "table" and #segs > 0 and rd and rd.Rebuild then
        local hidden, arr = {}, {}
        for si = 1, #segs do
            if M.routeHidden[M.RouteSegKey(id, floor, si)] then
                hidden[si] = true
            else
                local src = segs[si].pts
                local dst = {}
                for i = 1, #src do
                    dst[i] = { (src[i][1] / 100) * cw, (src[i][2] / 100) * ch }
                end
                arr[si] = smoothPts(dst)
            end
        end
        local cr, cg, cb = 1, 1, 1
        if M.RouteColor then cr, cg, cb = M.RouteColor(0) end
        n = rd.Rebuild(host, cw, ch, segs, hidden, cr, cg, cb, {
            style = M.RouteStyle and M.RouteStyle() or "line",
            base = 0,
            colorAt = M.RouteColor,
        })
        local guards
        local src = M.PinsFor(id, floor)
        if type(src) == "table" then
            guards = {}
            for i = 1, #src do
                local p = src[i]
                if p and p.left and p.top then
                    guards[#guards + 1] = { (p.left / 100) * cw, (p.top / 100) * ch }
                end
            end
        end
        built = hv:Build(host, arr, #segs, guards)
    elseif rd and rd.Clear then
        rd.Clear(host)
    end
    if cwOk and built == 0 then hv:HideAll() end
    frame.routeUsed = n
    M.SyncRouteNo(id, floor, cw, ch)
    host:SetShown(n > 0 or (frame.noUsed or 0) > 0)
end

M.NO_D = 20
M.NO_DY = -16

local function noD()
    local v = ns.RouteNoSize
    if type(v) ~= "number" then return M.NO_D end
    if v < 10 then v = 10 end
    if v > 44 then v = 44 end
    return v
end

local noPools = {}

local function noPoolFor(host, tag)
    local p = noPools[tag]
    if p and p.host == host then return p end
    if p then
        for i = 1, #p.list do
            p.list[i].rim:Hide()
            p.list[i].inner:Hide()
            p.list[i].txt:Hide()
        end
    end
    p = { host = host, list = {}, n = 0 }
    noPools[tag] = p
    return p
end

local function noBadge(p)
    local i = p.n + 1
    p.n = i
    local e = p.list[i]
    if e then return e end
    e = {}
    e.rim = p.host:CreateTexture(nil, "ARTWORK", nil, 6)
    e.rim:SetTexture(M.ROUTE_DOT_TEX)
    e.inner = p.host:CreateTexture(nil, "ARTWORK", nil, 7)
    e.inner:SetTexture(M.ROUTE_DOT_TEX)
    e.inner:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.06, 0.05, 0.04, 0.92))
    e.txt = p.host:CreateFontString(nil, "OVERLAY")
    e.txt:SetFont("Fonts\\ARHei.ttf", 12, "OUTLINE")
    e.txt:SetTextColor(1, 1, 1)
    p.list[i] = e
    return e
end

function M.SyncNoBadges(host, tag, cw, ch, items, uk)
    if not host then return 0 end
    local p = noPoolFor(host, tag)
    local used = p.n
    p.n = 0
    local hostScale = (host.GetScale and host:GetScale()) or 1
    if hostScale <= 0 then hostScale = 1 end
    local d = noD() * M.PinScale() * (uk or 1) / hostScale
    local di = d * 0.7
    local dy = 0
    if items and cw and ch and cw > 0 and ch > 0 then
        for k = 1, #items do
            local it = items[k]
            local e = noBadge(p)
            local x, y = it[5], -it[6] + dy
            e.rim:SetVertexColor(_G.DF_NS.VisualComp.RGB(it[1], it[2], it[3], 1))
            e.rim:ClearAllPoints()
            e.rim:SetPoint("CENTER", host, "TOPLEFT", x, y)
            e.rim:SetSize(d, d)
            e.inner:ClearAllPoints()
            e.inner:SetPoint("CENTER", host, "TOPLEFT", x, y)
            e.inner:SetSize(di, di)
            e.txt:SetFont("Fonts\\ARHei.ttf", math.floor(d * (it[7] and 0.44 or 0.58)), "OUTLINE")
            e.__big = it[7] and true or false
            e.txt:SetText(it[4])
            e.txt:ClearAllPoints()
            e.txt:SetPoint("CENTER", host, "TOPLEFT", x, y)
            e.rim:Show()
            e.inner:Show()
            e.txt:Show()
        end
    end
    local top = used
    if p.n > top then top = p.n end
    for i = p.n + 1, top do
        local e = p.list[i]
        if e then
            e.rim:Hide()
            e.inner:Hide()
            e.txt:Hide()
        end
    end
    return p.n
end

function M.RefreshNoBadgeScale(host, uk)
    if not host then return end
    local hostScale = (host.GetScale and host:GetScale()) or 1
    if hostScale <= 0 then hostScale = 1 end
    local d = noD() * M.PinScale() * (uk or 1) / hostScale
    local di = d * 0.7
    local fBig = math.floor(d * 0.44)
    local fSmall = math.floor(d * 0.58)
    for _, p in pairs(noPools) do
        if p.host == host then
            for i = 1, p.n do
                local e = p.list[i]
                if e and e.rim and e.rim.IsShown and e.rim:IsShown() then
                    e.rim:SetSize(d, d)
                    e.inner:SetSize(di, di)
                    e.txt:SetFont("Fonts\\ARHei.ttf", (e.__big and fBig or fSmall), "OUTLINE")
                end
            end
        end
    end
end

function M.SegNoItems(id, floor, segs, cw, ch, hidden)
    local items = {}
    if not cw or cw <= 0 or not ch or ch <= 0 then return items end
    local kx, ky = cw * 0.01, ch * 0.01
    if type(segs) == "table" then
        for i = 1, #segs do
            local sg = segs[i]
            local no = sg and sg.no
            local pts = sg and sg.pts
            if no and no ~= "" and no ~= "-" and pts and #pts > 0
                    and not (hidden and hidden(i)) then
                local at = sg.noAt
                if type(at) ~= "number" or at < 1 or at > #pts then at = 1 end
                local p = pts[at]
                local cr, cg, cb = M.RouteColor(sg.t0 or 0)
                items[#items + 1] = { cr, cg, cb, tostring(no),
                                      p[1] * kx, p[2] * ky, #tostring(no) >= 3 }
            end
        end
    end
    local pins = id and floor and ns.DungeonRouteNo and ns.DungeonRouteNo[id]
    pins = pins and pins[floor]
    if type(pins) == "table" then
        for i = 1, #pins do
            local e = pins[i]
            if e and e[1] and e[2] and e[3] then
                items[#items + 1] = { 0.93, 0.78, 0.42, tostring(e[1]),
                                      e[2] * kx, e[3] * ky, #tostring(e[1]) >= 3 }
            end
        end
    end
    return items
end

function M.SyncRouteNo(id, floor, cw, ch)
    local frame = M.frame
    local host = frame and frame.route
    if not host then return end
    local segs = M.RouteOn(id) and not M.routeOff
        and floor and ns.DungeonRoute and ns.DungeonRoute[id] and ns.DungeonRoute[id][floor]
    local items = M.SegNoItems(id, floor, segs, cw, ch, function(i)
        return M.routeOff or M.routeHidden[M.RouteSegKey(id, floor, i)]
    end)
    frame.noUsed = M.SyncNoBadges(host, "detail", cw, ch, items)
end

function M.ShowRouteMenu(owner)
    local id, floor = M.curId, M.FloorNumAt(M.curId, M.curLayer or 1)
    if not M.RouteOn(id) then return end
    local segs = id and ns.DungeonRoute and ns.DungeonRoute[id] and ns.DungeonRoute[id][floor]
    if type(segs) ~= "table" or #segs == 0 then return end
    local items = {}
    items[#items + 1] = {
        text = format(L["路线显示：%s"], M.routeOff and L["关"] or L["开"]),
        checked = not M.routeOff,
        color = M.routeOff and ("|cff7a6a52") or nil,
        func = function()
            M.SetRouteOff(not M.routeOff)
            M.SyncRoute(id, floor, M.frame and M.frame.pinW, M.frame and M.frame.pinH)
            M.SyncPinBtns()
            M.ShowRouteMenu(owner)
        end,
    }
    items[#items + 1] = {
        text = L["全部显示"],
        func = function()
            local wasOff = M.routeOff
            for i = 1, #segs do
                M.routeHidden[M.RouteSegKey(id, floor, i)] = nil
            end
            M.SaveSegHidden(id, floor)
            if wasOff then
                M.SetRouteOff(false)
            else
                M.SaveMapFlags()
            end
            M.SyncRoute(id, floor, M.frame and M.frame.pinW, M.frame and M.frame.pinH)
            M.SyncPinBtns()
            M.ShowRouteMenu(owner)
        end,
    }
    items[#items + 1] = {
        text = L["全部隐藏"],
        func = function()
            for i = 1, #segs do
                M.routeHidden[M.RouteSegKey(id, floor, i)] = true
            end
            M.SaveSegHidden(id, floor)
            M.SyncRoute(id, floor, M.frame and M.frame.pinW, M.frame and M.frame.pinH)
            M.SyncPinBtns()
        end,
    }
    for i = 1, #segs do
        local k = M.RouteSegKey(id, floor, i)
        local hid = (M.routeOff or M.routeHidden[k]) and true or false
        items[#items + 1] = {
            text = FloorWord(segs[i].from) .. " → " .. FloorWord(segs[i].to),
            checked = not hid,
            color = hid and ("|cff7a6a52") or nil,
            func = function()
                if M.routeOff then
                    M.routeHidden[k] = nil
                    M.SetRouteOff(false)
                elseif hid then
                    M.routeHidden[k] = nil
                else
                    M.routeHidden[k] = true
                end
                M.SaveSegHidden(id, floor)
                M.SyncRoute(id, floor, M.frame and M.frame.pinW, M.frame and M.frame.pinH)
                M.SyncPinBtns()
                M.ShowRouteMenu(owner)
            end,
        }
    end
    items[#items + 1] = {
        text = format(L["配色：%s"], M.ROUTE_PAL_NAMES[M.routePalette] or M.routePalette),
        color = ("|cffe0c060"),
        func = function()
            M.CycleRoutePalette()
            M.SaveMapFlags()
            M.SyncRoute(id, floor, M.frame and M.frame.pinW, M.frame and M.frame.pinH)
            M.ShowRouteMenu(owner)
        end,
    }
    items[#items + 1] = {
        text = format(L["路线样式：%s"], M.ROUTE_STYLE_NAMES[M.RouteStyle()] or M.RouteStyle()),
        color = ("|cffe0c060"),
        func = function()
            local order = M.ROUTE_STYLE_ORDER
            local cur = M.RouteStyle()
            local nxt = "dots"
            for i = 1, #order do
                if order[i] == cur then nxt = order[i % #order + 1] break end
            end
            M.SetRouteStyle(nxt)
            M.SaveMapFlags()
            resyncRouteAll()
            M.ShowRouteMenu(owner)
        end,
    }
    items[#items + 1] = {
        text = M.routeThin and L["路线改为粗线"] or L["路线改为细线"],
        color = ("|cffe0c060"),
        func = function()
            M.routeThin = not M.routeThin
            M.SaveMapFlags()
            M.SyncRoute(id, floor, M.frame and M.frame.pinW, M.frame and M.frame.pinH)
            M.ShowRouteMenu(owner)
        end,
    }
    ns.hui.ShowMenu(items, { owner = owner, anchor = owner })
end

local ROUTE_NO_SIZES = { 14, 20, 26, 34 }

local function resyncRouteAll()
    local id, floor = M.curId, M.FloorNumAt(M.curId or 0, M.curLayer or 1)
    if id and floor and M.RouteOn(id) then
        M.SyncRoute(id, floor, M.frame and M.frame.pinW, M.frame and M.frame.pinH)
    end
    local MWm = ns.MapWindowModule
    if MWm and MWm.Sync then pcall(MWm.Sync) end
    if MWm and MWm.MiniSync then pcall(MWm.MiniSync, true) end
    local W = ns.MapWorldModule
    if W and W.Sync then pcall(W.Sync) end
end
M.ResyncRouteAll = resyncRouteAll

function M.RouteSetItems(rebuild)
    rebuild = rebuild or function() end
    local cur = tonumber(ns.RouteNoSize) or 20
    local items = {}
    items[#items + 1] = {
        text = format(L["配色：%s"], M.ROUTE_PAL_NAMES[M.routePalette] or M.routePalette),
        color = ("|cffe0c060"),
        func = function()
            M.CycleRoutePalette()
            M.SaveMapFlags()
            resyncRouteAll()
            rebuild()
        end,
    }
    items[#items + 1] = {
        text = M.routeThin and L["路线改为粗线"] or L["路线改为细线"],
        color = ("|cffe0c060"),
        func = function()
            M.routeThin = not M.routeThin
            M.SaveMapFlags()
            resyncRouteAll()
            rebuild()
        end,
    }
    items[#items + 1] = {
        text = format(L["路线序号大小：%d"], cur),
        color = ("|cffe0c060"),
        func = function()
            local nxt = ROUTE_NO_SIZES[1]
            for i = 1, #ROUTE_NO_SIZES do
                if ROUTE_NO_SIZES[i] == cur then nxt = ROUTE_NO_SIZES[i % #ROUTE_NO_SIZES + 1] break end
            end
            ns.RouteNoSize = nxt
            M.SaveMapFlags()
            resyncRouteAll()
            rebuild()
        end,
    }
    return items
end

function M.ShowRouteSetMenu(owner)
    if not (ns.hui and ns.hui.ShowMenu) then return end
    ns.hui.ShowMenu(M.RouteSetItems(function() M.ShowRouteSetMenu(owner) end), { owner = owner, anchor = owner })
end

M.mapSuppress = nil
function M.SetMapSuppress(on)
    M.mapSuppress = on and true or nil
end

function M.ResetSideAfterSwitch(frame, id, detailEn)
    if not frame then return end
    frame.sideQuests = nil
    frame.__sideFor = nil
    frame.__syncSig = nil
    frame.__viewSig = nil
    frame.__listSig = nil
    frame.__detKey = nil
    if frame.listRows then
        for i = 1, #frame.listRows do frame.listRows[i]:Hide() end
    end
    if frame.listChild then frame.listChild:SetHeight(30) end
    if frame.listScroll then frame.listScroll:Show() end
    if frame.side then frame.side:Show() end
    frame.__listReady = nil
    frame.__blocksReady = nil
    frame.__rowsReady = nil
    frame.__poolsReady = nil
    M.EnsureListRows(frame)
    M.EnsureBlocks(frame)
    M.EnsureSideRows(frame)
    if not (frame.__listReady and frame.__blocksReady and frame.__rowsReady) then
        if M.EnsureSideReady then M.EnsureSideReady(frame) end
    end
    M.SyncPins()
    M.SyncSide(frame, true)
    if not (frame.__listReady and frame.__blocksReady and frame.__rowsReady) then
        print((_G.DF_NS.VisualComp.Code("ff8080") .. ns.TR("[DF]|r 侧栏行池未就绪 list=")) .. tostring(frame.__listReady) .. " blocks=" .. tostring(frame.__blocksReady) .. " rows=" .. tostring(frame.__rowsReady)
            .. " frame=" .. tostring(frame) .. " curId=" .. tostring(M.curId))
        if M.EnsureSideReady then M.EnsureSideReady(frame) end
        M.SyncSide(frame, true)
    end
end

function M.SyncPins()
    local frame = M.frame
    if not frame then return end
    if not frame.__pinsReady then return end
    local cw, ch = frame.pinW, frame.pinH
    if type(cw) ~= "number" or type(ch) ~= "number" or cw <= 0 or ch <= 0 then
        cw, ch = nil, nil
    end
    local list, n = nil, 0
    local floor
    if M.curId and M.LayersFor(M.curId) then
        floor = M.FloorNumAt(M.curId, M.curLayer or 1)
    elseif M.curId and M.CustomFor(M.curId) then
        floor = 1
    end
    if M.curId and floor then
        list = M.PinsFor(M.curId, floor)
        local ex = M.ExtraPinsFor(M.curId, floor)
        if ex then
            for i = 1, #ex do
                list = list or {}
                list[#list + 1] = ex[i]
            end
        end
        local nts = M.NotePinsFor(M.curId, floor)
        if nts then
            for i = 1, #nts do
                list = list or {}
                list[#list + 1] = nts[i]
            end
        end
    end
    if list and #list > 0 and (M.hideBossPins or M.hideQuestPins or M.hideNotePins) then
        local keep = {}
        for i = 1, #list do
            local p = list[i]
            local k = p.kind or "boss"
            local hide = (M.hideBossPins and (k == "boss" or k == "rare"))
                      or (M.hideQuestPins and (k == "icon"
                          or (k == "quest" and DG.QuestState(p.id) == "todo")))
                      or (M.hideNotePins and k == "note")
            if not hide then keep[#keep + 1] = p end
        end
        list = keep
    end
    if list and #list > 0 and cw and ch then
        local lockedPre, preBlock = {}, {}
        if M.QuestPinsOn() then
            for i = 1, #list do
                local p = list[i]
                if (p.kind or "") == "quest" and p.id then
                    local row = DG.QuestRowByID and DG.QuestRowByID(p.id)
                    local pre = row and row[9]
                    if type(pre) == "table" then
                        for _, seg in ipairs(pre) do
                            if DG.QuestState(seg) ~= "done" then
                                lockedPre[p.id] = seg
                                preBlock[seg] = p.id
                                break
                            end
                        end
                    end
                end
            end
        end
        if frame.ensurePins then frame.ensurePins(math.min(#list, M.MAX_PINS)) end
        for i = 1, #list do
            if i > M.MAX_PINS then break end
            n = n + 1
            local p = list[i]
            local bt = frame.pinBtns[n]
            local kind = p.kind or "boss"
            local ps = M.PinScale()
            local dim = (kind == "boss") and M.RareBoss(M.curId, p.en) or false
            local dead = (kind == "boss") and bossKilled(M.curId, p.en) or false
            local pa = dim and 0.5 or 1
            bt:SetAlpha(pa)
            bt.nm:SetAlpha(pa)
            local skip = nil
            bt.__kind, bt.__p = kind, p
            bt.__en, bt.__zh = p.en, p.zh
            if bt.entry then bt.entry:Hide() end
            if bt.rim then bt.rim:Hide() end
            if bt.sym then bt.sym:Hide() end
            if kind == "note" or kind == "quest" or kind == "icon" then
                bt:SetFrameLevel(frame.pins:GetFrameLevel() + 2)
            else
                bt:SetFrameLevel(frame.pins:GetFrameLevel())
            end
            bt.__qState, bt.__qPre, bt.__qPreOf, bt.__qNeedLv = nil, nil, nil, nil
            M.PinPoint(bt, p, cw, ch)
            local nm, cr, cg, cb
            if kind == "boss" then
                nm = p.zh or p.en or ""
                cr, cg, cb = M.BossColor(M.curId, p.en)
            elseif kind == "quest" then
                nm = ""
                cr, cg, cb = Unpack(C_GOLD)
            elseif kind == "icon" then
                nm = ""
                cr, cg, cb = Unpack(C_GOLD)
            elseif kind == "prev" or kind == "next" then
                nm = ""
                cr, cg, cb = Unpack(C_GOLD)
            elseif kind == "object" then
                nm = DG.ItemName(p.id)
                cr, cg, cb = Unpack(C_TEXT)
            elseif kind == "entrance" then
                nm = ""
                cr, cg, cb = Unpack(C_GOLD)
            elseif kind == "dungeon" then
                nm = ""
                cr, cg, cb = Unpack(C_GOLD)
            elseif kind == "note" then
                nm = ""
                cr, cg, cb = 1, 1, 1
            else
                nm = p.name or ""
                cr, cg, cb = 0.72, 0.76, 0.85
            end
            if kind == "quest" then
                local st = DG.QuestState(p.id)
                local qrow = DG.QuestRowByID and DG.QuestRowByID(p.id)
                local needLv = (type(qrow) == "table") and qrow[3] or nil
                bt.__qNeedLv = needLv
                bt.__av:Hide()
                if st == "todo" then
                    if needLv and (UnitLevel("player") or 0) < needLv then
                        M.PaintQuestPin(bt, "lv", 1)
                        bt.__qState = "lv"
                    elseif lockedPre[p.id] then
                        M.PaintQuestPin(bt, "locked", 1)
                        bt.__qState, bt.__qPre = "locked", lockedPre[p.id]
                    elseif preBlock[p.id] then
                        M.PaintQuestPin(bt, "pre", 1)
                        bt.__qState, bt.__qPreOf = "pre", preBlock[p.id]
                    else
                        M.PaintQuestPin(bt, "avail", 1)
                        bt.__qState = "avail"
                    end
                else
                    if M.hideOtherPins then
                        skip = true
                    else
                        M.PaintQuestPin(bt, st, (st == "done" or st == "active") and 0.45 or 1)
                        bt.__qState = st
                    end
                end
            elseif kind == "entrance" then
                bt.dot:Hide()
                bt.entry:SetAtlas((ns.IsRaidMap and ns.IsRaidMap(M.curId)) and "raid" or "dungeon")
                bt.entry:Show()
                bt.__av:Hide()
            elseif kind == "dungeon" then
                bt.dot:SetShown(true)
                bt.dot:SetTexture(M.PIN_DOOR_TEX)
                bt.dot:SetVertexColor(1, 1, 1)
                bt.__av:Hide()
            elseif kind == "icon" then
                M.PaintQuestPin(bt, "avail", 1)
                bt.__av:Hide()
            elseif kind == "prev" or kind == "next" then
                bt.dot:SetShown(true)
                bt.dot:SetTexture((kind == "prev") and M.PIN_STAIR_UP_TEX or M.PIN_STAIR_DN_TEX)
                bt.dot:SetVertexColor(1, 1, 1)
                bt.__av:Hide()
            elseif kind == "object" then
                bt.dot:SetShown(true)
                bt.dot:SetTexture(DG.ItemIcon(p.id))
                bt.dot:SetVertexColor(1, 1, 1)
                bt.__av:Hide()
            elseif kind == "rare" then
                bt.dot:SetShown(true)
                bt.dot:SetTexture(M.PIN_BOSS_TEX)
                bt.dot:SetVertexColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb))
                bt.__av:Hide()
            elseif kind == "note" then
                bt.dot:SetShown(true)
                bt.dot:SetTexture(M.PIN_NOTE_TEX)
                bt.dot:SetVertexColor(1, 1, 1)
                bt.__av:Hide()
            else
                bt.dot:Hide()
                bt.__av:Show()
                local isSel = (M.detailEn == p.en) or false
                local asz = (isSel and M.PIN_SIZE or M.PIN_MIN) * ps
                bpPaint(bt.__av, bpDisp(M.curId, p.en), cr, cg, cb, asz)
                bpDim(bt.__av, (dead and not dim) and M.DEAD_ALPHA or 1)
                bpDead(bt.__av, dead, asz)
            end
            local sel = (kind == "boss") and (M.detailEn == p.en) or false
            if kind == "boss" and not sel then nm = "" end
            bt.nm:SetText(nm or "")
            if bt.__glow then
                local g = M.PIN_GLOW_GAIN
                bt.__glow:SetVertexColor(_G.DF_NS.VisualComp.RGB(cr * g, cg * g, cb * g))
                bt.__glow:SetShown(sel)
            end
            if bt.__ring then
                if M.hoverQuestId and kind == "quest" and p and p.id == M.hoverQuestId then
                    local c = M.PIN_HL_RING_RGB
                    bt.__ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
                    bt.__ring:Show()
                elseif bt == M.pulseBtn and (M.pulseUntil or 0) > GetTime() then
                    bt.__ring:Show()
                else
                    bt.__ring:Hide()
                end
            end
            bt.nm:ClearAllPoints()
            bt.nm:SetPoint("TOP", bt.dot, "BOTTOM", 0, -2)
            bt.nm:SetJustifyH("CENTER")
            local fpath, fflags = FPath(bt.nm), FFlags(bt.nm, "OUTLINE")
            bt.nm:SetFont(fpath, sel and 14 or 12, fflags)
            bt.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb))
            bt.dot:ClearAllPoints()
            bt.dot:SetPoint("CENTER", bt, "CENTER", 0, 0)
            local dsz
            if kind == "note" then
                dsz = M.NOTE_SIZE
            elseif kind == "prev" or kind == "next" then
                dsz = M.STAIR_SIZE
            elseif kind == "quest" or kind == "icon" then
                dsz = M.PIN_QUEST_SIZE
            else
                dsz = sel and M.PIN_SIZE or M.PIN_MIN
            end
            bt.dot:SetSize(dsz * ps, dsz * ps)
            local bsz = dsz + 8
            bt:SetSize(bsz * ps, bsz * ps)
            bt:SetScript("OnClick", function(self) M.PinOnClick(self) end)
            bt:SetScript("OnEnter", M.PinOnEnter)
            bt:SetScript("OnLeave", M.PinOnLeave)
            if skip then
                bt.nm:SetText("")
                bt:Hide()
            else
                bt:Show()
            end
        end
    end
    for i = n + 1, #frame.pinBtns do
        frame.pinBtns[i]:Hide()
        frame.pinBtns[i].nm:SetText("")
    end
    local show = (n > 0)
    if not show then
        for i = 1, #frame.pinBtns do
            frame.pinBtns[i]:Hide()
            frame.pinBtns[i].nm:SetText("")
        end
    end
    frame.pins:SetShown(show)
    M.RefreshPulse(frame)
    M.ResolvePendingArrive(frame)
    M.SyncPinBtns()
end

function M.PinOnClick(self, inWorld)
    local kind, p = self.__kind, self.__p
    if kind == "boss" and p and p.en then
        M.Select(p.en, self.__dfView)
    elseif kind == "quest" and p and p.id then
        M.GotoQuest(p.id, inWorld)
    elseif kind == "prev" or kind == "next" then
        local from = M.CurFloorNum()
        if M.StepFloor((kind == "next") and 1 or -1, p and p.to) then
            ns.PlaySound(1)
            M.PinOnLeave()
            M.StartPinPulse(from, kind, p and p.tox, p and p.toy)
            M.ArriveAt(from, kind, p and p.tox, p and p.toy, self.__dfView, self)
        end
    elseif kind == "entrance" and p and p.to then
        local from = M.CurFloorNum()
        if M.StepFloor(nil, p.to) then
            ns.PlaySound(1)
            M.PinOnLeave()
            M.StartPinPulse(from, "entrance", p.tox, p.toy)
            M.ArriveAt(from, "entrance", p.tox, p.toy, self.__dfView, self)
        end
    elseif kind == "dungeon" and p and p.id then
        M.GotoDungeon(p.id, inWorld)
    end
end

function M.GotoDungeon(id, inWorld)
    if not (id and M.DungeonPinName) then return end
    local MW = ns.MapWorldModule
    if MW and (inWorld or (MW.Active and MW.Active())) and ns.ShowDungeonDetail then
        local MWin = ns.MapWindowModule
        if MWin and MWin.Close then pcall(MWin.Close) end
        if MW then
            MW.suppress = true
            if MW.Active and MW.Active() then MW.Hide() end
        end
        if WorldMapFrame and WorldMapFrame.IsShown and WorldMapFrame:IsShown()
            and not (type(InCombatLockdown) == "function" and InCombatLockdown()) then
            HideUIPanel(WorldMapFrame)
        end
        ns.ShowDungeonDetail(id)
        local DU = ns.DungeonUI
        if DU and DU.SetDungeonTab then
            pcall(DU.SetDungeonTab, DU, "map")
        end
        return
    end
    local MWin = ns.MapWindowModule
    if MWin and MWin.Close then pcall(MWin.Close) end
    if MW then
        MW.suppress = true
        if MW.Active and MW.Active() then MW.Hide() end
    end
    if WorldMapFrame and WorldMapFrame.IsShown and WorldMapFrame:IsShown()
        and not (type(InCombatLockdown) == "function" and InCombatLockdown()) then
        HideUIPanel(WorldMapFrame)
    end
    if ns.ShowDungeonDetail then ns.ShowDungeonDetail(id) end
    local DU = ns.DungeonUI
    if DU and DU.SetDungeonTab then
        pcall(DU.SetDungeonTab, DU, "map")
    end
end

function M.QuestScrollTo(qid)
    local U = ns.DungeonUI
    local sc = U and U.dungeonQuestScroll
    local pool = U and U.dungeonQuestPool
    if not (qid and sc and type(pool) == "table" and type(pool.row) == "table") then return end
    for i = 1, #pool.row do
        local r = pool.row[i]
        if r and r.__q and r.__q[1] == qid and r:IsShown() and type(r.__vtop) == "number" then
            local h = sc:GetHeight() or 0
            local top = -r.__vtop
            local vs = sc:GetVerticalScroll() or 0
            if top < vs then
                vs = top
            elseif h > 0 and top + DG.Q_ROW_H > vs + h then
                vs = top + DG.Q_ROW_H - h
            end
            if vs < 0 then vs = 0 end
            pcall(sc.SetVerticalScroll, sc, vs)
            return
        end
    end
end

function M.GotoQuest(qid, inWorld)
    if not qid then return end
    local U = ns.DungeonUI
    if inWorld then
        local MW = ns.MapWorldModule
        local MWin = ns.MapWindowModule
        if MWin and MWin.Close then pcall(MWin.Close) end
        if MW then
            MW.suppress = true
            if MW.Active and MW.Active() then MW.Hide() end
        end
        if WorldMapFrame and WorldMapFrame.IsShown and WorldMapFrame:IsShown()
            and not (type(InCombatLockdown) == "function" and InCombatLockdown()) then
            HideUIPanel(WorldMapFrame)
        end
        if M.curId and ns.ShowDungeonDetail then ns.ShowDungeonDetail(M.curId) end
    end
    if not U then return end
    if U.SetDungeonTab then
        pcall(U.SetDungeonTab, U, "quest")
    end
    if U.SelectDungeonQuest then
        U:SelectDungeonQuest(qid)
    elseif U.RenderDungeonQuests then
        U:RenderDungeonQuests()
    end
    M.QuestScrollTo(qid)
end

local function PinLinkTip(p, dir)
    local _, _, lbl = M.StepTarget(dir, p and p.to)
    if not lbl then return nil end
    if p and p.to and p.to == M.CurFloorNum() then
        return L["点击跳到本层落点"]
    end
    return format(L["点击切换地图：%s"], lbl)
end

function M.PinOnEnter(self)
    local p = self.__p
    if not p then return end
    M.HoverFromPin(self)
    if self.__kind == "boss" then
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        local cr, cg, cb = M.BossColor(M.curId, p.en)
        _G.DF_NS.VisualComp.AddLine(GameTooltip, p.zh or p.en or "", cr, cg, cb, true)
        _G.DF_NS.VisualComp.AddLine(GameTooltip, L["点击查看首领详情"], 0.7, 0.7, 0.7, true)
        GameTooltip:Show()
        return
    end
    if self.__kind == "object" then
        DG.ShowItemTip(self, { p.id })
        return
    end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    if self.__kind == "quest" then
        local st = self.__qState
        local nm, ok = DG.QuestName(p.id)
        if not ok then DG.RequestQuest(p.id) end
        local pend = nil
        if not ok then
            pend = { p.id }
        end
        if st == "locked" then
            local _, preOk = DG.QuestName(self.__qPre)
            if not preOk then
                pend = pend or {}
                pend[#pend + 1] = self.__qPre
            end
        elseif st == "pre" then
            local _, blkOk = DG.QuestName(self.__qPreOf)
            if not blkOk then
                pend = pend or {}
                pend[#pend + 1] = self.__qPreOf
            end
        end
        if pend and C_Timer and C_Timer.After then
            local bt = self
            local got = {}
            local delays = { 0.25, 0.7, 1.5, 3, 5, 8 }
            local function probe(i)
                C_Timer.After(delays[i], function()
                    if bt.__kind ~= "quest" or bt.__p ~= p then return end
                    if not (GameTooltip and GameTooltip.IsShown and GameTooltip:IsShown()) then return end
                    if GameTooltip.GetOwner and GameTooltip:GetOwner() ~= bt then return end
                    local hit, all = false, true
                    for j = 1, #pend do
                        local qid = pend[j]
                        if not got[qid] then
                            local _, ok2 = DG.QuestName(qid)
                            if ok2 then
                                got[qid] = true
                                hit = true
                            else
                                all = false
                            end
                        end
                    end
                    if hit then M.PinOnEnter(bt) end
                    if not all and i < #delays then probe(i + 1) end
                end)
            end
            probe(1)
        end
        if st == "lv" then
            _G.DF_NS.VisualComp.AddLine(GameTooltip, nm or L["任务"], 0.72, 0.76, 0.85, true)
            _G.DF_NS.VisualComp.AddLine(GameTooltip, format(L["等级未达到：需要角色等级 %d"], self.__qNeedLv or 0), 1, 0.82, 0, true)
        elseif st == "locked" then
            local preNm, preOk = DG.QuestName(self.__qPre)
            if not preOk and self.__qPre then DG.RequestQuest(self.__qPre) end
            _G.DF_NS.VisualComp.AddLine(GameTooltip, nm or L["任务"], 0.72, 0.76, 0.85, true)
            _G.DF_NS.VisualComp.AddLine(GameTooltip, format(L["需先完成：%s"], preNm or L["前置任务"]), 1, 0.82, 0, true)
        elseif st == "pre" then
            local blkNm, blkOk = DG.QuestName(self.__qPreOf)
            if not blkOk and self.__qPreOf then DG.RequestQuest(self.__qPreOf) end
            _G.DF_NS.VisualComp.AddLine(GameTooltip, nm or L["任务"], 0.42, 0.62, 0.95, true)
            _G.DF_NS.VisualComp.AddLine(GameTooltip, format(L["完成本任务后解锁：%s"], blkNm or ""), 1, 0.82, 0, true)
        elseif st == "done" then
            _G.DF_NS.VisualComp.AddLine(GameTooltip, nm or L["任务"], 0.42, 0.72, 0.45, true)
            _G.DF_NS.VisualComp.AddLine(GameTooltip, L["已完成"], 0.25, 0.85, 0.35, true)
        elseif st == "avail" then
            _G.DF_NS.VisualComp.AddLine(GameTooltip, nm or L["任务"], 0.78, 0.78, 0.78, true)
            _G.DF_NS.VisualComp.AddLine(GameTooltip, L["未接取"], 0.55, 0.55, 0.55, true)
        elseif st == "ready" then
            _G.DF_NS.VisualComp.AddLine(GameTooltip, nm or L["任务"], 0.15, 0.72, 0.7, true)
            _G.DF_NS.VisualComp.AddLine(GameTooltip, L["完成未上交"], 0.15, 0.82, 0.78, true)
        elseif st == "active" then
            _G.DF_NS.VisualComp.AddLine(GameTooltip, nm or L["任务"], 1, 0.82, 0, true)
            _G.DF_NS.VisualComp.AddLine(GameTooltip, L["进行中"], 1, 0.82, 0, true)
        else
            _G.DF_NS.VisualComp.AddLine(GameTooltip, nm or L["任务"], 1, 0.82, 0, true)
        end
        if p.text and p.text ~= "" then
            _G.DF_NS.VisualComp.AddLine(GameTooltip, p.text, 0.88, 0.85, 0.78, true)
        end
        _G.DF_NS.VisualComp.AddLine(GameTooltip, L["点击查看任务详情"], 0.7, 0.7, 0.7, true)
    elseif self.__kind == "dungeon" then
        if p.id then
            _G.DF_NS.VisualComp.AddLine(GameTooltip, M.DungeonPinName(p.id), 1, 0.82, 0, true)
        else
            _G.DF_NS.VisualComp.AddLine(GameTooltip, L["副本入口"], 1, 0.82, 0, true)
        end
        if p.text and p.text ~= "" then
            GameTooltip:AddLine(p.text, 1, 1, 1, true)
        end
        if p.id then
            _G.DF_NS.VisualComp.AddLine(GameTooltip, L["点击切换地图"], 0.7, 0.7, 0.7, true)
        end
    elseif self.__kind == "entrance" then
        _G.DF_NS.VisualComp.AddLine(GameTooltip, L["副本入口"], 1, 0.82, 0, true)
        if p.text and p.text ~= "" then
            GameTooltip:AddLine(p.text, 1, 1, 1, true)
        end
        local tip = PinLinkTip(p, nil)
        if tip then
            _G.DF_NS.VisualComp.AddLine(GameTooltip, tip, 0.7, 0.9, 0.7, true)
        end
    elseif self.__kind == "icon" then
        _G.DF_NS.VisualComp.AddLine(GameTooltip, L["任务"], 1, 0.82, 0, true)
        if p.text and p.text ~= "" then
            GameTooltip:AddLine(p.text, 1, 1, 1, true)
        end
    elseif self.__kind == "prev" then
        _G.DF_NS.VisualComp.AddLine(GameTooltip, L["上楼"], 1, 0.82, 0, true)
        if p.text and p.text ~= "" then
            GameTooltip:AddLine(p.text, 1, 1, 1, true)
        end
        local tip = PinLinkTip(p, -1)
        if tip then
            if p.text and p.text ~= "" and p.to ~= M.CurFloorNum() then
                _G.DF_NS.VisualComp.AddLine(GameTooltip, L["点击切换地图"], 0.7, 0.9, 0.7, true)
            else
                _G.DF_NS.VisualComp.AddLine(GameTooltip, tip, 0.7, 0.9, 0.7, true)
            end
        end
    elseif self.__kind == "next" then
        _G.DF_NS.VisualComp.AddLine(GameTooltip, L["下楼"], 1, 0.82, 0, true)
        if p.text and p.text ~= "" then
            GameTooltip:AddLine(p.text, 1, 1, 1, true)
        end
        local tip = PinLinkTip(p, 1)
        if tip then
            if p.text and p.text ~= "" and p.to ~= M.CurFloorNum() then
                _G.DF_NS.VisualComp.AddLine(GameTooltip, L["点击切换地图"], 0.7, 0.9, 0.7, true)
            else
                _G.DF_NS.VisualComp.AddLine(GameTooltip, tip, 0.7, 0.9, 0.7, true)
            end
        end
    elseif self.__kind == "rare" then
        _G.DF_NS.VisualComp.AddLine(GameTooltip, L["稀有"] .. L["："] .. (p.name or ""), 0.72, 0.76, 0.85, true)
    elseif self.__kind == "note" then
        _G.DF_NS.VisualComp.AddLine(GameTooltip, L["注释"], 1, 0.82, 0, true)
        if p.text and p.text ~= "" then
            GameTooltip:AddLine(p.text, 1, 1, 1, true)
        end
    end
    GameTooltip:Show()
end

function M.PinOnLeave()
    GameTooltip:Hide()
    local frame = M.frame
    local W = ns.MapWorldModule
    local v = W and W.view
    local hosts = { frame and frame.route, v and v.route }
    for i = 1, #hosts do
        local st = hosts[i] and hovers[hosts[i]]
        if st and st.seg then st.leaveAt = GetTime() end
    end
end

function M.OnQuestData(id)
    local owner = GameTooltip and GameTooltip.GetOwner and GameTooltip:GetOwner()
    if owner and owner.__kind == "quest" and owner.__p then
        if GameTooltip.IsShown and GameTooltip:IsShown() then
            local p = owner.__p
            if p.id == id or owner.__qPre == id or owner.__qPreOf == id then
                M.PinOnEnter(owner)
            end
        end
    end
    local f = M.frame
    if f and f.sideQuests and f:IsShown() and not M.__qListT then
        M.__qListT = C_Timer.After(0.25, function()
            M.__qListT = nil
            local ff = M.frame
            if ff and ff.sideQuests and ff:IsShown() then M.SyncSide() end
        end)
    end
end

function M.FitPinBtn(bt)
    local fs = bt and bt:GetFontString()
    local w = (fs and fs:GetStringWidth()) or 0
    bt:SetWidth(math.max(M.PIN_BTN_MIN, math.ceil(w + 22)))
end

function M.SyncPinBtns()
    local frame = M.frame
    if not frame then return end
    local hdr = frame.hdrCard
    local prev = hdr
    local bb = frame.bossPinBtn
    if bb then
        local any = M.HasKindPins(M.curId, "boss") or M.HasKindPins(M.curId, "quest")
            or M.HasKindPins(M.curId, "note") or M.HasKindPins(M.curId, "stairs")
        local dim = (M.hideBossPins and M.HasKindPins(M.curId, "boss"))
            or (M.hideQuestPins and M.HasHiddenQuestPins(M.curId))
            or (M.hideNotePins and M.HasKindPins(M.curId, "note"))
            or (M.hideOtherPins and (M.HasStatePins(M.curId, "done") or M.HasStatePins(M.curId, "active"))) or false
        bb:SetText(L["图钉显示"])
        Host.SetButtonSelected(bb, dim)
        M.FitPinBtn(bb)
        bb:ClearAllPoints()
        if prev == hdr then
            bb:SetPoint("LEFT", hdr, "LEFT", M.SIDE_PAD, 0)
        else
            bb:SetPoint("LEFT", prev, "RIGHT", M.PIN_BTN_GAP, 0)
        end
        bb:SetShown(any)
        if any then prev = bb end
    end
    local rb = frame.routePinBtn
    if rb then
        local vis, tot = M.RouteVisibleCount(M.curId, M.FloorNumAt(M.curId, M.curLayer or 1))
        rb:SetText(L["路线显示"])
        Host.SetButtonSelected(rb, vis < tot)
        M.FitPinBtn(rb)
        rb:ClearAllPoints()
        if prev == hdr then
            rb:SetPoint("LEFT", hdr, "LEFT", M.SIDE_PAD, 0)
        else
            rb:SetPoint("LEFT", prev, "RIGHT", M.PIN_BTN_GAP, 0)
        end
        rb:SetShown(M.HasRoute(M.curId))
    end
end

function M.ToggleBossPins()
    M.hideBossPins = not M.hideBossPins
    M.SaveMapFlags()
    M.SyncPins()
end

function M.ToggleQuestPins()
    M.hideQuestPins = not M.hideQuestPins
    M.SaveMapFlags()
    M.SyncPins()
end

function M.ToggleNotePins()
    M.hideNotePins = not M.hideNotePins
    M.SaveMapFlags()
    M.SyncPins()
end

function M.ToggleOtherPins()
    M.hideOtherPins = not M.hideOtherPins
    M.SaveMapFlags()
    M.SyncPins()
end

function M.ToggleSelf()
    M.hideSelf = not M.hideSelf
    M.SaveMapFlags()
    local MP = ns.MapPlayer
    if MP and MP.views then
        for v in pairs(MP.views) do pcall(MP.Sync, v) end
    end
    local MC = ns.MapCalib
    if MC and MC.Keep then
        if M.hideSelf then
            pcall(MC.Keep, false)
        elseif MP and MP.armDriver then
            pcall(MP.armDriver)
        end
    end
end

function M.ShowPinMenu(owner)
    local items = {}
    local kinds = {
        { key = "boss", label = L["首领图钉"], off = M.hideBossPins },
        { key = "quest", label = L["未接取任务图钉"], off = M.hideQuestPins },
        { key = "note", label = L["提示图钉"], off = M.hideNotePins },
    }
    local states = {
        { key = "other", label = L["非未接取任务"], off = M.hideOtherPins },
    }
    for i = 1, #kinds do
        local kd = kinds[i]
        local has = M.HasKindPins(M.curId, kd.key)
        items[#items + 1] = {
            text = kd.label,
            checked = has and not kd.off,
            color = (not has or kd.off) and ("|cff7a6a52") or nil,
            func = function()
                if kd.key == "boss" then
                    M.ToggleBossPins()
                elseif kd.key == "quest" then
                    M.ToggleQuestPins()
                else
                    M.ToggleNotePins()
                end
                M.SyncPinBtns()
                M.ShowPinMenu(owner)
            end,
        }
    end
    for i = 1, #states do
        local kd = states[i]
        items[#items + 1] = {
            text = kd.label,
            checked = not kd.off,
            color = kd.off and ("|cff7a6a52") or nil,
            func = function()
                M.ToggleOtherPins()
                M.SyncPinBtns()
                M.ShowPinMenu(owner)
            end,
        }
    end
    if ns.PathLocator and ns.PathLocator.Enabled and ns.PathLocator.Enabled() then
        items[#items + 1] = {
            text = L["自身位置"],
            checked = not M.hideSelf,
            color = M.hideSelf and ("|cff7a6a52") or nil,
            func = function()
                M.ToggleSelf()
                M.ShowPinMenu(owner)
            end,
        }
    end
    ns.hui.ShowMenu(items, { owner = owner, anchor = owner })
end

local function layoutMapLoot(r, native)
    local width = r:GetWidth() - M.CARD_ICON - 12
    if native then
        local tag = r.tag:IsShown() and (r.tag:GetStringWidth() + 6) or 0
        ns.ForeverSkin.FitLabel(r.name,width - r.ch:GetStringWidth() - 12,M.CARD_FS_NAME,11)
        ns.ForeverSkin.FitLabel(r.tp,width - tag - 6,M.CARD_FS_META,11)
    else
        r.name:SetWidth(width - 34)
        r.name:SetFont(FPath(r.name),M.CARD_FS_NAME,FFlags(r.name,""))
        r.tp:SetWidth(0)
        r.tp:SetWordWrap(true)
    end
end

local function layoutMapBoss(r, native)
    local pad = r.rare and r.rare:IsShown() and (12 + r.rare:GetWidth()) or 6
    local split = native and r.npc:IsShown()
    r.fs:ClearAllPoints()
    r.npc:ClearAllPoints()
    if native then
        ns.ForeverSkin.FitLabel(r.fs,r:GetWidth()-44-pad,14,12)
        if split then
            r.fs:SetPoint("TOPLEFT", r, "TOPLEFT", 44, -3)
            r.npc:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 44, 3)
        else
            r.fs:SetPoint("LEFT", r.__av, "RIGHT", 6, 0)
        end
    else
        r.fs:SetFont(FPath(r.fs),14,FFlags(r.fs,""))
        r.fs:SetWidth(0)
        r.fs:SetWordWrap(true)
        r.fs:SetPoint("LEFT", r.__av, "RIGHT", 6, 0)
        r.fs:SetPoint("RIGHT", r, "RIGHT", -pad, 0)
        r.npc:SetPoint("LEFT", r.fs, "LEFT", r.fs:GetStringWidth() + 6, 0)
    end
end

local function mapTitleHeight(frame, native)
    local fs = frame.detName
    fs:SetWordWrap(native)
    if not native then fs:SetWidth(frame.innerW - 90) return 26 end
    fs:SetWidth(math.max(1,frame.innerW - frame.detBack:GetWidth() - 8))
    return math.max(30,fs:GetStringHeight() + 8)
end

if ns.ForeverSkin then
    ns.ForeverSkin.OnChange(function(native)
        local f = M.frame
        if not (f and f.__rowsReady and f.detName) then return end
        for _,r in ipairs(f.listRows) do
            if r.__en then layoutMapBoss(r,native) end
            if r.__handbookRow then StyleMapBossRow(r, f == M.frame and native and true or false, false) end
        end
        if M.SyncPins then M.SyncPins() end
        if M.SyncSide then M.SyncSide(f) end
        for _,r in ipairs(f.lootRows) do
            if r.__it then layoutMapLoot(r,native) end
        end
        if not f.detScroll:IsShown() then return end
        local y = mapTitleHeight(f,native)
        for _,blk in ipairs({f.blkLoot,f.blkSkill,f.blkGuide}) do
            if blk:IsShown() then
                blk:SetPoint("TOPLEFT",f.detChild,"TOPLEFT",0,-y)
                y = y + blk:GetHeight() + M.BLK_GAP
            end
        end
        f.detChild:SetHeight(math.max(30,y-M.BLK_GAP+10))
        DG.ClampScroll(f.detScroll,f.detChild,f.detScroll:GetVerticalScroll())
        M.SyncScrollBar(f.detScroll)
    end)
end

local function layoutLootRow(r, it, y, rowW, native)
    local id = it[1]
    r.icon:SetTexture(DG.ItemIcon(id))
    if ns.hui and ns.hui.SetIconRing then
        ns.hui.SetIconRing(r.icon, { ns.hui.QColor(DG.QualOf(id)) })
    end
    local nm, hasName = DG.ItemName(id)
    r.name:SetText(nm)
    if hasName then
        r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(DG.QColor(DG.QualOf(id))))
    else
        r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
    end
    r.tp:SetText(DG.ItemMeta(id))
    r.ch:SetText(DG.Pct(it[2]) or "")
    r.tag:SetShown(it[3] and true or false)
    r.__it = it
    PiecesSetShown(r.__hl, false)
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", r:GetParent(), "TOPLEFT", M.BLK_PAD, y)
    r:SetSize(rowW, M.CARD_H)
    if native then layoutMapLoot(r,true) end
    r:Show()
end

local function LayoutCardHead(blk, ttl, isClosed)
    blk.hit:ClearAllPoints()
    blk.hit:SetPoint("TOPLEFT", blk, "TOPLEFT", 0, 0)
    blk.hit:SetPoint("TOPRIGHT", blk, "TOPRIGHT", 0, 0)
    blk.hit:Show()
    blk.arrD:SetShown(not isClosed)
    blk.arrU:SetShown(isClosed)
    ttl:ClearAllPoints()
    ttl:SetPoint("TOPLEFT", blk, "TOPLEFT", M.BLK_TITLE_X, -M.BLK_TITLE_TOP)
end

local BOSS_MODEL_LATE = { 0.6, 3.5 }

function M.BossModelProbeLoaded(m)
    local ok, v = pcall(m.GetDisplayInfo, m)
    return (ok and type(v) == "number" and v ~= 0) or false
end

function M.BossModelAlpha(m, v)
    if m.SetAlpha then m:SetAlpha(v) end
end

function M.BossModelPose(m)
    m:SetRotation(math.rad(-15))
    if m.SetPortraitZoom then pcall(m.SetPortraitZoom, m, 0.52) end
    if m.SetFacing then pcall(m.SetFacing, m, 0) end
end

local function ApplyModel(m, npc, disp)
    if disp and type(m.SetDisplayInfo) == "function" then
        pcall(m.SetDisplayInfo, m, disp)
    elseif npc then
        if m.ClearModel then pcall(m.ClearModel, m) end
        m:SetCreature(npc)
    end
end

function M.BossModelLateCheck(m, npc, disp)
    if type(C_Timer) ~= "table" or type(C_Timer.After) ~= "function" then return end
    for i = 1, #BOSS_MODEL_LATE do
        C_Timer.After(BOSS_MODEL_LATE[i], function()
            if not (m:IsShown() and m.__npc == npc and m.__disp == disp) then return end
            if M.BossModelProbeLoaded(m) then return end
            if i < #BOSS_MODEL_LATE then
                ApplyModel(m, npc, disp)
                M.BossModelPose(m)
            else
                m.__npc, m.__disp = nil, nil
                m:Hide()
            end
        end)
    end
end

function M.HideBossModel()
    local frame = M.frame
    local m = frame and frame.bossModel
    if not (m and m:IsShown()) then return end
    m:Hide()
end

function M.SyncBossModel()
    if type(InCombatLockdown) == "function" and InCombatLockdown() then return end
    local frame = M.frame
    if not (frame and frame.bossModel) then return end
    local npc, disp
    if M.detailEn then
        local bosses = M.BossesFor(M.curId)
        for i = 1, #(bosses or {}) do
            if bosses[i].en == M.detailEn then
                npc = tonumber(bosses[i].npc)
                local row = ns.BossModelDisplay and ns.BossModelDisplay[M.curId]
                disp = row and row[bosses[i].en] or nil
                break
            end
        end
        if not npc and not disp then M.detailEn = nil end
    end
    local m = frame.bossModel
    if (not npc and not disp)
       or (type(m.SetCreature) ~= "function" and type(m.SetDisplayInfo) ~= "function") then
        m.__npc, m.__disp = nil, nil
        M.BossModelAlpha(m, 1)
        m:Hide()
        return
    end
    m:Show()
    M.SyncBossModelSize(m)
    M.BossModelPose(m)
    if m.__npc ~= npc or m.__disp ~= disp then
        m.__npc, m.__disp = npc, disp
        ApplyModel(m, npc, disp)
        M.BossModelLateCheck(m, npc, disp)
    end
end

function M.SyncBossModelSize(m)
    if not m then return end
    m:SetSize(M.BOSS_MODEL_W, M.BOSS_MODEL_H)
    m:ClearAllPoints()
    m:SetPoint("TOP", U.dungeonDetailHero, "TOP", 0, -4)
end

local function SideCtx(frame)
    if frame and frame.__mapWin and ns.MapWindowModule then
        local MWm = ns.MapWindowModule
        local Wm = ns.MapWorldModule
        local id = MWm.curId or M.curId
        local den = frame.__detailEn
        return id, (Wm and Wm.curD) or M.curD, den, frame
    end
    return M.curId, M.curD, M.detailEn, nil
end

function M.SyncSide(forceFrame, force)
    local MWv = ns.MapWindowModule and ns.MapWindowModule.View
    local view = MWv and MWv()
    local frame = forceFrame or (M.SideHost and M.SideHost:IsShown() and M.SideHost) or (view and view:IsShown() and view) or M.frame
    if not frame then return end
    M.SyncBossModel()
    if force then
        if not M.EnsureSideReady(frame) then return end
    elseif not (frame.__listReady and frame.__blocksReady and frame.__rowsReady) then
        return
    end
    local id, sideD, detailEn, mapFrame = SideCtx(frame)
    local handbook = frame == M.frame and ns.ForeverSkin and ns.ForeverSkin.IsActive()
    local bosses = M.BossesFor(id)
    if force then
        frame.sideQuests = nil
        frame.__listSig = nil
        frame.__detKey = nil
        frame.__syncSig = nil
        frame.__viewSig = nil
        if frame.listScroll then frame.listScroll:SetVerticalScroll(0) end
    end
    if detailEn then
        local alive = false
        for i = 1, #(bosses or {}) do
            if bosses[i].en == detailEn then alive = true break end
        end
        if not alive then
            if mapFrame then mapFrame.__detailEn = nil else M.detailEn = nil end
            detailEn = nil
        end
    end
    if frame.__sideFor ~= id then
        frame.__sideFor = id
        frame.sideQuests = nil
        frame.__listSig = nil
        frame.__detKey = nil
        frame.__syncSig = nil
        frame.__viewSig = nil
        if frame.listScroll then frame.listScroll:SetVerticalScroll(0) end
    end
    local MW = ns.MapWorldModule
    local MWin = ns.MapWindowModule
    local nativeRow = frame.__mapWin and MWin and MWin.Skin and MWin.Skin() == "native" and true or false
    frame.__mapSkin = nativeRow and "native" or nil
    if frame.__skinBtns then
        for i = 1, #frame.__skinBtns do
            local p = frame.__skinBtns[i]
            p.native = nativeRow
            p:Apply()
        end
    end
    ApplyBlockSkin(frame, nativeRow)
    local inTask = M.sideTask and (MW and MW.view == frame)
    if inTask then
        frame.side:Hide()
    else
        frame.side:SetShown((frame.sideAvail or 999) >= 120)
    end

    if frame.sideQuests and frame.qToggleOK then
        frame.detScroll:Hide()
        frame.listScroll:Show()
        M.EnsureQuestRows(frame)
        frame.listHdr:SetText(L["任务"])
        frame.qBack:Show()
        if frame.qToggle then frame.qToggle:Hide() end
        for i = 1, #frame.listRows do frame.listRows[i]:Hide() end
        frame.listNote:Hide()
        local d = sideD
        local okRows, rows = pcall(DG.QuestRows, d)
        local n = 0
        local y = -26
        local QMARK_INK = {
            active = { 0.227, 0.165, 0 },
            ready = { 0.020, 0.180, 0.172 },
        }
        local QMARK_STATE = {
            active = { "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk", DG.Q_OV_ACT, L["已接取"] },
            ready = { "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkTurnIn", DG.Q_OV_READY, L["完成未上交"] },
        }
        if okRows and rows then
            for i = 1, #rows do
                local qid = type(rows[i]) == "table" and rows[i][1] or nil
                local st = qid and DG.QuestState(qid) or nil
                if (st == "active" or st == "ready") and n < M.MAX_QLIST then
                    n = n + 1
                    if frame.ensureQuestRows then frame.ensureQuestRows(n) end
                    local r = frame.questRows[n]
                    local nm = DG.QuestName(qid)
                    r.name:SetText(format(L["《%s》"], nm or tostring(qid)))
                    local mk = QMARK_STATE[st]
                    if mk then
                        r.ic:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
                        r.ic:SetVertexColor(_G.DF_NS.VisualComp.RGB(mk[2][1], mk[2][2], mk[2][3], 1))
                        r.icg:SetTexture(mk[1])
                        local ink = QMARK_INK[st]
                        r.icg:SetVertexColor(_G.DF_NS.VisualComp.RGB(ink[1], ink[2], ink[3], 1))
                        r.ic:Show()
                        r.icg:Show()
                        r.st:SetText(mk[3])
                        r.st:SetTextColor(_G.DF_NS.VisualComp.RGB(mk[2][1], mk[2][2], mk[2][3], 1))
                        r.st:Show()
                    end
                    local okOb, ob = pcall(DG.QuestObjectives, qid)
                    local obLines = {}
                    if okOb and type(ob) == "string" and ob ~= "" then
                        for ln in ob:gmatch("[^\r\n]+") do
                            obLines[#obLines + 1] = ln
                        end
                    end
                    if #obLines > 8 then
                        local tail = {}
                        for j = 9, #obLines do tail[#tail + 1] = obLines[j] end
                        obLines[8] = table.concat(tail, "\n")
                        for j = #obLines, 9, -1 do obLines[j] = nil end
                    end
                    r.__qid = qid
                    r.__row = rows[i]
                    local rowDone = st == "ready"
                    if r.nameSk then
                        if rowDone then
                            r.nameSk:SetWidth(math.min(r.name:GetStringWidth() or 1, r.name:GetWidth() or 999))
                            r.nameSk:Show()
                        else
                            r.nameSk:Hide()
                        end
                    end
                    if r.__card then PiecesSetShown(r.__card, nativeRow) end
                    if r.__cardBorder then PiecesSetShown(r.__cardBorder, nativeRow) end
                    local prevFS
                    local oh = 0
                    for j = 1, 8 do
                        local fs = r.objs[j]
                        local sk = r.objSk[j]
                        local ln = obLines[j]
                        if ln then
                            fs:SetText(ln:gsub("(%d+/%d+)", (_G.DF_NS.VisualComp.Code("ffffff") .. "%1|r")))
                            fs:ClearAllPoints()
                            if prevFS then
                                fs:SetPoint("TOPLEFT", prevFS, "BOTTOMLEFT", 0, -3)
                            else
                                fs:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -2)
                            end
                            fs:Show()
                            prevFS = fs
                            local cur, need = ln:match("(%d+)/(%d+)")
                            cur, need = tonumber(cur), tonumber(need)
                            if cur and need and need > 0 and cur >= need then
                                sk:ClearAllPoints()
                                sk:SetPoint("TOPLEFT", fs, "TOPLEFT", 0, -((fs:GetStringHeight() or 16) / 2))
                                sk:SetWidth(math.min(fs:GetStringWidth() or 1, fs:GetWidth() or 999))
                                sk:Show()
                            else
                                sk:Hide()
                            end
                            oh = oh + (fs:GetStringHeight() or 0) + ((j > 1) and 3 or 0)
                        else
                            fs:Hide()
                            sk:Hide()
                        end
                    end
                    local nw = r.st:IsShown() and ((r.st:GetStringWidth() or 0) + 16) or 0
                    r.name:SetWidth(frame.innerW - 58 - nw)
                    local nh = r.name:GetStringHeight() or 16
                    local h = math.max(36, 8 + nh + 2 + oh + 8)
                    r:ClearAllPoints()
                    r:SetPoint("TOPLEFT", frame.listChild, "TOPLEFT", 0, y)
                    r:SetHeight(h)
                    r:Show()
                    y = y - h - M.ROW_GAP
                end
            end
        end
        for i = n + 1, #frame.questRows do frame.questRows[i]:Hide() end
        frame.qNote:SetShown(n == 0)
        frame.listChild:SetHeight(math.max(30, -y + 8))
        local listSig = "q|" .. tostring(id) .. "|" .. tostring(n)
        if frame.__listSig ~= listSig then
            frame.__listSig = listSig
            frame.listScroll:SetVerticalScroll(0)
        end
        if frame.detBar then frame.detBar:Hide() end
        M.SyncScrollBar(frame.listScroll)
        return
    end

    if detailEn then
        local zh, items
        for i = 1, #(bosses or {}) do
            if bosses[i].en == detailEn then
                zh = bosses[i].zh
                items = bosses[i].items
                break
            end
        end
        if not zh then
            if mapFrame then mapFrame.__detailEn = nil else M.detailEn = nil end
        end
        if zh then
            frame.listScroll:Hide()
            frame.detScroll:Show()
            frame.detBack:Show()
            frame.detName:SetText(zh)
            frame.detName:ClearAllPoints()
            frame.detName:SetPoint("TOPLEFT", frame.detChild, "TOPLEFT", 0, -1)
            frame.detName:SetWidth(frame.innerW - 90)
            if frame == M.frame and ns.ForeverSkin then frame.detName:SetWordWrap(not not handbook) end

            local rowW = frame.detChildW or (frame.innerW - M.BLK_PAD * 2)
            local closed = M.CardClosed()

            for _i = 1, #(items or {}) do
                local iid = items[_i][1]
                local _, ok = DG.ItemName(iid)
                if not ok then DG.RequestItem(iid) end
            end

            local nLoot = 0
            for _i = 1, #(items or {}) do
                if nLoot >= M.MAX_LOOT then break end
                nLoot = nLoot + 1
            end

            local sk = M.SkillsFor(id, detailEn)
            local nSk = 0
            for _i = 1, #(sk or {}) do
                if nSk >= M.MAX_SKILL then break end
                nSk = nSk + 1
            end
            local srow = {}
            for i = 1, nSk do
                local r = frame.skillRows[i]
                local nm = sk[i][1] or ""
                local ds = sk[i][2] or ""
                local sid = sk[i][3]
                local sidN = (type(sid) == "number") and sid or nil
                local slug = (type(sid) == "string" and sid ~= "") and sid or sk[i][4]
                local fbIcon = (type(slug) == "string" and slug ~= "")
                    and ("Interface\\Icons\\" .. slug) or nil
                local cn, ic, cd = M.SpellRowFor(sidN, nm, ds ~= "" and ds or nil, fbIcon)
                if sidN and ((cn == nil or cn == "") or (cd == nil or cd == "")) then
                    local gsk = M.GuideSkills(id, detailEn)
                    local hit
                    for gi = 1, #(gsk or {}) do
                        if gsk[gi].id == sidN then hit = gsk[gi] break end
                    end
                    if not hit and sk[i][4] and sk[i][4] ~= "" then
                        for gi = 1, #(gsk or {}) do
                            if gsk[gi].name == sk[i][4] then hit = gsk[gi] break end
                        end
                    end
                    if hit then
                        if cn == nil or cn == "" then cn = hit.name end
                        if cd == nil or cd == "" then cd = hit.text end
                    end
                end
                if sidN and (cn == nil or cn == "") then cn = ns.TR("法术 #") .. sidN end
                r.__sid = sidN
                r.fs:SetText(cn or "")
                r.ds:SetText(cd or "")
                r.ds:SetShown(type(cd) == "string" and cd ~= "")
                local nh = r.fs:GetStringHeight()
                local dh = r.ds:GetStringHeight()
                local rh = math.max(M.CARD_ICON,
                    (type(nh) == "number" and nh or 18)
                    + ((type(cd) == "string" and cd ~= "")
                        and ((type(dh) == "number" and dh or 15) + 2) or 0))
                srow[i] = { ic = ic, h = rh }
            end

            local guide = M.GuideFor(id, detailEn)
            local hasGuide = (type(guide) == "string" and guide ~= "")
            local showGd = hasGuide or (nSk == 0)
            frame.detGd:SetText(hasGuide and guide or L["攻略待补充"])
            local gh = frame.detGd:GetStringHeight()
            local gdTextH = (type(gh) == "number") and gh or 18

            local ltContentH = (nLoot > 0) and (nLoot * M.CARD_H + (nLoot - 1) * M.ROW_GAP) or 18
            local skContentH = 0
            for i = 1, nSk do
                skContentH = skContentH + srow[i].h
                if i < nSk then skContentH = skContentH + M.ROW_GAP end
            end
            local ltH = closed.loot and M.BLK_MIN_H or (M.BLK_HDR + ltContentH + M.BLK_PAD)
            local skH = closed.skill and M.BLK_MIN_H or (M.BLK_HDR + skContentH + M.BLK_PAD)
            local gdH = closed.guide and M.BLK_MIN_H or (M.BLK_HDR + gdTextH + M.BLK_PAD)

            local y = handbook and -mapTitleHeight(frame,true) or -26
            local by
            local blkLoot = frame.blkLoot
            blkLoot:ClearAllPoints()
            blkLoot:SetPoint("TOPLEFT", frame.detChild, "TOPLEFT", 0, y)
            blkLoot:SetSize(frame.innerW, ltH)
            blkLoot:Show()
            LayoutCardHead(blkLoot, frame.detLtTtl, closed.loot)
            frame.detLtCnt:ClearAllPoints()
            frame.detLtCnt:SetPoint("TOPRIGHT", blkLoot, "TOPRIGHT", -M.BLK_PAD, -(M.BLK_TITLE_TOP + 1))
            frame.detLtCnt:SetText((L["%d 件"] or "%d 件"):format(#(items or {})))
            by = -M.BLK_HDR
            for i = 1, (closed.loot and 0 or nLoot) do
                layoutLootRow(frame.lootRows[i], items[i], by, rowW, handbook)
                by = by - (M.CARD_H + M.ROW_GAP)
            end
            for i = (closed.loot and 1 or nLoot + 1), M.MAX_LOOT do frame.lootRows[i]:Hide() end
            M.RetryLootNames(frame, items)
            frame.detLtNote:SetShown(nLoot == 0 and not closed.loot)
            frame.detLtNote:ClearAllPoints()
            frame.detLtNote:SetPoint("TOPLEFT", blkLoot, "TOPLEFT", M.BLK_PAD, by)
            y = y - ltH - M.BLK_GAP

            local blkSkill = frame.blkSkill
            if nSk > 0 then
                blkSkill:ClearAllPoints()
                blkSkill:SetPoint("TOPLEFT", frame.detChild, "TOPLEFT", 0, y)
                blkSkill:SetSize(frame.innerW, skH)
                blkSkill:Show()
                LayoutCardHead(blkSkill, frame.detSkTtl, closed.skill)
                by = -M.BLK_HDR
                for i = 1, (closed.skill and 0 or nSk) do
                    local r = frame.skillRows[i]
                    if srow[i].ic then
                        r.icon:SetTexture(srow[i].ic)
                        r.icon:Show()
                        if ns.hui and ns.hui.SetIconRing then ns.hui.SetIconRing(r.icon, nil) end
                    else
                        r.icon:Hide()
                        if ns.hui and ns.hui.SetIconRing then ns.hui.SetIconRing(r.icon, nil) end
                    end
                    r:ClearAllPoints()
                    r:SetPoint("TOPLEFT", blkSkill, "TOPLEFT", M.BLK_PAD + 6, by)
                    r:SetHeight(srow[i].h)
                    r:Show()
                    by = by - srow[i].h - M.ROW_GAP
                end
                y = y - skH - M.BLK_GAP
            else
                blkSkill:Hide()
            end
            for i = (closed.skill and 1 or nSk + 1), M.MAX_SKILL do
                frame.skillRows[i].__sid = nil
                frame.skillRows[i]:Hide()
            end

            local blkGuide = frame.blkGuide
            if showGd then
                blkGuide:ClearAllPoints()
                blkGuide:SetPoint("TOPLEFT", frame.detChild, "TOPLEFT", 0, y)
                blkGuide:SetSize(frame.innerW, gdH)
                blkGuide:Show()
                LayoutCardHead(blkGuide, frame.detGdTtl, closed.guide)
                if closed.guide then
                    frame.detGd:Hide()
                else
                    frame.detGd:ClearAllPoints()
                    frame.detGd:SetPoint("TOPLEFT", blkGuide, "TOPLEFT", M.BLK_PAD, -M.BLK_HDR)
                    frame.detGd:Show()
                end
                y = y - gdH - M.BLK_GAP
            else
                blkGuide:Hide()
                frame.detGd:Hide()
            end
            y = y + M.BLK_GAP

            frame.detChild:SetHeight(math.max(30, -y + 10))
            local detKey = tostring(id) .. "|" .. tostring(detailEn)
            if frame.__detKey ~= detKey then
                frame.__detKey = detKey
                frame.detScroll:SetVerticalScroll(0)
            end
            if frame.listBar then frame.listBar:Hide() end
            M.SyncScrollBar(frame.detScroll)
            return
        end
    end

    frame.detScroll:Hide()
    frame.listScroll:Show()
    if frame.qBack then frame.qBack:Hide() end
    if frame.qToggle then frame.qToggle:Show() end
    if frame.questRows then
        for i = 1, #frame.questRows do frame.questRows[i]:Hide() end
    end
    if frame.qNote then frame.qNote:Hide() end
    if M.hoverQuestId then M.QuestPinHint(nil, false) end
    frame.detName:SetText("")
    for i = 1, #frame.listRows do frame.listRows[i]:Hide() end
    frame.listHdr:SetText(L["首领"])
    if frame.ensureListRows then frame.ensureListRows(math.min(#(bosses or {}), M.MAX_LIST)) end
    local n = 0
    local y = -26
    for i = 1, #(bosses or {}) do
        if n >= M.MAX_LIST then break end
        n = n + 1
        local r = frame.listRows[n]
        r.__en = bosses[i].en
        local blv = bosses[i].lv
        if blv then
            if blv >= 999 then
                r.lv:SetText("??")
            else
                r.lv:SetText(tostring(blv))
            end
            r.lvBadge:Show()
        else
            r.lvBadge:Hide()
        end
        r.fs:SetText(bosses[i].zh or bosses[i].en)
        r.fs:ClearAllPoints()
        r.fs:SetPoint("LEFT", r.__av, "RIGHT", 6, 0)
        local npcId = M.SHOW_NPC_ID and bosses[i].npc
        if npcId and npcId ~= "" then
            r.npc:SetText("#" .. npcId)
            r.npc:ClearAllPoints()
            r.npc:SetPoint("LEFT", r.fs, "LEFT", (r.fs:GetStringWidth() or 0) + 6, 0)
            r.npc:Show()
        else
            r.npc:SetText("")
            r.npc:Hide()
        end
        if r.rare then
            if bosses[i].rare then
                local cw = r.rare:GetWidth() or 0
                r.fs:SetPoint("RIGHT", r, "RIGHT", -12 - cw, 0)
                r.rare:Show()
            else
                r.fs:SetPoint("RIGHT", r, "RIGHT", -6, 0)
                r.rare:Hide()
            end
        else
            r.fs:SetPoint("RIGHT", r, "RIGHT", -6, 0)
        end
        if handbook then layoutMapBoss(r,true) end
        local cr, cg, cb = M.BossColor(id, bosses[i].en)
        bpPaint(r.__av, bpDisp(id, bosses[i].en), cr, cg, cb, 32)
        bpDead(r.__av, bossKilled(id, bosses[i].en), 32)
        if r.__handbookRow then r.__bossColor = { cr, cg, cb } end
        if r.__handbookRow and handbook then
            if r.__card then PiecesSetShown(r.__card, false) end
            PiecesSetShown(r.__hl, false)
            StyleMapBossRow(r, true, false)
        else
            if r.__card then PiecesSetShown(r.__card, nativeRow) end
            if nativeRow then
                for _, t in ipairs(r.__borderPieces or {}) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.42, 0.32, 0.20)) end
            else
                for _, t in ipairs(r.__borderPieces or {}) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb)) end
            end
            PiecesSetShown(r.__hl, false)
            if r.__handbookRow then StyleMapBossRow(r, false, false) end
        end
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", frame.listChild, "TOPLEFT", 0, y)
        r:Show()
        y = y - (M.LIST_H + M.LIST_GAP)
    end
    for i = n + 1, #frame.listRows do frame.listRows[i]:Hide() end
    local det = M.DetailOf(id)
    frame.listNote:SetShown(n == 0 and not (det and det.noList))
    frame.listChild:SetHeight(math.max(30, -y + 8))
    local listSig = tostring(id) .. "|" .. tostring(n) .. "|" .. tostring(M.curLayer or 1)
    if frame.__listSig ~= listSig then
        frame.__listSig = listSig
        frame.listScroll:SetVerticalScroll(0)
    end
    if frame.detBar then frame.detBar:Hide() end
    M.SyncScrollBar(frame.listScroll)
end

function M.BossLayer(id, en)
    local pts = M.PosFor(id, en)
    if not pts then return nil end
    local cur = M.curLayer
    local first
    for i = 1, #pts do
        local idx = M.LayerOf(id, pts[i][3] or 1)
        if idx then
            if cur and idx == cur then return idx end
            first = first or idx
        end
    end
    return first
end

function M.Select(en, host)
    local mapWin = host and host.__mapWin and ns.MapWindowModule or nil
    if not mapWin then
        local sh = M.SideHost
        if sh and sh.__mapWin and sh.IsShown and sh:IsShown() then
            mapWin = ns.MapWindowModule
            host = sh
        end
    end
    local id = mapWin and mapWin.curId or M.curId
    if not (id and en) then return end
    local bosses = M.BossesFor(id)
    local hit = false
    for i = 1, #(bosses or {}) do
        if bosses[i].en == en then hit = true break end
    end
    if not hit then return end
    local cur = mapWin and host.__detailEn or M.detailEn
    if cur == en then en = nil end
    if mapWin then
        host.__detailEn = en
        M.detailEn = en
        if en then
            host.sideQuests = nil
            local idx = M.BossLayer(id, en)
            if idx then mapWin.curLayer = idx end
        end
        mapWin.Sync()
        return
    end
    M.detailEn = en
    if en then
        if M.frame then M.frame.sideQuests = nil end
        local idx = M.BossLayer(id, en)
        if idx then
            if idx ~= M.curLayer then
                if M.frame and M.frame:IsShown() then
                    M.SetLayer(idx)
                else
                    M.curLayer = idx
                end
            end
        end
    end
    M.SyncPins()
    M.SyncSide()
end

function M.ShowList(host)
    M.detailEn = nil
    if host and host.__mapWin then
        host.__detailEn = nil
        host.__detKey = nil
        local MWm = ns.MapWindowModule
        if MWm and MWm.Sync then MWm.Sync() end
        return
    end
    if M.frame then M.frame.__detKey = nil end
    if M.SideHost then M.SideHost.__detKey = nil end
    M.SyncPins()
    M.SyncSide()
end

local LOOT_RETRY_AT = { 0.4, 1.0, 2.0, 3.5, 6.0, 9.0, 13.0 }

function M.RetryLootNames(frame, items)
    if not frame then return end
    local ids = {}
    for i = 1, #(items or {}) do
        local iid = items[i] and items[i][1]
        if iid then ids[#ids + 1] = iid end
    end
    if #ids == 0 then return end
    local key = tostring(#ids) .. ":" .. tostring(ids[1]) .. ":" .. tostring(ids[#ids])
    if frame.__lootRetryKey == key and frame.__lootRetryPending then return end
    frame.__lootRetryKey = key
    if frame.__lootRetryPending then return end
    local myBoss = (function()
        local _, _, den = SideCtx(frame)
        return den
    end)()
    local function missingAny()
        for i = 1, #ids do
            if not DG.ItemCached(ids[i]) then return true end
        end
        return false
    end
    if not missingAny() then return end
    if type(C_Timer) ~= "table" or type(C_Timer.After) ~= "function" then
        for i = 1, #ids do DG.RequestItem(ids[i]) end
        return
    end
    frame.__lootRetryPending = true
    local step = 1
    local prevMissing = nil
    local function countMissing()
        local m = 0
        for i = 1, #ids do
            if not DG.ItemCached(ids[i]) then m = m + 1 end
        end
        return m
    end
    prevMissing = countMissing()
    local function tick()
        if not (frame and frame.IsShown and frame:IsShown()) then
            frame.__lootRetryPending = nil
            return
        end
        if M.SideHost ~= frame then
            frame.__lootRetryPending = nil
            return
        end
        local _, _, den = SideCtx(frame)
        if den ~= myBoss then
            frame.__lootRetryPending = nil
            return
        end
        local stillMissing = false
        for i = 1, #ids do
            if not DG.ItemCached(ids[i]) then
                stillMissing = true
                DG.RequestItem(ids[i])
            end
        end
        local nowMissing = countMissing()
        local progressed = prevMissing ~= nil and nowMissing < prevMissing
        prevMissing = nowMissing
        if nowMissing <= 0 then
            frame.__lootRetryPending = nil
            if progressed and M.SideHost == frame and frame.IsShown and frame:IsShown() then
                M.SyncSide()
            end
            return
        end
        if progressed and M.SideHost == frame and frame.IsShown and frame:IsShown() then
            M.SyncSide()
        end
        step = step + 1
        if step > #LOOT_RETRY_AT then
            frame.__lootRetryPending = nil
            return
        end
        C_Timer.After(LOOT_RETRY_AT[step], tick)
    end
    C_Timer.After(LOOT_RETRY_AT[1], tick)
end

function M.OnItemData(itemID)
    local MWv = ns.MapWindowModule and ns.MapWindowModule.View
    local view = MWv and MWv()
    local frame = (M.SideHost and M.SideHost:IsShown() and M.SideHost) or (view and view:IsShown() and view) or M.frame
    if not (frame and frame:IsShown() and frame.__listReady and frame.__blocksReady and frame.__rowsReady) then return end
    local id, _, detailEn = SideCtx(frame)
    if not (detailEn and id) then return end
    if type(itemID) ~= "number" then return end
    local bosses = M.BossesFor(id)
    local hit
    for i = 1, #(bosses or {}) do
        if bosses[i].en == detailEn then
            local its = bosses[i].items
            for k = 1, #(its or {}) do
                if its[k][1] == itemID then hit = true break end
            end
            break
        end
    end
    if not hit then return end
    if M.__oidT then return end
    if type(C_Timer) ~= "table" or type(C_Timer.After) ~= "function" then
        M.SyncSide()
        return
    end
    M.__oidT = C_Timer.After(0.25, function()
        M.__oidT = nil
        if M.frame and M.frame:IsShown() and select(3, SideCtx(M.frame)) then M.SyncSide() end
    end)
end

function M.PaintArea(id, fn, cw, ch)
    local frame = M.frame
    local host = frame and frame.canvas
    if not (host and ns.AreaDraw) then return end
    local items = fn and ns.AreaVec and ns.AreaVec.dun and ns.AreaVec.dun[id] and ns.AreaVec.dun[id][fn]
    if items then
        ns.AreaDraw.Paint(host, cw, ch, items, 1, 1, 1, { base = 3 })
    else
        ns.AreaDraw.Clear(host)
    end
end

function M.Paint(d)
    local frame = M.frame
    if not frame then return end
    if M.mapSuppress then
        frame:Show()
        M.curD = d
        local sid = d and d.id
        if M.curId ~= sid then
            M.curId, M.curLayer, M.detailEn = sid, M.EntryLayer(sid) or 1, nil
            M.ResetSideAfterSwitch(frame, sid, nil)
        end
        if frame.listScroll then frame.listScroll:Show() end
        if frame.side then frame.side:Show() end
        if M.EnsureSideReady then M.EnsureSideReady(frame) end
        M.SyncPins()
        M.SyncSide(frame, true)
        return
    end
    frame:Show()
    M.curD = d
    local id = d and d.id
    local layers = M.LayersFor(id)
    local leftW, cw, ch, cx, cy = M.Box()

    if M.curId ~= id then
        M.curId, M.curLayer, M.detailEn = id, M.EntryLayer(id) or 1, nil
        ZM.Reset()
        M.ResetSideAfterSwitch(frame, id, nil)
    end

    frame.baseW, frame.baseH = cw, ch
    local zw, zh = cw * ZM.k, ch * ZM.k
    frame.pinW, frame.pinH = zw, zh
    if ns.MapPlayer then ns.MapPlayer.Set(frame, M.curId, M.CurFloorNum and M.CurFloorNum() or nil) end
    local lx, ly = ZM.Limits(cw, ch)
    ZM.ClampTo(lx, ly)

    frame.clip:ClearAllPoints()
    frame.clip:SetPoint("TOPLEFT", frame, "TOPLEFT", cx, -cy)
    frame.clip:SetSize(cw, ch)
    frame.canvas:ClearAllPoints()
    frame.canvas:SetPoint("CENTER", frame.clip, "CENTER", ZM.x, ZM.y)
    frame.canvas:SetSize(zw, zh)
    frame.pins:ClearAllPoints()
    frame.pins:SetPoint("TOPLEFT", frame.canvas, "TOPLEFT", 0, 0)
    frame.pins:SetSize(zw, zh)
    frame.route:ClearAllPoints()
    frame.route:SetPoint("TOPLEFT", frame.canvas, "TOPLEFT", 0, 0)
    frame.route:SetSize(zw, zh)
    frame.bar:ClearAllPoints()
    frame.bar:SetPoint("RIGHT", frame.hdrCard, "RIGHT", -M.SIDE_PAD, 0)
    frame.bossPinBtn:ClearAllPoints()
    frame.bossPinBtn:SetPoint("LEFT", frame.hdrCard, "LEFT", M.SIDE_PAD, 0)
    frame.routePinBtn:ClearAllPoints()
    frame.routePinBtn:SetPoint("LEFT", frame.bossPinBtn, "RIGHT", M.PIN_BTN_GAP, 0)

    if not layers then
        M.curLayer = nil
        for n = 1, M.N do frame.tiles[n]:Hide() end
        local cpath, cv1 = M.CustomFor(id)
        if cpath then
            frame.canvas:Show()
            frame.customTex:SetTexture(cpath)
            frame.customTex:SetTexCoord(0, 1, 0, cv1)
            frame.customTex:ClearAllPoints()
            frame.customTex:SetPoint("TOPLEFT", frame.canvas, "TOPLEFT", 0, 0)
            frame.customTex:SetSize(zw, zh)
            frame.customTex:Show()
            frame.empty:Hide()
        else
            frame.canvas:Hide()
            frame.customTex:Hide()
            frame.empty:Show()
        end
        frame.pins:Hide()
        M.PaintArea(id, M.FloorNumAt(id, 1), zw, zh)
        if cpath then
            M.SyncRoute(id, M.FloorNumAt(id, 1), zw, zh)
        else
            frame.route:Hide()
        end
        M.SyncBar(nil, nil)
        M.SyncPins()
        M.SyncSide()
        return
    end
    frame.empty:Hide()
    frame.customTex:Hide()

    local idx = M.curLayer or 1
    if idx < 1 or idx > #layers then idx = 1 end
    M.curLayer = idx

    frame.canvas:Show()
    local lay = M.Layout(zw, zh)
    local path = M.PathAt(id, idx)
    local fixRow = id and TILE_FIX[id]
    local fixTile = fixRow and fixRow[M.ArtIdx(id, idx)]
    local cpath, cv1 = M.CustomFloorFor(id, idx)
    for n = 1, M.N do frame.tiles[n]:Hide() end
    if cpath then
        frame.customTex:SetTexture(cpath)
        frame.customTex:SetTexCoord(0, 1, 0, cv1)
        frame.customTex:ClearAllPoints()
        frame.customTex:SetPoint("TOPLEFT", frame.canvas, "TOPLEFT", 0, 0)
        frame.customTex:SetSize(zw, zh)
        frame.customTex:Show()
    else
        for _, p in ipairs(lay) do
            local t = frame.tiles[p.n]
            M.SetTile(t, id, idx, path, p.n, fixTile and fixTile[p.n])
            t:SetTexCoord(p.u0, p.u1, p.v0, p.v1)
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", frame.canvas, "TOPLEFT", p.x, -p.y)
            t:SetSize(p.w, p.h)
            t:Show()
        end
    end
    M.PaintArea(id, M.FloorNumAt(id, idx), zw, zh)
    M.SyncRoute(id, M.FloorNumAt(id, idx), zw, zh)
    M.SyncPins()
    M.SyncBar(layers, idx)
    M.SyncSide()
end

local wpins, wpinPool = {}, {}
local wpStaticRows
local wpCanvasScale
local wpScaleWatch

local function wpScaleOf()
    local wmf = WorldMapFrame
    local sc = wmf and wmf.ScrollContainer
    if sc and sc.Child then
        local ok, s = pcall(sc.Child.GetScale, sc.Child)
        if ok and type(s) == "number" and s > 0 then return s end
    end
    if sc and sc.GetCanvasScale then
        local ok, v = pcall(sc.GetCanvasScale, sc)
        if ok and type(v) == "number" and v > 0 then return v end
    end
    return 1
end

local function wpScaleChanged(a, b)
    if a == nil or b == nil then return true end
    local d = (a > b) and (a - b) or (b - a)
    return d > b * 0.02
end

local function wpResize(s)
    if not s or s <= 0 then return end
    local ps = 1 / s
    for i = 1, #wpins do
        local p = wpins[i]
        if p:IsShown() and p.normalizedX then
            local cv = p:GetParent()
            local okW, cw, chh = pcall(cv.GetSize, cv)
            if okW and cw and cw > 0 and chh and chh > 0 and math.abs((p:GetScale() or 0) - ps) > 0.0005 then
                p:SetScale(ps)
                p:ClearAllPoints()
                p:SetPoint("CENTER", cv, "TOPLEFT", (cw * p.normalizedX) / ps, -(chh * p.normalizedY) / ps)
            end
        end
    end
end

local function wpScaleWatchTick()
    local wmf = WorldMapFrame
    if not (wmf and wmf.IsShown and wmf:IsShown()) then return end
    local s = wpScaleOf()
    if #wpins > 0 and wpScaleChanged(s, wpCanvasScale) then
        wpCanvasScale = s
        wpResize(s)
    else
        wpCanvasScale = s
    end
end

local function wpScaleWatchOn()
    if not WorldMapFrame then return end
    if not wpScaleWatch then
        wpScaleWatch = CreateFrame("Frame", nil, WorldMapFrame)
        wpScaleWatch:SetScript("OnUpdate", wpScaleWatchTick)
    end
    wpScaleWatch:Show()
end

local function wpRelease()
    for i = #wpins, 1, -1 do
        local p = wpins[i]
        p:Hide()
        p:ClearAllPoints()
        wpins[i] = nil
        wpinPool[#wpinPool + 1] = p
    end
end

local function wpAlive(mapID)
    if not mapID then return false end
    if not (C_Map and C_Map.GetMapInfo) then return true end
    local ok, mi = pcall(C_Map.GetMapInfo, mapID)
    return ok and mi ~= nil
end

local function wpTopParent(mapID)
    local guard = 0
    while mapID and guard < 8 do
        guard = guard + 1
        if not (C_Map and C_Map.GetMapInfo) then return mapID end
        local ok, info = pcall(C_Map.GetMapInfo, mapID)
        if not ok or not info or not info.parentMapID or info.parentMapID <= 0 then
            return mapID
        end
        mapID = info.parentMapID
    end
    return mapID
end

local function wpProject(uiMap, x, y, disp)
    if not uiMap or not disp then return nil end
    if uiMap == disp then return x, y end
    if wpTopParent(uiMap) ~= wpTopParent(disp) then return nil end
    if not (C_Map and C_Map.GetMapRectOnMap) then return nil end
    local ok, left, right, top, bottom = pcall(C_Map.GetMapRectOnMap, uiMap, disp)
    if not ok or not left or right == left then return nil end
    return left + x * (right - left), top + y * (bottom - top)
end

local function wpStatic()
    if wpStaticRows then return wpStaticRows end
    local rows, qnpc, qdk = {}, {}, {}
    if type(ns.DungeonQuests) == "table" then
        for dk, arr in pairs(ns.DungeonQuests) do
            if type(arr) == "table" then
                for i = 1, #arr do
                    local q = arr[i]
                    if type(q) == "table" and q[1] then
                        qnpc[q[1]] = q[16]
                        qdk[q[1]] = dk
                        rows[#rows + 1] = q
                    end
                end
            end
        end
    end
    wpStaticRows = { rows = rows, qnpc = qnpc, qdk = qdk }
    return wpStaticRows
end

local wpDnCache
local function wpDName(dk)
    if not dk then return nil end
    if wpDnCache == nil then
        wpDnCache = {}
        local list = ns.DungeonData and ns.DungeonData.dungeons
        if type(list) == "table" then
            for _, d in ipairs(list) do
                if type(d) == "table" and d.id then wpDnCache[d.id] = d.name end
            end
        end
    end
    return wpDnCache[dk]
end

local function wpPinAcquire(canvas)
    local p = wpinPool[#wpinPool]
    if p then wpinPool[#wpinPool] = nil else
        p = CreateFrame("Button", nil, canvas)
        p:SetSize(16, 16)
        p:EnableMouse(true)
        p:RegisterForClicks("LeftButtonUp")
        p.dot = p:CreateTexture(nil, "OVERLAY")
        p.dot:SetAllPoints()
        p.rim = p:CreateTexture(nil, "OVERLAY", nil, 1)
        p.rim:SetAllPoints()
        p.sym = p:CreateTexture(nil, "OVERLAY", nil, 2)
        p.sym:SetAllPoints()
        p:SetScript("OnEnter", function(self)
            if not GameTooltip or type(self.__qs) ~= "table" then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            local st = wpStatic()
            for i = 1, #self.__qs do
                local it = self.__qs[i]
                local nm, nmOk
                if DG.QuestName then nm, nmOk = DG.QuestName(it.qid) end
                if not nmOk then DG.RequestQuest(it.qid) end
                nm = nm or tostring(it.qid)
                local tag, sub
                if it.lvLow then
                    tag = (_G.DF_NS.VisualComp.Code("c8c8c8") .. "[") .. L["未解锁"] .. "]|r"
                    sub = format(L["等级未达到：需要角色等级 %d"], it.needLv)
                elseif it.blocked then
                    tag = (_G.DF_NS.VisualComp.Code("c8c8c8") .. "[") .. L["未解锁"] .. "]|r"
                    DG.RequestQuest(it.pre)
                    sub = format(L["需先完成：%s"], tostring(DG.QuestName and DG.QuestName(it.pre) or it.pre))
                elseif it.blocking then
                    tag = it.opt and ((_G.DF_NS.VisualComp.Code("7fd287") .. "[") .. L["可选"] .. "]|r") or ((_G.DF_NS.VisualComp.Code("8ca6ff") .. "[") .. L["前置"] .. "]|r")
                    DG.RequestQuest(it.blocking)
                    sub = format(L["完成后解锁：%s"], tostring(DG.QuestName and DG.QuestName(it.blocking) or it.blocking))
                else
                    tag = (_G.DF_NS.VisualComp.Code("ffd100") .. "[") .. L["可接"] .. "]|r"
                end
                _G.DF_NS.VisualComp.AddLine(GameTooltip, tag .. " " .. nm, 0.94, 0.94, 0.94, true)
                if sub then
                    _G.DF_NS.VisualComp.AddLine(GameTooltip, sub, 0.91, 0.71, 0.35, true)
                end
                local dn = wpDName(st.qdk[it.qid])
                if dn then
                    _G.DF_NS.VisualComp.AddLine(GameTooltip, dn .. " " .. L["副本任务"], 0.66, 0.66, 0.66, true)
                end
            end
            _G.DF_NS.VisualComp.AddLine(GameTooltip, (L["点击进入[无限副本手册]任务详情"] or ""):gsub("%[(.-)%]", (_G.DF_NS.VisualComp.Code("ffd100") .. "[%1]|r")), 0.62, 0.62, 0.62, true)
            GameTooltip:Show()
        end)
        p:SetScript("OnLeave", function()
            if GameTooltip then GameTooltip:Hide() end
        end)
        p:SetScript("OnClick", function(self)
            local qs = self.__qs
            if type(qs) ~= "table" or #qs == 0 then return end
            local qid
            for i = 1, #qs do
                local it = qs[i]
                if not it.blocked and not it.blocking and not it.lvLow then qid = it.qid break end
            end
            qid = qid or qs[1].qid
            local dk = wpStatic().qdk[qid]
            if not dk then
                for i = 1, #qs do
                    local it = qs[i]
                    if it.blocking then
                        local dk2 = wpStatic().qdk[it.blocking]
                        if dk2 then
                            qid, dk = it.blocking, dk2
                            break
                        end
                    end
                end
            end
            if not dk then return end
            if ns.ShowDungeonDetail then ns.ShowDungeonDetail(dk) end
            if U.SetDungeonTab then U:SetDungeonTab("quest") end
            if U.SelectDungeonQuest then U:SelectDungeonQuest(qid) end
            M.QuestScrollTo(qid)
            ns.PlaySound(1)
        end)
    end
    p:SetParent(canvas)
    p.dot:SetDesaturated(false)
    p.dot:SetAlpha(1)
    return p
end

local WP_DEF = { size = 18, world = false, layer = "above", scope = { lv = true, reco = true, enter = true, all = false, grey = true, take = true } }
local WP_LAYER_BELOW = 2019

local function wpCfg()
    local db = ns.DB and ns.DB()
    if not db then return WP_DEF end
    db.dungeon = db.dungeon or {}
    local c = db.dungeon.mapQuestPinsCfg
    if type(c) ~= "table" then
        c = {}
        db.dungeon.mapQuestPinsCfg = c
    end
    if c.sizeVer ~= 2 then
        c.sizeVer = 2
        c.size = WP_DEF.size
    end
    if c.size == nil then c.size = WP_DEF.size end
    if c.world == nil then c.world = WP_DEF.world end
    if c.layerVer ~= 2 then
        c.layerVer = 2
        c.layer = "above"
    end
    if c.layer ~= "above" and c.layer ~= "below" then c.layer = WP_DEF.layer end
    if type(c.scope) ~= "table" then c.scope = {} end
    for k, v in pairs(WP_DEF.scope) do
        if c.scope[k] == nil then c.scope[k] = v end
    end
    return c
end

function M.PinsLayer()
    return wpCfg().layer
end

function M.SetPinsLayer(v)
    local c = wpCfg()
    c.layer = (v == "below") and "below" or "above"
    c.layerVer = 2
    if M.SyncWorldQuestPins then pcall(M.SyncWorldQuestPins) end
    if ns.MapWorldModule and ns.MapWorldModule.RefreshPins then pcall(ns.MapWorldModule.RefreshPins) end
    if ns.ExploreMapRefresh then pcall(ns.ExploreMapRefresh) end
    if ns.SyncQuestPinIcon then pcall(ns.SyncQuestPinIcon) end
    return c.layer
end

function M.TogglePinsLayer()
    return M.SetPinsLayer(M.PinsLayer() == "above" and "below" or "above")
end

function ns.MapPinLevel(natural)
    if type(natural) ~= "number" then return natural end
    if M.PinsLayer() ~= "above" and natural > WP_LAYER_BELOW then
        return WP_LAYER_BELOW
    end
    return natural
end

local wpDlvCache
local function wpDlv()
    if wpDlvCache then return wpDlvCache end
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
    wpDlvCache = m
    return m
end

local deferWpPinRegen
local wpScheduleWorldPins
do
    local regenFrame
    local pinDefer = false
    local schedPending = false
    local function flushWpRegen(self)
        self:UnregisterEvent("PLAYER_REGEN_ENABLED")
        if not pinDefer then return end
        pinDefer = false
        M.SyncWorldQuestPins()
    end
    deferWpPinRegen = function()
        pinDefer = true
        if not regenFrame then
            regenFrame = CreateFrame("Frame")
            regenFrame:SetScript("OnEvent", flushWpRegen)
        end
        regenFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    end
    wpScheduleWorldPins = function()
        if schedPending then return end
        schedPending = true
        local function run()
            schedPending = false
            M.SyncWorldQuestPins()
        end
        if C_Timer and C_Timer.After then C_Timer.After(0, run) else run() end
    end
end

function M.SyncWorldQuestPins()
    if type(InCombatLockdown) == "function" and InCombatLockdown() then
        deferWpPinRegen()
        return
    end
    if not (WorldMapFrame and WorldMapFrame.IsShown and WorldMapFrame:IsShown()
            and WorldMapFrame.GetMapID) then return end
    if not M.QuestPinsOn() or M.PinsHidden() then
        wpRelease()
        return
    end
    if not (DG.QuestState and type(ns.NPCLoc) == "table") then return end
    local okID, disp = pcall(WorldMapFrame.GetMapID, WorldMapFrame)
    if not okID or not disp or not wpAlive(disp) then return end
    local okC, canvas = pcall(WorldMapFrame.GetCanvas, WorldMapFrame)
    if not okC or not canvas then return end
    if canvas.GetWidth and (canvas:GetWidth() or 0) <= 1 then return end
    wpRelease()
    local okW, w = pcall(canvas.GetWidth, canvas)
    local okH, h = pcall(canvas.GetHeight, canvas)
    w = (okW and type(w) == "number" and w > 0 and w) or 700
    h = (okH and type(h) == "number" and h > 0 and h) or 500
    local scale = wpScaleOf()
    wpCanvasScale = scale
    if scale < 0.4 then
        wpScaleWatchOn()
        if C_Timer and C_Timer.After then
            C_Timer.After(0.15, function()
                if WorldMapFrame and WorldMapFrame:IsShown() then M.SyncWorldQuestPins() end
            end)
        end
        return
    end
    wpScaleWatchOn()
    local size = wpCfg().size or WP_DEF.size
    local base
    if WorldMapFrame.GetPinFrameLevelsManager then
        local okL, mgr = pcall(WorldMapFrame.GetPinFrameLevelsManager, WorldMapFrame)
        if okL and mgr and mgr.GetValidFrameLevel then
            local names = { "PIN_FRAME_LEVEL_MAP_ICON", "PIN_FRAME_LEVEL_DUNGEON_ENTRANCE",
                "PIN_FRAME_LEVEL_QUEST", "PIN_FRAME_LEVEL_AREA_POI", "PIN_FRAME_LEVEL_VIGNETTE" }
            for i = 1, #names do
                local ok2, cand = pcall(mgr.GetValidFrameLevel, mgr, names[i])
                if ok2 and type(cand) == "number" and (base == nil or cand > base) then base = cand end
            end
        end
    end
    local lvl
    if base and base > 0 then
        lvl = base + 1
        if wpCfg().layer ~= "above" then
            lvl = math.min(WP_LAYER_BELOW, lvl)
        end
    end
    local data = wpStatic()
    local cfg = wpCfg()
    local sc2 = cfg.scope
    local takeOnly = sc2.take ~= false
    local lv = (UnitLevel and UnitLevel("player")) or 0
    local side = DG.PlayerSide and DG.PlayerSide() or nil
    local nOn = (sc2.lv and 1 or 0) + (sc2.reco and 1 or 0) + (sc2.enter and 1 or 0)
    local useAll = sc2.all == true
    local useGrey = sc2.grey == true
    local useLv, useReco, useEnter
    if useAll then
        useLv, useReco, useEnter = false, false, false
    elseif nOn == 0 then
        useLv, useReco, useEnter = false, true, false
    else
        useLv, useReco, useEnter = sc2.lv == true, sc2.reco == true, sc2.enter == true
    end
    local dlv = wpDlv()
    local pcn, ptok
    if UnitClass then pcn, ptok = UnitClass("player") end
    local function wpClassOK(raw)
        if not raw or raw == "" then return true end
        if not pcn then return true end
        local list = DG.QClassList and DG.QClassList(raw)
        if not list then
            if pcn == raw then return true end
            local t = DG.QCLASS_TOKEN and DG.QCLASS_TOKEN[raw]
            return (t and ptok and t == ptok) and true or false
        end
        for i = 1, #list do
            local s = list[i]
            if s == pcn then return true end
            local t = DG.QCLASS_TOKEN and DG.QCLASS_TOKEN[s]
            if t and ptok and t == ptok then return true end
        end
        return false
    end
    local function wpGrey(qlv)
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
            g = lv - 5 - floor(lv / 10)
        elseif lv <= 59 then
            g = lv - 8 - floor((lv - 40) / 5)
        else
            g = lv - 12
        end
        return qlv <= g
    end
    local function qHit(q)
        if DG.QuestRepeat and DG.QuestRepeat(q[1]) then return false end
        if takeOnly and DG.QuestTakeable and not DG.QuestTakeable(q[1]) then return false end
        if side and q[2] and q[2] ~= side then return false end
        if not wpClassOK(q[15]) then return false end
        if DG.QuestRaceOK and not DG.QuestRaceOK(q[1]) then return false end
        local r = data.qdk[q[1]] and dlv[data.qdk[q[1]]]
        local qlv = q[3]
        if qlv == nil and r then qlv = r[1] end
        if useGrey then
            local gt
            if type(q[13]) == "table" then
                for _, d in ipairs(q[13]) do
                    if d[2] == 5 and type(d[1]) == "number" then gt = d[1] break end
                end
            end
            if gt then
                if lv >= gt then return false end
            else
                local glv = DG.QuestLevel and DG.QuestLevel(q[1]) or nil
                if glv == nil then glv = q[4] end
                if glv == nil then glv = qlv end
                if glv and wpGrey(glv) then return false end
            end
        end
        if useAll then return true, q[3] end
        if useLv then
            if qlv ~= nil and qlv <= lv then return true, q[3] end
        end
        if useReco and r and lv >= r[1] and lv <= r[2] then return true, q[3] end
        if useEnter and r and lv >= r[1] then return true, q[3] end
        return false
    end
    local function segOk(seg)
        if (DG.QuestState and DG.QuestState(seg)) ~= "todo" then return false end
        if takeOnly and DG.QuestTakeable and not DG.QuestTakeable(seg) then return false end
        local sq = DG.QuestRowByID and DG.QuestRowByID(seg)
        local qlv
        if sq then
            if side and sq[2] and sq[2] ~= side then return false end
            if not wpClassOK(sq[15]) then return false end
            if DG.QuestRaceOK and not DG.QuestRaceOK(seg) then return false end
            local sp = sq[9]
            if type(sp) == "table" then
                for _, ps in ipairs(sp) do
                    if type(ps) == "number" and (DG.QuestState and DG.QuestState(ps)) ~= "done" then
                        return false
                    end
                end
            end
            qlv = sq[3]
        else
            local ex = ns.DungeonQuestPreExtra and ns.DungeonQuestPreExtra[seg]
            if ex then
                if ex.lv then qlv = ex.lv end
                for i = 1, #ex do
                    local ps = ex[i]
                    if type(ps) == "number" and (DG.QuestState and DG.QuestState(ps)) ~= "done" then
                        return false
                    end
                end
            end
        end
        if qlv == nil then
            local rr = data.qdk[seg] and dlv[data.qdk[seg]]
            if rr then qlv = rr[1] end
        end
        if qlv and lv < qlv then return false end
        return true
    end
    local lockedPre, preBlock = {}, {}
    for i = 1, #data.rows do
        local q = data.rows[i]
        if qHit(q) and DG.QuestState(q[1]) == "todo" then
            local pre = q[9]
            if type(pre) == "table" then
                for _, seg in ipairs(pre) do
                    if DG.QuestState(seg) ~= "done" and not DG.IsOptPre(q[1], seg) then
                        lockedPre[q[1]] = seg
                        preBlock[seg] = q[1]
                        break
                    end
                end
            end
        end
    end
    local byNpc = {}
    for i = 1, #data.rows do
        local q = data.rows[i]
        local hit, needLv = qHit(q)
        if hit and DG.QuestState(q[1]) == "todo" and q[16] then
            local loc = ns.NPCLoc[q[16]]
            if type(loc) == "table" and loc[1] then
                local e = byNpc[q[16]]
                if not e then
                    e = { nid = q[16], loc = loc, qs = {} }
                    byNpc[q[16]] = e
                end
                e.qs[#e.qs + 1] = {
                    qid = q[1],
                    blocked = lockedPre[q[1]],
                    pre = lockedPre[q[1]],
                    blocking = preBlock[q[1]],
                    needLv = needLv,
                    lvLow = (needLv and lv < needLv) or nil,
                }
            end
        end
    end
    for qid, seg in pairs(lockedPre) do
        if segOk(seg) then
            local nid = data.qnpc[seg] or (ns.QuestPreNpcID and ns.QuestPreNpcID[seg])
            local loc = nid and ns.NPCLoc[nid]
            if type(loc) == "table" and loc[1] then
            local e = byNpc[nid]
            if not e then
                e = { nid = nid, loc = loc, qs = {} }
                byNpc[nid] = e
            end
            local seen
            for k = 1, #e.qs do
                if e.qs[k].qid == seg then seen = true break end
            end
            if not seen then
                local srow = DG.QuestRowByID and DG.QuestRowByID(seg)
                local nlv = (type(srow) == "table") and srow[3] or nil
                e.qs[#e.qs + 1] = {
                    qid = seg,
                    blocking = qid,
                    opt = DG.IsOptPre(qid, seg) or nil,
                    needLv = nlv,
                    lvLow = (nlv and lv < nlv) or nil,
                }
            end
            end
        end
    end
    for _, e in pairs(byNpc) do
        local x, y
        if cfg.world == true or e.loc[1] == disp then
            x, y = wpProject(e.loc[1], (e.loc[2] or 0) / 100, (e.loc[3] or 0) / 100, disp)
        end
        if x then
            local hasReady, hasLocked = false, false
            for qi = 1, #e.qs do
                local it = e.qs[qi]
                if it.lvLow or it.blocked then hasLocked = true
                elseif not it.blocking then hasReady = true end
            end
            local p = wpPinAcquire(canvas)
            p.__qs = e.qs
            p.__zone = e.loc[4]
            local key = hasReady and "avail" or (hasLocked and "locked" or "pre")
            M.PaintQuestPin(p, key, 1, "world")
            p.normalizedX, p.normalizedY = x, y
            p.startScale, p.endScale = 1, 1
            p:SetSize(size, size)
            p:SetScale(1 / scale)
            p:ClearAllPoints()
            p:SetPoint("CENTER", canvas, "TOPLEFT", (w * x) / (1 / scale), -(h * y) / (1 / scale))
            if lvl then
                p:SetFrameStrata(canvas:GetFrameStrata())
                p:SetFrameLevel(lvl)
            else
                p:SetFrameLevel(canvas:GetFrameLevel() + 20)
            end
            p:Show()
            wpins[#wpins + 1] = p
        end
    end
end

local function wpInit()
    if not WorldMapFrame then return end
    if hooksecurefunc then
        pcall(hooksecurefunc, WorldMapFrame, "OnMapChanged", wpScheduleWorldPins)
    end
    if type(hooksecurefunc) == "function" then
        pcall(hooksecurefunc, WorldMapFrame, "Show", wpScheduleWorldPins)
    end
    local wpRedrawAt
    local function wpRedrawSoon()
        if wpRedrawAt then return end
        wpRedrawAt = true
        if C_Timer and C_Timer.After then
            C_Timer.After(0.12, function()
                if WorldMapFrame and WorldMapFrame:IsShown() then M.SyncWorldQuestPins() end
            end)
            C_Timer.After(0.4, function()
                wpRedrawAt = nil
                if WorldMapFrame and WorldMapFrame:IsShown() then M.SyncWorldQuestPins() end
            end)
        else
            wpRedrawAt = nil
        end
    end
    if WorldMapFrame.OnCanvasScaleChanged then
        pcall(hooksecurefunc, WorldMapFrame, "OnCanvasScaleChanged", function()
            wpScheduleWorldPins()
            wpRedrawSoon()
        end)
    end
    wpScaleWatchOn()
end

local wpBoot = CreateFrame("Frame")
pcall(wpBoot.RegisterEvent, wpBoot, "PLAYER_LOGIN")
wpBoot:SetScript("OnEvent", function()
    if C_Timer and C_Timer.After then C_Timer.After(0, wpInit) else wpInit() end
end)

local wpEv = CreateFrame("Frame")
pcall(wpEv.RegisterEvent, wpEv, "QUEST_LOG_UPDATE")
wpEv:SetScript("OnEvent", function()
    if WorldMapFrame and WorldMapFrame.IsShown and WorldMapFrame:IsShown() then
        M.SyncWorldQuestPins()
    end
    local f = M.frame
    if f and f.sideQuests and f:IsShown() and not M.__qLogT then
        M.__qLogT = C_Timer.After(0.3, function()
            M.__qLogT = nil
            local ff = M.frame
            if ff and ff.sideQuests and ff:IsShown() then M.SyncSide() end
        end)
    end
end)

local wpPanel

local WP_TXT  = { 0.88, 0.88, 0.88 }
local WP_WHT  = { 0.95, 0.96, 0.98 }

local function wpSetFs(parent, size, col)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    local flags = (ns.hui and ns.hui.FontFlags and ns.hui.FontFlags("OUTLINE")) or "OUTLINE"
    fs:SetFont(ns.FONT, size, flags)
    fs:SetTextColor(_G.DF_NS.VisualComp.RGB(col[1], col[2], col[3]))
    return fs
end

local function wpMkBtn(parent, text, w)
    local b = Host.NewButton(parent, text, w or 46, 24, 14)
    if b.SetPushedTextOffset then pcall(b.SetPushedTextOffset, b, 0, 0) end
    return b
end

local function wpReanchor()
    if ns.QuickBar and ns.QuickBar.Reanchor then pcall(ns.QuickBar.Reanchor, ns.QuickBar) end
end

local function wpToggleRow(content, y, label, get, set)
    local tg = CreateFrame("CheckButton", nil, content)
    tg:SetSize(36, 20)
    tg:EnableMouse(true)
    if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(tg) end
    tg.label = wpSetFs(content, 14, WP_TXT)
    tg.label:SetJustifyH("LEFT")
    tg.label:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y - 1)
    tg.label:SetText(label)
    tg:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, y + 2)
    tg:SetChecked(get() and true or false)
    tg:SetScript("OnClick", function(self)
        set(not (get() and true))
        self:SetChecked(get() and true or false)
        ns.PlaySound(1)
        M.SyncWorldQuestPins()
    end)
    tg.sync = function()
        tg:SetChecked(get() and true or false)
    end
    tg:sync()
    return tg
end

local function wpStepperRow(content, y, label, minv, maxv, step, get, set, fmt)
    local lab = wpSetFs(content, 14, WP_TXT)
    lab:SetJustifyH("LEFT")
    lab:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y - 5)
    lab:SetText(label)
    local plus = wpMkBtn(content, "+", 24)
    plus:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, y)
    local minus = wpMkBtn(content, "-", 24)
    minus:SetPoint("TOPRIGHT", plus, "TOPLEFT", -8, 0)
    local val = wpSetFs(content, 14, WP_TXT)
    val:SetJustifyH("RIGHT")
    val:SetPoint("RIGHT", minus, "LEFT", -6, 0)
    val:SetPoint("LEFT", lab, "RIGHT", 6, 0)
    local function clamp(v)
        v = math.floor(v + 0.5)
        return math.max(minv, math.min(maxv, v))
    end
    local function bump(dir)
        set(clamp(get() + dir * step))
        val:SetText(fmt(get()))
        M.SyncWorldQuestPins()
    end
    plus:SetScript("OnClick", function() bump(1) end)
    minus:SetScript("OnClick", function() bump(-1) end)
    val:SetText(fmt(get()))
    return {
        sync = function() val:SetText(fmt(get())) end,
    }
end

local function wpOptRow(content, y, label, opts, get, set)
    local lab = wpSetFs(content, 14, WP_TXT)
    lab:SetJustifyH("LEFT")
    lab:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y - 5)
    lab:SetText(label)
    local cw = content.GetWidth and content:GetWidth() or 0
    if type(cw) ~= "number" or cw <= 1 then cw = 196 end
    local btns = {}
    local paint
    for i = 1, #opts do
        local o = opts[i]
        local b = wpMkBtn(content, o[2], cw)
        b.__key = o[1]
        if i == 1 then
            b:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y - 26)
        else
            b:SetPoint("TOPLEFT", btns[i - 1], "BOTTOMLEFT", 0, -8)
        end
        b:SetScript("OnClick", function(self)
            set(self.__key)
            paint()
            ns.PlaySound(1)
            M.SyncWorldQuestPins()
        end)
        btns[i] = b
    end
    paint = function()
        local cur = get()
        for i = 1, #btns do
            Host.SetButtonSelected(btns[i], btns[i].__key == cur)
        end
    end
    paint()
    return {
        sync = function() paint() end,
    }
end

local function wpCreatePanel()
    local host = ns.MainFrame or UIParent
    local f = CreateFrame("Frame", "DFQuestPinSettings", host, "BackdropTemplate")
    f:SetFrameLevel(512)
    f:SetFrameStrata("HIGH")
    f:EnableMouse(true)
    f:SetScript("OnMouseWheel", function() end)
    f:SetWidth(220)
    if host ~= UIParent then
        f:SetPoint("TOPLEFT", host, "TOPRIGHT", 4, 0)
        f:SetPoint("BOTTOMLEFT", host, "BOTTOMRIGHT", 4, 0)
    else
        f:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        f:SetHeight(430)
    end
    f:Hide()
    f:SetScript("OnHide", function()
        if ns.SyncQuestPinIcon then pcall(ns.SyncQuestPinIcon) end
    end)
    if ns.hui and ns.hui.SkinPopup then ns.hui.SkinPopup(f, 8, "both", ns.hui.layer.L0) end
    if ns.hui and ns.hui.SkinShadow then ns.hui.SkinShadow(f) end
    local title = wpSetFs(f, 16, WP_WHT)
    title:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -8)
    title:SetJustifyH("LEFT")
    title:SetText(L["任务设置"])
    local syncers = {}
    local resetB = wpMkBtn(f, L["重置"], 56)
    resetB:SetPoint("TOPRIGHT", f, "TOPRIGHT", -12, -6)
    resetB:SetScript("OnClick", function()
        ns.PlaySound(1)
        local db = ns.DB and ns.DB()
        if db and db.dungeon then db.dungeon.mapQuestPinsCfg = nil end
        wpCfg()
        for _, fn in ipairs(syncers) do fn() end
        M.SyncWorldQuestPins()
    end)
    local content = CreateFrame("Frame", nil, f)
    content:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -34)
    content:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -12, 12)
    local y = 0
    do
        local row = wpStepperRow(content, y, L["图钉大小"], 12, 48, 2,
            function() return wpCfg().size or 18 end,
            function(v) wpCfg().size = v end,
            function(v) return tostring(v) end)
        syncers[#syncers + 1] = function() row:sync() end
        y = y - 30
    end
    do
        local tg = wpToggleRow(content, y, L["不显示无法接取的任务"],
            function() return wpCfg().scope.take == true end,
            function(v)
                wpCfg().scope.take = v
                local du = ns.DungeonUI
                if du and type(du.RenderDungeonQuests) == "function" then
                    pcall(du.RenderDungeonQuests, du)
                end
            end)
        syncers[#syncers + 1] = function() tg:sync() end
        y = y - 30
    end
    y = y - 8
    do
        local hd = wpSetFs(content, 14, WP_TXT)
        hd:SetJustifyH("LEFT")
        hd:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y)
        hd:SetText(L["显示范围"])
        y = y - 30
    end
    local scopes = {
        { k = "lv",    t = L["按等级能接的"] },
        { k = "reco",  t = L["当前推荐副本"] },
        { k = "enter", t = L["可进入的副本"] },
        { k = "all",   t = L["全部任务"] },
        { k = "grey",  t = L["任务难度灰色不显示"] },
    }
    for _, s in ipairs(scopes) do
        local tg = wpToggleRow(content, y, s.t,
            function() return wpCfg().scope[s.k] == true end,
            function(v) wpCfg().scope[s.k] = v end)
        syncers[#syncers + 1] = function() tg:sync() end
        y = y - 30
    end
    do
        local tg = wpToggleRow(content, y, L["世界地图显示"],
            function() return wpCfg().world == true end,
            function(v) wpCfg().world = v end)
        syncers[#syncers + 1] = function() tg:sync() end
        y = y - 24
    end
    y = y - 8
    do
        local row = wpOptRow(content, y, L["地图图钉层级"], {
            { "above", L["Questie 之上"] },
            { "below", L["Questie 之下"] },
        },
            function() return wpCfg().layer end,
            function(v) M.SetPinsLayer(v) end)
        syncers[#syncers + 1] = function() row:sync() end
    end
    f.syncAll = function()
        for _, fn in ipairs(syncers) do fn() end
    end
    return f
end

function M.QuestPinPanel()
    return (wpPanel and wpPanel.IsShown and wpPanel:IsShown()) and wpPanel or nil
end

function ns.CloseQuestPinSettings()
    if wpPanel and wpPanel.IsShown and wpPanel:IsShown() then
        wpPanel:Hide()
        wpReanchor()
    end
end

function M.ToggleQuestPinPanel()
    if wpPanel and wpPanel.IsShown and wpPanel:IsShown() then
        wpPanel:Hide()
        wpReanchor()
        return
    end
    if not wpPanel then
        wpPanel = wpCreatePanel()
        if ns.QuickBar and ns.QuickBar.HookSettings then
            pcall(ns.QuickBar.HookSettings, ns.QuickBar)
        end
    end
    if ns.CloseSettings then pcall(ns.CloseSettings) end
    if ns.CloseExploreMapSettings then pcall(ns.CloseExploreMapSettings) end
    if ns.LootFilterUI and ns.LootFilterUI.CloseConfig then
        pcall(ns.LootFilterUI.CloseConfig, ns.LootFilterUI)
    end
    if wpPanel.syncAll then wpPanel:syncAll() end
    wpPanel:Show()
    wpReanchor()
    if ns.SyncQuestPinIcon then pcall(ns.SyncQuestPinIcon) end
end

M.FloorName = FloorName
M.PaintBossPin = bpPaint
M.BossPinDisplay = bpDisp

local MC = {}
ns.MapCalib = MC
MC.__started = false
MC.__calibOn = false

local function cdet(a, b, c, d, e, f, g, h, i)
    return a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g)
end

local function csolve(a, b, c, d, e, f, g, h, i, j, k, l)
    local D = cdet(a, b, c, d, e, f, g, h, i)
    if D == 0 or D ~= D then return end
    local x = cdet(j, b, c, k, e, f, l, h, i) / D
    local y = cdet(a, j, c, d, k, f, g, l, i) / D
    local z = cdet(a, b, j, d, e, k, g, h, l) / D
    return x, y, z
end

local function calibStore()
    local db = DungeonsForeverDB
    if type(db) ~= "table" then return end
    if type(db.mapCalib) ~= "table" then db.mapCalib = {} end
    return db.mapCalib
end

local function calibKey(id, floor)
    return tostring(id) .. "|" .. tostring(floor)
end

MC.DATA = {
    ["stratholme_service|2"] = { a = -4.3268145184139e-05, b = -0.00095151775297313, c = -2.6187947927705, d = -0.0013947742530947, e = -5.0400859182148e-05, f = 5.6577199267647 },
}

function MC.Get(id, floor)
    local key = calibKey(id, floor)
    local db = DungeonsForeverDB
    local regs = db and db.mapRegions and db.mapRegions[key]
    if type(regs) == "table" then
        local force = db and db.mapRegionForce and db.mapRegionForce[key]
        if type(force) == "number" and regs[force] then return regs[force] end
        local tags = db and db.mapAreaTags and db.mapAreaTags[key]
        if type(tags) == "table" then
            local tx, ty = MC.World()
            local tz
            local DNp = ns.PathLocator
            if DNp and DNp.IsRunning and DNp.IsRunning() then local _, _, z0 = DNp.Get(); tz = z0 end
            if tx then
                local bt, bd
                for i = 1, #tags do
                    local g = tags[i]
                    if type(g.x) == "number" then
                        local dx, dy = tx - g.x, ty - g.y
                        local d = dx * dx + dy * dy
                        if tz and type(g.z) == "number" then local dz = tz - g.z; d = d + dz * dz * 4 end
                        if not bd or d < bd then bd = d; bt = g end
                    end
                end
                if bt and type(bt.n) == "number" and regs[bt.n] then return regs[bt.n] end
            end
        end
        local best, bd
        local wx, wy = MC.World()
        for n, r in pairs(regs) do
            if type(n) == "number" and type(r) == "table" and r.a then
                if wx and r.minx and wx >= r.minx and wx <= r.maxx and wy >= r.miny and wy <= r.maxy then return r end
                if wx then
                    local dx, dy = wx - (r.cx or 0), wy - (r.cy or 0)
                    local d = dx * dx + dy * dy
                    if not bd or d < bd then bd = d; best = r end
                elseif not best then best = r end
            end
        end
        if best then return best end
    end
    local t = calibStore()
    if t and t[key] then return t[key] end
    if MC.DATA then return MC.DATA[key] end
end

function MC.Save(id, floor, aff)
    local t = calibStore()
    if not t then return end
    t[calibKey(id, floor)] = aff
end

function MC.Clear(id, floor)
    local key = calibKey(id, floor)
    local t = calibStore()
    if t then t[key] = nil end
    local db = DungeonsForeverDB
    if type(db) == "table" then
        if type(db.mapRegions) == "table" then db.mapRegions[key] = nil end
        if type(db.mapAreaTags) == "table" then db.mapAreaTags[key] = nil end
        if type(db.mapRegionForce) == "table" then db.mapRegionForce[key] = nil end
    end
end

function MC.Solve(pts)
    if type(pts) ~= "table" or #pts < 3 then return end
    local sxx, sxy, sx, syy, sy, n = 0, 0, 0, 0, 0, #pts
    local tx, ty, t1, ux, uy, u1 = 0, 0, 0, 0, 0, 0
    for i = 1, #pts do
        local p = pts[i]
        sxx = sxx + p.wx * p.wx
        sxy = sxy + p.wx * p.wy
        sx = sx + p.wx
        syy = syy + p.wy * p.wy
        sy = sy + p.wy
        tx = tx + p.wx * p.px
        ty = ty + p.wy * p.px
        t1 = t1 + p.px
        ux = ux + p.wx * p.py
        uy = uy + p.wy * p.py
        u1 = u1 + p.py
    end
    local A, B, C = csolve(sxx, sxy, sx, sxy, syy, sy, sx, sy, n, tx, ty, t1)
    local D, E, F = csolve(sxx, sxy, sx, sxy, syy, sy, sx, sy, n, ux, uy, u1)
    if not A or not D then return end
    return { a = A, b = B, c = C, d = D, e = E, f = F }
end

function MC.Apply(aff, wx, wy)
    if type(aff) ~= "table" then return end
    return aff.a * wx + aff.b * wy + aff.c, aff.d * wx + aff.e * wy + aff.f
end

local function instanceID()
    if type(IsInInstance) == "function" and not IsInInstance() then return end
    if type(GetInstanceInfo) ~= "function" then return end
    local ok, r1, r2, r3, r4, r5, r6, r7, id = pcall(GetInstanceInfo)
    if ok then return tonumber(id) end
end

function MC.World()
    local DN = ns.PathLocator
    if not (DN and DN.IsRunning and DN.IsRunning()) then return end
    local x, y, z, h, age = DN.Get()
    if type(x) == "number" and (not age or age < 2) then return x, y end
end

function MC.InInstance()
    return instanceID() ~= nil
end

function MC.LocationEnabled()
    return not (ns.MapModule and ns.MapModule.hideSelf)
end

MC.NoLocate = { [3039] = true, [2959] = true, [3001] = true }

function MC.CurrentSlug()
    local id = instanceID()
    if not id then return end
    local W = ns.SubzoneWing
    local bySub
    if type(W) == "table" and type(W[id]) == "table" then
        local t = W[id]
        local st = (type(GetSubZoneText) == "function") and GetSubZoneText() or nil
        local zn = (type(GetMinimapZoneText) == "function") and GetMinimapZoneText() or nil
        if st and t[st] then bySub = t[st] elseif zn and t[zn] then bySub = t[zn] end
    end
    local db = DungeonsForeverDB
    local list = (type(db) == "table" and db.mapZones) and db.mapZones[id]
    local DN = ns.PathLocator
    if bySub and type(list) == "table" and DN and DN.IsRunning and DN.IsRunning() then
        local x, y, z, h, age = DN.Get()
        if type(x) == "number" and (not age or age < 2) then
            local bd, bestSlug, dSelf
            for i = 1, #list do
                local s = list[i]
                if type(s.x) == "number" and type(s.y) == "number" and type(s.z) == "number" then
                    local dx, dy, dz = x - s.x, y - s.y, z - s.z
                    local dd = dx * dx + dy * dy + dz * dz
                    if not bd or dd < bd then bd = dd; bestSlug = s.slug end
                    if s.slug == bySub and (not dSelf or dd < dSelf) then dSelf = dd end
                end
            end
            if bestSlug and dSelf and math.sqrt(bd) < math.sqrt(dSelf) - 12 then return bestSlug end
        end
    end
    return bySub
end

function MC.Keep(on)
    local DN = ns.PathLocator
    if not DN then return end
    local skip = on and MC.NoLocate and MC.NoLocate[instanceID() or -1]
    if skip then on = false end
    if on then
        local id = instanceID()
        if id and DN.Available and DN.Available() and not DN.IsRunning() then
            if pcall(DN.Start, id) then MC.__started = true end
        end
    elseif MC.__started then
        if DN.IsRunning and DN.IsRunning() then pcall(DN.Stop) end
        MC.__started = false
    end
end

local cpts = {}

function MC.TrySolve()
    if #cpts < 3 then return end
    local aff = MC.Solve(cpts)
    if not aff then
        print((_G.DF_NS.VisualComp.Code("ff8080") .. ns.TR("[DF]|r 三点太接近/共线，解不出，请换更分散的点再 add")))
        return
    end
    local minx, maxx, miny, maxy = 1, 0, 1, 0
    for i = 1, #cpts do
        local p = cpts[i]
        if p.px < minx then minx = p.px end
        if p.px > maxx then maxx = p.px end
        if p.py < miny then miny = p.py end
        if p.py > maxy then maxy = p.py end
    end
    local w, h = maxx - minx, maxy - miny
    local mc = math.max(math.abs(aff.a), math.abs(aff.b), math.abs(aff.d), math.abs(aff.e))
    if w < 0.15 or h < 0.15 or mc > 0.02 then
        print(string.format((_G.DF_NS.VisualComp.Code("ff8080") .. ns.TR("[DF]|r 这些点太集中/共线（横跨 %.0f%%、纵跨 %.0f%%），解出来会偏，先不保存。请走到横向和纵向都更远的位置继续 /dfpos add。")), w * 100, h * 100))
        return
    end
    if MC.__calibRegion then
        local key = calibKey(MC.__calibId, MC.__calibFloor)
        local db = DungeonsForeverDB
        if type(db) == "table" then
            db.mapRegions = db.mapRegions or {}
            local regs = db.mapRegions[key]
            if type(regs) ~= "table" then regs = {}; db.mapRegions[key] = regs end
            local minx, maxx, miny, maxy = cpts[1].wx, cpts[1].wx, cpts[1].wy, cpts[1].wy
            local sx, sy = 0, 0
            for i = 1, #cpts do
                local pp = cpts[i]
                if pp.wx < minx then minx = pp.wx end
                if pp.wx > maxx then maxx = pp.wx end
                if pp.wy < miny then miny = pp.wy end
                if pp.wy > maxy then maxy = pp.wy end
                sx = sx + pp.wx; sy = sy + pp.wy
            end
            local slot = MC.__calibSlot
            if type(slot) ~= "number" then slot = 1; while regs[slot] do slot = slot + 1 end end
            regs[slot] = { a = aff.a, b = aff.b, c = aff.c, d = aff.d, e = aff.e, f = aff.f, cx = sx / #cpts, cy = sy / #cpts, minx = minx, maxx = maxx, miny = miny, maxy = maxy }
            MC.__calibOn = false
            MC.__calibRegion = false
            MC.__calibSlot = nil
            print(string.format((_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[DF]|r 第 %d 区标定已保存（%d 点）。按所在区域自动选标定。")), slot, #cpts))
            return true
        end
    end
    MC.Save(MC.__calibId, MC.__calibFloor, aff)
    MC.__calibOn = false
    print(string.format((_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[DF]|r 标定完成并已保存（%d 点，横跨 %.0f%% 纵跨 %.0f%%）。/dfpos on 显示绿点。")), #cpts, w * 100, h * 100))
    return true
end

function MC.Begin()
    local MP = ns.MapPlayer
    local v = MP and MP.ActiveView and MP.ActiveView()
    if not v then
        print((_G.DF_NS.VisualComp.Code("ff8080") .. ns.TR("[DF]|r 先打开副本地图（在副本内）再标定")))
        return
    end
    if not MC.InInstance() then
        print((_G.DF_NS.VisualComp.Code("ff8080") .. ns.TR("[DF]|r 你当前不在副本内，无法标定")))
        return
    end
    local cur = MC.CurrentSlug()
    if cur and v.__mpId ~= cur then
        print((_G.DF_NS.VisualComp.Code("ff8080") .. string.format(ns.TR("[DF]|r 当前显示的不是你所在副本的图（应为本图：%s）"), tostring(cur))))
        return
    end
    cpts = {}
    MC.__calibOn = true
    MC.__calibRegion = false
    MC.__calibId, MC.__calibFloor = v.__mpId, v.__mpFloor
    MC.Keep(true)
    print((_G.DF_NS.VisualComp.Code("46bf72") .. string.format(ns.TR("[DF]|r 标定开始：%s 第 %s 层"), tostring(v.__mpId), tostring(v.__mpFloor))))
    print(ns.TR("走到 Boss 附近，在地图上点选该 Boss 图标（选中会变大），再输入 /dfpos add；换 3 个分散的 Boss（横向、纵向都要拉开，别排成一条线）。点太挤会提示不保存。"))
end

function MC.Add()
    if not MC.__calibOn then
        print((_G.DF_NS.VisualComp.Code("ff8080") .. ns.TR("[DF]|r 先 /dfpos cal 开始标定")))
        return
    end
    local MP = ns.MapPlayer
    local v = MP and MP.ActiveView and MP.ActiveView()
    local id = (v and v.__mpId) or MC.__calibId
    local floor = (v and v.__mpFloor) or MC.__calibFloor
    if id ~= MC.__calibId then
        print((_G.DF_NS.VisualComp.Code("ff8080") .. ns.TR("[DF]|r 当前显示的不是标定开始的图，请 /dfpos cal 重新开始")))
        return
    end
    if #cpts > 0 and floor ~= MC.__calibFloor then
        print((_G.DF_NS.VisualComp.Code("ff8080") .. string.format(ns.TR("[DF]|r 点数要标在同一层：当前第 %s 层，已记录第 %s 层，请切回该层再 add"), tostring(floor), tostring(MC.__calibFloor))))
        return
    end
    local px, py, pname
    local pins = M.PinsFor and M.PinsFor(id, floor)
    local sel = M.detailEn
    if sel and type(pins) == "table" then
        for i = 1, #pins do
            local p = pins[i]
            if p.en == sel then
                px, py, pname = p.left / 100, p.top / 100, (p.zh or p.en)
                break
            end
        end
    end
    if not px then
        local nm = UnitName("target")
        local cid = (type(UnitCreatureID) == "function") and UnitCreatureID("target") or nil
        local function sec(vv) return type(_G.issecretvalue) == "function" and _G.issecretvalue(vv) or false end
        if sec(nm) then nm = nil end
        nm = ns.Dot(nm)
        if sec(cid) then cid = nil end
        if type(pins) == "table" then
            if cid then
                for i = 1, #pins do
                    local p = pins[i]
                    if p.npc and p.npc ~= "" and tonumber(p.npc) == cid then
                        px, py, pname = p.left / 100, p.top / 100, (p.zh or p.en)
                        break
                    end
                end
            end
            if not px and nm and type(nm) == "string" then
                for i = 1, #pins do
                    local p = pins[i]
                    if (p.zh and p.zh == nm) or (p.en and p.en == nm) then
                        px, py, pname = p.left / 100, p.top / 100, (p.zh or p.en)
                        break
                    end
                end
            end
        end
    end
    if not px then
        print((_G.DF_NS.VisualComp.Code("ff8080") .. ns.TR("[DF]|r 先在地图上点选一个 Boss 图标（让它变大/选中），再 /dfpos add")))
        return
    end
    MC.__calibFloor = floor
    local wx, wy = MC.World()
    if not wx then
        print((_G.DF_NS.VisualComp.Code("ff8080") .. ns.TR("[DF]|r 世界定位还没就绪，稍等 1-2 秒再 /dfpos add")))
        return
    end
    cpts[#cpts + 1] = { px = px, py = py, wx = wx, wy = wy }
    print(string.format((_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[DF]|r 记录 %d/3：%s  图 %.1f%%,%.1f%%  世界 %.1f,%.1f")), #cpts, tostring(pname or "?"), px * 100, py * 100, wx, wy))
    MC.TrySolve()
end

local calibOverlay

local function destroyOverlay()
    local ov = calibOverlay
    calibOverlay = nil
    if not ov then return end
    ov:Hide()
    ov:ClearAllPoints()
    ov:SetParent(UIParent)
end

local function overlayClick()
    local ov = calibOverlay
    local canvas = ov and ov.__canvas
    if not canvas then return end
    local cx, cy = GetCursorPosition()
    if type(cx) ~= "number" or type(cy) ~= "number" then return end
    if type(_G.issecretvalue) == "function" and (_G.issecretvalue(cx) or _G.issecretvalue(cy)) then return end
    local us = (UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()) or 1
    if not us or us <= 0 then us = 1 end
    cx, cy = cx / us, cy / us
    local left, right, top, bottom = canvas:GetLeft(), canvas:GetRight(), canvas:GetTop(), canvas:GetBottom()
    if not (left and right and top and bottom and right ~= left and top ~= bottom) then return end
    local px = (cx - left) / (right - left)
    local py = (top - cy) / (top - bottom)
    if px < 0 then px = 0 elseif px > 1 then px = 1 end
    if py < 0 then py = 0 elseif py > 1 then py = 1 end
    local wx, wy = MC.World()
    if not wx then
        print((_G.DF_NS.VisualComp.Code("ff8080") .. ns.TR("[DF]|r 世界定位还没就绪，稍等一下再点")))
        return
    end
    cpts[#cpts + 1] = { px = px, py = py, wx = wx, wy = wy }
    print(string.format((_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[DF]|r 记录 %d/3：图 %.1f%%,%.1f%%  世界 %.1f,%.1f")), #cpts, px * 100, py * 100, wx, wy))
    if #cpts >= 3 and MC.TrySolve() then destroyOverlay() end
end

function MC.ClickStart()
    local MP = ns.MapPlayer
    local v = MP and MP.ActiveView and MP.ActiveView()
    if not v then print((_G.DF_NS.VisualComp.Code("ff8080") .. ns.TR("[DF]|r 先打开副本地图再点标定"))) return end
    if not MC.InInstance() then print((_G.DF_NS.VisualComp.Code("ff8080") .. ns.TR("[DF]|r 你当前不在副本内，无法标定"))) return end
    local cur = MC.CurrentSlug()
    if cur and v.__mpId ~= cur then print((_G.DF_NS.VisualComp.Code("ff8080") .. string.format(ns.TR("[DF]|r 当前显示的不是你所在副本的图（应为本图：%s）"), tostring(cur)))) return end
    cpts = {}
    MC.__calibOn = true
    MC.__calibRegion = false
    MC.__calibId, MC.__calibFloor = v.__mpId, v.__mpFloor
    MC.Keep(true)
    destroyOverlay()
    local canvas = v.canvas
    local ov = CreateFrame("Button", nil, canvas)
    ov:SetAllPoints(canvas)
    ov:SetFrameLevel((canvas:GetFrameLevel() or 1) + 40)
    ov:EnableMouse(true)
    ov:RegisterForClicks("LeftButtonUp")
    ov.__canvas = canvas
    ov:SetScript("OnClick", overlayClick)
    ov:Show()
    calibOverlay = ov
    print((_G.DF_NS.VisualComp.Code("46bf72") .. string.format(ns.TR("[DF]|r 点击标定：%s 第 %s 层"), tostring(v.__mpId), tostring(v.__mpFloor))))
    print(ns.TR("站到一个你能在图上认出的位置，在地图上点一下；换 3 个不同位置各点一次。"))
end

function MC.Stop()
    MC.__calibOn = false
    MC.__calibRegion = false
    cpts = {}
    destroyOverlay()
    MC.Keep(false)
    print((_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[DF]|r 标定已停止")))
end

function MC.Info()
    local MP = ns.MapPlayer
    local v = MP and MP.ActiveView and MP.ActiveView()
    if not v then print((_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[DF]|r 没有打开的副本图"))) return end
    local aff = MC.Get(v.__mpId, v.__mpFloor)
    local wx, wy = MC.World()
    print(string.format((_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[DF]|r 图=%s 层=%s 已标定=%s 开关=%s 世界=%s,%s")), tostring(v.__mpId), tostring(v.__mpFloor), tostring(aff ~= nil), tostring(MC.LocationEnabled()), tostring(wx), tostring(wy)))
    local DNz = ns.PathLocator
    if DNz and DNz.IsRunning and DNz.IsRunning() then
        local zx, zy, zz = DNz.Get()
        print(string.format((_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[DF]|r 定位z=%s")), tostring(zz)))
    end
end

SLASH_DFPOS1 = "/dfpos"
SlashCmdList["DFPOS"] = function(msg)
    if not (ns.PathLocator and ns.PathLocator.Enabled and ns.PathLocator.Enabled()) then
        print((_G.DF_NS.VisualComp.Code("ff8080") .. ns.TR("[DF]|r 副本内定位已停用")))
        return
    end
    msg = (msg or ""):lower():gsub("%s+", "")
    if msg == "" or msg == "cal" then MC.Begin()
    elseif msg == "add" then MC.Add()
    elseif msg == "click" then MC.ClickStart()
    elseif msg == "click2" or msg == "clickregion" or msg:match("^click2%d$") then
        local slot = tonumber(msg:match("(%d)$"))
        MC.ClickStart()
        if MC.__calibOn then
            MC.__calibRegion = true
            MC.__calibSlot = slot
            print((_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[DF]|r 分区点击标定")) .. (slot and string.format(ns.TR("（第%d区）"), slot) or "") .. ns.TR("：站到目标区域，在这张图上点 3 个不同位置。"))
        end
    elseif msg == "cal2" or msg == "region" or msg:match("^cal2%d$") or msg:match("^region%d$") then
        local slot = tonumber(msg:match("(%d)$"))
        MC.Begin()
        if MC.__calibOn then
            MC.__calibRegion = true
            MC.__calibSlot = slot
            print((_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[DF]|r 分区标定")) .. (slot and string.format(ns.TR("（第%d区）"), slot) or "") .. ns.TR("：站到目标区域，点选 3 个分散 Boss 各 /dfpos add。"))
        end
    elseif msg == "rgnauto" then
        local MP = ns.MapPlayer
        local v = MP and MP.ActiveView and MP.ActiveView()
        local db = DungeonsForeverDB
        if v and type(db) == "table" then
            db.mapRegionForce = db.mapRegionForce or {}
            db.mapRegionForce[tostring(v.__mpId) .. "|" .. tostring(v.__mpFloor)] = nil
            print((_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[DF]|r 分区：自动(按位置)")))
        end
    elseif msg:match("^rgn%d+$") then
        local n = tonumber(msg:match("(%d+)$"))
        local MP = ns.MapPlayer
        local v = MP and MP.ActiveView and MP.ActiveView()
        local db = DungeonsForeverDB
        if v and n and type(db) == "table" then
            db.mapRegionForce = db.mapRegionForce or {}
            db.mapRegionForce[tostring(v.__mpId) .. "|" .. tostring(v.__mpFloor)] = n
            print((_G.DF_NS.VisualComp.Code("46bf72") .. string.format(ns.TR("[DF]|r 已强制使用第 %d 区标定（/dfpos rgnauto 恢复自动）"), n)))
        end
    elseif msg:match("^area%d+$") then
        local n = tonumber(msg:match("(%d+)$"))
        local MP = ns.MapPlayer
        local v = MP and MP.ActiveView and MP.ActiveView()
        local wx, wy = MC.World()
        local db = DungeonsForeverDB
        if v and wx and n and type(db) == "table" then
            local key = tostring(v.__mpId) .. "|" .. tostring(v.__mpFloor)
            db.mapAreaTags = db.mapAreaTags or {}
            local t = db.mapAreaTags[key]
            if type(t) ~= "table" then t = {}; db.mapAreaTags[key] = t end
            local zz
            local DN = ns.PathLocator
            if DN and DN.IsRunning and DN.IsRunning() then local _, _, z0 = DN.Get(); zz = z0 end
            t[#t + 1] = { x = wx, y = wy, z = zz, n = n }
            print((_G.DF_NS.VisualComp.Code("46bf72") .. string.format(ns.TR("[DF]|r 已标记此处用第 %d 区坐标（本图共 %d 处标记）"), n, #t)))
        else
            print((_G.DF_NS.VisualComp.Code("ffff80") .. ns.TR("[DF]|r 需要副本内、地图已打开、定位就绪")))
        end
    elseif msg == "stop" then MC.Stop()
    elseif msg == "on" then
        if M.hideSelf then M.ToggleSelf() end
        local MP = ns.MapPlayer
        local v = MP and MP.ActiveView and MP.ActiveView()
        if v and not MC.Get(v.__mpId, v.__mpFloor) then
            print((_G.DF_NS.VisualComp.Code("ffb84d") .. ns.TR("[DF]|r 当前图还没标定，绿点不会显示。先 /dfpos cal，走到 Boss 附近点选其图标再 /dfpos add，共 3 个。")))
        else
            print((_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[DF]|r 副本地图定位：开（地图与标记 → 自身位置）")))
        end
    elseif msg == "off" then
        if not M.hideSelf then M.ToggleSelf() end
        print((_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[DF]|r 副本地图定位：关（地图与标记 → 自身位置）")))
    elseif msg == "help" then
        print((_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[DF]|r 副本地图定位命令：")))
        print(ns.TR("  /dfpos cal  开始标定（副本内，用当前这张图）"))
        print(ns.TR("  走到 Boss 附近 -> 点地图上的 Boss 图标选中 -> /dfpos add ，换 3 个分散 Boss"))
        print(ns.TR("  /dfpos click  备用：直接在地图上点你所在位置 3 次"))
        print(ns.TR("  /dfpos on | off  开关实时绿点（占用导航箭头）"))
        print("  /dfpos info | clear | stop")
    elseif msg == "clear" then
        local MP = ns.MapPlayer
        local v = MP and MP.ActiveView and MP.ActiveView()
        if v then MC.Clear(v.__mpId, v.__mpFloor) end
        print((_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[DF]|r 已清除当前图标定")))
    else MC.Info() end
end

if ns.Init then ns.Init(function() M.LoadMapState() end) end
