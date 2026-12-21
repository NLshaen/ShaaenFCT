-- ShaaenFCT / FRAME interface skin.
-- Uses the exact palette supplied by Core.lua > Settings > Style.  This palette
-- styles configuration controls ONLY; never apply it to combat numbers.
local manager = _G.ShaaenFCTFrameManager
if not manager then return end

local fallback={
 accent={1,.59,.30}, soft={1,.77,.54}, window={.067,.078,.094},
 sidebar={.080,.092,.113}, button={.135,.15,.19}, hover={.85,.42,.15}
}
local skin=fallback
local controls={}
local function tint(tx,color,alpha)
 if not tx or not color then return end
 if tx.SetColorTexture then tx:SetColorTexture(color[1],color[2],color[3],alpha or 1)
 else tx:SetTexture('Interface\\Buttons\\WHITE8X8');tx:SetVertexColor(color[1],color[2],color[3],alpha or 1) end
end
local function colorFor(role)
 if role=='accent' then return skin.soft end
 if role=='title' then return { .98,.98,.99 } end
 if role=='muted' then return { .64,.70,.77 } end
 return { .91,.92,.95 }
end
local function interfaceFont(size)
 local path='Fonts\\ARIALN.TTF'
 local cfg=_G.shaaenFCTDB
 if type(cfg)=='table' and type(cfg.uiFont)=='string' then
  local face=cfg.uiFont
  if cfg.uiAppearancePreset=='blizzard' and face=='Arial Narrow' then
   face='Friz Quadrata TT'
  end
  path=manager:FontFor(face)
 end
 return path,size or 12
end
local function applyFont(fs,size)
 local path,sz=interfaceFont(size)
 -- Match the outline setting used by General and the other Settings tabs.
 local cfg=_G.shaaenFCTDB
 local outline=type(cfg)=='table' and cfg.outline and 'OUTLINE' or ''
 local ok,worked=pcall(fs.SetFont,fs,path,sz,outline)
 if not ok or worked==false then pcall(fs.SetFont,fs,'Fonts\\ARIALN.TTF',sz,outline) end
end
local function active(item)
 if type(item.selected)=='function' then
  local ok,result=pcall(item.selected)
  return ok and result==true
 end
 return false
end
local function apply(item)
 local typ,node=item.kind,item.node
 if typ=='text' then
  if item.role~='keep' then
   applyFont(node,item.size)
   local c=colorFor(item.role);node:SetTextColor(c[1],c[2],c[3])
  end
 elseif typ=='surface' then
  tint(item.texture,item.role=='window' and skin.window or skin.sidebar,item.opacity or .96)
  if item.stripe then tint(item.stripe,skin.accent,1) end
  if _G.ShaaenFCTAppearanceChrome then
   local db=_G.shaaenFCTDB
   _G.ShaaenFCTAppearanceChrome:SkinPanelTexture(item.texture,db and db.uiAppearancePreset)
  end
 elseif typ=='slider' then
  local color=item.accent and skin.accent or { .30,.35,.41 }
  tint(node,color)
  local cfg=_G.shaaenFCTDB
  if item.slider and _G.ShaaenFCTAppearanceChrome then
   _G.ShaaenFCTAppearanceChrome:SkinSlider(item.slider,node,cfg and cfg.uiAppearancePreset,color)
  end
 elseif typ=='scrollbar' then
  local cfg=_G.shaaenFCTDB
  local chrome=_G.ShaaenFCTAppearanceChrome
  if chrome and chrome.SkinVerticalThumb then
   chrome:SkinVerticalThumb(node,cfg and cfg.uiAppearancePreset)
  end
 elseif typ=='fill' then
  tint(node,item.role=='window' and skin.window or skin.sidebar,item.opacity)
  if _G.ShaaenFCTAppearanceChrome then
   local db=_G.shaaenFCTDB
   _G.ShaaenFCTAppearanceChrome:SkinPanelTexture(node,db and db.uiAppearancePreset)
  end
 elseif typ=='swatch' then
  for _,edge in ipairs(item.edges) do
   tint(edge,skin.accent,1)
   edge:SetAlpha(active(item) and 1 or .16)
  end
 elseif typ=='toggle' then
  -- Same sliding ON/OFF chrome as the Settings > General controls.
  local enabled=active(item)
  tint(item.trackBG,enabled and skin.accent or {.26,.30,.37},1)
  tint(item.knob,{.97,.98,1},1)
  item.knob:ClearAllPoints()
  item.knob:SetPoint(enabled and 'RIGHT' or 'LEFT',item.track,
   enabled and 'RIGHT' or 'LEFT',enabled and -3 or 3,0)
  applyFont(item.state,11)
  item.state:SetText(enabled and 'ON' or 'OFF')
  item.state:SetTextColor(enabled and .16 or .96,enabled and .18 or .97,enabled and .22 or .99)
  item.state:ClearAllPoints()
  item.state:SetPoint('CENTER',item.track,'CENTER',enabled and -12 or 12,0)
  local cfg=_G.shaaenFCTDB
  if _G.ShaaenFCTAppearanceChrome then
   _G.ShaaenFCTAppearanceChrome:SkinSwitch(item.track,item.trackBG,item.knob,item.state,
    cfg and cfg.uiAppearancePreset,enabled,skin)
  end
 elseif typ=='dropdown' then
  -- Popup surfaces and caret use the same live Settings > Style palette.
  -- Existing popups remain functional; only their visual chrome is themed.
  tint(item.popupBG,skin.sidebar,.99)
  tint(item.rule,skin.accent,1)
  if _G.ShaaenFCTAppearanceChrome then
   local db=_G.shaaenFCTDB
   _G.ShaaenFCTAppearanceChrome:SkinPanelTexture(item.popupBG,db and db.uiAppearancePreset)
  end
  if item.caret then
   item.caret:SetVertexColor(skin.soft[1],skin.soft[2],skin.soft[3],1)
  end
 elseif typ=='button' then
  local chosen=active(item)
  local base=chosen and skin.sidebar or skin.button
  tint(item.bg,base,1)
  tint(item.stripe,chosen and skin.accent or { .29,.34,.39 },1)
  tint(item.hover,skin.hover,1)
  if _G.ShaaenFCTAppearanceChrome then
   local db=_G.shaaenFCTDB
   _G.ShaaenFCTAppearanceChrome:SkinFrameButton(node,db and db.uiAppearancePreset)
  end
  if item.label then
   applyFont(item.label,item.fontSize or 12)
   local c=chosen and skin.soft or colorFor('normal')
   item.label:SetTextColor(c[1],c[2],c[3])
  end
 end
end
function manager:ApplyFrameTheme()
 for _,item in ipairs(controls) do apply(item) end
 if self.RefreshFrameColorPickerTheme then self:RefreshFrameColorPickerTheme() end
end
function manager:SetUISkin(palette)
 if type(palette)=='table' and palette.accent and palette.button and palette.soft then
  skin=palette
 else skin=fallback end
 self._frameUISkin=skin
 self:ApplyFrameTheme()
end
function manager:GetUISkin()
 return self._frameUISkin or skin
end
function manager:StyleText(fs,role,size)
 if not fs then return end
 local item={kind='text',node=fs,role=role or 'normal',size=size}
 controls[#controls+1]=item
 apply(item)
 return fs
end
function manager:StyleSurface(parent,role,top,bottom)
 -- The card occupies only the content area, never the navigation/sidebar.
 local bg=parent:CreateTexture(nil,'BACKGROUND')
 bg:SetPoint('TOPLEFT',parent,'TOPLEFT',215,top or -265)
 bg:SetPoint('BOTTOMRIGHT',parent,'BOTTOMRIGHT',-34,bottom or 50)
 local rule=parent:CreateTexture(nil,'ARTWORK')
 rule:SetPoint('TOPLEFT',parent,'TOPLEFT',215,top or -265)
 rule:SetSize(3,32)
 local item={kind='surface',node=parent,texture=bg,stripe=rule,role=role,opacity=.93}
 controls[#controls+1]=item
 apply(item)
 return bg
end
function manager:StyleFill(texture,role,opacity)
 local item={kind='fill',node=texture,role=role or 'window',opacity=opacity or 1}
 controls[#controls+1]=item
 apply(item)
end
function manager:StyleSwatch(b,selected)
 if not b then return end
 local edges={}
 for _,side in ipairs({'TOP','BOTTOM','LEFT','RIGHT'}) do
  local line=b:CreateTexture(nil,'OVERLAY')
  if side=='TOP' then line:SetPoint('TOPLEFT');line:SetPoint('TOPRIGHT');line:SetHeight(2)
  elseif side=='BOTTOM' then line:SetPoint('BOTTOMLEFT');line:SetPoint('BOTTOMRIGHT');line:SetHeight(2)
  elseif side=='LEFT' then line:SetPoint('TOPLEFT');line:SetPoint('BOTTOMLEFT');line:SetWidth(2)
  else line:SetPoint('TOPRIGHT');line:SetPoint('BOTTOMRIGHT');line:SetWidth(2) end
  edges[#edges+1]=line
 end
 local item={kind='swatch',node=b,edges=edges,selected=selected}
 controls[#controls+1]=item;apply(item)
end
function manager:StyleScrollbarThumb(scrollbar)
 if not scrollbar then return end
 local item={kind='scrollbar',node=scrollbar}
 controls[#controls+1]=item
 apply(item)
end
function manager:StyleSlider(track,accent,slider)
 local item={kind='slider',node=track,accent=accent==true,slider=slider}
 controls[#controls+1]=item
 apply(item)
end
function manager:StyleButton(b,label,selected,fontSize)
 if not b then return end
 local bg=b._bg
 if not bg then
  bg=b:CreateTexture(nil,'BACKGROUND');bg:SetAllPoints(b)
 end
 local stripe=b._frameSkinStripe
 if not stripe then
  stripe=b:CreateTexture(nil,'ARTWORK')
  stripe:SetPoint('TOPLEFT',b,'TOPLEFT',0,0)
  stripe:SetPoint('BOTTOMLEFT',b,'BOTTOMLEFT',0,0)
  stripe:SetWidth(2)
  b._frameSkinStripe=stripe
 end
 local hover=b:CreateTexture(nil,'BACKGROUND',nil,1)
 hover:SetAllPoints(b);hover:SetAlpha(0)
 local item={kind='button',node=b,bg=bg,stripe=stripe,hover=hover,
             label=label or b.label or b._text,selected=selected,fontSize=fontSize or 12}
 controls[#controls+1]=item
 local function animate(target)
  b._frameHoverTarget=target
  b:SetScript('OnUpdate',function(self,elapsed)
   local value=hover:GetAlpha() or 0
   local nextValue=value+(self._frameHoverTarget-value)*math.min(1,elapsed*16)
   if math.abs(nextValue-self._frameHoverTarget)<.008 then
    nextValue=self._frameHoverTarget;self:SetScript('OnUpdate',nil)
   end
   hover:SetAlpha(nextValue)
  end)
 end
 b:SetScript('OnEnter',function() animate(.27) end)
 b:SetScript('OnLeave',function() animate(0) end)
 apply(item)
 return b
end

-- Turn any FRAME option button into the same graphic ON/OFF switch
-- used by General. Compact switches are centered in narrow anchor rows;
-- full-width switches keep their label on the left and the track on the right.
function manager:StyleFrameToggle(control,selected,compact)
 if not control then return end
 if control._frameToggleSkin then return control end
 local caption=control._text or control.label
 if caption then
  if compact then caption:Hide()
  else
   caption:ClearAllPoints()
   caption:SetPoint('LEFT',control,'LEFT',10,0)
   if caption.SetJustifyH then caption:SetJustifyH('LEFT') end
  end
 end
 local track=CreateFrame('Frame',nil,control)
 track:SetSize(68,24)
 if compact then track:SetPoint('CENTER',control,'CENTER',0,0)
 else track:SetPoint('RIGHT',control,'RIGHT',-9,0) end
 local trackBG=track:CreateTexture(nil,'ARTWORK');trackBG:SetAllPoints(track)
 local knob=track:CreateTexture(nil,'OVERLAY');knob:SetSize(19,19)
 local state=track:CreateFontString(nil,'OVERLAY')
 applyFont(state,11)
 local item={kind='toggle',node=control,track=track,trackBG=trackBG,
             knob=knob,state=state,selected=selected}
 control._frameToggleSkin=item
 controls[#controls+1]=item
 function control:RefreshSwitch() apply(item) end
 apply(item)
 return control
end

-- Every dropdown uses one graphic chevron, never the old text glyph.
-- The single texture is shared by Settings (General, Fonts, Animation),
-- FRAME (Style, Global) and PROFILE. It is independent of font availability.
function manager:StyleDropdown(control,popup,existingCaret)
 if not control or not popup then return end
 -- Retire legacy text carets before drawing the graphic replacement.
 if existingCaret then
  if existingCaret.SetText then existingCaret:SetText('') end
  if existingCaret.Hide then existingCaret:Hide() end
 end
 local legacy=control._frameDropdownLegacyCaret
 if legacy then
  if legacy.SetText then legacy:SetText('') end
  if legacy.Hide then legacy:Hide() end
  control._frameDropdownLegacyCaret=nil
 end
 local label=control._text or control.label or control.caption
 if type(label)=='function' then label=nil end
 if label then
  label:ClearAllPoints()
  label:SetPoint('LEFT',control,'LEFT',12,0)
  label:SetPoint('RIGHT',control,'RIGHT',-36,0)
  if label.SetJustifyH then label:SetJustifyH('LEFT') end
 end
 local arrow=control._frameDropdownCaret
 if not arrow then
  arrow=control:CreateTexture(nil,'OVERLAY')
  arrow:SetSize(18,13)
  arrow:SetPoint('RIGHT',control,'RIGHT',-11,0)
  arrow:SetTexture('Interface\\AddOns\\ShaaenFCT\\Textures\\DropdownChevron.tga')
  control._frameDropdownCaret=arrow
 end
 local item=control._frameDropdownSkin
 if not item then
  local shade=popup:CreateTexture(nil,'BACKGROUND',nil,2)
  shade:SetAllPoints(popup)
  local rule=popup:CreateTexture(nil,'ARTWORK')
  rule:SetPoint('TOPLEFT',popup,'TOPLEFT',0,0)
  rule:SetPoint('BOTTOMLEFT',popup,'BOTTOMLEFT',0,0)
  rule:SetWidth(2)
  item={kind='dropdown',node=control,popup=popup,popupBG=shade,rule=rule,caret=arrow}
  control._frameDropdownSkin=item
  controls[#controls+1]=item
 else
  item.caret=arrow
 end
 apply(item)
 return arrow
end
