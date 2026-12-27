"""Exercise real settings pages with Chinese-width text and skin round trips."""
from window_smoke import run

SCENARIO=r"""
-- Existing game previews reference mandatory Legacy atlases directly.
-- Keep those available while optional skin art is absent.
if not ATLAS then
    local originalSetAtlas=ctrl.SetAtlas
    function ctrl:SetAtlas(name)
        if name:find("Legacy") or name=="raid" or name=="dungeon"
            or name=="Talents-Main-Ring-c60" or name=="talents-node-circle-gray"
            or name=="spellbook-item-iconframe" then self.atlas=name
        else originalSetAtlas(self,name) end
    end
end
local source = read_core("SettingsUI") .. "\nreturn H, SW, tabFrames, navButtons, tabButtons, searchBox, pages, function() return win,searchBox,contentScroll end"
local H,SW,tabs,nav,buttons,_,pages,get=assert(loadstring(source,"@SettingsUI.lua"))("DungeonsForever",ns)
initTheme()
local config = {tabs={},groups={}}
ns.QuickCfg=function() return config end
function ctrl:ClearLines() end
function ctrl:NumLines() return 0 end
function ctrl:AddLine() end
function ctrl:AddDoubleLine() end
function GetItemInfo() return "item" end
SW.Open()
local win,search,scroll=get()
function ctrl:IsObjectType(t) return (t=="Frame" and self.kind=="Button") or self:GetObjectType()==t end
function ctrl:SetWordWrap(b) self.wrap=b end
function ctrl:GetUnboundedStringWidth()
   local s=tostring(self.t or ""):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
   local w=0
   for c in s:gmatch("[^\128-\191]") do w=w+(c:byte()<128 and .6 or 1) end
   return w*select(2,self:GetFont())
end
function ctrl:GetStringWidth() local v=self:GetUnboundedStringWidth() return self.w and self.w>0 and math.min(v,self.w) or v end
function ctrl:GetStringHeight()
   local n=(self.wrap~=false and self.w and self.w>0) and math.ceil(self:GetUnboundedStringWidth()/self.w) or 1
   return math.max(1,n)*(select(2,self:GetFont())+2)
end

local pageCount=0
local function eachPage(fn)
    for _,p in ipairs(pages) do
        for i,tab in ipairs(p.tabs) do
            fn(H.ensureFrame(p,i),p.key,i)
        end
    end
end
local original={}
local function verify(page,key,index)
    local native=skin.IsActive()
    local body=page.__body
    local function geometry(f)
        local pt=f.pts[1]
        local sig=table.concat({f:GetHeight(),f:GetWidth(),pt and pt[4] or 0,pt and pt[5] or 0},"/")
        if not native then
            if original[f] then assert(original[f]==sig,key.." geometry drift") end
            original[f]=sig
        end
    end
    geometry(page)
    local bottom={}
    for _,b in ipairs(body.children) do
        if b.__isSection then
            geometry(b)
            local x,y=b.pts[1][4],-b.pts[1][5]
            assert(not bottom[x] or y>=bottom[x],key.." section overlap")
            bottom[x]=y+b:GetHeight()
            assert(bottom[x]<=body:GetHeight(),key.." scroll range")
            local cols={}
            for _,r in ipairs(b.children) do
                if r.__h then
                    geometry(r)
                    local rx,ry=r.pts[1][4],-r.pts[1][5]
                    assert(not cols[rx] or ry>=cols[rx],key.." rows collide")
                    cols[rx]=ry+r:GetHeight()
                    assert(cols[rx]<=b:GetHeight(),key.." below border")
                    if native then
                        local label=r.__labelFS
                        if label and label:GetText()=="大地图窗口缩放" then
                            assert(label:GetUnboundedStringWidth()<=label:GetWidth(),"lost fit after hidden skin switch")
                        end
                        for _,fs in ipairs(r.regions) do
                            local pt=fs.pts[1]
                            if fs.kind=="fs" and pt and pt[1]=="TOPLEFT" then
                                local top=pt[2]==label and label:GetStringHeight()+8 or 4
                                assert(top+fs:GetStringHeight()<=r:GetHeight(),key.." "..(r.__label or fs.t))
                            end
                        end
                        for _,m in ipairs(r.children) do
                            if m.fs and m.__dfLook and m.pts[1] and m.pts[1][1]=="RIGHT" and label then
                                local right=r.w+m.pts[1][4]-m.w
                                assert(label:GetStringWidth()+10<=right,key.." overlaps "..r.__label)
                                if m.__dfLook.role=="dropdown" then
                                    assert(m.fs:GetStringWidth()<=m.w-(m.__dfLook.showArrow and 22 or 8),m.fs.t)
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end
eachPage(function(p,key,i) pageCount=pageCount+1 end)
assert(pageCount==30)
local function switch(on)
    if skin.IsActive()~=on then assert(skin.SetActive(on),table.concat(log)) end
end
local function walk(native)
    switch(native)
    for _,p in ipairs(pages) do
        SW.Select(p.key)
        for i=1,#p.tabs do
            if i~=1 then SW.SelectTab(i) end
            verify(tabs[p.key.."#"..i],p.key,i)
            if #p.tabs>1 then
                local bt=buttons[i]
                assert(bt.__huiSelected)
                if native then
                    assert(bt.__dfLook.art.accent:IsShown() and bt.fs.font[1]==ns.FONT,p.key.." wrong tab")
                end
            end
        end
    end
end
walk(false)
walk(true)
walk(false)
SW.Select("maps")
SW.SelectTab(2)
scroll:SetHeight(300)
scroll:SetVerticalScroll(123)
switch(true)
assert(scroll:GetVerticalScroll()==123)
verify(tabs["maps#2"],"maps",2)
switch(false)
assert(scroll:GetVerticalScroll()==123)
verify(tabs["maps#2"],"maps",2)
SW.Select("maps")
SW.SelectTab(1)
switch(true)
SW.Select("general")
switch(false)
switch(true)
SW.Select("maps")
SW.SelectTab(1)
verify(tabs["maps#1"],"maps",1)
local selector
for _,f in ipairs(registry) do
    if f.fs and f.fs.t=="柔光" and f.__dfLook and f.__dfLook.role=="dropdown" then selector=f end
end
SW.Select("appearance")
SW.SelectTab(2)
switch(true)
selector.script.OnClick(selector)
local menu
for _,f in ipairs(registry) do
    if f.kind=="fs" and f.t=="实线" and f.parent.__dfLook and f.parent.__dfLook.role=="menuRow" then menu=f.parent.parent end
end
assert(menu and menu:IsShown() and menu.__dfLook.role=="menu","settings dropdown uses wrong style")
SW.SelectTab(1)
assert(not menu:IsShown() and not selector.__dfLook.open,"stale settings menu")
local function result(s) return {rec={kind="stepper",pageKey="general",pageTitle="通用设置",ti=1,
    tabName="界面",section=string.rep("说明",15),label=s,get=function() return string.rep("长数值",5) end}} end
local results={result(string.rep("设置选项",12)),result("短选项")}
H.indexReady=true
H.search=function() return results end
search:SetText("测试")
H.globalSearch("测试")
local function checkColumns(r,gap)
    local w=r:GetWidth()
    for _,fs in ipairs({r.labelFS,r.crumbFS}) do
        assert(fs:GetWidth()+8+gap<=w-r.valFS:GetWidth()+r.valFS.pts[1][4],"overlapping value column")
        assert(fs:GetStringHeight()<=16)
    end
    assert(r.valFS:GetStringHeight()<=16)
end
checkColumns(H.dropRows[1],8)
search.script.OnArrowPressed(search,"DOWN")
local selected=H.dropRows[2]
assert(H.sel==2 and selected.__dfLook.art.chosen:IsShown())
switch(false)
assert(selected.hl:IsShown() and H.dropRows[1].labelFS:GetWidth()==250)
switch(true)
H.openSeeAll()
checkColumns(H.seeRows[2],8)
assert(H.seeFrame:IsShown())
H.seeRows[2].script.OnEnter(H.seeRows[2])
assert(H.seeRows[2].__dfLook.art.hot:IsShown())
local pageBar,resultsBar
for _,f in ipairs(registry) do
    if f.kind=="Slider" and f.__dfLook and f.__dfLook.role=="scroll" then
        if f.parent==H.seeFrame then resultsBar=f elseif f.parent==win then pageBar=f end
    end
end
assert(pageBar and resultsBar)
scroll.GetVerticalScrollRange=function() return 250 end
H.seeScroll.GetVerticalScrollRange=scroll.GetVerticalScrollRange
H.seeFrame.script.OnShow(H.seeFrame)
assert(resultsBar:IsShown() and not pageBar:IsShown())
resultsBar.script.OnValueChanged(resultsBar,130)
assert(H.seeScroll:GetVerticalScroll()==130)
H.seeScroll:SetVerticalScroll(30)
H.seeScroll.script.OnVerticalScroll(H.seeScroll,30)
assert(resultsBar:GetValue()==30)
switch(false)
assert(not resultsBar:IsShown() and not pageBar:IsShown())
switch(true)
assert(resultsBar:IsShown() and not pageBar:IsShown() and resultsBar:GetValue()==30)
H.globalSearch("其他设置")
assert(not H.seeFrame:IsShown() and H.dropFrame:IsShown())
H.seeFrame.script.OnHide(H.seeFrame)
assert(not resultsBar:IsShown() and pageBar:IsShown())
pageBar.script.OnValueChanged(pageBar,60)
assert(scroll:GetVerticalScroll()==60)
H.openSeeAll()
SW.Select("general")
assert(not H.seeFrame:IsShown() and not H.dropFrame:IsShown())
H.globalSearch("测试")
win.script.OnHide(win)
assert(not H.dropFrame:IsShown() and not H.seeFrame:IsShown())
assert(search:GetText()=="测试")
UIParent:SetWidth(1280)
ns.DungeonData={dungeons={{id=1,name="血色修道院：图书馆"},{id=2,name="影牙城堡"}}}
function GameTooltip:GetOwner() return self.owner end
function GameTooltip:SetOwner(f) self.owner=f end
H.showQuickDunPopup(selector)
local pop,catcher=H.__quickDunPop,H.__quickDunCatcher
local cell=pop.cells[1]
assert(catcher:IsShown() and pop:IsShown())
assert(cell.tx:GetText()==ns.DungeonData.dungeons[1].name,"quick dungeon name lost")
assert(cell.tx:GetUnboundedStringWidth()<=cell.tx:GetWidth())
cell.script.OnClick(cell)
assert(config.customDungeons[1] and cell.__dfLook.art.chosen:IsShown())
local rawHide=pop.Hide
function pop:Hide()
    local visible=self:IsShown()
    rawHide(self)
    if visible and self.script.OnHide then self.script.OnHide(self) end
end
catcher.script.OnMouseDown(catcher)
assert(not pop:IsShown() and not catcher:IsShown(),"hidden picker blocks clicks")
H.showQuickDunPopup(selector)
switch(false)
assert(not pop:IsShown() and not catcher:IsShown())
H.showQuickDunPopup(selector)
assert(cell:GetWidth()==118 and cell.tx:GetWidth()==0 and cell.tick:IsShown())
switch(true)
assert(not pop:IsShown() and not catcher:IsShown())
H.showQuickDunPopup(selector)
win.script.OnHide(win)
assert(not pop:IsShown() and not catcher:IsShown() and config.customDungeons[1])
local row=CreateFrame("Button",nil,win)
skin.Register(row,"sideRow")
skin.OnChange(function(native) skin.Select(row,native) end)
switch(false)
switch(true)
assert(row.__dfLook.art.chosen and row.__dfLook.art.chosen:IsShown(),"late selection not drawn")
report("settings rows, menus, results, selection and restoration OK",pageCount,PRE,ATLAS)
"""

if __name__ == "__main__":
    for saved in (True, False):
        for atlas in (True, False):
            run(saved_skin=saved, atlas=atlas, scenario=SCENARIO)
