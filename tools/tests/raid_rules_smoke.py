"""Use the live raid list builder and bundled timeline, cards and rules in Lua 5.1."""
from modules_smoke import PREPARE, test as run

SCENARIO = PREPARE + r"""
function ctrl:CanWordWrap() return self.wrap~=false end
function ctrl:SetWordWrap(value) self.wrap=value end
function ctrl:GetUnboundedStringWidth()
    local len=0
    for i=1,#(self.t or "") do
        local b=self.t:byte(i)
        if b>=192 then len=len+1 elseif b<128 then len=len+.57 end
    end
    return len*select(2,self:GetFont())
end
function ctrl:GetStringWidth() return self:GetUnboundedStringWidth() end
local ru=ns.RaidModule
local page=CreateFrame("Frame",nil,ns.MainFrame)
page:SetSize(960,648)
local queue,clock={},0
debugprofilestop=function() clock=clock+2; return clock end
ns.ProfHost.DG.PushStep=function(fn) table.insert(queue,fn) end
ns.ProfHost.DG.RunSteps=noop
ns.RaidLockout={Progress=function(id) if id=="barrow_deeps" then return 4,9 end end}
ru.Build(page)
local sc=assert(ru.listScroll)
sc:SetHeight(558)
local changed=false
while #queue>0 do
    if not changed and ru.__bld and ru.__bld.rulesIdx==3 then
        assert(skin.SetActive(not PRE))
        changed=true
    end
    table.remove(queue,1)()
end
assert(changed and ru.built and not ru.__bld)
assert(#ru.cards==7 and #ru.groups==2 and #ru.DATA.rules==6)
local first=ru.cards[1]
assert(first.name:GetText()=="深穴" and first.prog:GetText():find("4/9",1,true))
assert(ru.cards[3].name:GetText()=="奥妮克希亚的巢穴")
assert(ru.cards[3].size:GetText()=="40人")
local function y(f) return -select(5,f:GetPoint()) end
local function x(f) return select(4,f:GetPoint()) end
local byText={}
local divider
for _,entry in ipairs(ru.cullables) do
    local f=entry.f
    if f.kind=="fs" then byText[f:GetText()]=f
    elseif f.kind=="tex" then divider=f end
end
local title=assert(byText["团本规则"])
local gdkp=assert(byText["禁止 GDKP"])
local desc=assert(byText[ru.DATA.rules[6][2]])
local h=ru.listChild
local function check(native)
    assert(skin.IsActive()==native)
    local color=hui.layer.DIV
    assert(divider.fillColor[1]==color[1] and divider.fillColor[3]==color[3],"stale divider")
    assert(title.c[2]==(native and .82 or 1))
    assert(select(2,ru.wallLabels[1]:GetFont())==(native and 16 or 14))
    sc:SetVerticalScroll(60)
    ru.CullCards()
    assert(first:IsShown()==native,"partly visible raid card lost")
    assert(not desc:IsShown() and ru.cnNote:IsShown()==not native,"orphaned region note")
    sc:SetVerticalScroll(h:GetHeight()-sc:GetHeight())
    ru.CullCards()
    assert(gdkp:IsShown() and desc:IsShown() and ru.cnNote:IsShown())
    local top=y(divider)
    for i,rule in ipairs(ru.DATA.rules) do
        local k,v=assert(byText[rule[1]]),assert(byText[rule[2]])
        assert(y(k)==y(v) and y(v)+26<=h:GetHeight())
        if native then
            assert(not k:CanWordWrap() and not v:CanWordWrap())
            assert(not k:IsTruncated() and not v:IsTruncated())
            assert(y(k)>=y(title)+24 and x(k)+k:GetWidth()+6<=x(v),"rule label collision")
            local right=i%2==0 and h:GetWidth() or ru.LS_COL_W
            assert(x(v)+v:GetWidth()+(i==6 and ru.cnNote:GetStringWidth()+14 or 0)<=right)
        else
            assert(y(k)==top+32+math.floor((i-1)/2)*26)
            assert(x(k)==((i-1)%2)*478 and x(v)==x(k)+96)
            assert(k:GetWidth()==0 and v:GetWidth()==0 and k:CanWordWrap() and v:CanWordWrap())
        end
    end
    if not native then assert(h:GetHeight()==top+32+3*26+16) end
    sc:SetVerticalScroll(y(gdkp)+2-sc:GetHeight())
    ru.CullCards()
    assert(gdkp:IsShown()==native and desc:IsShown()==native)
    if native then assert(ru.cnNote:IsShown()==desc:IsShown()) end
end
assert(skin.SetActive(true))
check(true)
sc:SetVerticalScroll(h:GetHeight()-sc:GetHeight())
assert(skin.SetActive(false))
assert(sc:GetVerticalScroll()<=h:GetHeight()-sc:GetHeight(),"scroll offset beyond restored bounds")
check(false)
local controls,hooksBefore=#registry,hooks
for i=1,3 do
    page:Hide()
    local oldHeight=h:GetHeight()
    assert(skin.SetActive(true))
    assert(h:GetHeight()==oldHeight)
    page:Show()
    page.script.OnShow(page)
    check(true)
    assert(skin.SetActive(false))
    check(false)
end
assert(#registry==controls and hooks==hooksBefore,"rules duplicated on switch")
local clicked
ns.DungeonUI={SwitchSub=noop,SetDungeonView=noop,ShowDungeonDetail=function(_,r) clicked=r.id end}
first.script.OnClick(first)
assert(clicked=="barrow_deeps")
report("raid list, 7 raid cards, 6 rules, clipping and theme restoration OK",PRE,ATLAS)
"""

if __name__ == "__main__":
    for saved in (False, True):
        for atlas in (False, True):
            run(saved, SCENARIO, atlas)
