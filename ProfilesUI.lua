-- Profiles page: saved named presets and safe user-initiated copy/paste sharing.
local service=_G.ShaaenFCTProfiles
if not service then return end
local function fill(tex,c,alpha)
 if tex.SetColorTexture then tex:SetColorTexture(c[1],c[2],c[3],alpha or 1)
 else tex:SetTexture('Interface\\Buttons\\WHITE8X8');tex:SetVertexColor(c[1],c[2],c[3],alpha or 1) end
end
local function caption(parent,textValue,sz,x,y)
 local f=parent:CreateFontString(nil,'OVERLAY','GameFontNormal')
 f:SetFont('Fonts\\ARIALN.TTF',sz or 12,'OUTLINE')
 f:SetPoint('TOPLEFT',parent,'TOPLEFT',x,y)
 f:SetText(textValue)
 return f
end
function service:BuildOptions(pane,skin,afterLoad,afterThemeChange,styleFont)
 if not pane or pane._profilesReady then return end
 pane._profilesReady=true
 -- The two pages have distinct parents: widgets hidden in SAVE & SHARE must
 -- not overlay the global theme cards, or steal their clicks.
 local savePage=CreateFrame('Frame',nil,pane)
 savePage:SetAllPoints(pane)
 local stylePage=CreateFrame('Frame',nil,pane)
 stylePage:SetAllPoints(pane)
 stylePage:Hide()
 local contentParent=savePage
 local tintables={}
 local fontTargets={}
 local function uiFont(fs,size)
  if styleFont then styleFont(fs,size)
  else fs:SetFont('Fonts\\ARIALN.TTF',size or 12,'OUTLINE') end
  fontTargets[#fontTargets+1]={fs=fs,size=size}
 end
 local function currentSkin()
  local s=type(skin)=='function' and skin() or nil
  return s or {accent={1,.59,.30},soft={1,.77,.54},window={.067,.078,.094},sidebar={.08,.092,.113},button={.135,.15,.19},hover={.85,.42,.15}}
 end
 local function label(contents,sz,x,y,accent)
  local f=caption(contentParent,contents,sz,x,y)
  uiFont(f,sz or 12)
  tintables[#tintables+1]={label=f,accent=accent}
  return f
 end
 local function button(contents,x,y,width,action)
  local b=CreateFrame('Button',nil,contentParent)
  b:SetPoint('TOPLEFT',contentParent,'TOPLEFT',x,y);b:SetSize(width,34)
  local shade=b:CreateTexture(nil,'BACKGROUND');shade:SetAllPoints()
  local text=b:CreateFontString(nil,'OVERLAY','GameFontNormal')
  uiFont(text,12)
  text:SetText(contents);text:SetPoint('CENTER')
  b:SetScript('OnClick',action)
  b:SetScript('OnEnter',function() fill(shade,currentSkin().hover,.9) end)
  b:SetScript('OnLeave',function() fill(shade,b._selected and currentSkin().sidebar or currentSkin().button,.96) end)
  tintables[#tintables+1]={bg=shade,label=text}
  b._shade=shade
  b._text=text
  return b
 end
 local head=label('PROFILE  /  SAVE & SHARE',20,220,-145,true)
 label('Save the active configuration, load a saved profile, or share a text code.',12,220,-174)
 label('PROFILE NAME',12,220,-220,true)
 local name=CreateFrame('EditBox',nil,savePage)
 name:SetPoint('TOPLEFT',savePage,'TOPLEFT',220,-239);name:SetSize(485,28)
 name:SetAutoFocus(false);uiFont(name,13)
 name:SetTextColor(1,.93,.83);name:SetText(service:GetActiveName())
 if name.SetMaxLetters then name:SetMaxLetters(32) end
 if name.SetTextInsets then name:SetTextInsets(9,8,0,0) end
 name:SetScript('OnEscapePressed',function(self)self:ClearFocus()end)
 local nameBG=name:CreateTexture(nil,'BACKGROUND');nameBG:SetAllPoints()
 tintables[#tintables+1]={bg=nameBG}
 local status=label('Ready. Profiles are saved in ShaaenFCT SavedVariables.',11,220,-405)
 if status.SetWidth then status:SetWidth(490) end
 local function notice(message,errorState)
  status:SetText(message)
  if errorState then status:SetTextColor(1,.40,.37)
  else local col=currentSkin().soft;status:SetTextColor(col[1],col[2],col[3]) end
 end
 local selected=nil
 local lastActiveName=service:GetActiveName()
 local deleteConfirm=nil
 local activeLabel=label('CURRENT PROFILE: '..service:GetActiveName(),11,220,-194,true)
 label('SELECTED PROFILE',12,220,-338,true)
 local dropdownText,dropdownMenu,renderOptions
 local function names() return service:Names() end
 local function refresh()
  local current=service:GetActiveName()
  if lastActiveName~=current then
   selected=current;lastActiveName=current
   name:SetText(current)
  end
  local all=names()
  local found=false
  for _,n in ipairs(all) do if n==selected then found=true;break end end
  if not found then
   local current=service:GetActiveName()
   selected=nil
   for _,n in ipairs(all) do if n==current then selected=n;break end end
   if not selected then selected=all[1] end
  end
  activeLabel:SetText('CURRENT PROFILE: '..service:GetActiveName())
  if dropdownText then dropdownText:SetText(selected or 'No saved profiles') end
  if dropdownMenu and dropdownMenu:IsShown() and renderOptions then renderOptions() end
  for _,item in ipairs(tintables) do
   local s=currentSkin()
   if item.bg then fill(item.bg,s.button,.97) end
   if item.label then local c=item.accent and s.soft or {.89,.91,.95}
    item.label:SetTextColor(c[1],c[2],c[3]) end
  end
 end
 button('SAVE CURRENT',220,-280,158,function()
  local key=name:GetText()
  local ok,msg=service:Save(key);notice(msg,not ok)
  if ok then selected=key:match('^%s*(.-)%s*$');refresh() end
 end)
 button('LOAD + RELOAD',388,-280,158,function()
  local ok,msg=service:Load(selected)
  notice(msg,not ok)
  if not ok then return end
  if afterLoad then afterLoad() end
  -- Reload recreates every slider, font picker and animation control with
  -- the loaded values. Combat-blocked loads are refused before changes.
  if type(ReloadUI)=='function' then ReloadUI()
  else notice('Loaded. Type /reload to refresh all settings controls.') end
 end)
 button('DELETE PROFILE',556,-280,149,function()
  if not selected then notice('Select a profile first.',true);return end
  if deleteConfirm~=selected then
   deleteConfirm=selected
   notice('Click DELETE PROFILE again to remove '..selected..'.',true)
   return
  end
  local ok,msg=service:Delete(selected);notice(msg,not ok)
  deleteConfirm=nil
  if ok then selected=nil;name:SetText(service:GetActiveName());refresh() end
 end)
 -- The selected profile is a proper dropdown, not Previous / Next buttons.
 -- A small wheel-scrollable menu supports all 30 saved profiles without
 -- extending the settings window or obscuring controls when closed.
 local pick=button('Choose saved profile  ▼',220,-358,485,function() end)
 -- Reuse the existing, font-initialized caption from the shared button UI.
 dropdownText=pick._text
 dropdownText:ClearAllPoints();dropdownText:SetPoint('LEFT',pick,'LEFT',13,0)
 dropdownText:SetText(selected or 'Choose saved profile')
 local dropdownArrow=pick:CreateFontString(nil,'OVERLAY','GameFontNormal')
 uiFont(dropdownArrow,12)
 dropdownArrow:SetPoint('RIGHT',pick,'RIGHT',-14,0)
 dropdownArrow:SetText('▼')
 dropdownArrow:SetTextColor(.95,.78,.51)
 dropdownMenu=CreateFrame('Frame',nil,savePage)
 dropdownMenu:SetPoint('TOPLEFT',pick,'BOTTOMLEFT',0,-2)
 dropdownMenu:SetSize(485,176)
 if dropdownMenu.SetFrameLevel then
  local level=pick.GetFrameLevel and pick:GetFrameLevel() or 1
  dropdownMenu:SetFrameLevel((type(level)=='number' and level or 1)+35)
 end
 local menuBG=dropdownMenu:CreateTexture(nil,'BACKGROUND');menuBG:SetAllPoints()
 fill(menuBG,currentSkin().sidebar,.99)
 local rows={}
 local offset=0
 for i=1,6 do
  local row=CreateFrame('Button',nil,dropdownMenu)
  row:SetPoint('TOPLEFT',dropdownMenu,'TOPLEFT',5,-5-(i-1)*28)
  row:SetSize(475,27)
  local bg=row:CreateTexture(nil,'BACKGROUND');bg:SetAllPoints()
  local text=row:CreateFontString(nil,'OVERLAY','GameFontNormal')
  uiFont(text,12)
  text:SetPoint('LEFT',row,'LEFT',11,0)
  rows[i]={button=row,label=text,bg=bg}
  row:SetScript('OnEnter',function() fill(bg,currentSkin().hover,.98) end)
  row:SetScript('OnLeave',function() fill(bg,currentSkin().button,.99) end)
 end
 renderOptions=function()
  local available=names()
  offset=math.max(0,math.min(offset,math.max(0,#available-#rows)))
  for i,row in ipairs(rows) do
   local chosen=available[offset+i]
   if chosen then
    row.button:Show()
    row.label:SetText(chosen)
    local c=chosen==selected and currentSkin().soft or {.91,.93,.96}
    row.label:SetTextColor(c[1],c[2],c[3])
    fill(row.bg,currentSkin().button,.99)
    row.button:SetScript('OnClick',function()
     selected=chosen
     deleteConfirm=nil
     name:SetText(chosen)
     dropdownMenu:Hide()
     refresh()
    end)
   else row.button:Hide() end
  end
 end
 if dropdownMenu.EnableMouseWheel then dropdownMenu:EnableMouseWheel(true) end
 dropdownMenu:SetScript('OnMouseWheel',function(_,delta)
  offset=offset-(delta>0 and 1 or -1)
  renderOptions()
 end)
 pick:SetScript('OnClick',function()
  if dropdownMenu:IsShown() then dropdownMenu:Hide()
  else offset=0;renderOptions();dropdownMenu:Show() end
 end)
 savePage:SetScript('OnHide',function() dropdownMenu:Hide() end)
 dropdownMenu:Hide()
 label('SHARE CODE   /   CTRL+C TO COPY  ·  CTRL+V TO PASTE',12,220,-438,true)
 local scroll=CreateFrame('ScrollFrame',nil,savePage,'UIPanelScrollFrameTemplate')
 scroll:SetPoint('TOPLEFT',savePage,'TOPLEFT',220,-457);scroll:SetSize(472,162)
 local input=CreateFrame('EditBox',nil,scroll)
 input:SetMultiLine(true);input:SetAutoFocus(false)
 uiFont(input,11)
 input:SetTextColor(.91,.94,.98);input:SetWidth(449);input:SetHeight(160)
 if input.SetMaxLetters then input:SetMaxLetters(33000) end
 if input.SetTextInsets then input:SetTextInsets(6,6,6,6) end
 scroll:SetScrollChild(input)
 local backdrop=savePage:CreateTexture(nil,'BACKGROUND')
 backdrop:SetPoint('TOPLEFT',scroll,'TOPLEFT',-4,3)
 backdrop:SetPoint('BOTTOMRIGHT',scroll,'BOTTOMRIGHT',4,-3)
 tintables[#tintables+1]={bg=backdrop}
 input:SetScript('OnEscapePressed',function(self)self:ClearFocus()end)
 input:SetScript('OnTextChanged',function(self)
  if self.GetStringHeight then
   local ok,h=pcall(self.GetStringHeight,self)
   if ok and type(h)=='number' then self:SetHeight(math.max(160,h+30)) end
  end
 end)
 button('EXPORT ACTIVE',220,-642,155,function()
  local str,err=service:Export()
  if str then input:SetText(str);input:SetFocus();input:HighlightText();notice('Active profile exported: press Ctrl+C to copy.')
  else notice(err,true) end
 end)
 button('EXPORT SELECTED',385,-642,155,function()
  if not selected then notice('Select a saved profile first.',true);return end
  local str,err=service:Export(selected)
  if str then input:SetText(str);input:SetFocus();input:HighlightText();notice('Saved profile exported: press Ctrl+C to copy.')
  else notice(err,true) end
 end)
 button('IMPORT TEXT',550,-642,155,function()
  local ok,msg=service:Import(input:GetText(),name:GetText());notice(msg,not ok)
  if ok then selected=name:GetText():match('^%s*(.-)%s*$');refresh() end
 end)
 label('Import only saves the profile. Choose LOAD + RELOAD to apply it.',11,220,-685)
 -- Settings > Style and PROFILE > GLOBAL STYLE edit one SavedVariable.
 -- Save/Share exports already contain uiColorStyle, so loading an imported
 -- profile automatically restores the same palette on the next UI reload.
 contentParent=stylePage
 label('GLOBAL GRAPHIC STYLE',20,220,-153,true)
 label('Choose an interface color theme. Settings > Style stays synchronized.',12,220,-186)
 local themeCards={}
 local entries={
  {'ember','EMBER ORANGE','Charcoal and warm orange highlights'},
  {'glacier','GLACIER BLUE','Deep navy panels and cool blue accents'},
  {'emerald','EMERALD','Forest-inspired greens and jade accents'},
  {'amethyst','AMETHYST','Violet and plum highlights'},
  {'graphite','GRAPHITE','Neutral monochrome white and grey'},
 }
 local swatchColors={ember={1,.59,.30},glacier={.34,.72,1},emerald={.33,.87,.62},
  amethyst={.78,.58,1},graphite={.84,.87,.92}}
 for i,entry in ipairs(entries) do
  local key,title,desc=entry[1],entry[2],entry[3]
  local y=-229-(i-1)*79
  local card=button('',220,y,485,function()
   local ok,message=service:SetGlobalStyle(key)
   if not ok then return end
   if type(afterThemeChange)=='function' then afterThemeChange(key) end
   if service._profilesRefresh then service._profilesRefresh() else refresh() end
  end)
  card:SetHeight(68)
  local accentLine=card:CreateTexture(nil,'ARTWORK')
  accentLine:SetPoint('TOPLEFT',card,'TOPLEFT',0,0)
  accentLine:SetPoint('BOTTOMLEFT',card,'BOTTOMLEFT',0,0)
  accentLine:SetWidth(4)
  local titleText=card:CreateFontString(nil,'OVERLAY','GameFontNormal')
  titleText:SetPoint('TOPLEFT',card,'TOPLEFT',17,-11)
  -- WoW Forever requires a valid font before FontString:SetText().
  uiFont(titleText,13)
  titleText:SetText(title)
  local detail=card:CreateFontString(nil,'OVERLAY','GameFontNormal')
  detail:SetPoint('TOPLEFT',card,'TOPLEFT',17,-38)
  uiFont(detail,11)
  detail:SetText(desc)
  local swatch=card:CreateTexture(nil,'ARTWORK')
  swatch:SetPoint('RIGHT',card,'RIGHT',-18,0)
  swatch:SetSize(33,33)
  themeCards[#themeCards+1]={key=key,card=card,title=titleText,detail=detail,
   accentLine=accentLine,swatch=swatch}
 end
 label('This style affects the addon UI, not combat text colors or frame positions.',11,220,-644)
 label('SAVE & SHARE includes the active graphic theme in the exported profile.',11,220,-665)
 -- Upper sub-navigation mirrors the Settings and FRAME tab bars.
 contentParent=pane
 local selectPage
 local saveTab=button('SAVE & SHARE',220,-101,236,function() selectPage('save') end)
 local styleTab=button('GLOBAL STYLE',469,-101,236,function() selectPage('style') end)
 local activePage='save'
 local function refreshPage()
  if activePage=='save' then savePage:Show();stylePage:Hide()
  else savePage:Hide();stylePage:Show() end
  local s=currentSkin()
  for _,tab in ipairs({{saveTab,'save'},{styleTab,'style'}}) do
   local selected=activePage==tab[2]
   tab[1]._selected=selected
   fill(tab[1]._shade,selected and s.sidebar or s.button,.98)
  end
  local current=service:GetGlobalStyle()
  for _,item in ipairs(themeCards) do
   local active=item.key==current
   fill(item.swatch,swatchColors[item.key])
   fill(item.accentLine,active and s.accent or s.button)
   local color=active and s.soft or {.89,.91,.95}
   item.title:SetTextColor(color[1],color[2],color[3])
   item.detail:SetTextColor(.69,.74,.80)
   item.card._selected=active
   fill(item.card._shade,active and s.sidebar or s.button,.98)
  end
 end
 selectPage=function(page)
  activePage=page
  if service._profilesRefresh then service._profilesRefresh() else refresh() end
 end
 local function fullRefresh()
  refresh()
  -- The UI font is shared with Settings > Fonts, not hard-coded separately.
  if styleFont then
   for _,target in ipairs(fontTargets) do styleFont(target.fs,target.size) end
  end
  refreshPage()
 end
 self._profilesRefresh=fullRefresh
 fullRefresh()
end
