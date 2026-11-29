-- PROFILE UI: tab selection, graphic theme sync, export and typography.
local widgets={}
local W={}
W.__index=function(t,k)
 if W[k] then return W[k] end
 if type(k)=='string' and k:sub(1,1)=='_' then return nil end
 return function() return nil end
end
function W:CreateTexture()
 local t=setmetatable({kind='Texture',parent=self},W)
 widgets[#widgets+1]=t;return t
end
function W:CreateFontString()
 local t=setmetatable({kind='FontString',parent=self},W)
 widgets[#widgets+1]=t;return t
end
function W:SetAllPoints()end
function W:SetPoint(...)self.point={...}end
function W:SetSize(w,h)self.w=w;self.h=h end
function W:SetWidth(w)self.w=w end
function W:SetHeight(h)self.h=h end
function W:Show()self.shown=true end
function W:Hide()self.shown=false end
function W:IsShown()return self.shown end
function W:SetShown(value)self.shown=value end
function W:SetFont(path,size)self.font={path,size};self.explicitFont=true;return true end
function W:SetText(v)
 if self.kind=='FontString' then
  assert(self.font, 'FontString:SetText(): Font not set')
  assert(self.explicitFont, 'FontString:SetText() before UI font application')
 end
 self.text=v
end
function W:GetText()return self.text end
function W:SetTextColor(r,g,b)self.rgb={r,g,b}end
function W:SetScript(event,handler)self.scripts[event]=handler end
function W:SetColorTexture(r,g,b,a)self.rgba={r,g,b,a} end
function W:SetAutoFocus()end
function W:SetScrollChild(child)self.scrollChild=child end
function W:Click() assert(self.scripts.OnClick);self.scripts.OnClick(self) end
function CreateFrame(kind,name,parent)
 local f=setmetatable({kind=kind,name=name,parent=parent,shown=true,scripts={}},W)
 widgets[#widgets+1]=f;return f
end
assert(loadfile('./Profiles.lua'))('shaaenFCT')
assert(loadfile('./ProfilesUI.lua'))('shaaenFCT')
local p=assert(_G.ShaaenFCTProfiles)
local defaults={uiColorStyle='ember',enabled=true,size=28,animationStyle='arc',font='Arial'}
local db={uiColorStyle='ember',enabled=true,size=28,animationStyle='arc',font='Arial',frameAnchors={}}
p:Configure(db,defaults,{size={10,70}})
local themes={
 ember={accent={1,.59,.3},soft={1,.77,.54},sidebar={.08,.09,.11},button={.14,.15,.19},hover={.85,.42,.15}},
 amethyst={accent={.78,.58,1},soft={.89,.77,1},sidebar={.10,.08,.13},button={.16,.14,.21},hover={.55,.31,.80}},
 graphite={accent={.84,.87,.92},soft={1,1,1},sidebar={.09,.10,.11},button={.16,.16,.18},hover={.6,.66,.74}},
}
local changeCount=0
local fontCount=0
local pane=CreateFrame('Frame','ProfilesPanel')
p:BuildOptions(pane,function()return themes[db.uiColorStyle] or themes.ember end,
 function()end,function(key)assert(key==db.uiColorStyle);changeCount=changeCount+1 end,
 function(font,size)font:SetFont('Fonts\\ARIALN.TTF',size);fontCount=fontCount+1 end)
assert(fontCount>15,'PROFILE text did not use the shared interface font')
local function buttonWithText(text)
 for _,widget in ipairs(widgets) do
  if widget.kind=='FontString' and widget.text==text and widget.parent and widget.parent.kind=='Button' then
   return widget.parent
  end
 end
 error('missing profile button '..text)
end
local savenav=buttonWithText('SAVE & SHARE')
local stylenav=buttonWithText('GLOBAL STYLE')
assert(pane.shown)
assert(not p:SetGlobalStyle('invalid'),'invalid themes must be rejected')
assert(db.uiColorStyle=='ember')
assert(p:GetGlobalStyle()=='ember')
stylenav:Click()
assert(stylenav._selected and not savenav._selected)
local amethyst=buttonWithText('AMETHYST')
amethyst:Click()
assert(db.uiColorStyle=='amethyst' and changeCount==1,'theme not synchronized')
assert(amethyst._selected,'theme card did not show active state')
assert(p:Save('Graphic'))
assert(p:GetActiveName()=='Graphic')
local share=assert(p:Export('Graphic'))
assert(share:find('uiColorStyle|s|amethyst',1,true),'graphic theme missing in share text')
-- External Settings > Style edits the same setting.
db.uiColorStyle='graphite'
p._profilesRefresh()
assert(buttonWithText('GRAPHITE')._selected and not amethyst._selected)
savenav:Click()
assert(savenav._selected and not stylenav._selected)
assert(p:Import(share,'Imported theme'))
assert(p:GetActiveName()=='Graphic','import must not change active profile')
assert(p:Load('Imported theme'))
assert(db.uiColorStyle=='amethyst','loading the share did not restore theme')
assert(p:GetActiveName()=='Imported theme')
p._profilesRefresh()
local currentLabel=false
local profileNameBox=false
local previousNext=false
local selectedButton=nil
for _,w in ipairs(widgets) do
 if w.kind=='FontString' and w.text=='CURRENT PROFILE: Imported theme' then currentLabel=true end
 if w.kind=='EditBox' and w.text=='Imported theme' then profileNameBox=true end
 if w.kind=='FontString' and (w.text=='PREVIOUS' or w.text=='NEXT') then previousNext=true end
 if w.kind=='Button' and w._text and w._text.text=='Imported theme' then selectedButton=w end
end
assert(currentLabel,'active profile name did not render in the UI')
assert(not previousNext,'old PREVIOUS / NEXT buttons were not removed')
assert(selectedButton,'saved profile dropdown not found')
selectedButton:Click()
local selectedRows=0
for _,w in ipairs(widgets) do
 if w.kind=='Button' and w.parent and w.parent.w==485 and w.parent.h==176 then selectedRows=selectedRows+1 end
end
assert(selectedRows==6,'drop-down menu did not create scrollable profile rows')
local graphicChoice=nil
for _,w in ipairs(widgets) do
 if w.kind=='FontString' and w.text=='Graphic' and w.parent and w.parent.kind=='Button'
  and w.parent.parent and w.parent.parent.w==485 and w.parent.parent.h==176 then
  graphicChoice=w.parent;break
 end
end
assert(graphicChoice,'dropdown did not populate named profile choices')
graphicChoice:Click()
assert(p:GetActiveName()=='Imported theme','selecting a saved profile must not load it')
local chosenBox=false
for _,w in ipairs(widgets) do if w.kind=='EditBox' and w.text=='Graphic' then chosenBox=true end end
assert(chosenBox,'choosing a dropdown entry did not update Profile Name')
print('PASS profile UI: global style, synced selection, shared font and text export')
