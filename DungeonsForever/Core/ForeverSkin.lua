local _, ns = ...
if not ns.IsForever then return end

local S = {}
ns.ForeverSkin = S
local active, switching, notifying = false, false, false
local registered = setmetatable({}, { __mode = "k" })
local listeners, atlases = {}, {}
local gold, sand = {1, 0.82, 0}, {174/255, 157/255, 129/255}
local edge, dark = {0.40, 0.31, 0.17}, {0.027, 0.021, 0.014}
local white = {1, 1, 1}
local nativeFont
local createColor = _G.CreateColor
local TALENT_H = 28
local TALENT_LEFT_W = 35
local TALENT_RIGHT_W = 37
local TALENT_OFFSET = 6
S.TAB_GAP = 0
S.TAB_HEIGHT = TALENT_H
S.TAB_PAD_LEFT = 3.5
S.TAB_PAD_RIGHT = 5.7

function S.TabFont()
    return _G.DF_Locale()=="zhCN" and ns.FONT or S.Font()
end

function S.Font()
    if not nativeFont then
        nativeFont = GameFontNormal and GameFontNormal:GetFont() or STANDARD_TEXT_FONT or ns.FONT
    end
    return nativeFont
end

local function face(fs, path, height, flags)
    local text = fs:GetText()
    fs:SetFont(path, height, flags or "")
    if text and text ~= "" then fs:SetText(text) end
end

local function styleText(r, fs, size)
    if not fs or r.styled then return end
    r.styled = fs
    r.shadow = {fs:GetShadowColor()}
    r.offset = {fs:GetShadowOffset()}
    if size then
        r.font = {fs:GetFont()}
        local font = (r.role=="tab" or r.role=="rowLabel") and S.TabFont() or S.Font()
        if r.font[1] then face(fs, font, size, "") end
    end
    fs:SetShadowColor(0, 0, 0, 1)
    fs:SetShadowOffset(1, -1)
end

local function unstyleText(r)
    local fs = r.styled
    if not fs then return end
    if r.font and r.font[1] then face(fs, unpack(r.font)) end
    fs:SetShadowColor(unpack(r.shadow))
    fs:SetShadowOffset(unpack(r.offset))
    r.styled, r.font, r.shadow, r.offset = nil, nil, nil, nil
end

function S.IsActive() return active end

function S.FitLabel(fs, width, normal, min)
    if not active then return end
    width = math.max(1, width)
    fs:SetWordWrap(false)
    fs:SetWidth(width)
    local path, size, flags = fs:GetFont()
    if not path then return end
    for n = normal, min, -1 do
        if size ~= n then
            fs:SetFont(path, n, flags or "")
            size = n
        end
        if n == min then break end
        local w = fs.GetUnboundedStringWidth and fs:GetUnboundedStringWidth() or fs:GetStringWidth()
        if w <= width then break end
    end
end

function S.OnChange(fn) listeners[#listeners + 1] = fn end

local function skip(f)
    while f and f ~= UIParent do
        if f.__dfSkinIgnore then return true end
        local name = f.GetName and f:GetName()
        if name == "DungeonsForeverMapWindow" or name == "DungeonsForeverMapMini"
            or name == "DungeonsForeverMapMiniShell" then return true end
        f = f:GetParent()
    end
    return false
end

local function hasAtlas(name)
    local ok = atlases[name]
    if ok == nil then
        ok = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(name) and true or false
        atlases[name] = ok
    end
    return ok
end

local function suppress(r, item)
    if not item then return end
    if not item.IsShown then
        for _, t in ipairs(item) do suppress(r, t) end
        return
    end
    if not r.original then r.original = {} end
    if r.original[item] == nil then r.original[item] = false end
    if active and r.applied then
        if item:IsShown() then r.original[item] = true end
        item:Hide()
    end
end

function S.Suppress(f, ...)
    local r = f.__dfLook
    if r then
        for i = 1, select("#", ...) do suppress(r, (select(i, ...))) end
    end
end

local function mask(r, hide)
    if not r.original then return end
    for item, shown in pairs(r.original) do
        if hide then
            if not r.applied then r.original[item] = item:IsShown() end
            item:Hide()
        else
            item:SetShown(shown)
        end
    end
end

local function part(f, r, key, layer, index)
    local t = r.art[key]
    if not t then
        t = f:CreateTexture(nil, layer or "BACKGROUND", nil, index or 6)
        t.__huiPiece = true
        r.art[key] = t
    end
    t:Show()
    return t
end

local function paint(t, name, fallback, a)
    if name and t.SetAtlas and hasAtlas(name) then
        if t.__dfAtlas ~= name then
            t:SetAtlas(name, false)
            t.__dfAtlas = name
        end
        t:SetAlpha(a or 1)
    else
        t.__dfAtlas = nil
        t:SetColorTexture(_G.DF_NS.VisualComp.RGB(fallback[1], fallback[2], fallback[3], a or 1))
        t:SetAlpha(1)
    end
end

local function fill(f, r, key, layer, z, pad)
    local t = part(f, r, key, layer, z)
    if t.__dfPositioned then return t end
    t.__dfPositioned = true
    if pad then
        t:SetPoint("TOPLEFT", f, "TOPLEFT", -pad, pad)
        t:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", pad, -pad)
    else
        t:SetAllPoints(f)
    end
    return t
end

local lines = {
    {"TOPLEFT", "TOPRIGHT", -1, 1, 1, 1},
    {"BOTTOMLEFT", "BOTTOMRIGHT", -1, -1, 1, -1},
    {"TOPLEFT", "BOTTOMLEFT", -1, 1, -1, -1},
    {"TOPRIGHT", "BOTTOMRIGHT", 1, 1, 1, -1},
}
local function outline(f, r, color, pad)
    pad = pad or 0
    for i, line in ipairs(lines) do
        local t = part(f, r, "line"..i, r.role=="poster" and "OVERLAY" or "BORDER", 2)
        if not t.__dfPositioned then
            t:SetPoint(line[1], f, line[1], pad*line[3], pad*line[4])
            t:SetPoint(line[2], f, line[2], pad*line[5], pad*line[6])
            S.RegisterStrip(t, i <= 2 and "h" or "w")
            t.__dfPositioned = true
        end
        paint(t, nil, color)
    end
end

local function chamferOutline(f, r, color, size)
    size = tonumber(size) or 6
    local edges = {
        {"TOPLEFT", "TOPRIGHT", size, 0, -size, 0, "h"},
        {"BOTTOMLEFT", "BOTTOMRIGHT", size, 0, -size, 0, "h"},
        {"TOPLEFT", "BOTTOMLEFT", 0, -size, 0, size, "w"},
        {"TOPRIGHT", "BOTTOMRIGHT", 0, -size, 0, size, "w"},
    }
    for i, edge in ipairs(edges) do
        local t = part(f, r, "line"..i, "BORDER", 2)
        t:ClearAllPoints()
        t:SetPoint(edge[1], f, edge[1], edge[3], edge[4])
        t:SetPoint(edge[2], f, edge[2], edge[5], edge[6])
        if not t.__huiStripAxis then S.RegisterStrip(t, edge[7]) end
        paint(t, nil, color)
    end
    local cuts = {
        {"TOPLEFT", 0, -size, size, 0},
        {"TOPRIGHT", -size, 0, 0, -size},
        {"BOTTOMLEFT", 0, size, size, 0},
        {"BOTTOMRIGHT", -size, 0, 0, size},
    }
    for i, cut in ipairs(cuts) do
        local line = r.art["cut"..i]
        if not line then
            line = f:CreateLine(nil, "BORDER", nil, 2)
            line.__huiPiece = true
            r.art["cut"..i] = line
            S.RegisterStrip(line, "line")
        end
        line:ClearAllPoints()
        line:SetStartPoint(cut[1], f, cut[2], cut[3])
        line:SetEndPoint(cut[1], f, cut[4], cut[5])
        line:SetColorTexture(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3], 1))
        line:Show()
    end
end

function S.RowSelection(t)
    if active and hasAtlas("Options_List_Active") then
        if not t.__dfRow then
            t:SetAtlas("Options_List_Active", false)
            t:SetVertexColor(1, 1, 1, 1)
            t.__dfRow = true
        end
        return true
    end
    if t.__dfRow then
        t:SetTexture(t.__texKey)
        t.__dfRow = nil
    end
    return false
end

local corners = {
    {"TOPLEFT", 6, -10, 0, -16}, {"TOPRIGHT", -6, -10, 0, -16},
    {"BOTTOMLEFT", 6, 0, 0, 6}, {"BOTTOMRIGHT", -6, 0, 0, 6},
}
local sectionEdges = {
    {"TOPLEFT","BOTTOMLEFT",0,-16,0,6,"left","w"},
    {"TOPRIGHT","BOTTOMRIGHT",0,-16,0,6,"right","w"},
    {"BOTTOMLEFT","BOTTOMRIGHT",6,0,-6,0,"bottom","h"},
}
local function section(f, r)
    if r.sectionBuilt then
        for _,t in pairs(r.art) do t:Show() end
        return
    end
    for _,line in ipairs(sectionEdges) do
        local t = part(f,r,line[7],"BORDER",2)
        t:SetPoint(line[1],f,line[1],line[3],line[4])
        t:SetPoint(line[2],f,line[2],line[5],line[6])
        S.RegisterStrip(t,line[8])
        paint(t,nil,edge)
    end
    local start = part(f,r,"start","BORDER",2)
    start:SetPoint("LEFT",f,"TOPLEFT",6,-10)
    start:SetPoint("RIGHT",r.legend,"TOPLEFT",-7,-7)
    local finish = part(f,r,"finish","BORDER",2)
    finish:SetPoint("LEFT",r.legend,"TOPRIGHT",7,-7)
    finish:SetPoint("RIGHT",f,"TOPRIGHT",-6,-10)
    for _,t in ipairs({start, finish}) do
        S.RegisterStrip(t,"h")
        paint(t,nil,edge)
    end
    for i, pos in ipairs(corners) do
        local cut = f:CreateLine(nil,"BORDER",nil,2)
        cut:SetStartPoint(pos[1],f,pos[2],pos[3])
        cut:SetEndPoint(pos[1],f,pos[4],pos[5])
        S.RegisterStrip(cut,"line")
        cut:SetColorTexture(_G.DF_NS.VisualComp.RGB(edge[1],edge[2],edge[3],1))
        r.art["cut"..i] = cut
    end
    r.sectionBuilt = true
end

local function window(f, r)
    local ground = fill(f, r, "body", "BACKGROUND", -6)
    if not r.ground then
        ground:SetColorTexture(0,0,0,1)
        r.ground = ground
        if ns.hui.IsMainUIFrame(f) then
            ns.hui.RegisterMainAlphaMultiplier(f, function(k) ground:SetAlpha(math.min(1, 0.96 * k)) end)
        else ground:SetAlpha(0.96) end
    end
    if r.metal == nil then
        r.metal = false
        if NineSliceUtil and NineSliceUtil.ApplyLayoutByName and hasAtlas("UI-Frame-Metal-CornerTopLeft") then
            local anchor = CreateFrame("Frame", nil, f)
            anchor.layoutType = "ButtonFrameTemplateNoPortrait"
            anchor:SetAllPoints(f)
            anchor:EnableMouse(false)
            anchor.GetNineSlicePiece = function(self, key)
                local t = part(f, r, "metal"..key, "OVERLAY", 0)
                self[key] = t
                return t
            end
            r.metal = pcall(NineSliceUtil.ApplyLayoutByName, anchor, anchor.layoutType)
            if r.metal then
                local pieces = 0
                for key,t in pairs(r.art) do
                    if key:sub(1,5) == "metal" and key ~= "metalCenter" and t:GetAtlas() then
                        pieces = pieces + 1
                    end
                end
                r.metal = pieces == 8
            end
        end
    end
    local light = part(f,r,"light","BACKGROUND",-5)
    if not light.__dfPositioned then
        light:SetPoint("TOPLEFT",f,"TOPLEFT",4,-19)
        light:SetPoint("TOPRIGHT",f,"TOPRIGHT",-4,-19)
        light:SetHeight(f == ns.MainFrame and 43 or 76)
        light:SetColorTexture(1,1,1,1)
        light:SetGradient("VERTICAL",CreateColor(_G.DF_NS.VisualComp.RGB(0.12,0.06,0,0)),CreateColor(_G.DF_NS.VisualComp.RGB(0.32,0.20,0.06,0.36)))
        light.__dfPositioned = true
    end
    if not r.metal then
        local band = part(f, r, "band", "BACKGROUND", -5)
        band:SetPoint("TOPLEFT", f, "TOPLEFT")
        band:SetPoint("TOPRIGHT", f, "TOPRIGHT")
        band:SetHeight(22)
        paint(band, nil, {0.12,0.074,0.034})
        outline(f, r, edge)
    end
    for key, t in pairs(r.art) do
        if key:sub(1,5) == "metal" then t:SetShown(r.metal and key ~= "metalCenter") end
    end
end

local slimInfo
local function slimAtlas()
    if slimInfo ~= nil then return slimInfo end
    slimInfo = false
    local CT = _G.C_Texture
    if not (CT and CT.GetAtlasInfo) then return slimInfo end
    local ok, info = pcall(CT.GetAtlasInfo, "UI-HUD-ActionBar-Frame")
    if not (ok and type(info) == "table" and info.file and (info.width or 0) > 0 and (info.height or 0) > 0) then return slimInfo end
    local ml, mt, mr, mb = 16, 20, 16, 20
    local sd, raw = info.sliceData, info.rawSize
    if type(sd) == "table" and type(raw) == "table" and (raw.x or 0) > 0 then
        local k = info.width / raw.x
        ml = (sd.marginLeft or 32) * k
        mr = (sd.marginRight or 32) * k
        mt = (sd.marginTop or 40) * k
        mb = (sd.marginBottom or 40) * k
    end
    slimInfo = { info.file, info.leftTexCoord or 0, info.rightTexCoord or 1, info.topTexCoord or 0, info.bottomTexCoord or 1, info.width, info.height, ml, mt, mr, mb }
    return slimInfo
end

local function slimFrame(f, r, key, scale, out, noCentre)
    local info = slimAtlas()
    if not info then return false end
    local file, l, rr, tp, bo, w, h, ml, mt, mr, mb = unpack(info)
    scale = scale or 1
    out = out or 3
    local us = { { 0, ml / w }, { ml / w, 1 - mr / w }, { 1 - mr / w, 1 } }
    local vs = { { 0, mt / h }, { mt / h, 1 - mb / h }, { 1 - mb / h, 1 } }
    ml, mt, mr, mb = ml * scale, mt * scale, mr * scale, mb * scale
    local du, dv = rr - l, bo - tp
    local x0, y0, x1, y1 = -out, out, out, -out
    local L = { { "LEFT", x0 }, { "LEFT", x0 + ml }, { "RIGHT", x1 - mr } }
    local Rt = { { "LEFT", x0 + ml }, { "RIGHT", x1 - mr }, { "RIGHT", x1 } }
    local T = { { "TOP", y0 }, { "TOP", y0 - mt }, { "BOTTOM", y1 + mb } }
    local B = { { "TOP", y0 - mt }, { "BOTTOM", y1 + mb }, { "BOTTOM", y1 } }
    local sig = string.format("%.3f:%.3f", scale, out)
    local rebuild = r[key .. "Sig"] ~= sig
    for row = 1, 3 do
        for col = 1, 3 do
            local i = (row - 1) * 3 + col
            local t = part(f, r, key .. i, "BORDER", 1)
            if i == 5 and noCentre then
                t:Hide()
            else
                if rebuild then
                    t:SetTexture(file)
                    t:SetTexCoord(l + du * us[col][1], l + du * us[col][2], tp + dv * vs[row][1], tp + dv * vs[row][2])
                    t:SetBlendMode("BLEND")
                    t:ClearAllPoints()
                    t:SetPoint("TOPLEFT", f, T[row][1] .. L[col][1], L[col][2], T[row][2])
                    t:SetPoint("BOTTOMRIGHT", f, B[row][1] .. Rt[col][1], Rt[col][2], B[row][2])
                end
                t:Show()
            end
        end
    end
    r[key .. "Sig"] = sig
    return true
end

local function hudGround(f, r, key)
    local ground = part(f, r, key, "BACKGROUND", -6)
    if not r[key] then
        r[key] = true
        ground:SetPoint("TOPLEFT", f, "TOPLEFT", 3, -3)
        ground:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -3, 3)
        ground:SetColorTexture(0, 0, 0, 1)
        if ns.hui and ns.hui.IsMainUIFrame and ns.hui.IsMainUIFrame(f) and ns.hui.RegisterMainAlphaMultiplier then
            ns.hui.RegisterMainAlphaMultiplier(f, function(k) ground:SetAlpha(math.min(1, 0.96 * k)) end)
        else
            ground:SetAlpha(0.96)
        end
    end
    return ground
end

local function hudLines(f, r, color, show)
    outline(f, r, color)
    for i = 1, 4 do
        local t = r.art["line" .. i]
        if t then t:SetShown(show and true or false) end
    end
end

local function hudWindow(f, r)
    hudGround(f, r, "hudBody")
    if not slimFrame(f, r, "hud", 1, 3, true) then
        for i = 1, 9 do
            local t = r.art["hud" .. i]
            if t then t:Hide() end
        end
        hudLines(f, r, edge, true)
        return
    end
    hudLines(f, r, edge, false)
end

local function searchField(f, r, hud)
    if hasAtlas("common-search-border-left") and hasAtlas("common-search-border-middle")
        and hasAtlas("common-search-border-right") then
        local l = part(f, r, "searchL", "BACKGROUND", 6)
        local m = part(f, r, "searchM", "BACKGROUND", 6)
        local rr = part(f, r, "searchR", "BACKGROUND", 6)
        if not r.searchBuilt then
            r.searchBuilt = true
            l:ClearAllPoints()
            l:SetPoint("TOPLEFT", f, "TOPLEFT")
            l:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT")
            l:SetWidth(8)
            rr:ClearAllPoints()
            rr:SetPoint("TOPRIGHT", f, "TOPRIGHT")
            rr:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT")
            rr:SetWidth(8)
            m:ClearAllPoints()
            m:SetPoint("TOPLEFT", l, "TOPRIGHT")
            m:SetPoint("BOTTOMRIGHT", rr, "BOTTOMLEFT")
        end
        paint(l, "common-search-border-left", edge)
        paint(m, "common-search-border-middle", dark)
        paint(rr, "common-search-border-right", edge)
        if r.art.field then r.art.field:Hide() end
        if hud then
            if r.art.hudSBody then r.art.hudSBody:Hide() end
            for i = 1, 9 do
                if r.art["hudS" .. i] then r.art["hudS" .. i]:Hide() end
            end
        end
        for i = 1, 4 do
            if r.art["line" .. i] then r.art["line" .. i]:Hide() end
        end
        return
    end
    if hud then
        local h = (f.GetHeight and f:GetHeight()) or 32
        local scale = math.max(0.25, math.min(1, (h - 4) / 40))
        hudGround(f, r, "hudSBody")
        local accent = (ns.hui and ns.hui.ACCENT) or gold
        if not slimFrame(f, r, "hudS", scale, 3, true) then
            for i = 1, 9 do
                local t = r.art["hudS" .. i]
                if t then t:Hide() end
            end
            hudLines(f, r, r.focus and accent or edge, true)
            return
        end
        for i = 1, 9 do
            local t = r.art["hudS" .. i]
            if t then
                if r.focus then t:SetVertexColor(_G.DF_NS.VisualComp.RGB(1, 0.88, 0.42)) else t:SetVertexColor(1, 1, 1) end
            end
        end
        hudLines(f, r, accent, false)
        return
    end
    paint(fill(f, r, "field"), nil, dark, 0.98)
    outline(f, r, r.focus and gold or edge)
end

local function split(f, r, left, middle, right, width, vertical, inset, alpha)
    local a,b,c = part(f,r,"a"), part(f,r,"b"), part(f,r,"c")
    if not r.split or r.inset ~= inset then
        r.inset = inset
        if vertical then
            a:SetPoint("TOPLEFT", f, "TOPLEFT"); a:SetPoint("TOPRIGHT", f, "TOPRIGHT")
            c:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT"); c:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT")
            a:SetHeight(width); c:SetHeight(width)
            b:SetPoint("TOPLEFT", a, "BOTTOMLEFT"); b:SetPoint("BOTTOMRIGHT", c, "TOPRIGHT")
        else
            a:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -(inset or 0))
            a:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT")
            c:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -(inset or 0))
            c:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT")
            a:SetWidth(width); c:SetWidth(width)
            b:SetPoint("TOPLEFT", a, "TOPRIGHT"); b:SetPoint("BOTTOMRIGHT", c, "BOTTOMLEFT")
        end
        r.split = true
    end
    paint(a,left,edge,alpha); paint(b,middle,dark,alpha); paint(c,right,edge,alpha)
end

local function thumbPiece(t,name,suffix)
    local state = name..suffix
    paint(t,hasAtlas(state) and state or name,suffix == "" and sand or gold)
end
local function scroll(f,r)
    local thumb = r.thumb
    if not r.trackBuilt then
        split(f,r,"minimal-scrollbar-track-top","!minimal-scrollbar-track-middle",
            "minimal-scrollbar-track-bottom",4,true)
        if thumb then
            local obj = thumb.CreateTexture and thumb or f
            local t = part(obj,r,"knob","ARTWORK",2)
            t:SetPoint("TOPLEFT",thumb,"TOPLEFT",0,-4)
            t:SetPoint("BOTTOMRIGHT",thumb,"BOTTOMRIGHT",0,4)
            for _,endPt in ipairs({"TOP","BOTTOM"}) do
                local cap = part(obj,r,endPt,"ARTWORK",3)
                cap:SetPoint(endPt.."LEFT",thumb,endPt.."LEFT")
                cap:SetPoint(endPt.."RIGHT",thumb,endPt.."RIGHT")
                cap:SetHeight(4)
            end
        end
        r.trackBuilt = true
    elseif not r.art.a:IsShown() then
        for _,t in pairs(r.art) do t:Show() end
    end
    if not thumb then return end
    local suffix = r.down and "-down" or r.over and "-over" or ""
    if suffix == r.thumbState then return end
    r.thumbState = suffix
    thumbPiece(r.art.knob,"minimal-scrollbar-small-thumb-middle",suffix)
    thumbPiece(r.art.TOP,"minimal-scrollbar-small-thumb-top",suffix)
    thumbPiece(r.art.BOTTOM,"minimal-scrollbar-small-thumb-bottom",suffix)
end

local function check(f, r)
    local size = math.min(24, f:GetHeight())
    if size < 8 then size = 19 end
    local box = part(r.host, r, "box", "BORDER")
    box:SetPoint("CENTER", f, "CENTER")
    box:SetSize(size,size)
    paint(box, "checkbox-minimal", edge)
    local tick = part(r.host, r, "tick", "ARTWORK")
    tick:SetAllPoints(box)
    if hasAtlas("checkmark-minimal") then paint(tick, "checkmark-minimal", gold)
    else tick:SetTexture("Interface/Buttons/UI-CheckBox-Check") end
    tick:SetShown(f:GetChecked() and true or false)
    local a = f:IsEnabled() and 1 or 0.46
    box:SetAlpha(a)
    tick:SetAlpha(a)
end

local function slider(f,r)
    split(f, r, "Minimal_SliderBar_Left", "_Minimal_SliderBar_Middle", "Minimal_SliderBar_Right", 8)
    if r.thumb then
        local t = part(f,r,"knob","OVERLAY")
        t:SetAllPoints(r.thumb)
        paint(t,"Minimal_SliderBar_Button",gold)
    end
end

local function progress(f,r)
    local small = f:GetHeight() < 9
    paint(fill(f,r,"bar","BACKGROUND",2), "Legacy-Progressbar-BG",dark)
    if not small and hasAtlas("Legacy-Progressbar-Frame") then
        paint(fill(f,r,"rim","ARTWORK",6,2), "Legacy-Progressbar-Frame",edge)
    else
        outline(f, r, edge, 1)
    end
end

local function tint(fs, rgb)
    fs:SetTextColor(_G.DF_NS.VisualComp.RGB(rgb[1], rgb[2], rgb[3]))
end

local function rowGlow(f,r,selected,over)
    local art = r.art
    if selected then
        local t = fill(f,r,"chosen","BACKGROUND",5)
        paint(t,"Options_List_Active",gold,hasAtlas("Options_List_Active") and 1 or 0.16)
    elseif art.chosen then art.chosen:Hide() end
    if over then
        local t = fill(f,r,"hot","BACKGROUND",6)
        paint(t,"Options_List_Hover",gold,hasAtlas("Options_List_Hover") and 0.87 or 0.11)
    elseif art.hot then art.hot:Hide() end
end

local legacyPanel
local wardrobeCard
local WARDROBE_CARD = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\DFWardrobeCard.tga"
local wardrobeKeys = { "wbTL", "wbTC", "wbTR", "wbML", "wbMR", "wbBL", "wbBC", "wbBR", "wbC" }
local wardrobeGlowKeys = { "wbHLTL", "wbHLTC", "wbHLTR", "wbHLML", "wbHLMR", "wbHLBL", "wbHLBC", "wbHLBR" }

local function card(f,r)
    if r.legacyRow then
        for _,t in pairs(r.art) do t:Hide() end
        local bg = fill(f,r,"base","BACKGROUND",0)
        bg:ClearAllPoints()
        bg:SetAllPoints(f)
        if r.legacyRow == "header" then
            paint(bg,"common-button-list-collapseExpand",dark,1)
            bg:SetVertexColor(1,1,1,1)
            if r.state == "hover" or r.over then
                local hot = fill(f,r,"hot","BACKGROUND",6)
                hot:ClearAllPoints()
                hot:SetAllPoints(f)
                paint(hot,"common-button-list-collapseExpand",gold,0.4)
                hot:SetVertexColor(1,1,1,1)
                hot:SetBlendMode("ADD")
            elseif r.art.hot then
                r.art.hot:Hide()
            end
        else
            local atlas = (r.legacySelected or r.state == "hover" or r.over)
                and "Legacy-Challenge-Left-Sub-Tab-selected" or "Legacy-Challenge-Left-Sub-Tab"
            paint(bg,atlas,dark,1)
            bg:SetVertexColor(1,1,1,1)
            if r.art.hot then r.art.hot:Hide() end
        end
        return
    end
    if r.state == "flat" then
        for _,t in pairs(r.art) do t:Hide() end
        return
    end
    local selected = r.selected
    if selected == nil then selected = f.__sel end
    local over = r.state == "hover" or r.over
    local bg = r.art.base
    local solid = not r.small and (r.large or r.plain or f:GetHeight() > 42)
    if not bg or r.solid ~= solid then
        r.solid = solid
        local first = not bg
        bg = fill(f,r,"base","BACKGROUND",0)
        local atlas
        if not solid then
            atlas = hasAtlas("common-button-list-small") and "common-button-list-small" or "common-button-list-mid2"
        end
        paint(bg,atlas,dark,solid and 0.94 or 0.88)
        if first then
            ns.hui.RegisterMainAlphaSurface(f,{bg})
        else
            bg.__huiMainBaseA = bg:GetAlpha()
            bg:SetAlpha(bg.__huiMainBaseA * ns.hui.GetMainAlpha() / 0.95)
        end
        if bg.__dfAtlas and r.art.line1 then
            for i=1,4 do r.art["line"..i]:Hide() end
        end
    else
        bg:Show()
    end
    if r.chamfer then
        if not legacyPanel(f,r,selected) then chamferOutline(f,r,selected and gold or edge,r.chamfer) end
    elseif r.wardrobe then
        if not wardrobeCard(f,r,over) then
            for _, key in ipairs(wardrobeKeys) do
                local tex = r.art[key]
                if tex then tex:Hide() end
            end
            for _, key in ipairs(wardrobeGlowKeys) do
                local tex = r.art[key]
                if tex then tex:Hide() end
            end
            if not bg.__dfAtlas then outline(f,r,selected and gold or edge) end
        elseif r.wardrobeEdge then
            chamferOutline(f,r,selected and gold or edge,r.wardrobeEdge)
        end
    elseif not bg.__dfAtlas then outline(f,r,selected and gold or edge) end
    local own = f.__huiRowSelTex
    rowGlow(f,r,selected and not (own and own:IsShown()),over and not selected)
end

local function sideRow(f,r)
    local chosen = r.selected
    if chosen == nil then chosen = f.__huiSelected end
    local hot = (r.over or f.__huiHover) and not (type(f.spec)=="table" and f.spec.dead)
    local art = r.art
    if chosen then
        local t = fill(f,r,"chosen","BACKGROUND",4)
        if not t.__dfFade then
            t:SetColorTexture(1,1,1,1)
            t:SetGradient("HORIZONTAL",createColor(0.94,0.63,0.03,0.29),createColor(0.70,0.42,0,0.03))
            t.__dfFade = true
        end
        local marker = part(f,r,"marker","BORDER",3)
        if not marker.__dfPositioned then
            marker:SetPoint("TOPLEFT",f,"TOPLEFT",0,-2)
            marker:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",0,2)
            S.RegisterStrip(marker,"w")
            paint(marker,nil,gold)
            marker.__dfPositioned = true
        end
    elseif art.chosen then
        art.chosen:Hide()
        art.marker:Hide()
    end
    if hot then
        local t = fill(f,r,"hot","BACKGROUND",5)
        paint(t,nil,gold,(r.down or f.__huiPress) and 0.19 or 0.10)
    elseif art.hot then art.hot:Hide() end
end

local legacyFrame
local LEGACY_BORDER, LEGACY_OUT, LEGACY_SRC

local function poster(f,r)
    if f.plate then
        local shade = fill(f,r,"shade","ARTWORK",-1)
        if not shade.__dfFade then
            shade:SetColorTexture(1,1,1,1)
            shade:SetGradient("HORIZONTAL",createColor(0,0,0,0.56),createColor(0,0,0,0.02))
            shade.__dfFade = true
        end
    end
    local legacy = r.legacyCard and legacyFrame(f,r) or false
    if legacy then
        for i = 1, 4 do
            local line = r.art["line"..i]
            if line then line:Hide() end
        end
    else
        outline(f,r,(f.__hovOn or f.__hereOn) and gold or edge)
    end
    if f.name then styleText(r,f.name) end
    local selName = "Legacy-Challenge-Cards-Selected"
    local sel = legacy and hasAtlas(selName)
    if sel and (f.__hovOn or f.__hereOn) then
        local s = fill(f,r,"legacySel","OVERLAY",7,LEGACY_OUT)
        paint(s,selName,gold,1)
    elseif r.art.legacySel then
        r.art.legacySel:Hide()
    end
    if f.__hovOn and not sel then
        local t = fill(f,r,"shine","ARTWORK",5)
        paint(t,"common-button-list-small-hover",gold,hasAtlas("common-button-list-small-hover") and 0.5 or 0.09)
    elseif r.art.shine then r.art.shine:Hide() end
end

local legacyAtlases = {}
LEGACY_BORDER = 4
LEGACY_OUT = 2
LEGACY_SRC = 12

local function legacyAtlasInfo(name)
    local cached = legacyAtlases[name]
    if cached ~= nil then
        if cached == false then return nil end
        return cached
    end
    local CT = _G.C_Texture
    if not (CT and CT.GetAtlasInfo) then
        legacyAtlases[name] = false
        return nil
    end
    local ok, info = pcall(CT.GetAtlasInfo, name)
    if not (ok and type(info) == "table" and info.file
        and (info.width or 0) > 0 and (info.height or 0) > 0
        and type(info.leftTexCoord) == "number" and type(info.rightTexCoord) == "number"
        and type(info.topTexCoord) == "number" and type(info.bottomTexCoord) == "number") then
        legacyAtlases[name] = false
        return nil
    end
    cached = { info = info }
    legacyAtlases[name] = cached
    return cached
end

local function legacyCrop(t, info, sx0, sy0, sx1, sy1)
    local aw, ah = info.width, info.height
    local u0 = info.leftTexCoord + (sx0 / aw) * (info.rightTexCoord - info.leftTexCoord)
    local u1 = info.leftTexCoord + (sx1 / aw) * (info.rightTexCoord - info.leftTexCoord)
    local v0 = info.topTexCoord + (sy0 / ah) * (info.bottomTexCoord - info.topTexCoord)
    local v1 = info.topTexCoord + (sy1 / ah) * (info.bottomTexCoord - info.topTexCoord)
    t:SetTexture(info.file)
    t:SetTexCoord(u0, u1, v0, v1)
    t:Show()
end

wardrobeCard = function(f, r, over)
    for i = 1, 4 do
        local oldLine = r.art["line"..i]
        if oldLine then oldLine:Hide() end
        local oldCut = r.art["cut"..i]
        if oldCut then oldCut:Hide() end
    end
    local w, h = f:GetWidth() or 0, f:GetHeight() or 0
    local c = math.min(30, w / 2)
    if not r.wardrobeSizeHooked then
        r.wardrobeSizeHooked = true
        if f.HookScript then
            f:HookScript("OnSizeChanged", function(self)
                if active then S.Refresh(self) end
            end)
        end
    end
    if w < 20 or h < 20 then
        for _, key in ipairs(wardrobeKeys) do
            local tex = r.art[key]
            if tex then tex:Hide() end
        end
        return false
    end
    local ch = math.min(c, h / 2)
    local SX0, SY0, SX1, SY1 = 6, 3, 90, 113
    local IW, IH = SX1 - SX0, SY1 - SY0
    local TW, TH = 96, 122
    local M = 30
    local function piece(key, x, y, pw, ph, sx, sy, sw, sh)
        local t = r.art[key]
        if pw <= 0 or ph <= 0 or sw <= 0 or sh <= 0 then
            if t then t:Hide() end
            return
        end
        t = part(f, r, key, "BACKGROUND", 1)
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", f, "TOPLEFT", x, y)
        t:SetSize(pw, ph)
        t:SetTexture(WARDROBE_CARD)
        t:SetTexCoord(sx / TW, (sx + sw) / TW, sy / TH, (sy + sh) / TH)
        t:SetVertexColor(1, 1, 1, 1)
    end
    piece("wbTL", 0, 0, c, ch, SX0, SY0, M, M)
    piece("wbTR", w - c, 0, c, ch, SX1 - M, SY0, M, M)
    piece("wbBL", 0, ch - h, c, ch, SX0, SY1 - M, M, M)
    piece("wbBR", w - c, ch - h, c, ch, SX1 - M, SY1 - M, M, M)
    piece("wbTC", c, 0, w - 2 * c, ch, SX0 + M, SY0, IW - 2 * M, M)
    piece("wbBC", c, ch - h, w - 2 * c, ch, SX0 + M, SY1 - M, IW - 2 * M, M)
    piece("wbML", 0, -ch, c, h - 2 * ch, SX0, SY0 + M, M, IH - 2 * M)
    piece("wbMR", w - c, -ch, c, h - 2 * ch, SX1 - M, SY0 + M, M, IH - 2 * M)
    piece("wbC", c, -ch, w - 2 * c, h - 2 * ch, SX0 + M, SY0 + M, IW - 2 * M, IH - 2 * M)
    if r.art.base then r.art.base:Hide() end
    if ns.hui and ns.hui.RegisterMainAlphaSurface then
        local fresh
        for _, key in ipairs(wardrobeKeys) do
            local t = r.art[key]
            if t and not t.__dfWardrobeAlpha then
                t.__dfWardrobeAlpha = true
                fresh = fresh or {}
                fresh[#fresh + 1] = t
            end
        end
        if fresh then ns.hui.RegisterMainAlphaSurface(f, fresh) end
    end
    local glow = over and legacyAtlasInfo("transmog-wardrobe-border-highlighted") or nil
    local HC = 20
    if glow and w >= 20 and h >= 20 then
        local gc = math.min(HC, w / 2)
        local gch = math.min(HC, h / 2)
        local ginfo = glow.info
        local function glowPiece(key, x, y, pw, ph, sx, sy, sw, sh)
            local t = r.art[key]
            if pw <= 0 or ph <= 0 or sw <= 0 or sh <= 0 then
                if t then t:Hide() end
                return
            end
            t = part(f, r, key, "ARTWORK", 4)
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", f, "TOPLEFT", x, y)
            t:SetSize(pw, ph)
            legacyCrop(t, ginfo, sx, sy, sx + sw, sy + sh)
            t:SetDesaturated(true)
            t:SetBlendMode("ADD")
            t:SetVertexColor(_G.DF_NS.VisualComp.RGB(gold[1], gold[2], gold[3], 1))
        end
        local GAW, GAH = ginfo.width, ginfo.height
        glowPiece("wbHLTL", 0, 0, gc, gch, 0, 0, HC, HC)
        glowPiece("wbHLTR", w - gc, 0, gc, gch, GAW - HC, 0, HC, HC)
        glowPiece("wbHLBL", 0, gch - h, gc, gch, 0, GAH - HC, HC, HC)
        glowPiece("wbHLBR", w - gc, gch - h, gc, gch, GAW - HC, GAH - HC, HC, HC)
        glowPiece("wbHLTC", gc, 0, w - 2 * gc, gch, HC, 0, GAW - 2 * HC, HC)
        glowPiece("wbHLBC", gc, gch - h, w - 2 * gc, gch, HC, GAH - HC, GAW - 2 * HC, HC)
        glowPiece("wbHLML", 0, -gch, gc, h - 2 * gch, 0, HC, HC, GAH - 2 * HC)
        glowPiece("wbHLMR", w - gc, -gch, gc, h - 2 * gch, GAW - HC, HC, HC, GAH - 2 * HC)
    else
        for _, key in ipairs(wardrobeGlowKeys) do
            local tex = r.art[key]
            if tex then tex:Hide() end
        end
    end
    return true
end

legacyPanel = function(f,r,selected)
    local cache = legacyAtlasInfo("Legacy-Tree-Frame-background")
    if not cache then return false end
    for i = 1, 4 do
        local oldLine = r.art["line"..i]
        if oldLine then oldLine:Hide() end
        local oldCut = r.art["cut"..i]
        if oldCut then oldCut:Hide() end
    end
    local info = cache.info
    local w, h = f:GetWidth() or 0, f:GetHeight() or 0
    local c = math.floor(math.min(w, h) / 2.2)
    if c > 20 then c = 20 end
    if c < 2 then c = 2 end
    local SX0, SY0, SX1, SY1 = 121, 60, 810, 507
    local M = 26
    local tl = part(f,r,"legacyBgTL","BORDER",2)
    tl:ClearAllPoints()
    tl:SetPoint("TOPLEFT",f,"TOPLEFT",0,0)
    tl:SetSize(c,c)
    legacyCrop(tl,info,SX0,SY0,SX0+M,SY0+M)
    local tr = part(f,r,"legacyBgTR","BORDER",2)
    tr:ClearAllPoints()
    tr:SetPoint("TOPRIGHT",f,"TOPRIGHT",0,0)
    tr:SetSize(c,c)
    legacyCrop(tr,info,SX1-M,SY0,SX1,SY0+M)
    local bl = part(f,r,"legacyBgBL","BORDER",2)
    bl:ClearAllPoints()
    bl:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",0,0)
    bl:SetSize(c,c)
    legacyCrop(bl,info,SX0,SY1-M,SX0+M,SY1)
    local br = part(f,r,"legacyBgBR","BORDER",2)
    br:ClearAllPoints()
    br:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",0,0)
    br:SetSize(c,c)
    legacyCrop(br,info,SX1-M,SY1-M,SX1,SY1)
    local top = part(f,r,"legacyBgTop","BORDER",1)
    top:ClearAllPoints()
    top:SetPoint("TOPLEFT",f,"TOPLEFT",c,0)
    top:SetPoint("TOPRIGHT",f,"TOPRIGHT",-c,0)
    top:SetHeight(c)
    legacyCrop(top,info,SX0+M,SY0,SX1-M,SY0+M)
    local bottom = part(f,r,"legacyBgBottom","BORDER",1)
    bottom:ClearAllPoints()
    bottom:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",c,0)
    bottom:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-c,0)
    bottom:SetHeight(c)
    legacyCrop(bottom,info,SX0+M,SY1-M,SX1-M,SY1)
    local left = part(f,r,"legacyBgLeft","BORDER",1)
    left:ClearAllPoints()
    left:SetPoint("TOPLEFT",f,"TOPLEFT",0,-c)
    left:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",0,c)
    left:SetWidth(c)
    legacyCrop(left,info,SX0,SY0+M,SX0+M,SY1-M)
    local right = part(f,r,"legacyBgRight","BORDER",1)
    right:ClearAllPoints()
    right:SetPoint("TOPRIGHT",f,"TOPRIGHT",0,-c)
    right:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",0,c)
    right:SetWidth(c)
    legacyCrop(right,info,SX1-M,SY0+M,SX1,SY1-M)
    local center = part(f,r,"legacyBgCenter","BORDER",1)
    center:ClearAllPoints()
    center:SetPoint("TOPLEFT",f,"TOPLEFT",c,-c)
    center:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-c,c)
    legacyCrop(center,info,SX0+M,SY0+M,SX1-M,SY1-M)
    if not r.legacySizeHooked then
        r.legacySizeHooked = true
        if f.HookScript then
            f:HookScript("OnSizeChanged", function(self)
                if active then S.Refresh(self) end
            end)
        end
    end
    return true
end

legacyFrame = function(f,r)
    local name = f.__upcoming and "Legacy-Challenge-Cards-Disable" or "Legacy-Challenge-Cards"
    local cache = legacyAtlasInfo(name)
    if not cache then return false end
    local info = cache.info
    local aw, ah = info.width, info.height
    local b, s, out = LEGACY_BORDER, LEGACY_SRC, LEGACY_OUT
    local tl = part(f,r,"legacyTL","ARTWORK",4)
    tl:ClearAllPoints()
    tl:SetPoint("TOPLEFT",f,"TOPLEFT",-out,out)
    tl:SetSize(b,b)
    legacyCrop(tl,info,0,0,s,s)
    local tr = part(f,r,"legacyTR","ARTWORK",4)
    tr:ClearAllPoints()
    tr:SetPoint("TOPRIGHT",f,"TOPRIGHT",out,out)
    tr:SetSize(b,b)
    legacyCrop(tr,info,aw-s,0,aw,s)
    local bl = part(f,r,"legacyBL","ARTWORK",4)
    bl:ClearAllPoints()
    bl:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",-out,-out)
    bl:SetSize(b,b)
    legacyCrop(bl,info,0,ah-s,s,ah)
    local br = part(f,r,"legacyBR","ARTWORK",4)
    br:ClearAllPoints()
    br:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",out,-out)
    br:SetSize(b,b)
    legacyCrop(br,info,aw-s,ah-s,aw,ah)
    local top = part(f,r,"legacyTop","ARTWORK",4)
    top:ClearAllPoints()
    top:SetPoint("TOPLEFT",f,"TOPLEFT",-out+b,out)
    top:SetPoint("TOPRIGHT",f,"TOPRIGHT",out-b,out)
    top:SetHeight(b)
    legacyCrop(top,info,s,0,aw-s,s)
    local bottom = part(f,r,"legacyBottom","ARTWORK",4)
    bottom:ClearAllPoints()
    bottom:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",-out+b,-out)
    bottom:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",out-b,-out)
    bottom:SetHeight(b)
    legacyCrop(bottom,info,s,ah-s,aw-s,ah)
    local left = part(f,r,"legacyLeft","ARTWORK",4)
    left:ClearAllPoints()
    left:SetPoint("TOPLEFT",f,"TOPLEFT",-out,out-b)
    left:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",-out,-out+b)
    left:SetWidth(b)
    legacyCrop(left,info,0,s,s,ah-s)
    local right = part(f,r,"legacyRight","ARTWORK",4)
    right:ClearAllPoints()
    right:SetPoint("TOPRIGHT",f,"TOPRIGHT",out,out-b)
    right:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",out,-out+b)
    right:SetWidth(b)
    legacyCrop(right,info,aw-s,s,aw,ah-s)
    return true
end

local function menu(f,r)
    paint(fill(f,r,"paper","BACKGROUND",-7),nil,dark)
    if hasAtlas("common-dropdown-bg") then
        local frame = part(f,r,"frame","BACKGROUND",-6)
        frame:SetPoint("TOPLEFT",f,"TOPLEFT",-10,3)
        frame:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",10,-3)
        paint(frame,"common-dropdown-bg",dark,0.94)
    else outline(f,r,edge) end
end

local function menuRow(f,r)
    rowGlow(f,r,r.selected,r.over)
    if r.caption then styleText(r,r.caption) end
    if r.check then
        local box = part(f,r,"box","ARTWORK",2)
        box:SetAllPoints(r.check)
        paint(box,"checkbox-minimal",edge)
        if r.checked or (r.multi and r.selected) then
            local tick = part(f,r,"tick","OVERLAY",3)
            tick:SetAllPoints(box)
            if hasAtlas("checkmark-minimal") then paint(tick,"checkmark-minimal",gold)
            else tick:SetTexture("Interface/Buttons/UI-CheckBox-Check") end
        elseif r.art.tick then r.art.tick:Hide() end
    end
end

local function dropdown(f,r,enabled,over,down,alpha)
    if r.legacyDropdown and hasAtlas("common-dropdown-b-button") then
        local t = fill(f,r,"field","BACKGROUND",6,4)
        paint(t,"common-dropdown-b-button",dark,alpha)
        t:SetVertexColor(1,1,1,alpha)
        if r.art.arrow then r.art.arrow:Hide() end
        return
    end
    local t = fill(f,r,"field","BACKGROUND",6,4)
    local state = not enabled and "common-dropdown-c-button-disabled"
        or down and "common-dropdown-c-button-pressed-1"
        or r.open and "common-dropdown-c-button-open"
        or over and "common-dropdown-c-button-hover-1"
    paint(t,state and hasAtlas(state) and state or "common-dropdown-c-button",
        (over or down or r.open) and edge or dark,alpha)
    if not hasAtlas("common-dropdown-c-button") then outline(f,r,over and gold or edge) end
    if r.caption then styleText(r,r.caption) end
    if r.showArrow then
        local arrow = part(f,r,"arrow","OVERLAY",2)
        if not arrow.__dfPositioned then
            arrow:SetSize(12,6)
            arrow:SetPoint("RIGHT",f,"RIGHT",-5,0)
            arrow.__dfPositioned = true
        end
        if hasAtlas("common-dropdown-c-button-hover-arrow") then
            paint(arrow,"common-dropdown-c-button-hover-arrow",gold,alpha)
        else
            arrow:SetTexture("Interface/ChatFrame/UI-ChatIcon-ScrollDown-Up")
        end
        arrow:SetAlpha((over or r.open) and alpha or alpha*0.8)
    elseif r.art.arrow then r.art.arrow:Hide() end
end

local function tabStrip(f,r,selected,over,alpha)
    local left = part(f,r,"a","BORDER",1)
    local top = part(f,r,"b","BORDER",1)
    local right = part(f,r,"c","BORDER",1)
    local y = selected and 0 or 3
    if r.inset ~= y then
        left:SetPoint("TOPLEFT",f,"TOPLEFT",0,-y)
        right:SetPoint("TOPRIGHT",f,"TOPRIGHT",0,-y)
        top:SetPoint("TOPLEFT",f,"TOPLEFT",0,-y)
        top:SetPoint("TOPRIGHT",f,"TOPRIGHT",0,-y)
        if not r.split then
            left:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT")
            right:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT")
            S.RegisterStrip(left,"w")
            S.RegisterStrip(right,"w")
            S.RegisterStrip(top,"h")
            r.split = true
        end
        r.inset = y
    end
    local color = selected and sand or over and gold or edge
    local a = alpha * (selected and 0.88 or 0.68)
    paint(left,nil,color,a)
    paint(right,nil,color,a)
    paint(top,nil,color,a)
    local body = part(f,r,"paper","BACKGROUND",3)
    if not body.__dfPositioned then
        body:SetPoint("TOPLEFT",left,"TOPLEFT")
        body:SetPoint("BOTTOMRIGHT",right,"BOTTOMRIGHT")
        body.__dfPositioned = true
    end
    paint(body,nil,dark,selected and 1 or 0.72)
end

local function talentStrip(f, r, selected, over, alpha)
    local prefix = selected and "uiframe-activetab-" or "uiframe-tab-"
    local center = selected and "_uiframe-activetab-center" or "_uiframe-tab-center"
    local height = TALENT_H
    local left = part(f, r, "tL", "BORDER", 1)
    local mid = part(f, r, "tM", "BORDER", 1)
    local right = part(f, r, "tR", "BORDER", 1)
    if not r.talentBuilt then
        left:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
        mid:SetPoint("LEFT", right, "RIGHT", 0, 0)
        mid:SetPoint("RIGHT", left, "LEFT", 0, 0)
        if mid.SetHorizTile then mid:SetHorizTile(true) end
        r.talentBuilt = true
    end
    right:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", -TALENT_OFFSET, 0)
    left:SetSize(TALENT_LEFT_W, height)
    right:SetSize(TALENT_RIGHT_W, height)
    mid:SetHeight(height)
    paint(left, prefix .. "left", edge, alpha)
    paint(mid, center, edge, alpha)
    paint(right, prefix .. "right", edge, alpha)
    left:SetRotation(math.pi)
    mid:SetRotation(math.pi)
    right:SetRotation(math.pi)
    local hotL = part(f, r, "tHL", "OVERLAY", 2)
    local hotM = part(f, r, "tHM", "OVERLAY", 2)
    local hotR = part(f, r, "tHR", "OVERLAY", 2)
    if not r.hotBuilt then
        hotL:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
        hotR:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", -TALENT_OFFSET, 0)
        hotM:SetPoint("LEFT", hotR, "RIGHT", 0, 0)
        hotM:SetPoint("RIGHT", hotL, "LEFT", 0, 0)
        hotL:SetBlendMode("ADD")
        hotM:SetBlendMode("ADD")
        hotR:SetBlendMode("ADD")
        if hotM.SetHorizTile then hotM:SetHorizTile(true) end
        r.hotBuilt = true
    end
    hotL:SetSize(TALENT_LEFT_W, height)
    hotR:SetSize(TALENT_RIGHT_W, height)
    hotM:SetHeight(height)
    if over then
        paint(hotL, "uiframe-tab-left", edge, alpha * 0.4)
        paint(hotM, "_uiframe-tab-center", edge, alpha * 0.4)
        paint(hotR, "uiframe-tab-right", edge, alpha * 0.4)
        hotL:SetRotation(math.pi)
        hotM:SetRotation(math.pi)
        hotR:SetRotation(math.pi)
    else
        hotL:Hide()
        hotM:Hide()
        hotR:Hide()
    end
end

local function paintControl(f,r)
    local role = r.role
    if role == "title" or role == "label" or role == "legend" or role == "rowLabel" then
        if not r.color then r.color = {f:GetTextColor()} end
        styleText(r,f,r.size)
        if role == "legend" then f:SetPoint("TOPLEFT",f:GetParent(),"TOPLEFT",21,-3) end
        tint(f, role == "legend" and white or role == "label" and sand or gold)
    elseif role == "window" then window(f,r)
    elseif role == "hudWindow" then hudWindow(f,r)
    elseif role == "hudSearch" then searchField(f,r,true)
    elseif role == "panel" then
        if r.chamfer then
            if not legacyPanel(f,r,r.selected) then chamferOutline(f,r,r.selected and gold or edge,r.chamfer) end
        else outline(f,r,r.selected and gold or edge) end
    elseif role == "card" then card(f,r)
    elseif role == "sideRow" then sideRow(f,r)
    elseif role == "listRow" then rowGlow(f,r,r.selected,r.over)
    elseif role == "poster" then poster(f,r)
    elseif role == "menu" then menu(f,r)
    elseif role == "menuRow" then menuRow(f,r)
    elseif role == "section" then section(f,r)
    elseif role == "divider" then
        local rule = part(f,r,"rule","BACKGROUND",0)
        if not rule.__dfPositioned then
            rule:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",-r.extend,0)
            rule:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",r.extend,0)
            S.RegisterStrip(rule,"h")
            rule.__dfPositioned = true
        end
        paint(rule,"Options_HorizontalDivider",edge,0.90)
    elseif role == "check" then check(f,r)
    elseif role == "slider" then slider(f,r)
    elseif role == "scroll" then scroll(f,r)
    elseif role == "progress" then progress(f,r)
    elseif role == "search" then searchField(f,r)
    elseif role == "nav" then
        local t = fill(f,r,"nav")
        if r.selected or r.over then
            local name = r.selected and "Options_List_Active" or "Options_List_Hover"
            paint(t, name, gold, hasAtlas(name) and 1 or (r.selected and 0.24 or 0.12))
        else t:Hide() end
        if r.caption then
            styleText(r,r.caption,14)
            tint(r.caption,(r.selected or r.over) and white or gold)
            local marker = part(f,r,"marker","BORDER",4)
            if not marker.__dfPositioned then
                marker:SetPoint("TOPLEFT",f,"TOPLEFT",3,-4)
                marker:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",3,4)
                S.RegisterStrip(marker,"w")
                paint(marker,nil,gold)
                marker.__dfPositioned = true
            end
            marker:SetShown(r.selected or false)
        end
    elseif role == "icon" then
        local state = f.__huiPress and "pressed" or f.__huiHover and "hover" or "normal"
        local name = "common-button-tertiary-square-"..state
        paint(fill(f,r,"iconPlate","BACKGROUND",4),name,edge,state=="normal" and 0.74 or 1)
    elseif role == "close" then
        local t = fill(f,r,"exit","OVERLAY",6)
        if hasAtlas("RedButton-Exit") then
            paint(t, r.down and "RedButton-exit-pressed" or "RedButton-Exit",edge)
        else
            t:SetTexture("Interface/Buttons/UI-Panel-MinimizeButton-Up")
        end
        local hot = fill(f,r,"shine","OVERLAY",7)
        paint(hot,"RedButton-Highlight",gold,0.4)
        hot:SetShown(r.over and not r.down)
    else
        local selected = r.selected
        if selected == nil then selected = f.__huiSelected end
        local over = r.over or f.__huiHover
        local down = r.down or f.__huiPress
        local enabled = not f.IsEnabled or f:IsEnabled()
        local alpha = not enabled and 0.5 or (down and 0.72 or 1)
        local tab = role == "tab" or (role == "button" and f.__huiKind == "tab")
        if tab then
            if r.tabRow then
                if r.talent then
                    talentStrip(f, r, selected, over, alpha)
                else
                    tabStrip(f,r,selected,over,alpha)
                end
                if r.talent then
                    if r.art.lit then r.art.lit:Hide() end
                    if r.art.accent then r.art.accent:Hide() end
                else
                    local glow = fill(f,r,"lit","BACKGROUND",7)
                    paint(glow,nil,gold,down and 0.16 or 0.09)
                    glow:SetShown(enabled and over or false)
                    local rule = part(f,r,"accent","BORDER",1)
                    if not rule.__dfPositioned then
                        rule:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",4,0)
                        rule:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-4,0)
                        S.RegisterStrip(rule,"h")
                        rule.__dfPositioned = true
                    end
                    paint(rule,nil,gold,alpha)
                    rule:SetShown(selected or false)
                end
                if r.art.face then r.art.face:Hide() end
            else
                local state = not enabled and "disabled" or down and "pressed" or selected and "selected"
                    or over and "hover" or "normal"
                local atlas = "common-button-tertiary-"..state.."-small"
                if hasAtlas(atlas) then
                    if r.art.a then r.art.a:Hide() end
                    if r.art.b then r.art.b:Hide() end
                    if r.art.c then r.art.c:Hide() end
                    if r.art.lit then r.art.lit:Hide() end
                    if r.art.accent then r.art.accent:Hide() end
                    local face = fill(f,r,"face")
                    paint(face, atlas, edge, alpha)
                    if selected then face:SetVertexColor(_G.DF_NS.VisualComp.RGB(gold[1], gold[2], gold[3]))
                    else face:SetVertexColor(1, 1, 1) end
                else
                    local prefix = selected and "Options_Tab_Active_" or "Options_Tab_"
                    split(f,r,prefix.."Left",prefix.."Middle",prefix.."Right",7,false,selected and 0 or 3,alpha)
                    if r.art.face then r.art.face:Hide() end
                    local glow = fill(f,r,"lit","BACKGROUND",7)
                    paint(glow,nil,gold,down and 0.16 or 0.09)
                    glow:SetShown(enabled and over or false)
                    local rule = part(f,r,"accent","BORDER",1)
                    if not rule.__dfPositioned then
                        rule:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",4,0)
                        rule:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-4,0)
                        S.RegisterStrip(rule,"h")
                        rule.__dfPositioned = true
                    end
                    paint(rule,nil,gold,alpha)
                    rule:SetShown(selected or false)
                end
            end
        elseif role == "dropdown" then
            dropdown(f,r,enabled,over,down,alpha)
        else
            if r.split then
                r.art.a:Hide(); r.art.b:Hide(); r.art.c:Hide()
                if r.art.lit then r.art.lit:Hide() end
                if r.art.accent then r.art.accent:Hide() end
            end
            if r.art.legacyOverlay then r.art.legacyOverlay:Hide() end
            local state = not enabled and "disabled" or down and "pressed" or selected and "selected"
                or over and "hover" or "normal"
            local atlas
            if role == "step" then
                atlas = "common-button-tertiary-square-"..state
            else
                atlas = "common-button-tertiary-"..state.."-small"
            end
            local tertiary = hasAtlas(atlas)
            local listFallback = false
            if not tertiary then
                local suffix = (selected or down) and "-selected" or over and "-hover" or ""
                atlas = "common-button-list-small"..suffix
                if not hasAtlas(atlas) then atlas = "common-button-list-mid2"..suffix end
                listFallback = true
            end
            if listFallback and hasAtlas("common-button-list-small") then
                paint(fill(f, r, "under", "BACKGROUND", 5), "common-button-list-small", dark, 1)
            elseif r.art.under then
                r.art.under:Hide()
            end
            local face = fill(f,r,"face")
            paint(face, atlas, (selected or over) and edge or dark, alpha)
            if tertiary and selected then face:SetVertexColor(_G.DF_NS.VisualComp.RGB(gold[1], gold[2], gold[3]))
            else face:SetVertexColor(1, 1, 1) end
        end
        local fs = (f.__huiAction or tab) and not r.caption and not f.__huiKeepTextColor and f:GetFontString()
        if fs then
            styleText(r,fs,role=="tab" and 13 or r.size)
            if r.tabRow then
                if r.talent then
                    local offset = -4
                    if offset ~= r.tabOffset then
                        fs:ClearAllPoints()
                        fs:SetPoint("CENTER", 0, offset)
                        r.tabOffset = offset
                    end
                else
                    local offset = selected and 6 or 4
                    if offset ~= r.tabOffset then
                        fs:ClearAllPoints()
                        fs:SetPoint("BOTTOM",f,"BOTTOM",0,offset)
                        r.tabOffset = offset
                    end
                end
            end
            if not r.color then r.color = {fs:GetTextColor()} end
            if not enabled then fs:SetTextColor(_G.DF_NS.VisualComp.RGB(0.5,0.5,0.5))
            elseif r.talent and r.tabRow then
                if selected or over then fs:SetTextColor(1,1,1) else tint(fs,gold) end
            elseif selected or over then fs:SetTextColor(1,1,1)
            else tint(fs,(tab and r.tabRow) and sand or gold) end
        end
    end
end

local function restore(f,r)
    if not r.applied then return end
    for _, t in pairs(r.art) do t:Hide() end
    mask(r,false)
    if not active and r.role=="card" and r.state and type(f.__huiCard) == "table" then
        ns.hui.HuiCardState(f,r.state)
    end
    unstyleText(r)
    if r.tabOffset then
        local fs = f:GetFontString()
        fs:ClearAllPoints()
        if f.__huiAction then fs:SetPoint("CENTER", 0, -1) else fs:SetAllPoints() end
        r.tabOffset = nil
    end
    if r.role=="legend" then f:SetPoint("TOPLEFT",f:GetParent(),"TOPLEFT",14,-10) end
    if r.movedLabel then
        r.movedLabel:SetPoint("CENTER", 0, -1)
        r.movedLabel = nil
    end
    if r.color then
        local fs = f.GetFontString and f:GetFontString() or f
        if f.__huiAction and not f.__huiKeepTextColor then
            if not f:IsEnabled() then fs:SetTextColor(_G.DF_NS.VisualComp.RGB(0.5,0.5,0.5))
            elseif f.__huiSelected then fs:SetTextColor(1,1,1)
            elseif f.__huiHover then tint(fs,ns.hui.TEXT[1])
            else tint(fs,ns.hui.TEXT[3]) end
        elseif not f.__huiKeepTextColor then
            fs:SetTextColor(_G.DF_NS.VisualComp.RGB(unpack(r.color)))
        end
        r.color = nil
    end
    r.applied, r.down = false, nil
    if (r.role ~= "card" and r.role ~= "listRow") or r.mouse then r.over = nil end
end

local function draw(f,r)
    if not active or (r.role=="button" and f.__huiNoFrame) then
        restore(f,r)
        return
    end
    if not r.applied then
        r.art = r.art or {}
        if r.edit then r.focus = r.edit:HasFocus() end
        if r.role=="menuRow" or r.role=="dropdown" or r.role=="scroll" or r.mouse then
            local target = r.role=="scroll" and r.thumb or f
            if target and target.IsMouseOver and target:IsVisible() and not f.__huiAction then
                r.over = target:IsMouseOver()
            end
        end
        mask(r,true)
        r.applied = true
        if r.role == "dropdown" then
            r.showArrow = r.arrow ~= nil or f:GetWidth() >= 76
        end
        if r.role == "dropdown" and f.__huiAction and not r.caption and r.showArrow then
            r.movedLabel = f:GetFontString()
            if r.movedLabel then r.movedLabel:SetPoint("CENTER", -8, -1) end
        end
    end
    paintControl(f,r)
end

local function pointer(f, field, value)
    local r = f.__dfLook
    if not active or not r or not registered[f] then return end
    if field == "over" and r.role=="menuRow" then
        if r.hoverArt then
            for _,t in ipairs(r.hoverArt) do r.original[t] = value end
        end
        mask(r,true)
    end
    r[field] = value
    if field == "over" and not value then r.down = nil end
    draw(f,r)
end
local function enter(f) pointer(f,"over",true) end
local function leave(f) pointer(f,"over",false) end
local function press(f) pointer(f,"down",true) end
local function release(f) pointer(f,"down",false) end

function S.Refresh(f)
    local r = f.__dfLook
    if active and r and (not switching or notifying) and registered[f] then draw(f,r) end
end

function S.Select(f, on)
    local r = f.__dfLook
    if not r or r.selected == (not not on) then return end
    r.selected = not not on
    S.Refresh(f)
end

local function hookButtonText(f, role, tabRow)
    if role ~= "button" and role ~= "action" and role ~= "step"
        and not (role == "tab" and not tabRow) then return end
    if not f.GetFontString then return end
    local fs = f:GetFontString()
    if not fs or fs.__dfButtonColor then return end
    fs.__dfButtonColor = true
    local isSecFn, canAccFn = _G.issecretvalue, _G.canaccessvalue
    hooksecurefunc(fs, "SetTextColor", function(self, r, g, b, a)
        if not active then return end
        local lk = f.__dfLook
        if not lk or lk.caption or f.__huiKeepTextColor then return end
        if lk.role ~= "button" and lk.role ~= "action" and lk.role ~= "step" and lk.role ~= "tab" then return end
        if lk.role == "tab" and lk.tabRow then return end
        if f.IsEnabled and not f:IsEnabled() then return end
        if isSecFn and (isSecFn(r) or isSecFn(g) or isSecFn(b) or isSecFn(a)) then return end
        if canAccFn and (not canAccFn(r) or not canAccFn(g) or not canAccFn(b) or not canAccFn(a)) then return end
        if type(r) ~= "number" or type(g) ~= "number" or type(b) ~= "number" then return end
        if r >= 0.85 or math.abs(r - g) > 0.06 or math.abs(g - b) > 0.06 then return end
        if f.__huiSelected or f.__huiHover or f.__huiPress or lk.selected or lk.over or lk.down then
            self:SetTextColor(1, 1, 1, a or 1)
        else
            self:SetTextColor(_G.DF_NS.VisualComp.RGB(gold[1], gold[2], gold[3], a or 1))
        end
    end)
end

function S.Register(f, role, opts)
    if not f then return end
    local r = f.__dfLook
    if not r then
        if skip(f) then return end
        r = {}
        f.__dfLook = r
        registered[f] = true
    elseif role == "button" or role == "panel" or role == r.role then
        return
    else
        restore(f,r)
    end
    r.role = role
    r.chamfer = opts and opts.chamfer
    r.size = opts and opts.size
    r.tabRow = opts and opts.tabRow
    r.talent = opts and opts.talent
    r.legacyCard = opts and opts.legacyCard
    if role == "card" then
        r.plain = opts and opts.plain
    elseif role == "dropdown" then
        r.caption = opts and opts.caption
        r.arrow = opts and opts.arrow
    elseif role == "menuRow" then
        r.caption,r.checked,r.check,r.multi = opts.caption,opts.checked,opts.box,opts.multi
    end
    if role == "section" then
        r.legend = opts.legend
    elseif role == "divider" then
        r.extend = opts and opts.extend or 0
    elseif role == "window" or role == "hudWindow" then
        suppress(r,f.__dfWindowFill)
    elseif role == "search" or role == "hudSearch" then
        suppress(r, f.__dfFieldBorder)
        if f.GetRegions then
            for _, region in ipairs({ f:GetRegions() }) do
                if region.GetObjectType and region:GetObjectType() == "Texture" and region.__huiGlass then
                    suppress(r, region)
                end
            end
        end
        local edit = opts and opts.edit or f
        if edit:GetObjectType() == "EditBox" then
            r.edit = edit
            edit:HookScript("OnEditFocusGained", function() pointer(f,"focus",true) end)
            edit:HookScript("OnEditFocusLost", function() pointer(f,"focus",false) end)
        end
    elseif role == "scroll" or role == "slider" then
        r.thumb = opts and opts.thumb or f:GetThumbTexture()
        if r.thumb and not r.thumb.CreateTexture then suppress(r,r.thumb) end
    elseif role == "progress" and opts then
        suppress(r,opts.background)
    elseif role == "check" then
        r.host = opts.host
    elseif role == "close" or role == "nav" or role == "menuRow"
        or ((role == "tab" or role == "dropdown" or role == "sideRow") and not f.__huiAction) then
        r.caption = opts and opts.caption
        f:HookScript("OnEnter",enter)
        f:HookScript("OnLeave",leave)
        f:HookScript("OnHide",leave)
        if role == "close" or role == "tab" or role == "dropdown" then
            f:HookScript("OnMouseDown",press)
            f:HookScript("OnMouseUp",release)
        end
    end
    if opts and opts.mouse then
        f:HookScript("OnEnter",enter)
        f:HookScript("OnLeave",leave)
        f:HookScript("OnHide",leave)
        f:HookScript("OnMouseDown",press)
        f:HookScript("OnMouseUp",release)
    end
    hookButtonText(f, role, r.tabRow)
    if active then draw(f,r) end
end

function S.InHandbook(f, root)
    root = root or ns.MainFrame
    while type(f) == "table" or type(f) == "userdata" do
        if f == root then return true end
        if not f.GetParent then return false end
        f = f:GetParent()
    end
    return false
end
function S.Card(f,base,border,hover,plain)
    if f.__dfLook or not (S.InHandbook(f) or (S.settings and S.InHandbook(f, S.settings))) then return end
    S.Register(f,"card",{plain=plain})
    if not f.__dfLook then return end
    S.Suppress(f,base,border,hover)
    f.__dfLook.hoverArt = hover
end

function S.LargeCard(f)
    local r = f and f.__dfLook
    if r and r.role=="card" and not r.large then
        r.large = true
        S.Refresh(f)
    end
end

function S.SmallCard(f)
    local r = f and f.__dfLook
    if r and r.role == "card" and not r.small then
        r.small = true
        S.Refresh(f)
    end
end

function S.LegacyCard(f, kind, selected)
    local r = f and f.__dfLook
    if not r or r.role ~= "card" then return end
    kind = kind == "header" and "header" or "leaf"
    selected = selected and true or false
    if r.legacyRow == kind and r.legacySelected == selected then return end
    r.legacyRow = kind
    r.legacySelected = selected
    S.Refresh(f)
end

function S.LegacyDropdown(f)
    local r = f and f.__dfLook
    if not r or r.role ~= "dropdown" or r.legacyDropdown then return end
    r.legacyDropdown = true
    S.Refresh(f)
end

function S.WardrobeCard(f)
    local r = f and f.__dfLook
    if r and r.role == "card" and not r.wardrobe then
        r.wardrobe = true
        S.Refresh(f)
    end
end

function S.WardrobeEdge(f, size)
    local r = f and f.__dfLook
    if not r or r.role ~= "card" then return end
    size = tonumber(size) or 3
    if size <= 0 then size = 3 end
    if r.wardrobeEdge == size then return end
    r.wardrobeEdge = size
    if active and r.applied then S.Refresh(f) end
end

function S.Chamfer(f, size)
    local r = f and f.__dfLook
    if not r or (r.role ~= "panel" and r.role ~= "card") then return end
    size = tonumber(size) or 6
    if size <= 0 then size = nil end
    if r.chamfer == size then return end
    r.chamfer = size
    if active and r.applied then S.Refresh(f) end
end

function S.SearchIcon(f, edit, placeholder)
    if not f or not edit or f.__dfSearchIcon then return end
    if not hasAtlas("common-search-magnifyingglass") then return end
    local holder = CreateFrame("Frame", nil, f)
    holder:SetAllPoints(f)
    holder:SetFrameLevel((f:GetFrameLevel() or 0) + 5)
    local icon = holder:CreateTexture(nil, "ARTWORK")
    icon:SetSize(13, 13)
    icon:SetPoint("LEFT", holder, "LEFT", 9, 0)
    icon:SetAtlas("common-search-magnifyingglass", false)
    icon:SetVertexColor(_G.DF_NS.VisualComp.RGB(sand[1], sand[2], sand[3], 0.85))
    f.__dfSearchIcon = icon
    local l, r, t, b = edit:GetTextInsets()
    l, r, t, b = tonumber(l) or 0, tonumber(r) or 0, tonumber(t) or 0, tonumber(b) or 0
    local pPoint, pRel, pRelPoint, pX, pY
    if placeholder and placeholder.GetPoint then
        pPoint, pRel, pRelPoint, pX, pY = placeholder:GetPoint()
    end
    local function apply(native)
        local on = native and active
        icon:SetShown(on)
        if on then
            edit:SetTextInsets(l + 20, r, t, b)
            if placeholder and pPoint then
                placeholder:ClearAllPoints()
                placeholder:SetPoint(pPoint, pRel, pRelPoint, (pX or 0) + 20, pY or 0)
            end
        else
            edit:SetTextInsets(l, r, t, b)
            if placeholder and pPoint then
                placeholder:ClearAllPoints()
                placeholder:SetPoint(pPoint, pRel, pRelPoint, pX or 0, pY or 0)
            end
        end
    end
    apply(active)
    S.OnChange(apply)
end

function S.SideRow(f)
    if f and S.InHandbook(f) then S.Register(f,"sideRow") end
end

function S.CardState(f,state)
    local r = f.__dfLook
    if not r or r.role ~= "card" then return false end
    state = state or "norm"
    if r.state ~= state or r.lastSelection ~= f.__sel then
        r.state,r.lastSelection = state,f.__sel
        S.Refresh(f)
    end
    return active and r.applied
end

function S.CardHover(f,on)
    local r = f.__dfLook
    if not r or (r.role ~= "card" and r.role ~= "listRow") then return end
    if r.over ~= on or r.lastSelection ~= f.__sel then
        r.lastSelection = f.__sel
        r.over = on
        S.Refresh(f)
    end
    if active and r.applied and r.hoverArt then
        for _,t in ipairs(r.hoverArt) do
            r.original[t] = on and t:IsShown() or false
            t:Hide()
        end
    end
end

local function cardEnter(f) S.CardHover(f,true) end
local function cardLeave(f) S.CardHover(f,false) end
function S.CardMouse(f,hover)
    local r = f.__dfLook
    if not r or r.role ~= "card" or r.mouse then return end
    if hover then
        r.hoverArt = hover.IsShown and {hover} or hover
        S.Suppress(f,hover)
    end
    r.mouse = true
    f:HookScript("OnEnter",cardEnter)
    f:HookScript("OnLeave",cardLeave)
    f:HookScript("OnHide",cardLeave)
end

function S.Menu(f,original)
    S.Register(f,"menu")
    S.Suppress(f,original,f.__dfWindowFill)
end

function S.MenuRow(row,highlight,caption,checked,box)
    if row.__dfLook and row.__dfLook.role=="menuRow" then return end
    local multi
    if not box and type(row.ring) ~= "function" and type(row.disc) ~= "function" and type(row.tick) ~= "function"
        and row.ring and row.disc and row.tick then
        multi = row.ring:GetParent()
    end
    if multi and multi:GetParent() ~= row then multi = nil end
    S.Register(row,"menuRow",{caption=caption,checked=checked,box=box or multi,multi=multi})
    S.Suppress(row,highlight,multi)
    if row.__dfLook and highlight and not highlight.IsShown then row.__dfLook.hoverArt = highlight end
end

function S.MenuOpen(f,on)
    if type(f) ~= "table" and type(f) ~= "userdata" then return end
    local r = f.__dfLook
    if not r or r.role ~= "dropdown" or r.open == on then return end
    r.open = on
    S.Refresh(f)
end

function S.Dropdown(f,arrow,background,caption)
    if not f then return end
    local r = f.__dfLook
    if arrow == false then
        if r and r.role == "dropdown" and f.__huiAction then
            restore(f,r)
            if r.arrow and r.original then r.original[r.arrow] = nil end
            r.role,r.caption,r.arrow,r.open = "button",nil,nil,nil
            S.Refresh(f)
        end
        return
    end
    if not r or r.role ~= "dropdown" then
        S.Register(f,"dropdown",{caption=caption,arrow=arrow})
    end
    S.Suppress(f,arrow,background)
end

local function scrollEvent(thumb,key,value)
    local track = thumb.__dfTrack
    local r = track.__dfLook
    if not active or not registered[track] then return end
    if key == "over" then
        if thumb.__hov then
            for _,t in ipairs(thumb.__hov) do r.original[t] = value end
        end
        if thumb.__rest then
            for _,t in ipairs(thumb.__rest) do r.original[t] = not value end
        end
        mask(r,true)
    end
    r[key] = value
    if not switching then scroll(track,r) end
end
local function thumbOver(f) scrollEvent(f,"over",true) end
local function thumbOut(f) scrollEvent(f,"over",false) end
local function thumbPress(f,key) if key == "LeftButton" then scrollEvent(f,"down",true) end end
local function thumbRelease(f) scrollEvent(f,"down",false) end
local function thumbHide(f)
    f.__dfTrack.__dfLook.down = nil
    thumbOut(f)
end
local function textures(f)
    local list = {}
    for _,t in ipairs({f:GetRegions()}) do
        if t:GetObjectType() == "Texture" then list[#list+1] = t end
    end
    return list
end
function S.Scroll(track,thumb,railArt,thumbArt)
    if not track or not thumb or track.__dfLook then return end
    if not railArt then railArt = textures(track) end
    if not thumbArt then thumbArt = textures(thumb) end
    S.Register(track,"scroll",{thumb=thumb})
    if not track.__dfLook then return end
    S.Suppress(track,railArt,thumbArt)
    local drag = thumb:GetScript("OnMouseDown")
    if not drag and not thumb:GetScript("OnEnter") and not thumb:GetScript("OnLeave") then return end
    thumb.__dfTrack = track
    thumb:HookScript("OnEnter",thumbOver)
    thumb:HookScript("OnLeave",thumbOut)
    thumb:HookScript("OnHide",thumbHide)
    if drag then
        thumb:HookScript("OnMouseDown",thumbPress)
        thumb:HookScript("OnMouseUp",thumbRelease)
    end
end

function S.DetachTree(f)
    registered[f] = nil
    ns.hui.ReleaseSkinFrame(f)
    if f.GetRegions then
        for _, region in ipairs({f:GetRegions()}) do
            registered[region] = nil
            ns.hui.__textRepaints[region] = nil
        end
    end
    if f.GetChildren then
        for _, child in ipairs({f:GetChildren()}) do S.DetachTree(child) end
    end
end

function S.Palette(layers)
    local tones = {
        L0 = {0,0,0}, L1 = {0.017,0.014,0.011}, L2 = dark,
        L3 = {0.14,0.105,0.04}, L4 = {0.22,0.16,0.065}, L5 = {0.34,0.25,0.10},
        DIV = edge, ACCENT = gold,
    }
    for name, c in pairs(tones) do
        local dest = layers[name]
        dest[1], dest[2], dest[3] = c[1], c[2], c[3]
    end
end

local function refresh()
    for f in pairs(registered) do draw(f,f.__dfLook) end
    notifying = true
    for _,fn in ipairs(listeners) do fn(active) end
    notifying = false
end

local function apply(value)
    notifying = false
    active = value
    ns.hui.RefreshWindowSkin()
    refresh()
end

function S.SetActive(value)
    if switching or type(value) ~= "boolean" then return false end
    if active == value then return true end
    if InCombatLockdown and InCombatLockdown() then return false end
    local db = DungeonsForeverDB and DungeonsForeverDB.libHUI
    if not db then return false end
    switching = true
    local was = active
    local ok, err = pcall(apply,value)
    if ok then
        db.windowSkin = value and "forever" or nil
    else
        pcall(apply,was)
        print(ns.TR("无限副本手册 | 窗口皮肤切换失败，已回退。"),err)
    end
    switching, notifying = false, false
    return ok
end

local resume
function S.Load()
    local db = DungeonsForeverDB and DungeonsForeverDB.libHUI
    if not db or db.windowSkin ~= "forever" or active then return end
    if InCombatLockdown and InCombatLockdown() then
        if not resume then
            resume = CreateFrame("Frame")
            resume:SetScript("OnEvent", function(self, event)
                self:UnregisterEvent(event)
                S.Load()
            end)
        end
        resume:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    S.SetActive(true)
end
