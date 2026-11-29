-- Profiles page: saved named presets and safe user-initiated copy/paste sharing.
local service=_G.ShaaenFCTProfiles
if not service then return end
local function fill(tex,c,alpha)
 if tex.SetColorTexture then tex:SetColorTexture(c[1],c[2],c[3],alpha or 1)
 else tex:SetTexture('Interface\\Buttons\\WHITE8X8');tex:SetVertexColor(c[1],c[2],c[3],alpha or 1) end
end
local function caption(parent,textValue,sz,x,y)
 local f=parent:CreateFontString(nil,'OVERLAY')
 f:SetFont('Fonts\\ARIALN.TTF',sz or 12,'OUTLINE')
 f:SetPoint('TOPLEFT',parent,'TOPLEFT',x,y)
 f:SetText(textValue)
 return f
end
function service:BuildOptions(pane,skin,afterLoad)
 if not pane or pane._profilesReady then return end
 pane._profilesReady=true
 local tintables={}
 local function currentSkin()
  local s=type(skin)=='function' and skin() or nil
  return s or {accent={1,.59,.30},soft={1,.77,.54},window={.067,.078,.094},sidebar={.08,.092,.113},button={.135,.15,.19},hover={.85,.42,.15}}
 end
 local function label(contents,sz,x,y,accent)
  local f=caption(pane,contents,sz,x,y)
  tintables[#tintables+1]={label=f,accent=accent}
  return f
 end
 local function button(contents,x,y,width,action)
  local b=CreateFrame('Button',nil,pane)
  b:SetPoint('TOPLEFT',pane,'TOPLEFT',x,y);b:SetSize(width,34)
  local shade=b:CreateTexture(nil,'BACKGROUND');shade:SetAllPoints()
  local text=b:CreateFontString(nil,'OVERLAY')
  text:SetFont('Fonts\\ARIALN.TTF',12,'OUTLINE')
  text:SetText(contents);text:SetPoint('CENTER')
  b:SetScript('OnClick',action)
  b:SetScript('OnEnter',function() fill(shade,currentSkin().hover,.9) end)
  b:SetScript('OnLeave',function() fill(shade,currentSkin().button,.96) end)
  tintables[#tintables+1]={bg=shade,label=text}
  return b
 end
 local head=label('PROFILES  /  SAVE & SHARE',20,220,-145,true)
 label('Save the active configuration, load a saved profile, or share a text code.',12,220,-174)
 label('PROFILE NAME',12,220,-220,true)
 local name=CreateFrame('EditBox',nil,pane)
 name:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-239);name:SetSize(485,28)
 name:SetAutoFocus(false);name:SetFont('Fonts\\ARIALN.TTF',13,'OUTLINE')
 name:SetTextColor(1,.93,.83);name:SetText('My profile')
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
 local deleteConfirm=nil
 local selectedLabel=label('SAVED PROFILES: NONE',12,220,-338,true)
 local function names() return service:Names() end
 local function choose(delta)
  local all=names()
  deleteConfirm=nil
  if #all==0 then selected=nil;selectedLabel:SetText('SAVED PROFILES: NONE');return end
  local index=1
  for i,n in ipairs(all) do if n==selected then index=i;break end end
  index=((index-1+delta)%#all)+1
  selected=all[index];selectedLabel:SetText('SELECTED: '..selected..'  ('..index..'/'..#all..')')
  name:SetText(selected)
 end
 local function refresh()
  local all=names()
  if #all==0 then selected=nil;selectedLabel:SetText('SAVED PROFILES: NONE')
  else
   local found=false
   for _,n in ipairs(all) do if n==selected then found=true;break end end
   if not found then selected=all[1] end
   for i,n in ipairs(all) do if n==selected then
    selectedLabel:SetText('SELECTED: '..n..'  ('..i..'/'..#all..')');break end end
  end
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
  if ok then selected=nil;refresh() end
 end)
 button('PREVIOUS',220,-361,150,function()choose(-1)end)
 button('NEXT',382,-361,150,function()choose(1)end)
 label('SHARE CODE   /   CTRL+C TO COPY  ·  CTRL+V TO PASTE',12,220,-438,true)
 local scroll=CreateFrame('ScrollFrame',nil,pane,'UIPanelScrollFrameTemplate')
 scroll:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-457);scroll:SetSize(472,162)
 local input=CreateFrame('EditBox',nil,scroll)
 input:SetMultiLine(true);input:SetAutoFocus(false)
 input:SetFont('Fonts\\ARIALN.TTF',11,'')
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
 self._profilesRefresh=refresh
 refresh()
end
