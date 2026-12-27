"""Replay long equipment and quest labels through the real private UI builders."""
from modules_smoke import PREPARE, test as run


PAGES = PREPARE + r"""
min,max=math.min,math.max
function debugprofilestop() return 0 end
local db={}
ns.GearDB=function() return db end
ns.PlaySound=noop
ns.EnsureBISData=function() return {classes={}} end
local main=ns.MainFrame
local page=CreateFrame("Frame",nil,main)
page:SetSize(948,600)
local long="远古守护者的永恒智慧法杖"
local quest=string.rep("黑石深渊的最后一场战斗",4)
function ctrl:SetWordWrap(v) self.wrap=v end
function ctrl:CanWordWrap() return self.wrap~=false end
function ctrl:SetJustifyH(v) self.hjust=v end
function ctrl:GetJustifyH() return self.hjust or "LEFT" end
function ctrl:GetUnboundedStringWidth()
    local n=select(2,self:GetFont())
    local w=0
    for b in (self.t or ""):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):gmatch(".") do
        if b:byte()>=192 then w=w+n elseif b:byte()<128 then w=w+n*.5 end
    end
    return w
end
function ctrl:GetStringWidth() return self:GetUnboundedStringWidth() end
function ctrl:IsTruncated() return self.w and self.w>0 and self:GetUnboundedStringWidth()>self.w end
function GameTooltip:SetOwner(owner) self.owner=owner end
function GameTooltip:GetOwner() return self.owner end
function GameTooltip:AddLine(line) self.last=line end
function ctrl:GetStringHeight()
    local n=select(2,self:GetFont())
    return self.wrap and self.w and self.w>0 and math.max(1,math.ceil(self:GetStringWidth()/self.w))*n or n
end
function GetItemInfo(id)
    return long,nil,4,66,60,nil,nil,nil,nil,123,nil,nil,nil,id==1 and 2 or 1
end
C_QuestLog={GetTitleForQuestID=function() return quest end}
local gear=loadUI("Gear","GearUI","GearModule",[[
    G.make,G.draw,G.makeCats=BuildRow,PaintRow,BuildCats
    GD_SRC_Q={[1]=42}
    GD_SRC_RACE={[42]="a"}
    recs[1]={id=1,name="装备",q=4,c=4,u=1,s="",bind=2}
]])
gear.__asked,gear.qcolors={},{ }
gear.catRows,gear.catLabels,gear.catHeads={},{},{}
gear.cat="ALL"
local list=CreateFrame("Frame",nil,page)
list:SetSize(720,520)
local row=gear.make(list)
row:SetSize(720,42)
gear.rowPool={row}
local entry={id=1,boss="黑石深渊首领额外奖励",instName="黑石深渊"}
row.entry=entry
gear.draw(row)
local host=CreateFrame("Frame",nil,page)
host:SetSize(170,500)
gear.makeCats(host)
local b=assert(gear.catRows.ALL)
local bis=loadUI("Gear","BisUI","BisModule",[[
    BG.browser,BG.fill,BG.makeE,BG.makeC=BuildBrowser,FillBwRow,BuildEnchCard,MakeCell
]])
ns.__yslice=noop
bis.browser(page)
bis.makeE(page)
bis.usingPlan={noEnch=true}
bis.enchSp={}
bis.enchDk="head"
bis.enchList={{name=long..long,lvl=300,eff=long..long}}
bis.BindEnchWindow()
local en=bis.enchRows[1]
local cell=bis.makeC(page,177,"头部",true)
cell.ench:SetText(long)
bis.dollCells={head=cell}
local alt=bis.bwRows[1]
bis.owned={[1]=true}
bis.baseScore,bis.wornScore=100,100
alt.__row={item=1,name=long,score=129}
bis.fill(alt)
local qs=loadUI("Search","QuestSearchUI","QuestSearchModule",[[
    QS.det,QS.rows,QS.make,QS.draw,QS.buildDet,QS.card,QS.paintItem,QS.mrx=DET,ROWS,MakeRow,RowPaint,BuildDetailCard,QuestCardRow,PaintItemDetail,MRX
    QS.tb,QS.begin,QS.head,QS.line,QS.rewards,QS.rewardRows=TB,Begin,Head,Line,PaintRewChips,REWCHIP
]])
ns.LocalQuestDB={
    QueryQuestSingle=function(id,k) if k=="name" then return quest end end,
    QueryItemSingle=function(id,k) if k=="name" then return long end end,
    GetQuestTagInfo=function() return 81 end,
    GetItemQuests=function() return {{id=42}} end
}
qs.mrx.AHPriceOf=function() return 100000000 end
qs.page=page
qs.buildDet(page)
local d=qs.det
qs.sel={kind="quest",id=42}
local sr=qs.make(page)
qs.rows[1]=sr
qs.draw(sr,{kind="item",id=1},true)
qs.PaintDetail()
local function check(on)
    if skin.IsActive()~=on then assert(skin.SetActive(on),table.concat(log,"\n")) end
    assert(row.srcQ:IsShown() and row.facIcon:IsShown())
    assert(row.srcQ:GetText():find(quest,1,true))
    assert(row.srcZone:GetScript("OnClick"))
    assert(alt.chip3:IsShown() and alt.ownTag:IsShown() and alt.wishBt:IsShown())
    assert(alt:GetScript("OnClick") and alt.detBt:GetScript("OnClick"))
    assert(d.title:GetText():find(quest,1,true) and d.titleTags[1]:IsShown())
    if on then
        assert(cell.name:GetWidth()==125 and select(2,cell.name:GetFont())==12)
        assert(select(2,cell.ench:GetFont())==11)
        assert(row.srcQ:GetWidth()>0 and row.srcQ:GetWidth()<196,"quest must not enter wish column")
        assert(row.srcZone:GetWidth()<=202 and row.srcZone:IsShown())
        assert(b.txt:GetNumPoints()==2,"category and count overlap")
        assert(alt.name:GetWidth()>100 and alt.name:GetWidth()+46+alt.chip2:GetWidth()+36<=301)
        assert(alt.chip3:GetPoint()=="TOPRIGHT")
        assert(en.name:GetWidth()>0 and en.name:GetWidth()+en.lvl:GetStringWidth()+20<=301)
        assert(en.note:GetWidth()>230 and cell.ench:GetWidth()==125)
        assert(sr.name:GetWidth()==sr:GetWidth()-20 and sr.chip:GetWidth()<160)
        assert(sr.chip.t:GetWidth()>0 and sr.chip.t:GetText()==quest)
        assert(d.title.wrap and d.title:GetHeight()~=nil and d.questBtn:GetHeight()>=d.title:GetStringHeight())
        assert(d.title:GetWidth()+d.titleTags[1]:GetWidth()+8<=d.child:GetWidth())
        assert(select(5,d.dividers[1]:GetPoint())<=-12-d.title:GetStringHeight())
    else
        assert(select(2,cell.name:GetFont())==14 and select(2,cell.ench:GetFont())==12)
        assert(row.srcQ:GetWidth()==0 and b.txt:GetNumPoints()==1)
        assert(alt.name:GetWidth()==100 and alt.chip3:GetPoint()=="LEFT")
        assert(en.name:GetWidth()==0 and en.note:GetWidth()==230 and cell.ench:GetWidth()==0)
        assert(sr.chip.t:GetWidth()==0 and sr.name:GetWidth()==60)
        assert(not d.title.wrap and d.questBtn:GetHeight()==30)
    end
end
cell.name:SetText(long)
if skin.IsActive() then assert(skin.SetActive(false)) end
check(true)
sr.script.OnEnter(sr)
assert(GameTooltip:GetOwner()==sr and GameTooltip.last==quest)
sr.script.OnLeave(sr)
assert(not GameTooltip:IsShown())
row.srcZone.script.OnEnter(row.srcZone)
assert(GameTooltip:GetOwner()==row.srcZone)
entry.instName=""
gear.draw(row)
assert(select(2,row.srcQ:GetPoint())==row.src2)
local oldQuest,oldBoss=quest,entry.boss
entry.boss="来源"
local prior
for _,n in ipairs({1,11,40,11}) do
    quest=string.rep("长",n)
    gear.draw(row)
    if n==11 then
        local anchor=select(2,row.srcQ:GetPoint())
        assert(not prior or prior==anchor,"same quest moves when a recycled row changed font")
        prior=anchor
    end
end
quest,entry.boss=oldQuest,oldBoss
entry.instName="黑石深渊"
row.entry={kind="set",set={name=long,class="DRUID",ids={1}},skey="a"}
gear.draw(row)
assert(not row.facIcon:IsShown() and not row.srcQ:IsShown() and row.sub:GetText()=="")
assert(not row.srcZone:IsShown())
assert(not row.star:IsShown(),"invisible wish button intercepts set expansion")
assert(skin.SetActive(false) and row.star:IsShown() and row.srcZone:IsShown())
assert(skin.SetActive(true) and not row.star:IsShown())
row.entry={kind="bonus",n=3,text=quest..quest}
gear.draw(row)
assert(not row.star:IsShown() and row.src:GetHeight()==0,"bonus text restricted to one line")
row.entry=entry
gear.draw(row)
assert(row.star:IsShown() and row.src:GetHeight()==12)
check(false)
check(true)
qs.sel={kind="item",id=1}
qs.PaintDetail()
assert(d.itemPrice:IsShown() and d.itemName:IsShown() and not d.questBtn:IsShown())
assert(select(5,d.itemPrice:GetPoint())<=select(5,d.itemName:GetPoint())-d.itemName:GetStringHeight())
assert(skin.SetActive(false))
assert(select(5,d.itemName:GetPoint())==-96 and select(5,d.itemPrice:GetPoint())==-96)
assert(skin.SetActive(true))
alt.__row={item=2,name="短剑"}
bis.fill(alt)
assert(not alt.chip3:IsShown() and not alt.ownTag:IsShown())
sr.rec={kind="quest",id=42}
qs.draw(sr,sr.rec,false)
assert(not sr.chip:IsShown() and sr.tchip:IsShown())
page:Hide()
assert(skin.SetActive(false))
page:Show()
qs.draw(sr,sr.rec,false)
assert(select(2,sr.name:GetFont())==14 and sr.tchip.t:GetWidth()==0)

-- The pending list keeps its controls when a tab is hidden or swapped before the next render.
gear.pageFrame=page
page:Hide()
assert(skin.SetActive(true) and gear.__fitPending and row.srcQ:GetWidth()==0)
page:Show()
gear.FitPage()
assert(not gear.__fitPending and row.srcQ:GetWidth()>0)
gear.listHost,gear.built,gear.emptyFs=list,true,list:CreateFontString()
gear.pagesData={{{kind="bonus",n=3,text=quest..quest},entry}}
gear.PaintCats=function() error("recounted all categories during skin change") end
gear.FitPage()
assert(gear.rowPool[2].entry==entry and select(5,gear.rowPool[2]:GetPoint())==-row:GetHeight())
assert(skin.SetActive(false) and row.src:GetHeight()==12)
assert(skin.SetActive(true) and row.src:GetHeight()==0)
gear.pagesData,gear.built=nil,false
qs.begin()
local tb=qs.tb
local header=tb.ZoneQuestHead()
local info={id=42,st="已完成",nameText=quest,cls={"德鲁伊","法师"},prof="附魔",side="A",items={1,2}}
local zr=tb.ZoneQuestRow(info,header)
local function zoneCheck()
    local x=zr.name:GetWidth()
    for _,c in ipairs({zr.bclss[1],zr.bclss[2],zr.bprof,zr.bside}) do
        if c:IsShown() then
            local left=select(4,c:GetPoint())
            assert(left>=x,"task and chips overlap")
            x=left+c:GetWidth()
        end
    end
    assert(x<header[2].x,"class or profession badge overlaps completion status")
    assert(zr.ib[1].__iid==1 and zr.btn:GetScript("OnClick"))
end
zoneCheck()
zr.script.OnEnter(zr)
assert(GameTooltip:GetOwner()==zr and GameTooltip:IsShown())
zr.script.OnLeave(zr)
assert(not GameTooltip:IsShown())
qs.sel={kind="zone",id="zone:12"}
assert(skin.SetActive(false))
assert(zr.name:GetWidth()==header[1].w-6 and zr.bside:IsShown())
assert(skin.SetActive(true))
zoneCheck()
qs.begin()
tb.ZoneQuestRow({id=42,st="已完成",nameText=quest,cls={"法师","战士","德鲁伊","猎人","牧师"},side="A"},header)
assert(zr.bside:IsShown() and not zr.bclss[5]:IsShown())
qs.begin()
qs.line({text="重用",sub="坐标",map=true})
assert(zr.name:GetText()=="重用" and zr.pos:GetText()=="坐标" and zr.btn:IsShown())
assert(not zr.bside:IsShown() and not zr.bclss[1]:IsShown() and not zr.ib[1]:IsShown())
local cols=tb.Layout({{t="长名",w=620},{t="类型",w=130},{t="编号",w=60}},420,true)
assert(cols[3].x+cols[3].w+tb.BTN_W+tb.BTN_GAP<=420)
qs.begin()
tb.Head(cols,true)
assert(not d.heads[1]:CanWordWrap())
qs.begin()
qs.head("一")
qs.head("二")
assert(qs.head(quest):GetJustifyH()=="LEFT" and d.heads[3]:CanWordWrap())
qs.rewards({1,1,2},-80)
assert(qs.rewardRows[1].name:GetWidth()==qs.rewardRows[1]:GetWidth()-54)
qs.begin()
tb.Vendor({{name=quest,id=1,kind="npc"}})
zr.script.OnEnter(zr)
assert(GameTooltip:IsShown() and GameTooltip:GetOwner()==zr)
zr.script.OnLeave(zr)
assert(not GameTooltip:IsShown())

-- Reopening a hidden result must not run a model callback from another selection.
local after=C_Timer.After
local queue={}
C_Timer.After=function(_,fn) queue[#queue+1]=fn end
qs.sel={kind="npc",id=444}
qs.PaintDetail()
qs.sel={kind="quest",id=42}
qs.PaintDetail()
for i=1,#queue do queue[i]() end
assert(not d.modelCard or not d.modelCard:IsShown(),"NPC model escaped into quest detail")
queue={}
qs.sel={kind="npc",id=445}
qs.PaintDetail()
page:Hide()
for i=1,#queue do queue[i]() end
assert(not d.modelCard or not d.modelCard:IsShown(),"model started on hidden search page")
page:Show()
queue={}
qs.PaintDetail()
for i=1,#queue do queue[i]() end
assert(d.modelCard:IsShown() and d.modelCard.__npc==445)
C_Timer.After=after
qs.sel={kind="quest",id=42}
qs.PaintDetail()

-- A dropdown that moved below the title bar must give back the close button,
-- without making controls previously hidden by their owner visible again.
local search=loadUI("Search","SearchBar","GlobalSearch")
search.SetCompact(false)
search.edit:SetText("任务")
local chrome=CreateFrame("Button",nil,main)
chrome:SetSize(32,32)
local hidden=CreateFrame("Button",nil,main)
hidden:SetSize(32,32)
hidden:Hide()
function chrome:GetRight() return main:GetRight() end
function chrome:GetLeft() return main:GetRight()-32 end
hidden.GetRight,hidden.GetLeft=chrome.GetRight,chrome.GetLeft
local top=loadUI("Search","TopSearch","TopSearch",[[T._rows,T._drop=rows,drop]])
local drop,first=top._drop,top._rows[1]
local right=main:GetWidth()
function drop:GetRight() return right end
function drop:GetLeft() return right-500 end
function drop:GetTop() return main:GetTop() end
function drop:GetBottom() return self:GetTop()-self:GetHeight() end
top.results={{kind="quest",id=42,name=quest,target="搜索页"}}
top.sel=1
top.Render()
drop.script.OnShow(drop)
assert(not chrome:IsShown())
search.SetCompact(true)
right=main:GetWidth()-92
top.SetDropDirection("down")
assert(chrome:IsShown() and not hidden:IsShown(),"compact results must not mask window controls")
assert(drop:GetWidth()==500 and drop:GetNumPoints()==1)
assert(select(4,first.name:GetPoint(2))==-104,"missing distance should free the name column")
first.name:SetWidth(80)
first.script.OnEnter(first)
assert(GameTooltip:IsShown() and GameTooltip:GetOwner()==first)
top.results={{kind="npc",name="商人",dist="100码",target="搜索页"}}
top.Render()
assert(not GameTooltip:IsShown() and select(4,first.name:GetPoint(2))==-200)
drop.script.OnHide(drop)
assert(chrome:IsShown() and not hidden:IsShown())
top.Close()
assert(skin.SetActive(false))
assert(first.name:CanWordWrap() and select(4,first.name:GetPoint(2))==-200)
report("gear, alternate badges, enchant slots and quest/item layouts OK",PRE,ATLAS)
"""

if __name__ == "__main__":
    for saved in (False, True):
        for atlas in (False, True):
            run(saved, PAGES, atlas)
