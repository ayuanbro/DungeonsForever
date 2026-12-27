"""Check the title, partial tab strips and native control states under two UI scales."""

from window_smoke import run

POLISH = r"""
local scale = .8
function ctrl:GetEffectiveScale() return scale end
function GetPhysicalScreenSize() return 2560,1440 end
loadPart("DungeonUI")
loadPart("RaidUI")
local src = read_core("MainFrame") .. "\nreturn function() RevealUI();return revealBar,revealText,subtitle end"
local reveal = assert(loadstring(src))("DungeonsForever",ns)
initTheme()
function UnitLevel() return 20 end
ns.OpenPerf={Begin=noop,Mark=noop}
ns.DungeonData={dungeons={}}
ns.DungeonModule.QuestProgress=function() return 0,0 end
local u=ns.DungeonUI
u:Build()
local cfg = {tabs={Gear=false,Explore=false}}
ns.QuickCfg = function() return cfg end
ns.ApplyTabVisibility()
local host=u.subTabs[1].button:GetParent()
local bar,status,subtitle=reveal()
local section=CreateFrame("Frame",nil,UIParent)
local label=section:CreateFontString()
skin.Register(section,"section",{legend=label})
local b=ns.CreateButton(UIParent)
b:SetSize(92,24)
skin.Register(b,"action",{size=13})
local function snap()
    local a=section.__dfLook.art
    local px=a.bottom:GetHeight()*scale*1440/768
    assert(px>=1 and math.abs(math.floor(px+.5)-px)<1e-6)
    assert(a.bottom:GetHeight()==a.cut1.thickness and a.cut1.thickness==a.left:GetWidth())
end
for _,native in ipairs({true,false,true,false}) do
    assert(skin.SetActive(native))
    assert(host:GetWidth()==(native and 9*82+8*3 or 9*72))
    assert(host:GetHeight()==(native and 26 or 20))
    assert(u.panel:GetHeight()+(native and 53 or 44)<708)
    assert(bar:GetHeight()==(native and 2 or 3))
    assert(status.pts[1][1]==(native and "LEFT" or "TOP"))
    if native then
        assert(status.pts[1][2]==subtitle)
        snap()
        scale=1.45
        section.script.OnShow(section)
        snap()
        local function state(name)
            assert(b.__dfLook.art.face.atlas=="common-button-tertiary-"..name.."-small",name)
        end
        b.script.OnEnter(b)
        state("hover")
        b.script.OnMouseDown(b)
        state("pressed")
        b.script.OnMouseUp(b)
        state("hover")
        b.script.OnHide(b)
        state("normal")
        b:SetEnabled(false)
        state("disabled")
        b:SetEnabled(true)
        state("normal")
    else
        assert(not section.__dfLook.art.cut1:IsShown())
        assert(not b.__dfLook.art.face:IsShown())
    end
end
skin.DetachTree(section)
assert(not section.__huiStrips)
report("partial tabs, title/progress, pixel alignment and button states OK",PRE)
"""

if __name__ == "__main__":
    run(True, False, True, POLISH)
    run(True, True, True, POLISH)
