-- 无限服的可选窗口皮肤。业务页仍然走原有 HUI 布局和事件。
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

function S.TabFont()
    return _G.DF_Locale()=="zhCN" and ns.FONT or S.Font()
end

function S.Font()
    if not nativeFont then
        nativeFont = GameFontNormal and GameFontNormal:GetFont() or STANDARD_TEXT_FONT or ns.FONT
    end
    return nativeFont
end

-- 只改手册自己持有的文字，不修改共享字体对象，也不重写输入框内容。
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
        -- 中文导航采用手册检测过的黑体，保留标题的游戏字体。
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

-- 单行标签先恢复正常字号，再按可用列宽收紧。保留完整文字和颜色码，
-- 不能用已受宽度限制的显示长度判断是否放得下。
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

-- 不改独立地图的外框、其它插件的控件或隐藏的设置检索样本。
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

-- 原图层的可见性只在切换边界保存一次，不能把原本隐藏的控件一并打开。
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

-- 所有原生纹理按控件复用，不在悬停、点击、切换时重复分配。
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
        t:SetColorTexture(fallback[1], fallback[2], fallback[3], a or 1)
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

-- 沿用每一行自己的选中纹理，离开原生风格时再还原各模块的渐变图。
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

-- 设置页的分组标签与细边框在同一条线上。四个切角不拉伸边框素材。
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
        cut:SetColorTexture(edge[1],edge[2],edge[3],1)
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
            -- 沿用本构建的转角偏移。金属框盖过同层内容底纹，标题再盖在金属框上。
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
    -- 标题栏下方仅留一层琥珀色渐隐，避免内容区叠加旧版玻璃底纹。
    local light = part(f,r,"light","BACKGROUND",-5)
    if not light.__dfPositioned then
        light:SetPoint("TOPLEFT",f,"TOPLEFT",4,-19)
        light:SetPoint("TOPRIGHT",f,"TOPRIGHT",-4,-19)
        light:SetHeight(f == ns.MainFrame and 43 or 76)
        light:SetColorTexture(1,1,1,1)
        light:SetGradient("VERTICAL",CreateColor(0.12,0.06,0,0),CreateColor(0.32,0.20,0.06,0.36))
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
    fs:SetTextColor(ns.VisualComp.RGB(rgb[1], rgb[2], rgb[3]))
end

-- 底色、选中和悬停分层，移出选中项时保留金色选中条。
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

-- 列表项只换底板。物品品质、任务进度及阵营等信息仍由页面绘制。
local function card(f,r)
    if r.state == "flat" then
        for _,t in pairs(r.art) do t:Hide() end
        return
    end
    local selected = r.selected
    if selected == nil then selected = f.__sel end
    local over = r.state == "hover" or r.over
    local bg = r.art.base
    -- 大幅内容卡不能拉伸列表图集，否则透明留边和圆角会压在正文上。
    local solid = r.large or r.plain or f:GetHeight() > 42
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
            -- 复用同一张底图，更新透明度基准，避免重复注册重绘。
            bg.__huiMainBaseA = bg:GetAlpha()
            bg:SetAlpha(bg.__huiMainBaseA * ns.hui.GetMainAlpha() / 0.95)
        end
        if bg.__dfAtlas and r.art.line1 then
            for i=1,4 do r.art["line"..i]:Hide() end
        end
    else
        bg:Show()
    end
    if not bg.__dfAtlas then outline(f,r,selected and gold or edge) end
    -- 已有选中渐变的列表由 PaintRowSelect 切换图集，避免重复叠色。
    local own = f.__huiRowSelTex
    rowGlow(f,r,selected and not (own and own:IsShown()),over and not selected)
end

-- 侧栏只突出当前项，不给每一行都套一个横向页签。职业色由页面自己控制。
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

local function poster(f,r)
    -- 留出插画亮部，深色渐变仅压住左侧文字，进度图标和当前所在标记仍在上方。
    if f.plate then
        local shade = fill(f,r,"shade","ARTWORK",-1)
        if not shade.__dfFade then
            shade:SetColorTexture(1,1,1,1)
            shade:SetGradient("HORIZONTAL",createColor(0,0,0,0.56),createColor(0,0,0,0.02))
            shade.__dfFade = true
        end
    end
    outline(f,r,(f.__hovOn or f.__hereOn) and gold or edge)
    if f.name then styleText(r,f.name) end
    if f.__hovOn then
        local t = fill(f,r,"shine","ARTWORK",5)
        paint(t,"common-button-list-small-hover",gold,hasAtlas("common-button-list-small-hover") and 0.5 or 0.09)
    elseif r.art.shine then r.art.shine:Hide() end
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
    local t = fill(f,r,"field","BACKGROUND",6,4)
    local state = not enabled and "common-dropdown-c-button-disabled"
        or down and "common-dropdown-c-button-pressed-1"
        or r.open and "common-dropdown-c-button-open"
        or over and "common-dropdown-c-button-hover-1"
    paint(t,state and hasAtlas(state) and state or "common-dropdown-c-button",
        (over or down or r.open) and edge or dark,alpha)
    if not hasAtlas("common-dropdown-c-button") then outline(f,r,over and gold or edge) end
    if r.caption then styleText(r,r.caption) end
    -- 部分页签的筛选按钮只有三个汉字宽，不能挤掉已有文本。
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

-- 主导航与设置标签共用一条细边，避免把圆角按钮材质挤进矮页签。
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

local function paintControl(f,r)
    local role = r.role
    if role == "title" or role == "label" or role == "legend" or role == "rowLabel" then
        if not r.color then r.color = {f:GetTextColor()} end
        styleText(r,f,r.size)
        if role == "legend" then f:SetPoint("TOPLEFT",f:GetParent(),"TOPLEFT",21,-3) end
        tint(f, role == "legend" and white or role == "label" and sand or gold)
    elseif role == "window" then window(f,r)
    elseif role == "panel" then outline(f,r,r.selected and gold or edge)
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
    elseif role == "search" then
        paint(fill(f,r,"field"),nil,dark,0.98)
        outline(f,r,r.focus and gold or edge)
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
                tabStrip(f,r,selected,over,alpha)
            else
                local prefix = selected and "Options_Tab_Active_" or "Options_Tab_"
                split(f,r,prefix.."Left",prefix.."Middle",prefix.."Right",7,false,selected and 0 or 3,alpha)
            end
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
            if r.art.face then r.art.face:Hide() end
        elseif role == "dropdown" then
            dropdown(f,r,enabled,over,down,alpha)
        else
            if r.split then
                r.art.a:Hide(); r.art.b:Hide(); r.art.c:Hide()
                if r.art.lit then r.art.lit:Hide() end
                if r.art.accent then r.art.accent:Hide() end
            end
            local state = not enabled and "disabled" or down and "pressed" or selected and "selected"
                or over and "hover" or "normal"
            local atlas
            if role == "step" then
                atlas = "common-button-tertiary-square-"..state
            elseif role == "action" then
                atlas = "common-button-tertiary-"..state.."-small"
            end
            if not atlas or not hasAtlas(atlas) then
                local suffix = (selected or down) and "-selected" or over and "-hover" or ""
                atlas = "common-button-list-small"..suffix
                if not hasAtlas(atlas) then atlas = "common-button-list-mid2"..suffix end
            end
            paint(fill(f,r,"face"),atlas,(selected or over) and edge or dark,alpha)
        end
        local fs = (f.__huiAction or tab) and not r.caption and not f.__huiKeepTextColor and f:GetFontString()
        if fs then
            styleText(r,fs,role=="tab" and 13 or r.size)
            if r.tabRow then
                local offset = selected and 6 or 4
                if offset ~= r.tabOffset then
                    fs:ClearAllPoints()
                    fs:SetPoint("BOTTOM",f,"BOTTOM",0,offset)
                    r.tabOffset = offset
                end
            end
            if not r.color then r.color = {fs:GetTextColor()} end
            if not enabled then fs:SetTextColor(0.5,0.5,0.5)
            elseif selected or over then fs:SetTextColor(1,1,1)
            else tint(fs,tab and sand or gold) end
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
            if not f:IsEnabled() then fs:SetTextColor(0.5,0.5,0.5)
            elseif f.__huiSelected then fs:SetTextColor(1,1,1)
            elseif f.__huiHover then tint(fs,ns.hui.TEXT[1])
            else tint(fs,ns.hui.TEXT[3]) end
        elseif not f.__huiKeepTextColor then
            fs:SetTextColor(unpack(r.color))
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
        -- HUI 按钮的默认文字居中，给右侧的下拉箭头留出空间。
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
    r.size = opts and opts.size
    r.tabRow = opts and opts.tabRow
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
    elseif role == "window" then
        suppress(r,f.__dfWindowFill)
    elseif role == "search" then
        suppress(r, f.__dfFieldBorder)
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
    if active then draw(f,r) end
end

-- 共用的 HUI 建卡函数也被地图和独立工具调用，只给手册主窗下的卡片登记。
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
    if f.__dfLook or not S.InHandbook(f) then return end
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

-- 供有独立悬停脚本的页面在完成初始化后调用。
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
    -- 声望、装备库会反复设置三张原勾选纹理。只隐藏它们的独立容器，
    -- 让旧逻辑继续记录勾选结果，切回手册默认风格就能直接还原。
    local multi = not box and row.ring and row.disc and row.tick and row.ring:GetParent()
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
        -- 专业和特殊装备在下拉、普通动作两种用途间复用同一按钮。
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

-- 只处理专用轨道及滑块的直属纹理。保留原有拖动事件、滚动比例和鼠标区域。
local function scrollEvent(thumb,key,value)
    local track = thumb.__dfTrack
    local r = track.__dfLook
    if not active or not registered[track] then return end
    -- 旧悬停回调可能显式重新显示一组普通或高亮纹理。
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

-- 只在父窗口明确丢弃整页时解除注册，普通隐藏的页面仍须支持切换。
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
    -- 页面重新排版时才知道最终选中项。允许局部重绘，仍禁止重入切换。
    notifying = true
    for _,fn in ipairs(listeners) do fn(active) end
    notifying = false
end

-- 不扫描全窗口替换金色字符串。任务、货币、品质色和说明文字可能使用同一个色值。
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
        print("无限副本手册 | 窗口皮肤切换失败，已回退。",err)
    end
    switching, notifying = false, false
    return ok
end

-- 战斗中重载仅延后恢复已保存的选择。用户在战斗中的新请求不会排队。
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
