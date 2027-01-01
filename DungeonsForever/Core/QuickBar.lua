local _, ns = ...

if not ns.IsTitan then return end

local L = ns.L

local skin = ns.ForeverSkin
local QB = {}
ns.QuickBar = QB

QB.W = 160
QB.SLOT1 = 4
QB.SLOT2 = 228
QB.PAD = 8
QB.CW = QB.W - QB.PAD * 2
QB.TEXT_PAD = 4
QB.FS_NAME, QB.FS_AUX = 14, 16
QB.FS_GRP = 14
QB.ICON = 16
QB.ICON_X = 3
QB.NAME_ICON_X = QB.ICON_X + QB.ICON + 4
QB.BODY_Y = -10
QB.GRP_H, QB.GAP = 20, 3
QB.ROW_H = 22
QB.RADIUS = 6

local C_WHITE = { 1, 1, 1 }
local C_TEXT  = { 0.88, 0.88, 0.88 }
local C_DIM   = { 0.62, 0.62, 0.62 }
local C_GOLD  = { 1, 0.82, 0 }
local C_EDGE  = { 0.40, 0.43, 0.50 }
QB.EDGE, QB.EDGE_HOT = C_EDGE, C_GOLD
QB.FILL, QB.FILL_HOT = 0.04, 0.12

local strbyte, strsub, strfind, format = string.byte, string.sub, string.find, format or string.format

local EXPLORE_DEFS = {
    { key = "books", text = L["40本书"] },
    { key = "bag",   text = L["睡袋"] },
}

local function Accent()
    local a = ns.hui and ns.hui.ACCENT
    if a then return a[1], a[2], a[3] end
    return 0x46 / 255, 0xbf / 255, 0x72 / 255
end

local function Fs(parent, size, color)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(ns.FONT, size, "")
    if color then fs:SetTextColor(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3])) end
    return fs
end

local function Outline(bt, on)
    local H = ns.ProfHost
    if H and H.SetButtonSelected then H.SetButtonSelected(bt, on) end
end

local FALLBACK_ICON = (ns.ProfHost and ns.ProfHost.FALLBACK_ICON)
    or "Interface\\Icons\\INV_Misc_QuestionMark"

local function SetIcon(tex, name)
    if type(name) == "number" then
        tex:SetTexture(name)
    elseif type(name) == "string" and name ~= "" then
        if name:find("\\", 1, true) then
            tex:SetTexture(name)
        else
            tex:SetTexture("Interface\\Icons\\" .. name)
        end
    else
        tex:SetTexture(FALLBACK_ICON)
    end
end

local function Chars(s)
    local out, i, n = {}, 1, #s
    while i <= n do
        local b = strbyte(s, i) or 0
        local len = 1
        if b >= 0xF0 then len = 4
        elseif b >= 0xE0 then len = 3
        elseif b >= 0xC0 then len = 2 end
        out[#out + 1] = strsub(s, i, i + len - 1)
        i = i + len
    end
    return out
end

local function CharW(ch, size)
    local b = strbyte(ch, 1) or 0
    if b >= 0xE0 then return size end
    if b >= 0xC0 then return size * 0.9 end
    return size * 0.55
end

local function EstW(text, size)
    local w = 0
    for _, ch in ipairs(Chars(text)) do w = w + CharW(ch, size) end
    return w
end

local function Fit(text, maxw, size)
    if EstW(text, size) <= maxw then return text end
    local out, w = {}, 0
    local budget = maxw - size
    for _, ch in ipairs(Chars(text)) do
        local cw = CharW(ch, size)
        if w + cw > budget then break end
        out[#out + 1] = ch
        w = w + cw
    end
    if #out == 0 and budget > 0 then
        out[1] = Chars(text)[1]
    end
    return table.concat(out) .. "…"
end

local function FitName(text, maxw, size, isDungeon)
    if EstW(text, size) <= maxw then return text end
    if isDungeon then
        local i = strfind(text, "：", 1, true)
        if i then
            local head, tail = strsub(text, 1, i - 1), strsub(text, i + 3)
            local joined = head .. tail
            if EstW(joined, size) <= maxw then return joined end
            if EstW(tail, size) <= maxw then return tail end
        end
    end
    return Fit(text, maxw, size)
end

local NAME_W = QB.CW - QB.TEXT_PAD * 2
local NAME_W_ICON = QB.CW - QB.NAME_ICON_X - QB.TEXT_PAD

local function NameW(hasIcon)
    if hasIcon then return NAME_W_ICON end
    return NAME_W
end

local function PlayerLevel()
    if type(UnitLevel) ~= "function" then return 0 end
    return UnitLevel("player") or 0
end

local function MyClass()
    if type(UnitClass) ~= "function" then return nil end
    local _, token = UnitClass("player")
    return token
end

local function MyClassName()
    if type(UnitClass) ~= "function" then return nil end
    return (UnitClass("player"))
end

local function HasClassGuide(cls)
    local get = ns.EnsureClassGuide
    if not cls or type(get) ~= "function" then return false end
    local cg = get()
    return (type(cg) == "table" and type(cg.specs) == "table" and cg.specs[cls]) and true or false
end

local function getProfAPI()
    if type(ns.EnsureProfAPI) == "function" then return ns.EnsureProfAPI() end
    return type(ns.ProfAPI) == "table" and ns.ProfAPI or nil
end

local function CrateIcon(DG)
    local api = getProfAPI()
    if not api then return nil end
    if type(api.CrateIcon) == "function" then
        local tex = api.CrateIcon()
        if type(tex) == "number" then return tex end
        if type(tex) == "string" and tex ~= "" and tex ~= FALLBACK_ICON then return tex end
    end
    local crates = type(api.CratesList) == "function" and api.CratesList() or nil
    local first = crates and crates[1]
    local id = first and (first.itemID or first.id)
    if not (id and DG and DG.ItemIcon) then return nil end
    local tex = DG.ItemIcon(id)
    if type(tex) == "number" then return tex end
    if type(tex) == "string" and tex ~= "" and tex ~= FALLBACK_ICON then return tex end
    return nil
end

local function DungeonRow(d)
    return {
        text = d.name,
        tip = d.name .. "  " .. (d.nameEn or "") .. "\n"
            .. format(L["等级 %d-%d"], d.levelMin or 0, d.levelMax or 0)
            .. " · " .. (d.zone or L["位置未知"]),
        act = "dungeon",
        id = d.id,
    }
end

local function BossCountText(rec)
    if not (rec and rec.bosses and #rec.bosses > 0) then return L["首领数量未知"] end
    return format(L["%d 个首领"], #rec.bosses)
end

-- 名字和位置只在显示时换成当前语言，key 保持原名，点击后按它打开团本页
local function RaidRow(name, rec)
    return {
        text = ns.TR(name),
        tip = ns.TR(name) .. "  " .. (rec.nameEn or "") .. "\n"
            .. (rec.zone and rec.zone ~= "" and (ns.TR(rec.zone) .. " · ") or "")
            .. L["团本"] .. " · " .. format(L["等级 %d-%d"], rec.levelMin or 0, rec.levelMax or 0)
            .. "\n" .. BossCountText(rec),
        act = "raid",
        key = name,
    }
end

function QB:RaidRows(rows)
    local RU = ns.RaidModule
    local picked, custom = {}, {}
    for _, name in ipairs(ns.QUICK_RAID or {}) do
        local rec = RU and RU.DETAILS and RU.DETAILS[name]
        if rec and rec.id and RU and RU.RaidRowOk and RU.RaidRowOk(name) then picked[#picked + 1] = name end
    end
    if ns.QuickCfg().raidCustom and type(ns.RaidCustom) == "function" then
        for _, name in ipairs(ns.RaidCustom() or {}) do
            local rec = RU and RU.DETAILS and RU.DETAILS[name]
            if rec and rec.id and RU and RU.RaidRowOk and RU.RaidRowOk(name) then custom[#custom + 1] = name end
        end
    end
    if #picked == 0 and #custom == 0 then
        rows[#rows + 1] = { text = L["暂无推荐团本"], dead = true }
        return
    end
    if #picked > 0 then
        rows[#rows + 1] = { grp = L["推荐团本"] }
        for _, name in ipairs(picked) do rows[#rows + 1] = RaidRow(name, RU.DETAILS[name]) end
    end
    if #custom > 0 then
        rows[#rows + 1] = { grp = L["自定义团本"] }
        for _, name in ipairs(custom) do rows[#rows + 1] = RaidRow(name, RU.DETAILS[name]) end
    end
end

function QB:Collect()
    local cfg = ns.QuickCfg()
    local DG = ns.ProfHost and ns.ProfHost.DG
    local out = {}
    local n = { raid = 0, dungeon = 0, prof = 0, explore = 0, tier = 0 }

    if cfg.groups.raid then self:RaidRows(out) end

    if cfg.groups.dungeon then
        local lv = PlayerLevel()
        if cfg.dungeonCustom then
            out[#out + 1] = { grp = L["自定义五人本"] }
            local sel = cfg.customDungeons or {}
            local cnt = 0
            for _, d in ipairs((ns.DungeonData and ns.DungeonData.dungeons) or {}) do
                local key = d.key or d.id or d.name
                if key ~= nil and sel[key] then out[#out + 1] = DungeonRow(d); cnt = cnt + 1 end
            end
            if cnt == 0 then out[#out + 1] = { text = L["未选择自定义副本"], dead = true } end
        else
            out[#out + 1] = { grp = L["副本"] }
            for _, d in ipairs((ns.DungeonData and ns.DungeonData.dungeons) or {}) do
                if DG and d.levelMin and DG.GroupOf(d, lv) == "rec" then out[#out + 1] = DungeonRow(d); n.dungeon = n.dungeon + 1 end
            end
            if n.dungeon == 0 then out[#out + 1] = { text = L["当前等级暂无推荐副本"], dead = true } end
        end
    end

    if cfg.groups.prof and ns.LoadForeverPages and ns.ModuleOn("Professions") then
        local api = getProfAPI()
        if api then
            out[#out + 1] = { grp = L["专业"] }
            local learned = type(api.ProfLearned) == "function" and api.ProfLearned() or {}
            local slugs = type(api.ProfessionList) == "function" and api.ProfessionList() or {}
            for _, slug in ipairs(slugs) do
                local p = type(api.ProfessionInfo) == "function" and api.ProfessionInfo(slug) or nil
                local known = learned[slug]
                local crate = (p and (p.kind == "crates" or p.slug == "crates")) and true or false
                local show
                if crate then
                    show = cfg.profCrate and true or false
                else
                    show = (cfg.profMode == "all" or known) and true or false
                end
                if p and show then
                    local tip = p.name or slug
                    if not crate then
                        if known then
                            tip = tip .. "\n" .. format(L["熟练度 %d/%d"], known.cur or 0, known.max or 0)
                        else
                            tip = tip .. "\n" .. L["未学习"]
                        end
                    end
                    local icon = p.icon
                    if crate then
                        icon = CrateIcon(DG)
                    end
                    out[#out + 1] = {
                        text = p.name or slug,
                        icon = icon,
                        tip = tip,
                        act = "prof",
                        slug = slug,
                        known = known and true or false,
                    }
                    n.prof = n.prof + 1
                end
            end
            if n.prof == 0 then out[#out + 1] = { text = L["未学任何专业"], dead = true } end
        end
    end

    if cfg.groups.explore and ns.LoadForeverPages and ns.ModuleOn("Explore") then
        local picked = {}
        for _, e in ipairs(EXPLORE_DEFS) do
            if cfg.expl[e.key] then picked[#picked + 1] = e end
        end
        if #picked > 0 then
            out[#out + 1] = { grp = L["探索"] }
            for _, e in ipairs(picked) do
                out[#out + 1] = { text = e.text, act = "explore", key = e.key }
                n.explore = n.explore + 1
            end
        end
    end

    if cfg.groups.tier and ns.LoadForeverPages then
        local cls, cname = MyClass(), MyClassName()
        local picked = {}
        if cfg.tier["class"] and HasClassGuide(cls) then
            picked[#picked + 1] = { text = L["本职业"], key = "class" }
        end
        if cfg.tier.bis and HasClassGuide(cls) then
            picked[#picked + 1] = { text = L["团本前装备推荐"], key = "bis" }
        end
        if cfg.tier.prep then picked[#picked + 1] = { text = L["团本前推荐任务"], key = "prep" } end
        if cfg.tier.look then picked[#picked + 1] = { text = L["T1 套装"], key = "look" } end
        if cfg.tier.raidcons then
            picked[#picked + 1] = { text = L["团本物资"], key = "raidcons", new = true }
        end
        if #picked > 0 then
            out[#out + 1] = { grp = L["职业指南"] }
            for _, e in ipairs(picked) do
                local tip
                if e.key == "prep" then
                    tip = L["团本前推荐任务"]
                elseif e.key == "look" then
                    tip = L["T1 套装"]
                elseif e.key == "raidcons" then
                    tip = L["团本物资"]
                elseif e.key == "bis" then
                    tip = cname and (cname .. " · " .. L["BIS配装"]) or L["BIS配装"]
                elseif cname then
                    tip = cname .. " · " .. L["职业指南"]
                else
                    tip = L["职业指南"]
                end
                out[#out + 1] = { text = e.text, act = "tier", key = e.key, tip = tip, new = e.new }
                n.tier = n.tier + 1
            end
        end
    end

    self.counts = n
    return out
end

function QB:Scroll(delta)
    local sc = self.scroll
    if not sc then return end
    local maxS = math.max(0, (self.content:GetHeight() or 0) - (sc:GetHeight() or 0))
    local cur = sc:GetVerticalScroll() or 0
    sc:SetVerticalScroll(math.max(0, math.min(maxS, cur - (delta or 0) * 40)))
end

function QB:RowAt(i)
    local r = self.pool[i]
    if r then return r end
    r = CreateFrame("Button", nil, self.content, "BackdropTemplate")
    r:SetSize(self.CW, self.ROW_H)
    r:RegisterForClicks("LeftButtonUp")
    if ns.hui and ns.hui.SkinButton then ns.hui.SkinButton(r) end

    r.iconTile = CreateFrame("Frame", nil, r)
    r.iconTile:SetSize(self.ICON, self.ICON)
    r.iconTile:SetPoint("LEFT", r, "LEFT", self.ICON_X, 0)
    r.icon = r.iconTile:CreateTexture(nil, "ARTWORK")
    r.icon:SetPoint("TOPLEFT", r.iconTile, "TOPLEFT", 0, 0)
    r.icon:SetPoint("BOTTOMRIGHT", r.iconTile, "BOTTOMRIGHT", 0, 0)
    r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(r.icon) end
    r.iconTile:Hide()

    r.name = Fs(r, self.FS_NAME, C_TEXT)
    r.name:SetPoint("LEFT", r, "LEFT", self.TEXT_PAD, 0)
    r.name:SetWidth(NAME_W)
    r.name:SetHeight(self.FS_NAME)
    r.name:SetJustifyH("LEFT")
    r.name:SetWordWrap(false)

    r.newtag = Fs(r, self.FS_NAME - 1, C_TEXT)
    r.newtag:SetPoint("LEFT", r.name, "RIGHT", 4, 0)
    r.newtag:SetJustifyH("LEFT")
    r.newtag:SetText("NEW")
    r.newtag:Hide()

    r:SetScript("OnEnter", function(self)
        if self.spec and self.spec.tip then
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:ClearLines()
            GameTooltip:AddLine(self.spec.tip, 1, 1, 1, true)
            GameTooltip:Show()
        end
    end)
    r:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
    end)
    r:SetScript("OnClick", function(self) QB:Click(self.spec) end)
    r:EnableMouseWheel(true)
    r:SetScript("OnMouseWheel", function(_, delta) QB:Scroll(delta) end)

    if skin then skin.SideRow(r) end
    self.pool[i] = r
    return r
end

local function PopShown(pop)
    return (pop and pop.IsShown and pop:IsShown()) and true or false
end

function QB:SlotX()
    if PopShown(ns.SettingsPopup) then return self.SLOT2 end
    local LF = ns.LootFilterUI
    if LF and LF.ConfigPopup and PopShown(LF:ConfigPopup()) then return self.SLOT2 end
    if ns.ExploreMapConfigPopup and PopShown(ns.ExploreMapConfigPopup()) then return self.SLOT2 end
    if ns.MapModule and ns.MapModule.QuestPinPanel and PopShown(ns.MapModule.QuestPinPanel()) then return self.SLOT2 end
    local bget = ns.GetBisSettingsPop
    if bget and PopShown(bget()) then return self.SLOT2 end
    return self.SLOT1
end

function QB:Reanchor(force)
    local f, host = self.frame, ns.MainFrame
    if not (f and host) then return end
    local x = self:SlotX()
    if not force and self.slotX == x then return end
    self.slotX = x
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", host, "TOPRIGHT", x, 0)
    f:SetPoint("BOTTOMLEFT", host, "BOTTOMRIGHT", x, 0)
end

function QB:HookSettings()
    self.hookedPops = self.hookedPops or {}
    local function hook(pop)
        if not (pop and pop.HookScript) or self.hookedPops[pop] then return end
        self.hookedPops[pop] = true
        pop:HookScript("OnShow", function() if QB.built then QB:Reanchor() end end)
        pop:HookScript("OnHide", function() if QB.built then QB:Reanchor() end end)
    end
    hook(ns.SettingsPopup)
    local LF = ns.LootFilterUI
    if LF and LF.ConfigPopup then hook(LF:ConfigPopup()) end
    if ns.ExploreMapConfigPopup then hook(ns.ExploreMapConfigPopup()) end
    if ns.MapModule and ns.MapModule.QuestPinPanel then hook(ns.MapModule.QuestPinPanel()) end
end

function QB:Ensure()
    if self.built then return self end
    local host = ns.MainFrame
    if not host then return nil end

    local f = CreateFrame("Frame", "DungeonsForever_QuickBar", host, "BackdropTemplate")
    f:SetWidth(self.W)
    f:SetFrameLevel(512)
    f:EnableMouse(true)
    f:SetScript("OnMouseWheel", function() end)
    local fill
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer then fill = ns.hui.SkinPopup(f, 8, nil, ns.hui.layer.L0) end
    if fill then f.__dfWindowFill = fill end
    if ns.hui and ns.hui.SkinShadow then ns.hui.SkinShadow(f) end
    if skin then skin.Register(f, "hudWindow") end
    self.frame = f

    local scroll = CreateFrame("ScrollFrame", nil, f)
    scroll:SetPoint("TOPLEFT", f, "TOPLEFT", self.PAD, self.BODY_Y)
    scroll:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -self.PAD, 10)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(_, delta) QB:Scroll(delta) end)

    local content = CreateFrame("Frame", nil, scroll)
    content:SetWidth(self.CW)
    content:SetHeight(10)
    scroll:SetScrollChild(content)
    content:EnableMouseWheel(true)
    content:SetScript("OnMouseWheel", function(_, delta) QB:Scroll(delta) end)

    if host.HookScript then
        host:HookScript("OnShow", function() if QB.built then QB:Apply() end end)
    end

    self.scroll, self.content = scroll, content
    self.pool, self.grpPool = {}, {}
    self.built = true
    self:HookSettings()
    self:Reanchor(true)
    return self
end

local function PaintGroup(fs,native,content)
    if native and not fs.__rule then
        local rule = content:CreateTexture(nil,"BACKGROUND")
        rule:SetPoint("LEFT",fs,"RIGHT",6,0)
        rule:SetPoint("RIGHT",content,"RIGHT",-3,0)
        rule:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.47,0.35,0.16,0.74))
        skin.RegisterStrip(rule,"h")
        fs.__rule = rule
    end
    if fs.__rule then fs.__rule:SetShown(native) end
    if fs.__native ~= native then
        fs.__native = native
        fs:SetFont(ns.FONT,native and 13 or QB.FS_GRP,"")
        local color = native and C_GOLD or C_DIM
        fs:SetTextColor(_G.DF_NS.VisualComp.RGB(color[1],color[2],color[3]))
    end
end

local function PaintName(r,sp,native,wantIcon)
    local size = native and (sp.dead and 12 or 13) or QB.FS_NAME
    local budget = NameW(wantIcon)
    if native and sp.new then budget = budget - 32 end
    if r.__native ~= native then
        r.__native = native
        r.newtag:ClearAllPoints()
        if native then
            r.newtag:SetPoint("RIGHT",r,"RIGHT",-QB.TEXT_PAD,0)
        else
            r.newtag:SetPoint("LEFT",r.name,"RIGHT",4,0)
        end
        r.newtag:SetFont(ns.FONT,native and 11 or QB.FS_NAME-1,"")
    end
    if r.__size ~= size then
        r.__size = size
        r.name:SetFont(ns.FONT,size,"")
        r.name:SetHeight(native and 17 or QB.FS_NAME)
    end
    local w = native and budget or NAME_W
    if r.__nameW ~= w then r.name:SetWidth(w); r.__nameW = w end
    r.name:SetText(FitName(sp.text,budget,size,sp.act == "dungeon"))
end

function QB:Render()
    if not self.built then return end
    self:HookSettings()
    self:Reanchor()
    local specs = self:Collect()
    self.specs = specs
    local DGd = ns.DungeonDG
    local hereSlug = (DGd and DGd.HereSlug) and DGd.HereSlug() or nil

    self.hereSlug = hereSlug
    self:LayoutRows(specs,hereSlug)
end

function QB:LayoutRows(specs,hereSlug,repaint)
    local native = skin and skin.IsActive() or false
    local y, nRow, nGrp = -2, 0, 0
    local __t0 = debugprofilestop and debugprofilestop() or 0
    local __abort = false
    for _, sp in ipairs(specs) do
        if not repaint and debugprofilestop and (debugprofilestop() - __t0) >= 2.0 then
            __abort = true
            break
        end
        if sp.grp then
            nGrp = nGrp + 1
            local fs = self.grpPool[nGrp]
            if not fs then
                fs = Fs(self.content, self.FS_GRP, C_DIM)
                fs:SetJustifyH("LEFT")
                self.grpPool[nGrp] = fs
            end
            if skin then PaintGroup(fs,native,self.content) end
            if native and nGrp>1 then y = y - 7 end
            fs:SetText(sp.grp)
            fs:ClearAllPoints()
            fs:SetPoint("TOPLEFT", self.content, "TOPLEFT", self.TEXT_PAD, y - 4)
            fs:Show()
            y = y - (native and 23 or self.GRP_H)
        else
            nRow = nRow + 1
            local r = self:RowAt(nRow)
            local wantIcon = sp.icon and true or false
            r.spec = sp
            if r.hasIcon ~= wantIcon then
                r.hasIcon = wantIcon
                r.iconTile:SetShown(wantIcon)
                r.name:ClearAllPoints()
                r.name:SetPoint("LEFT", r, "LEFT",
                    wantIcon and self.NAME_ICON_X or self.TEXT_PAD, 0)
            end
            if wantIcon and r.__quickIcon ~= sp.icon then
                SetIcon(r.icon, sp.icon)
                r.__quickIcon = sp.icon
            end
            if skin then PaintName(r,sp,native,wantIcon)
            else r.name:SetText(FitName(sp.text, NameW(wantIcon), self.FS_NAME, sp.act == "dungeon")) end
            if skin then skin.Select(r,hereSlug and sp.act=="dungeon" and sp.id==hereSlug) end
            if sp.dead then
                r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(C_DIM[1], C_DIM[2], C_DIM[3]))
            elseif sp.gold then
                r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(C_GOLD[1], C_GOLD[2], C_GOLD[3]))
            elseif hereSlug and sp.act == "dungeon" and sp.id == hereSlug then
                r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Accent()))
            elseif sp.known then
                r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Accent()))
            else
                r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TEXT[1], C_TEXT[2], C_TEXT[3]))
            end
            if sp.new and r.newtag then
                local ar, ag, ab = Accent()
                r.newtag:SetTextColor(_G.DF_NS.VisualComp.RGB(ar, ag, ab))
                r.newtag:Show()
            elseif r.newtag then
                r.newtag:Hide()
            end
            r:SetHeight(self.ROW_H)
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", self.content, "TOPLEFT", 0, y)
            r:Show()
            y = y - self.ROW_H - self.GAP
        end
    end
    if __abort then
        if debugprofilestop and (debugprofilestop() - __t0) >= 2.0 then
            local QBself = self
            C_Timer.After(0, function()
                if QBself.built then QBself:Render() end
            end)
            return
        end
    end
    for i = nRow + 1, #self.pool do self.pool[i]:Hide() end
    for i = nGrp + 1, #self.grpPool do
        local fs = self.grpPool[i]
        fs:Hide()
        if fs.__rule then fs.__rule:Hide() end
    end
    self.content:SetHeight(math.max(10, -y + 6))
    self.rows, self.groups = nRow, nGrp
end

if skin then
    skin.OnChange(function()
        if QB.built and QB.specs then
            QB:LayoutRows(QB.specs,QB.hereSlug,true)
            QB:Scroll(0)
        end
    end)
end

function QB:Click(spec)
    if type(spec) ~= "table" or spec.dead then return end
    ns.PlaySound(1)
    if spec.act == "dungeon" then
        if ns.ShowDungeonDetail then ns.ShowDungeonDetail(spec.id) end
    elseif spec.act == "raid" then
        if ns.RaidModule and ns.RaidModule.OpenDetail then ns.RaidModule.OpenDetail(spec.key) end
    elseif spec.act == "prof" then
        ns.OpenPage("Professions")
        local api = getProfAPI()
        if api and api.Show then api.Show(spec.slug) end
    elseif spec.act == "explore" then
        ns.OpenPage("Explore")
        if ns.ExploreModule and ns.ExploreModule.ShowSub then
            ns.ExploreModule.ShowSub(spec.key)
        end
    elseif spec.act == "tier" then
        if ns.EnsureModuleLoaded then ns.EnsureModuleLoaded("Tier") end
        if not ns.TierModule then return end
        local cdb = ns.ClassDB
        local tierDB
        if type(cdb) == "function" then
            local t = cdb().tier
            if type(t) == "table" then tierDB = t end
        end
        if spec.key == "raidcons" then
            if tierDB then tierDB.nav = "raidcons" end
            ns.OpenPage("Tier")
            if ns.TierModule.RequestRender then ns.TierModule.RequestRender() end
        elseif spec.key == "look" then
            if tierDB then tierDB.nav = "look" end
            ns.OpenPage("Tier")
            if ns.TierModule.RequestRender then ns.TierModule.RequestRender() end
        elseif spec.key == "prep" then
            if tierDB then tierDB.nav = "prep" end
            ns.OpenPage("Tier")
            if ns.TierModule.RequestRender then ns.TierModule.RequestRender() end
        elseif spec.key == "bis" then
            local cls = MyClass()
            if tierDB and HasClassGuide(cls) then
                tierDB.nav = "spec"
                tierDB.cls = cls
                tierDB.mode = "bis"
            end
            ns.OpenPage("Tier")
            if ns.TierModule.RequestRender then ns.TierModule.RequestRender() end
        else
            local cls = MyClass()
            if tierDB and HasClassGuide(cls) then
                tierDB.nav = "spec"
                tierDB.cls = cls
            end
            ns.OpenPage("Tier")
        end
    elseif spec.act == "page" then
        ns.OpenPage(spec.key)
    end
end

function QB:Apply()
    local cfg = ns.QuickCfg()
    if ns.ApplyTabVisibility then ns.ApplyTabVisibility() end
    if not cfg.on then
        if self.frame then self.frame:Hide() end
        return
    end
    if not self.built and not self:Ensure() then return end
    self:HookSettings()
    self:Reanchor()
    self:Render()
    self.frame:Show()
end

function QB:Boot()
    if not ns.QuickCfg().on then return end
    if not self:Ensure() then return end
    self.frame:Show()
    local host = ns.MainFrame
    if host and host.IsShown and host:IsShown() then self:Render() end
end

function QB:OnMainShow()
    self:Apply()
end

local SET_PAD, SET_ROW_H, SET_HDR_H = 14, 24, 22
local SET_COL2_X = 106

local function Toggle(parent)
    local tg = CreateFrame("CheckButton", nil, parent)
    tg:SetSize(36, 20)
    tg:EnableMouse(true)
    if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(tg) end
    tg.label = Fs(parent, 12, C_TEXT)
    tg.label:SetJustifyH("RIGHT")
    tg.label:SetPoint("RIGHT", tg, "LEFT", -6, 0)
    return tg
end

local function Chip(parent, text, w, h)
    local bt = CreateFrame("Button", nil, parent, "BackdropTemplate")
    bt:SetSize(w, h)
    bt.__huiKeepTextColor = true
    if ns.hui and ns.hui.SkinButton then ns.hui.SkinButton(bt) end
    bt.label = Fs(bt, 14, C_TEXT)
    bt.label:SetText(text)
    bt.label:SetPoint("CENTER", bt, "CENTER", 0, 0)
    local H = ns.ProfHost
    if H and H.SetButtonSelected then H.SetButtonSelected(bt, false) end
    return bt
end

local function PaintChip(bt, on)
    Outline(bt, on)
    local c = on and C_TEXT or C_DIM
    bt.label:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
end

function QB:EnsureSettings()
    if self.setBuilt then return true end
    local pop = ns.SettingsPopup
    if not pop then return false end

    local set = { group = {}, expl = {}, tabs = {} }
    local y = -44

    local function TogglePair(parent, yv, aLabel, aIsOn, aSetOn, bLabel, bIsOn, bSetOn)
        local at = Toggle(parent)
        if bLabel then
            at:SetPoint("TOPLEFT", parent, "TOPLEFT", SET_PAD - 6, yv)
            at.label:ClearAllPoints()
            at.label:SetPoint("LEFT", at, "RIGHT", 6, 0)
        else
            at:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 6 - SET_PAD, yv)
        end
        at.label:SetText(aLabel)
        at:SetChecked(aIsOn() and true or false)
        at:SetScript("OnClick", function(self)
            ns.PlaySound(1)
            aSetOn(not aIsOn())
            self:SetChecked(aIsOn() and true or false)
            QB:SyncSettings()
            QB:Apply()
        end)
        local bt2
        if bLabel then
            bt2 = Toggle(parent)
            bt2:SetPoint("TOPLEFT", parent, "TOPLEFT", SET_COL2_X, yv)
            bt2.label:ClearAllPoints()
            bt2.label:SetPoint("LEFT", bt2, "RIGHT", 6, 0)
            bt2.label:SetJustifyH("LEFT")
            bt2.label:SetText(bLabel)
            bt2:SetChecked(bIsOn() and true or false)
            bt2:SetScript("OnClick", function(self)
                ns.PlaySound(1)
                bSetOn(not bIsOn())
                self:SetChecked(bIsOn() and true or false)
                QB:SyncSettings()
                QB:Apply()
            end)
        end
        return at, bt2
    end

    do
        local tabCard = CreateFrame("Frame", nil, pop)
        if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
            local base, border = ns.hui.BuildRoundedBG(tabCard, 8, ns.hui.layer.L2, "both", true, 1)
            if skin then skin.Card(tabCard, base, border, nil, true) end
        else
            local bg = tabCard:CreateTexture(nil, "BACKGROUND")
            bg:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.18, 0.19, 0.22, 1))
            bg:SetPoint("TOPLEFT", tabCard, "TOPLEFT", 0, 0)
            bg:SetPoint("BOTTOMRIGHT", tabCard, "BOTTOMRIGHT", 0, 0)
        end
        tabCard:SetPoint("TOPLEFT", pop, "TOPLEFT", 6, y)
        tabCard:SetPoint("TOPRIGHT", pop, "TOPRIGHT", -6, y)

        local ty = -10
        local tfs = Fs(tabCard, self.FS_AUX, C_DIM)
        tfs:SetPoint("TOPLEFT", tabCard, "TOPLEFT", 4, ty)
        tfs:SetText(L["标签页"])
        ty = ty - SET_HDR_H

        local function TabRow(label, isOn, setOn)
            local tg = Toggle(tabCard)
            tg:SetPoint("TOPLEFT", tabCard, "TOPLEFT", SET_PAD - 6, ty)
            tg.label:ClearAllPoints()
            tg.label:SetPoint("LEFT", tg, "RIGHT", 6, 0)
            tg.label:SetJustifyH("LEFT")
            tg.label:SetText(label)
            tg:SetChecked(isOn() and true or false)
            tg:SetScript("OnClick", function(sel)
                ns.PlaySound(1)
                setOn(not isOn())
                sel:SetChecked(isOn() and true or false)
                QB:SyncSettings()
                if ns.ApplyTabVisibility then ns.ApplyTabVisibility() end
            end)
            ty = ty - SET_ROW_H
            return tg
        end

        local TAB_LABEL = {
            Dungeons = "5人本", Raids = "团本", Professions = "专业", Explore = "探索",
            Collections = "藏品", Factions = "声望", Bis = "BIS配装", Tier = "职业指南",
            PvP = "PvP", Gear = "装备库", QuestSearch = "搜索",
        }
        local function tabLabel(k)
            local t = TAB_LABEL[k]
            if not t then return k end
            return L[t]
        end

        local function mkSetOn(key)
            return function(v)
                local tabs = ns.QuickCfg().tabs
                if not v then
                    local left = 0
                    for _, k in ipairs(ns.QUICK_TABS) do
                        if k ~= key and tabs[k] ~= false
                            and (ns.LoadForeverPages or k == "Dungeons" or k == "Raids") then
                            left = left + 1
                        end
                    end
                    if left == 0 then v = true end
                end
                local wasOn = tabs[key] ~= false
                local m = ns.ModuleDesc(key)
                local before = (m and ns.ModuleWant(m)) and true or false
                tabs[key] = v
                if m and wasOn ~= (v ~= false) then
                    local want = ns.ModuleWant(m) and true or false
                    if type(C_AddOns) == "table" then
                        if want and C_AddOns.EnableAddOn then
                            pcall(C_AddOns.EnableAddOn, m.addon)
                        elseif not want and C_AddOns.DisableAddOn then
                            pcall(C_AddOns.DisableAddOn, m.addon)
                        end
                    end
                    if ns.ConfirmReload then
                        local name = tabLabel(key)
                        if before and not want then
                            ns.ConfirmReload(format(L["「%s」已关闭，重载后整套不再加载"], name))
                        elseif want and not before then
                            ns.ConfirmReload(format(L["「%s」已开启，重载界面后生效"], name))
                        end
                    end
                end
            end
        end

        local vis = {}
        for _, def in ipairs({
            { key = "Dungeons",    label = L["5人本"] },
            { key = "Raids",       label = L["团本"] },
            { key = "Professions", label = L["专业"] },
            { key = "Explore",     label = L["探索"] },
            { key = "Collections", label = L["藏品"] },
            { key = "Factions",    label = L["声望"] },
            { key = "Bis",         label = L["BIS配装"] },
            { key = "Tier",        label = L["职业指南"] },
            { key = "PvP",         label = L["PvP"] },
            { key = "Gear",        label = L["装备库"] },
            { key = "QuestSearch", label = L["搜索"] },
        }) do
            if (ns.LoadForeverPages or def.key == "Dungeons" or def.key == "Raids")
                and ns.ModuleGateOK(def.key) then
                vis[#vis + 1] = def
            end
        end
        for i = 1, #vis, 2 do
            local m, n2 = vis[i], vis[i + 1]
            local gm = function() return ns.QuickCfg().tabs[m.key] ~= false end
            if n2 then
                local gn = function() return ns.QuickCfg().tabs[n2.key] ~= false end
                set.tabs[m.key], set.tabs[n2.key] = TogglePair(tabCard, ty,
                    m.label, gm, mkSetOn(m.key), n2.label, gn, mkSetOn(n2.key))
                ty = ty - SET_ROW_H
            else
                set.tabs[m.key] = TabRow(m.label, gm, mkSetOn(m.key))
            end
        end

        set.tabCard = tabCard
        tabCard:SetHeight(8 - ty)
        y = y + ty - 18
    end

    if not self.cardBg then
        local card = CreateFrame("Frame", nil, pop)
        if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
            local base, border = ns.hui.BuildRoundedBG(card, 8, ns.hui.layer.L2, "both", true, 1)
            if skin then skin.Card(card, base, border, nil, true) end
        else
            local bg = card:CreateTexture(nil, "BACKGROUND")
            bg:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.21, 0.22, 0.25, 1))
            bg:SetPoint("TOPLEFT", card, "TOPLEFT", 0, 0)
            bg:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", 0, 0)
        end
        self.cardBg = card
    end
    self.cardBg:ClearAllPoints()
    self.cardBg:SetPoint("TOPLEFT", pop, "TOPLEFT", 6, y)
    self.cardBg:SetPoint("TOPRIGHT", pop, "TOPRIGHT", -6, y)
    local host = self.cardBg
    local hy = -10

    local function Header(text)
        local fs = Fs(host, self.FS_AUX, C_DIM)
        fs:SetPoint("TOPLEFT", host, "TOPLEFT", SET_PAD - 6, hy)
        fs:SetText(text)
        hy = hy - SET_HDR_H
    end

    local function ToggleRow(label, isOn, setOn)
        local tg = Toggle(host)
        tg:SetPoint("TOPLEFT", host, "TOPLEFT", SET_PAD - 6, hy)
        tg.label:ClearAllPoints()
        tg.label:SetPoint("LEFT", tg, "RIGHT", 6, 0)
        tg.label:SetJustifyH("LEFT")
        tg.label:SetText(label)
        tg:SetChecked(isOn() and true or false)
        tg:SetScript("OnClick", function(self)
            ns.PlaySound(1)
            setOn(not isOn())
            self:SetChecked(isOn() and true or false)
            QB:SyncSettings()
            QB:Apply()
        end)
        hy = hy - SET_ROW_H
        return tg
    end

    local function ToggleRow2(aLabel, aIsOn, aSetOn, bLabel, bIsOn, bSetOn)
        local at, bt2 = TogglePair(host, hy, aLabel, aIsOn, aSetOn, bLabel, bIsOn, bSetOn)
        hy = hy - SET_ROW_H
        return at, bt2
    end

    do
        local hfs = Fs(host, self.FS_AUX, C_DIM)
        hfs:SetPoint("TOPLEFT", host, "TOPLEFT", SET_PAD - 6, hy)
        hfs:SetText(L["快捷按钮栏"])
        set.on = Toggle(host)
        set.on:ClearAllPoints()
        set.on:SetPoint("TOPLEFT", host, "TOPLEFT", SET_COL2_X, hy)
        set.on:SetChecked(ns.QuickCfg().on and true or false)
        set.on:SetScript("OnClick", function(self)
            ns.PlaySound(1)
            ns.QuickCfg().on = not (ns.QuickCfg().on and true)
            self:SetChecked(ns.QuickCfg().on and true or false)
            QB:SyncSettings()
            QB:Apply()
        end)
        hy = hy - SET_HDR_H
    end

    local dropBaseY = hy
    local blocks = {}

    local function Relayout()
        local y = dropBaseY
        for k = 1, #blocks do
            local b = blocks[k]
            if b.show() then
                b.label:Show()
                b.label:ClearAllPoints()
                b.label:SetPoint("TOPLEFT", host, "TOPLEFT", SET_PAD - 6, y)
                b.btn:Show()
                b.btn:ClearAllPoints()
                b.btn:SetPoint("TOPLEFT", host, "TOPLEFT", 8, y - SET_HDR_H)
                y = y - SET_HDR_H - SET_ROW_H
            else
                b.label:Hide()
                b.btn:Hide()
            end
        end
        hy = y
        host:SetHeight(8 - y)
        if ns.LayoutSettingsStack then ns.LayoutSettingsStack() end
    end

    do
        local groups = {}
        groups[#groups + 1] = { key = "raid", label = L["团本"] }
        groups[#groups + 1] = { key = "dungeon", label = L["副本"] }
        if ns.LoadForeverPages then
            local function ProfMode()
                local m = ns.QuickCfg().profMode
                if m ~= "all" then m = "learned" end
                return m
            end
            groups[#groups + 1] = {
                key = "prof", label = L["专业"],
                subs = {
                    { key = "learned", label = L["只看已学"],
                        get = function() return ProfMode() == "learned" end,
                        set = function() ns.QuickCfg().profMode = "learned" end },
                    { key = "all", label = L["全部"],
                        get = function() return ProfMode() == "all" end,
                        set = function() ns.QuickCfg().profMode = "all" end },
                    { key = "crate", label = L["板条箱"],
                        get = function() return ns.QuickCfg().profCrate end,
                        set = function()
                            local q = ns.QuickCfg()
                            q.profCrate = not (q.profCrate and true)
                        end },
                },
            }
            groups[#groups + 1] = {
                key = "explore", label = L["探索"],
                subs = {
                    { key = "books", label = L["40本书"] },
                    { key = "bag", label = L["睡袋"] },
                },
                get = function(k) return ns.QuickCfg().expl[k] end,
                set = function(k)
                    local e = ns.QuickCfg().expl
                    e[k] = not (e[k] and true)
                end,
            }
            groups[#groups + 1] = {
                key = "tier", label = L["职业指南"],
                subs = {
                    { key = "class", label = L["本职业"] },
                    { key = "bis", label = L["团本前装备推荐"] },
                    { key = "prep", label = L["团本前推荐任务"] },
                    { key = "look", label = L["T1 套装"] },
                    { key = "raidcons", label = L["团本物资"] },
                },
                get = function(k) return ns.QuickCfg().tier[k] end,
                set = function(k)
                    local t = ns.QuickCfg().tier
                    t[k] = not (t[k] and true)
                end,
            }
        end

        local hfs = Fs(host, self.FS_AUX, C_DIM)
        hfs:SetText(L["显示分组"])

        local bt = CreateFrame("Button", nil, host, "BackdropTemplate")
        bt:SetSize(192, 24)
        bt.__huiKeepTextColor = true
        if ns.hui and ns.hui.SkinButton then ns.hui.SkinButton(bt) end
        local bfs = Fs(bt, 13, C_TEXT)
        bfs:SetPoint("LEFT", bt, "LEFT", 10, 0)
        bfs:SetPoint("RIGHT", bt, "RIGHT", -22, 0)
        bfs:SetJustifyH("LEFT")
        local arw = Fs(bt, 12, C_DIM)
        arw:SetPoint("RIGHT", bt, "RIGHT", -8, 0)
        arw:SetText("\226\150\188")

        local function Summary()
            local on = {}
            for i = 1, #groups do
                if ns.QuickCfg().groups[groups[i].key] then
                    on[#on + 1] = groups[i].label
                end
            end
            if #on == 0 then return L["未选择"] end
            if #on == #groups then return L["全部分组"] end
            return table.concat(on, "、")
        end

        local function Paint()
            bfs:SetText(Summary())
            if ns.QuickCfg().on then
                bt:Enable()
                bfs:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TEXT[1], C_TEXT[2], C_TEXT[3]))
            else
                bt:Disable()
                bfs:SetTextColor(_G.DF_NS.VisualComp.RGB(C_DIM[1], C_DIM[2], C_DIM[3]))
            end
            arw:SetTextColor(_G.DF_NS.VisualComp.RGB(C_DIM[1], C_DIM[2], C_DIM[3]))
        end

        local OpenGroup, MenuItems

        OpenGroup = function(g)
            if not (g.subs and ns.hui and ns.hui.ShowSubMenu) then return end
            local list = {}
            for i = 1, #g.subs do
                local s = g.subs[i]
                local get = s.get or g.get
                local set = s.set or g.set
                list[i] = {
                    text = s.label,
                    checked = (get and get(s.key)) and true or false,
                    func = function()
                        ns.PlaySound(1)
                        if set then set(s.key) end
                        Paint()
                        QB:SyncSettings()
                        QB:Apply()
                        ns.hui.ShowMenu(MenuItems(), { owner = bt, anchor = bt })
                        OpenGroup(g)
                    end,
                }
            end
            ns.hui.ShowSubMenu(list, { owner = bt, anchor = bt })
        end

        MenuItems = function()
            local list = {}
            for i = 1, #groups do
                local g = groups[i]
                local subFn
                if g.subs then subFn = function() OpenGroup(g) end end
                list[i] = {
                    text = g.label,
                    checked = ns.QuickCfg().groups[g.key] and true or false,
                    sub = subFn,
                    func = function()
                        ns.PlaySound(1)
                        local gg = ns.QuickCfg().groups
                        gg[g.key] = not (gg[g.key] and true)
                        Paint()
                        QB:SyncSettings()
                        QB:Apply()
                        ns.hui.ShowMenu(MenuItems(), { owner = bt, anchor = bt })
                    end,
                }
            end
            return list
        end

        bt:SetScript("OnClick", function(self)
            ns.PlaySound(1)
            if not (ns.hui and ns.hui.ShowMenu) then return end
            Paint()
            ns.hui.ShowMenu(MenuItems(), { owner = self, anchor = self })
        end)

        blocks[#blocks + 1] = {
            label = hfs,
            btn = bt,
            show = function() return true end,
        }
        set.repaint = set.repaint or {}
        set.repaint[#set.repaint + 1] = Paint
        Paint()
    end

    Relayout()
    set.repaint = set.repaint or {}
    set.repaint[#set.repaint + 1] = Relayout

    if self.cardBg then self.cardBg:SetHeight(8 - hy) end

    self.set, self.setBuilt = set, true
    return true
end

function QB:SyncSettings()
    if not self:EnsureSettings() then return end
    local cfg = ns.QuickCfg()
    local set = self.set

    local function Gate(tg)
        if cfg.on then tg:Enable() else tg:Disable() end
    end

    set.on:SetChecked(cfg.on and true or false)
    for k, tg in pairs(set.tabs or {}) do
        tg:SetChecked(cfg.tabs[k] ~= false)
    end
    for i = 1, #(set.repaint or {}) do
        set.repaint[i]()
    end
end

ns.Init(function()
    QB:Boot()

    local ev = CreateFrame("Frame")
    ev:RegisterEvent("PLAYER_LEVEL_UP")
    ev:RegisterEvent("PLAYER_ENTERING_WORLD")
    ev:RegisterEvent("SKILL_LINES_CHANGED")
    pcall(ev.RegisterEvent, ev, "ZONE_CHANGED_NEW_AREA")
    pcall(ev.RegisterEvent, ev, "ZONE_CHANGED")
    local zoneJob
    ev:SetScript("OnEvent", function(_, event)
        if event == "ZONE_CHANGED" or event == "ZONE_CHANGED_NEW_AREA" then
            if zoneJob then zoneJob:Cancel() end
            zoneJob = C_Timer.After(0.6, function()
                zoneJob = nil
                if QB.built then QB:Render() end
            end)
            return
        end
        C_Timer.After(0, function()
        if QB.built then QB:Render() end
        local mf = ns.MainFrame
        if mf and mf.IsShown and mf:IsShown() and not QB.built then QB:Boot() end
        end)
    end)
    QB.events = ev
end)
