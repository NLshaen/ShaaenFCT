-- ShaaenFCT - Individual visual styles for all five independent combat text frames.
-- Loaded after FrameManager.lua. No changes to protected combat-event values.
local manager=_G.ShaaenFCTFrameManager
if not manager then return end

local palette={
 {name='Orange', color={1,.69,.32}},
 {name='Blizzard Crit Yellow', color={1,1,0}},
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
local function button(parent,title,w,h,action,selected,fontSize)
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
 if manager.StyleButton then manager:StyleButton(b,fs,selected,fontSize) end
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
 local numericLayout={}
 local toggleLayout={}
 local function current()
  local c=manager:Setting(manager:SelectedId())
  return c and c.style
 end
 local small=caption(pane,'FRAME STYLES  /  CHOOSE A CHANNEL',13,{1,.7,.40})
 small:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-272)
 local buttons={}
 local orderedButtons={}
 for i,entry in ipairs({{'damageDeal','DEAL'},{'healingReceived','HEAL'},{'damageReceived','TAKEN'},
                           {'ability','ABILITY'},{'extra','EXTRA'}}) do
  local b=button(pane,entry[2],94,31,function() manager:Select(entry[1]) end,
                 function() return manager:SelectedId()==entry[1] end)
  b:SetPoint('TOPLEFT',pane,'TOPLEFT',220+(i-1)*99,-297)
  buttons[entry[1]]=b
  orderedButtons[i]=b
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
  numericLayout[#numericLayout+1]={name=name,bar=bar,readout=readout,y=y}
 end
 local presetLabel=caption(pane,'ANIMATION PRESET',12,{1,.70,.40})
 presetLabel:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-375)
 local preset=button(pane,'GLOBAL',234,30,function() end)
 preset:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-392)
 local choices={'global','arc','popup','float','bounce','pow'}
 local presetPopup=CreateFrame('Frame',nil,pane)
 local presetItems={}
 presetPopup:SetFrameStrata('TOOLTIP');presetPopup:SetSize(234,188)
 presetPopup:SetPoint('TOPLEFT',preset,'BOTTOMLEFT',0,-2)
 -- Reuse Settings > Style palette, UI font and caret conventions.
 if manager.StyleDropdown then manager:StyleDropdown(preset,presetPopup) end
 for i,key in ipairs(choices) do
  local item=button(presetPopup,string.upper(key),218,27,function()
   local c=manager:Setting(manager:SelectedId())
   if c then c.animationPreset=key;manager:Refresh() end
   presetPopup:Hide()
  end,function()
   local c=manager:Setting(manager:SelectedId())
   return c and c.animationPreset==key
  end)
  item:SetPoint('TOPLEFT',presetPopup,'TOPLEFT',8,-6-(i-1)*30)
  presetItems[#presetItems+1]=item
 end
 preset:SetScript('OnClick',function()
  if presetPopup:IsShown() then presetPopup:Hide() else presetPopup:Show() end
 end)
 presetPopup:Hide()
 pane:SetScript('OnHide',function()
  presetPopup:Hide()
  if manager.CloseFrameColorPicker then manager:CloseFrameColorPicker(true) end
 end)
 local sharedTitle=caption(pane,'TYPOGRAPHY  /  SETTINGS > FONTS',12,{1,.70,.40})
 sharedTitle:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-438)
 local sharedHint=caption(pane,'Fonts and outline: globally shared',11)
 sharedHint:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-457)
 numeric('opacity','Opacity',-491,30,100,5,function(v)return tostring(math.floor(v*100+.5))..'%' end,function(v)return v/100 end)
 numeric('width','Width',-532,100,460,5,function(v)return tostring(v)..'px' end)
 numeric('height','Height',-568,28,180,2,function(v)return tostring(v)..'px' end)

 local function toggle(key,title,y)
  local name=caption(pane,title,12);name:SetPoint('TOPLEFT',pane,'TOPLEFT',220,y)
  local control=button(pane,'OFF',73,28,function()
   local style=current();if style then save(key,not style[key]) end
  end,function() local style=current();return style and style[key]==true end)
  control:SetPoint('TOPLEFT',pane,'TOPLEFT',389,y+8)
  controls[key]=control
  toggleLayout[#toggleLayout+1]={name=name,control=control,y=y}
 end
 toggle('backgroundEnabled','Preview background',-613)
 toggle('borderEnabled','Preview border',-651)

 -- Deal uses two independent color rows: normal + critical. All other
 -- channels continue to show the classic single text-color row.
 local colorButtons={}
 local function colorSelector(key,title,y)
  local name=caption(pane,title,12,{.85,.88,.92})
  name:SetPoint('TOPLEFT',pane,'TOPLEFT',489,y)
  local row={label=name,buttons={}}
  for i,choice in ipairs(palette) do
   local b=CreateFrame('Button',nil,pane)
   b:SetSize(26,26);b:SetPoint('TOPLEFT',pane,'TOPLEFT',489+(i-1)*28,y-23)
   local swatch=b:CreateTexture(nil,'ARTWORK');swatch:SetAllPoints()
   tint(swatch,choice.color)
   local mark=caption(b,'*',20,{0,0,0},'keep');mark:SetPoint('CENTER')
   b._mark=mark
   b:SetScript('OnClick',function()
    save(key,{choice.color[1],choice.color[2],choice.color[3]})
   end)
   if manager.StyleSwatch then manager:StyleSwatch(b,function()
    local st=current();return st and st[key] and colorEquals(st[key],choice.color) end) end
   row.buttons[i]=b
  end
  -- Original color-picker popup with HSV square, hue, HEX, RGB, live preview,
  -- previous/new colors, Cancel and recent swatches (inspired by EllesmereUI).
  local custom=CreateFrame('Button',nil,pane)
  custom:SetSize(34,26);custom:SetPoint('TOPLEFT',pane,'TOPLEFT',689,y-23)
  local customFill=custom:CreateTexture(nil,'BACKGROUND');customFill:SetAllPoints()
  local customText=caption(custom,'RGB',10,{1,1,1},'keep')
  customText:SetPoint('CENTER')
  custom:SetScript('OnClick',function()
   local style=current()
   if style and type(style[key])=='table' and manager.OpenFrameColorPicker then
    manager:OpenFrameColorPicker(style[key],function(c) save(key,c) end)
   end
  end)
  custom:SetScript('OnEnter',function(self) self:SetAlpha(.77) end)
  custom:SetScript('OnLeave',function(self) self:SetAlpha(1) end)
  if manager.StyleSwatch then manager:StyleSwatch(custom,function()return false end) end
  row.custom=custom;row.customFill=customFill
  colorButtons[key]=row
  return row
 end
 local normalRow=colorSelector('normalDamageColor','Normal damage color',-362)
 local criticalRow=colorSelector('criticalDamageColor','Critical damage color',-425)
 local textRow=colorSelector('textColor','Text color',-362)
 local function showRow(row,visible,y)
  if visible then row.label:Show() else row.label:Hide() end
  if y then row.label:ClearAllPoints();row.label:SetPoint('TOPLEFT',pane,'TOPLEFT',489,y) end
  row.custom:SetShown(visible)
  if y then row.custom:ClearAllPoints();row.custom:SetPoint('TOPLEFT',pane,'TOPLEFT',689,y-23) end
  for i,b in ipairs(row.buttons) do
   if visible then b:Show() else b:Hide() end
   if y then b:ClearAllPoints();b:SetPoint('TOPLEFT',pane,'TOPLEFT',489+(i-1)*28,y-23) end
  end
 end

 local demoBG=CreateFrame('Frame',nil,pane)
 demoBG:SetSize(232,78);demoBG:SetPoint('TOPLEFT',pane,'TOPLEFT',486,-501)
 local demoShade=demoBG:CreateTexture(nil,'BACKGROUND');demoShade:SetAllPoints()
 tint(demoShade,{.07,.09,.13},.96)
 if manager.StyleFill then manager:StyleFill(demoShade,'window',.96) end
 local demoText=caption(demoBG,'12,840',28,{1,.65,.32},'keep')
 demoText:SetPoint('CENTER')
 local normalPreview=caption(demoBG,'1,284',21,{1,.65,.32},'keep')
 normalPreview:SetPoint('TOP',demoBG,'TOP',0,-1)
 local criticalPreview=caption(demoBG,'12,840',27,{1,.85,.15},'keep')
 criticalPreview:SetPoint('TOP',demoBG,'TOP',0,-28)
 -- Reduce only the PREVIEW CURRENT control by 40%, as requested:
 -- 139 x 33 becomes ~83 x 20. A 9px UI font keeps its label legible.
 local previewCurrent=button(pane,'PREVIEW CURRENT',232,30,function()
  if manager.PreviewOne then manager:PreviewOne(manager:SelectedId()) end
 end,nil,11)
 previewCurrent:SetPoint('TOPLEFT',pane,'TOPLEFT',489,-596)
 local resetStyle=button(pane,'RESET STYLE',232,30,function()
  manager:ResetStyle(manager:SelectedId())
 end)
 -- On the minimum-sized window two full-width actions fit *under* the
 -- preview, unlike the old 83x20 PREVIEW CURRENT button with clipped text.
 resetStyle:SetPoint('TOPLEFT',pane,'TOPLEFT',489,-631)

 -- All five STYLE channels share one responsive preview, but use their
 -- own sample: combat numbers with signs, proc name or experience gain.
 -- The two Damage Deal examples have separate colors and fitted typography.
 local exampleText={damageDeal='12,840',healingReceived='+5,678',
  damageReceived='-2,350',ability='OVERPOWER!',extra='+120 XP'}
 local function fitPreviewText(fs,width,height)
  if fs.SetScale then fs:SetScale(1) end
  if not (fs.GetStringWidth and fs.GetStringHeight and fs.SetScale) then return end
  local okW,textW=pcall(fs.GetStringWidth,fs)
  local okH,textH=pcall(fs.GetStringHeight,fs)
  if not okW or not okH or type(textW)~='number' or type(textH)~='number' then return end
  if textW<=0 or textH<=0 then return end
  local scale=math.min(1,(width-20)/textW,(height-3)/textH)
  fs:SetScale(math.max(.22,scale))
 end
 local function position(widget,x,y)
  widget:ClearAllPoints()
  widget:SetPoint('TOPLEFT',pane,'TOPLEFT',x,y)
 end
 local function relayout(width,height)
  local extraW=math.max(0,(width or 755)-755)
  local extraH=math.max(0,(height or 760)-760)
  local leftW=(500+extraW)/2-9
  local rightX=489+extraW/2
  local rightW=232+extraW/2
  local topShift=extraH*.06
  position(small,220,-272)
  for i,b in ipairs(orderedButtons) do
   local tabWidth=(500+extraW-4*8)/5
   position(b,220+(i-1)*(tabWidth+8),-297)
   b:SetWidth(tabWidth)
  end
  position(which,220,-339)
  position(presetLabel,220,-375)
  position(preset,220,-392)
  preset:SetWidth(leftW)
  presetPopup:SetWidth(leftW)
  for _,item in ipairs(presetItems) do item:SetWidth(leftW-16) end
  position(sharedTitle,220,-438-topShift)
  position(sharedHint,220,-457-topShift)
  for _,entry in ipairs(numericLayout) do
   local y=entry.y-extraH*.16
   position(entry.name,220,y)
   position(entry.bar,327,y-2)
   entry.bar:SetWidth(114+extraW/2)
   position(entry.readout,446+extraW/2,y)
  end
  for _,entry in ipairs(toggleLayout) do
   local y=entry.y-extraH*.16
   position(entry.name,220,y)
   position(entry.control,389+extraW/2,y+8)
  end
  local deal=manager:SelectedId()=='damageDeal'
  for key,row in pairs(colorButtons) do
   local visible=(key=='textColor' and not deal) or
     (deal and (key=='normalDamageColor' or key=='criticalDamageColor'))
   row.label:SetShown(visible)
   row.custom:SetShown(visible)
   local y=(key=='criticalDamageColor' and -425 or -362)-extraH*.09
   position(row.label,rightX,y)
   row.label:SetWidth(rightW)
   local gap=28+extraW/16
   for i,b in ipairs(row.buttons) do
    b:SetShown(visible)
    position(b,rightX+(i-1)*gap,y-23)
   end
   position(row.custom,689+extraW,y-23)
  end
  local top=(deal and -558 or -501)-extraH*(deal and .25 or .23)
  local demoHeight=(deal and 62 or 78)+extraH*(deal and .24 or .32)
  position(demoBG,rightX,top)
  demoBG:SetSize(rightW,demoHeight)
  local previewY=top-demoHeight-(deal and 15 or 17)
  position(previewCurrent,rightX,previewY)
  previewCurrent:SetWidth(rightW)
  position(resetStyle,rightX,previewY-35)
  resetStyle:SetWidth(rightW)
  for _,fs in ipairs({demoText,normalPreview,criticalPreview}) do
   fs:SetWidth(math.max(60,rightW-20))
  end
  normalPreview:ClearAllPoints()
  normalPreview:SetPoint('CENTER',demoBG,'TOP',0,-demoHeight*.26)
  criticalPreview:ClearAllPoints()
  criticalPreview:SetPoint('CENTER',demoBG,'TOP',0,-demoHeight*.73)
  fitPreviewText(demoText,rightW,demoHeight*.78)
  fitPreviewText(normalPreview,rightW,demoHeight*.40)
  fitPreviewText(criticalPreview,rightW,demoHeight*.43)
 end
 manager._relayoutStyleOptions=relayout
 local function refresh()
  local c=manager:Setting(manager:SelectedId());if not c then return end
  refreshing=true
  local s=c.style
  preset._text:SetText('MOTION: '..string.upper(c.animationPreset or 'global'))
  presetPopup:Hide()
  for _,def in ipairs(manager:Definitions()) do
   if def.key==manager:SelectedId() then which:SetText('STYLE / '..def.name) end
  end
  for key,bar in pairs(controls) do
   if bar.SetValue then
    bar:SetValue(key=='opacity' and math.floor(s.opacity*100+.5) or s[key])
    values[key].text:SetText(values[key].format(s[key]))
   else bar._text:SetText(s[key] and 'ON' or 'OFF') end
  end
  local deal=manager:SelectedId()=='damageDeal'
  showRow(normalRow,deal,-362)
  showRow(criticalRow,deal,-425)
  showRow(textRow,not deal,-362)
  -- Refit the shared preview on selection and while the window is resized.
  demoText:SetText(exampleText[manager:SelectedId()] or '12,840')
  demoText:SetShown(not deal)
  normalPreview:SetShown(deal)
  criticalPreview:SetShown(deal)
  for key,row in pairs(colorButtons) do
   if type(s[key])=='table' then tint(row.customFill,s[key]) end
   for i,b in ipairs(row.buttons) do
    local selectedColor=s[key]
    b._mark:SetAlpha(type(selectedColor)=='table' and colorEquals(selectedColor,palette[i].color) and 1 or 0)
   end
  end
  -- Keep the live examples in sync with the global Settings > Fonts values.
  manager:ApplyCombatFont(demoText,true)
  demoText:SetTextColor(s.textColor[1],s.textColor[2],s.textColor[3])
  demoText:SetAlpha(s.opacity)
  manager:ApplyCombatFont(normalPreview,false)
  manager:ApplyCombatFont(criticalPreview,true)
  if deal then
   normalPreview:SetTextColor(s.normalDamageColor[1],s.normalDamageColor[2],s.normalDamageColor[3])
   criticalPreview:SetTextColor(s.criticalDamageColor[1],s.criticalDamageColor[2],s.criticalDamageColor[3])
  end
  normalPreview:SetAlpha(s.opacity)
  criticalPreview:SetAlpha(s.opacity)
  demoShade:SetAlpha(s.backgroundEnabled and .96 or .42)
  -- The configured font may exceed the compact preview; fit the local
  -- examples only. In-game font sizes and settings are never modified.
  local w,h=755,760
  if pane.GetWidth and pane.GetHeight then
   local actualW,actualH=pane:GetWidth(),pane:GetHeight()
   if type(actualW)=='number' and actualW>=755 then w=actualW end
   if type(actualH)=='number' and actualH>=760 then h=actualH end
  end
  relayout(w,h)
  refreshing=false
  if manager.ApplyFrameTheme then manager:ApplyFrameTheme() end
 end
 manager._refreshStyleOptions=refresh
 refresh()
end
