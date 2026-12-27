"""Exercise lazy UI construction through the new skin hooks, with fake data only."""
from lupa.lua51 import LuaRuntime
from window_smoke import ROOT, CORE, ENV, CHECK_LOG

PREPARE = r"""
loadPart("DungeonUI")
loadPart("RaidUI")
loadPart("MainFrame")
initTheme()
ns.OpenPerf={Begin=noop, Mark=noop}
ns.SpellRank={}
ns.ProfessionsConfig,ns.UIConfig={},{}
ns.FactionDB=function() return {} end
ns.ExploreDB=ns.DB
ns.FactionsData={{id=1}}
ns.ClassTier={pages={{id=1}}}
ns.CollectionMounts={{id=1}}
ns.PvPRankData,ns.PvPSetData,ns.PvPHonorData={},{},{}
ns.ExploreBooks={}
for i=1,40 do ns.ExploreBooks[i]={id=i} end
function UnitName() return "Demo" end
function GetRealmName() return "DemoRealm" end
function UnitLevel() return 60 end
function UnitClass() return "德鲁伊","DRUID" end
function UnitFactionGroup() return "Alliance" end
function ctrl:GetFontObject() return nil end
local function loadUI(module, file, key, expose)
    local src = read_ui(module, file)
    if expose then src = src .. "\n" .. expose end
    assert(loadstring(src,"@"..file..".lua"))("DungeonsForever"..module,{})
    return assert(ns[key], "missing "..key)
end
local function build(module, file, key, stop)
    local api = loadUI(module,file,key)
    local page = CreateFrame("Frame",nil,ns.MainFrame)
    page:SetSize(948,600)
    local phase
    ns[module.."Phased"] = function(_, co)
        phase=type(co)=="function" and coroutine.create(co) or co
    end
    assert(api.Build, file)(page)
    assert(phase, file)
    local steps=0
    repeat
        local ok,err=coroutine.resume(phase)
        assert(ok,err)
        steps=steps+1
        if steps==1 then assert(skin.SetActive(not skin.IsActive())) end
        assert(steps<200)
    until stop(api) or coroutine.status(phase)=="dead"
    assert(stop(api),file)
    report(file,"reached control",steps)
    return api
end
"""

SCENARIO = PREPARE + r"""
local cg = build("Explore","CollectionUI","CollectionModule",function(a) return a.searchBox end)
local fv = build("Faction","FactionUI","FactionModule",function(a) return a.barTrack and a.barTrack.__dfLook end)
loadUI("Prof","ProfHostBridge","ProfHostBridge")
local pd = build("Prof","ProfessionUI","ProfModule",function(a) return a.searchBox end)
local eg = build("Explore","ExploreUI","ExploreModule",function(a) return a.bar end)
loadUI("Class","TierUI","TierModule")
loadUI("Gear","GearUI","GearModule")
loadUI("PvP","PvPUI","PvPModule")
loadUI("Spell","SpellRankUI","SpellRankUI")
loadUI("Search","SearchBar","GlobalSearch")
local parts = {cg.searchBox:GetParent(), fv.searchBox, pd.searchBox.eb, fv.barTrack, eg.bar}
local count, installed
for i=1,10 do
    local native=i%2==1
    assert(skin.SetActive(native))
    for k,f in ipairs(parts) do
        local look=assert(f.__dfLook,k)
        assert(look.role==(k<=3 and "search" or "progress") and look.applied==native)
    end
    assert(eg.bar.bg:IsShown()==not native)
    assert(eg.barFill:IsShown())
    if i==1 then count,installed=#registry,hooks end
    assert(#registry==count and hooks==installed)
end
report("lazy UI modules OK",PRE)
"""


def test(saved, scenario=SCENARIO, atlas=True):
    vm = LuaRuntime()
    vm.globals().FOREVER = True
    vm.globals().ATLAS = atlas
    vm.globals().PRE = saved
    vm.globals().read_core = lambda name: (CORE / (name + ".lua")).read_bytes()
    vm.globals().read_ui = lambda module, file: (
        ROOT / ("DungeonsForever" + module) / "Core" / (file + ".lua")
    ).read_bytes().removeprefix(b"\xef\xbb\xbf")
    vm.execute(ENV + scenario + CHECK_LOG, name="@modules_smoke.lua")


if __name__ == "__main__":
    test(False)
    test(True)
