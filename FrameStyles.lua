-- ShaaenFCT - Individual visual styles for all five independent combat text frames.
-- Loaded after FrameManager.lua. No changes to protected combat-event values.
local manager=_G.ShaaenFCTFrameManager
if not manager then return end

local palette={
 {name='Orange', color={1,.69,.32}},
 {name='White', color={1,1,1}},
 {name='Red', color={1,.27,.24}},
 {name='Green', color={.30,1,.44}},
 {name='Blue', color={.32,.74,1}},
 {name='Purple', color={.75,.52,1}},
}
local function tint(tx,c,alpha)
 if tx.SetColorTexture then tx:SetColorTexture(c[1],c[2],c[3],alpha or 1)
 else tx:SetTexture('Interface\\Buttons\\WHITE8X8');tx:SetVertexColor(c[1],c[2],c[3],alpha or 1) end
end
local function caption(parent,content,size,color,role)
 local fs=parent:CreateFontString(nil,'OVERLAY')
 fs:SetFont('Fonts\\ARIALN.TTF',size or 12,'OUTLINE')
 fs:SetText(content)
 local c=color or {1,.93,.85}
 fs:SetTextColor(c[1],c[2],c[3])
 if manager.StyleText then manager:StyleText(fs,role or (color and 'accent' or 'normal'),size or 12) end
 return fs
end
local function button(parent,title,w,h,action,selected)
 local b=CreateFrame('Button',nil,parent)
 b:SetSize(w,h)
 local bg=b:CreateTexture(nil,'BACKGROUND');bg:SetAllPoints()
 tint(bg,{.17,.19,.24},.98)
 local fs=caption(b,title,12)
 fs:SetPoint('CENTER')
 b:SetScript('OnClick',action)
 b:SetScript('OnEnter',function() tint(bg,{.30,.23,.18}) end)
 b:SetScript('OnLeave',function() tint(bg,{.17,.19,.24}) end)
 b._text=fs;b._bg=bg
 if manager.StyleButton then manager:StyleButton(b,fs,selected) end
 return b
end
local function colorEquals(a,b)
 return math.abs(a[1]-b[1])<.015 and math.abs(a[2]-b[2])<.015 and math.abs(a[3]-b[3])<.015
end

function manager:BuildStyleOptions(pane)
 if not pane or pane._shaaenBuilt then return end
 pane._shaaenBuilt=true
 local refreshing=false
 local controls,values={},{}
 local function current()
  local c=manager:Setting(manager:SelectedId())
  return c and c.style
 end
 local small=caption(pane,'FRAME STYLES  /  CHOOSE A CHANNEL',13,{1,.7,.40})
 small:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-272)
 local buttons={}
 for i,entry in ipairs({{'damageDeal','DEAL'},{'healingReceived','HEAL'},{'damageReceived','TAKEN'},
                           {'ability','ABILITY'},{'extra','EXTRA'}}) do
  local b=button(pane,entry[2],94,31,function() manager:Select(entry[1]) end,
                 function() return manager:SelectedId()==entry[1] end)
  b:SetPoint('TOPLEFT',pane,'TOPLEFT',220+(i-1)*99,-297)
  buttons[entry[1]]=b
 end
 local which=caption(pane,'STYLE / DAMAGE DEAL FRAME',13,{1,.69,.35})
 which:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-339)

 local function save(key,val)
  if refreshing then return end
  local style=current();if not style then return end
  style[key]=val
  manager:Refresh()
 end
 local function numeric(key,title,y,min,max,step,show,transform)
  local name=caption(pane,title,12)
  name:SetPoint('TOPLEFT',pane,'TOPLEFT',220,y)
  local bar=CreateFrame('Slider',nil,pane)
  bar:SetOrientation('HORIZONTAL');bar:SetSize(114,16)
  bar:SetPoint('TOPLEFT',pane,'TOPLEFT',327,y-2)
  bar:SetMinMaxValues(min,max);bar:SetValueStep(step)
  if bar.SetObeyStepOnDrag then bar:SetObeyStepOnDrag(true) end
  local track=bar:CreateTexture(nil,'BACKGROUND')
  track:SetPoint('LEFT',bar,'LEFT',0,0);track:SetPoint('RIGHT',bar,'RIGHT',0,0)
  track:SetHeight(4);tint(track,{.36,.38,.43})
  if manager.StyleSlider then manager:StyleSlider(track,true) end
  bar:SetThumbTexture('Interface\\Buttons\\UI-SliderBar-Button-Horizontal')
  local readout=caption(pane,'',11,{1,.69,.35})
  readout:SetPoint('TOPLEFT',pane,'TOPLEFT',446,y)
  bar:SetScript('OnValueChanged',function(_,value)
   if refreshing then return end
   local rounded=math.floor(value/step+.5)*step
   save(key,transform and transform(rounded) or rounded)
  end)
  controls[key]=bar;values[key]={text=readout,format=show,convert=transform}
 end
 numeric('fontSize','Font size',-416,10,70,1,function(v)return tostring(v)..'px' end)
 numeric('opacity','Opacity',-488,30,100,5,function(v)return tostring(math.floor(v*100+.5))..'%' end,function(v)return v/100 end)
 numeric('width','Width',-524,100,460,5,function(v)return tostring(v)..'px' end)
 numeric('height','Height',-560,28,180,2,function(v)return tostring(v)..'px' end)

 local fontCaption=caption(pane,'Font',12);fontCaption:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-375)
 local fontButton=button(pane,'Arial Narrow  v',164,31,function() end)
 fontButton:SetPoint('TOPLEFT',pane,'TOPLEFT',326,-373)
 local fontMenu=CreateFrame('Frame',nil,UIParent)
 fontMenu:SetSize(202,248);fontMenu:SetFrameStrata('FULLSCREEN_DIALOG')
 fontMenu:EnableMouse(true)
 local menuBG=fontMenu:CreateTexture(nil,'BACKGROUND');menuBG:SetAllPoints()
 tint(menuBG,{.08,.10,.14},.99)
 if manager.StyleFill then manager:StyleFill(menuBG,'window',.99) end
 fontMenu:Hide()
 local fontNames,page={},1
 local entries={}
 local function populate()
  for i,b in ipairs(entries) do
   local name=fontNames[(page-1)*7+i]
   if name then b._text:SetText(name);b:Show();b._name=name else b:Hide();b._name=nil end
  end
 end
 for i=1,7 do
  local b=button(fontMenu,'',194,26,function(self)
   if not self._name then return end
   save('font',self._name)
   fontMenu:Hide()
  end)
  b:SetPoint('TOPLEFT',fontMenu,'TOPLEFT',4,-4-(i-1)*28)
  entries[i]=b
 end
 local prev=button(fontMenu,'PREV',87,27,function() page=math.max(1,page-1);populate() end)
 prev:SetPoint('BOTTOMLEFT',fontMenu,'BOTTOMLEFT',5,5)
 local nextPage=button(fontMenu,'NEXT',87,27,function()
  if page*7<#fontNames then page=page+1;populate() end
 end)
 nextPage:SetPoint('BOTTOMRIGHT',fontMenu,'BOTTOMRIGHT',-5,5)
 fontButton:SetScript('OnClick',function()
  if fontMenu:IsShown() then fontMenu:Hide();return end
  fontNames=manager:AvailableFonts()
  page=1
  local chosen=current() and current().font
  for i,name in ipairs(fontNames) do if name==chosen then page=math.floor((i-1)/7)+1;break end end
  populate();fontMenu:ClearAllPoints();fontMenu:SetPoint('TOPLEFT',fontButton,'BOTTOMLEFT',0,-4)
  fontMenu:Show()
 end)
 pane:SetScript('OnHide',function() fontMenu:Hide() end)

 local function toggle(key,title,y)
  local name=caption(pane,title,12);name:SetPoint('TOPLEFT',pane,'TOPLEFT',220,y)
  local control=button(pane,'OFF',73,28,function()
   local style=current();if style then save(key,not style[key]) end
  end,function() local style=current();return style and style[key]==true end)
  control:SetPoint('TOPLEFT',pane,'TOPLEFT',389,y+8)
  controls[key]=control
 end
 toggle('outline','Outline',-451)
 toggle('backgroundEnabled','Preview background',-597)
 toggle('borderEnabled','Preview border',-634)

 local colorButtons={textColor={},borderColor={}}
 local function colorSelector(key,title,y)
  local name=caption(pane,title,12,{.85,.88,.92})
  name:SetPoint('TOPLEFT',pane,'TOPLEFT',489,y)
  for i,choice in ipairs(palette) do
   local b=CreateFrame('Button',nil,pane)
   b:SetSize(29,29);b:SetPoint('TOPLEFT',pane,'TOPLEFT',489+(i-1)*36,y-23)
   local swatch=b:CreateTexture(nil,'ARTWORK');swatch:SetAllPoints()
   tint(swatch,choice.color)
   local mark=caption(b,'*',20,{0,0,0},'keep');mark:SetPoint('CENTER')
   b._mark=mark
   b:SetScript('OnClick',function()
    save(key,{choice.color[1],choice.color[2],choice.color[3]})
   end)
   if manager.StyleSwatch then manager:StyleSwatch(b,function()
    local st=current();return st and colorEquals(st[key],choice.color) end) end
   colorButtons[key][i]=b
  end
 end
 colorSelector('textColor','Text color',-362)
 colorSelector('borderColor','Border color',-439)

 local demoBG=CreateFrame('Frame',nil,pane)
 demoBG:SetSize(232,78);demoBG:SetPoint('TOPLEFT',pane,'TOPLEFT',486,-501)
 local demoShade=demoBG:CreateTexture(nil,'BACKGROUND');demoShade:SetAllPoints()
 tint(demoShade,{.07,.09,.13},.96)
 if manager.StyleFill then manager:StyleFill(demoShade,'window',.96) end
 local demoText=caption(demoBG,'12,840',28,{1,.65,.32},'keep')
 demoText:SetPoint('CENTER')
 local previewCurrent=button(pane,'PREVIEW CURRENT',139,33,function()
  if manager.PreviewOne then manager:PreviewOne(manager:SelectedId()) end
 end)
 previewCurrent:SetPoint('TOPLEFT',pane,'TOPLEFT',489,-596)
 local resetStyle=button(pane,'RESET STYLE',121,33,function()
  manager:ResetStyle(manager:SelectedId())
 end)
 resetStyle:SetPoint('LEFT',previewCurrent,'RIGHT',8,0)

 local function refresh()
  local c=manager:Setting(manager:SelectedId());if not c then return end
  refreshing=true
  local s=c.style
  for _,def in ipairs(manager:Definitions()) do
   if def.key==manager:SelectedId() then which:SetText('STYLE / '..def.name) end
  end
  fontButton._text:SetText(s.font..'  v')
  for key,bar in pairs(controls) do
   if bar.SetValue then
    bar:SetValue(key=='opacity' and math.floor(s.opacity*100+.5) or s[key])
    values[key].text:SetText(values[key].format(s[key]))
   else bar._text:SetText(s[key] and 'ON' or 'OFF') end
  end
  for key,buttonsForKey in pairs(colorButtons) do
   for i,b in ipairs(buttonsForKey) do
    b._mark:SetAlpha(colorEquals(s[key],palette[i].color) and 1 or 0)
   end
  end
  local ok=pcall(demoText.SetFont,demoText,manager:FontFor(s.font),math.min(45,s.fontSize*1.2),s.outline and 'OUTLINE' or '')
  if not ok then demoText:SetFont('Fonts\\ARIALN.TTF',s.fontSize,'OUTLINE') end
  demoText:SetTextColor(s.textColor[1],s.textColor[2],s.textColor[3])
  demoText:SetAlpha(s.opacity)
  demoShade:SetAlpha(s.backgroundEnabled and .96 or .42)
  refreshing=false
  if manager.ApplyFrameTheme then manager:ApplyFrameTheme() end
 end
 manager._refreshStyleOptions=refresh
 refresh()
end
