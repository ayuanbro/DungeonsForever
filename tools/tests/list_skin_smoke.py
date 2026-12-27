"""Exercise the actual dungeon/HUI list helpers and standalone menu adapters."""
from window_smoke import run

SCENARIO = r"""
-- Supply only the input and texture state needed by these controls.
function ctrl:EnableMouse(on) self.mouse=on end
function ctrl:IsMouseEnabled() return self.mouse or self.kind=="Button" end
function ctrl:IsMouseOver() return self.over or false end
function ctrl:SetTexture(id) self.texture,self.atlas,self.fillColor=id,nil,nil end
function ctrl:SetColorTexture(...) self.fillColor,self.texture,self.atlas={...},nil,nil end
function ctrl:SetAtlas(id)
    assert(ATLAS,"no atlases available")
    self.atlas,self.texture,self.fillColor=id,nil,nil
end

loadPart("DungeonUI")
ns.MainFrame=CreateFrame("Frame","DungeonsForever_MainFrame",UIParent)
initTheme()
local parent=CreateFrame("Frame",nil,ns.MainFrame)
local function activate(on)
    assert(skin.SetActive(on),log[1] or "skin switch failed")
    assert(skin.IsActive()==on and (DungeonsForeverDB.libHUI.windowSkin=="forever")==on)
    assert(DungeonsForeverDB.libHUI.colorTheme=="pink")
end
local function fire(w,event,...)
    if event=="OnEnter" then w.over=true elseif event=="OnLeave" then w.over=false end
    local fn=assert(w:GetScript(event),event)
    fn(w,...)
end
local function visible(pieces,shown,name)
    assert(#pieces>0,name.." missing")
    for _,t in ipairs(pieces) do
        assert(t:IsShown()==shown,name.." visibility should be "..tostring(shown))
    end
end
-- Compare rendered states rather than hard-code names of private skin parts.
local function appearance(w)
    local out={}
    local function visit(f)
        for _,t in ipairs(f.regions) do
            if t.kind=="tex" and t:IsShown() and t:GetAlpha()>0 and
                (t.layer~="HIGHLIGHT" or f:IsMouseOver()) then
                local color=t.fillColor and table.concat(t.fillColor,",")
                out[#out+1]=table.concat({t.atlas or t.texture or color or "-",t:GetAlpha(),
                    table.concat({t:GetVertexColor()},",")},"/")
            end
        end
        for _,child in ipairs(f.children) do if child:IsShown() then visit(child) end end
    end
    visit(w)
    return table.concat(out,"|")
end

local card=CreateFrame("Button",nil,parent,"BackdropTemplate")
card:SetSize(180,32)
assert(hui.HuiCardFX(card,6,2))
local badge=card:CreateTexture(nil,"OVERLAY")
badge:SetTexture("quest-complete")
badge:SetVertexColor(0,1,0)
local function paint(state,selected,texture)
    assert(hui.HuiCardState(card,state))
    assert(hui.PaintRowSelect(card,selected,texture))
end
local function checkHui(state,selected,texture)
    visible(card.__huiCard.fill,state~="flat","card fill")
    visible(card.__huiCard.border,state~="flat","card border")
    visible(card.__hov,state=="hover","card hover")
    local t=card.__huiRowSelTex
    assert(t:IsShown()==selected,"reused row selection lost")
    assert(t:GetTexture()==texture and not t:GetAtlas(),"HUI gradient lost")
    if selected then
        local r,g,b=t:GetVertexColor()
        assert(r==hui.ACCENT[1] and g==hui.ACCENT[2] and b==hui.ACCENT[3],"HUI selection tint")
    end
    assert(badge:IsShown() and badge:GetTexture()=="quest-complete")
    assert(select(2,badge:GetVertexColor())==1)
end
paint("norm",false,"first")
if not FOREVER then
    assert(not skin)
    paint("hover",true,"original")
    checkHui("hover",true,"original")
    paint("flat",false,"original")
    checkHui("flat",false,"original")
    return
end

-- A card in a separate, non-manual window keeps its HUI artwork.
local standalone=CreateFrame("Button",nil,UIParent)
standalone:SetSize(120,24)
assert(hui.HuiCardFX(standalone,6,2))
assert(hui.HuiCardState(standalone,"hover"))
local plain=CreateFrame("Frame",nil,parent)
plain:SetSize(150,64)
assert(hui.HuiCardFX(plain,nil,1))
local track=CreateFrame("Frame",nil,parent)
track:SetSize(7,180)
local rail=hui.BuildCapsule(track,3,hui.layer.L2)
local thumb=CreateFrame("Button",nil,track)
thumb:SetSize(5,36)
thumb:SetPoint("TOP",track,"TOP",0,-38)
thumb:EnableMouse(true)
local handle=hui.BuildCapsule(thumb,2,hui.layer.L4)
local clicks,drags=0,0
thumb.__hov=hui.BuildCapsule(thumb,2,hui.layer.L5,0,2)
local function thumbHover(on)
    for _,t in ipairs(thumb.__hov) do t:SetShown(on) end
end
thumbHover(false)
thumb:SetScript("OnEnter",function() thumbHover(true) end)
thumb:SetScript("OnLeave",function() thumbHover(false) end)
thumb:SetScript("OnMouseDown",function(_,btn) if btn=="LeftButton" then drags=drags+1 end end)
thumb:SetScript("OnMouseUp",noop)
skin.Scroll(track,thumb)
local passive=CreateFrame("Frame",nil,parent)
passive:SetSize(7,80)
local passiveThumb=CreateFrame("Frame",nil,passive)
passiveThumb:SetSize(5,18)
hui.BuildCapsule(passive,3,hui.layer.L2)
hui.BuildCapsule(passiveThumb,2,hui.layer.L4)
skin.Scroll(passive,passiveThumb)

local popup=CreateFrame("Frame",nil,parent)
popup:SetSize(172,50)
local original=popup:CreateTexture(nil,"BACKGROUND")
original:SetTexture("original-menu")
skin.Menu(popup,original)
local row=CreateFrame("Button",nil,popup)
row:SetSize(160,24)
local hl=row:CreateTexture(nil,"BACKGROUND")
hl:SetColorTexture(0,0,0,0)
row:SetScript("OnEnter",function() hl:SetColorTexture(.2,.1,.4,.5) end)
row:SetScript("OnLeave",function() hl:SetColorTexture(0,0,0,0) end)
row:SetScript("OnClick",function() clicks=clicks+1 end)
skin.MenuRow(row,hl)

local button=CreateFrame("Button",nil,parent)
button:SetSize(120,24)
local arrow=button:CreateTexture(nil,"OVERLAY")
local bg=button:CreateTexture(nil,"BACKGROUND")
arrow:SetTexture("original-arrow")
bg:SetTexture("original-field")
local caption=button:CreateFontString(nil,"OVERLAY")
caption:SetFont("Original",13,"OUTLINE")
caption:SetText("全部职业")
caption:SetTextColor(.85,.64,.3)
caption:SetPoint("LEFT",button,"LEFT",6,0)
button:SetScript("OnClick",function() clicks=clicks+1 end)
skin.Dropdown(button,arrow,bg,caption)

-- Collection and gear page pickers pass vectors of HUI pieces. Gear
-- vendor rows explicitly show their old hover texture in OnEnter.
local picker=CreateFrame("Frame",nil,parent)
picker:SetSize(180,82)
picker:Hide()
local fill,border,covers=hui.BuildRoundedBG(picker,6,hui.layer.L3,"both",true,1)
skin.Menu(picker,{fill,border,covers})
assert(not picker:IsShown(),"hidden picker became visible")
picker:Show()
local vendor=CreateFrame("Button",nil,picker)
vendor:SetSize(172,24)
local highlights=hui.BuildCapsule(vendor,4,hui.layer.L5,0,2)
local function showLegacy(on)
    for _,t in ipairs(highlights) do t:SetShown(on) end
end
showLegacy(false)
vendor:SetScript("OnEnter",function() showLegacy(true) end)
vendor:SetScript("OnLeave",function() showLegacy(false) end)
skin.MenuRow(vendor,highlights)
local filter=ns.CreateButton(parent)
filter:SetSize(88,24)
filter:GetFontString():SetText("筛选")
skin.Dropdown(filter)
-- Professional buttons are pooled and can change back to ordinary
-- actions. Their own caption points deliberately reserve an icon slot.
local tool=ns.CreateButton(parent)
tool:SetSize(112,24)
tool.__huiKeepTextColor=true
local mark=tool:CreateTexture(nil,"OVERLAY")
mark:SetTexture("original-profession-arrow")
local text=tool:GetFontString()
text:ClearAllPoints()
text:SetPoint("LEFT",tool,"LEFT",27,0)
text:SetText("德鲁伊")
text:SetTextColor(1,.49,.04)
local function recycle()
    mark:Show()
    skin.Dropdown(tool,mark,nil,text)
    local field=appearance(tool)
    assert(not mark:IsShown(),"original dropdown arrow duplicated")
    skin.Dropdown(tool,false)
    mark:Hide()
    assert(appearance(tool)~=field,"pooled action retained the dropdown field")
    assert(text:GetNumPoints()==1 and select(4,text:GetPoint())==27,"pooled action lost caption anchor")
end
local function checkOriginal()
    assert(not passiveThumb:IsMouseEnabled(),"passive thumb captured the mouse")
    assert(select(2,text:GetTextColor())==.49 and select(4,text:GetPoint())==27,"class color/anchor lost")
    assert(original:IsShown() and original:GetTexture()=="original-menu","menu backdrop not restored")
    assert(hl:IsShown() and hl.fillColor[4]==0,"stale menu highlight")
    assert(arrow:IsShown() and arrow:GetTexture()=="original-arrow","dropdown arrow")
    assert(bg:IsShown() and bg:GetTexture()=="original-field","dropdown field")
    assert(caption:IsShown() and caption:GetText()=="全部职业")
    assert(caption:GetFont()=="Original" and caption:GetTextColor()==.85,"dropdown label")
    visible(fill,true,"picker background")
    visible(border,true,"picker border")
    visible(highlights,false,"idle vendor entry")
    fire(vendor,"OnEnter")
    visible(highlights,true,"hovered vendor entry")
    fire(vendor,"OnLeave")
    visible(highlights,false,"unhovered vendor entry")
    visible(filter.__huiCap,true,"filter button")
    visible(plain.__huiCard.fill,true,"plain card fill")
    visible(plain.__huiCard.border,true,"plain card border")
    visible(rail,true,"rail")
    visible(handle,true,"thumb")
    visible(thumb.__hov,false,"thumb hover")
    assert(thumb:GetHeight()==36 and select(5,thumb:GetPoint())==-38,"scroll geometry")
    fire(row,"OnEnter")
    assert(hl.fillColor[4]==.5)
    fire(row,"OnLeave")
end
local function hover(w,name)
    local before=appearance(w)
    fire(w,"OnEnter")
    assert(appearance(w)~=before,name.." did not light up")
    fire(w,"OnLeave")
    assert(appearance(w)==before,name.." left stale hover art")
end
local function commonMenus()
    -- Open real checked, colored and submenu entries. The lookup ignores
    -- the hidden width-measuring string owned directly by the menu.
    local picks=0
    local function findEntry(text)
        for _,obj in ipairs(registry) do
            if obj.kind=="fs" and obj:GetText()==text and obj.parent.kind=="Button" then
                return obj,obj.parent,obj.parent:GetParent()
            end
        end
        error("missing entry "..text)
    end
    activate(true)
    local closed=appearance(filter)
    activate(PRE)
    hui.ShowMenu({
        {text="已选择",checked=true,color={.2,.6,.9},func=function() picks=picks+1 end},
        {text="更多",sub=function() end},
    },{owner=filter,anchor=parent})
    local label,item,menu=findEntry("已选择")
    local check={}
    for _,t in ipairs(item.regions) do
        if t.kind=="tex" then
            local key=tostring(t:GetTexture()):match("(Check%a+)$")
            if key then check[key]=t end
        end
    end
    hui.ShowSubMenu({{text="二级菜单",func=function() picks=picks+2 end}},{owner=item})
    local _,subItem,sub=findEntry("二级菜单")
    for _,native in ipairs({true,false,true,false}) do
        activate(native)
        assert(menu:IsShown() and sub:IsShown() and menu~=sub)
        if native then assert(appearance(filter)~=closed,"open dropdown did not change") end
        visible(menu.__huiBorderPieces,not native,"HUI menu border")
        visible(sub.__huiBorderPieces,not native,"HUI submenu border")
        assert(not check.CheckRing:IsShown())
        assert(check.CheckDisc:IsShown()==(not native) and check.CheckMark:IsShown()==(not native),
            "original checked item art")
        hover(item,"checked menu entry")
        hover(subItem,"submenu entry")
        local r,g,b=label:GetTextColor()
        assert(r==.2 and g==.6 and b==.9,"semantic menu color")
    end
    fire(subItem,"OnClick")
    assert(picks==2 and not sub:IsShown() and not menu:IsShown())
    activate(true)
    assert(not menu:IsShown() and not sub:IsShown(),"dismissed menu reopened")
    assert(appearance(filter)==closed,"dropdown stayed open")
    activate(false)
    -- Multi-column profession menus may include both checks and favorites.
    function GameTooltip:SetOwner(owner) self.owner=owner end
    function GameTooltip:GetOwner() return self.owner end
    local long=string.rep("中文地点",12)
    hui.ShowMenu({{text=long,checked=true,star={on=true}},{text="短项"},{text="另一个地点",checked=false}},
        {owner=filter,anchor=parent,columns=2,maxWidth=320})
    local title,first,popup=findEntry(long)
    local _,last=findEntry("另一个地点")
    local width,offset=first:GetWidth(),last.pts[1][4]
    for i=1,2 do
        activate(true)
        assert(last.pts[1][4]+last:GetWidth()<popup:GetWidth(),"second menu column outside border")
        assert(first:GetWidth()+1<last.pts[1][4] and title:GetWidth()+35+20<=first:GetWidth())
        assert(title:IsTruncated())
        fire(first,"OnEnter")
        assert(GameTooltip:GetOwner()==first and GameTooltip:IsShown() and GameTooltip:GetText()==long)
        activate(false)
        assert(not GameTooltip:IsShown())
        assert(first:GetWidth()==width and last.pts[1][4]==offset and title:GetWidth()==0 and title.font[2]==14)
    end
    activate(true)
    fire(first,"OnEnter")
    hui.HideDFMenu()
    assert(not GameTooltip:IsShown())
    activate(false)
end
commonMenus()
local function exercise()
    activate(true)
    paint("norm",false,"first")
    visible(card.__huiCard.fill,false,"native card")
    visible(card.__huiCard.border,false,"native border")
    local rest=appearance(card)
    paint("hover",false,"first")
    assert(appearance(card)~=rest,"native hover missing")
    paint("norm",true,"second")
    assert(appearance(card)~=rest,"native selection missing")
    assert(badge:IsShown() and badge:GetTexture()=="quest-complete")
    visible(plain.__huiCard.fill,false,"plain card fill")
    visible(plain.__huiCard.border,false,"plain card border")
    assert(appearance(plain)~="","empty plain card")
    visible(standalone.__huiCard.fill,true,"unrelated window card")
    visible(standalone.__hov,true,"unrelated window card hover")
    assert(not original:IsShown() and not arrow:IsShown() and not bg:IsShown())
    assert(not passiveThumb:IsMouseEnabled(),"native passive thumb captured the mouse")
    visible(rail,false,"native rail")
    visible(handle,false,"native thumb")
    assert(appearance(track)~="" and appearance(popup)~="" and appearance(button)~="")
    assert(caption:IsShown() and caption:GetText()=="全部职业")
    visible(fill,false,"native picker background")
    visible(border,false,"native picker border")
    fire(vendor,"OnEnter")
    visible(highlights,false,"overlapping original vendor hover")
    fire(vendor,"OnLeave")
    recycle()
    hover(filter,"HUI dropdown")
    hover(button,"dropdown")
    hover(row,"menu item")
    hover(thumb,"thumb")
    fire(vendor,"OnEnter")
    local vendorHot=appearance(vendor)
    activate(false)
    visible(highlights,true,"vendor hover across switch")
    activate(true)
    visible(highlights,false,"vendor hover on native re-entry")
    assert(appearance(vendor)==vendorHot,"lost vendor hover on native re-entry")
    fire(vendor,"OnLeave")
    fire(thumb,"OnEnter")
    local thumbHot=appearance(thumb)
    visible(thumb.__hov,false,"overlapping original thumb hover")
    activate(false)
    visible(thumb.__hov,true,"thumb hover across switch")
    activate(true)
    visible(thumb.__hov,false,"thumb hover on native re-entry")
    assert(appearance(thumb)==thumbHot,"lost thumb hover on native re-entry")
    fire(thumb,"OnLeave")
    local c,d=clicks,drags
    fire(button,"OnClick")
    fire(row,"OnClick")
    fire(thumb,"OnMouseDown","LeftButton")
    fire(thumb,"OnMouseUp","LeftButton")
    assert(clicks==c+2 and drags==d+1,"lost or duplicate input handler")
    assert(thumb:GetHeight()==36 and select(5,thumb:GetPoint())==-38)
    activate(false)
    checkOriginal()
    checkHui("norm",true,"second")
    -- Explore, dungeon overview and PvP supply their own selection tint
    -- and deliberately hide the standard gradient after PaintRowSelect.
    activate(true)
    paint("norm",true,"custom")
    card.__huiRowSelTex:Hide()
    activate(false)
    checkHui("norm",false,"custom")
    paint("norm",true,"custom")
    checkHui("norm",true,"custom")
    -- Changing state while native must override the snapshot taken on entry.
    for _,state in ipairs({"hover","flat","norm"}) do
        activate(true)
        paint(state,false,"third")
        activate(false)
        checkHui(state,false,"third")
    end
end
if not PRE then checkOriginal() end
exercise()
local count,hookCount=#registry,hooks
for i=1,10 do
    exercise()
    assert(#registry==count and hooks==hookCount,"new UI objects or hooks after warm-up")
end
report("lists, cards, menus, dropdown and scroll round trips OK",PRE,ATLAS)
"""

if __name__ == "__main__":
    for atlas in (True, False):
        for pre in (False, True):
            run(saved_skin=pre, atlas=atlas, scenario=SCENARIO)
    run(forever=False, scenario=SCENARIO)
