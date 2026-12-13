-- Profiles page: named presets and safe copy/paste sharing.
-- UI themes are configured exclusively under Settings > Style.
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
function service:BuildOptions(pane,skin,afterLoad,styleFont)
 if not pane or pane._profilesReady then return end
 pane._profilesReady=true
 local contentParent=pane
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
 -- The shared Core.header() draws PROFILE / Save & Share with the same
 -- title, subtitle and accent divider as Animation, Help and About.
 label('PROFILE NAME',12,220,-220,true)
 local name=CreateFrame('EditBox',nil,pane)
 name:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-239);name:SetSize(485,28)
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
 local saveButton=button('SAVE CURRENT',220,-280,158,function()
  local key=name:GetText()
  local ok,msg=service:Save(key);notice(msg,not ok)
  if ok then selected=key:match('^%s*(.-)%s*$');refresh() end
 end)
 local loadButton=button('LOAD + /RELOAD',388,-280,158,function()
  local ok,msg=service:Load(selected)
  notice(msg,not ok)
  if not ok then return end
  if afterLoad then afterLoad() end
  -- Let the user run the protected /reload command themselves. Direct
  -- calls from addon handlers are blocked on WoW Forever.
  local helper=_G.ShaaenFCTReloadHelper
  if helper and type(helper.Prepare)=='function' then
   local _,message=helper:Prepare()
   notice(message)
  else notice('Loaded. Type /reload and press ENTER to update settings.') end
 end)
 local deleteButton=button('DELETE PROFILE',556,-280,149,function()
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
 local pick=button('Choose saved profile',220,-358,485,function() end)
 -- Reuse the existing, font-initialized caption from the shared button UI.
 dropdownText=pick._text
 dropdownText:ClearAllPoints();dropdownText:SetPoint('LEFT',pick,'LEFT',13,0)
 dropdownText:SetText(selected or 'Choose saved profile')
 -- A single theme-colored graphic chevron is attached by StyleDropdown.
 dropdownMenu=CreateFrame('Frame',nil,pane)
 dropdownMenu:SetPoint('TOPLEFT',pick,'BOTTOMLEFT',0,-2)
 dropdownMenu:SetSize(485,176)
 if dropdownMenu.SetFrameLevel then
  local level=pick.GetFrameLevel and pick:GetFrameLevel() or 1
  dropdownMenu:SetFrameLevel((type(level)=='number' and level or 1)+35)
 end
 local menuBG=dropdownMenu:CreateTexture(nil,'BACKGROUND');menuBG:SetAllPoints()
 fill(menuBG,currentSkin().sidebar,.99)
 if _G.ShaaenFCTFrameManager and _G.ShaaenFCTFrameManager.StyleDropdown then
  _G.ShaaenFCTFrameManager:StyleDropdown(pick,dropdownMenu)
 end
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
 pane:SetScript('OnHide',function() dropdownMenu:Hide() end)
 dropdownMenu:Hide()
 local shareLabel=label('SHARE CODE   /   CTRL+C TO COPY  ·  CTRL+V TO PASTE',12,220,-438,true)
 local scroll=CreateFrame('ScrollFrame',nil,pane,'UIPanelScrollFrameTemplate')
 scroll:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-457);scroll:SetSize(472,162)
 local input=CreateFrame('EditBox',nil,scroll)
 input:SetMultiLine(true);input:SetAutoFocus(false)
 uiFont(input,11)
 input:SetTextColor(.91,.94,.98);input:SetWidth(449);input:SetHeight(160)
 if input.SetMaxLetters then input:SetMaxLetters(33000) end
 if input.SetTextInsets then input:SetTextInsets(6,6,6,6) end
 scroll:SetScrollChild(input)
 local backdrop=pane:CreateTexture(nil,'BACKGROUND')
 backdrop:SetPoint('TOPLEFT',scroll,'TOPLEFT',-4,3)
 backdrop:SetPoint('BOTTOMRIGHT',scroll,'BOTTOMRIGHT',4,-3)
 tintables[#tintables+1]={bg=backdrop}
 input:SetScript('OnEscapePressed',function(self)self:ClearFocus()end)
 input:SetScript('OnTextChanged',function(self)
  if self.GetStringHeight then
   local ok,h=pcall(self.GetStringHeight,self)
   if ok and type(h)=='number' then
    local viewport=(scroll.GetHeight and scroll:GetHeight()) or 162
    self:SetHeight(math.max(160,viewport-2,h+30))
   end
  end
 end)
 local exportActive=button('EXPORT ACTIVE',220,-642,155,function()
  local str,err=service:Export()
  if str then input:SetText(str);input:SetFocus();input:HighlightText();notice('Active profile exported: press Ctrl+C to copy.')
  else notice(err,true) end
 end)
 local exportSelected=button('EXPORT SELECTED',385,-642,155,function()
  if not selected then notice('Select a saved profile first.',true);return end
  local str,err=service:Export(selected)
  if str then input:SetText(str);input:SetFocus();input:HighlightText();notice('Saved profile exported: press Ctrl+C to copy.')
  else notice(err,true) end
 end)
 local importButton=button('IMPORT TEXT',550,-642,155,function()
  local ok,msg=service:Import(input:GetText(),name:GetText());notice(msg,not ok)
  if ok then selected=name:GetText():match('^%s*(.-)%s*$');refresh() end
 end)
 local importHint=label('Import only saves the profile. Choose LOAD + RELOAD to apply it.',11,220,-685)
 -- Only SAVE & SHARE belongs to PROFILE. Graphic theme editing lives
 -- exclusively in Settings > Style; saved profiles still capture that setting.
 -- Stretch form controls and make the copy/paste area taller when the user
 -- resizes the addon.  Keep the three actions on one row, the footer visible,
 -- and all dropdown entries fully inside their corresponding popup.
 function self:RelayoutOptions(width,height)
  local extraW=math.max(0,(width or 755)-755)
  local extraH=math.max(0,(height or 760)-760)
  local fullWidth=485+extraW
  local function place(widget,x,y,w)
   widget:ClearAllPoints()
   widget:SetPoint('TOPLEFT',contentParent,'TOPLEFT',x,y)
   if w then widget:SetWidth(w) end
  end
  place(name,220,-239,fullWidth)
  place(pick,220,-358,fullWidth)
  dropdownMenu:SetWidth(fullWidth)
  for _,item in ipairs(rows) do item.button:SetWidth(fullWidth-10) end
  status:SetWidth(fullWidth)
  local grow=extraW/3
  place(saveButton,220,-280,158+grow)
  place(loadButton,388+grow,-280,158+grow)
  place(deleteButton,556+grow*2,-280,149+grow)
  -- Increasing the text viewport instead of the entire page scale keeps
  -- multiline imports readable at 755x760 and 1100x940 alike.
  local expanded=extraH*.70
  place(shareLabel,220,-438)
  place(scroll,220,-457,472+extraW)
  scroll:SetHeight(162+expanded)
  input:SetWidth(449+extraW)
  local needed=160+expanded
  if input.GetStringHeight then
   local ok,h=pcall(input.GetStringHeight,input)
   if ok and type(h)=='number' then needed=math.max(needed,h+30) end
  end
  input:SetHeight(needed)
  place(exportActive,220,-642-expanded,155+grow)
  place(exportSelected,385+grow,-642-expanded,155+grow)
  place(importButton,550+grow*2,-642-expanded,155+grow)
  place(importHint,220,-685-expanded)
  importHint:SetWidth(fullWidth)
 end
 local function fullRefresh()
  refresh()
  if styleFont then
   for _,target in ipairs(fontTargets) do styleFont(target.fs,target.size) end
  end
 end
 self._profilesRefresh=fullRefresh
 fullRefresh()
end
