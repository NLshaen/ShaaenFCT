-- ShaaenFCT | Bulk controls for the five configurable combat-text frames.
local manager=_G.ShaaenFCTFrameManager
if not manager then return end

local function tint(tx,r,g,b)
 if tx.SetColorTexture then tx:SetColorTexture(r,g,b,1)
 else tx:SetTexture('Interface\\Buttons\\WHITE8X8');tx:SetVertexColor(r,g,b,1) end
end
local function caption(parent,content,size,role)
 local fs=parent:CreateFontString(nil,'OVERLAY')
 fs:SetFont('Fonts\\ARIALN.TTF',size or 12,
  type(_G.shaaenFCTDB)=='table' and _G.shaaenFCTDB.outline and 'OUTLINE' or '')
 fs:SetText(content);fs:SetTextColor(.93,.93,.96)
 if manager.StyleText then manager:StyleText(fs,role or ((size or 12)>15 and 'title' or 'normal'),size or 12) end
 return fs
end
local function button(parent,name,x,y,w,h,callback,selected)
 local b=CreateFrame('Button',nil,parent)
 b:SetSize(w,h);b:SetPoint('TOPLEFT',parent,'TOPLEFT',x,y)
 local bg=b:CreateTexture(nil,'BACKGROUND');bg:SetAllPoints()
 tint(bg,.23,.21,.22)
 local label=caption(b,name,13);label:SetPoint('CENTER')
 b:SetScript('OnClick',callback)
 b:SetScript('OnEnter',function() tint(bg,.38,.25,.15) end)
 b:SetScript('OnLeave',function() tint(bg,.23,.21,.22) end)
 b._bg=bg;b._text=label
 if manager.StyleButton then manager:StyleButton(b,label,selected) end
 return b
end
function manager:ResetAllStyles()
 for _,def in ipairs(self:Definitions()) do self:ResetStyle(def.key) end
end
function manager:LockAll(value)
 for _,def in ipairs(self:Definitions()) do
  local c=self:Setting(def.key)
  if c then c.locked=value==true end
 end
 self:Refresh()
end
function manager:BuildGlobalOptions(pane)
 if not pane or pane._shaaenBuilt then return end
 pane._shaaenBuilt=true
 local head=caption(pane,'FRAME GLOBAL ACTIONS',13,'accent')
 head:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-272)
 local detail=caption(pane,'Settings are stored individually for all five frames.',12)
 detail:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-316)
 local label=caption(pane,'SOURCE STYLE: DAMAGE DEAL FRAME',13)
 label:SetPoint('TOPLEFT',pane,'TOPLEFT',221,-362)
 local function sourceName()
  local id=manager:SelectedId()
  for _,def in ipairs(manager:Definitions()) do if def.key==id then return def.name end end
  return 'DAMAGE DEAL FRAME'
 end
 -- A real dropdown replaces the old click-to-cycle selector.
 local choose=button(pane,'CHOOSE SOURCE',219,-396,220,35,function() end)
 local sourcePopup=CreateFrame('Frame',nil,pane)
 local sourceItems={}
 sourcePopup:SetFrameStrata('TOOLTIP')
 sourcePopup:SetSize(220,177)
 -- Open below the selector so the menu remains inside FRAME's clipped
 -- option viewport instead of disappearing behind the sub-tab header.
 sourcePopup:SetPoint('TOPLEFT',choose,'BOTTOMLEFT',0,-3)
 if manager.StyleDropdown then manager:StyleDropdown(choose,sourcePopup) end
 for index,def in ipairs(manager:Definitions()) do
  local item=button(sourcePopup,def.name,6,-5-(index-1)*34,208,32,function()
   manager:Select(def.key)
   sourcePopup:Hide()
  end,function() return manager:SelectedId()==def.key end)
  sourceItems[#sourceItems+1]=item
 end
 choose:SetScript('OnClick',function()
  if sourcePopup:IsShown() then sourcePopup:Hide() else sourcePopup:Show() end
 end)
 sourcePopup:Hide()
 pane:SetScript('OnHide',function() sourcePopup:Hide() end)
 local copy=button(pane,'COPY SELECTED STYLE TO ALL',451,-396,256,35,function()
  manager:CopyStyleToAll(manager:SelectedId())
 end)
 local previewAll=button(pane,'PREVIEW ALL FRAMES',219,-451,239,41,function()
  if manager.PreviewAll then manager:PreviewAll() end
 end,function() return true end)
 local resetAll=button(pane,'RESET ALL FRAME STYLES',472,-451,235,41,function()
  manager:ResetAllStyles()
 end)
 local lockAll=button(pane,'LOCK ALL FRAMES',219,-513,239,41,function() manager:LockAll(true) end)
 local unlockAll=button(pane,'UNLOCK ALL FRAMES',472,-513,235,41,function() manager:LockAll(false) end)
 local help=caption(pane,'COPY TO ALL transfers only visual styles; positions and visibility stay unchanged.',12)
 help:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-590)
 local help2=caption(pane,'RESET ALL STYLES keeps the individual X/Y positions, scales and enable state.',12)
 help2:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-620)
 local help3=caption(pane,'While FRAME is open, unlocked anchors can be moved directly on screen.',12)
 help3:SetPoint('TOPLEFT',pane,'TOPLEFT',220,-650)
 self._relayoutGlobalOptions=function(width,height)
  local extraW=math.max(0,(width or 755)-755)
  local extraH=math.max(0,(height or 760)-760)
  local half=(488+extraW-14)/2
  local right=219+half+14
  local function move(b,x,y,w)
   b:ClearAllPoints()
   b:SetPoint('TOPLEFT',pane,'TOPLEFT',x,y)
   if w then b:SetWidth(w) end
  end
  -- Both columns get exactly half the available width; the dropdown popup
  -- follows its trigger and does not retain its old fixed 220px size.
  move(choose,219,-396-extraH*.08,half)
  move(copy,right,-396-extraH*.08,half)
  sourcePopup:SetWidth(half)
  for _,b in ipairs(sourceItems) do b:SetWidth(half-12) end
  move(label,221,-362-extraH*.04)
  move(previewAll,219,-451-extraH*.18,half)
  move(resetAll,right,-451-extraH*.18,half)
  move(lockAll,219,-513-extraH*.29,half)
  move(unlockAll,right,-513-extraH*.29,half)
  move(help,220,-590-extraH*.36)
  move(help2,220,-620-extraH*.36)
  move(help3,220,-650-extraH*.36)
  local usable=math.max(200,500+extraW)
  help:SetWidth(usable);help2:SetWidth(usable);help3:SetWidth(usable)
 end
 self._refreshGlobalOptions=function()
  label:SetText('SOURCE STYLE: '..sourceName())
 end
 self._refreshGlobalOptions()
end
