"""Replay the profession overview shown in game, with synthetic strings and line metrics."""
import re

from modules_smoke import PREPARE, ROOT, test as run


SCENARIO = PREPARE + r"""
function ctrl:SetColorTexture(...) self.fillColor,self.atlas={...},nil end
function ctrl:GetSpacing() return self.spacing or 0 end
function ctrl:SetSpacing(...)
    assert(self.kind=="fs" and select("#",...)==1 and type(...)=="number")
    self.spacing=...
end
function ctrl:GetStringHeight()
    local lines=1
    for _ in self:GetText():gmatch("\n") do lines=lines+1 end
    return lines*12+(lines-1)*self:GetSpacing()
end
function ctrl:IsMouseEnabled() return true end
ns.ProfessionsConfig={ORDER={"enchant"}, BY_SLUG={enchant={kind="primary",name="附魔",icon="A"}}}
loadUI("Prof","ProfHostBridge","ProfHostBridge")
local p=build("Prof","ProfessionUI","ProfModule",function(a) return a.searchBox end)
p.child=CreateFrame("Frame",nil,p.page)
p.built,p.pcSpanAll,p.noSecCard,p.hasSecs=true,true,true,true
p.cur,p.tab="enchant","overview"
p.PickNav()
local bt=assert(p.nav[1])
local function cells()
    local ranks={"第一行\n第二行\n第三行\n第四行","一\n二","三"}
    local rows={{kind="head",text="传承",noHover=true}}
    p.PushCardRow(rows,{{name="绩效奖金",icon="i",right="满级 3",maxLv=3,lv=3,
        tx=ranks[3],tags="Node #110292",lvText=function(k) return ranks[k] end}})
    rows[#rows+1]={kind="head",text="营地",noHover=true}
    p.PushCardRow(rows,{
        {name="附魔的鲁特琴",icon="x",right="档位 1 · 技能 20",tx="x\ny"},
        {name="奥术回收器",icon="z",right="档位 2 · 技能 140",tx="a\nb\nc\nd\ne",tags="元数据\n配方"},
        {name="奥术熔炉",icon="y",right="档位 3 · 技能 300",tx="x"},
    })
    p.PushWideCard(rows,{name="附魔学认证",icon="e",right="#271624",tx="技能要求\n解锁称号",tags="点击查看来源链接"})
    return rows
end
local rows=cells()
p.PaintRows(rows)
local function check(native)
    assert(bt.__dfLook.role=="sideRow" and bt.__dfLook.applied==native)
    assert(bt.__icon:GetWidth()==(native and 18 or 20))
    assert(select(4,bt.__icon:GetPoint())==(native and 7 or 5))
    for _,i in ipairs({2,4,5,6,7}) do
        local r=assert(p.rows[i],i)
        assert(r.__pcBg.__dfLook.applied==native)
        if native then
            assert(not r.__pcBg.__dfLook.art.base:GetAtlas())
            assert(r.a:GetText()==rows[i].pc.name,"short title unexpectedly clipped")
            assert(select(4,r.a:GetPoint())==select(4,r.__pcRight:GetPoint()))
            assert(select(5,r.a:GetPoint())-select(5,r.__pcRight:GetPoint())>=16)
        else
            assert(r.__pcRight.pts[1][1]=="TOPRIGHT")
            assert(select(5,r.a:GetPoint())==-p.PC_NAME_DY)
        end
        assert(r.__pcTx:GetSpacing()==(native and 2 or 0) and r.__pcTags:GetSpacing()==r.__pcTx:GetSpacing())
    end
    local perk=p.rows[2]
    assert(rows[4].h==rows[5].h and rows[5].h==rows[6].h)
    if native then
        p.PCSetLv(perk,1)
        assert(perk.__pcTx:GetText():find("第四行"))
        for _,i in ipairs({2,4,5,6,7}) do
            local r=p.rows[i]
            local bottom=-select(5,r.__pcTx:GetPoint())+r.__pcTx:GetStringHeight()
            if r.__pcTags:IsShown() then bottom=bottom+p.PC_TAG_GAP+r.__pcTags:GetStringHeight() end
            assert(bottom+p.PC_PAD+p.PC_INSET<=r:GetHeight(),"overflow "..i)
        end
        p.PCSetLv(perk,3)
    end
end
local count,registered
for i=1,8 do
    local on=i%2==1
    assert(skin.SetActive(on),table.concat(log,"\n"))
    check(on)
    if i==2 then count,registered=#registry,hooks end
    if i>2 then assert(#registry==count and hooks==registered,"controls grew on skin change") end
end
p.page:Hide()
local generation=p.__rowGen
assert(skin.SetActive(true))
assert(generation==p.__rowGen,"hidden window reflow")
p.page:Show()
p.page:GetScript("OnShow")(p.page)
check(true)
report("Profession card layout and sidebar OK",PRE,ATLAS)
"""

if __name__ == "__main__":
    source = (ROOT / "DungeonsForeverProf/Core/ProfessionUI.lua").read_text(encoding="utf8")
    spacing_calls = re.findall(r":(GetSpacing|SetSpacing)\(([^()]*)\)", source)
    assert spacing_calls == [("GetSpacing", ""), ("SetSpacing", "2"), ("SetSpacing", "fs.__pcSpacing")]
    for saved in (False, True):
        for atlas in (True, False):
            run(saved, SCENARIO, atlas)
