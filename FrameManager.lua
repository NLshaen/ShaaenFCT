-- ShaaenFCT | Five optional, independent and movable combat-text frames.
-- Native nameplates and player display are left intact. Enabling a channel mirrors
-- readable / protected event payloads onto its fixed frame without re-attribution.
local addonName = ...
local manager = {}
_G.ShaaenFCTFrameManager = manager

local definitions = {
 {key='damageDeal', name='DAMAGE DEAL FRAME', x=-235, y=170, color={1,.69,.32}},
 {key='healingReceived', name='HEALING RECEIVED FRAME', x=235, y=170, color={.32,1,.46}},
 {key='damageReceived', name='DAMAGE RECEIVED FRAME', x=-235, y=-130, color={1,.38,.35}},
 {key='ability', name='ABILITY FRAME', x=0, y=240, color={.94,.77,.40}},
 {key='extra', name='EXTRA FRAME', x=0, y=-240, color={.71,.53,1}},
}
local root, config, editing, selected = {}, nil, false, 'damageDeal'
local refresh, rows = nil, {}
local animations, textPool = {}, {}
local defaults = {}
for _,item in ipairs(definitions) do
 defaults[item.key] = {x=item.x,y=item.y,scale=1,enabled=false,locked=true}
end

local function limit(n, low, high, fallback)
 if type(n)~='number' or n~=n or n==math.huge or n==-math.huge then return fallback end
 return math.max(low,math.min(high,n))
end
local function tint(tx, r,g,b,a)
 if tx.SetColorTexture then tx:SetColorTexture(r,g,b,a)
 else tx:SetTexture('Interface\\Buttons\\WHITE8X8');tx:SetVertexColor(r,g,b,a) end
end
local function text(parent,contents,size,r,g,b)
 local fs=parent:CreateFontString(nil,'OVERLAY')
 fs:SetFont('Fonts\\ARIALN.TTF',size or 12,'OUTLINE')
 fs:SetText(contents)
 fs:SetTextColor(r or .95,g or .96,b or .98)
 return fs
end
local function button(parent,label,width,height,fn)
 local b=CreateFrame('Button',nil,parent)
 b:SetSize(width,height)
 local bg=b:CreateTexture(nil,'BACKGROUND');bg:SetAllPoints()
 tint(bg,.17,.19,.23,.96)
 local title=text(b,label,11)
 title:SetPoint('CENTER')
 b:SetScript('OnClick',fn)
 b:SetScript('OnEnter',function() tint(bg,.26,.23,.21,1) end)
 b:SetScript('OnLeave',function() tint(bg,.17,.19,.23,.96) end)
 b.label=title
 return b
end
function manager:Configure(db)
 if type(db)~='table' then return end
 config=db
 db.frameAnchors=type(db.frameAnchors)=='table' and db.frameAnchors or {}
 for _,item in ipairs(definitions) do
  local old=db.frameAnchors[item.key]
  if type(old)~='table' then old={} end
  local def=defaults[item.key]
  old.x=limit(old.x,-1500,1500,def.x)
  old.y=limit(old.y,-1000,1000,def.y)
  old.scale=limit(old.scale,.5,2,1)
  if type(old.enabled)~='boolean' then old.enabled=def.enabled end
  if type(old.locked)~='boolean' then old.locked=true end
  db.frameAnchors[item.key]=old
 end
 self:Refresh()
end
function manager:Setting(id)
 return config and config.frameAnchors and config.frameAnchors[id]
end
function manager:IsEnabled(id)
 local c=self:Setting(id)
 return c and c.enabled==true
end
local function positionFrame(f,c)
 f:ClearAllPoints();f:SetPoint('CENTER',UIParent,'CENTER',c.x,c.y)
 f:SetScale(c.scale)
end
local function makeFrame(item)
 local f=CreateFrame('Frame','ShaaenFCTAnchor_'..item.key,UIParent)
 f:SetSize(205,44)
 f:SetFrameStrata('MEDIUM')
 f:SetFrameLevel(170)
 f:SetMovable(true);f:EnableMouse(false);f:RegisterForDrag('LeftButton')
 if f.SetClampedToScreen then f:SetClampedToScreen(true) end
 local shade=f:CreateTexture(nil,'BACKGROUND');shade:SetAllPoints()
 tint(shade,.08,.10,.14,.78)
 local edge=f:CreateTexture(nil,'ARTWORK')
 edge:SetPoint('TOPLEFT');edge:SetPoint('TOPRIGHT');edge:SetHeight(2)
 tint(edge,item.color[1],item.color[2],item.color[3],1)
 local title=text(f,item.name,12,item.color[1],item.color[2],item.color[3])
 title:SetPoint('CENTER')
 f._background=shade;f._edge=edge;f._label=title
 f:SetScript('OnDragStart',function(self)
  local c=manager:Setting(item.key)
  if c and not c.locked and not (InCombatLockdown and InCombatLockdown()) then self:StartMoving() end
 end)
 f:SetScript('OnDragStop',function(self)
  self:StopMovingOrSizing()
  local c=manager:Setting(item.key)
  if not c then return end
  local x,y=self:GetCenter()
  local px,py=UIParent:GetCenter()
  if type(x)=='number' and type(y)=='number' and type(px)=='number' and type(py)=='number' then
   c.x=limit(math.floor((x-px)+.5),-1500,1500,0)
   c.y=limit(math.floor((y-py)+.5),-1000,1000,0)
  end
  positionFrame(self,c)
  if refresh then refresh() end
 end)
 f:Hide()
 return f
end
function manager:Refresh()
 if not config then return end
 for _,item in ipairs(definitions) do
  if not root[item.key] then root[item.key]=makeFrame(item) end
  local f=root[item.key]
  local c=self:Setting(item.key)
  positionFrame(f,c)
  f:EnableMouse(editing and not c.locked)
  f._background:SetAlpha(editing and .95 or 0)
  f._edge:SetAlpha(editing and 1 or 0)
  f._label:SetAlpha(editing and 1 or 0)
  if editing then f:Show() else f:Hide() end
 end
 if refresh then refresh() end
end
function manager:SetEditMode(show)
 editing=(show==true)
 self:Refresh()
end
function manager:Reset(id)
 local c=self:Setting(id)
 local def=defaults[id]
 if not c or not def then return end
 for k,v in pairs(def) do c[k]=v end
 self:Refresh()
end
-- Display read-only combat payloads without converting/inspecting secret values.
function manager:ShowText(id,value,critical)
 if not config or not self:IsEnabled(id) or not root[id] then return false end
 local frame=root[id]
 local label=table.remove(textPool)
 if not label then label=frame:CreateFontString(nil,'OVERLAY') end
 label:SetParent(frame)
 label:ClearAllPoints()
 local item
 for _,def in ipairs(definitions) do if def.key==id then item=def;break end end
 if not item then return false end
 label:SetFont('Fonts\\ARIALN.TTF',critical and 28 or 22,'OUTLINE')
 label:SetTextColor(item.color[1],item.color[2],item.color[3])
 local ok=pcall(label.SetText,label,value)
 if not ok then label:Hide();return false end
 local dx=math.random(-24,24)
 label:SetPoint('CENTER',frame,'CENTER',dx,0)
 label:SetAlpha(1);label:Show()
 animations[#animations+1]={fs=label,at=0,parent=frame,x=dx}
 -- Unhide the host frame only for the numeric text; editor graphics stay invisible.
 frame:Show()
 return true
end
local ticker=CreateFrame('Frame')
ticker:SetScript('OnUpdate',function(_,elapsed)
 for i=#animations,1,-1 do
  local a=animations[i];a.at=a.at+elapsed
  if a.at>=1.15 then
   a.fs:Hide();a.fs:SetParent(UIParent)
   textPool[#textPool+1]=a.fs
   table.remove(animations,i)
  else
   local p=a.at/1.15
   a.fs:ClearAllPoints()
   a.fs:SetPoint('CENTER',a.parent,'CENTER',a.x,12+68*p)
   a.fs:SetAlpha(p<.62 and 1 or (1-p)/.38)
  end
 end
 if not editing then
  for _,f in pairs(root) do
   local needed=false
   for _,a in ipairs(animations) do if a.parent==f then needed=true;break end end
   if not needed then f:Hide() end
  end
 end
end)

function manager:BuildOptions(pane)
 if not pane or rows._ready then return end
 rows._ready=true
 local title=text(pane,'FRAME  /  FLOATING COMBAT TEXT ANCHORS',19,1,.75,.47)
 title:SetPoint('TOPLEFT',pane,'TOPLEFT',216,-181)
 local detail=text(pane,'Select a frame, unlock it and drag its on-screen outline.',12,.65,.70,.77)
 detail:SetPoint('TOPLEFT',pane,'TOPLEFT',218,-212)
 for i,def in ipairs(definitions) do
  local y=-237-(i-1)*47
  local row=button(pane,def.name,242,36,function()
   selected=def.key;if refresh then refresh() end
  end)
  row:SetPoint('TOPLEFT',pane,'TOPLEFT',219,y)
  row.label:ClearAllPoints();row.label:SetPoint('LEFT',row,'LEFT',8,0)
  local show=button(pane,'OFF',66,34,function()
   local c=manager:Setting(def.key)
   if c then c.enabled=not c.enabled;manager:Refresh() end
  end)
  show:SetPoint('LEFT',row,'RIGHT',5,0)
  local lock=button(pane,'LOCK',80,34,function()
   local c=manager:Setting(def.key)
   if c then c.locked=not c.locked;manager:Refresh() end
  end)
  lock:SetPoint('LEFT',show,'RIGHT',5,0)
  local reset=button(pane,'RESET',69,34,function() manager:Reset(def.key) end)
  reset:SetPoint('LEFT',lock,'RIGHT',5,0)
  rows[def.key]={select=row,show=show,lock=lock,reset=reset}
 end
 local selectedText=text(pane,'SELECTED: DAMAGE DEAL FRAME',13,1,.72,.42)
 selectedText:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-491)
 local labels={}
 local controls={}
 local numbers={}
 for i,entry in ipairs({{'x','Horizontal X',-520,-750,750},{'y','Vertical Y',-553,-550,550},{'scale','Scale',-586,.5,2}}) do
  local key,heading,y,min,max=entry[1],entry[2],entry[3],entry[4],entry[5]
  labels[key]=text(pane,heading,12);labels[key]:SetPoint('TOPLEFT',pane,'TOPLEFT',220,y)
  numbers[key]=text(pane,'',12,1,.75,.47)
  numbers[key]:SetPoint('TOPRIGHT',pane,'TOPRIGHT',-39,y)
  local bar=CreateFrame('Slider',nil,pane)
  bar:SetOrientation('HORIZONTAL');bar:SetSize(230,15)
  bar:SetPoint('TOPLEFT',pane,'TOPLEFT',385,y-2)
  bar:SetPoint('TOPRIGHT',pane,'TOPRIGHT',-110,y-2)
  bar:SetMinMaxValues(min,max)
  bar:SetValueStep(key=='scale' and .05 or 1)
  if bar.SetObeyStepOnDrag then bar:SetObeyStepOnDrag(true) end
  bar:SetThumbTexture('Interface\\Buttons\\UI-SliderBar-Button-Horizontal')
  bar:SetScript('OnValueChanged',function(_,value)
   if rows._updating then return end
   local c=manager:Setting(selected)
   if not c then return end
   local rounded=key=='scale' and math.floor(value*20+.5)/20 or math.floor(value+.5)
   c[key]=rounded
   manager:Refresh()
  end)
  controls[key]=bar
 end
 refresh=function()
  if not config then return end
  rows._updating=true
  for _,def in ipairs(definitions) do
   local widgets=rows[def.key];local c=manager:Setting(def.key)
   widgets.show.label:SetText(c.enabled and 'ON' or 'OFF')
   widgets.lock.label:SetText(c.locked and 'LOCKED' or 'MOVE')
   widgets.select.label:SetText((selected==def.key and '> ' or '  ')..def.name)
  end
  local c=manager:Setting(selected)
  if c then
   for _,def in ipairs(definitions) do
    if def.key==selected then selectedText:SetText('SELECTED: '..def.name) end
   end
   for k,slider in pairs(controls) do
    slider:SetValue(c[k]);numbers[k]:SetText(k=='scale' and string.format('%.2fx',c[k]) or tostring(c[k]))
   end
  end
  rows._updating=false
 end
 local hint=text(pane,'Show/Off mirrors events to the frame. Existing nameplate text is preserved.',11,.65,.69,.74)
 hint:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-636)
 local all=button(pane,'RESET ALL FRAMES',166,28,function()
  for _,def in ipairs(definitions) do manager:Reset(def.key) end
 end)
 all:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-662)
 local unlock=button(pane,'UNLOCK ALL',150,28,function()
  for _,def in ipairs(definitions) do local c=manager:Setting(def.key);c.locked=false end
  manager:Refresh()
 end)
 unlock:SetPoint('LEFT',all,'RIGHT',12,0)
 self:Refresh()
end
