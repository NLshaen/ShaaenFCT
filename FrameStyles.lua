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
 fs:SetFont('Fonts\\ARIALN.TTF',size or 12,
  type(_G.shaaenFCTDB)=='table' and _G.shaaenFCTDB.outline and 'OUTLINE' or '')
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
  bar:SetThumbTexture('Interface\\Buttons\\UI-SliderBar-Button-Horizontal')
  -- The thumb must exist before StyleSlider applies the active appearance.
  if manager.StyleSlider then manager:StyleSlider(track,true,bar) end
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
 local sharedTitle=caption(pane,'TYPOGRAPHY  /  FONTS',12,{1,.70,.40})
 sharedTitle:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-438)
 -- Font face stays global; outline, shadow, opacity and size are per frame.
 local outlineToggle=button(pane,'Font outline',234,30,function()
  local st=current()
  if st then save('fontOutline',not manager:OutlineEnabled(manager:SelectedId())) end
 end)
 outlineToggle:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-452)
 if manager.StyleFrameToggle then
  manager:StyleFrameToggle(outlineToggle,function()
   return manager:OutlineEnabled(manager:SelectedId())
  end,false)
 end
 controls.fontOutline=outlineToggle
 local shadowToggle=button(pane,'Font shadow',234,30,function()
  local st=current()
  if st then save('fontShadow',not st.fontShadow) end
 end)
 shadowToggle:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-490)
 if manager.StyleFrameToggle then
  manager:StyleFrameToggle(shadowToggle,function()
   local st=current();return st and st.fontShadow==true
  end,false)
 end
 controls.fontShadow=shadowToggle
 numeric('fontOpacity','Font opacity',-536,30,100,1,
  function(v)return tostring(math.floor(v*100+.5))..'%' end,function(v)return v/100 end)
 numeric('fontTextSize','Font text size',-574,18,100,1,
  function(v)return tostring(math.floor(v+.5))..'px' end)
 local frameSettings=caption(pane,'FRAME SETTINGS',12,{1,.70,.40})
 frameSettings:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-607)
 numeric('opacity','Frame opacity',-635,30,100,5,
  function(v)return tostring(math.floor(v*100+.5))..'%' end,function(v)return v/100 end)
 numeric('width','Width',-673,100,460,5,function(v)return tostring(v)..'px' end)
 numeric('height','Height',-711,28,180,2,function(v)return tostring(v)..'px' end)

 local function toggle(key,title,y)
  local name=caption(pane,title,12);name:SetPoint('TOPLEFT',pane,'TOPLEFT',220,y)
  local control=button(pane,'OFF',73,28,function()
   local style=current();if style then save(key,not style[key]) end
  end,function() local style=current();return style and style[key]==true end)
  control:SetPoint('TOPLEFT',pane,'TOPLEFT',389,y+8)
  controls[key]=control
  toggleLayout[#toggleLayout+1]={name=name,control=control,y=y}
 end
 toggle('backgroundEnabled','Preview background',-755)
 toggle('borderEnabled','Preview border',-796)

 -- EXTRA visibility switches match the graphic ON/OFF control in General.
 -- These are channel-specific settings, not Blizzard native FCT CVars.
 local extraSwitchRows={}
 for i,entry in ipairs({
  {'viewXPText','VIEW XP TEXT'},
  {'viewMoneyText','VIEW MONEY TEXT'},
  {'viewReputationText','VIEW REPUTATION TEXT'},
  {'viewCombatText','VIEW COMBAT STATE'},
 }) do
  local key,title=entry[1],entry[2]
  local y=-841-(i-1)*39
  local control=button(pane,title,234,32,function()
   local st=current()
   if st then save(key,not st[key]) end
  end,function() local st=current();return st and st[key]==true end)
  control:SetPoint('TOPLEFT',pane,'TOPLEFT',220,y)
  if manager.StyleFrameToggle then
   manager:StyleFrameToggle(control,function()
    local st=current();return st and st[key]==true
   end,false)
  end
  controls[key]=control
  extraSwitchRows[#extraSwitchRows+1]={control=control,y=y}
 end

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

 -- In-panel, animated two-lane preview. Both samples are always present for
 -- every channel, using the LIVE normal/critical Settings > Fonts typography.
 -- This reads only user settings and safe sample strings, never combat values.
 local demoBG=CreateFrame('Frame',nil,pane)
 demoBG:SetSize(232,136);demoBG:SetPoint('TOPLEFT',pane,'TOPLEFT',486,-467)
 local demoShade=demoBG:CreateTexture(nil,'BACKGROUND');demoShade:SetAllPoints()
 tint(demoShade,{.07,.09,.13},.96)
 if manager.StyleFill then manager:StyleFill(demoShade,'window',.96) end
 local normalLegend=caption(demoBG,'NORMAL',10,{.70,.76,.82},'keep')
 local criticalLegend=caption(demoBG,'CRITICAL',10,{1,.81,.48},'keep')
 local demoRule=demoBG:CreateTexture(nil,'ARTWORK')
 tint(demoRule,{.33,.36,.42},.48)
 local normalPreview=caption(demoBG,'1,284',21,{1,.65,.32},'keep')
 local criticalPreview=caption(demoBG,'12,840',27,{1,1,0},'keep')
 local previewCurrent=button(pane,'PREVIEW CURRENT',232,30,function()
  if manager.PreviewPair then manager:PreviewPair(manager:SelectedId())
  elseif manager.PreviewOne then manager:PreviewOne(manager:SelectedId()) end
 end,nil,11)
 previewCurrent:SetPoint('TOPLEFT',pane,'TOPLEFT',489,-617)
 local resetStyle=button(pane,'RESET STYLE',232,30,function()
  manager:ResetStyle(manager:SelectedId())
 end)
 resetStyle:SetPoint('TOPLEFT',pane,'TOPLEFT',489,-652)

 local previewSamples={
  damageDeal={'1,284','12,840'},
  healingReceived={'+5,678','+12,840'},
  damageReceived={'-2,350 HP','-9,840 HP'},
  ability={'OVERPOWER!','EXECUTE!'},
  extra={'+120 XP','+250 XP'},
 }
 local previewWidth,previewHeight=232,136
 local function fitPreviewText(fs,critical,width,height)
  -- Restore the actual configured font *first*. Scaling affects only this
  -- in-window example; gameplay FontStrings keep their full configured size.
  local id=manager:SelectedId()
  local _,size=manager:CombatTypography(critical,nil,id)
  manager:ApplyCombatFont(fs,critical,nil,id)
  if fs.SetScale then fs:SetScale(1) end
  if fs.SetWordWrap then fs:SetWordWrap(false) end
  local w,h
  if fs.GetStringWidth then
   local ok,result=pcall(fs.GetStringWidth,fs)
   if ok and type(result)=='number' and result>0 then w=result end
  end
  if fs.GetStringHeight then
   local ok,result=pcall(fs.GetStringHeight,fs)
   if ok and type(result)=='number' and result>0 then h=result end
  end
  -- A conservative fallback is also useful with custom media whose measured
  -- bounds are not available until the font has finished loading.
  w=w or (#(fs:GetText() or '')*size*.66)
  h=h or size*1.2
  local scale=math.min(1,math.max(12,width-22)/math.max(1,w),
                         math.max(12,height-8)/math.max(1,h))
  scale=math.max(.20,scale)
  if fs.SetScale then fs:SetScale(scale) end
  fs._shaaenPreviewFit=scale
 end
 local function updatePreviewVisuals()
  local id=manager:SelectedId()
  local c=manager:Setting(id)
  if not c or not c.style then return end
  local style=c.style
  local samples=previewSamples[id] or previewSamples.damageDeal
  normalPreview:SetText(samples[1]);criticalPreview:SetText(samples[2])
  local normalColor=id=='damageDeal' and style.normalDamageColor or style.textColor
  local critColor=id=='damageDeal' and style.criticalDamageColor or style.textColor
  if type(normalColor)=='table' then
   normalPreview:SetTextColor(normalColor[1],normalColor[2],normalColor[3])
  end
  if type(critColor)=='table' then
   criticalPreview:SetTextColor(critColor[1],critColor[2],critColor[3])
  end
  fitPreviewText(normalPreview,false,previewWidth,previewHeight/2)
  fitPreviewText(criticalPreview,true,previewWidth,previewHeight/2)
  normalPreview:SetAlpha(manager:TextAlpha(id))
  criticalPreview:SetAlpha(manager:TextAlpha(id))
  demoShade:SetAlpha(style.backgroundEnabled and .96 or .42)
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
  position(outlineToggle,220,-452-topShift)
  outlineToggle:SetWidth(leftW)
  position(shadowToggle,220,-490-topShift)
  shadowToggle:SetWidth(leftW)
  position(frameSettings,220,-607-extraH*.16)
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
  local extra=manager:SelectedId()=='extra'
  for _,entry in ipairs(extraSwitchRows) do
   entry.control:SetShown(extra)
   if extra then
    position(entry.control,220,entry.y-extraH*.16)
    entry.control:SetWidth(leftW)
   end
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
  -- Reserve two generously spaced rows for real normal and crit font sizes.
  -- At the minimum window size both actions stay above the bottom controls.
  local top=(deal and -481 or -453)-extraH*.06
  local demoHeight=(deal and 126 or 154)+extraH*.40
  previewWidth=rightW;previewHeight=demoHeight
  position(demoBG,rightX,top)
  demoBG:SetSize(rightW,demoHeight)
  normalLegend:ClearAllPoints()
  normalLegend:SetPoint('TOPLEFT',demoBG,'TOPLEFT',10,-6)
  criticalLegend:ClearAllPoints()
  criticalLegend:SetPoint('TOPLEFT',demoBG,'TOPLEFT',10,-demoHeight*.50-6)
  demoRule:ClearAllPoints()
  demoRule:SetPoint('LEFT',demoBG,'LEFT',10,0)
  demoRule:SetPoint('RIGHT',demoBG,'RIGHT',-10,0)
  demoRule:SetHeight(1)
  normalPreview:SetWidth(math.max(80,rightW-24))
  criticalPreview:SetWidth(math.max(80,rightW-24))
  updatePreviewVisuals()
  normalPreview:ClearAllPoints()
  normalPreview:SetPoint('CENTER',demoBG,'TOP',12,-demoHeight*.30)
  criticalPreview:ClearAllPoints()
  criticalPreview:SetPoint('CENTER',demoBG,'TOP',12,-demoHeight*.79)
  local previewY=top-demoHeight-12
  position(previewCurrent,rightX,previewY)
  previewCurrent:SetWidth(rightW)
  position(resetStyle,rightX,previewY-35)
  resetStyle:SetWidth(rightW)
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
   if bar.RefreshSwitch then bar:RefreshSwitch()
   elseif bar.SetValue then
    bar:SetValue((key=='opacity' or key=='fontOpacity')
     and math.floor(s[key]*100+.5) or s[key])
    values[key].text:SetText(values[key].format(s[key]))
   else bar._text:SetText(s[key] and 'ON' or 'OFF') end
  end
  local deal=manager:SelectedId()=='damageDeal'
  showRow(normalRow,deal,-362)
  showRow(criticalRow,deal,-425)
  showRow(textRow,not deal,-362)
  -- The shared preview has BOTH normal/critical fonts for every channel.
  for key,row in pairs(colorButtons) do
   if type(s[key])=='table' then tint(row.customFill,s[key]) end
   for i,b in ipairs(row.buttons) do
    local selectedColor=s[key]
    b._mark:SetAlpha(type(selectedColor)=='table' and colorEquals(selectedColor,palette[i].color) and 1 or 0)
   end
  end
  -- Only the displayed samples are fitted; gameplay typography is untouched.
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
 -- Recheck the actual Settings > Fonts while this panel is visible.
 -- Font dropdowns and critical scale can change independently of FRAME, so
 -- reading the live configuration is more reliable than cached UI values.
 local elapsed,checkElapsed=0,0
 local liveMotions={},{}
 local lastMotionChannel,lastSignature
 local function signature()
  local id=manager:SelectedId()
  local cfg=manager:Setting(id)
  if not cfg or not cfg.style then return '' end
  local a,b,c=manager:CombatTypography(false,nil,id)
  local d,e,f=manager:CombatTypography(true,nil,id)
  local st=cfg.style
  local nc=id=='damageDeal' and st.normalDamageColor or st.textColor
  local cc=id=='damageDeal' and st.criticalDamageColor or st.textColor
  return table.concat({id,a,b,c,d,e,f,st.opacity,
   st.fontOpacity,st.fontTextSize,st.fontShadow and 'shadow' or 'no-shadow',
   nc and nc[1] or 0,nc and nc[2] or 0,nc and nc[3] or 0,
   cc and cc[1] or 0,cc and cc[2] or 0,cc and cc[3] or 0,
   st.backgroundEnabled and 'yes' or 'no',
   manager:OutlineEnabled(id) and 'outlined' or 'plain',
   cfg.animationPreset or 'global'},'|')
 end
 local function animateLive(dt)
  elapsed=elapsed+math.min(.08,dt)
  local id=manager:SelectedId()
  local cfg=manager:Setting(id)
  if not cfg or not cfg.style then return end
  if lastMotionChannel~=id then liveMotions={};lastMotionChannel=id end
  for i,fs in ipairs({normalPreview,criticalPreview}) do
   local crit=i==2
   local slot=liveMotions[i] or {}
   local motion=slot.motion
   if not motion and manager.BuildMotion then motion=manager:BuildMotion(id,crit) end
   local duration=motion and motion.duration or 1.25
   local phase=(elapsed-(crit and .40 or 0))%math.max(.4,duration+.3)
   if slot.phase and phase<slot.phase and manager.BuildMotion then
    motion=manager:BuildMotion(id,crit)
   end
   liveMotions[i]={motion=motion,phase=phase}
   local p=math.min(1,phase/math.max(.3,duration))
   local dx,dy=0,0
   if motion and manager.MotionAt then
    local mx,my=manager:MotionAt(motion,p)
    dx=math.max(-7,math.min(7,(mx-(motion.offsetX or 0))*.07))
    dy=math.max(-6,math.min(6,(my-(motion.start or 0)-(motion.offsetY or 0))*.08))
   end
   fs:ClearAllPoints()
   fs:SetPoint('CENTER',demoBG,'TOP',12+dx,-previewHeight*(crit and .79 or .30)-dy)
   local fade=p>=.90 and math.max(.30,(1-p)/.1) or 1
   fs:SetAlpha(manager:TextAlpha(id)*fade)
  end
 end
 pane:SetScript('OnUpdate',function(self,dt)
  if not self:IsShown() then return end
  dt=type(dt)=='number' and dt or 0
  checkElapsed=checkElapsed+math.min(dt,.08)
  if checkElapsed>=.15 then
   checkElapsed=0
   local nextSignature=signature()
   if lastSignature~=nextSignature then
    lastSignature=nextSignature
    liveMotions={}
    local w,h=pane:GetWidth(),pane:GetHeight()
    relayout(type(w)=='number' and w>=755 and w or 755,
             type(h)=='number' and h>=760 and h or 760)
   end
  end
  animateLive(dt)
 end)
 manager._liveStylePreview={stage=demoBG,normal=normalPreview,critical=criticalPreview,
  normalLegend=normalLegend,criticalLegend=criticalLegend,trigger=previewCurrent,
  sync=updatePreviewVisuals}
 manager._refreshStyleOptions=refresh
 refresh()
end
