"""Exercise long guide text and pooled rows with the handbook's real Lua layout code."""
from modules_smoke import PREPARE, test as run

SCENARIO = PREPARE + r"""
function ctrl:SetWordWrap(on) self.wrap=on end
function ctrl:CanWordWrap() return self.wrap~=false end
function ctrl:GetUnboundedStringWidth()
    local s=tostring(self.t or ""):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):gsub("|T.-|t","图")
    local wide=select(2,s:gsub("[\128-\191]",""))/2
    return math.ceil((wide+(#s-3*wide)*.55)*select(2,self:GetFont()))
end
function ctrl:GetStringWidth() return self:GetUnboundedStringWidth() end
function ctrl:GetStringHeight()
    local n=self:CanWordWrap() and self:GetWidth()>0 and math.ceil(self:GetStringWidth()/self:GetWidth()) or 1
    return math.max(n,1)*select(2,self:GetFont())
end
local function y(t) return -select(5,t:GetPoint()) end
local data=loadUI("Class","Data/Data_ClassTier","ClassTier")
local db={tier={nav="rank",tab="dps"}}
ns.ClassDB=function() return db end
ns.EnsureClassGuide=function() return data end
RAID_CLASS_COLORS={DRUID={r=1,g=.49,b=.04}}
LOCALIZED_CLASS_NAMES_MALE={DRUID="德鲁伊"}
loadUI("Prof","ProfHostBridge","ProfHostBridge")
local tt=build("Class","TierUI","TierModule",function(a) return a.built end)
tt.scroll:SetHeight(220)
local function toggle(on) if skin.IsActive()~=on then assert(skin.SetActive(on),log[#log]) end end
local long=string.rep("测试地点与名称",7)
local prep=tt.PREP
local list=loadUI("Class","Data/Data_PrepGuide","ClassPrep")
local st=list[1].flow[1]
st.q,st.fl,st.tl,st.go,st.sl,st.s=long,long,long,long,54,"H"
db.tier.nav="prep"
prep.side="H"
tt.Render()
prep.cur=1
prep.Refresh()
local f=prep.rc.steps[1]
for i=1,4 do
    local on=i%2==1
    toggle(on)
    if on then
        assert(y(f.qid)>=y(f.q)+f.q:GetStringHeight())
        assert(y(f.from)>y(f.qid)+14 and y(f.to)>y(f.from)+f.from:GetStringHeight())
        assert(y(f.go)>y(f.to)+f.to:GetStringHeight() and y(f.go)+f.go:GetStringHeight()<f:GetHeight())
        assert(y(f.mapE)==y(f.to)-5 and y(f.mapS)==y(f.from)-5)
        assert(prep.stepTop[2]-prep.stepTop[1]==f:GetHeight()+8)
    else
        assert(not f.q.wrap and y(f.qid)==10 and y(f.mapE)==57 and y(f.to)==62 and y(f.go)==88)
    end
end
tt.HidePrep()
local m=loadUI("Class","Data/Data_ClassEnchant","ClassEnchantGuide")
local e=loadUI("Class","EnchantUI","EnchantUI","E.build=Build")
e.build()
e.right:SetSize(490,547)
EasyAuctionAPI={GetItemPrice=function() return 1234567 end}
GetItemInfo=function(id) return id==12938 and "英雄之血" or "附魔材料" end
e.Render()
local mc=e.mcards[1]
assert(mc.frame.__mid==12938 and mc.flag:IsShown())
for i=1,4 do
    local on=i%2==1
    toggle(on)
    assert(mc.frame:GetHeight()==(on and 98 or 74))
    assert(mc.name:GetWidth()==(on and mc.frame:GetWidth()-48 or 0))
    assert(y(e.acqHead)==y(mc.frame)+mc.frame:GetHeight()+8)
    if on then assert(y(e.acqSrc)==y(e.acqHead)+22) end
end
toggle(true)
db.tier.enchantGi,db.tier.enchantIi,db.tier.enchantMat=2,2,2
e.Render()
assert(not mc.flag:IsShown() and mc.frame:GetHeight()==74)
assert(e.qCard:IsShown() and not e.acqPrice:IsShown())
e.Hide()
local r=loadUI("Class","RaidConsumablesUI","RaidConsumablesUI","R.build=Build;R.showList=RenderList;R.fake=function(entries) PlanList=function() return entries end end")
r.build()
r.shown=true
r.host:Show()
r.fake({{key="demo",id=542,page="flask",name="这是一个很长的物资列表测试名称",price=123}})
r.showList()
local row=r.rows[2]
for i=1,4 do
    local on=i%2==0
    toggle(on)
    if on then
        assert(row.nm:GetWidth()+row.abBg:GetWidth()+32+130<row:GetWidth())
        assert(row:GetHeight()>=row.nm:GetStringHeight()+8)
        assert(r.child:GetHeight()==y(row)+row:GetHeight())
    else
        assert(row:GetHeight()==26 and row.nm:GetWidth()==122)
    end
end
r.fake({})
r.showList()
assert(r.rows[1].nm:GetWidth()==r.child:GetWidth() and r.child:GetHeight()>=36)
r.Hide()

local cq=loadUI("Class","ClassQuestUI","ClassQuestUI",[[CQ.setup=Ensure
CQ.reset=DetReset
CQ.heading=DetHead
CQ.npc=AddNpc
CQ.kv=AddLine]])
assert(cq.setup())
for i=1,4 do
    local on=i%2==1
    toggle(on)
    cq.reset()
    cq.title:SetText(long)
    local offset=cq.heading("等级 50",cq.detSearch)
    local nextY=cq.npc(offset,"起始",long,123,{},long,13,25)
    local bottom=cq.kv(nextY,long)
    local npc=cq.det.npc[1]
    if on then
        assert(y(cq.sub)>y(cq.title)+cq.title:GetStringHeight())
        assert(offset-nextY==npc:GetHeight() and npc:GetHeight()>28)
        assert(nextY-bottom>20)
    else
        assert(offset==-56 and offset-nextY==28 and nextY-bottom==20)
        assert(not cq.title.wrap and not npc.fs.wrap)
    end
end
local dg=ns.DungeonModule
local requests=0
local chainData={
    [1]={cn=long,r=50,s={123,long,long},items={1001}},
    [2]={cn="短名",r=55}
}
ns.EnsureClassQuestInfo=function() return chainData end
ns.ClassQuestChains={DRUID={{t=long,key="demo",steps={1,2},anyOrder=true}}}
tt.PaintHeader=function() return "DRUID" end
dg.QuestState=function() return "todo" end
dg.BuildQuestSnap=noop
dg.RequestItem=function() requests=requests+1 end
dg.ItemName=function() return "这是一个很长的物品名称测试",true end
dg.ItemMeta=function() return long end
dg.ItemIcon=function() return 1 end
cq.Render()
local node=cq.det.node[1]
local gift=cq.det.chip[1]
assert(requests==1)
for _,on in ipairs({true,false,true}) do
    toggle(on)
    assert(requests==1,"skin change requested quest rewards again")
    assert(gift.__it[1]==1001 and gift:GetScript("OnClick"))
    if on then
        assert(node.name.wrap and node.sub.wrap and node:GetHeight()>38)
        assert(y(node.sub)>=y(node.name)+node.name:GetStringHeight())
        assert(node:GetHeight()>=y(node.sub)+node.sub:GetStringHeight())
        assert(y(cq.det.node[2])>=y(node)+node:GetHeight())
        assert(cq.heads[1].name:GetWidth()+cq.heads[1].lv:GetStringWidth()+cq.heads[1].meta:GetStringWidth()+60<=cq.heads[1]:GetWidth())
        assert(gift.sub:GetWidth()+52<=gift:GetWidth() and gift.sub:GetWidth()>0)
        assert(gift.name:GetText()==dg.ItemName())
    else
        assert(node:GetHeight()==38 and not node.name.wrap and not node.sub.wrap and y(node.sub)==23)
        assert(cq.heads[1].name:GetWidth()==152 and gift.sub:GetWidth()==0)
        assert(select(2,gift.name:GetFont())==14)
    end
end
cq.dchild:Hide()
toggle(false)
assert(node.name.wrap, "hidden detail repainted")
cq.dchild:Show()
cq.dchild:GetScript("OnShow")(cq.dchild)
assert(node:GetHeight()==38 and not node.name.wrap and requests==1,"hidden detail was not restored")
toggle(true)
chainData[1]={cn="短",r=20}
cq.Render()
assert(node:GetHeight()<50 and not gift:IsShown())
cq.Hide()
toggle(false)
loadPart("Data/Data_RaidSets")
loadUI("Class","Data/Data_T1Access","T1Access")
local sl=loadUI("Class","SetLookUI","SetLookUI")
sl.Show(tt.page)
assert(#sl.rows==18 and sl.navSel:IsShown())
local sr=sl.rows[1]
for i=1,4 do
    local on=i%2==1
    toggle(on)
    assert(select(4,sr:GetPoint())==(on and 0 or 10))
    assert(sl.navSel:IsShown()==not on)
    if on then
        assert(sr.nm:GetWidth()+sr.sp:GetStringWidth()+sl.ROW_ICON+sl.PAD+sl.ROW_TEXT_X+14<=sr:GetWidth())
        assert(sr.__dfLook.role=="sideRow" and sr.__dfLook.art.marker:IsShown())
    else assert(sr.nm:GetWidth()==0) end
end
sl.Hide()
ns.ProfessionsConfig={ORDER={"enchant"}, BY_SLUG={enchant={kind="primary",name="附魔",icon="A"}}}
local p=build("Prof","ProfessionUI","ProfModule",function(a) return a.searchBox end)
p.child=CreateFrame("Frame",nil,p.page)
p.built,p.hasSecs,p.noSecCard=true,false,true
p.cur,p.tab,p.wantTrainerBoard="enchant","trainer",true
local ranks={}
for i=1,4 do ranks[i]={rankKey="master",skillCap=i*75,trainers={{npcID=i}}} end
local short=false
ns.ProfDataStore={
    Ranks=function() return ranks end,
    Npc=function() return {spawns={{x=23.5,y=75.3,areaID=1}}} end,
    NpcName=function() return short and "训练师" or long end,
    RawText=function(kind) if kind=="zone" then return short and "城" or long end end,
}
ns.ProfConditions={EventTexts=function() return {"事件条件"} end}
p.BuildTrainerBoard(p.child)
p.PaintRows({})
local c=p.trainerBoard.__chips[1]
assert(c)
for i=1,4 do
    local on=i%2==1
    toggle(on)
    if on then
        assert(c.l:GetWidth()+c.xy:GetStringWidth()+16<c:GetWidth())
        assert(y(c.l)>y(c.n)+c.n:GetStringHeight() and y(c.cond)>=y(c.l)+c.l:GetStringHeight())
        assert(y(c.cond)+c.cond:GetStringHeight()<=c:GetHeight())
        assert(p.trainerBoardH>=c:GetHeight()+46)
        short=true
        p.PaintRows({})
        assert(y(c.l)==22 and y(c.cond)==37)
        short=false
        p.PaintRows({})
    else
        assert(c.l:GetWidth()==0 and c.n:GetWidth()==0 and y(c.cond)==37)
    end
end
p.tab,p.wantTrainerBoard="recipe",false
local recipe={recipe=true,recipeCols=true,kind="row",col=1,h=38,fs=14,
              _fullText="附魔双手武器强效智力",text="附魔双手武器强…",sub="材料",matLines={}}
p.PaintRows({recipe})
local line=p.rows[1]
local original=line.a:GetWidth()
for i=1,4 do
    local on=i%2==1
    toggle(on)
    if on then
        assert(line.a:GetText()==recipe._fullText)
        assert(line.a:GetWidth()+select(4,line.a:GetPoint())<=p.MAT_X-8)
        assert(select(2,line.a:GetFont())==12)
    else
        assert(line.a:GetText()==recipe.text and line.a:GetWidth()==original)
        assert(select(2,line.a:GetFont())==14)
    end
end

-- 换肤时在视口下方的旧卡片也应跟随新行高，回滚时不能遗留无限皮肤的行距。
function ctrl:GetSpacing() return self.spacing or 0 end
function ctrl:SetSpacing(v) self.spacing=v end
p.tab,p.pcSpanAll,p.hasSecs="overview",true,true
local overview={{kind="head",text="传承"}}
for i=1,7 do
    p.PushWideCard(overview,{name="附魔学认证",right="阶段 3",tx="完成职业任务",tags="专业解锁",icon="a"})
end
p.PaintRows(overview)
local card=p.rows[8]
p.scroll=CreateFrame("Frame",nil,p.page)
p.scroll:SetHeight(45)
for _,on in ipairs({true,false,true}) do
    p.scroll:SetVerticalScroll(0)
    p.CullRows()
    toggle(on)
    local spec=overview[8]
    assert(not card:IsShown())
    p.scroll:SetVerticalScroll(spec.__gtop)
    p.CullRows()
    assert(card:IsShown() and y(card)==spec.__gtop and card:GetHeight()==spec.__gh,"stale off-screen card")
    assert(card.__pcTx:GetSpacing()==(on and 2 or 0))
    assert(card.__pcRight.pts[1][1]==(on and "TOPLEFT" or "TOPRIGHT"))
end
local account,characters={},{}
for i=1,7 do characters[i]={name="角色"..i,text="可再做",del={act=noop}} end
p.PushCardRow(account,{{name="冷却配方",rows=characters,headerBtn={text="加入待办",act=noop}}})
p.scroll:SetVerticalScroll(0)
p.PaintRows(account)
local cd=p.rows[1]
local del=cd.pcRowDel[7]
assert(del:IsShown() and del.__act)
toggle(false)
p.PaintRows({{kind="head",text="材料"}})
assert(not del:IsShown() and not del.__act and not cd.pcRowName[7]:IsShown(),"stale delete button")
local white=select(2,cd.a:GetTextColor())
p.page:Hide()
toggle(true)
assert(select(2,cd.a:GetTextColor())==white)
p.page:Show()
p.page:GetScript("OnShow")(p.page)
assert(select(2,cd.a:GetTextColor())~=white,"no-card overview heading missed skin change")
p.PaintRows(account)
assert(del:IsShown() and del.__act)
p.PaintRows({recipe})
assert(not del:IsShown() and not cd.pcRowChip[7]:IsShown())
report("class & profession details OK",PRE,ATLAS)
"""

if __name__ == "__main__":
    for saved in (False, True):
        for atlas in (False, True):
            run(saved, SCENARIO, atlas)
