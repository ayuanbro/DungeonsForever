"""Check the global search field at the screen edges, with the live layout code."""
from modules_smoke import PREPARE, test as run

SCENARIO = PREPARE + r"""
local main=ns.MainFrame
local db=ns.DB()
db.gsPos,db.gsWidth,db.gsSide,db.gsGap,db.gsDrop="top","half","right",8,"down"
local scale,room,other=1.25,34,100
function UIParent:GetTop() return (room+708+other)*scale end
function UIParent:GetBottom() return 0 end
function UIParent:GetEffectiveScale() return .75 end
function main:GetTop() return 708+other end
function main:GetBottom() return other end
function main:GetEffectiveScale() return scale*.75 end
function main:SetScale(value) scale=value end
function main:StopMovingOrSizing() end
loadUI("Search","SearchBar","GlobalSearch")
local search=ns.GlobalSearch
local bar=search.frame
local edit=search.edit
edit:SetText("死亡矿井")
edit:GetScript("OnTextChanged")(edit)
local function check(pos,h,gap,dir)
    local a,parent,rel,x,y=bar:GetPoint()
    assert(parent==main and x==0 and bar:GetHeight()==h and y==(pos=="top" and gap or -gap),
           table.concat({a,bar:GetHeight(),y},"/"))
    local side=db.gsWidth=="full" and "LEFT" or string.upper(db.gsSide)
    assert(a==(pos=="top" and "BOTTOM" or "TOP")..side)
    assert(rel==(pos=="top" and "TOP" or "BOTTOM")..side)
    assert(bar:GetNumPoints()==(db.gsWidth=="full" and 2 or 1))
    if db.gsWidth=="half" then assert(bar:GetWidth()==500) end
    assert(ns.topToastOffset==(pos=="top" and gap+h+8 or 8))
    assert(edit:GetHeight()<=h and search.GetQuery()=="死亡矿井")
    assert(not search.placeholder:IsShown() and search.clear:IsShown())
    assert(main:GetWidth()==1000 and main:GetHeight()==708)
    if dir then
        local drop=_G.DungeonsForever_TopSearchDrop
        assert(drop:GetPoint()==(dir=="up" and "BOTTOMLEFT" or "TOPLEFT"))
    end
end
if not PRE then check("top",32,8) end
assert(skin.SetActive(true))
check("top",29,3)
assert(select(1,search.tag:GetTextColor())>.6 and select(1,search.icon:GetVertexColor())>.6)
edit:GetScript("OnEditFocusGained")(edit)
assert(select(1,search.tag:GetTextColor())==1)
edit:GetScript("OnEditFocusLost")(edit)
room=10
main:GetScript("OnDragStop")(main)
check("bottom",32,8)
assert(db.gsPos=="top" and db.gsGap==8 and db.gsDrop=="down")
loadUI("Search","TopSearch","TopSearch")
for _,f in ipairs(registry) do
    if f.name=="DungeonsForever_TopSearchDrop" then _G.DungeonsForever_TopSearchDrop=f end
end
check("bottom",32,8,"up")
local drop=_G.DungeonsForever_TopSearchDrop
local top=ns.TopSearch
top.results={{kind="dungeon",name="死亡矿井",target="副本详情"},{kind="npc",name="深海守卫"}}
top.sel=1
top.Render()
local first,second=drop:GetChildren()
assert(drop.__dfLook.role=="menu" and first.__dfLook.art.marker:IsShown())
second.script.OnEnter(second)
assert(top.sel==2 and second.__dfLook.art.marker:IsShown() and not first.__dfLook.art.marker:IsShown())
assert(not first.sel:IsShown() and not second.sel:IsShown())
room=29
bar:GetScript("OnShow")(bar)
check("top",24,3,"down")
room,other=1,2
main:SetScale(1)
local at,ref,rel,x,y=bar:GetPoint()
assert(at=="TOPRIGHT" and rel=="TOPRIGHT" and ref==main and x==-92 and y==-2)
assert(bar:GetWidth()==310 and bar:GetHeight()==18 and edit:GetHeight()==16)
assert(search.GetQuery()=="死亡矿井" and search.clear:IsShown() and drop:GetPoint()=="TOPRIGHT")
assert(drop:GetWidth()==500 and drop:GetNumPoints()==1)
assert(search.placeholder:GetText()=="全局搜索" and not search.tag:IsShown())
room=90
main:SetScale(1.5)
check("top",32,8,"down")
assert(search.placeholder:GetText()~="全局搜索" and search.icon:GetWidth()==18)
db.gsPos,db.gsWidth,db.gsSide,db.gsDrop="bottom","full","left","up"
other=30
search.ApplyConfig()
check("bottom",25,3,"up")
other=8
bar:GetScript("OnEvent")(bar,"UI_SCALE_CHANGED")
check("top",32,8,"down")
assert(db.gsPos=="bottom" and db.gsGap==8 and db.gsDrop=="up")
db.gsWidth,db.gsGap="half",0
room,other=7,26
bar:GetScript("OnEvent")(bar,"DISPLAY_SIZE_CHANGED")
check("bottom",24,0,"up")
room,other=100,0
db.gsGap=8
search.ApplyConfig()
local count,numHooks=#registry,hooks
for i=1,6 do
    assert(skin.SetActive(false))
    check("bottom",32,8,"up")
    assert(second.sel:IsShown() and not second.__dfLook.art.marker:IsShown())
    assert(select(1,second.type:GetTextColor())==.48)
    assert(select(1,search.tag:GetTextColor())==.4 and select(1,search.icon:GetVertexColor())==.58)
    assert(search.placeholder:GetNumPoints()==1)
    assert(skin.SetActive(true))
    check("top",32,8,"down")
    assert(second.__dfLook.art.marker:IsShown() and not second.sel:IsShown())
    assert(select(1,second.type:GetTextColor())>.7 and first.name:GetText()=="死亡矿井")
    assert(search.placeholder:GetNumPoints()==2)
    assert(#registry==count and hooks==numHooks)
end
report("search fit, temporary side, focus and restore OK",PRE,ATLAS)
"""


if __name__ == "__main__":
    for saved in (False, True):
        for atlas in (False, True):
            run(saved, SCENARIO, atlas)
