"""Check shared HUI controls, skipped frames, failure rollback and reuse."""
from window_smoke import run

SCENARIO = r"""
local refreshCount=0
local refresh=hui.RefreshSkin
hui.RefreshSkin=function()
    refreshCount=refreshCount+1
    return refresh()
end
initTheme()
assert(refreshCount==1)
if PRE then assert(skin.IsActive() and skin.SetActive(false)) end
local db=DungeonsForeverDB.libHUI
DungeonsForeverDB.dungeon.mapSkin="hui"
local theme=hui.ACCENT[2]
local map=CreateFrame("Frame","DungeonsForeverMapWindow",UIParent)
local ignored=CreateFrame("Frame",nil,UIParent)
ignored.__dfSkinIgnore=true
for _,parent in ipairs({map,ignored}) do
    local b=ns.CreateButton(parent)
    b:SetSize(80,24)
    assert(not b.__dfLook)
end
local popup=CreateFrame("Frame",nil,UIParent)
popup:SetSize(210,320)
hui.SkinPopup(popup)
local hidden=popup:CreateTexture()
hidden:Hide()
skin.Suppress(popup,hidden)
local edit=ns.CreateEditBox(popup,140)
local dd=CreateFrame("Frame",nil,popup)
dd:SetSize(120,25)
dd.Text=dd:CreateFontString()
hui.SkinDropDown(dd)
local slider=CreateFrame("Slider",nil,popup)
slider:SetSize(180,18)
hui.ReskinSlider(slider)
local thumb=slider:GetThumbTexture()
local progress=CreateFrame("Frame",nil,popup)
progress:SetSize(150,14)
local bg=progress:CreateTexture()
local value=progress:CreateTexture()
value:SetVertexColor(0.1,0.6,0.2)
skin.Register(progress,"progress",{background=bg})
local row=CreateFrame("Frame",nil,popup)
row.__huiCard={border={}}
assert(hui.PaintRowSelect(row,true,"custom-gradient"))
local list=ns.CreateButton(popup)
list:SetSize(90,24)
skin.Register(list,"dropdown")
list:GetFontString():SetText("自动")
local function check(active)
    assert(skin.IsActive()==active)
    assert((db.windowSkin=="forever")==active)
    assert(DungeonsForeverDB.dungeon.mapSkin=="hui" and db.colorTheme=="pink")
    assert(hui.ACCENT[2]==(active and 0.82 or theme))
    assert(not hidden:IsShown())
    local t=row.__huiRowSelTex
    assert(t:IsShown() and (not not t.__dfRow)==(active and ATLAS))
    if not active then assert(t:GetTexture()=="custom-gradient") end
    assert(value:IsShown() and value.c[2]==0.6)
    assert(bg:IsShown()==not active)
    assert(thumb:IsShown()==not active)
    assert(dd.__huiArrow:IsShown()==not active)
    assert(list:GetFontString().pts[1][2]==(active and -8 or 0))
    popup.script.OnShow(popup)
    for _,t in ipairs(popup.__huiBorderPieces) do assert(t:IsShown()==not active) end
    if active then
        edit.script.OnEditFocusGained(edit)
        assert(edit.__dfLook.focus)
        edit.script.OnEditFocusLost(edit)
        assert(not edit.__dfLook.focus)
    end
end
local fail=true
skin.OnChange(function(active)
    if active and fail then error("simulated redraw failure") end
end)
assert(not skin.SetActive(true))
assert(#log==1)
log[1]=nil
check(false)
fail=false
assert(skin.SetActive(true))
check(true)
local late=ns.CreateButton(popup)
late:SetSize(140,24)
late:SetEnabled(false)
assert(late.__dfLook.applied and late.fs.c[1]==0.5)
local count,hookCount=#registry,hooks
for i=1,20 do
    assert(skin.SetActive(false))
    check(false)
    assert(skin.SetActive(true))
    check(true)
    assert(#registry==count and hooks==hookCount)
end
assert(skin.SetActive(false))
local repaintCount=0
hui.RegisterMainAlphaMultiplier(popup,function() repaintCount=repaintCount+1 end)
skin.DetachTree(popup)
local before=repaintCount
hui.ApplyMainAlpha()
assert(repaintCount==before)
assert(not hui.__skinRegistry[popup] and not hui.__skinRegistry[late])
assert(skin.SetActive(true))
assert(not late.__dfLook.applied and bg:IsShown())
report("controls, rollback, reuse and map isolation OK",PRE,ATLAS)
"""

if __name__ == "__main__":
    run(scenario=SCENARIO)
    run(saved_skin=True, scenario=SCENARIO)
    run(atlas=False, scenario=SCENARIO)
