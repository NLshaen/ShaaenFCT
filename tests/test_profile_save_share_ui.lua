-- PROFILE UI: save/share only, no redundant theme editor; test export and fonts.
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
local fontCount=0
local pane=CreateFrame('Frame','ProfilesPanel')
p:BuildOptions(pane,function()return themes[db.uiColorStyle] or themes.ember end,
 function()end,
 function(font,size)font:SetFont('Fonts\\ARIALN.TTF',size);fontCount=fontCount+1 end)
assert(fontCount>8,'PROFILE text did not use the shared interface font')
local function buttonWithText(text)
 for _,widget in ipairs(widgets) do
  if widget.kind=='FontString' and widget.text==text and widget.parent and widget.parent.kind=='Button' then
   return widget.parent
  end
 end
 error('missing profile button '..text)
end
-- PROFILE displays only save/share, not GLOBAL STYLE or any theme cards.
assert(pane.shown)
assert(not p.SetGlobalStyle and not p.GetGlobalStyle,'removed PROFILE theme API still exposed')
for _,widget in ipairs(widgets) do
 if widget.kind=='FontString' then
  assert(widget.text~='GLOBAL STYLE','old PROFILE theme tab was not removed')
  assert(widget.text~='AMETHYST' and widget.text~='GRAPHITE' and widget.text~='EMERALD',
   'obsolete theme values still rendered in PROFILE')
 end
end
assert(buttonWithText('SAVE CURRENT'))
assert(buttonWithText('EXPORT ACTIVE'))
assert(buttonWithText('IMPORT TEXT'))
assert(p:Save('Graphic'))
assert(p:GetActiveName()=='Graphic')
local share=assert(p:Export('Graphic'))
-- Settings > Style remains a saved setting, not a separate PROFILE editor.
assert(share:find('uiColorStyle|s|ember',1,true),'settings theme missing from shared profile')
db.uiColorStyle='graphite'
p._profilesRefresh()
assert(db.uiColorStyle=='graphite','PROFILE refresh changed theme unexpectedly')
assert(p:Import(share,'Imported theme'))
assert(p:GetActiveName()=='Graphic','import must not change active profile')
assert(p:Load('Imported theme'))
assert(db.uiColorStyle=='ember','loading a profile must restore saved UI preferences')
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
assert(type(p.RelayoutOptions)=='function','PROFILE has no responsive layout callback')
p:RelayoutOptions(1040,920)
local resizedDropdown,largerShare=false,false
for _,w in ipairs(widgets) do
 if w.kind=='Frame' and w.w==770 and w.h==176 then resizedDropdown=true end
 if w.kind=='ScrollFrame' and w.h and w.h>162 then largerShare=true end
end
assert(resizedDropdown,'Saved profile selector did not expand with the parent window')
assert(largerShare,'Sharing text area did not grow when the window height increased')
p:RelayoutOptions(755,760)
print('PASS profile UI: responsive save/share, selection and theme-safe export/import')
