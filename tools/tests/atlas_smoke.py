"""Replay Forever's window layout, search focus and combat reload using Lua 5.1.

Optionally pass the local 71619 source.tar.gz as the first argument. The three
official Lua modules are read into memory only. Textures and game events remain
simulated. The search and reload checks also run without the local archive.
"""

import sys
import tarfile
from pathlib import Path

from lupa.lua51 import LuaRuntime
from window_smoke import CHECK_LOG, CORE, ENV, ROOT

ARCHIVE = ROOT.parent / ".cache" / "forever-apis" / "71619" / "source.tar.gz"
SEARCH = ROOT / "DungeonsForeverSearch" / "Core" / "SearchBar.lua"


def load_layout(vm, archive):
    if not archive.is_file():
        print("SKIP 71619 FrameXML (no local archive)")
        return False
    with tarfile.open(archive, "r:gz") as source:
        version = next(n for n in source.getnames() if n.endswith("/version.txt"))
        assert source.extractfile(version).read().strip() == b"1.60.1.71619"
        shared = version.rsplit("/", 1)[0] + "/Interface/AddOns/Blizzard_SharedXML/"
        vm.execute("function GetFinalNameFromTextureKit(name, kit) assert(not kit) return name end")
        for file in ("Mainline/NineSliceLayouts.lua", "Camelot/NineSliceLayoutOverrides.lua", "NineSlice.lua"):
            code = source.extractfile(shared + file).read().decode("utf-8-sig")
            vm.execute(code, name="@" + file)
    return True


SCENARIO = r"""
-- Override the basic harness layout only when the official library was loaded.
if officialLayout then NineSliceUtil = officialLayout end
local combat = true
function InCombatLockdown() return combat end
local pending = {}
function ctrl:RegisterEvent(event)
    if event == "PLAYER_REGEN_ENABLED" then pending[self] = true end
end
function ctrl:UnregisterEvent(event)
    if event == "PLAYER_REGEN_ENABLED" then pending[self] = nil end
end
loadPart("DungeonUI")
loadPart("RaidUI")
loadPart("MainFrame")
assert(loadstring(read_search(), "@SearchBar.lua"))()
initTheme()
assert(not skin.IsActive() and DungeonsForeverDB.libHUI.windowSkin=="forever")
local delayed = assert(next(pending), "missing post-combat skin restore")
combat = false
delayed:GetScript("OnEvent")(delayed, "PLAYER_REGEN_ENABLED")
assert(not pending[delayed] and skin.IsActive())
local main = ns.MainFrame
local metal = main.__dfLook.art
assert(main.__dfLook.metal)
if officialLayout then
    local expected = {TopLeftCorner={-8,16}, TopRightCorner={2,16},
                      BottomLeftCorner={-8,-8}, BottomRightCorner={2,-8}}
    local count = 0
    for key, info in pairs(NineSliceUtil.GetLayout("ButtonFrameTemplateNoPortrait")) do
        if type(info) == "table" and info.atlas then
            local t = assert(metal["metal"..key], key)
            assert(t:GetAtlas()==info.atlas and t:IsShown(), key)
            local xy = expected[key]
            if xy then
                local x,y = select(4, t:GetPoint(1))
                assert(x==xy[1] and y==xy[2], key)
            end
            count = count + 1
        end
    end
    assert(count==8, "missing metal pieces")
    report("71619 layout and corner offsets OK")
end

local bar = ns.GlobalSearch
local edit = bar.edit
local look = bar.frame.__dfLook
assert(look.role=="search" and look.applied)
local function focus(on)
    edit.HasFocus = function() return on end
    edit:GetScript(on and "OnEditFocusGained" or "OnEditFocusLost")(edit)
end
focus(true)
assert(look.focus)
bar.SetQuery("死亡矿井")
edit:GetScript("OnTextChanged")(edit)
assert(bar.clear:IsShown() and not bar.placeholder:IsShown())
assert(skin.SetActive(false))
focus(false)
assert(skin.SetActive(true) and not look.focus)
assert(skin.SetActive(false))
focus(true)
assert(skin.SetActive(true) and look.focus)
assert(bar.GetQuery()=="死亡矿井")
bar.clear:GetScript("OnClick")(bar.clear)
edit:GetScript("OnTextChanged")(edit)
assert(bar.GetQuery()=="" and bar.placeholder:IsShown() and not bar.clear:IsShown())
local count, installed = #registry, hooks
for i=1,8 do
    assert(skin.SetActive(false) and not look.applied)
    assert(not metal.metalTopLeftCorner:IsShown())
    assert(skin.SetActive(true) and look.applied)
    assert(metal.metalTopLeftCorner:IsShown())
end
assert(#registry==count and installed==hooks, "controls or hooks grew during switches")
report("combat reload, global search focus and eight switch cycles OK")
"""


def main(archive):
    vm = LuaRuntime()
    shared = vm.globals()
    shared.FOREVER = shared.PRE = shared.ATLAS = True
    shared.read_core = lambda name: (CORE / (name + ".lua")).read_bytes()
    shared.read_search = SEARCH.read_bytes
    if load_layout(vm, archive):
        shared.officialLayout = shared.NineSliceUtil
    vm.execute(ENV + SCENARIO + CHECK_LOG, name="@atlas_smoke.lua")


if __name__ == "__main__":
    main(Path(sys.argv[1]) if len(sys.argv) > 1 else ARCHIVE)
