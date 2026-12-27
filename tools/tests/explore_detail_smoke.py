"""Replay collection, exploration, faction quest and PvP detail layouts without the game."""
from modules_smoke import PREPARE, test as run

SCENARIO = PREPARE + r"""
function ctrl:GetSize() return self:GetWidth(), self:GetHeight() end
function ctrl:SetWordWrap(value) self.wrap=value end
function ctrl:GetUnboundedStringWidth()
    local s=tostring(self.t or ""):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
    local len=0
    for i=1,#s do
        local b=s:byte(i)
        if b>=192 then len=len+1 elseif b<128 then len=len+.57 end
    end
    return len*select(2,self:GetFont())
end
function ctrl:GetStringWidth() return self:GetUnboundedStringWidth() end
function ctrl:IsTruncated() return self:GetStringWidth()>self:GetWidth() end
function ctrl:GetStringHeight()
    local lines=1
    if self.wrap and self:GetWidth()>0 then
        lines=math.max(1,math.ceil(self:GetStringWidth()/self:GetWidth()))
    end
    return (select(2,self:GetFont())+1)*lines
end
local function y(f) return -select(5,f:GetPoint(1)) end
local function pump(fn)
    local co=coroutine.create(fn)
    repeat
        local ok,err=coroutine.resume(co)
        assert(ok,err)
    until coroutine.status(co)=="dead"
end
local page=CreateFrame("Frame",nil,ns.MainFrame)
page:SetSize(960,648)
local DG=ns.ProfHost.DG
local itemName="军团士兵的残忍皮甲护肩"
DG.ItemName=function(id) if id==2 then return "战场荣誉奖章", true end return itemName,true end
DG.ItemMeta=function() return "皮甲 · 肩部 · 需要等级60" end
DG.ItemIcon=function() return 42 end
DG.QualOf=function() return nil end
DG.QColor=function() return 1,1,1 end
DG.QuestName=function() return string.rep("击败黑暗深渊中的",6) end
local native=skin.SetActive(true)
assert(native)
local pets=loadUI("Explore","Data/Data_ExplorePets","ExplorePets")
local code=read_ui("Explore","CollectionUI"):gsub("return%s*$","CG.buildDetail=BuildDetailPanel; CG.paintDetail=PaintDetail; CG.makeRow=MakeRow; CG.paintRow=PaintRow")
assert(loadstring(code,"@CollectionUI.lua"))()
local cg=ns.CollectionModule
pump(function() cg.buildDetail(page) end)
local d=assert(cg.detail)
d.panel:SetSize(598,628)
cg.built=true
cg.page=page
cg.sub="pet"
for i=1,#pets do if pets[i][1]==280456 then cg.sel=pets[i] end end
assert(cg.sel and #cg.sel[9]==5)
local row=cg.makeRow(page)
cg.rows={row}
cg.srcCat="ah"
cg._ahCache[cg.sel[1]]={p=3211234,s="self"}
cg.paintRow(row,cg.sel)
local models=0
function d.model:SetDisplayInfo() models=models+1 end
function d.model:GetDisplayInfo() return 1 end
local function checkDetail()
    assert(y(row.ahCoins.c.tex)==10 and row.src:GetWidth()<200 and row.name:GetWidth()==260)
    local last
    for _,sg in ipairs(d.segs) do
        if sg:IsShown() then
            assert(y(sg)+sg:GetHeight()<=616,"pet description clipped")
            if last and y(sg)~=y(last) then
                assert(y(sg)>=y(last)+last:GetHeight(),"pet steps overlap")
            end
            last=sg
        end
    end
    assert(last and d.vp:GetHeight()<480 and d.gotoBtn:IsShown())
    assert(y(d.name)==d.vp:GetHeight()+20 and y(d.locChip)==y(d.name)+30)
end
cg.paintDetail()
checkDetail()
local eg=loadUI("Explore","ExploreUI","ExploreModule",
    "EG.buildPets=BuildPets; EG.paintPets=PaintPets; EG.paintReward=PaintRewardCard")
local exploreDb={explore={subPage="pets"}}
ns.ExploreDB=function() return exploreDb end
local src=ns.ExplorePets[1]
src[6],src[7]=4,12
src[8]=string.rep("漫长的获取步骤",14)
src[9]={{t=string.rep("特殊说明",18).."传送门",m={{"传送门",1519,2,6}}}}
pump(function() eg.buildPets(page) end)
eg.built=true
eg.page=page
eg.petFrame:Show()
eg.paintPets()
local ec=eg.petCards[1]
local function checkExplore()
    assert(ec.name:GetWidth()==eg.RIGHT_W-16-eg.PET_TX-eg.PET_PAD-168)
    assert(y(ec.sep)>68 and y(ec.segs[3])>=y(ec.sep)+8,"source overwrote separator")
    local link=ec.segs[5]
    assert(link.__mark and y(link)>=y(ec.segs[4])+ec.segs[4]:GetHeight(),"map link overlap")
end
checkExplore()
local render,ticker,sound=eg.RequestRender,C_Timer.NewTicker,ns.PlaySound
local pulse
eg.RequestRender,ns.PlaySound=noop,noop
C_Timer.NewTicker=function(_,fn)
    pulse={tick=fn,Cancel=function(self) self.stopped=true end}
    return pulse
end
local edge=assert(ec.__dfLook.art.line1)
local normal=edge.fillColor[1]
local function focus()
    eg.FocusPet(eg.petIds[1])
    pulse:tick()
    assert(edge.fillColor[1]~=normal and not ec.__huiBorderPieces[1]:IsShown(),"invisible pet highlight")
end
focus()
eg.petFrame.script.OnHide(eg.petFrame)
assert(pulse.stopped and edge.fillColor[1]==normal)
focus()
exploreDb.explore.subPage="torch"
eg.paintPets({src},true)
assert(pulse.stopped and edge.fillColor[1]==normal,"focus followed reused toy card")
exploreDb.explore.subPage="pets"
eg.paintPets()
focus()
assert(skin.SetActive(false) and pulse.stopped and skin.SetActive(true))
assert(edge.fillColor[1]==normal,"pet highlight persisted across themes")
focus()
for i=1,5 do pulse:tick() end
assert(pulse.stopped and edge.fillColor[1]==normal)
eg.RequestRender,C_Timer.NewTicker,ns.PlaySound=render,ticker,sound
local reward=CreateFrame("Button",nil,page)
reward.name,reward.sub,reward.badge=reward:CreateFontString(),reward:CreateFontString(),reward:CreateFontString()
reward.__nw=154
reward.icon=reward:CreateTexture()
eg.bagChips={reward}
eg.paintReward(reward,45,"选一")
assert(reward.name:GetWidth()==154 and reward.sub:GetWidth()+reward.badge:GetWidth()<=148)
exploreDb.explore.subPage="bag"
assert(skin.SetActive(false) and reward.name:GetWidth()==reward.sub:GetWidth())
assert(skin.SetActive(true) and reward.name:GetWidth()==154)
exploreDb.explore.subPage="pets"
local db={ftab="quest", factions={sel=1}}
ns.FactionDB=function() return db end
local longQuest={id={123},obj="任务目标",tier="buy",start={1},pre={3},goals={{string.rep("击杀",16),8}}}
ns.FactionQuests={[1]={longQuest}}
ns.FactionNpcs={[1]={name=string.rep("任务发布者",8),x=20,y=40}}
ns.FactionsData={{id=1,name="长名称声望阵营",side="neutral",start=42000}}
local fv=build("Faction","FactionUI","FactionModule",function(a) return a.qdState end)
fv.built=true
fv:PaintList()
fv:PaintQuestList()
fv:PaintQuestDetail()
assert(skin.SetActive(true))
local function checkQuest()
    local faction=fv.rows[1]
    assert(y(faction.badge)==20 and y(faction.sub)==20)
    assert(faction.badge:GetStringWidth()+faction.sub:GetWidth()+24<=fv.LROW_W+0.1)
    assert(fv.qdName.__vh>22 and fv.qdSub.__vtop==fv.qdName.__vh)
    for _, row in ipairs({fv.qdNpc[1],fv.qdGoal[1],fv.qdPre[1]}) do
        assert(row.__vh==row:GetHeight() and row.__vh>30,"quest detail height")
    end
    assert(fv.qdNpc[1].btn:IsShown() and fv.qdNpc[1].fs:GetWidth()==fv.QTXT-74)
end
checkQuest()
local qrow=assert(fv.qRows[1])
local tt=GameTooltip
GameTooltip=CreateFrame("Frame",nil,page)
GameTooltip.ClearLines=noop
GameTooltip.AddLine=function(self,value) self.seen=value end
qrow.script.OnEnter(qrow)
assert(GameTooltip.seen==DG.QuestName(),"quest hover discarded long title")
qrow.script.OnLeave(qrow)
GameTooltip=tt
loadUI("PvP","Data/Data_PvPRanks","PvPRankData")
loadUI("PvP","Data/Data_PvPSets","PvPSetData")
loadUI("PvP","Data/Data_PvPHonor","PvPHonorData")
local pv=build("PvP","PvPUI","PvPModule",function(a) return a.built end)
assert(skin.SetActive(true))
pv.RenderSets()
assert(pv.nCard==12 and pv.setRows[1].__dfLook.art.marker:IsShown())
local first=pv.setRows[1]
first.script.OnEnter(first)
first.script.OnLeave(first)
assert(not first.__huiCard.fill[1]:IsShown(),"PvP restored old plate on leave")
pv.selSet=2
pv.RenderSets()
assert(not first.__dfLook.art.marker:IsShown() and pv.setRows[2].__dfLook.art.marker:IsShown())
assert(not first.__huiCard.fill[1]:IsShown() and not pv.setRows[2].__huiCard.border[1]:IsShown())
for _, f in ipairs(pv.cards) do
    assert(f.meta:GetWidth()+f.cost:GetWidth()+6<=f.name.__pw+0.1)
end
local card=pv.NewCard(page)
pv.cards[#pv.cards+1]=card
card:SetWidth(216)
card.name.__pw=166
card.name:SetWidth(166)
card.__cost={kind="epic",mark=2}
pv.PaintCard(card,1)
local function checkPvP()
    assert(card.name:GetText()==itemName and select(2,card.name:GetFont())>=12)
    assert(card.meta:GetWidth()+card.cost:GetWidth()+6<=166 and card.cost:IsShown())
end
checkPvP()
local loaded=models
for i=1,3 do
    assert(skin.SetActive(false))
    assert(card.meta:GetWidth()==0 and card.cost:GetWidth()==0 and select(2,card.name:GetFont())==14)
    assert(first.__huiCard.fill[1]:IsShown())
    assert(d.vp:GetHeight()==480 and y(d.name)==500)
    assert(y(row.ahCoins.c.tex)==0 and row.src:GetWidth()==0 and row.name:GetWidth()==240)
    assert(y(fv.rows[1].badge)==11 and select(2,fv.rows[1].badge:GetFont())==14)
    assert(fv.qdName.__vh==22 and fv.qdNpc[1]:GetHeight()==24 and fv.qdGoal[1]:GetHeight()==20)
    assert(y(ec.sep)==68 and ec.name:GetWidth()==0)
    assert(reward.name:GetWidth()==154,"hidden reward cards repainted while looking at pets")
    assert(skin.SetActive(true))
    checkDetail()
    checkExplore()
    checkQuest()
    checkPvP()
    assert(models==loaded,"skin switch reset the model")
end
-- Switching while all pages are hidden must not fetch any names or update the pet model.
page:Hide()
pv.page:Hide()
fv.page:Hide()
local item,quest,fit=DG.ItemName,DG.QuestName,skin.FitLabel
local calls=0
DG.ItemName=function(...) calls=calls+1; return item(...) end
DG.QuestName=function(...) calls=calls+1; return quest(...) end
skin.FitLabel=function(...) calls=calls+1; return fit(...) end
assert(skin.SetActive(false) and skin.SetActive(true) and skin.SetActive(false))
DG.ItemName,DG.QuestName,skin.FitLabel=item,quest,fit
assert(calls==0 and models==loaded,"hidden pages repainted on skin toggle")
page:Show()
pv.page:Show()
fv.page:Show()
cg.paintDetail(true)
cg.paintRow(row,cg.sel)
eg.paintPets()
fv:PaintList()
fv:PaintQuestList()
fv:PaintQuestDetail()
pv.PaintCard(card,1)
assert(y(fv.rows[1].badge)==11 and y(ec.sep)==68 and card.meta:GetWidth()==0)
assert(y(row.ahCoins.c.tex)==0 and d.vp:GetHeight()==480)

-- The original hover installs a static tooltip. Reusing the row must restore dynamic titles.
qrow.__tip="任务分组"
GameTooltip=CreateFrame("Frame",nil,page)
GameTooltip.ClearLines=noop
GameTooltip.AddLine=function(self,value) self.seen=value end
qrow.script.OnEnter(qrow)
qrow.script.OnLeave(qrow)
assert(skin.SetActive(true))
qrow.__tip=nil
qrow.name:SetText(DG.QuestName())
qrow.script.OnEnter(qrow)
assert(GameTooltip.seen==DG.QuestName(),"old tooltip handler survived reuse")
qrow.script.OnLeave(qrow)
GameTooltip=tt
checkDetail()
checkExplore()
checkQuest()
checkPvP()

local sellCard=fv:MakeRewardCard(210)
local sell={entries={{91,"friendly",false,false,{1234,8888,1235,2}}}}
local tag,request=fv.PaintClassTag,DG.RequestItem
fv.PaintClassTag=noop
DG.RequestItem=noop
for _,n in ipairs({8888,1,11111}) do
    sell.entries[1][5][2]=n
    fv:PaintSellCard(sellCard,91,sell,"friendly")
    assert(sellCard.priceTex[2]:IsShown())
    local x=select(4,sellCard.priceTex[2]:GetPoint())
    assert(math.abs(x-46-16-sellCard.priceNum[1]:GetStringWidth()-8)<0.1,"old price width on reuse")
end
DG.ItemName=function() return nil,false end
fv:PaintSellCard(sellCard,92,{},"friendly")
assert(sellCard.name:GetText():find("92") and not sellCard.priceTex[1]:IsShown())
assert(sellCard.meta:GetWidth()==sellCard.__nameW)
DG.ItemName=item
sellCard.clsTex=sellCard:CreateTexture()
sellCard.clsTex:Show()
fv:PaintSellCard(sellCard,92,{},"friendly")
assert(sellCard.meta:GetWidth()+23==sellCard.__nameW)
fv.rCards[1]=sellCard
sellCard.__active=true
db.ftab="reward"
assert(skin.SetActive(false) and sellCard.meta:GetWidth()==0)
assert(skin.SetActive(true) and sellCard.meta:GetWidth()+23==sellCard.__nameW)
db.ftab="quest"
fv.rCards[1]=nil
fv.PaintClassTag,DG.RequestItem=tag,request

pv.nCard=#pv.cards
local level=pv.ItemLvl
pv.ItemLvl=function() return 60 end
pv.PaintCard(card,701,true)
pv.OnItemData(701)
assert(card.meta:GetText():find(" · 等级60",1,true),"battleground level lost on async refresh")
assert(skin.SetActive(false))
pv.OnItemData(701)
assert(skin.SetActive(true))
assert(card.meta:GetText():find(" · 等级60",1,true),"battleground level lost after original async refresh")
pv.PaintCard(card,702)
pv.OnItemData(702)
assert(not card.meta:GetText():find(" · 等级60",1,true))
pv.ItemLvl=level
card.__cost=nil
pv.PaintCard(card,1)
assert(not card.cost:IsShown() and card.meta:GetWidth()==166)
cg.sel={77,"",nil,nil,false,false,false,"来源",{{t="短句"}}}
cg.paintDetail()
assert(d.vp:GetHeight()==480 and d.segs[1].tx:GetWidth()==0)
cg.sel=nil
cg.paintDetail()
assert(not d.locChip:IsShown() and not d.zoneHit:IsShown() and not d.gotoBtn:IsShown() and not d.pill2:IsShown())
cg.sub="mount"
cg.sel={77,"item","icon","store","商人",riding=75,speed=100,teach=true}
cg.paintDetail()
assert(d.attrCards[1]:GetHeight()==40 and not d.gotoBtn:IsShown())
cg.paintRow(row,cg.sel)
DG.ItemName=function() return "新载入的坐骑",true end
cg.OnItemData(77)
assert(d.name:GetText()=="新载入的坐骑","selected mount name was not refreshed")
DG.ItemName=item
assert(skin.SetActive(false))
assert(d.attrCards[1]:GetHeight()==34)
report("explore, collection, quest and PvP details OK",PRE,ATLAS)
"""

if __name__ == "__main__":
    for saved in (False, True):
        for atlas in (False, True):
            run(saved, SCENARIO, atlas)
