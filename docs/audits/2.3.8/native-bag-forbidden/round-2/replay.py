"""Offline read-only replay. All Lua snippets run in a separate Elune process, never in WoW."""
import argparse
import collections
import concurrent.futures as fut
import csv
import io
import itertools
import os
from pathlib import Path
import subprocess
import sys
ap=argparse.ArgumentParser()
ap.add_argument("case",choices=["buttons","history","controls","async","fixed","bis","coin","visual","batches"])
ap.add_argument("--repo",required=True,type=Path,help="DungeonsForever git repository")
ap.add_argument("--native",required=True,type=Path,help="71619 wow-ui-source root")
ap.add_argument("--elune",required=True,type=Path,help="Elune 4.0 lua executable")
args=ap.parse_args()
if not __debug__: raise RuntimeError("Keep Python assertions enabled")
exe=args.elune.resolve(strict=True)
a=exe.parent
bl=args.native.resolve(strict=True)/"Interface"/"AddOns"
if (bl.parent.parent/"version.txt").read_text(encoding="utf-8-sig").strip()!="1.60.1.71619":
 raise ValueError("Require Forever 1.60.1.71619")
sys.stdout.reconfigure(encoding="utf-8",newline="\n")
def git(*cmd):
 return subprocess.check_output(["git","-C",str(args.repo),*cmd],env=dict(os.environ,GIT_NO_LAZY_FETCH="1",GIT_OPTIONAL_LOCKS="0",GIT_TERMINAL_PROMPT="0")).decode("utf-8")
h='b2f08abcba181149777b98a7ed5a64a3fdbdee63'
bag='DungeonsForeverGear/Core/BagArrow.lua'
bis='DungeonsForeverGear/Core/BisUI.lua'
core='DungeonsForever/Core/Core.lua'
tip='DungeonsForever/Core/TipLines.lua'
if git('rev-parse',h+':'+bag).strip()!='b5237617d68c2ee02448233516ea8fb993bb4895':
 raise ValueError("Wrong BagArrow blob")
def run(code):
 p=subprocess.run([str(exe),'-E','-'],input=code.encode(),cwd=a,timeout=30,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
 out=p.stdout.decode('utf8','replace').replace('\r','').strip()
 if p.returncode or any(x in out for x in ('ERROR','CALLERR')): raise ValueError(out[-900:])
 return out.splitlines()
def sl(rev,path,b,e):
 return '\n'.join(git('show',rev+':'+path).splitlines()[b-1:e])+'\n'
c=(bl/'Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua').read_text(encoding='utf-8').splitlines()
def excerpt(b,e):return '\n'.join(c[b-1:e])+'\n'
def rem(file,b,e):return '\n'.join((bl/file).read_text(encoding='utf-8-sig').splitlines()[b-1:e])+'\n'
extra="""
ContainerFrameMixin={}
GameTooltip={GetOwner=noop}
ContainerFrame_ShouldDoTutorialChecks=noop
C_Container.GetContainerItemQuestInfo=function() return {} end
ClearItemButtonOverlay=noop
SetItemButtonQuality=noop
SetItemButtonCount=noop
SetItemButtonDesaturated=noop
for _,k in ipairs({'SetHasItem','SetItemButtonTexture','SyncAppearanceWithHasItem','UpdateExtended','UpdateQuestItem','UpdateNewItem','UpdateJunkItem','UpdateItemContextMatching','UpdateCooldown','SetReadable','CheckUpdateTooltip','SetMatchesSearch','CheckForTutorials'}) do btn[k]=noop end
"""+excerpt(1189,1241)+"""
local function no() return false end
IsModifiedClick=no
MerchantFrame={IsShown=no}
BankFrame={IsShown=no,GetActiveBankType=noop}
Enum={BankType={Account=2}}
MailFrame={IsShown=no}
TradeFrame={IsShown=no}
C_AuctionHouse={IsSellItemValid=no}
C_Item={DoesItemExist=function() return true end,GetItemInfoInstant=function() return nil,nil,nil,nil,nil,15 end}
C_ItemSocketInfo={IsArtifactRelicItem=no}
C_MountJournal={IsItemMountEquipment=no}
C_Spell={TargetSpellIsEnchanting=no}
StackSplitFrame={Hide=noop}
EventRegistry={TriggerEvent=noop}
"""+rem('Blizzard_UIPanels_Game/Mainline/MerchantFrame.lua',910,913)+rem('Blizzard_UIPanels_Game/Mainline/BankFrameTemplates.lua',428,434)+rem('Blizzard_ObjectAPI/Mainline/ItemLocation.lua',1,70)+excerpt(1503,1622)+excerpt(1683,1698)+"""
btn.OnClick=ContainerFrameItemButtonMixin.OnClick
"""
def full(name):
 return '\ndo\n'+(bl/('Blizzard_SharedXMLBase/'+name+'.lua')).read_text(encoding='utf-8-sig')+'\nend\n'
poolbase="""
local noop=function() end
nop=noop
AddSourceLocationExclude=noop
local secret={}
function issecretvalue(o) return o==secret end
function Mixin(t,...)
 for i=1,select('#',...) do
  local a=select(i,...)
  for k,x in pairs(a) do t[k]=x end
 end
 return t
end
function CreateFromMixins(...) return Mixin({},...) end
function assertsafe(ok,...) assert(ok) end
FrameUtil={}
C_Timer={}
function CallErrorHandler(e) print('CALLERR',e) end
""" +full('SecureTypes')+full('ProxyUtil')+full('Pools')
preamble=poolbase+"""
local db={gear={arrow={on=enabled,coin=enabled,scrollTag=enabled}}}
local list={}
local coinCalls=0
local waiting={}
local errs=0
seterrorhandler(function(msg) print('ERROR',msg) errs=errs+1 end)
local addonName="DungeonsForeverGear"
local function dispatch(fn,...)
    assert(issecure())
    securecallfunction(function(...)
        debug.setstacktaint(addonName)
        fn(...)
    end,...)
    assert(issecure())
end
DF_NS={L={},LoadForeverPages=true,GearDB=function() return db end,
 TipLines={TipCfg=function() return {global=true,vendorRec=true} end,
 VendorRec=function(id) coinCalls=coinCalls+1 return id==10002 end}}
local function new()
 local t={events={},RegisterEvent=function(self,k) self.events[k]=true end,UnregisterEvent=function(self,k) self.events[k]=nil end,SetScript=function(self,k,v) self[k]=v end,Hide=noop,Show=noop,SetAllPoints=noop,EnableMouse=noop,SetFrameLevel=noop,SetPoint=noop,SetTexture=noop,SetSize=noop,CreateTexture=function() return {} end}
 list[#list+1]=t
 return t
end
function CreateFrame(...) return new() end
C_Timer={After=function(delay,fn) waiting[#waiting+1]=fn end}
local function tick()
 local n=0
 while #waiting>0 do n=n+1 assert(n<90) local cb=table.remove(waiting,1) cb() end
end
local combat=false
function InCombatLockdown() return combat end
Constants={InventoryConstants={NumBagSlots=4}}
DF_NS.BisModule={DetectSpec=function() return 'test' end,ScoreVsBisAll=function(id) return {{key='test',pct=10}} end}
DF_NS.VisualComp={RGB=function(...) return ... end}
local fakes={}
local metrics={frames=0,regions=0,created=0,writes=0,read=0}
local function render(kind)
 if combat then metrics.writes=metrics.writes+1 end
 if fault and combat and kind==fault then error('model rejection') end
end
local function region(a,typ)
 if combat then metrics.created=metrics.created+1 end
 metrics.regions=metrics.regions+1
 local t={SetSize=noop,SetPoint=noop,SetFont=noop,SetTextColor=noop,SetJustifyH=noop,
 SetText=function(self,val) render('text') self.label=val end,
 SetTexture=function(self,val) self.typ=val:find('ArrowUp') and 'A' or 'C' end, typ=typ,
 Show=function(self) render(self.typ) self.show=true end,
 Hide=function(self) render('hide') self.show=false end}
 table.insert(a,t)
 return t
end
local function pluginFrame(p)
 local o=new()
 if p then
  if combat then metrics.created=metrics.created+1 end
  metrics.frames=metrics.frames+1
  fakes[p]=o
  o.Show=function(self) render('frame') self.up=true end
  o.Hide=function(self) render('hide') self.up=false end
  o.CreateTexture=function(self) return region(o,'T') end
  o.CreateFontString=function(self) return region(o,'S') end
 end
 return o
end
local function paint(button)
 securecallfunction(function()
  local o=fakes[button]
  local t='-'
  if o and o.up then
   for _,r in ipairs(o) do if r.show then t=r.typ..(r.label or '') end end
  end
  print('PAINT',t)
 end)
end
ContainerFrameItemButtonMixin={}
local btn=ContainerFrameItemButtonMixin
BaseContainerFrameMixin={}
ContainerFrameCombinedBagsMixin={}
ContainerFrameSettingsManager={CheckBagSetup=noop,MarkBagsShownDirty=noop}
C_Container={}
NUM_CONTAINER_FRAMES=7
"""+extra+"""
local counts={[0]=1}
local current=10001
local blocked=false
local pending={}
local late=false
local function getid(b,s) if s==1 or s==2 then return current end end
C_Container.GetContainerItemInfo=function(b,s)
 local id=getid(b,s)
 if id then return {itemID=id,hyperlink="item:"..id,iconFileID=1,stackCount=1} end
end
C_Container.GetContainerItemLink=function(b,s)
 metrics.read=metrics.read+1
 if blocked then return secret end
 local id=getid(b,s)
 return id and 'item:'..id
end
C_Item.GetItemInfoInstant=function(id) return nil,nil,nil,nil,nil,id==10001 and 4 or 15 end
C_Container.GetContainerNumSlots=function(b) return counts[b] or 0 end
function IsAccountSecured() return true end
Enum.BagIndex={Backpack=0}
STARTING_BAG_INDEX=0
ENDING_BAG_INDEX=4
KEYRING_CONTAINER=-1
Enum.BagIndex.Keyring=-1
Enum.BagIndex.ReagentBag=5
function GetKeyRingSize() return counts[-1] or 0 end
Item={}
function Item:CreateFromBagAndSlot(b,s)
 return {IsItemEmpty=function() return getid(b,s)==nil end,
 IsDataEvictable=no,
 ContinueWithCancelOnRecordLoad=function(self,cb)
  local v={cb=cb,id=getid(b,s)}
  if late then table.insert(pending,v) else cb(v.id,true) end
  return function() v.canceled=true end
 end}
end
local function deliver()
 local n=0
 for _,v in ipairs(pending) do if not v.canceled then n=n+1 v.cb(v.id,true) end end
 pending={}
 return n
end
PlaySound=noop
SOUNDKIT={}
UpdateNewItemList=noop
UpdateContainerFrameAnchors=noop
EnchantingItemButtonAnimMixin={OnLoad=noop,OnHide=noop}
InputUtil={IsGamepadUIEnabled=no}
"""+excerpt(120,135)+excerpt(535,578)+excerpt(759,783)+excerpt(785,840)+excerpt(863,870)+excerpt(992,1106)+excerpt(1155,1187)+excerpt(1295,1318)+excerpt(1649,1681)+excerpt(1816,1864)+excerpt(2016,2048)+excerpt(2904,2946)+rem('Blizzard_ObjectAPI/Mainline/ContinuableContainer.lua',1,130)+"""
local born=0
local callsAttr=0
local function setID(self,x) self.fakeID=x end
local function getID(self) return self.fakeID end
function CreateFrame(typ,name,p,template)
 if typ~='ItemButton' then return pluginFrame(p) end
 assert(template=='ContainerFrameItemButtonTemplate')
 born=born+1
 local b=CreateFromMixins(ContainerFrameItemButtonMixin)
 b.serial=born
 b.SetID=setID
 b.GetID=getID
 b.Cooldown={Hide=noop}
 b.IsMouseMotionFocus=no
 b.SetAttribute=function(self,k,v) callsAttr=callsAttr+1 self:OnAttributeChanged(k,v) end
 b.GetParent=function() return p end
 b.Show=function(self) self.visible=true end
 b.Hide=function(self) if self.visible then self:OnHide() end self.visible=false end
 b.IsShown=function(self) return self.visible end
 b.ClearAllPoints=noop
 b.RegisterForClicks=noop
 b.RegisterForDrag=noop
 b.GetFrameLevel=function() return 10 end
 b.SetItemLocationCallback=function(self,cb) self.loc=cb end
 b.Highlight={Hide=noop}
 b:OnLoad()
 return b
end
"""
iu='Blizzard_FrameXMLUtil/ItemUtil.lua'
preamble+="""
function CreateSecureDelegate(fn) return function(...) return securecallfunction(fn,...) end end
BankFrameBaseMixin={}
""" +rem(iu,1,30)+rem(iu,138,148)+rem('Blizzard_UIPanels_Game/Mainline/BankFrameTemplates.lua',93,95)+"""
BankFrame.GetActiveBankType=BankFrameBaseMixin.GetActiveBankType
BankFrame.BankPanel={IsShown=no}
NUM_BAG_FRAMES=4
Constants.InventoryConstants.NumBagSlots=4
C_NewItems={RemoveNewItem=noop}
C_Container.GetContainerItemCooldown=function() return 0,0,1 end
C_Container.HasContainerItem=function(b,s) return getid(b,s)~=nil end
CooldownFrame_Set=noop
SetItemButtonTextureVertexColor=noop
""" +excerpt(55,73)+"""local BagUpdaterFrame=CreateFromMixins(BagUpdaterMixin)
""" +excerpt(83,86)+excerpt(92,106)+excerpt(290,323)+excerpt(368,376)+excerpt(393,397)+excerpt(436,450)+excerpt(588,641)+excerpt(876,886)+excerpt(1249,1255)+excerpt(1284,1293)+excerpt(1970,2014)+excerpt(2316,2325)+excerpt(2332,2381)+'end\n'+excerpt(2416,2422)+excerpt(2948,2954)+excerpt(2730,2742)+excerpt(2857,2887)+"""
ContainerFrameBackpackMixin={}
""" +excerpt(2792,2798)+"""
HelpTip={Hide=noop}
EventRegistry.RegisterCallback=noop
EventRegistry.UnregisterCallback=noop
AnchorUtil={GridLayout=noop}
Enum.BagIndex.CharacterBankTab_1=6
Enum.BagIndex.CharacterBankTab_9=14
Enum.BagIndex.AccountBankTab_1=15
Enum.BagIndex.AccountBankTab_9=23
ContainerFrameSettingsManager.isUsingCombinedBags=combo
""" +excerpt(2460,2468)+"""
ContainerFrame_AllowedToOpenBags=function() return true end
local function nativeFrame(combined)
 local f=CreateFromMixins(BaseContainerFrameMixin,ContainerFrameMixin,combined and ContainerFrameCombinedBagsMixin or {})
 f.PortraitButton={SetID=noop,SetupMenu=noop}
 for _,k in ipairs({'RegisterEvent','UnregisterEvent','SetPortraitTextureSizeAndOffset','SetTitleOffsets','Raise','UpdateName','UpdateBackground','UpdateMiscellaneousFrames','UpdateFrameSize','GetInitialItemAnchor','GetAnchorLayout','LayoutAddSlots','CheckUpdateDynamicContents','UpdateFilterIcon','UpdateSearchBox','CloseTutorial','UpdateItemContextMatching'}) do f[k]=noop end
 f.GetID=getID
 f.SetID=setID
 f.IsShown=function(self) return self.visible==true end
 f.Show=function(self) self.visible=true self:OnShow() end
 f.Hide=function(self) self.visible=false self:OnHide() end
 f.OnShow=f.OnShow or ContainerFrame_OnShow
 f.OnHide=f.OnHide or ContainerFrame_OnHide
 f.UpdateTokenTracker=noop
 f.ClearBagHighlights=noop
 ContainerFrame_OnLoad(f)
 return f
end
ContainerFrameContainer={ContainerFrames={}}
for i=1,7 do
 local cf=nativeFrame(false)
 if i==1 then Mixin(cf,ContainerFrameBackpackMixin)
  cf.OnShow=ContainerFrameTokenWatcherMixin.OnShow
  cf.OnHide=ContainerFrameTokenWatcherMixin.OnHide
 elseif i==6 then cf.canUseForReagentBag=true end
 _G['ContainerFrame'..i]=cf
 ContainerFrameContainer.ContainerFrames[i]=cf
end
ContainerFrameCombinedBags=nativeFrame(true)
local f=combo and ContainerFrameCombinedBags or (startbag==1 and ContainerFrame2 or ContainerFrame1)
local function change(b)
 for i=1,4 do ContainerFrame_OnEvent(f,'BAG_UPDATE',b) end
 BagUpdaterFrame:Clean()
 ContainerFrame_OnEvent(f,'BAG_UPDATE_COOLDOWN')
 ContainerFrame_OnEvent(f,'ITEM_LOCK_CHANGED',b,1)
end
local expectedB,expectedS
local function use(b,s)
 print('CLICK',debug.getstacktaint() or 'clean',b,s)
 if expectedB then assert(b==expectedB and s==expectedS) end
end
C_Container.UseContainerItem=use
local function click(o,eb,es)
 expectedB,expectedS=eb,es
 assert(issecure())
 securecallfunction(function()
  print('VAR',issecurevariable(o,'bagID'),issecurevariable(o,'GetBagID'),issecurevariable(o,'OnClick'),issecurevariable(o,'fakeID'),issecurevariable(f,'Items'),issecurevariable(f,'size'),issecurevariable(f,'UpdateItems'))
  o:OnClick('RightButton')
 end)
 assert(issecure())
end
local function open(b,n)
 counts={[b]=n}
 if combo and b~=0 then counts[0]=1 end
 OpenBag(b)
end
local bagHandler, dataHandler
DF_NS.OnItemData=function(callback) dataHandler=callback end
DF_NS.BagBus={OnChanged=function(_,fn) bagHandler=fn end, OnItemData=function(_,fn) dataHandler=fn end}
local function send(event)
 dispatch(function()
  for _,frame in ipairs(list) do
   if frame.OnEvent and frame.events[event] then frame:OnEvent(event) end
  end
  if event=='BAG_UPDATE_DELAYED' and bagHandler then bagHandler() end
  if event=='ITEM_DATA_LOAD_RESULT' and dataHandler then dataHandler(nil,{[6948]=true}) end
  tick()
 end)
end
"""
plugin=git('show',h+':'+bag)
start="""
if actuallyLate then combat=true current=seed open(startbag,1) end
if not skip then
 local plugin=assert(loadstring([====[
"""+plugin+"""
]====],"@BagArrow.lua"))
 dispatch(plugin)
 dispatch(tick)
 if actuallyLate then send('ADDON_LOADED') else send('PLAYER_LOGIN') send('PLAYER_ENTERING_WORLD') end
end
local function check()
 assert(issecure())
 securecallfunction(function()
  print('COUNTS',born,callsAttr,metrics.frames,metrics.regions,metrics.created,metrics.writes,metrics.read,errs)
 end)
end
"""
def build(mode,combo,body):
 return 'enabled='+str(mode=='on').lower()+' skip='+str(mode=='absent').lower()+' combo='+str(combo).lower()+'\n'+preamble+start+body+'\ncheck()\n'

if args.case=='buttons':
    matrix="""
    local function flush() dispatch(tick) assert(issecure()) end
    local function snap(b,s)
     local o=f.Items[1]
     assert(o:GetBagID()==b and o:GetID()==s)
     print('STAGE',b,s)
     paint(o)
     for i,button in f:EnumerateValidItems() do
      local eb=combo and i>s and 0 or b
      local es=combo and i>s and 1 or s-i+1
      assert(issecure() and button:GetBagID()==eb and button:GetID()==es)
      assert(issecurevariable(button,'isExtended') and issecurevariable(button,'containerFrame'))
      click(button,eb,es)
     end
    end
    local function regen()
     combat=false
     send('PLAYER_REGEN_ENABLED')
    end
    if scenario=='cold' or scenario=='late' then
     combat=true
     if scenario=='cold' then open(startbag,1) end
     flush()
     snap(startbag,1)
     regen()
     snap(startbag,1)
    else
     open(startbag,1)
     flush()
     snap(startbag,1)
    end
    local old=f.Items[1]
    local b=scenario=='same' and 0 or startbag+1
    local n=scenario=='same' and 1 or 2
    if scenario=='moveslot' then b=0 end
    f:Hide()
    combat=true
    current=6948
    late=scenario~='sync'
    blocked=scenario=='unreadable' or scenario=='retry'
    open(b,n)
    assert(old==f.Items[1])
    snap(b,n)
    if scenario=='cancel' then
     f:Hide()
     assert(deliver()==0)
     open(b,n)
    elseif scenario=='dirty' or scenario=='retry' then
     change(b)
     send('BAG_UPDATE_DELAYED')
     send('ITEM_DATA_LOAD_RESULT')
    elseif scenario=='stack' then
     change(b)
     change(b)
    end
    local done=deliver()
    assert(done==(late and f.size or 0))
    flush()
    snap(b,n)
    blocked=false
    regen()
    snap(b,n)
    late=false
    change(b)
    flush()
    snap(b,n)
    for j=1,4 do
     combat=true
     current=warmid
     change(b)
     send('BAG_UPDATE_DELAYED')
     flush()
     snap(b,n)
     current=j%2==0 and 6948 or 13512
     change(b)
     send('ITEM_DATA_LOAD_RESULT')
     flush()
     snap(b,n)
     regen()
     snap(b,n)
    end
    """
    def sim(c):
     combo,mode,sc,item=c
     buf='current='+str(item)+' local warmid=current local scenario="'+sc+'"\n'
     src=build(mode,combo,buf+matrix)
     if sc=='late':
      src="actuallyLate=true seed="+str(item)+"\n"+src
     basebag=0 if combo or sc in ('same','moveslot') else 1
     src='startbag='+str(basebag)+'\n'+src
     data=run(src)
     paints=[]; clicks=[]; stats=[]; var=[]
     for line in data:
      name,*vals=line.split('\t')
      if name=='PAINT': paints.append(vals[0])
      if name=='CLICK': clicks.append(vals)
      if name=='COUNTS': stats=list(map(int,vals))
      if name=='VAR': var.append(vals)
     assert len(stats)==8 and stats[-1]==stats[4]==0 and len(var)==len(clicks)>0 and all(r[:7]==['true']*7 for r in var), (c,stats,var[:2])
     assert all(s=='clean' for s,b,p in clicks),c
     assert len(paints)==17+(sc in ['cold','late']),paints
     assert len(clicks)==(17 if sc=='same' else (49 if combo and sc!='moveslot' else 33))+(sc in ['late','cold'])
     assert paints[-16]==('-' if sc=='sync' else paints[-17])
     assert stats[2]==0 if mode!='on' else stats[2]>=1
     assert stats[6]>0 if mode!='absent' else stats[6]==0
     expected={10001:'A',10002:'C',274947:'S火伤'}[item] if mode=='on' else '-'
     if sc in ('cold','late'): assert paints[0]=='-'
     assert paints[-17]==expected,(c,paints)
     assert paints[-13]=='-' and paints[-1]=='-',(c,paints)
     return ['combined' if combo else 'separate',mode,sc,item,*paints[-17:-12],len(clicks),sum(s!='clean' for s,b,p in clicks),*stats,basebag,0 if sc in ('same','moveslot') else basebag+1]
    cases=list(itertools.product([False,True],['absent','off','on'],['sync','same','moveslot','cross','cancel','stack','dirty','cold','late','unreadable','retry'],[10001,10002,274947]))
    with fut.ThreadPoolExecutor(max_workers=5) as t: rows=list(t.map(sim,cases))
    out=io.StringIO()
    w=csv.writer(out,lineterminator='\n')
    w.writerow('bags,mode,case,seed,old,rebound,delivered,regen,next_refresh,clicks,unclean,buttons,attributes,overlays,regions,combat_created,combat_writes,link_reads,errors,start_bag,next_bag'.split(','))
    w.writerows(rows)
    print(out.getvalue(),end="")


if args.case=='async':

    dn='DungeonsForever/Core/DungeonUI.lua'
    obj='Blizzard_ObjectAPI/Mainline/'
    before="""
    local cached=false
    C_Item.RequestLoadItemDataByID=noop
    C_Item.DoesItemExistByID=function() return true end
    C_Item.GetItemID=function(loc) return current end
    C_Item.IsItemDataCached=function() return cached end
    C_Item.GetItemInfoInstant=function(id) return id,nil,nil,nil,nil,4 end
    C_Item.GetItemInfo=function(id) if hit then return "cached" end end
    C_QuestLog={}
    C_Timer.NewTimer=function(delay,fn) C_Timer.After(delay,fn) return {} end
    local DG={FlushItemCards=noop}
    local U={}
    local L={}
    local ns={PageVisible=function() return visible end}
    local BG={built=true,RequestRender=noop,ScheduleSweep=noop}
    local function SpecRec() return {} end
    local ALL_SLOT_KEYS={'head'}
    local function CurItem() return target end
    local function CurEnch() return nil end
    """ +rem(obj+'Item.lua',1,348)+rem(obj+'AsyncCallbackSystem.lua',1,112)+"""
    local mainCode=assert(loadstring([==[local DG,U,L,ns=...
    """+sl(h,dn,5414,5419)+sl(h,dn,5442,5474)+sl(h,dn,5827,5835)+sl(h,dn,5969,6056)+"""
    ]==],"@DungeonUI-parts.lua"))
    local gearCode=assert(loadstring([==[local DG,ns,BG,SpecRec,ALL_SLOT_KEYS,CurItem,CurEnch=...
    """+sl(h,bis,6677,6818)+"""
    ]==],"@BisUI-parts.lua"))
    securecallfunction(function() debug.setstacktaint('DungeonsForever') mainCode(DG,U,L,ns) end)
    dispatch(gearCode,DG,ns,BG,SpecRec,ALL_SLOT_KEYS,CurItem,CurEnch)
    """+"""
    if omit then dispatch(function() DG.ContinueOnItemLoad=noop end) end
    local function request() dispatch(function() BG.SweepNames() end) end
    local function record(msg)
     print(msg,issecurevariable(f.Items[1],'isExtended'),issecurevariable(f.Items[1],'bagID'),issecurevariable(f.Items[1],'fakeID'),issecurevariable(f,'Items'))
    end
    local function finish()
     cached=true
     ItemEventListener:OnEvent('ITEM_DATA_LOAD_RESULT',current,true)
     print('FINISH',debug.getstacktaint() or 'clean')
    end
    local standby=CreateFrame('ItemButton',nil,f,'ContainerFrameItemButtonTemplate')
    local orig=CreateFrame
    local growing=false
    CreateFrame=function(kind,...)
     if growing and kind=='ItemButton' then
      print('CREATE',debug.getstacktaint() or 'clean')
      return standby
     end
     return orig(kind,...)
    end
    local attr=standby.SetAttribute
    standby.SetAttribute=function(self,k,v)
     print('ATTR',debug.getstacktaint() or 'clean')
     if model then
      assert(k=='bagid' and v==0)
      securecallfunction(function() debug.setstacktaint(nil) standby:OnAttributeChanged('bagid',0) end)
     else attr(self,k,v) end
    end
    if model then
     standby.SetID=function(self,v)
      assert(v==1)
      securecallfunction(function() debug.setstacktaint(nil) standby.fakeID=1 end)
     end
    end
    """
    body="""
    combat=true
    if order=='before' then request() end
    securecallfunction(function() open(0,1) print('OPEN',debug.getstacktaint() or 'clean') end)
    if order=='after' then request() end
    securecallfunction(function() local que=ItemEventListener:GetCallbacks(current) print("QUEUE",debug.getstacktaint() or "clean",#que) end)
    if cancel then securecallfunction(f.Hide,f) end
    securecallfunction(finish)
    securecallfunction(function() record('DONE') assert(f.refresh==nil) end)
    local old=f.Items[1]
    if not cancel then
     click(old,0,1)
     securecallfunction(f.Hide,f)
    end
    if reset then old.isExtended=false end
    cached=false
    growing=true
    current=6948
    securecallfunction(function()
     open(0,nxt)
     print('REOPEN',debug.getstacktaint() or 'clean')
    end)
    securecallfunction(finish)
    combat=false
    send('PLAYER_REGEN_ENABLED')
    securecallfunction(function() record('FINAL') assert(f.Items[1]==old and (nxt==1 or f.Items[2]==standby)) end)
    click(old,0,nxt)
    if nxt==2 then click(standby,0,1) end
    """
    def sim8(params):
     case,n,combo,model,mode=params
     ini='target=10001 visible=true '
     ini+=dict(none='order="none"',first='order="before"',second='order="after"',other='order="before" target=10002',hidden='order="before" visible=false',cached='order="before" hit=true',canceled='order="before" cancel=true',without_callback='order="before" omit=true',reset='order="before" reset=true')[case]
     ini+=' nxt='+str(n)+' model='+str(model).lower()+'\n'
     src=ini+build(mode,combo,body).replace('if actuallyLate then combat=true current=seed',before+'\nif actuallyLate then combat=true current=seed')
     data=run(src)
     r=collections.defaultdict(list)
     for line in data:
      k,*v=line.split('\t')
      r[k].append(v)
     assert len(r['CLICK'])==n+(case!='canceled') and len(r['CREATE'])==n-1 and r['COUNTS'][0][-1]=='0'
     return [case,n,int(combo),int(model),mode,*r['QUEUE'][0],r['OPEN'][0][0],r['FINISH'][0][0],*r['DONE'][0][:3],r['REOPEN'][0][0],r['CREATE'][0][0] if n==2 else '-',r['ATTR'][0][0] if n==2 else '-',r['CLICK'][0][0] if case!='canceled' else '-',r['CLICK'][-n][0],r['CLICK'][-1][0] if n==2 else '-']

    xs=list(itertools.product(['none','first','second','other','hidden','cached','canceled','without_callback','reset'],[1,2],[False,True],[False,True],['absent','on']))
    with fut.ThreadPoolExecutor(max_workers=4) as t: out=list(t.map(sim8,xs))
    print('case,slots,combined,second_both_isolated,bagarrow,queue,queue_count,open,finish,isExtended_clean,bagID_clean,slot_clean,reopen,new_frame_entry,new_attribute_entry,first_click,reused_click,added_click')
    for r in out: print(','.join(map(str,r)))


if args.case=='fixed':

    dn='DungeonsForever/Core/DungeonUI.lua'
    obj='Blizzard_ObjectAPI/Mainline/'
    before="""
    local cached=false
    C_Item.RequestLoadItemDataByID=function(id) if id>20000 and (not tails or id~=20002) then ItemEventListener:OnEvent('ITEM_DATA_LOAD_RESULT',id,true) end end
    C_Item.DoesItemExistByID=function() return true end
    C_Item.GetItemID=function(loc) return loc.slotIndex==1 and current or 20000+loc.slotIndex end
    C_Item.IsItemDataCached=function(loc) return (loc.slotIndex~=1 and (not tails or loc.slotIndex~=2)) or cached end
    C_Item.GetItemInfoInstant=function(id) return id,nil,nil,nil,nil,4 end
    C_Item.GetItemInfo=function(id) if hit then return "cached" end end
    C_QuestLog={}
    C_Timer.NewTimer=function(delay,fn) C_Timer.After(delay,fn) return {} end
    local DG={FlushItemCards=noop}
    local U={}
    local L={}
    local ns={PageVisible=function() return visible end}
    local BG={built=true,RequestRender=noop,ScheduleSweep=noop}
    local function SpecRec() return {} end
    local ALL_SLOT_KEYS={'head'}
    local function CurItem() return target end
    local function CurEnch() return nil end
    """ +rem(obj+'Item.lua',1,348)+rem(obj+'AsyncCallbackSystem.lua',1,112)+"""
    local mainCode=assert(loadstring([==[local DG,U,L,ns=...
    """+sl(h,dn,5414,5419)+sl(h,dn,5442,5474)+sl(h,dn,5827,5835)+sl(h,dn,5969,6056)+"""
    ]==],"@DungeonUI-parts.lua"))
    local gearCode=assert(loadstring([==[local DG,ns,BG,SpecRec,ALL_SLOT_KEYS,CurItem,CurEnch=...
    """+sl(h,bis,6677,6818)+"""
    ]==],"@BisUI-parts.lua"))
    securecallfunction(function() debug.setstacktaint('DungeonsForever') mainCode(DG,U,L,ns) end)
    dispatch(gearCode,DG,ns,BG,SpecRec,ALL_SLOT_KEYS,CurItem,CurEnch)
    """+"""
    if omit then dispatch(function() DG.ContinueOnItemLoad=noop end) end
    local function request() dispatch(function() BG.SweepNames() end) end
    local function record(msg)
     print(msg,issecurevariable(f.Items[1],'isExtended'),issecurevariable(f.Items[1],'bagID'),issecurevariable(f.Items[1],'fakeID'),issecurevariable(f,'Items'))
    end
    local function finish()
     cached=true
     ItemEventListener:OnEvent('ITEM_DATA_LOAD_RESULT',current,true)
     print('FINISH',debug.getstacktaint() or 'clean')
    end

    local function inspect(stage)
     securecallfunction(function()
      local x,y,z=0,0,0
      for i=1,n do
       local b=f.Items[i]
       if not issecurevariable(b,'isExtended') then x=x+1 end
       if not issecurevariable(b,'bagID') then y=y+1 end
       if not issecurevariable(b,'fakeID') then z=z+1 end
      end
      print(stage,x,y,z)
     end)
    end
    local buttons={}
    local function every()
     for i=1,n do
      securecallfunction(function() buttons[i]:OnClick('RightButton') end)
     end
    end
    do
     local cs=CreateFrame
     CreateFrame=function(ty,...)
      local b=cs(ty,...)
      if ty=='ItemButton' then
       buttons[#buttons+1]=b
       if isolated then
        b.SetID=function(self,v)
         """ + '\n'.join('if v==%d then securecallfunction(function() debug.setstacktaint(nil) b.fakeID=%d end) return end'%(j,j) for j in range(1,17))+"""
         error('unexpected')
        end
       end
      end
      return b
     end
    end
    """
    body="""
    combat=fighting
    if order=='before' then request() end
    securecallfunction(function() open(0,n) print('OPEN',debug.getstacktaint() or 'clean') end)
    if order=='after' then request() end
    securecallfunction(finish)
    if tails then
     securecallfunction(function()
       assert(f.refresh~=nil)
       ItemEventListener:OnEvent('ITEM_DATA_LOAD_RESULT',20002,true)
     end)
    end
    inspect('LOADED')
    every()
    securecallfunction(f.Hide,f)
    current=6948
    tails=false
    cached=false
    securecallfunction(function() open(0,n) print('SECOND',debug.getstacktaint() or 'clean') end)
    securecallfunction(finish)
    combat=false
    send('PLAYER_REGEN_ENABLED')
    inspect('AGAIN')
    every()
    """
    def same(args):
     n,fight,order,iso,combo,tail=args
     src=build('on',combo,body).replace('if s==1 or s==2 then return current end', 'return s==1 and current or 20000+s').replace('if actuallyLate then combat=true current=seed',before+'\nif actuallyLate then combat=true current=seed')
     src='tails='+str(tail).lower()+' visible=true target=10001 n='+str(n)+' fighting='+str(fight).lower()+' isolated='+str(iso).lower()+' order="'+order+'"\n'+src
     data=run(src)
     r=collections.defaultdict(list)
     for line in data:
      k,*v=line.split('\t')
      r[k].append(v)
     assert all(sorted(int(v[2]) for v in part)==list(range(1,n+1)) for part in (r['CLICK'][:n],r['CLICK'][n:]))
     assert len(r['CLICK'])==n*2 and r['COUNTS'][0][-1]=='0' and int(r['COUNTS'][0][0])==n, data
     return [n,int(fight),order,int(iso),int(combo),int(tail),r['OPEN'][0][0],*r['LOADED'][0],sum(t[0]!='clean' for t in r['CLICK'][:n]),r['SECOND'][0][0],*r['AGAIN'][0],sum(t[0]!='clean' for t in r['CLICK'][n:])]
    xs=[r for r in itertools.product([1,2,16],[True,False],['before','after','none'],[False,True],[False,True],[False,True]) if not r[-1] or r[0]>1]
    with fut.ThreadPoolExecutor(max_workers=4) as t: out=list(t.map(same,xs))
    print('slots,combat,order,slot_isolated,combined,other_last,open,extended_d1,bag_d1,slot_d1,click_d1,reopen,extended_d2,bag_d2,slot_d2,click_d2')
    for r in out: print(','.join(map(str,r)))


if args.case=='history':

    def hist(rev,combo,warmed,attr,slot):
     code=build('on',combo,"""
    securecallfunction(function()
     ContainerFrameUtil_GetShownFrameForID(0)
     print('LOOKUP',debug.getstacktaint() or 'clean')
    end)
    securecallfunction(function()
     open(0,1)
     print('OPEN',debug.getstacktaint() or 'clean')
    end)
    dispatch(tick)
    assert(issecure())
    assert(issecurevariable(stable,'GetBagID') and issecurevariable(stable,'GetID') and issecurevariable(stable,'OnClick'))
    securecallfunction(function()
     assert(f.Items[1]==stable)
     print('VARS',issecurevariable(f,'Items'),issecurevariable(stable,'bagID'),issecurevariable(stable,'fakeID'),issecurevariable(stable,'isExtended'))
    end)
    click(stable,0,1)
    combat=true
    send('BAG_UPDATE_DELAYED')
    click(stable,0,1)
    combat=false
    send('PLAYER_REGEN_ENABLED')
    click(stable,0,1)
    """).replace(plugin,git('show',rev+':'+bag))
     before="""
    local stable=CreateFrame('ItemButton',nil,f,'ContainerFrameItemButtonTemplate')
    local orig=CreateFrame
    CreateFrame=function(kind,...) 
     if kind=='ItemButton' then
      print('CREATE',debug.getstacktaint() or 'clean')
      return stable
     end
     return orig(kind,...)
    end
    if attrC then
     stable.SetAttribute=function(self,k,v)
      assert(k=='bagid' and v==0)
      securecallfunction(function()
       debug.setstacktaint(nil)
       assert(issecure())
       stable:OnAttributeChanged('bagid',0)
      end)
     end
    end
    if slotC then
     stable.SetID=function(self,v)
      assert(v==1)
      securecallfunction(function()
       debug.setstacktaint(nil)
       assert(issecure())
       stable.fakeID=1
      end)
     end
    end
    if prewarm then ContainerFrameUtil_GetShownFrameForID(0) end
    """
     prefix='attrC='+str(attr).lower()+' slotC='+str(slot).lower()+' prewarm='+str(warmed).lower()+'\n'
     code=prefix+code.replace('if actuallyLate then combat=true current=seed',before+'if actuallyLate then combat=true current=seed')
     d=run(code)
     r=collections.defaultdict(list)
     for line in d:
      k,*v=line.split('\t')
      r[k].append(v)
     assert len(r['CLICK'])==3 and len(r['CREATE'])==1 and r['COUNTS'][0][-1]=='0'
     return [rev[:7],int(combo),int(warmed),int(attr),int(slot),r['LOOKUP'][0][0],r['CREATE'][0][0],r['OPEN'][0][0],*r['VARS'][0][:4],*[v[0] for v in r['CLICK']]]
    xs=list(itertools.product(['b4d64008c55567f2903c4109f881c2c406f39364','89b8f6165c513973525797190e3da387c46f47cf','2dd879479ccf40fd870f98c672f7d160012e5e0f','397e425fb3483f4aa106d26bd336236a47efa99c',h],[False,True],[False,True],[False,True],[False,True]))
    with fut.ThreadPoolExecutor(max_workers=4) as t: out=list(t.map(lambda c:hist(*c),xs))
    print('commit,combined,warmed,attribute_isolated,slot_isolated,lookup,create,open,Items_clean,bagID_clean,slot_clean,isExtended_clean,first,combat,after')
    for r in out: print(','.join(map(str,r)))


if args.case=='controls':

    table={
    'clean':'',
    'badge':"old.badge=tonumber('1000')",
    'bagID':"old.bagID=tonumber('0')",
    'containerFrame':"old.containerFrame=f",
    'parentItems':"f.Items={old}",
    'parentSize':"f.size=tonumber('1')",
    'updateCall':"f:UpdateItems()",
    'extended':"old.isExtended=(tonumber('1')==2)",
    'read':"local id=old:GetBagID() local s=old:GetID()",
    }
    def ctrl(x):
     kind,reset,combo=x
     target=table[kind]
     body="""
    open(0,1)
    dispatch(tick)
    local old=f.Items[1]
    local standby=CreateFrame('ItemButton',nil,f,'ContainerFrameItemButtonTemplate')
    local orig=CreateFrame
    CreateFrame=function(kind,...)
     if kind=='ItemButton' then
      print('CREATE',debug.getstacktaint() or 'clean')
      return standby
     end
     return orig(kind,...)
    end
    local attr=standby.SetAttribute
    standby.SetAttribute=function(self,k,v)
     print('ATTR',debug.getstacktaint() or 'clean')
     attr(self,k,v)
    end
    click(old,0,1)
    combat=true
    securecallfunction(function()
     debug.setstacktaint('TestSource')
     TARGET
    end)
    securecallfunction(function() f:UpdateItems() end)
    dispatch(tick)
    print('DIRTY',issecurevariable(old,'isExtended'),issecurevariable(old,'bagID'),issecurevariable(f,'Items'),issecurevariable(f,'size'))
    click(old,0,1)
    securecallfunction(function() f:Hide() end)
    if reset then old.isExtended=false end
    securecallfunction(function() open(0,2) end)
    dispatch(tick)
    securecallfunction(function() assert(f.Items[1]==old and f.Items[2]==standby) end)
    click(old,0,2)
    click(standby,0,1)
    combat=false
    send('PLAYER_REGEN_ENABLED')
    click(old,0,2)
    click(standby,0,1)
    """.replace('TARGET',target)
     src=build('on',combo,'local reset='+str(reset).lower()+'\n'+body)
     d=run(src)
     r=collections.defaultdict(list)
     for line in d:
      k,*v=line.split('\t')
      r[k].append(v)
     assert len(r['CLICK'])==6 and len(r['CREATE'])==1 and r['COUNTS'][0][-1]=='0'
     return [kind,int(reset),int(combo),*r['DIRTY'][0][:4],r['CREATE'][0][0],r['ATTR'][0][0],*[v[0] for v in r['CLICK']]]
    xs=list(itertools.product(table,[False,True],[False,True]))
    with fut.ThreadPoolExecutor(max_workers=4) as t: out=list(t.map(ctrl,xs))
    print('case,reset_extended,combined,isExtended_clean,bagID_clean,Items_clean,size_clean,new_frame_entry,new_attr_entry,before,first,old,new,old_regen,new_regen')
    for r in out: print(','.join(map(str,r)))


if args.case=='bis':

    prep="""
    local ns=DF_NS
    local BG=ns.BisModule
    local DG={}
    C_Item.GetItemInfo=function(id) return 'gear','item:'..id end
    """ +sl(h,'DungeonsForever/Core/DungeonUI.lua',5414,5419)+sl(h,'DungeonsForever/Core/DungeonUI.lua',5843,5851)+"""
    local L={}
    local USABLE={}
    local W_KEYS={{'STRENGTH','STR'}}
    local dpsCache,dpsMiss,statSeen,statCache={},{},{},{}
    local dpsGen=0
    local function PlayerClassSlug() return 'test' end
    local function CatalogSlotOf() return 'head' end
    local function SpecWeights() return {STRENGTH=1} end
    local function zero() return 0 end
    local SPEC_DIR={test={{key='test',role='phys',label='example'}}}
    BG.cls='test'
    BG.RAW_ALIAS={ITEM_MOD_STRENGTH_SHORT='STRENGTH'}
    BG.RATING_TO_PCT={}
    BG.IsT05=no
    BG.VendorFacOK=function() return true end
    BG.RaceStatMult=noop
    BG.EffectScore=zero
    BG.CapCtx=noop
    BG.SetDelta=zero
    BG.speedCache={}
    function GetInventorySlotInfo() return 1 end
    local eqid=10101
    function GetInventoryItemID() return eqid end
    function GetInventoryItemLink() return 'item:'..eqid end
    C_Item.GetItemStats=function(key)
     if statsAPI then
      return {ITEM_MOD_STRENGTH_SHORT=key=='item:10001' and 20 or (key=='item:10101' and 10 or 40)}
     end
    end
    UIParent={}
    local create=CreateFrame
    local idtip
    local tipCount,scanCount=0,0
    DFBisDpsTipTextLeft1={GetText=function() if blank then return nil end return (idtip=='item:10001' and '+20 STR' or (idtip=='item:10101' and '+10 STR' or '+40 STR')) end}
    CreateFrame=function(kind,name,p,templ)
     if kind~='GameTooltip' then return create(kind,name,p,templ) end
     print('TIP',name,combat,debug.getstacktaint() or 'clean')
     tipCount=tipCount+1
     if fail and combat then error('simulated unavailable') end
     return {SetAlpha=noop,SetOwner=noop,ClearLines=noop,
     SetHyperlink=function(self,link) idtip=link scanCount=scanCount+1 print('SCAN',link,combat,debug.getstacktaint() or 'clean') end,
     NumLines=function() return blank and 0 or 1 end}
    end
    """ +''.join(sl(h,bis,b,e) for b,e in [(604,808),(859,1016),(3367,3393),(9580,9699),(9751,9876)])+"""
    local function countsNow()
     securecallfunction(function()
      print('TIPSTATE',tipCount,scanCount,BG.__dpsDead or false,tipStatCache[10001]==false,dpsMiss[10001] or false)
     end)
    end
    """
    main="""
    combat=true
    open(0,1)
    dispatch(tick)
    local o=f.Items[1]
    paint(o)
    click(o,0,1)
    countsNow()
    combat=false
    blank=false
    send('PLAYER_REGEN_ENABLED')
    dispatch(function() dataHandler(nil,{[10001]=true}) tick() end)
    paint(o)
    countsNow()
    eqid=10102
    send('PLAYER_EQUIPMENT_CHANGED')
    send('BAG_UPDATE_DELAYED')
    paint(o)
    dispatch(function() print('CALC',DF_NS.BagArrow.Decide(10001,'item:10001')) end)
    dispatch(function() dataHandler(nil,{[10001]=true}) tick() end)
    paint(o)
    countsNow()
    current=6948
    change(0)
    dispatch(tick)
    click(o,0,1)
    """
    for name,settings in [('stats','statsAPI=true'),('fallback',''),('empty','blank=true'),('creation_error','fail=true')]:
     print(name)
     src=build('on',False,main).replace('if actuallyLate then combat=true current=seed',settings+'\n'+prep+'\nif actuallyLate then combat=true current=seed')
     print('\n'.join(run(src)))


if args.case=='coin':

    for rev in ['397e425fb3483f4aa106d26bd336236a47efa99c',h]:
     prep="""
    local ns=DF_NS
    local TL=ns.TipLines
    local Cfg=TL.TipCfg
    local L=setmetatable({},{__index=function(t,k) return k end})
    local IsSecret=issecretvalue
    local loads,sub=0,0
    local function ready()
     ns.ProfAPI={AHPriceOf=function() return 100 end,NPCSellPriceOf=function() return 100 end,OnPricesChanged=function() sub=sub+1 end}
    end
    C_AddOns={LoadAddOn=function() loads=loads+1 print('LOAD',combat,debug.getstacktaint() or 'clean') ready() end}
    """ +sl(rev,core,592,629 if rev==h else 628)+sl(rev,tip,134,137)+sl(rev,tip,1123,1148)
     body="""
    current=10002
    combat=true
    open(0,1)
    local o=f.Items[1]
    dispatch(tick)
    local function snap()
     securecallfunction(function() print('PROF',loads,sub,ns.ProfAPI~=nil) end)
     paint(o)
     click(o,0,1)
    end
    snap()
    combat=false
    send('PLAYER_REGEN_ENABLED')
    snap()
    securecallfunction(function()
     debug.setstacktaint('DungeonsForever')
     print('TOOLTIP_ROW',VendorRecRows(10002)~=nil)
    end)
    send('ADDON_LOADED')
    change(0)
    send('BAG_UPDATE_DELAYED')
    snap()
    send('ITEM_DATA_LOAD_RESULT')
    snap()
    """
     src=build('on',False,body).replace(plugin,git('show',rev+':'+bag)).replace('if actuallyLate then combat=true current=seed',prep+'\nif actuallyLate then combat=true current=seed')
     print(rev[:7])
     print('\n'.join(run(src)))


if args.case=='visual':

    for problem in ('A','C','frame','text','hide'):
     body="""
    local o
    local function view()
     dispatch(tick)
     securecallfunction(function()
      local a=fakes[o]
      local rows={}
      for _,r in ipairs(a) do
       if r.show then rows[#rows+1]=r.typ..(r.label or '') end
      end
      print('PARENT',a.up,'CHILD',table.concat(rows,'+'))
     end)
     click(o,0,1)
    end
    local old=sim=='C' and 10002 or (sim=='text' and 274947 or 10001)
    current=old
    open(0,1)
    o=f.Items[1]
    view()
    if sim~='hide' and sim~='text' then current=6948 change(0) view() end
    combat=true
    fault=sim
    current=sim=='text' and 275067 or (sim=='hide' and 6948 or old)
    change(0)
    view()
    fault=nil
    combat=false
    send('PLAYER_REGEN_ENABLED')
    change(0)
    view()
    if sim=='hide' then current=274947 change(0) view() end
    """
     src=build('on',False,'local sim="'+problem+'"\n'+body)
     src=src.replace("o.Hide=function(self) render('hide') self.up=false end","o.Hide=function(self) render('parent_hide') self.up=false end")
     print(problem)
     print('\n'.join(row for row in run(src) if not row.startswith('VAR')))


if args.case=='batches':

    for allmarks in (True,False):
     for n,index in [(20,1),(21,1),(21,21),(40,20),(41,40),(41,41)]:
      body="""
    open(0,n)
    dispatch(tick)
    local function shown()
     securecallfunction(function()
      local count=0
      for _,b in ipairs(f.Items) do if fakes[b] and fakes[b].up then count=count+1 end end
      print('VISIBLE',count)
     end)
    end
    shown()
    combat=true
    dispatch(function()
     local ids={}
     for i=1,n do ids[10000+i]=true end
     local c=0
     DF_NS.BisModule.ScoreVsBisAll=function(id)
      c=c+1
      return {{key='test',pct=c==pick and -1 or 10}}
     end
     dataHandler(nil,ids)
     tick()
     print('RESCORED',c)
    end)
    shown()
    combat=false
    send('PLAYER_REGEN_ENABLED')
    shown()
    change(0)
    dispatch(tick)
    shown()
    """
      src=build('on',False,body).replace('if s==1 or s==2 then return current end','return 10000+s').replace('id==10001 and 4 or 15','4').replace('return id==10002 end','return false end')
      if not allmarks: src=src.replace('coin=enabled,scrollTag=enabled','coin=false,scrollTag=false')
      src='n='+str(n)+' pick='+str(index)+'\n'+src
      print('all' if allmarks else 'arrow',n,index,*[s.replace('\t','=') for s in run(src) if s.startswith(('VISIBLE','RESCORED'))])
