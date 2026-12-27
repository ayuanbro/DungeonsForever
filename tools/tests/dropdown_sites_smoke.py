"""Exercise the optional pages' real menu constructors with simulated game data.

The harness exposes private builders only inside the Lua VM. No game files or
saved variables are loaded. Run with Python and lupa.lua51.
"""
from modules_smoke import PREPARE, test as run


SCENARIO = PREPARE + r"""
min, max = math.min, math.max
function ctrl:EnableMouse(on) self.mouse=on end
function ctrl:IsMouseEnabled() return self.mouse or self.kind=="Button" end
local function click(w) assert(w:GetScript("OnClick"))(w) end

local cg = build("Explore","CollectionUI","CollectionModule",function(a)
    return a.petBar and a.petBar.col and a.petBar.col:GetScript("OnClick")
end)
local fv = build("Faction","FactionUI","FactionModule",function(a) return a.barTrack end)
loadUI("Prof","ProfHostBridge","ProfHostBridge")
local pd = build("Prof","ProfessionUI","ProfModule",function(a) return a.searchBox end)
ns.DB().explore = {subPage="routes"}
local eg = build("Explore","ExploreUI","ExploreModule",function(a) return a.graveStyleBtn end)
local tier = loadUI("Class","TierUI","TierModule")
local gear = loadUI("Gear","GearUI","GearModule")
local page = CreateFrame("Frame",nil,ns.MainFrame)
local db = {tier={biomeSubV=2,biomeSub=2},frc={cls="德鲁伊"}}
ns.GearDB = function() return db end
ns.ClassDB = ns.GearDB
ns.PlaySound = noop

-- Select another collection filter and reopen. The same rows must be rebound.
cg.Pets = function() return {} end
cg.RequestRender = noop
click(cg.petBar.src)
assert(cg.srcMenu:IsShown() and cg.srcMenu.rows[1])
click(cg.petBar.col)
assert(not cg.srcMenu:IsShown() and cg.colMenu:IsShown())
click(cg.colMenu.rows[2])
assert(cg.collMode=="uncollected" and not cg.colMenu:IsShown())
click(cg.petBar.col)
assert(cg.colMenu:IsShown() and #cg.colMenu.rows==3)
fv:SyncPopup()

gear.pageFrame, gear.qcolors, gear.qset = page, {}, {}
gear.BuildChips(page)
gear.BuildAttrPop()
click(gear.filterBtn)
assert(gear.attrPop:IsShown())
gear.useType = true
gear.SyncFilterPop()
click(gear.filterBtn)
assert(not gear.attrPop:IsShown())
local vendors = {{name="A",loc="a"},{name="B",loc="b"}}
gear.VendorPickShow(gear.filterBtn,vendors)
pd.VendorPickToggle(gear.filterBtn,vendors)

-- Profession tools and biome filters both reuse ordinary action buttons.
local function paintTool(isDrop)
    pd.PaintTool({{key="demo",text="Demo",w=120,dd=isDrop}},noop)
end
paintTool(true)
local tool = pd.toolBtns[1]
tier.page, tier.child, tier.built = page, CreateFrame("Frame",nil,page), true
ns.ClassBiome = {biomes={},byzone={{cn="zone",rows={}}}}
for i=1,6 do ns.ClassBiome.biomes[i]={cn="B"..i,items={}} end
local bi = loadUI("Class","BiomeUI","BiomeUI")
bi.Render()
local pooled = bi.btns[5].bt
local function paintBiome(idx)
    db.tier.biomeSub = idx
    bi.Paint()
    assert(bi.btns[5].bt==pooled)
end

-- Call the actual local builders without rendering unrelated page contents.
local bis = loadUI("Gear","BisUI","BisModule",
    "BG.testSpec, BG.testEnch = BuildSpecRow, BuildEnchCard")
RAID_CLASS_COLORS = {DRUID={r=1,g=.49,b=.04}}
bis.cls = "druid"
ns.__yslice = noop
bis.testSpec(page,0)
bis.testEnch(page)
bis.BuildGenPop()
bis.BuildWeightModal()
local cq = loadUI("Class","ClassQuestUI","ClassQuestUI","CQ.testEnsure=Ensure")
cq.testEnsure()
local raid = loadUI("Class","RaidConsumablesUI","RaidConsumablesUI","R.testSettings=RenderSettings")
raid.cchild = tier.child
raid.testSettings()
local mapRow = loadUI("Explore","ExploreMap","testMapRow","ns.testMapRow=mkDropdownRow")
local map = mapRow(page,1,"zone",{{v=1,t="test"}},function() return 1 end,noop)
assert(map:GetText()=="test")

local function expect(on,role,...)
    for i=1,select("#",...) do
        local f = select(i,...)
        local look = assert(f and f.__dfLook,role.." control "..i.." not registered")
        assert(look.role==role and (not not look.applied)==on,role.." control "..i)
    end
end
local function check(on)
    expect(on,"dropdown",gear.filterBtn,fv.filterBtn,cg.petBar.src,cg.petBar.col,
        tool,pooled,bis.ddBtn,bis.enchFilterBtn,bis.wSchBtn,bis.wAllocRows[1].btn,
        cq.dropBtns[1],cq.dropBtns[2],cq.dropBtns[3],raid.setWidgets[2],map,eg.graveStyleBtn)
    expect(on,"menu",gear.attrPop,gear.vendorPick,pd.vendorPick,cg.srcMenu,cg.colMenu,fv.pop)
    expect(on,"menuRow",gear.useTypeBtn,gear.vendorPick.__rows[1],pd.vendorPick.__rows[1],
        cg.srcMenu.rows[1],cg.colMenu.rows[2],fv.optRows[1])
    assert(not cg.colMenu.rows[1].__dfLook.selected and cg.colMenu.rows[2].__dfLook.selected)
    assert(gear.useTypeBtn.__dfLook.selected and gear.useTypeBtn.disc:IsShown())
    assert(not gear.useTypeBtn.ring:IsShown() and not gear.attrPop:IsShown())
    for _,row in ipairs({gear.useTypeBtn,fv.optRows[1]}) do
        assert(row.ring:GetParent():IsShown()==not on,"old checkbox visibility")
        if on then
            local art=row.__dfLook.art
            assert(art.box:IsShown() and (art.tick and art.tick:IsShown() or false)==row.__dfLook.selected)
        end
    end
    gear.useType=false
    gear.SyncFilterPop()
    if on then assert(not gear.useTypeBtn.__dfLook.art.tick:IsShown(),"stale checkmark") end
    gear.useType=true
    gear.SyncFilterPop()
    if on then assert(gear.useTypeBtn.__dfLook.art.tick:IsShown(),"missing checkmark") end
    assert(tool.__ddArr:IsShown()==not on,"original profession arrow")
    assert(tool.__huiCap[1]:IsShown()==not on,"profession button fill lost")
    if not on then assert(tool.__ring[1]:IsShown(),"profession ring not restored after a frameless icon") end
    local text = fv.filterBtn:GetText()
    assert(text:find("2",1,true) and (not not text:find("▽",1,true))==not on,"filter label")
    local fs = bis.ddBtn.lbl
    assert(fs:GetNumPoints()==1 and select(4,fs:GetPoint())==27,"class icon offset lost")
    assert(math.abs(select(2,fs:GetTextColor())-.49)<.001,"class color lost")
end
-- The fake frame's Show/Hide only changes visibility. Dispatch the real callbacks.
local function openClose(popup, owner)
    popup:GetScript("OnShow")(popup)
    assert(owner.__dfLook.open)
    popup:GetScript("OnHide")(popup)
    assert(not owner.__dfLook.open)
end
local count, installed
-- Warm both appearances for the original and rebound control roles.
for i=1,8 do
    local on = i%2==1
    assert(skin.SetActive(on))
    check(on)
    openClose(cg.srcMenu,cg.petBar.src)
    openClose(cg.colMenu,cg.petBar.col)
    openClose(gear.attrPop,gear.filterBtn)
    openClose(fv.pop,fv.filterBtn)
    if on then
        bis.ddBtn:GetScript("OnEnter")(bis.ddBtn)
        bis.ddBtn:GetScript("OnLeave")(bis.ddBtn)
    end
    for _,picker in ipairs({gear.vendorPick,pd.vendorPick}) do
        local row = picker.__rows[1]
        row:GetScript("OnEnter")(row)
        for _,t in ipairs(row.__hov) do assert(t:IsShown()==not on,"duplicate hover") end
        row:GetScript("OnLeave")(row)
        for _,t in ipairs(row.__hov) do assert(not t:IsShown(),"sticky hover") end
    end
    paintTool(false)
    paintBiome(1)
    expect(on,"button",tool,pooled)
    assert(not tool.__ddArr:IsShown())
    pd.PaintTool({{key="icon",icon="test"}},noop)
    assert(not tool.__huiCap[1]:IsShown() and not tool.__ring[1]:IsShown())
    paintTool(true)
    paintBiome(2)
    check(on)
    if i==4 then count,installed=#registry,hooks end
    if i>4 then assert(#registry==count and hooks==installed,"pooled controls grew") end
end
report("Optional menus and dropdowns OK",PRE,ATLAS)
"""


if __name__ == "__main__":
    for saved in (False, True):
        for atlas in (False, True):
            run(saved, SCENARIO, atlas)
