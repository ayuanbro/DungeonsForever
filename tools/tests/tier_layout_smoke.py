"""Check the installed ranking data and the real class guide controls in Lua 5.1."""
from modules_smoke import PREPARE, test as run

SCENARIO = PREPARE + r"""
local data=loadUI("Class","Data/Data_ClassTier","ClassTier")
local db={tier={tab="dps",nav="rank"}}
ns.ClassDB=function() return db end
ns.EnsureClassGuide=function() return data end
RAID_CLASS_COLORS={DRUID={r=1,g=.49,b=.04}}
LOCALIZED_CLASS_NAMES_MALE={DRUID="德鲁伊"}
loadUI("Prof","ProfHostBridge","ProfHostBridge")
local tt=build("Class","TierUI","TierModule",function(a) return a.built end)
tt.scroll:SetHeight(210)
tt.Render()
assert(tt.__mode=="rank" and #data.pages[1].tiers[2].specs==9)
local function xy(w)
    local _,_,_,x,y=w:GetPoint()
    return x,-y
end
local function check(native)
    local a=tt.cards[2]
    local x1,y1=xy(a.cells[1])
    local x9,y9=xy(a.cells[9])
    if native then
        assert(y1==y9 and x9>x1 and x9+a.cells[9]:GetWidth()<=tt.CARD_W,"A tier wrap")
        assert(a.badge:GetWidth()==a.badge:GetHeight() and a.badge:GetWidth()<=40)
        assert(a.badgeColor[3]<.28 and select(3,a.letter:GetTextColor())>.85)
        assert(tt.navBtn.__dfLook.art.marker:IsShown())
        assert(tt.navLegBtn.__icon:GetTexture():find("sulfuras",1,true))
        assert(tt.subBtns.dps.__dfLook.art.face:IsShown() and tt.subBtns.dps.__huiSelected)
        assert(tt.navPrepBtn.__tile:GetWidth()<=18)
        assert(select(2,tt.navPrepBtn:GetFontString():GetFont())==14)
    else
        assert(x1==x9 and y9-y1==40 and a.frame:GetHeight()==90)
        assert(a.badge:GetHeight()==80 and a.badgeColor[3]==tt.COLOR.A[3])
        assert(tt.navLegBtn.__icon:GetTexture():find("DarkPortal2",1,true))
        assert(tt.navPrepBtn.__tile:GetWidth()==20)
        assert(select(2,tt.navPrepBtn:GetFontString():GetFont())==16)
        assert(tt.__rankTop==tt.BODY_TOP+272)
    end
    local class=tt.classBtns.DRUID
    assert(class.__dfLook.applied==native and select(2,class.__txt:GetTextColor())==.49)
    assert(a.cells[9].spec=="shadow" and a.cells[8].own)
    assert(select(2,a.cells[8].name:GetTextColor())==.49)
    assert(-select(5,tt.scroll:GetPoint())==tt.__rankTop)
end
local count,bindings
for i=1,8 do
    local native=i%2==1
    assert(skin.SetActive(native),table.concat(log,"\n"))
    check(native)
    if native then
        -- Replay a newly added tenth specialization on the same pool.
        local specs=data.pages[1].tiers[2].specs
        specs[10]=specs[1]
        tt.Render()
        local a=tt.cards[2]
        local x1,y1=xy(a.cells[1])
        local x10,y10=xy(a.cells[10])
        assert(x10==x1 and y10-y1>=48)
        assert(y10+a.cells[10]:GetHeight()<=a.frame:GetHeight())
        assert(a.badge:GetWidth()==a.badge:GetHeight())
        specs[10]=nil
        tt.Render()
        assert(not a.cells[10]:IsShown())
    end
    for _,key in ipairs({"tank","healer","dps"}) do
        tt.subBtns[key]:GetScript("OnClick")()
        assert(db.tier.tab==key and tt.subBtns[key].__huiSelected)
    end
    check(native)
    if i==2 then count,bindings=#registry,hooks end
    if i>2 then assert(count==#registry and bindings==hooks,"controls grew") end
end
-- A skin change can happen while the class painting queue is suspended.
local co=coroutine.create(tt.Render)
for i=1,5 do assert(coroutine.resume(co)) end
assert(skin.SetActive(true))
while coroutine.status(co)~="dead" do assert(coroutine.resume(co)) end
check(true)
assert(tt.__rankTop==tt.BODY_TOP+4*(60+tt.CARD_GAP))
local prev=tt.cards[1].frame
for i=2,4 do
    local nextCard=tt.cards[i].frame
    assert(select(2,xy(nextCard))-select(2,xy(prev))==prev:GetHeight()+tt.CARD_GAP)
    prev=nextCard
end
assert(skin.SetActive(false))
tt.HideRank()
tt.__mode="spec"
assert(skin.SetActive(true) and not tt.cards[1].frame:IsShown())
skin.DetachTree(tt.page)
assert(skin.SetActive(false) and tt.navPrepBtn.__tile:GetWidth()==18)
assert(skin.SetActive(true))
report("class guide layout, grade colors, wraps and restoration OK",PRE,ATLAS)
"""

if __name__ == "__main__":
    for saved in (False, True):
        for atlas in (True, False):
            run(saved, SCENARIO, atlas)
