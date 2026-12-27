"""Exercise the main window, dungeon and raid UI in a Lua 5.1 frame environment.

Run this file with Python + lupa. No client files or player data are read.
"""
from pathlib import Path

from lupa.lua51 import LuaRuntime

ROOT = Path(__file__).resolve().parents[2]
CORE = ROOT / "DungeonsForever" / "Core"


def run(forever=True, saved_skin=False, atlas=True, scenario=None):
    """The scenario runs with the real Core, Hui and ForeverSkin modules loaded."""
    vm = LuaRuntime()
    vm.globals().FOREVER = forever
    vm.globals().PRE = saved_skin
    vm.globals().ATLAS = atlas
    vm.globals().read_core = lambda name: (CORE / (name + ".lua")).read_bytes()
    vm.execute(ENV + (WINDOW if scenario is None else scenario) + CHECK_LOG,
               name="@window_smoke.lua")


ENV = r"""
local function noop() end
local log={}
local report=print
print=function(msg) log[#log+1]=tostring(msg) end
local registry, init = {}, {}
local hooks=0
local ctrl={}
local function obj(kind,parent,name)
    local o={kind=kind,parent=parent,name=name,shown=true,script={},pts={},regions={},children={}}
    if kind=="tex" or kind=="fs" or kind=="mask" then o.CreateTexture=false end
    registry[#registry+1]=o
    if parent then
        local region=kind=="tex" or kind=="fs" or kind=="mask"
        local list=region and parent.regions or parent.children
        list[#list+1]=o
    end
    return setmetatable(o,{__index=ctrl})
end
function ctrl:CreateTexture(name,layer,template,z)
    local t=obj("tex",self)
    t.layer,t.z=layer,z
    return t
end
function ctrl:CreateLine() return obj("tex",self) end
function ctrl:SetStartPoint(...) self.startPt={...} end
function ctrl:SetEndPoint(...) self.endPt={...} end
function ctrl:SetThickness(size) self.thickness=size end
function ctrl:SetColorTexture(...) self.fillColor={...} end
function ctrl:CreateFontString() return obj("fs",self) end
function ctrl:SetPoint(anchor,...)
    for i,p in ipairs(self.pts) do
        if p[1]==anchor then self.pts[i]={anchor,...}; return end
    end
    self.pts[#self.pts+1]={anchor,...}
end
function ctrl:ClearAllPoints() self.pts={} end
function ctrl:SetSize(w,h) self.w=w self.h=h end
function ctrl:SetWidth(w) self.w=w end
function ctrl:SetHeight(h) self.h=h end
function ctrl:GetWidth() return self.w or 0 end
function ctrl:GetHeight() return self.h or 0 end
function ctrl:SetText(t) self.t=t end
function ctrl:GetStringHeight() return 14 end
function ctrl:GetStringWidth() return self.t and #self.t*5 or 0 end
function ctrl:GetUnboundedStringWidth() return self:GetStringWidth() end
function ctrl:IsTruncated() return self:GetWidth()>0 and self:GetUnboundedStringWidth()>self:GetWidth() end
function ctrl:GetText() return self.t or (self.kind=="EditBox" and "" or nil) end
function ctrl:SetFontString(s) self.fs=s end
function ctrl:GetFontString() return self.fs end
function ctrl:SetTextColor(...) self.c={...} end
function ctrl:SetVertexColor(...) self.c={...} end
function ctrl:SetHitRectInsets(...) self.hit={...} end
function ctrl:SetShown(v) self.shown=v end
function ctrl:IsShown() return self.shown end
function ctrl:Hide() self.shown=false end
function ctrl:Show() self.shown=true end
function ctrl:SetFrameLevel(lv) self.lv=lv end
function ctrl:GetFrameLevel() return self.lv or 5 end
function ctrl:GetParent() return self.parent end
function ctrl:SetScript(k,v) self.script[k]=v end
function ctrl:HookScript(k,v)
    hooks=hooks+1
    local prev=self.script[k]
    self.script[k]=function(...) if prev then prev(...) end v(...) end
end
function ctrl:SetEnabled(v) self.enabled=v end
setmetatable(ctrl,{__index=function(self,k)
    if k:match("^Set") or k:match("^Enable") or k:match("^Register") or k:match("^Disable") then return noop end
end})
function CreateFrame(kind,name,parent) return obj(kind,parent,name) end
function GetLocale() return "zhCN" end
UIParent=CreateFrame("Frame","UIParent")
SlashCmdList={}
tinsert=table.insert
UISpecialFrames={}
function ctrl:Raise() end
function ctrl:GetVerticalScroll() return self.scroll or 0 end
function ctrl:SetVerticalScroll(y) self.scroll=y end
function ctrl:GetVerticalScrollRange() return 0 end
function ctrl:HasFocus() return false end
function ctrl:ClearFocus() end
function ctrl:GetTop() return 700 end
function ctrl:GetBottom() return 100 end
function ctrl:GetLeft() return 0 end
function ctrl:GetRight() return self:GetWidth() end
function ctrl:GetCenter() return 640,360 end
function ctrl:GetThumbTexture() return self.thumb end
function ctrl:SetThumbTexture(v) self.thumb=type(v)=="table" and v or self:CreateTexture() end
function ctrl:GetValue() return self.val or 0 end
function ctrl:SetValue(v) self.val=v end
function ctrl:GetMinMaxValues() return 0,100 end
GameTooltip=CreateFrame("GameTooltip")
GameTooltip.ClearLines=noop
GameTooltip.AddLine=noop
GameTooltip.AddDoubleLine=noop

DungeonsForeverDB={dungeon={subTab="Dungeons"}, libHUI={colorTheme="pink",windowSkin=PRE and "forever" or nil}}
local ns={L=setmetatable({},{__index=function(_,k) return k end}), DL=function(s) return s end, FONT="Default"}

function ctrl:GetObjectType() return self.kind=="tex" and "Texture" or self.kind=="fs" and "FontString" or self.kind end
function ctrl:GetName() return self.name end
function ctrl:SetAtlas(id) assert(ATLAS,"missing atlas") self.atlas=id end
function ctrl:GetAtlas() return self.atlas end
function ctrl:SetTexture(id) self.texture=id end
function ctrl:GetTexture() return self.texture end
function ctrl:GetTextColor() return unpack(self.c or {1,1,1,1}) end
function ctrl:GetVertexColor() return self:GetTextColor() end
function ctrl:GetAlpha() return self.alpha or 1 end
function ctrl:GetFrameStrata() return "HIGH" end
function ctrl:SetAlpha(a) self.alpha=a end
function ctrl:GetScale() return 1 end
function ctrl:GetEffectiveScale() return 1 end
function ctrl:IsMouseOver() return false end
function ctrl:GetFont() return unpack(self.font or {"Default",14,""}) end
function ctrl:SetFont(path,h,flags) self.font={path,h,flags or ""};return true end
GameFontNormal={GetFont=function() return "GameFont",12,"" end}
function ctrl:GetChecked() return self.checked or false end
function ctrl:SetChecked(on) self.checked=on end
function ctrl:IsEnabled() return self.enabled~=false end
function ctrl:GetScript(k) return self.script[k] end
function ctrl:GetRegions() return unpack(self.regions) end
function ctrl:GetChildren() return unpack(self.children) end
function ctrl:GetPoint(i) return unpack(self.pts[i or 1] or {}) end
function ctrl:GetNumPoints() return #self.pts end
function ctrl:GetShadowColor() return unpack(self.shadow or {0,0,0,0}) end
function ctrl:GetShadowOffset() return unpack(self.off or {0,0}) end
function ctrl:SetShadowColor(...) self.shadow={...} end
function ctrl:SetShadowOffset(...) self.off={...} end
function ctrl:IsVisible() return self.shown end
function ctrl:IsObjectType(t) return self:GetObjectType()==t end
function ctrl:CreateMaskTexture() return obj("mask",self) end
function ctrl:AddMaskTexture() end
function ctrl:RemoveMaskTexture() end
function ctrl:GetBackdrop() return self.bd end
function ctrl:GetBackdropBorderColor() return 1,1,1,1 end
function ctrl:GetBackdropColor() return 1,1,1,1 end
function ctrl:SetBackdrop(b) self.bd=b end
function CreateColor(...) return {...} end
function hooksecurefunc(obj,name,h)
    if type(obj)=="string" then return end
    hooks=hooks+1
    local fn=obj[name] or noop
    obj[name]=function(...) fn(...) h(...) end
end
format=string.format
C_Timer={After=function(s,fn) fn() end}
C_Texture={GetAtlasInfo=function(id) if ATLAS then return {width=32,height=32} end end}
-- Test ownership of the metal pieces, without guessing any client UV coordinates.
local layouts=0
NineSliceUtil={}
function NineSliceUtil.ApplyLayoutByName(container, layout)
    assert(ATLAS and layout=="ButtonFrameTemplateNoPortrait")
    layouts=layouts+1
    for _,key in ipairs({"TopLeftCorner","TopRightCorner","BottomLeftCorner","BottomRightCorner",
                         "TopEdge","BottomEdge","LeftEdge","RightEdge"}) do
        local tex=container:GetNineSlicePiece(key)
        tex:SetAtlas("test-metal-"..key)
    end
end
function GetBuildInfo() return "1.60.1", "71619", "", FOREVER and 16001 or 38002 end
function InCombatLockdown() return false end
function wipe(t) for k,v in pairs(t) do t[k]=nil end return t end
function GetPhysicalScreenSize() return 1920,1080 end

local function loadPart(name)
    assert(loadstring(read_core(name), "@"..name..".lua"))("DungeonsForever",ns)
end
DF_Locale=GetLocale
loadPart("Core")
ns.Init=function(fn) init[#init+1]=fn end
ns.QuickCfg=function() return {tabs={}} end
ns.ModuleOn=function() return true end
ns.PlaySound=noop
loadPart("ForeverSkin")
local huiInit=#init+1
loadPart("Hui")
local hui=ns.hui
local skin=ns.ForeverSkin
local function initTheme()
    init[huiInit]()
end
"""

CHECK_LOG = r"""
assert(#log==0, table.concat(log,"\n"))
"""

WINDOW = r"""
loadPart("DungeonUI")
loadPart("RaidUI")
loadPart("MainFrame")
initTheme()
local active=FOREVER and PRE
assert((skin and skin.IsActive() or false)==active)
local function change(v)
    assert(skin.SetActive(v))
    active=skin.IsActive()
    assert(active==v)
    assert((DungeonsForeverDB.libHUI.windowSkin=="forever")==active)
end
local u=ns.DungeonUI
local main=ns.MainFrame
local title,sub,close,settings,oldClose
for _,w in ipairs(registry) do
    if w.parent==main and w.kind=="fs" and w.t=="无限副本手册" then title=w end
    if w.parent==main and w.kind=="fs" and w.t=="DungeonsForever" then sub=w end
    if w.parent==main and w.kind=="Button" and w.pts[1] then
        if w.pts[1][4]==0 or w.pts[1][4]==-4 then close=w end
        if w.pts[1][4]==-60 or w.pts[1][4]==-66 then settings=w end
    end
end
for _,tex in ipairs(close.regions) do
    if tex.texture and tostring(tex.texture):find("YY_close",1,true) then oldClose=tex end
end
local function header(native)
    assert(#title.pts==1 and title.pts[1][1]==(native and "TOP" or "TOPLEFT"))
    assert(#sub.pts==1 and sub.pts[1][1]==(native and "TOPLEFT" or "LEFT"))
    assert(#close.pts==1 and close.w==(native and 28 or 32) and close.hit[1]==(native and 0 or -3))
    assert(settings.pts[1][4]==(native and -60 or -66))
    assert(main.w==1000 and main.h==708)
    assert(title.font[2]==(native and 14 or 15))
    assert(title.font[1]==(native and "GameFont" or ns.FONT))
    assert(title:GetShadowOffset()==(native and 1 or 0))
    if native then
        assert(settings.__dfLook.art.iconPlate:IsShown())
        if ATLAS then assert(main.__dfLook.art.metalTopEdge.layer=="OVERLAY") end
    end
    assert(oldClose:IsShown()==not native, "wrong close icon")
    if FOREVER then
        for tex in pairs(main.__dfLook.original or {}) do
            assert(tex:IsShown()==not native, "HUI frame visibility is stale")
        end
    end
    if FOREVER and native then
        ns.options=ns.options or {}
        ns.options.huiAlpha=0.475
        hui.ApplyMainAlpha()
        assert(math.abs(main.__dfLook.ground:GetAlpha()-0.48)<0.001)
        ns.options.huiAlpha=0.95
        hui.ApplyMainAlpha()
    end
    if FOREVER and ATLAS and native then
        assert(layouts>0, "missing native window layout")
    end
    for _,tex in ipairs(main.regions) do
        if tex.atlas and tex.atlas:find("test-metal-",1,true) then
            assert(tex:IsShown()==native, "metal frame survived a switch")
        end
    end
end
header(active)
ns.BuildAppearanceCard()
local colorPicker
for _,w in ipairs(registry) do
    if w.kind=="Button" and w.fs and (w.fs.t==hui.palette.pink.name or w.fs.t=="魔兽世界：无限") then colorPicker=w end
end
assert(colorPicker,"Missing theme picker")
local dg=ns.DungeonModule
local rebuilds=0
function UnitLevel() return 20 end
ns.OpenPerf={Begin=noop,Mark=noop}
ns.DungeonData={dungeons={
    {id="low", name="地城", nameEn="Deadmines", levelMin=17, levelMax=26},
    {id="high", name="未开放", nameEn="Future dungeon", levelMin=25, levelMax=35},
}}
dg.QuestProgress=function() return 0,0 end
local buildList=dg.BuildList
dg.BuildList=function() rebuilds=rebuilds+1; return buildList() end
u:Build()
assert(u.built and #u.subTabs==(FOREVER and 11 or 2))
-- Raid details use the dungeon page with the Raid button selected.
u:SetSubCapsule("Raids")
assert(rebuilds==1 and u.dungeonSearchEdit)
u.dungeonSearchEdit:SetText("DeadMines")
u.dungeonSearchEdit.script.OnTextChanged(u.dungeonSearchEdit)
assert(u.dungeonSearchText=="deadmines" and rebuilds==2)
dg.EnsureDetailBuilt()
dg.BuildDetailTabs()
dg.BuildDetailLootView()
assert(u.dungeonLootBossDd.fs.pts[1][2]==(active and -8 or 0))
local longBoss="Kazzak the Supreme"
u.lootView="card"
u.dungeonLootBoss=longBoss
dg.ApplyLootDropdownChrome()
local bossLabel="BOSS："..dg.FitText(longBoss,14,112)
dg.EnsureLootBar()
local row=dg.NewLootSideRow(u.dungeonDetail)
row.script.OnEnter(row)
row.script.OnLeave(row)
assert(u.dungeonLootBar and u.dungeonTabBtns.loot)
assert(u.dungeonLootViewBtns[1] and u.dungeonLootViewBtns[2])
dg.EnsureQuestLane()
assert(u.dungeonQDetBar)
local guideCard=CreateFrame("Frame",nil,u.panel)
guideCard.inner=CreateFrame("ScrollFrame",nil,guideCard)
local guideBar=dg.GuideBar(guideCard, nil,800,200)
assert(guideBar and guideBar.thumb)
local raid=ns.RaidModule
raid.BuildSets(u.raidPage)
RAID_CLASS_COLORS={DRUID={r=1,g=0.49,b=0.04}}
ns.DB().raid={setFilter="DRUID"}
raid.PaintDropButton()
local druidR,druidG,druidB=ns.VisualComp.RGB(1,0.49,0.04)
assert(raid.ddBtn:GetFontString().pts[1][2]==(active and -8 or 0))
raid.cards={}
for i=1,2 do
    local card=u.dungeonListPool.card[i]
    assert(card and card.__upcoming==(i==2))
    assert(card.__active==(i==1))
    local rc=raid.NewCard(u.raidPage)
    raid.cards[i]=rc
    raid.PaintCard(rc, {name="Raid "..i,first=i==1,size=10}, {1,.8,0})
end
if FOREVER then
    local rails={}
    for _,bar in ipairs(registry) do
        if bar.__dfLook and bar.__dfLook.role=="scroll" then
            rails[#rails+1]=bar
        end
    end
    assert(#rails>=4, "missing detail or guide scrollbar")
    local custom=ns.CreateButton(u.panel)
    custom:SetSize(100,22)
    local function checkButton(frameless)
        local art=custom.__dfLook.art
        local face=art and art.face and art.face:IsShown() or false
        assert(face==(active and not frameless), "wrong native button face")
        for _,tex in ipairs(custom.__huiCap) do
            assert(tex:IsShown()==(not active and not frameless), "wrong HUI button face")
        end
    end
    local count,hookCount
    for i=1,60 do
        local frameless=math.floor((i-1)/2)%2==1
        hui.SetButtonFrameless(custom,frameless)
        checkButton(frameless)
        change(not active)
        checkButton(frameless)
        header(active)
        assert(u.dungeonLootBossDd.fs.pts[1][2]==(active and -8 or 0))
        assert(u.dungeonLootBoss==longBoss and u.dungeonLootBossDd.__huiSelected)
        local shown=u.dungeonLootBossDd:GetText()
        assert(shown==(active and dg.FitText("BOSS："..longBoss,14,122) or bossLabel))
        assert(raid.ddBtn:GetFontString().pts[1][2]==(active and -8 or 0))
        for _,bar in ipairs(rails) do
            for tex in pairs(bar.__dfLook.original) do
                assert(tex:IsShown()==not active, "wrong scroll rail or thumb visibility")
            end
        end
        local fs=raid.ddBtn:GetFontString()
        assert(fs.c[1]==druidR and fs.c[2]==druidG and fs.c[3]==druidB, "class color changed")
        assert(colorPicker.enabled==not active)
        assert(colorPicker.fs.t==(active and "魔兽世界：无限" or hui.palette.pink.name))
        assert(u.subCtrl.slider:IsShown()==not active)
        assert(u.subCtrl.shadow:IsShown()==not active)
        assert(not u.subCtrl.slider:GetScript("OnUpdate"))
        assert(u.subTabs[2].button.fs.c[3]==1)
        local top=u.subTabs[1].button
        assert(top.fs.c[3]==(active and 129/255 or .63))
        assert(top:GetHeight()==(active and 26 or 20))
        assert(top.fs.font[2]==(active and 13 or 14))
        assert(u.panel.pts[1][5]==(active and -53 or -44))
        assert(u.subTabs[2].button.pts[1][4]==(active and 3 or 0))
        assert(top:GetParent():GetWidth()<=960)
        if active then
            top.script.OnEnter(top)
            assert(top.fs.c[3]==1,"tab hover must turn white")
            top.script.OnLeave(top)
            assert(top.fs.c[3]==129/255,"tab hover did not end")
            assert(top.__dfLook.art.a.pts[1][5]==-3)
            assert(top.fs.pts[1][5]==4 and u.subTabs[2].button.fs.pts[1][5]==6)
            assert(u.subTabs[2].button.__dfLook.art.a.pts[1][5]==0)
        else
            for _,t in ipairs(u.subCtrl.slider.regions) do
                assert(t.c[2]==hui.ACCENT[2] and t.c[3]==hui.ACCENT[3],"original selection pill not restored")
            end
        end
        local quest=u.dungeonTabBtns.quest
        quest.script.OnEnter(quest)
        quest.script.OnLeave(quest)
        if active then
            assert(quest.fs.c[3]==129/255, "unselected native tab lost muted color")
        end
        for _,cards in ipairs({u.dungeonListPool.card,raid.cards}) do
            assert(cards[1].name.c[3]==(active and hui.ACCENT[3] or 1))
            if active then assert(cards[2].name.c[3]>.7,"dimmed title unreadable")
            else assert(cards[2].name.c[3]==.63) end
        end
        local upcoming=u.dungeonListPool.card[2]
        assert(upcoming.dim:GetAlpha()==(active and .65 or 1))
        assert(upcoming.meta.font[2]==(active and 12 or 14))
        assert(upcoming.name.font[2]==(active and 15 or 16))
        assert(upcoming.meta.pts[1][5]==(active and 5 or 3))
        assert(top.fs.font[1]==ns.FONT,"Chinese navigation face")
        assert(not top.__dfLook.art.a.__dfAtlas,"heavy tab cap")
        assert(u.dungeonListPool.hdr[1].hint.font[2]==(active and 12 or 14))
        assert(DungeonsForeverDB.libHUI.colorTheme=="pink")
        assert(DungeonsForeverDB.dungeon.subTab=="Dungeons")
        assert(rebuilds==2 and u.dungeonSearchText=="deadmines")
        if i==2 then count,hookCount=#registry,hooks end
        if i>2 then
            assert(count==#registry, "Skin switch created extra frames or regions")
            assert(hookCount==hooks, "Skin switch attached extra callbacks")
        end
    end
else
    assert(not skin)
end
main:Show()
close.script.OnClick(close)
assert(not main:IsShown())
report("window/raid/detail/toggle OK",FOREVER,PRE,ATLAS,#registry,hooks)
"""


if __name__ == "__main__":
    run(True, False, True)
    run(True, True, True)
    run(True, False, False)
    run(True, True, False)
    run(False, False, False)
