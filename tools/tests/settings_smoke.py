"""Check DungeonsForever's real settings page and both skins in the Lua 5.1 UI harness."""

from window_smoke import run

SCENARIO = r"""
-- Return local handles only to this sandbox. No debug globals in the addon.
local source = read_core("SettingsUI")
local script = source .. "\nreturn H, SW, tabFrames, navButtons, tabButtons, function() return contentScroll end, pages, captureTab"
local H, SW, tabs, nav, buttons, getScroll, pages, captureTab =
    assert(loadstring(script, "@SettingsUI.lua"))("DungeonsForever", ns)
initTheme()
local function fire(w, event, ...)
    local handler = w:GetScript(event)
    assert(handler, event)
    handler(w, ...)
end
local function click(w)
    assert(w:IsEnabled())
    if w:GetScript("OnEnter") then fire(w,"OnEnter") end
    fire(w,"OnClick")
    if w:GetScript("OnLeave") then fire(w,"OnLeave") end
end
local function find(kind, field, value)
    for _, w in ipairs(registry) do
        if w.kind==kind and w[field]==value then return w end
    end
end
local function card(label)
    local text=find("fs","t",label)
    return text and text.parent
end
SW.Open()
local win = assert(find("Frame","name","DungeonsForeverSettingsFrame"))
SW.Select("appearance")
local modern = card("手册默认风格")
local native = card("魔兽世界：无限")
local page = assert(tabs["appearance#1"])
if FOREVER then
    assert(modern and native and page.paintSkin)
    assert(page:GetHeight() < 510)
    local title = assert(find("fs","t","无限副本手册"))
    local close = assert(card("×"))
    local dots = {find("Frame","__label","主题配色"):GetChildren()}
    assert(#dots==9)
    local db = DungeonsForeverDB.libHUI
    local function marked(b)
        for _, reg in ipairs({b:GetRegions()}) do
            if reg.texture=="Interface\\Buttons\\UI-CheckBox-Check" then return reg:IsShown() end
        end
        error("missing skin selection mark")
    end
    local sample = assert(card("实时预览"))
    local testToggle = assert(find("CheckButton","parent",sample))
    local function verify(usingNative)
        assert(skin.IsActive()==usingNative)
        assert((db.windowSkin=="forever")==usingNative)
        assert(marked(native)==usingNative and marked(modern)~=usingNative)
        assert(tabs["appearance#1"]==page and SW.currentTab==1)
        for _,dot in ipairs(dots) do assert(dot:IsEnabled()~=usingNative) end
        assert(db.colorTheme=="pink" and dots[7].hl:IsShown())
        assert(nav.appearance.fs.c[3]==1 and buttons[1].__huiSelected)
        assert(win.__huiBorderPieces[1]:IsShown()~=usingNative)
        assert(title.pts[1][1]==(usingNative and "CENTER" or "TOPLEFT"))
        assert(close:GetWidth()==(usingNative and 28 or 30))
        assert(#title.pts==1 and #close.pts==1)
        fire(buttons[2],"OnEnter")
        fire(buttons[2],"OnLeave")
        assert(buttons[2].fs.c[3]==(usingNative and 129/255 or hui.TEXT[3][3]))
        assert(buttons[2].fs.font[2]==(usingNative and 13 or 14))
        for i=1,2 do
            local pts=buttons[i].fs.pts
            assert(#pts==1)
            if usingNative then
                assert(pts[1][1]=="BOTTOM" and pts[1][5]==(i==1 and 6 or 4))
            else
                assert(pts[1][1]=="CENTER" and pts[1][3]==-1)
            end
        end
        assert(buttons[2].pts[1][4]==buttons[1].w+(usingNative and 4 or 8))
        assert(title.font[2]==(usingNative and 14 or 15))
        assert(title:GetShadowOffset()==(usingNative and 1 or 0))
        local legend=assert(find("fs","t","界面皮肤"))
        assert(legend.pts[1][5]==(usingNative and -3 or -10))
        if usingNative then
            assert(legend.parent.__dfLook.art.cut1:IsShown())
            assert(not legend.parent.__dfLook.art.line1)
            for old in pairs(legend.parent.__dfLook.original) do assert(not old:IsShown()) end
            assert(legend.c[3]==1)
            assert(nav.appearance.__dfLook.art.marker:IsShown())
            fire(nav.general,"OnEnter")
            assert(nav.general.fs.c[3]==1)
            fire(nav.general,"OnLeave")
            assert(nav.general.fs.c[3]==0)
        end
        local look = assert(testToggle.__dfLook)
        assert(testToggle.__huiTrackTex:IsShown()~=usingNative)
        assert(testToggle.__huiKnobTex.parent:IsShown()~=usingNative)
        if usingNative then
            assert(look.art.box:IsShown())
            assert(look.art.tick:IsShown()==testToggle:GetChecked())
        else
            assert(not look.art or (not look.art.tick:IsShown() and not look.art.box:IsShown()))
        end
    end
    verify(PRE)
    -- Reopen while on the theme tab. The stock OnShow normally rebuilds it.
    click(buttons[4])
    assert(SW.currentTab==4 and buttons[4].__huiSelected)
    click(buttons[1])
    assert(SW.currentTab==1 and buttons[1].__huiSelected)
    local count
    for i=1,30 do
        click(native)
        -- Simulate the engine toggling the checked flag before dispatching the click.
        testToggle.checked=not testToggle.checked
        click(testToggle)
        click(native)
        verify(true)
        SW.Close()
        fire(win,"OnHide")
        SW.Open()
        fire(win,"OnShow")
        SW.Select("appearance")
        verify(true)
        testToggle:SetEnabled(false)
        fire(testToggle, "OnDisable")
        assert(testToggle.__dfLook.art.box:GetAlpha()<1)
        click(modern)
        testToggle:SetEnabled(true)
        fire(testToggle, "OnEnable")
        assert(testToggle.__huiTrackTex.parent:GetAlpha()==1)
        verify(false)
        if i==1 then count=#registry else assert(count==#registry, "recreated skin controls") end
    end
    -- The raw descriptors should be searchable without a second set of widgets.
    local sandbox=CreateFrame("Frame")
    H.indexing=true
    for _,p in ipairs(pages) do
        if p.key=="appearance" then captureTab(p,1,sandbox,738) end
    end
    H.indexing=nil
    assert(#H.index==2 and #registry==count+3)
    for _,query in ipairs({"魔兽世界无限","魔兽世界：无限","原生皮肤","forever","skin","手册默认风格"}) do
        local rec=assert(H.search(query)[1], query).rec
        assert(rec.label=="界面皮肤" and H.findLiveRow(rec))
        assert(SW.SettingValue(rec)=="手册默认风格")
    end
    InCombatLockdown=function() return true end
    click(native)
    assert(not skin.IsActive() and marked(modern))
    assert(H.__settToastText:GetText()=="战斗结束后再切换皮肤")
    InCombatLockdown=function() return false end
    click(dots[2])
    assert(db.colorTheme=="youfeng" and dots[2].hl:IsShown())
    click(native)
    assert(db.colorTheme=="youfeng")
    assert(SW.SettingValue(H.search("forever")[1].rec)=="魔兽世界：无限")
    local scroll = getScroll()
    local bar=assert(find("Slider","parent",win))
    scroll.GetVerticalScrollRange=function() return 850 end
    fire(scroll,"OnScrollRangeChanged")
    assert(bar:IsShown())
    fire(bar,"OnValueChanged",91)
    assert(scroll:GetVerticalScroll()==91)
    scroll:SetVerticalScroll(52)
    fire(scroll,"OnVerticalScroll")
    assert(bar:GetValue()==52)
    SW.Select("general")
    local general = assert(tabs["general#1"])
    H.rebuildCurrentTab()
    assert(tabs["general#1"]~=general and not general:IsShown())
    SW.JumpSetting(H.search("forever")[1].rec)
    assert(SW.curKey=="appearance" and SW.currentTab==1 and page:IsShown())
    assert(H.resetTab("appearance",1))
    assert(not skin.IsActive() and not bar:IsShown() and db.colorTheme=="green" and dots[1].hl:IsShown())
else
    assert(not modern and not native and not page.paintSkin)
end
report("settings/skin/search/reset OK",FOREVER,PRE,ATLAS,#registry)
"""

if __name__ == "__main__":
    run(scenario=SCENARIO)
    run(saved_skin=True, scenario=SCENARIO)
    run(atlas=False, scenario=SCENARIO)
    run(forever=False, scenario=SCENARIO)
