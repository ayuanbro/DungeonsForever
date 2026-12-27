"""Replay the actual scroll track/thumb constructors from the optional main-window pages.

The fixtures stop immediately after wiring the skin. Surrounding business data and
page geometry are simulated by window_smoke. Requires Python and lupa.lua51.
"""
from collections import Counter
import re

from window_smoke import ROOT, run

SITES = {
    "ClassCombatUI": 1, "ClassQuestUI": 1, "EnchantUI": 1, "LegendaryUI": 1,
    "RaidConsumablesUI": 1, "SetLookUI": 1, "TalentTabUI": 1, "TierUI": 4,
    "CollectionUI": 1, "ExploreDarkmoon": 1, "ExploreSunGlasses": 1, "ExploreUI": 3,
    "FactionUI": 2, "BisUI": 1, "ProfessionUI": 2, "PvPUI": 1, "QuestSearchUI": 1,
}
CALL = re.compile(r"\b(g?ns)\.ForeverSkin\.Scroll\((\w+), (\w+)\)")


def constructors():
    counts = Counter()
    for path in sorted(ROOT.glob("DungeonsForever?*/Core/*.lua")):
        if path.stem not in SITES:
            continue
        lines = path.read_text(encoding="utf-8-sig").splitlines()
        module_ns = "gns" if path.stem == "ProfessionUI" else "ns"
        assert any(f"local {module_ns} = _G.DF_NS" in line for line in lines[:5]), path
        for i, line in enumerate(lines):
            match = CALL.search(line)
            if not match:
                continue
            prefix, track, thumb = match.groups()
            label = f"{path.stem}:{i + 1}"
            assert prefix == module_ns, label
            start = next(k for k in range(i - 1, -1, -1)
                         if f'local {track} = CreateFrame("Frame"' in lines[k])
            code = "\n".join(lines[start:i + 1])
            assert f"local {thumb} = CreateFrame(" in code, label
            # Compile the constructor in its own Lua scope. In particular the
            # professions module has its own ns and needs the shared gns.
            setup = "local ns = {}" if module_ns == "gns" else ""
            yield f'build("{label}", function()\n{setup}\n{code}\nreturn {track}, {thumb}\nend)'
            counts[path.stem] += 1
    assert counts == SITES, counts


PREPARE = r"""
initTheme()
local gns,H,HUI,LV,LAYER = ns,hui,hui,hui.layer,hui.layer
local L2,L3,CL2 = LV.L2,LV.L3,LV.L2
local LEFT_W,GAP,BODY,HDR_Y,PREP_DX,PREP_BODY,h,PAD,PREP_PAD,sl = 150,5,300,30,300,80,210,8,8,3
local root=CreateFrame("Frame",nil,UIParent)
local function frame() return CreateFrame("Frame",nil,root) end
local fr,page,card,parent,p,p4,host,leftCard,bd,bar=frame(),frame(),frame(),frame(),frame(),frame(),frame(),frame(),frame(),frame()
local sc,sf,ch,lc,ls,scroll,sideScroll=frame(),frame(),frame(),frame(),frame(),frame(),frame()
local E,LG,PREP,TT,SL,FV,PV={host=host},{},{},{page=page},{BAR_W=7},{QBAR=7},{ELITE_BAR_W=7}
local PD,CG,EG,QS={scroll=scroll},{},{scroll=scroll},{listScroll=scroll}
local CB,ds,UI,child={optView=sc},sc,{},frame()
FV.lScroll=scroll
function GetCursorPosition() return 80,140 end
function ctrl:EnableMouse(on) self.mouse=on end
function ctrl:IsMouseEnabled() return self.mouse or self.kind=="Button" end
function ctrl:IsMouseOver() return self.over or false end
local tests={}
local originals={}
if skin then
    local wire=assert(skin.Scroll)
    skin.Scroll=function(track,thumb)
        local textures={}
        for _,obj in ipairs({track,thumb}) do
            for _,tex in ipairs({obj:GetRegions()}) do
                if tex:GetObjectType()=="Texture" then textures[tex]=tex:IsShown() end
            end
        end
        originals[track]=textures
        return wire(track,thumb)
    end
end
local function build(name,create)
    local co=coroutine.create(create)
    local ok,track,thumb
    repeat
        ok,track,thumb=coroutine.resume(co)
        assert(ok,name.." "..tostring(track))
    until coroutine.status(co)=="dead"
    assert(track and thumb and track~=thumb,name)
    assert(thumb:GetParent()==track or thumb:GetParent()==track:GetParent(),name)
    if not FOREVER then assert(not track.__dfLook,name);return end
    tests[#tests+1]={name=name,track=track,thumb=thumb}
end
"""

CHECK = r"""
if FOREVER then
    assert(#tests==24)
    local function fire(obj,event)
        if event=="OnEnter" then obj.over=true elseif event=="OnLeave" then obj.over=false end
        local handler=obj:GetScript(event)
        if handler then handler(obj,"LeftButton") end
    end
    local function check(row,native)
        local textures=assert(originals[row.track],row.name)
        assert(next(textures),row.name)
        for tex,shown in pairs(textures) do
            assert(tex:IsShown()==(not native and shown),row.name.." stale original texture")
        end
        for _,obj in ipairs({row.track,row.thumb}) do
            local visible=false
            for _,tex in ipairs({obj:GetRegions()}) do
                if tex:GetObjectType()=="Texture" and textures[tex]==nil and tex:IsShown() then
                    visible=true
                end
            end
            assert(visible==native,row.name.." wrong native texture visibility")
        end
    end
    local count,callbacks
    for cycle=1,5 do
        root:Hide()
        assert(skin.SetActive(true))
        root:Show()
        for _,row in ipairs(tests) do
            check(row,true)
            fire(row.thumb,"OnEnter")
            check(row,true)
            fire(row.thumb,"OnLeave")
            check(row,true)
            if not (row.name:find("EnchantUI") or row.name:find("SetLookUI")) then
                fire(row.thumb,"OnMouseDown")
                assert(row.thumb:GetScript("OnUpdate"),row.name.." drag not started")
                fire(row.thumb,cycle%2==0 and "OnMouseUp" or "OnHide")
                assert(not row.thumb:GetScript("OnUpdate"),row.name)
            end
        end
        root:Hide()
        assert(skin.SetActive(false))
        root:Show()
        for _,row in ipairs(tests) do check(row,false) end
        if cycle==1 then count,callbacks=#registry,hooks end
        assert(count==#registry and callbacks==hooks)
    end
end
report("24 main-window scrollbar constructors OK",FOREVER,PRE,ATLAS)
"""


if __name__ == "__main__":
    scenario = PREPARE + "\n".join(constructors()) + CHECK
    run(scenario=scenario)
    run(saved_skin=True, scenario=scenario)
    run(atlas=False, scenario=scenario)
    run(forever=False, scenario=scenario)
