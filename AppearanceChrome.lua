-- ShaaenFCT: genuine, CLIENT-SUPPLIED interface artwork for its settings.
-- No EllesmereUI dependency or copied art. No changes to protected gameplay frames.
-- References: EllesmereUI_StyleCards.lua and EllesmereUI_RetailAtlas.lua.
local chrome={}
_G.ShaaenFCTAppearanceChrome=chrome

local DIALOG_BG='Interface\\DialogFrame\\UI-DialogBox-Background'
local DIALOG_BORDER='Interface\\DialogFrame\\UI-DialogBox-Border'
local DIALOG_HEADER='Interface\\DialogFrame\\UI-DialogBox-Header'
local BUTTON_UP='Interface\\Buttons\\UI-Panel-Button-Up'
local BUTTON_DOWN='Interface\\Buttons\\UI-Panel-Button-Down'
local BUTTON_HOVER='Interface\\Buttons\\UI-Panel-Button-Highlight'
local FOREVER_BOX='UI-HUD-ActionBar-Frame'
local METAL={
 tl='UI-Frame-Metal-CornerTopLeft',tr='UI-Frame-Metal-CornerTopRight',
 bl='UI-Frame-Metal-CornerBottomLeft',br='UI-Frame-Metal-CornerBottomRight',
 te='_UI-Frame-Metal-EdgeTop',be='_UI-Frame-Metal-EdgeBottom',
 le='!UI-Frame-Metal-EdgeLeft',re='!UI-Frame-Metal-EdgeRight',
}
local BRONZE={.80,.64,.42}
local EPS=.01
local function paint(t,c,a)
 if t.SetColorTexture then t:SetColorTexture(c[1],c[2],c[3],a or 1)
 else t:SetTexture('Interface\\Buttons\\WHITE8X8');t:SetVertexColor(c[1],c[2],c[3],a or 1) end
end
local function shown(t,yes)
 if t then if yes then t:Show() else t:Hide() end end
end
local function getAtlas(name)
 if not C_Texture or type(C_Texture.GetAtlasInfo)~='function' then return nil end
 local ok,info=pcall(C_Texture.GetAtlasInfo,name)
 return ok and type(info)=='table' and type(info.width)=='number'
     and type(info.height)=='number' and info.width>0 and info.height>0 and info or nil
end
local function foreverClient()
 if type(GetBuildInfo)=='function' then
  local ok,version,_,_,interface=pcall(GetBuildInfo)
  if ok and (interface==16001 or (type(version)=='string' and version:match('^1%.60%.'))) then return true end
 end
 return _G.EllesmereUI and _G.EllesmereUI.IS_FOREVER==true or false
end
local function simpleBorder(frame,shade)
 local edges={}
 for _,side in ipairs({'TOP','BOTTOM','LEFT','RIGHT'}) do
  local tex=frame:CreateTexture(nil,'BORDER',nil,4)
  paint(tex,shade)
  if side=='TOP' then tex:SetPoint('TOPLEFT');tex:SetPoint('TOPRIGHT');tex:SetHeight(3)
  elseif side=='BOTTOM' then tex:SetPoint('BOTTOMLEFT');tex:SetPoint('BOTTOMRIGHT');tex:SetHeight(3)
  elseif side=='LEFT' then tex:SetPoint('TOPLEFT');tex:SetPoint('BOTTOMLEFT');tex:SetWidth(3)
  else tex:SetPoint('TOPRIGHT');tex:SetPoint('BOTTOMRIGHT');tex:SetWidth(3) end
  edges[#edges+1]=tex
 end
 return edges
end

-- The metallic top edge contains WoW Forever's *real* title-band art.
-- Crop the four corners, repeat the native strips and lay them out on resize.
-- Do not stretch the entire metal atlas across a 755-1100 pixel window.
local function uv(tex,info,a,b,c,d)
 local L=info.leftTexCoord or 0
 local T=info.topTexCoord or 0
 local R=info.rightTexCoord or 1
 local B=info.bottomTexCoord or 1
 tex:SetTexCoord(L+(R-L)*a,L+(R-L)*b,T+(B-T)*c,T+(B-T)*d)
end
local function nativeTexture(parent,name,info,along)
 local tx=parent:CreateTexture(nil,'ARTWORK',nil,1)
 if info.file or info.filename then
  tx:SetTexture(info.file or info.filename,along=='horizontal' and 'REPEAT' or 'CLAMP',
   along=='vertical' and 'REPEAT' or 'CLAMP')
 else tx:SetAtlas(name,false) end
 if tx.SetTexelSnappingBias then tx:SetTexelSnappingBias(0) end
 if tx.SetSnapToPixelGrid then tx:SetSnapToPixelGrid(false) end
 return tx
end
function chrome:ForeverRim(host,scale)
 scale=scale or 1
 local rim=CreateFrame('Frame',nil,host)
 rim:SetAllPoints(host)
 rim:EnableMouse(false)
 -- Keep the trim at the host's level so the title and controls remain above it.
 if host.GetFrameLevel and rim.SetFrameLevel then rim:SetFrameLevel(host:GetFrameLevel()) end
 local info={}
 if foreverClient() then for k,name in pairs(METAL) do info[k]=getAtlas(name) end end
 local complete=true
 for key in pairs(METAL) do if not info[key] then complete=false;break end end
 rim.native=complete
 if complete then
  local p={}
  for key,name in pairs(METAL) do
   local orientation=(key=='te' or key=='be') and 'horizontal'
    or (key=='le' or key=='re') and 'vertical' or nil
   p[key]=nativeTexture(rim,name,info[key],orientation)
   p[key]:SetVertexColor(BRONZE[1],BRONZE[2],BRONZE[3],1)
  end
  rim.p=p
  local k=scale
  p.tl:SetPoint('TOPLEFT',rim,'TOPLEFT',-12.5*k,13*k)
  p.tr:SetPoint('TOPRIGHT',rim,'TOPRIGHT',2.5*k,13*k)
  p.bl:SetPoint('BOTTOMLEFT',rim,'BOTTOMLEFT',-12.5*k,-7.5*k)
  p.br:SetPoint('BOTTOMRIGHT',rim,'BOTTOMRIGHT',2.5*k,-7.5*k)
  p.te:SetPoint('TOPLEFT',p.tl,'TOPRIGHT');p.te:SetPoint('TOPRIGHT',p.tr,'TOPLEFT')
  p.be:SetPoint('BOTTOMLEFT',p.bl,'BOTTOMRIGHT');p.be:SetPoint('BOTTOMRIGHT',p.br,'BOTTOMLEFT')
  p.le:SetPoint('TOPLEFT',p.tl,'BOTTOMLEFT');p.le:SetPoint('BOTTOMLEFT',p.bl,'TOPLEFT')
  p.re:SetPoint('TOPRIGHT',p.tr,'BOTTOMRIGHT');p.re:SetPoint('BOTTOMRIGHT',p.br,'TOPRIGHT')
  local function resize(_,w,h)
   if type(w)~='number' or type(h)~='number' or w<=0 or h<=0 then return end
   local tl,tr,bl,br=info.tl,info.tr,info.bl,info.br
   local left=math.min(tl.width*k,w/2+12.5*k)
   local right=math.min(tr.width*k,w/2+2.5*k)
   local top=math.min(43*k,tl.height*k,h/2+13*k)
   local bottom=math.min(bl.height*k,h+20.5*k-top)
   local spanX=math.max(0,w+15*k-left-right)
   local spanY=math.max(0,h+20.5*k-top-bottom)
   p.tl:SetSize(left,top);uv(p.tl,tl,0,left/(tl.width*k),0,top/(tl.height*k))
   p.tr:SetSize(right,top);uv(p.tr,tr,1-right/(tr.width*k),1,0,top/(tr.height*k))
   p.bl:SetSize(left,bottom);uv(p.bl,bl,0,left/(bl.width*k),1-bottom/(bl.height*k),1)
   p.br:SetSize(right,bottom);uv(p.br,br,1-right/(br.width*k),1,1-bottom/(br.height*k),1)
   p.te:SetHeight(top);p.be:SetHeight(bottom)
   p.le:SetWidth(left);p.re:SetWidth(right)
   -- Tiled edges use the actual native strip sizes rather than distorted corners.
   local te,be,le,re=info.te,info.be,info.le,info.re
   if te.file or te.filename then
    p.te:SetTexCoord(0,spanX/(te.width*k),te.topTexCoord or 0,
     (te.topTexCoord or 0)+((te.bottomTexCoord or 1)-(te.topTexCoord or 0))*math.min(1,top/(te.height*k)))
    p.be:SetTexCoord(0,spanX/(be.width*k),
     (be.bottomTexCoord or 1)-((be.bottomTexCoord or 1)-(be.topTexCoord or 0))*math.min(1,bottom/(be.height*k)),be.bottomTexCoord or 1)
    p.le:SetTexCoord(le.leftTexCoord or 0,
     (le.leftTexCoord or 0)+((le.rightTexCoord or 1)-(le.leftTexCoord or 0))*math.min(1,left/(le.width*k)),0,spanY/(le.height*k))
    p.re:SetTexCoord((re.rightTexCoord or 1)-((re.rightTexCoord or 1)-(re.leftTexCoord or 0))*math.min(1,right/(re.width*k)),
     re.rightTexCoord or 1,0,spanY/(re.height*k))
   else
    -- Some older clients report atlases without a source file path.
    uv(p.te,te,0,1,0,math.min(1,top/(te.height*k)))
    uv(p.be,be,0,1,math.max(0,1-bottom/(be.height*k)),1)
    uv(p.le,le,0,math.min(1,left/(le.width*k)),0,1)
    uv(p.re,re,math.max(0,1-right/(re.width*k)),1,0,1)
   end
   shown(p.te,spanX>EPS);shown(p.be,spanX>EPS)
   shown(p.le,spanY>EPS);shown(p.re,spanY>EPS)
  end
  rim:SetScript('OnSizeChanged',resize)
  if rim.GetWidth and rim.GetHeight then resize(rim,rim:GetWidth(),rim:GetHeight()) end
 else
  rim.edges=simpleBorder(rim,BRONZE)
 end
 rim:Hide()
 return rim
end

function chrome:ClassicRim(host,scale)
 scale=scale or 1
 local rim=CreateFrame('Frame',nil,host,'BackdropTemplate')
 rim:SetAllPoints(host);rim:EnableMouse(false)
 -- Keep the trim at the host's level so the title and controls remain above it.
 if host.GetFrameLevel and rim.SetFrameLevel then rim:SetFrameLevel(host:GetFrameLevel()) end
 local ok=false
 if type(rim.SetBackdrop)=='function' then
  ok=pcall(rim.SetBackdrop,rim,{edgeFile=DIALOG_BORDER,edgeSize=math.max(15,math.floor(28*scale+.5)),
   insets={left=5,right=5,top=5,bottom=5}})
 end
 if ok then
  if rim.SetBackdropBorderColor then rim:SetBackdropBorderColor(1,.92,.72,1) end
 else rim.edges=simpleBorder(rim,{.91,.73,.40}) end
 rim:Hide()
 return rim
end

-- Rebuild the native Forever micro-menu border as eight correctly sampled
-- pieces rather than enlarging its 55px atlas across a 500px button.
-- Reserve this detail for navigation and tabs to avoid unnecessary textures.
local function foreverButtonFrame(button,info,compact)
 local rim={pieces={}}
 -- The click target keeps its existing dimensions; native window art is a
 -- compact, vertically centered strip. A 215px-high style card is NOT a button.
 -- Geometry-only anchor, not a child frame: keep all real artwork on
 -- the Button's ARTWORK layer, BELOW its OVERLAY label and ON/OFF widgets.
 local holder=button:CreateTexture(nil,'BACKGROUND',nil,-1)
 holder:SetPoint('CENTER',button,'CENTER')
 holder:SetColorTexture(0,0,0,0)
 rim.holder=holder
 local pieces=rim.pieces
 for _,key in ipairs({'tl','tr','bl','br','te','be','le','re'}) do
  pieces[key]=nativeTexture(button,FOREVER_BOX,info)
  pieces[key]:SetVertexColor(.93,.78,.53,1)
 end
 local p=pieces
 p.tl:SetPoint('TOPLEFT',holder,'TOPLEFT')
 p.tr:SetPoint('TOPRIGHT',holder,'TOPRIGHT')
 p.bl:SetPoint('BOTTOMLEFT',holder,'BOTTOMLEFT')
 p.br:SetPoint('BOTTOMRIGHT',holder,'BOTTOMRIGHT')
 p.te:SetPoint('TOPLEFT',p.tl,'TOPRIGHT');p.te:SetPoint('TOPRIGHT',p.tr,'TOPLEFT')
 p.be:SetPoint('BOTTOMLEFT',p.bl,'BOTTOMRIGHT');p.be:SetPoint('BOTTOMRIGHT',p.br,'BOTTOMLEFT')
 p.le:SetPoint('TOPLEFT',p.tl,'BOTTOMLEFT');p.le:SetPoint('BOTTOMLEFT',p.bl,'TOPLEFT')
 p.re:SetPoint('TOPRIGHT',p.tr,'BOTTOMRIGHT');p.re:SetPoint('BOTTOMRIGHT',p.br,'TOPRIGHT')
 function rim:Show() for _,tx in pairs(pieces) do tx:Show() end end
 function rim:Hide() for _,tx in pairs(pieces) do tx:Hide() end end
 local function layout(_,w,h)
  if type(w)~='number' or type(h)~='number' or w<=0 or h<=0 then return end
  -- Native ornaments should never grow to the full 43px sidebar-button
  -- height (or a resized larger control). The 55px atlas is a small bezel.
  local artW=math.max(1,w-(compact and 0 or 4))
  -- Slider bars are 13-16px tall; never inflate their native bezel to 19px.
  -- Buttons keep their original, separately sized bronze ornament.
  local artH=compact and math.max(10,math.min(14,h-2))
   or math.min(30,math.max(19,h-4))
  holder:SetSize(artW,artH)
  local c=math.min(12,artW/2,artH/2)
  local depth=math.min(6,c)
  local C=c/55
  local D=depth/55
  for _,key in ipairs({'tl','tr','bl','br'}) do p[key]:SetSize(c,c) end
  uv(p.tl,info,0,C,0,C);uv(p.tr,info,1-C,1,0,C)
  uv(p.bl,info,0,C,1-C,1);uv(p.br,info,1-C,1,1-C,1)
  p.te:SetHeight(depth);p.be:SetHeight(depth)
  p.le:SetWidth(depth);p.re:SetWidth(depth)
  uv(p.te,info,C,1-C,0,D);uv(p.be,info,C,1-C,1-D,1)
  uv(p.le,info,0,D,C,1-C);uv(p.re,info,1-D,1,C,1-C)
  rim.width,rim.height=artW,artH
 end
 if button.HookScript then button:HookScript('OnSizeChanged',layout) end
 if button.GetWidth and button.GetHeight then layout(button,button:GetWidth(),button:GetHeight()) end
 rim:Hide()
 return rim
end

-- Blizzard's UIPanelButtonTemplate2 uses 12px left/right caps and a
-- horizontally stretchable center (UI Panel Templates XML). A single sprite
-- across the whole button warps the artwork, especially on 499px setting rows.
local BUTTON_DISABLED='Interface\\Buttons\\UI-Panel-Button-Disabled'
local function panelButtonArt(button)
 local art={}
 -- A transparent anchor Texture avoids a child Frame drawing above the
 -- text. All three native parts share the button's ARTWORK layer instead.
 local holder=button:CreateTexture(nil,'BACKGROUND',nil,-1)
 holder:SetPoint('CENTER',button,'CENTER')
 holder:SetColorTexture(0,0,0,0)
 art.holder=holder
 local l=button:CreateTexture(nil,'ARTWORK',nil,2)
 local m=button:CreateTexture(nil,'ARTWORK',nil,2)
 local r=button:CreateTexture(nil,'ARTWORK',nil,2)
 art.left,art.middle,art.right=l,m,r
 l:SetPoint('LEFT',holder,'LEFT')
 r:SetPoint('RIGHT',holder,'RIGHT')
 m:SetPoint('TOPLEFT',l,'TOPRIGHT');m:SetPoint('BOTTOMRIGHT',r,'BOTTOMLEFT')
 l:SetTexCoord(0,.09375,0,.6875)
 m:SetTexCoord(.09375,.53125,0,.6875)
 r:SetTexCoord(.53125,.625,0,.6875)
 function art:Show() l:Show();m:Show();r:Show() end
 function art:Hide() l:Hide();m:Hide();r:Hide() end
 function art:Paint(file,color)
  for _,t in ipairs({l,m,r}) do
   t:SetTexture(file)
   t:SetVertexColor(color[1],color[2],color[3],1)
  end
 end
 local function layout(_,w,h)
  if type(w)~='number' or type(h)~='number' or w<=0 or h<=0 then return end
  local artW=math.max(1,w-4)
  -- The stock sprite is 22px high. Its caps may scale to 30px but never
  -- inherit a 43px sidebar row or a 58px swatch holder's whole height.
  local artH=math.min(30,math.max(19,h-3))
  local cap=math.min(12*artH/22,artW/2)
  holder:SetSize(artW,artH)
  l:SetSize(cap,artH);r:SetSize(cap,artH)
  art.width,art.height,art.cap=artW,artH,cap
 end
 if button.HookScript then button:HookScript('OnSizeChanged',layout) end
 if button.GetWidth and button.GetHeight then layout(button,button:GetWidth(),button:GetHeight()) end
 art:Hide()
 return art
end

local function refreshButtonState(button)
 local style=button._shaaenNativeStyle
 if style~='forever' and style~='blizzard' then return end
 local enabled=true
 if button.IsEnabled then
  local ok,value=pcall(button.IsEnabled,button)
  if ok and value==false then enabled=false end
 end
 local pressed=button._shaaenNativeDown and enabled
 local hovered=button._shaaenNativeHover and enabled
 if button._shaaenButtonUsesForeverAtlas then
  local art=button._shaaenForeverButtonArt
  if art and art.pieces then
   local c=not enabled and {.42,.35,.28}
    or pressed and {.67,.48,.29}
    or hovered and {1,.88,.62} or {.93,.78,.53}
   for _,t in pairs(art.pieces) do t:SetVertexColor(c[1],c[2],c[3],1) end
  end
 else
  local art=button._shaaenClassicButtonArt
  if art then
   local file=not enabled and BUTTON_DISABLED or pressed and BUTTON_DOWN or BUTTON_UP
   local c=style=='forever' and {.89,.71,.48}
    or hovered and {1,.96,.83} or {1,1,1}
   art:Paint(file,c)
  end
 end
end

local function bindButtonState(button)
 if button._shaaenNativeHooks or not button.HookScript then return end
 button._shaaenNativeHooks=true
 button:HookScript('OnEnter',function(self)
  self._shaaenNativeHover=true;refreshButtonState(self)
 end)
 button:HookScript('OnLeave',function(self)
  self._shaaenNativeHover=false;self._shaaenNativeDown=false;refreshButtonState(self)
 end)
 button:HookScript('OnMouseDown',function(self)
  self._shaaenNativeDown=true;refreshButtonState(self)
 end)
 button:HookScript('OnMouseUp',function(self)
  self._shaaenNativeDown=false;refreshButtonState(self)
 end)
 button:HookScript('OnEnable',function(self)refreshButtonState(self) end)
 button:HookScript('OnDisable',function(self)refreshButtonState(self) end)
end

-- The actual clickable bounds and the caller's anchors never change.
-- Oversized Appearance cards are containers, not 215px-tall panel buttons.
function chrome:SkinButton(button,style)
 if not button or not button.CreateTexture then return end
 style=(style=='forever' or style=='blizzard') and style or 'modern'
 local tx=button._shaaenNativeButton
 local bg=button._skinBackground or button._bg
 local stripe=button._skinStripe or button._frameSkinStripe
 local role=button._shaaenChromeRole
 local h=button.GetHeight and button:GetHeight() or 0
 local w=button.GetWidth and button:GetWidth() or 0
 local surface=role=='surface' or role=='swatch' or h>65
 button._shaaenNativeStyle=(style=='modern' or surface) and 'modern' or style
 if style=='modern' or surface then
  shown(tx,false);shown(bg,true);shown(stripe,true)
  if button._shaaenForeverButtonArt then button._shaaenForeverButtonArt:Hide() end
  if button._shaaenClassicButtonArt then button._shaaenClassicButtonArt:Hide() end
  -- This addon creates its own button art and hover effects. Never call
  -- SetPushedTexture(nil) / SetHighlightTexture(nil): WoW Forever requires
  -- a valid texture asset and throws a Lua error even on plain Buttons.
  return
 end
 if not tx then
  tx=button:CreateTexture(nil,'ARTWORK',nil,0)
  tx:SetAllPoints(button)
  button._shaaenNativeButton=tx
 end
 -- Forever uses genuine native bronze bezels on ALL normal controls,
 -- including 499px option rows and toggle labels. The nine-slice layout
 -- stretches only its middle strips, never the atlas corners.
 local native=style=='forever' and foreverClient() and getAtlas(FOREVER_BOX)
 local useFrame=type(native)=='table'
 if useFrame then
  paint(tx,{.105,.075,.047},.98)
  if not button._shaaenForeverButtonArt then
   button._shaaenForeverButtonArt=foreverButtonFrame(button,native)
  end
  button._shaaenForeverButtonArt:Show()
  if button._shaaenClassicButtonArt then button._shaaenClassicButtonArt:Hide() end
  button._shaaenButtonUsesForeverAtlas=true
 else
  paint(tx,style=='forever' and {.12,.075,.043} or {.18,.12,.064},.85)
  if not button._shaaenClassicButtonArt then
   button._shaaenClassicButtonArt=panelButtonArt(button)
  end
  button._shaaenClassicButtonArt:Show()
  if button._shaaenForeverButtonArt then button._shaaenForeverButtonArt:Hide() end
  button._shaaenButtonUsesForeverAtlas=false
 end
 shown(bg,false);shown(stripe,false);shown(tx,true)
 -- The three pieces switch up/down/disabled art through hooked events.
 -- Do not clear Button state textures using nil; it is an invalid asset in
 -- WoW Forever. These plain addon buttons have no state textures to clear.
 -- Stop the old Modern hover from tinting through native textured buttons.
 if button._skinHover then button._skinHover:SetAlpha(0) end
 bindButtonState(button)
 refreshButtonState(button)
end
function chrome:SkinFrameButton(button,style) self:SkinButton(button,style) end

-- Native ON/OFF switches share the same 68x24 geometry on every look.
-- Skin the TRACK (never the parent clickable row): the ON/OFF text remains
-- in OVERLAY and the slider thumb can move independently of the bezel.
function chrome:SkinSwitch(track,background,knob,state,style,on,skin)
 if not track or not background or not knob then return end
 style=(style=='forever' or style=='blizzard') and style or 'modern'
 if style=='modern' then
  if track._shaaenForeverSwitch then track._shaaenForeverSwitch:Hide() end
  if track._shaaenClassicSwitch then track._shaaenClassicSwitch:Hide() end
  background:Show()
  paint(background,on and skin.accent or {.26,.30,.37})
  paint(knob,{.97,.98,1})
  if state then state:SetTextColor(on and .16 or .96,on and .18 or .97,on and .22 or .99) end
  return
 end
 local useForever=style=='forever' and foreverClient() and getAtlas(FOREVER_BOX)
 local art
 if useForever then
  if not track._shaaenForeverSwitch then
   track._shaaenForeverSwitch=foreverButtonFrame(track,useForever)
  end
  art=track._shaaenForeverSwitch
  if track._shaaenClassicSwitch then track._shaaenClassicSwitch:Hide() end
  for _,region in pairs(art.pieces) do
   region:SetVertexColor(on and 1 or .59,on and .83 or .54,on and .58 or .48,1)
  end
 else
  if not track._shaaenClassicSwitch then
   track._shaaenClassicSwitch=panelButtonArt(track)
  end
  art=track._shaaenClassicSwitch
  if track._shaaenForeverSwitch then track._shaaenForeverSwitch:Hide() end
  art:Paint(on and BUTTON_DOWN or BUTTON_UP,
   style=='forever' and {.95,.76,.53} or {1,.95,.83})
 end
 background:Hide()
 art:Show()
 -- Stock slider thumb is valid on Classic/Forever and looks like Blizzard.
 knob:SetTexture('Interface\\Buttons\\UI-SliderBar-Button-Horizontal')
 if knob.SetTexCoord then knob:SetTexCoord(0,1,0,1) end
 if knob.SetVertexColor then
  if style=='forever' then knob:SetVertexColor(1,.79,.51,1)
  else knob:SetVertexColor(1,.95,.76,1) end
 end
 if state then
  if style=='forever' then state:SetTextColor(1,.88,.66)
  else state:SetTextColor(1,.93,.73) end
 end
end

-- Native numeric sliders: Blizzard's UI-SliderBar-Background and Border
-- are *tiled* backdrop textures, not sprites to stretch to 200-500px.
-- Forever keeps the native Blizzard fill, but adds its genuine bronze
-- UI-HUD-ActionBar-Frame atlas border (eight pieces, cropped corners).
-- Slider hitboxes, min/max/step, thumb and saved values are never modified.
local SLIDER_BG='Interface\\Buttons\\UI-SliderBar-Background'
local SLIDER_EDGE='Interface\\Buttons\\UI-SliderBar-Border'
local function nativeSliderBackground(slider)
 local host=CreateFrame('Frame',nil,slider,'BackdropTemplate')
 host:SetPoint('LEFT',slider,'LEFT',0,0)
 host:SetPoint('RIGHT',slider,'RIGHT',0,0)
 host:SetHeight(math.max(10,math.min(16,slider:GetHeight() or 16)))
 if host.EnableMouse then host:EnableMouse(false) end
 if host.SetFrameLevel and slider.GetFrameLevel then
  host:SetFrameLevel(math.max(0,slider:GetFrameLevel()-1))
 end
 host:Hide()
 return host
end
function chrome:SkinSlider(slider,track,style,modernColor)
 if not slider or not track then return end
 style=(style=='forever' or style=='blizzard') and style or 'modern'
 local parts=slider._shaaenNativeSlider
 if not parts then
  parts={height=track.GetHeight and track:GetHeight() or 4,
   host=nativeSliderBackground(slider)}
  slider._shaaenNativeSlider=parts
 end
 if style=='modern' then
  parts.host:Hide()
  if parts.forever then parts.forever:Hide() end
  track:Show()
  paint(track,modernColor or {.30,.35,.41})
  if track.SetHeight then track:SetHeight(parts.height>0 and parts.height or 4) end
  return
 end
 local height=math.max(10,math.min(16,slider:GetHeight() or 16))
 parts.host:SetHeight(height)
 local isForever=style=='forever' and foreverClient()
 local atlas=isForever and getAtlas(FOREVER_BOX) or nil
 -- The stock slider backdrop uses an 8px repeating tile and native 8px
 -- edge. Forever uses the same fill beneath its own bronze metal trim.
 local backdrop={bgFile=SLIDER_BG,tile=true,tileSize=8,
  insets={left=3,right=3,top=3,bottom=3}}
 if not atlas then backdrop.edgeFile=SLIDER_EDGE;backdrop.edgeSize=8 end
 local ok=type(parts.host.SetBackdrop)=='function' and
  pcall(parts.host.SetBackdrop,parts.host,backdrop)
 if ok then
  if parts.host.SetBackdropColor then parts.host:SetBackdropColor(1,1,1,.98) end
  if parts.host.SetBackdropBorderColor then parts.host:SetBackdropBorderColor(1,1,1,1) end
  parts.host:Show()
  track:Hide() -- the modern flat line must not leak through the native bar
 else
  -- A non-BackdropTemplate client still displays a usable stock bar.
  parts.host:Hide()
  track:SetTexture(SLIDER_BG)
  if track.SetVertexColor then track:SetVertexColor(1,1,1,1) end
  track:SetHeight(math.min(height,12))
  track:Show()
 end
 if atlas then
  if not parts.forever then
   parts.forever=foreverButtonFrame(slider,atlas,true)
  end
  parts.forever:Show()
  for _,region in pairs(parts.forever.pieces) do
   region:SetVertexColor(.93,.79,.55,1)
  end
 elseif parts.forever then parts.forever:Hide() end
 -- ThumbTexture remains attached to Blizzard's own Slider frame and
 -- can move freely above the background (all three appearance styles).
end

-- FRAME panel backgrounds and dropdowns must not stay visibly modern.
function chrome:SkinPanelTexture(texture,style)
 if not texture or not texture.SetTexture then return end
 if style=='blizzard' then
  texture:SetTexture(DIALOG_BG)
  texture:SetVertexColor(.71,.61,.44,.96)
 elseif style=='forever' then
  -- Forever insets stay dark, not Classic Dialog parchment. The outer window
  -- and menu tabs supply the actual client-sourced bronze metal artwork.
  paint(texture,{.105,.075,.045},.95)
 end
end

function chrome:Apply(window,style,parts)
 if not window or not parts then return end
 style=(style=='forever' or style=='blizzard') and style or 'modern'
 local cache=window._shaaenAppearanceChrome
 if not cache then
  cache={forever=self:ForeverRim(window),classic=self:ClassicRim(window)}
  cache.header=window:CreateTexture(nil,'BORDER',nil,2)
  cache.header:SetTexture(DIALOG_HEADER)
  cache.header:SetPoint('TOP',window,'TOP',0,2)
  cache.header:SetSize(330,68)
  -- The settings strip is inset into native panel artwork in the two classic looks.
  if parts.settingsBar then
   cache.settingsRim=self:ClassicRim(parts.settingsBar,.37)
  end
  window._shaaenAppearanceChrome=cache
 end
 shown(cache.forever,style=='forever')
 shown(cache.classic,style=='blizzard')
 shown(cache.header,style=='blizzard')
 shown(cache.settingsRim,style=='blizzard')
 if style=='forever' then
  -- The actual WoW Forever window chrome is the metal atlas, not dialog art.
  paint(parts.windowBG,{.065,.047,.034},.99)
  paint(parts.sidebar,{.11,.073,.043},.95)
 elseif style=='blizzard' then
  parts.windowBG:SetTexture(DIALOG_BG)
  parts.windowBG:SetVertexColor(.69,.58,.40,.98)
  parts.sidebar:SetTexture(DIALOG_BG)
  parts.sidebar:SetVertexColor(.60,.46,.29,.95)
 end
 for _,button in ipairs(parts.buttons or {}) do self:SkinButton(button,style) end
end

function chrome:DrawPreview(host,style)
 local bg=host:CreateTexture(nil,'BACKGROUND');bg:SetAllPoints(host)
 if style=='forever' then paint(bg,{.075,.050,.037})
 else bg:SetTexture(DIALOG_BG);bg:SetVertexColor(.70,.56,.34,1) end
 local sidebar=host:CreateTexture(nil,'BORDER')
 sidebar:SetPoint('TOPLEFT',host,'TOPLEFT',6,-8)
 sidebar:SetPoint('BOTTOMLEFT',host,'BOTTOMLEFT',6,8);sidebar:SetWidth(32)
 paint(sidebar,style=='forever' and {.12,.075,.05} or {.26,.18,.09})
 for i=1,3 do
  local nav=host:CreateTexture(nil,'ARTWORK');nav:SetSize(25,6)
  nav:SetPoint('TOPLEFT',host,'TOPLEFT',9,-21-(i-1)*15)
  nav:SetTexture(BUTTON_UP)
  nav:SetVertexColor(style=='forever' and .77 or 1,.80,.62,1)
  local row=host:CreateTexture(nil,'ARTWORK')
  row:SetPoint('TOPLEFT',host,'TOPLEFT',47,-19-(i-1)*18)
  row:SetPoint('TOPRIGHT',host,'TOPRIGHT',-13,-19-(i-1)*18)
  row:SetHeight(13);row:SetTexture(BUTTON_UP)
  row:SetVertexColor(style=='forever' and .77 or 1,.77,.58,1)
 end
 if style=='forever' then self:ForeverRim(host,.31):Show()
 else self:ClassicRim(host,.31):Show() end
end
return chrome
