"""Run real list and card factories for all eleven tabs without game data."""
from modules_smoke import PREPARE, test as run

CARDS = PREPARE + r"""
local page=CreateFrame("Frame",nil,ns.MainFrame)
page:SetSize(940,600)
ns.GearDB=function() return {} end
ns.ClassDB=ns.GearDB
local dg,raid=ns.DungeonModule,ns.RaidModule
local u=ns.DungeonUI
local filter=ns.CreateButton(page)
filter:SetSize(150,24)
filter.__mode,filter.__key="loot","__typeMenu"
u.dungeonFilterBtns={filter}
u.dungeonFilter,u.dungeonTab="all","loot"
dg.ApplyLootDropdownChrome()
u.dungeonLootBossDd=ns.CreateButton(page)
u.dungeonLootBossDd:Hide()
u.dungeonGuideChild=page
local encounter={zh=string.rep("Boss",18)}
local bar=dg.RG.PaintBar({id=123},{bosses={encounter}},1,encounter)
local function factory(module,file,name)
    local src=read_ui(module,file):gsub("\nreturn%s*$","")
    local fn=assert(loadstring(src.."\nreturn assert("..name..")","@"..file..".lua"))
    return fn("DungeonsForever"..module,{})
end
local dungeon=dg.NewCard(page)
local poster=raid.NewCard(page)
local piece=raid.NewPieceCard(page)
local boss=dg.NewBossCard(page,"dummy")
local profession=loadUI("Prof","ProfHostBridge","ProfHostBridge")
local pd=build("Prof","ProfessionUI","ProfModule",function(a) return a.searchBox end)
pd.rows={}
pd.child=page
local professionRow=pd.Row(1)
local explore=factory("Explore","ExploreUI","Row")
local eg=ns.ExploreModule
eg.child,eg.rows=page,{}
local book=explore(1)
local collection=factory("Explore","CollectionUI","MakeRow")(page)
local faction=factory("Faction","FactionUI","MakeRow")(page)
local bis=factory("Gear","BisUI","MakePlanRow")(page)
local tier=CreateFrame("Frame",nil,page)
factory("Class","TierUI","PrepCardBG")(tier,2,true)
local pvp=loadUI("PvP","PvPUI","PvPModule").NewCard(page)
local gear=factory("Gear","GearUI","BuildRow")(page)
local search=factory("Search","QuestSearchUI","MakeRow")(page)
local function fire(f,name)
    local cb=assert(f:GetScript(name),name)
    cb(f)
end
local faces={piece,boss,book,collection,faction,bis,tier,pvp,gear,search}
local total,bindings
for i=1,10 do
    local native=i%2==1
    assert(skin.SetActive(native),table.concat(log,"\n"))
    assert(not u.dungeonLootBossDd:IsShown(),"switch reopened a hidden filter")
    assert(bar.pickArr:IsShown()==not native,"duplicate guide arrow")
    local fullName="1 / 1  "..encounter.zh
    assert(bar.pick:GetText()==(native and dg.FitText(fullName,14,182) or fullName),"guide label")
    assert(filter.__dfLook.role=="dropdown" and select(4,filter:GetFontString():GetPoint())==(native and -8 or 0))
    local label=filter:GetText()
    skin.Dropdown(filter,false)
    assert(filter.__dfLook.role=="button" and not filter.__dfLook.art.arrow:IsShown())
    dg.ApplyLootDropdownChrome()
    u.dungeonLootBossDd:Hide()
    assert(label==filter:GetText())
    assert(dungeon.__dfLook.role=="poster" and poster.__dfLook.role=="poster")
    for _,f in ipairs({dungeon,poster}) do
        fire(f,"OnEnter")
        if native then assert(f.__dfLook.art.shine:IsShown()) end
        fire(f,"OnLeave")
        if native then assert(not f.__dfLook.art.shine:IsShown()) end
        for _,t in ipairs(f.__rborder or {}) do assert(t:IsShown()~=native) end
    end
    for idx,f in ipairs(faces) do
        local look=assert(f.__dfLook,idx)
        assert(look.role=="card" and look.applied==native,idx)
        if f~=boss and f~=tier then
            fire(f,"OnEnter")
            if native then
                assert(look.art.hot and look.art.hot:IsShown(),"missing hover "..idx)
                for t in pairs(look.original) do assert(not t:IsShown(),"double layers "..idx) end
            end
            fire(f,"OnLeave")
            if native then assert(not look.art.hot:IsShown(),idx) end
        end
    end
    pd.SetRowHover(professionRow,true)
    if native then assert(professionRow.__dfLook.art.hot:IsShown()) end
    pd.SetRowHover(professionRow,false)
    for _,row in ipairs({collection,search,faction}) do
        assert(hui.PaintRowSelect(row,true))
        assert(row.__huiRowSelTex:IsShown())
        assert(hui.PaintRowSelect(row,false))
        assert(not row.__huiRowSelTex:IsShown())
    end
    if i==2 then total,bindings=#registry,hooks end
    if i>2 then assert(total==#registry and bindings==hooks) end
end
report("eleven tab factories, selection, hover and reuse OK",PRE,ATLAS)
"""

if __name__ == "__main__":
    for saved in (False, True):
        for atlas in (True, False):
            run(saved, CARDS, atlas)
