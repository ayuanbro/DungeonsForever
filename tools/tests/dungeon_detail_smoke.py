"""Offline geometry checks with actual addon modules and synthetic font metrics."""
from modules_smoke import PREPARE, test as run

BASE = PREPARE + r"""
local dg,u=ns.DungeonModule,ns.DungeonUI
local main=ns.MainFrame
local function panel(parent,w,h)
    local f=CreateFrame("Frame",nil,parent or main)
    f:SetSize(w or 936,h or 440)
    return f
end
function ctrl:SetWordWrap(v) self.wrap=v end
function ctrl:GetUnboundedStringWidth()
    local s=tostring(self.t or ""):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
    local w=0
    for c in s:gmatch("[^\128-\191]") do w=w+(c:byte()<128 and .6 or 1) end
    return w*select(2,self:GetFont())
end
function ctrl:GetStringWidth()
    local w=self:GetUnboundedStringWidth()
    return self.w and self.w>0 and math.min(self.w,w) or w
end
function ctrl:GetStringHeight()
    local w=self.w
    local lines=(self.wrap~=false and w and w>0) and math.ceil(self:GetUnboundedStringWidth()/w) or 1
    return math.max(1,lines)*(select(2,self:GetFont())+2)
end
local function y(f) return -f.pts[1][5] end
local function swap(on) if skin.IsActive()~=on then assert(skin.SetActive(on)) end end
local function setup(tab)
    u.dungeonPage=panel()
    ns.DungeonData={dungeons={{id='demo',name='测试',nameEn='Demo',levelMin=20,levelMax=60}}}
    dg.QuestProgress=function() return 0,0 end
    dg.BuildDungeons()
    dg.EnsureDetailBuilt()
    u.dungeonDetail:Show()
    u.dungeonDetailCur={id="demo"}
    u.dungeonTab=tab
end
"""

GUIDE=BASE + r"""
setup("guide")
dg.EnsureGuideLane()
u.dungeonGuideScroll:SetHeight(225)
u.dungeonGuideScroll:Show()
loadPart("Data/Data_DungeonGuide")
local rg=dg.RG
local guide=ns.DungeonGuide.barrow_deeps
local real
for _,b in ipairs(guide.bosses) do
    for _,sk in ipairs(b.skills or {}) do
        if sk[1]:find("拉弗斯的倾慕者",1,true) then real=sk end
    end
end
assert(real)
local boss={zh="首领",en="Test",skills={real,{"短","效果","应对"},{string.rep("长技能",10),"效果","应对"}},overview=string.rep("长段落",180)}
ns.DungeonGuide.demo={bosses={boss},tips={"须知"}}
dg.RG_TAB="skill"
u:RenderDungeonGuide()
local body=rg.body
for _,native in ipairs({true,false,true}) do
    swap(native)
    local name=body.rgNm[1]
    assert(name:IsShown() and name:GetText()==real[1])
    if native then
        assert(name.wrap and name:GetWidth()>0 and name.pts[1][4]+name:GetWidth()<body.rgEff[1].pts[1][4],"skill spans two columns")
        assert(y(name)+name:GetStringHeight()<=y(body.rgHits[1])+body.rgHits[1]:GetHeight())
        assert(rg.pageCount>1 and rg.nextBtn:IsShown())
    else
        assert(not name.wrap and name:GetWidth()==0)
    end
end
dg.RG_PAGE=10
u:RenderDungeonGuide()
assert(dg.RG_PAGE==rg.page and rg.page==rg.pageCount,"pager disagrees with page")
dg.RG_PAGE=1
dg.RG_TAB="overview"
u:RenderDungeonGuide()
assert(u.dungeonGuideChild:GetHeight()>=body.__rgY,"long guide cannot scroll")
assert(not body.rgNm[1]:IsShown())
swap(false)
assert(u.dungeonGuideChild:GetHeight()==225)
u.dungeonDetailCur={id="plain"}
ns.DungeonGuide.plain={tagline=string.rep("长文",100),entrance={H="测试"},bosses={{en="Boss",zh="首领",text="说明"}},trash={{title="小怪",text="内容"}}}
u:RenderDungeonGuide()
swap(true)
local cards=u.dungeonGuidePool.card
assert(y(cards[3])==y(cards[4]) and y(cards[1])==y(cards[2]) and y(cards[3])>y(cards[1])+cards[1]:GetHeight(),"paired guide card outside viewport")
assert(u.dungeonGuideChild:GetHeight()<y(cards[3])+cards[3]:GetHeight()+30,"double-counted card row")
swap(false)
assert(cards[2].pts[1][5]==cards[1].__vtop)
u.dungeonDetailCur={id="upper_blackrock_spire"}
u:RenderDungeonGuide()
assert(cards[1]:IsShown())
u.dungeonDetailCur={id="barrow_deeps"}
u:RenderDungeonGuide()
swap(true)
dg.CullGuideCards()
assert(not cards[1]:IsShown(),"stale dungeon card in raid guide")
local checked, bosses=0,0
dg.RG_TAB="skill"
for id,g in pairs(ns.DungeonGuide) do
    if id~="demo" then
        for bi,b in ipairs(g.bosses or {}) do
            if b.skills and #b.skills>0 then
                u.dungeonDetailCur={id=id}
                dg.RG_BOSS[id],dg.RG_PAGE=bi,1
                u:RenderDungeonGuide()
                local seen=0
                for p=1,rg.pageCount do
                    if p>1 then dg.RG_PAGE=p u:RenderDungeonGuide() end
                    local prev=0
                    for j=1,body.__rgSkillN do
                        seen=seen+1
                        local hit,name=body.rgHits[j],body.rgNm[j]
                        assert(name:IsShown() and name:GetText()==b.skills[seen][1],id)
                        assert(y(hit)>=prev and y(name)>=y(hit),id)
                        prev=y(hit)+hit:GetHeight()
                        for _,fs in ipairs({name,body.rgEff[j],body.rgCt[j]}) do
                            assert(y(fs)+fs:GetStringHeight()<=prev,id.." overlap "..name:GetText())
                        end
                    end
                end
                assert(seen==#b.skills,id)
                checked,bosses=checked+seen,bosses+1
            end
        end
    end
end
assert(checked>0)
report("real bosses and skills",bosses,checked)
local d,draws,render=u.dungeonDetail,0,u.RenderDungeonGuide
d.IsVisible=function() return false end
u.RenderDungeonGuide=function(self,...) draws=draws+1 return render(self,...) end
swap(false)
swap(true)
assert(draws==0,"hidden guide rebuilt")
d.IsVisible=nil
d.script.OnShow(d)
d.script.OnShow(d)
assert(draws==1,"hidden guide refresh not coalesced")
report("guide page, skill columns and restore OK",PRE,ATLAS)
"""

QUEST=BASE + r"""
setup("quest")
dg.EnsureQuestLane()
local long=string.rep("长任务名称",6)
local q={101,"A",50,55,long,"暴风城",[9]={100},[15]="战士",[16]=11,[20]=long}
local pre={100,"A",30,45,"军需官","铁炉堡"}
local follow={102,"A",40,45,"大师","达纳苏斯"}
u.dungeonQuestSel=q[1]
u.dungeonQDet:Show()
u.dungeonQDet:SetHeight(210)
dg.QuestList=function() return {q} end
dg.QuestRowByID=function(id) return id==100 and pre or q end
dg.QuestName=function(id) return long..id,true end
dg.QuestBadgeState=function() return "ready" end
dg.QuestPreChains=function() return {{100}} end
dg.QuestFollowersDeep=function() return {follow} end
dg.NodeLoc=function() return long end
dg.StartLoc=function() return 123,3,4,"暴风城" end
dg.QuestStartNpc=noop
dg.QuestEndNpc=noop
dg.QuestDataSig=noop
dg.RequestQuestRewardData=noop
dg.QuestLevel=noop
dg.QuestDescription=noop
dg.GainsSegs=function() return {} end
dg.QuestProf=noop
dg.QuestObjectives=noop
dg.LocInDungeon=noop
dg.QuestClassOK=function() return true end
u:RenderQuestDetail()
local pool=u.dungeonQDetPool
for _,native in ipairs({true,false,true}) do
    swap(native)
    local a,b,c=unpack(pool.node)
    assert(a and b and c and b.curTag:IsShown())
    local name=u.dungeonQDetName
    local npc=pool.npc[1]
    if native then
        assert(name.wrap and y(u.dungeonQDetSt)>=y(name)+name:GetStringHeight(),"quest title hits status")
        assert(npc.fs.wrap and npc:GetHeight()>=npc.fs:GetStringHeight(),"NPC text clipped")
        assert(a.name.wrap and a.sub.wrap and y(a.sub)>y(a.name)+a.name:GetStringHeight(),"chain rows overlap")
        assert(b.name:GetWidth()+b.st:GetStringWidth()+b.curTag:GetStringWidth()+42<=b:GetWidth(),"status column")
        assert(y(a)+a:GetHeight()<y(b) and y(b)+b:GetHeight()<y(c))
        assert(y(c)+c:GetHeight()<u.dungeonQDetChild:GetHeight())
        assert(b.sub:GetWidth()+b.clsB[1]:GetWidth()+20<=b:GetWidth(),"class chip overlap")
        assert(b.clsB[1]:GetWidth()>=b.clsB[1].lab:GetStringWidth())
    else
        assert(not name.wrap and not npc.fs.wrap and npc:GetHeight()==24)
        assert(a:GetHeight()==38 and y(a.sub)==23 and not a.name.wrap and not a.sub.wrap)
    end
end
long="短"
u:RenderQuestDetail()
assert(y(pool.node[1].sub)<35 and pool.node[1]:GetHeight()<60)
q[14],q[10]={7},{8}
dg.QuestObjectiveList=noop
dg.ItemObjectiveProgress=function() return 865,1200 end
dg.ItemIcon=function() return 1 end
dg.QualOf=function() return 3 end
dg.ItemName=function(i) return string.rep("副本",8)..i,true end
dg.ItemMeta=function() return string.rep("类型",8) end
dg.RequestItem=noop
u:RenderQuestDetail()
local c=pool.chip[1]
local function chipCheck()
    assert(c.badge:IsShown() and c.badge:GetUnboundedStringWidth()<=c.badge:GetWidth(),"clipped progress")
    assert(c.sub:GetWidth()+c.badge:GetWidth()+58<=c:GetWidth(),"progress overlaps item type")
    assert(c.name.font[2]<14 and c.sub.font[2]==11)
    assert(pool.chip[2].sub:GetWidth()==pool.chip[2]:GetWidth()-54)
end
chipCheck()
swap(false)
assert(c.badge:GetWidth()==46 and c.sub.font[2]==12)
swap(true)
chipCheck()
dg.ItemName=function() return "短",true end
dg.ItemMeta=function() return "头部" end
dg.PaintItemChip(c,7)
assert(c.name.font[2]==14 and c.sub:GetText()=="头部" and c.sub.font[2]==12)
report("quest chains and NPC layout OK",PRE,ATLAS)
"""

LOOT=BASE + r"""
function ctrl:SetVerticalScroll(v) self.__vOffset=v end
function ctrl:GetVerticalScroll() return self.__vOffset or 0 end
setup("loot")
dg.BuildDetailTabs()
dg.BuildDetailLootView()
loadPart("Data/Data_LootToken")
local nm=string.rep("法术",6)
local items={{279031,0.125,true},{42,99}}
local boss="血色十字军指挥官莫格莱尼"
ns.DungeonLoot={demo={{"Boss",boss,"","1",items}}}
dg.ItemName=function(id) return nm,true end
dg.ItemIcon=function() return 1 end
dg.ItemMeta=function() return "单手武器 · 匕首" end
dg.CatOf=function() return "weapon" end
dg.QualOf=function() return 3 end
dg.ScheduleNameSweep=noop
dg.RequestItem=noop
dg.FlushPendingRows=function()
    for _,p in ipairs(dg.__pendRows) do
        local t=u.dungeonDetailPool.item
        t[p.idx]=t[p.idx] or p.make()
        p.paint(t[p.idx])
    end
end
local pool=u.dungeonDetailPool
local function draw(view)
    u.lootView=view
    u:RenderDungeonLoot()
end
dg.EnsureCardPool=noop
dg.CardPoolReady=function() return true end
pool.card={dg.NewBossCard(u.dungeonDetailChild,"arrow")}
draw("list")
local row=pool.item[1]
local function checkToken()
    assert(row.wishBt:IsShown() and row.name:GetWidth()+43<=row:GetWidth()-30,"wish covers name")
    local last=row.tokIcons[6]
    assert(last:IsShown() and last.__iid==ns.LootToken.tokens[279031][6])
    assert(last.pts[1][4]+last:GetWidth()+5<=row:GetWidth()-30-row.ch:GetStringWidth(),"exchange icon and drop rate overlap")
    assert(not row.tp:IsShown(),"token type overlaps icons")
end
swap(true)
checkToken()
nm="短名"
dg.PaintItemRow(row,279031)
checkToken()
assert(row.name.font[2]==14)
nm=string.rep("长",12)
dg.PaintItemRow(row,279031)
assert(row.name.font[2]<14)
swap(false)
assert(row.tp:IsShown() and row.tokIcons[6]:GetWidth()==16 and row.tokIcons[6].pts[1][4]==43+5*21)
swap(true)
draw("card")
checkToken()
assert(pool.card[1].name:GetText()==boss)
items[1]={55,51}
draw("card")
assert(not row.tokIcons[1]:IsShown() and not row.tokIcons[1].__iid and row.tp:IsShown())
assert(row.tp.pts[1][4]==43 and row.tp:GetWidth()+43+row.ch:GetStringWidth()+34<=row:GetWidth())
items[1],items[2]=nil,nil
draw("list")
assert(row.note:IsShown() and not row.wishBt:IsShown())
swap(false)
assert(not row.tp:IsShown() and row.tp:GetWidth()==0)
items[1]={279031,0.125,true}
draw("list")
assert(row.tokIcons[6]:GetWidth()==16 and row.tokIcons[6].pts[1][4]==43+5*21)
swap(true)
items[1]={13,8}
draw("list")
assert(row.wishBt:IsShown() and row.name:IsShown() and row.tp:IsShown())
swap(false)
assert(row.tp:GetWidth()==0 and row.name:GetWidth()==row:GetWidth()-43-22)
function GameTooltip:SetOwner(o) self.owner=o end
function GameTooltip:AddLine(line) self.last=line end
dg.ItemInfo=noop
dg.ItemInfoInstant=noop
row.__dfSource=string.rep(boss,4)
swap(true)
dg.ShowItemTip(row,row.__it)
assert(GameTooltip.last==row.__dfSource,"recipe sources missing from tooltip")
swap(false)
dg.ShowItemTip(row,row.__it)
assert(GameTooltip.last~=row.__dfSource)
report("loot cache, cards, tokens and wish column OK",PRE,ATLAS)
"""

MAP=BASE + r"""
function ctrl:GetFrameLevel() return self.__level or 5 end
function ctrl:SetFrameLevel(v) self.__level=v end
setup("map")
loadPart("MapUI")
local m=ns.MapModule
local boss={en="Boss",zh="血色十字军指挥官莫格莱尼",npc=123456,rare=true,lv=55,items={{1,0.125,true}}}
m.BossesFor=function() return {boss} end
m.SyncBossModel=noop
m.SkillsFor=function() return {} end
m.GuideFor=function() return "攻略内容" end
m.CardClosed=function() return {} end
m.RetryLootNames=noop
m.BossColor=function() return .2,.3,.5 end
m.DetailOf=noop
dg.ItemName=function() return "远古守护者的永恒智慧法杖",true end
dg.QualOf=function() return 3 end
dg.ItemIcon=function() return 123 end
dg.ItemMeta=function() return "双手武器 · 法杖" end
local host=panel(u.dungeonDetail)
m.frame=host
m.curId="demo"
m.BuildSide(host,m.SIDE_W,420)
m.SyncSide(host)
swap(true)
local first=host.listRows[1]
assert(first.npc.pts[1][1]=="BOTTOMLEFT" and first.fs.pts[1][1]=="TOPLEFT","map name and NPC id share line")
m.detailEn=boss.en
m.SyncSide(host)
local row=host.lootRows[1]
local function check()
    assert(row.name:GetWidth()+row.ch:GetStringWidth()+50<=row:GetWidth(),"map name obscures chance")
    assert(row.tp:GetWidth()+row.tag:GetStringWidth()+50<=row:GetWidth())
    assert(host.detName.wrap and y(host.blkLoot)>host.detName:GetStringHeight())
    assert(host.detName:GetWidth()+host.detBack:GetWidth()+6<=host.innerW)
end
check()
local external=panel(UIParent)
m.BuildSide(external,m.SIDE_W,420)
m.SyncSide(external)
assert(external.lootRows[1].tp:GetWidth()==0 and not external.detName.wrap)
swap(false)
assert(not host.detName.wrap and y(host.blkLoot)==26 and row.tp:GetWidth()==0)
swap(true)
check()
m.detailEn=nil
m.SyncSide(host)
swap(false)
assert(first.npc.pts[1][1]=="LEFT" and first.fs.pts[1][1]=="LEFT")
m.detailEn=boss.en
m.SyncSide(host)
assert(row.tp:GetWidth()==0 and not host.detName.wrap,"hidden map loot was not restored")
report("embedded map detail and detached map isolation OK",PRE,ATLAS)
"""

if __name__=="__main__":
    for saved in (False, True):
        for atlas in (False, True):
            for case in (GUIDE,QUEST,LOOT,MAP,):
                run(saved,case,atlas)
