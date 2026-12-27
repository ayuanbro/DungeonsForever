"""Replay the screen sizes and content combinations visible in the game screenshots."""
from modules_smoke import PREPARE, test as run

VIEWS = PREPARE + r"""
local main=ns.MainFrame
local row=ns.CreateButton(main)
row:SetSize(144,22)
local label=row:GetFontString()
label:SetText("职业排行")
hui.SetButtonSelected(row,true,"tab")
skin.SideRow(row)
local box=CreateFrame("Frame",nil,main)
box:SetSize(228,142)
hui.HuiCardFX(box,1,2)
local pending=CreateFrame("Frame",nil,main)
hui.HuiCardFX(pending,1,2)
skin.LargeCard(pending)
pending:SetSize(229,128)
local function checkSide(native)
    local look=assert(row.__dfLook)
    assert(look.role=="sideRow" and look.applied==native)
    if native then
        assert(look.art.marker:IsShown() and look.art.chosen:IsShown())
        assert(not look.art.a or not look.art.a:IsShown(),"left navigation used tab cap")
        hui.SetButtonSelected(row,false,"tab")
        assert(not look.art.marker:IsShown())
        row.script.OnEnter(row)
        assert(look.art.hot:IsShown())
        row.script.OnLeave(row)
        assert(not look.art.hot:IsShown())
        hui.SetButtonSelected(row,true,"tab")
        local base=box.__dfLook.art.base
        box:SetHeight(24)
        skin.Refresh(box)
        assert((not not base.__dfAtlas)==ATLAS and box.__dfLook.art.line1:IsShown()==not ATLAS,"small card after reuse")
        box:SetHeight(142)
        skin.Refresh(box)
        assert(box.__dfLook.art.base==base and base.__huiMainBaseA==1,"reuse changed surface or alpha")
        for _,card in ipairs({box,pending}) do
            local a=card.__dfLook.art
            assert(a.line1:IsShown() and a.line4:IsShown() and not a.base.__dfAtlas,"stretched large card")
        end
    end
    for _,t in ipairs(row.__huiCap) do assert(t:IsShown()==not native) end
    assert(label:GetText()=="职业排行")
end
loadPart("QuickBar")
local quick=ns.QuickBar
assert(quick:Ensure())
local specs={
    {grp="副本"}, {text="当前等级暂无推荐副本",dead=true},
    {grp="职业指南"}, {text="团本物资",new=true,act="tier"},
    {grp="专业"}, {text="锻造",act="prof",icon="INV_Ingot_01",known=true},
}
local scans=0
function quick:Collect() scans=scans+1; return specs end
quick:Render()
local function checkQuick(native)
    assert(scans==1,"skin change collected gameplay data")
    local dead,hot,prof=unpack(quick.pool)
    assert(quick.grpPool[1].__rule:IsShown()==native)
    assert(hot.newtag:IsShown() and hot.newtag:GetPoint()==(native and "RIGHT" or "LEFT"))
    assert(dead.name:GetWidth()==136 and select(2,dead.name:GetFont())==(native and 12 or 14))
    if native then
        assert(dead.name:GetText()==specs[2].text,"empty hint clipped")
        assert(hot.name:GetWidth()+4+32<=quick.CW)
        assert(prof.name:GetWidth()+quick.NAME_ICON_X+4<=quick.CW)
        assert(prof.__dfLook.role=="sideRow")
        assert(select(3,prof.name:GetTextColor())==hui.ACCENT[3])
    else
        assert(hot.name:GetWidth()==136 and prof.name:GetWidth()==136)
        assert(dead.name:GetText()~=specs[2].text)
    end
end
-- A level below all 35 dungeons recreates the first screenshot, including empty groups.
loadPart("Data/Data_Dungeons")
local dg,u=ns.DungeonModule,ns.DungeonUI
local level,counts=1,0
function UnitLevel() return level end
function dg.QuestProgress() counts=counts+1; return 0,10 end
ns.RealTrack={Counts=function(id) return 0,0,0,id=="upper_blackrock_spire" and 10 or 0 end,
              CurIcon=function() return 112 end}
u.dungeonPage=CreateFrame("Frame",nil,main)
dg.BuildDungeons()
local pool=u.dungeonListPool
assert(#pool.card==35 and #pool.hdr==3)
local first,last=pool.card[1],pool.card[35]
assert(first.name:GetText()=="怒焰裂谷" and last.name:GetText()=="黑石塔上层")
assert(last.rfs:IsShown() and last.rfs:GetText()=="0/10")
local function checkPosters(native)
    assert(counts==35,"changed skin scanned quests again")
    assert(pool.hdr[1].__hasEntries==false and pool.hdr[3].__hasEntries)
    assert((pool.hdr[1].txt.c[3]==.63)==native)
    assert(pool.hdr[3].arrD:GetWidth()==(native and 11 or 14))
    assert(last.meta:GetText():find("0/10",1,true))
    assert(last.__dfLook.art.shade:IsShown()==native)
    assert(last.rfs.c[3]==(native and .88 or .63))
    local _,_,_,x,y=last:GetPoint()
    assert(x+last:GetWidth()<=dg.CHILD_W and -y+last:GetHeight()<=u.dungeonListChild:GetHeight())
end
local num,registeredHooks
for i=1,8 do
    local native=i%2==1
    assert(skin.SetActive(native),table.concat(log,"\n"))
    checkSide(native)
    checkQuick(native)
    checkPosters(native)
    if i==2 then num,registeredHooks=#registry,hooks end
    if i>2 then assert(num==#registry and hooks==registeredHooks,"unexpected allocations") end
end
assert(skin.SetActive(true))
level=20
dg.BuildList()
assert(not first.__upcoming and first.name.c[3]==hui.ACCENT[3])
assert(first:GetHeight()==58)
u.dungeonSearchEdit:SetText("黑石塔上层")
u.dungeonSearchEdit.script.OnTextChanged(u.dungeonSearchEdit)
assert(first.__upcoming and first.rfs:GetText()=="0/10" and first.name.c[3]==.88)
assert(not last.__active)
assert(skin.SetActive(false))
assert(first.meta.font[2]==14 and first.rfs.c[3]==.63)
assert(skin.SetActive(true))
specs[4],specs[6]=specs[6],specs[4]
specs[1]={text="团本前装备推荐",act="tier"}
quick:Render()
assert(not quick.grpPool[3].__rule:IsShown())
assert(not quick.pool[3].newtag:IsShown() and quick.pool[3].iconTile:IsShown())
assert(quick.pool[4].newtag:IsShown() and not quick.pool[4].iconTile:IsShown())
report("screenshot layouts OK",PRE,ATLAS)
"""

if __name__=="__main__":
    for saved in (False, True):
        for atlas in (False, True):
            run(saved, VIEWS, atlas)
