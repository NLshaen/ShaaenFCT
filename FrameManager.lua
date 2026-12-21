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
local root, config, editing, guidesVisible, selected = {}, nil, false, true, 'damageDeal'
local refresh, rows = nil, {}
local animations, textPool = {}, {}
-- Core.lua also animates healing directly inside a movable channel anchor.
-- Keep the anchor visible until Core has finished its own animation.
local externalUntil = {}
local defaults = {}
local function copyColor(c)
 return {c[1],c[2],c[3]}
end
local function defaultStyle(item)
 -- Keep the previous global font size when a channel first gains its own setting.
 local inheritedSize=config and tonumber(config.size) or 27
 inheritedSize=math.floor(math.max(18,math.min(100,inheritedSize))+.5)
 return {
  opacity=1, fontShadow=false, fontOpacity=1, fontTextSize=inheritedSize,
  width=205, height=44, backgroundEnabled=false, borderEnabled=true,
  textColor=copyColor(item.color),
  -- The nameplate Damage Deal channel has separate normal/critical colors.
  -- Other channels use the single textColor option.
  normalDamageColor=item.key=='damageDeal' and copyColor(item.color) or nil,
  criticalDamageColor=item.key=='damageDeal' and {1,1,0} or nil,
  viewXPText=item.key=='extra' and true or nil,
  viewMoneyText=item.key=='extra' and true or nil,
  viewReputationText=item.key=='extra' and true or nil,
  viewCombatText=item.key=='extra' and true or nil,
 }
end
for _,item in ipairs(definitions) do
 defaults[item.key] = {x=item.x,y=item.y,scale=1,enabled=true,locked=true}
end
function manager:Definitions() return definitions end
function manager:SelectedId() return selected end
function manager:AreGuidesVisible() return guidesVisible end
function manager:SetGuideVisible(value)
 guidesVisible=value==true
 self:Refresh()
end
function manager:Select(id)
 if not defaults[id] then return end
 selected=id
 if refresh then refresh() end
 if self._refreshStyleOptions then self._refreshStyleOptions() end
 if self._refreshGlobalOptions then self._refreshGlobalOptions() end
 if self._updateFrameScroll then self._updateFrameScroll(true) end
end
function manager:FontFor(name)
 local media=_G.shaaenFCTMedia
 if media and type(media.Fetch)=='function' then
  local ok,path=pcall(media.Fetch,media,'font',name,true)
  if ok and type(path)=='string' and path~='' then return path end
 end
 return 'Fonts\\ARIALN.TTF'
end
function manager:AvailableFonts()
 local media=_G.shaaenFCTMedia
 local names={'Arial Narrow'}
 if media and type(media.List)=='function' then
  local ok,result=pcall(media.List,media,'font')
  if ok and type(result)=='table' then names=result end
 end
 local found=false
 for _,name in ipairs(names) do if name=='Arial Narrow' then found=true;break end end
 if not found then names[#names+1]='Arial Narrow' end
 table.sort(names)
 return names
end

-- Shared Settings > Fonts values apply to every FRAME text channel.
-- Critical text uses the same critical font and critical scale as Core.lua.
-- This code only processes configuration values, never protected combat amounts.
function manager:CombatTypography(critical,motionScale,id)
 local cfg=config or {}
 local selected=critical and cfg.critFont or cfg.font
 if type(selected)~='string' or selected=='' then selected='Arial Narrow' end
 local base=type(cfg.size)=='number' and cfg.size or 27
 local channel=id and self:Setting(id)
 if channel and type(channel.style)=='table'
     and type(channel.style.fontTextSize)=='number' then
  base=channel.style.fontTextSize
 end
 local critScale=type(cfg.critScale)=='number' and cfg.critScale or 1.5
 local multiplier=type(motionScale)=='number' and motionScale or 1
 local scale=critical and critScale or 1
 local size=math.max(5,math.floor(base*scale*multiplier+.5))
 local outline=cfg.outline~=false
 if channel and type(channel.style)=='table'
    and type(channel.style.fontOutline)=='boolean' then
  outline=channel.style.fontOutline
 end
 return self:FontFor(selected),size,outline and 'OUTLINE' or ''
end
function manager:OutlineEnabled(id)
 local _,_,outline=self:CombatTypography(false,nil,id)
 return outline=='OUTLINE'
end
function manager:ApplyFontShadow(fs,id)
 if not fs then return end
 local c=id and self:Setting(id)
 local enabled=c and c.style and c.style.fontShadow==true
 if fs.SetShadowColor then fs:SetShadowColor(0,0,0,enabled and .9 or 0) end
 if fs.SetShadowOffset then fs:SetShadowOffset(enabled and 1 or 0,enabled and -1 or 0) end
end
function manager:FontOpacity(id)
 local c=id and self:Setting(id)
 return (c and c.style and c.style.fontOpacity) or 1
end
function manager:TextAlpha(id)
 local c=id and self:Setting(id)
 return ((c and c.style and c.style.opacity) or 1)*self:FontOpacity(id)
end
function manager:ApplyCombatFont(fs,critical,motionScale,id)
 local path,size,outline=self:CombatTypography(critical,motionScale,id)
 local ok,result=pcall(fs.SetFont,fs,path,size,outline)
 if not ok or result==false then
  pcall(fs.SetFont,fs,'Fonts\\ARIALN.TTF',size,outline)
 end
 self:ApplyFontShadow(fs,id)
 return size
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
 fs:SetFont('Fonts\\ARIALN.TTF',size or 12,
  type(_G.shaaenFCTDB)=='table' and _G.shaaenFCTDB.outline and 'OUTLINE' or '')
 fs:SetText(contents)
 fs:SetTextColor(r or .95,g or .96,b or .98)
 return fs
end
local function button(parent,label,width,height,fn,selected)
 local b=CreateFrame('Button',nil,parent)
 b:SetSize(width,height)
 local bg=b:CreateTexture(nil,'BACKGROUND');bg:SetAllPoints()
 tint(bg,.17,.19,.23,.96)
 local title=text(b,label,11)
 title:SetPoint('CENTER')
 b:SetScript('OnClick',fn)
 b:SetScript('OnEnter',function() tint(bg,.26,.23,.21,1) end)
 b:SetScript('OnLeave',function() tint(bg,.17,.19,.23,.96) end)
 b.label=title;b._bg=bg
 if manager.StyleButton then manager:StyleButton(b,title,selected) end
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
  -- Existing installations inherit the global animation until explicitly set.
  if old.animationPreset~='arc' and old.animationPreset~='popup'
     and old.animationPreset~='float' and old.animationPreset~='bounce'
     and old.animationPreset~='pow' then old.animationPreset='global' end
  if item.key=='damageDeal' then
   -- The damage channel moves with the target nameplate. These are relative
   -- offsets; its editor proxy retains its independent screen coordinates.
   old.nameplateX=limit(old.nameplateX,-250,250,0)
   old.nameplateY=limit(old.nameplateY,-250,250,0)
  end
  if type(old.enabled)~='boolean' then old.enabled=def.enabled end
  if type(old.locked)~='boolean' then old.locked=true end
  local template=defaultStyle(item)
  local style=type(old.style)=='table' and old.style or {}
  local priorTextColor=type(style.textColor)=='table' and copyColor(style.textColor) or nil
  -- Typography belongs exclusively to Settings > Fonts. Discard obsolete
  -- per-frame saved values so they cannot silently override global changes.
  -- Legacy font choices stay global; a per-frame outline override is optional.
  style.font=nil;style.fontSize=nil
  -- Old style.outline was intentionally ignored (shared Fonts); do not
  -- revive that obsolete field as an override during migration.
  style.outline=nil
  if type(style.fontOutline)~='boolean' then style.fontOutline=nil end
  if type(style.fontShadow)~='boolean' then style.fontShadow=false end
  style.fontOpacity=math.floor(limit(style.fontOpacity,.30,1,1)*100+.5)/100
  style.fontTextSize=math.floor(limit(style.fontTextSize,18,100,template.fontTextSize)+.5)
  style.opacity=limit(style.opacity,.30,1,template.opacity)
  style.width=limit(style.width,100,460,template.width)
  style.height=limit(style.height,28,180,template.height)
  for _,k in ipairs({'backgroundEnabled','borderEnabled'}) do
   if type(style[k])~='boolean' then style[k]=template[k] end
  end
  -- Border guide colors use the built-in per-channel tint, not an editable
  -- style field; discard obsolete saved border color overrides.
  style.borderColor=nil
  for _,k in ipairs({'textColor'}) do
   local saved=style[k]
   if type(saved)~='table' then saved={} end
   style[k]={
    limit(saved[1],0,1,template[k][1]),
    limit(saved[2],0,1,template[k][2]),
    limit(saved[3],0,1,template[k][3]),
   }
  end
  if item.key=='damageDeal' then
   -- Migrate existing profiles without discarding their old chosen color.
   for _,key in ipairs({'normalDamageColor','criticalDamageColor'}) do
    local saved=type(style[key])=='table' and style[key] or priorTextColor or template[key]
    -- Upgrade the exact former default yellow to Blizzard's clear #FFFF00.
    -- Never replace a genuinely customized RGB critical color.
    if key=='criticalDamageColor' and type(saved)=='table'
       and math.abs((saved[1] or 0)-1)<.001
       and math.abs((saved[2] or 0)-.86)<.001
       and math.abs((saved[3] or 0)-.12)<.001 then
     saved=template[key]
    end
    style[key]={
     limit(saved[1],0,1,template[key][1]),
     limit(saved[2],0,1,template[key][2]),
     limit(saved[3],0,1,template[key][3]),
    }
   end
  else
   style.normalDamageColor=nil;style.criticalDamageColor=nil
  end
  -- EXTRA is the only channel that accepts independent XP/Money/Reputation
  -- visibility switches. Unset/legacy values stay ON for compatibility.
  for _,key in ipairs({'viewXPText','viewMoneyText','viewReputationText','viewCombatText'}) do
   if item.key=='extra' then
    if type(style[key])~='boolean' then style[key]=true end
   else style[key]=nil end
  end
  old.style=style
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
-- Only reads SavedVariables; it never inspects or decodes secret combat
-- event payloads. Disabled switches suppress their matching EXTRA events.
function manager:IsExtraVisible(kind)
 local c=self:Setting('extra')
 if not c or type(c.style)~='table' then return true end
 local key=kind=='xp' and 'viewXPText'
       or kind=='money' and 'viewMoneyText'
       or kind=='reputation' and 'viewReputationText'
       or kind=='combat' and 'viewCombatText'
 return not key or c.style[key]~=false
end
function manager:NameplateOffsets()
 local c=self:Setting('damageDeal')
 if not c or not c.enabled then return 0,0 end
 return c.nameplateX or 0,c.nameplateY or 0
end
-- Only style values are read here. Combat amounts, which may be protected on
-- WoW Forever, never participate in arithmetic or string concatenation.
function manager:StyleCombatText(fs,id,critical,motionScale)
 local c=self:Setting(id)
 if not c or not c.enabled or not fs then return false end
 local style=c.style
 self:ApplyCombatFont(fs,critical,motionScale,id)
 local color=style.textColor
 if id=='damageDeal' then
  color=critical and style.criticalDamageColor or style.normalDamageColor
  if type(color)~='table' then color=style.textColor end
 end
 fs:SetTextColor(color[1],color[2],color[3])
 return self:TextAlpha(id)
end
function manager:Anchor(id,duration)
 if not self:IsEnabled(id) then return nil end
 local f=root[id]
 if not f then return nil end
 -- Remember an externally animated FontString, even when FRAME is closed.
 local now=type(GetTime)=='function' and GetTime() or 0
 externalUntil[id]=math.max(externalUntil[id] or 0,now+(duration or 3))
 f:Show()
 return f
end
function manager:KeepVisible(id,duration)
 return self:Anchor(id,duration)
end
local function positionFrame(f,c)
 f:ClearAllPoints();f:SetPoint('CENTER',UIParent,'CENTER',c.x,c.y)
 f:SetScale(c.scale)
end
local function makeFrame(item)
 local f=CreateFrame('Frame','ShaaenFCTAnchor_'..item.key,UIParent)
 f:SetSize(205,44)
 f._shaaenAnchor=true
 f:SetFrameStrata('MEDIUM')
 f:SetFrameLevel(170)
 f:SetMovable(true);f:EnableMouse(false);f:RegisterForDrag('LeftButton')
 if f.SetClampedToScreen then f:SetClampedToScreen(true) end
 local shade=f:CreateTexture(nil,'BACKGROUND');shade:SetAllPoints()
 tint(shade,.08,.10,.14,.78)
 local border={}
 for _,side in ipairs({'TOP','BOTTOM','LEFT','RIGHT'}) do
  local edge=f:CreateTexture(nil,'ARTWORK')
  if side=='TOP' then edge:SetPoint('TOPLEFT');edge:SetPoint('TOPRIGHT');edge:SetHeight(2)
  elseif side=='BOTTOM' then edge:SetPoint('BOTTOMLEFT');edge:SetPoint('BOTTOMRIGHT');edge:SetHeight(2)
  elseif side=='LEFT' then edge:SetPoint('TOPLEFT');edge:SetPoint('BOTTOMLEFT');edge:SetWidth(2)
  else edge:SetPoint('TOPRIGHT');edge:SetPoint('BOTTOMRIGHT');edge:SetWidth(2) end
  tint(edge,item.color[1],item.color[2],item.color[3],1)
  border[#border+1]=edge
 end
 local title=text(f,item.name,12,item.color[1],item.color[2],item.color[3])
 title:SetPoint('CENTER')
 f._background=shade;f._border=border;f._label=title;f._shaaenChannel=item.key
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
   local newX=limit(math.floor((x-px)+.5),-1500,1500,0)
   local newY=limit(math.floor((y-py)+.5),-1000,1000,0)
   if item.key=='damageDeal' then
    -- Dragging the editor proxy adjusts the in-combat nameplate offset too.
    c.nameplateX=limit((c.nameplateX or 0)+(newX-c.x),-250,250,0)
    c.nameplateY=limit((c.nameplateY or 0)+(newY-c.y),-250,250,0)
   end
   c.x=newX;c.y=newY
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
  local st=c.style
  f:SetSize(st.width,st.height)
  positionFrame(f,c)
  local showGuides=editing and guidesVisible
  f:EnableMouse(showGuides and not c.locked)
  -- The five frames are positioning anchors, NOT visible gameplay panels.
  -- Only the explicit FRAME editor reveals their guides. Normal combat always
  -- displays text alone, even when a saved preview background/border is ON.
  f._background:SetAlpha(showGuides and (st.backgroundEnabled and st.opacity*.88 or st.opacity*.24) or 0)
  for _,edge in ipairs(f._border) do
   tint(edge,item.color[1],item.color[2],item.color[3],1)
   edge:SetAlpha(showGuides and st.borderEnabled and st.opacity or 0)
  end
  local labelColor=(item.key=='damageDeal' and st.normalDamageColor) or st.textColor
  f._label:SetTextColor(labelColor[1],labelColor[2],labelColor[3])
  local path,_,outline=self:CombatTypography(false,nil,item.key)
  local good=pcall(f._label.SetFont,f._label,path,12,outline)
  if not good then f._label:SetFont('Fonts\\ARIALN.TTF',12,outline) end
  self:ApplyFontShadow(f._label,item.key)
  f._label:SetAlpha(showGuides and self:TextAlpha(item.key) or 0)
  local now=type(GetTime)=='function' and GetTime() or 0
  local active=(externalUntil[item.key] or 0)>now
  for _,a in ipairs(animations) do
   if a.parent==f then
    active=true
    local fs=a.fs
    self:ApplyCombatFont(fs,a.critical,nil,item.key)
    local animatedColor=(item.key=='damageDeal'
       and (a.critical and st.criticalDamageColor or st.normalDamageColor)) or st.textColor
    fs:SetTextColor(animatedColor[1],animatedColor[2],animatedColor[3])
    if a.sign then
     self:ApplyCombatFont(a.sign,a.critical,nil,item.key)
     a.sign:SetTextColor(st.textColor[1],st.textColor[2],st.textColor[3])
    end
    if a.suffix then
     self:ApplyCombatFont(a.suffix,a.critical,nil,item.key)
     a.suffix:SetTextColor(st.textColor[1],st.textColor[2],st.textColor[3])
    end
   end
  end
  if showGuides or active then f:Show() else f:Hide() end
 end
 if refresh then refresh() end
 if self._refreshStyleOptions then self._refreshStyleOptions() end
 if self.ApplyFrameTheme then self:ApplyFrameTheme() end
end
function manager:SetEditMode(show)
 -- Reopening the ANCHORS editor starts with guides enabled so they can be
 -- found on screen; CHECK FRAME can temporarily hide them while inspecting.
 if show==true and not editing then guidesVisible=true end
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
function manager:ResetStyle(id)
 local c=self:Setting(id)
 if not c then return end
 for _,item in ipairs(definitions) do
  if item.key==id then c.style=defaultStyle(item);break end
 end
 self:Refresh()
end
function manager:CopyStyleToAll(id)
 local from=self:Setting(id)
 if not from then return end
 local snapshot={}
 for k,v in pairs(from.style) do
  snapshot[k]=type(v)=='table' and copyColor(v) or v
 end
 for _,item in ipairs(definitions) do
  local dest=self:Setting(item.key)
  if dest then
   dest.style={}
   for k,v in pairs(snapshot) do
    if item.key=='damageDeal' or (k~='normalDamageColor' and k~='criticalDamageColor') then
     dest.style[k]=type(v)=='table' and copyColor(v) or v
    end
   end
   if item.key=='damageDeal' then
    -- Copy from another channel: its text color becomes both damage colors.
    if not dest.style.normalDamageColor then dest.style.normalDamageColor=copyColor(snapshot.textColor) end
    if not dest.style.criticalDamageColor then dest.style.criticalDamageColor=copyColor(snapshot.textColor) end
   elseif id=='damageDeal' then
    -- For other channels the Damage Deal normal color is the shared text color.
    dest.style.textColor=copyColor(snapshot.normalDamageColor or snapshot.textColor)
   end
  end
 end
 self:Refresh()
end
-- Display read-only combat payloads without converting/inspecting secret values.
function manager:ShowText(id,value,critical,preview)
 if not config or (not preview and not self:IsEnabled(id)) or not root[id] then return false end
 local frame=root[id]
 local label=table.remove(textPool)
 if not label then label=frame:CreateFontString(nil,'OVERLAY') end
 label:SetParent(frame)
 label:ClearAllPoints()
 local item
 for _,def in ipairs(definitions) do if def.key==id then item=def;break end end
 if not item then return false end
 local style=self:Setting(id).style
 self:ApplyCombatFont(label,critical,nil,id)
 local color=(id=='damageDeal'
    and (critical and style.criticalDamageColor or style.normalDamageColor)) or style.textColor
 label:SetTextColor(color[1],color[2],color[3])
  -- One secure conditional line, not three separate FontStrings: Blizzard
  -- hides the *entire* '-N HP' text when a secret WOUND amount is zero.
  -- This avoids displaying a floating '-' or 'HP' without its number.
  local ok,visible
  local guard=_G.ShaaenFCTZeroGuard
  if guard and (id=='damageReceived' or id=='damageDeal') then
   ok,visible=guard:WriteDamage(label,value,id=='damageReceived' and '-' or '',
      id=='damageReceived' and ' HP' or '')
  else
   ok=pcall(label.SetText,label,value);visible=ok
  end
  if not ok or not visible then
   label:Hide();label:SetParent(UIParent);textPool[#textPool+1]=label
   return false
  end
  local motion=self.BuildMotion and self:BuildMotion(id,critical)
  local lifetime=motion and motion.duration or 1.15
  local _,size=self:CombatTypography(critical,nil,id)
  local scatter=_G.ShaaenFCTMotionScatter
  local preset=motion and motion.mode or (self.AnimationPreset and self:AnimationPreset(id)) or 'arc'
  local intensity=scatter and scatter:Intensity(config,preset) or 0
  local spread=scatter and scatter:Reserve(frame,size,lifetime,intensity)
  -- Zero Spread means no random offset, including on independent FRAME anchors.
  local dx,dy=0,0
  if spread then dx,dy=spread.x,spread.y end
  -- Start at the same origin as MotionAt(p=0); do not jump on the next tick.
  local sx,sy=0,motion and motion.start or 0
  if motion and self.MotionAt then sx,sy=self:MotionAt(motion,0) end
  label:SetPoint('CENTER',frame,'CENTER',dx+sx,dy+sy)
  label:SetAlpha(self:TextAlpha(id));label:Show()
  animations[#animations+1]={fs=label,at=0,parent=frame,x=dx,y=dy,id=id,critical=critical,
   scatter=spread,motion=motion,duration=lifetime*(spread and spread.speed or 1),lastScale=1}
 -- Parent anchor must be shown to render its children, but has no visible skin.
 frame:Show()
 return true
end
local ticker=CreateFrame('Frame')
ticker:SetScript('OnUpdate',function(_,elapsed)
 for i=#animations,1,-1 do
  local a=animations[i];a.at=a.at+elapsed
  if a.at>=a.duration then
   a.fs:Hide();a.fs:ClearAllPoints();a.fs:SetParent(UIParent)
   textPool[#textPool+1]=a.fs
   table.remove(animations,i)
  else
   local p=a.at/a.duration
   local x,y,scale=0,12+68*p,1
   if a.motion and manager.MotionAt then x,y,scale=manager:MotionAt(a.motion,p) end
   if a.scatter and _G.ShaaenFCTMotionScatter then
    local sx,sy=_G.ShaaenFCTMotionScatter:Motion(a.scatter,p)
    x=x+sx;y=y+sy
   end
   if math.abs((scale or 1)-(a.lastScale or 1))>=.035 then
    manager:ApplyCombatFont(a.fs,a.critical,scale,a.id)
    a.lastScale=scale
   end
   a.fs:ClearAllPoints()
   a.fs:SetPoint('CENTER',a.parent,'CENTER',a.x+x,(a.y or 0)+y)
   local c=manager:Setting(a.id)
   local opacity=manager:TextAlpha(a.id)
   local fade=(a.motion and a.motion.fade or 62)/100
   local alpha=(p<=fade and 1 or math.max(0,(1-p)/math.max(.01,1-fade)))*opacity
   a.fs:SetAlpha(alpha)
  end
 end
 if not editing then
  for _,f in pairs(root) do
   local needed=false
   for _,a in ipairs(animations) do if a.parent==f then needed=true;break end end
   local id=f._shaaenChannel
   local now=type(GetTime)=='function' and GetTime() or 0
   if not needed and not (id and (externalUntil[id] or 0)>now) then f:Hide() end
  end
 end
end)

function manager:BuildOptions(pane)
 if not pane or rows._ready then return end
 rows._ready=true
 local outer=pane
 -- Match the header hierarchy/geometry of Settings > General, Style and Fonts.
 local title=text(outer,'Frame',24,.98,.98,.99)
 title:SetPoint('TOPLEFT',outer,'TOPLEFT',215,-134)
 if self.StyleText then self:StyleText(title,'title',24) end
 local subtitle=text(outer,'Manage combat-text anchors, styles and presets',12,.61,.66,.72)
 subtitle:SetPoint('TOPLEFT',outer,'TOPLEFT',215,-169)
 if self.StyleText then self:StyleText(subtitle,'muted',12) end
 local headerRule=outer:CreateTexture(nil,'ARTWORK')
 headerRule:SetPoint('TOPLEFT',outer,'TOPLEFT',215,-192)
 headerRule:SetPoint('TOPRIGHT',outer,'TOPRIGHT',-35,-192)
 headerRule:SetHeight(1)
 if self.StyleSlider then self:StyleSlider(headerRule,false) end
 local accentRule=outer:CreateTexture(nil,'OVERLAY')
 accentRule:SetPoint('TOPLEFT',outer,'TOPLEFT',215,-192)
 accentRule:SetSize(60,2)
 if self.StyleSlider then self:StyleSlider(accentRule,true) end
 -- Keep the FRAME content inside a real ScrollFrame. The 70px bottom
 -- inset is reserved for Core.lua's persistent Reload UI / Close footer.
 -- Header and ANCHORS / STYLE / GLOBAL tabs remain outside the scroll region.
 local scrollTop,scrollBottom=260,70
 local viewport=CreateFrame('ScrollFrame',nil,outer)
 viewport:SetPoint('TOPLEFT',outer,'TOPLEFT',0,-scrollTop)
 viewport:SetPoint('BOTTOMRIGHT',outer,'BOTTOMRIGHT',0,scrollBottom)
 viewport:EnableMouseWheel(true)
 if viewport.SetClipsChildren then viewport:SetClipsChildren(true) end
 local scrollChild=CreateFrame('Frame',nil,viewport)
 scrollChild:SetSize(755,480)
 viewport:SetScrollChild(scrollChild)
 -- Existing controls use window-relative negative Y positions. The content
 -- canvas starts 260px above the viewport, retaining all saved UI geometry
 -- without changing the editor controls or their live preview anchors.
 local canvas=CreateFrame('Frame',nil,scrollChild)
 canvas:SetPoint('TOPLEFT',scrollChild,'TOPLEFT',0,scrollTop)
 canvas:SetSize(755,760)
 local anchors=CreateFrame('Frame',nil,canvas)
 anchors:SetAllPoints(canvas)
 local frameLayoutRows={}
 local frameTabButtons={}
 pane=anchors
 local anchorsHeading=text(pane,'FRAME ANCHORS  /  SELECT A CHANNEL',13,1,.70,.40)
 if self.StyleText then self:StyleText(anchorsHeading,'accent',13) end
 anchorsHeading:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-270)
 for i,def in ipairs(definitions) do
  local y=-304-(i-1)*45
  local row=button(pane,def.name,242,36,function()
   manager:Select(def.key)
  end,function() return selected==def.key end)
  row:SetPoint('TOPLEFT',pane,'TOPLEFT',219,y)
  row.label:ClearAllPoints();row.label:SetPoint('LEFT',row,'LEFT',8,0)
  local show=button(pane,'OFF',66,34,function()
   local c=manager:Setting(def.key)
   if c then c.enabled=not c.enabled;manager:Refresh() end
  end,function() local c=manager:Setting(def.key);return c and c.enabled==true end)
  show:SetPoint('LEFT',row,'RIGHT',5,0)
  if manager.StyleFrameToggle then manager:StyleFrameToggle(show,function()
   local c=manager:Setting(def.key);return c and c.enabled==true
  end,true) end
  local lock=button(pane,'LOCK',80,34,function()
   local c=manager:Setting(def.key)
   if c then c.locked=not c.locked;manager:Refresh() end
  end,function() local c=manager:Setting(def.key);return c and c.locked==false end)
  lock:SetPoint('LEFT',show,'RIGHT',5,0)
  local reset=button(pane,'RESET',69,34,function() manager:Reset(def.key) end)
  reset:SetPoint('LEFT',lock,'RIGHT',5,0)
  rows[def.key]={select=row,show=show,lock=lock,reset=reset}
  frameLayoutRows[i]=row
 end
 local selectedText=text(pane,'SELECTED: DAMAGE DEAL FRAME',13,1,.72,.42)
 if self.StyleText then self:StyleText(selectedText,'accent',13) end
 selectedText:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-539)
 local labels={}
 local controls={}
 local numbers={}
 for i,entry in ipairs({{'x','Horizontal X',-567,-750,750},{'y','Vertical Y',-600,-550,550},{'scale','Scale',-633,.5,2}}) do
  local key,heading,y,min,max=entry[1],entry[2],entry[3],entry[4],entry[5]
  labels[key]=text(pane,heading,12)
  if self.StyleText then self:StyleText(labels[key],'normal',12) end
  labels[key]:SetPoint('TOPLEFT',pane,'TOPLEFT',220,y)
  numbers[key]=text(pane,'',12,1,.75,.47)
  if self.StyleText then self:StyleText(numbers[key],'accent',12) end
  numbers[key]:SetPoint('TOPRIGHT',pane,'TOPRIGHT',-39,y)
  local bar=CreateFrame('Slider',nil,pane)
  bar:SetOrientation('HORIZONTAL');bar:SetSize(230,15)
  bar:SetPoint('TOPLEFT',pane,'TOPLEFT',385,y-2)
  bar:SetPoint('TOPRIGHT',pane,'TOPRIGHT',-110,y-2)
  bar:SetMinMaxValues(min,max)
  bar:SetValueStep(key=='scale' and .05 or 1)
  if bar.SetObeyStepOnDrag then bar:SetObeyStepOnDrag(true) end
  bar:SetThumbTexture('Interface\\Buttons\\UI-SliderBar-Button-Horizontal')
  local track=bar:CreateTexture(nil,'BACKGROUND')
  track:SetPoint('LEFT',bar,'LEFT');track:SetPoint('RIGHT',bar,'RIGHT')
  track:SetHeight(4)
  if manager.StyleSlider then manager:StyleSlider(track,true,bar) end
  bar:SetScript('OnValueChanged',function(_,value)
   if rows._updating then return end
   local c=manager:Setting(selected)
   if not c then return end
   local rounded=key=='scale' and math.floor(value*20+.5)/20 or math.floor(value+.5)
   if selected=='damageDeal' and (key=='x' or key=='y') then
    c[key=='x' and 'nameplateX' or 'nameplateY']=rounded
   else c[key]=rounded end
   manager:Refresh()
  end)
  controls[key]=bar
 end
 refresh=function()
  if not config then return end
  rows._updating=true
  for _,def in ipairs(definitions) do
   local widgets=rows[def.key];local c=manager:Setting(def.key)
   if widgets.show.RefreshSwitch then widgets.show:RefreshSwitch()
   else widgets.show.label:SetText(c.enabled and 'ON' or 'OFF') end
   widgets.lock.label:SetText(c.locked and 'LOCKED' or 'MOVE')
   widgets.select.label:SetText((selected==def.key and '> ' or '  ')..def.name)
  end
  local c=manager:Setting(selected)
  if c then
   for _,def in ipairs(definitions) do
    if def.key==selected then selectedText:SetText('SELECTED: '..def.name) end
   end
   labels.x:SetText(selected=='damageDeal' and 'Nameplate X' or 'Horizontal X')
   labels.y:SetText(selected=='damageDeal' and 'Nameplate Y' or 'Vertical Y')
   for k,slider in pairs(controls) do
    if k=='x' then slider:SetMinMaxValues(selected=='damageDeal' and -250 or -750,selected=='damageDeal' and 250 or 750) end
    if k=='y' then slider:SetMinMaxValues(selected=='damageDeal' and -250 or -550,selected=='damageDeal' and 250 or 550) end
    local v=(selected=='damageDeal' and (k=='x' or k=='y'))
      and c[k=='x' and 'nameplateX' or 'nameplateY'] or c[k]
    slider:SetValue(v);numbers[k]:SetText(k=='scale' and string.format('%.2fx',v) or tostring(v))
   end
  end
  if rows._guideToggle then
   if rows._guideToggle.RefreshSwitch then rows._guideToggle:RefreshSwitch()
   else rows._guideToggle.label:SetText(guidesVisible and 'CHECK FRAME: ON' or 'CHECK FRAME: OFF') end
  end
  rows._updating=false
  if manager.ApplyFrameTheme then manager:ApplyFrameTheme() end
 end
 -- CHECK FRAME is an inspection switch, placed BELOW the numeric X/Y/Scale
 -- values, never alongside or on top of the Scale slider. It affects only
 -- temporary editor guides, not frame size or combat text display.
 local check=button(pane,'CHECK FRAME: ON',178,26,function()
  manager:SetGuideVisible(not manager:AreGuidesVisible())
 end,function() return manager:AreGuidesVisible() end)
 check:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-664)
 if self.StyleFrameToggle then
  check.label:SetText('CHECK FRAME')
  self:StyleFrameToggle(check,function()return manager:AreGuidesVisible() end,false)
 end
 rows._guideToggle=check
 local hint=text(pane,'Guides only: damage X/Y = nameplate offsets.',11,.65,.69,.74)
 if self.StyleText then self:StyleText(hint,'muted',11) end
 hint:SetPoint('TOPLEFT',pane,'TOPLEFT',411,-670)
 if self.StyleSurface then self:StyleSurface(anchors,'sidebar',-257,40) end
 local all=button(pane,'RESET ALL FRAMES',166,28,function()
  for _,def in ipairs(definitions) do manager:Reset(def.key) end
 end)
 all:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-699)
 local unlock=button(pane,'UNLOCK ALL',150,28,function()
  for _,def in ipairs(definitions) do local c=manager:Setting(def.key);c.locked=false end
  manager:Refresh()
 end)
 unlock:SetPoint('LEFT',all,'RIGHT',12,0)
 local stylePane=CreateFrame('Frame',nil,canvas)
 stylePane:SetAllPoints(canvas);stylePane:Hide()
 local globalPane=CreateFrame('Frame',nil,canvas)
 globalPane:SetAllPoints(canvas);globalPane:Hide()
 if self.StyleSurface then
  self:StyleSurface(stylePane,'sidebar',-258,40)
  self:StyleSurface(globalPane,'sidebar',-258,40)
 end
 if self.BuildStyleOptions then self:BuildStyleOptions(stylePane) end
 if self.BuildGlobalOptions then self:BuildGlobalOptions(globalPane) end
 local tabs={anchors=anchors,style=stylePane,global=globalPane}
 local names={{'anchors','ANCHORS'},{'style','STYLE'},{'global','GLOBAL'}}
 local mode='anchors'
 -- Slim scrollbar stays outside the clipping region, clear of the menu and
 -- the bottom action bar. Mouse wheel also works over the content viewport.
 local scrollbar=CreateFrame('Slider',nil,outer)
 scrollbar:SetOrientation('VERTICAL')
 scrollbar:SetWidth(9)
 scrollbar:SetPoint('TOPRIGHT',outer,'TOPRIGHT',-17,-268)
 scrollbar:SetPoint('BOTTOMRIGHT',outer,'BOTTOMRIGHT',-17,78)
 scrollbar:SetMinMaxValues(0,1)
 scrollbar:SetValueStep(1)
 local rail=scrollbar:CreateTexture(nil,'BACKGROUND')
 rail:SetPoint('TOP',scrollbar,'TOP',0,0)
 rail:SetPoint('BOTTOM',scrollbar,'BOTTOM',0,0)
 rail:SetWidth(3)
 tint(rail,.24,.28,.33,.75)
 if self.StyleSlider then self:StyleSlider(rail,true) end
 scrollbar:SetThumbTexture('Interface\\Buttons\\UI-SliderBar-Button-Vertical')
 local thumb=scrollbar:GetThumbTexture()
 if thumb then thumb:SetSize(16,28) end
 if self.StyleScrollbarThumb then self:StyleScrollbarThumb(scrollbar) end
 local scrollLimit=0
 local function scrollTo(value)
  local number=type(value)=='number' and value or 0
  local position=math.max(0,math.min(scrollLimit,number))
  if viewport.SetVerticalScroll then viewport:SetVerticalScroll(position) end
  return position
 end
 scrollbar:SetScript('OnValueChanged',function(_,value) scrollTo(value) end)
 local function mouseWheel(_,delta)
  if scrollLimit>0 then
   local offset=viewport.GetVerticalScroll and viewport:GetVerticalScroll() or 0
   scrollbar:SetValue(math.max(0,math.min(scrollLimit,offset-(delta or 0)*36)))
  end
 end
 viewport:SetScript('OnMouseWheel',mouseWheel)
 -- Some WoW client versions dispatch the wheel to the deepest active child.
 -- Handle it on all three page canvases as well as the scroll viewport.
 for _,panel in pairs(tabs) do
  panel:EnableMouseWheel(true)
  panel:SetScript('OnMouseWheel',mouseWheel)
 end
 local function updateScroll(width,height,reset)
  width=math.max(755,type(width)=='number' and width or 755)
  height=math.max(760,type(height)=='number' and height or 760)
  canvas:SetSize(width,height)
  local extraH=height-760
  -- Last control's lowest edge, measured relative to the main window top.
  -- Allow 20px breathing room after it, including at the smallest window.
  local styleBottom=846+extraH*.46
  if selected=='extra' then
   -- Extra STYLE has three additional visibility switches below the ordinary
   -- fields. Keep them within the scroll range, away from Reload UI / Close.
   styleBottom=math.max(styleBottom,1000+extraH*.16)
  end
  local bottomEdge=(mode=='anchors' and 734+extraH*.30)
    or (mode=='style' and styleBottom)
    or (664+extraH*.36)
  local visible=math.max(100,height-scrollTop-scrollBottom)
  local total=math.max(visible,bottomEdge-scrollTop+20)
  scrollChild:SetSize(width,total)
  scrollLimit=math.max(0,total-visible)
  scrollbar:SetMinMaxValues(0,math.max(1,scrollLimit))
  if scrollLimit>.5 then scrollbar:Show() else scrollbar:Hide() end
  local old=not reset and viewport.GetVerticalScroll and viewport:GetVerticalScroll() or 0
  local position=scrollTo(old)
  scrollbar:SetValue(position)
 end
 self._updateFrameScroll=function(reset)
  updateScroll(outer:GetWidth(),outer:GetHeight(),reset)
 end
 self._frameOptionScroll={viewport=viewport,canvas=canvas,content=scrollChild,
  bar=scrollbar,range=function()return scrollLimit end,
  mode=function()return mode end,
  scrollTo=function(value)scrollbar:SetValue(value)end}
 for i,item in ipairs(names) do
  local b=button(outer,item[2],142,30,function()
   mode=item[1]
   for key,panel in pairs(tabs) do
    if key==mode then panel:Show() else panel:Hide() end
   end
   if self.ApplyFrameTheme then self:ApplyFrameTheme() end
   if self._refreshStyleOptions then self._refreshStyleOptions() end
   if self._refreshGlobalOptions then self._refreshGlobalOptions() end
   updateScroll(outer:GetWidth(),outer:GetHeight(),true)
  end,function() return mode==item[1] end)
  b:SetPoint('TOPLEFT',outer,'TOPLEFT',219+(i-1)*155,-221)
  frameTabButtons[i]=b
  if b.SetFrameLevel and outer.GetFrameLevel then b:SetFrameLevel(outer:GetFrameLevel()+32) end
 end
 -- Stretch every FRAME sub-tab and its anchor controls with the settings
 -- window.  Absolute base coordinates describe the minimum 755x760 layout;
 -- additional room is shared without placing controls over the bottom bar.
 self._relayoutAnchors=function(width,height)
  local extraW=math.max(0,(width or 755)-755)
  local extraH=math.max(0,(height or 760)-760)
  local rowStep=45+extraH*.075
  anchorsHeading:ClearAllPoints()
  anchorsHeading:SetPoint('TOPLEFT',anchors,'TOPLEFT',220,-270)
  for i,row in ipairs(frameLayoutRows) do
   row:ClearAllPoints()
   row:SetPoint('TOPLEFT',anchors,'TOPLEFT',219,-304-(i-1)*rowStep)
   row:SetWidth(242+extraW)
  end
  local shift=extraH*.30
  local function move(item,x,y)
   item:ClearAllPoints()
   item:SetPoint('TOPLEFT',anchors,'TOPLEFT',x,y-shift)
  end
  move(selectedText,220,-539)
  for _,entry in ipairs({{'x',-567},{'y',-600},{'scale',-633}}) do
   local key,y=entry[1],entry[2]
   move(labels[key],220,y)
   numbers[key]:ClearAllPoints()
   numbers[key]:SetPoint('TOPRIGHT',anchors,'TOPRIGHT',-39,y-shift)
   local bar=controls[key]
   bar:ClearAllPoints()
   bar:SetPoint('TOPLEFT',anchors,'TOPLEFT',385,y-2-shift)
   bar:SetPoint('TOPRIGHT',anchors,'TOPRIGHT',-110,y-2-shift)
  end
  move(check,220,-664)
  move(hint,411,-670)
  hint:SetWidth(math.max(180,295+extraW))
  move(all,220,-699)
  for i,b in ipairs(frameTabButtons) do
   local tabWidth=(500+extraW-24)/3
   b:ClearAllPoints()
   b:SetPoint('TOPLEFT',outer,'TOPLEFT',219+(i-1)*(tabWidth+12),-221)
   b:SetWidth(tabWidth)
  end
 end
 function self:RelayoutOptions(width,height)
  if self._relayoutAnchors then self._relayoutAnchors(width,height) end
  if self._relayoutStyleOptions then self._relayoutStyleOptions(width,height) end
  if self._relayoutGlobalOptions then self._relayoutGlobalOptions(width,height) end
  updateScroll(width,height,false)
 end
 -- Initialize scroll height before the first window resize.
 updateScroll(outer:GetWidth(),outer:GetHeight(),true)
 self:Refresh()
end
