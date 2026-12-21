-- ShaaenFCT: genuine, CLIENT-SUPPLIED interface artwork for its settings.
-- No EllesmereUI dependency or copied art. No changes to protected gameplay frames.
-- References: Polestar Theme/Looks/GameSkins.lua and GameArt.lua; Blizzard native atlas API.
local chrome={}
_G.ShaaenFCTAppearanceChrome=chrome

local DIALOG_BG='Interface\\DialogFrame\\UI-DialogBox-Background'
local DIALOG_BORDER='Interface\\DialogFrame\\UI-DialogBox-Border'
local DIALOG_HEADER='Interface\\DialogFrame\\UI-DialogBox-Header'
local BUTTON_UP='Interface\\Buttons\\UI-Panel-Button-Up'
local BUTTON_DOWN='Interface\\Buttons\\UI-Panel-Button-Down'
local BUTTON_HOVER='Interface\\Buttons\\UI-Panel-Button-Highlight'
local FOREVER_BOX='UI-HUD-ActionBar-Frame'
-- Polestar's Forever look also uses the client's inner-panel corners, not
-- Classic dialog borders or the generic Modern square at the Settings inset.
local INNER={
 tl='UI-Frame-InnerTopLeft',tr='UI-Frame-InnerTopRight',
 bl='UI-Frame-InnerBotLeftCorner',br='UI-Frame-InnerBotRight',
 te='_UI-Frame-InnerTopTile',be='_UI-Frame-InnerBotTile',
 le='!UI-Frame-InnerLeftTile',re='!UI-Frame-InnerRightTile',
}
local METAL={
 tl='UI-Frame-Metal-CornerTopLeft',tr='UI-Frame-Metal-CornerTopRight',
 bl='UI-Frame-Metal-CornerBottomLeft',br='UI-Frame-Metal-CornerBottomRight',
 te='_UI-Frame-Metal-EdgeTop',be='_UI-Frame-Metal-EdgeBottom',
 le='!UI-Frame-Metal-EdgeLeft',re='!UI-Frame-Metal-EdgeRight',
}
local BRONZE={.80,.64,.42}
-- Polestar's WoW Forever look uses the client's actual Settings art, not
-- the micro-menu bronze frame repeated behind every clickable button.
local FOREVER_NAV={rest=nil,hover='Options_List_Hover',selected='Options_List_Active'}
local FOREVER_TABS={
 rest={'Options_Tab_Left','Options_Tab_Middle','Options_Tab_Right'},
 selected={'Options_Tab_Active_Left','Options_Tab_Active_Middle','Options_Tab_Active_Right'},
}
local FOREVER_LIST='common-button-list-small'
local FOREVER_LIST_HOVER='common-button-list-small-hover'
local FOREVER_SLIDER={'Minimal_SliderBar_Left','_Minimal_SliderBar_Middle','Minimal_SliderBar_Right'}
local FOREVER_THUMB='Minimal_SliderBar_Button'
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

-- Native inset corners and thin edges used by the Settings and sidebar.
-- Corner art remains its original 6x6 size (only edges stretch), and is
-- never tinted with the selected accent or duplicated when the skin changes.
function chrome:ForeverInsetRim(host,inset)
 if not host or not foreverClient() then return nil end
 for _,name in pairs(INNER) do if not getAtlas(name) then return nil end end
 local p={}
 for key,name in pairs(INNER) do
  local tx=host:CreateTexture(nil,'ARTWORK',nil,2)
  tx:SetAtlas(name,false)
  tx:SetVertexColor(1,1,1,1)
  p[key]=tx
 end
 inset=inset or 0
 local c=6
 p.tl:SetPoint('TOPLEFT',host,'TOPLEFT',inset,-inset);p.tl:SetSize(c,c)
 p.tr:SetPoint('TOPRIGHT',host,'TOPRIGHT',-inset,-inset);p.tr:SetSize(c,c)
 p.bl:SetPoint('BOTTOMLEFT',host,'BOTTOMLEFT',inset,inset);p.bl:SetSize(c,c)
 p.br:SetPoint('BOTTOMRIGHT',host,'BOTTOMRIGHT',-inset,inset);p.br:SetSize(c,c)
 p.te:SetHeight(3);p.be:SetHeight(3);p.le:SetWidth(3);p.re:SetWidth(3)
 p.te:SetPoint('TOPLEFT',p.tl,'TOPRIGHT');p.te:SetPoint('TOPRIGHT',p.tr,'TOPLEFT')
 p.be:SetPoint('BOTTOMLEFT',p.bl,'BOTTOMRIGHT');p.be:SetPoint('BOTTOMRIGHT',p.br,'BOTTOMLEFT')
 p.le:SetPoint('TOPLEFT',p.tl,'BOTTOMLEFT');p.le:SetPoint('BOTTOMLEFT',p.bl,'TOPLEFT')
 p.re:SetPoint('TOPRIGHT',p.tr,'BOTTOMRIGHT');p.re:SetPoint('BOTTOMRIGHT',p.br,'TOPRIGHT')
 local art={pieces=p,native=true}
 function art:Show()for _,tx in pairs(p) do tx:Show() end end
 function art:Hide()for _,tx in pairs(p) do tx:Hide() end end
 art:Hide()
 return art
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
   -- Keep the source atlas colour, as Polestar does for WoW Forever.
   p[key]:SetVertexColor(1,1,1,1)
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
   local top=math.min(tl.height*k,h/2+13*k)
   local bottom=math.min(bl.height*k,h+20.5*k-top)
   local spanX=math.max(0,w+15*k-left-right)
   local spanY=math.max(0,h+20.5*k-top-bottom)
   p.tl:SetSize(left,top);uv(p.tl,tl,0,left/(tl.width*k),0,top/(tl.height*k))
   p.tr:SetSize(right,top);uv(p.tr,tr,1-right/(tr.width*k),1,0,top/(tr.height*k))
   p.bl:SetSize(left,bottom);uv(p.bl,bl,0,left/(bl.width*k),1-bottom/(bl.height*k),1)
   p.br:SetSize(right,bottom);uv(p.br,br,1-right/(br.width*k),1,1-bottom/(br.height*k),1)
   p.te:SetHeight(top);p.be:SetHeight(bottom)
   p.le:SetWidth(left);p.re:SetWidth(right)
   -- Keep each edge inside its source ATLAS coordinates. Repeating the
   -- entire sprite sheet (with U > 1) paints unrelated artwork at the corners.
   -- These 1D pieces may stretch, but the four corners NEVER stretch.
   local te,be,le,re=info.te,info.be,info.le,info.re
   uv(p.te,te,0,1,0,math.min(1,top/(te.height*k)))
   uv(p.be,be,0,1,math.max(0,1-bottom/(be.height*k)),1)
   uv(p.le,le,0,math.min(1,left/(le.width*k)),0,1)
   uv(p.re,re,math.max(0,1-right/(re.width*k)),1,0,1)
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

-- Three-piece Blizzard atlas control; only the middle stretches. The atlas
-- queries come from WoW Forever itself and work without Polestar installed.
-- Texture regions sit on the Button (not an overlay Frame), below its text.
local function hasAtlasSet(names)
 for _,name in ipairs(names) do if not getAtlas(name) then return false end end
 return true
end
local function foreverTriplet(owner,names,cap,artHeight,placement)
 if not hasAtlasSet(names) then return nil end
 local art={pieces={}}
 for i=1,3 do art.pieces[i]=owner:CreateTexture(nil,'ARTWORK',nil,2) end
 local p=art.pieces
 p[1]:SetPoint('LEFT',owner,'LEFT',3,0)
 p[3]:SetPoint('RIGHT',owner,'RIGHT',-3,0)
 p[2]:SetPoint('TOPLEFT',p[1],'TOPRIGHT');p[2]:SetPoint('BOTTOMRIGHT',p[3],'BOTTOMLEFT')
 function art:Paint(variant)
  local current=variant or names
  for i,t in ipairs(p) do
   local n=current[i]
   t:SetAtlas(n,false)
   -- These are three different atlas entries, so no frame-sized UV stretch.
   t:SetVertexColor(1,1,1,1)
  end
 end
 function art:Show()for _,t in ipairs(p) do t:Show() end end
 function art:Hide()for _,t in ipairs(p) do t:Hide() end end
 local function layout(_,w,h)
  if type(w)~='number' or w<=0 then return end
  local hh=math.min(artHeight,math.max(15,(h or artHeight)-2))
  local cw=math.min(cap,math.max(2,(w-6)/2))
  for _,t in ipairs(p) do t:SetHeight(hh) end
  p[1]:SetWidth(cw);p[3]:SetWidth(cw)
  if placement=='bottom' then
   -- Tabs sit on the Settings strip's edge, not in the middle of the row.
   p[1]:ClearAllPoints();p[3]:ClearAllPoints()
   p[1]:SetPoint('BOTTOMLEFT',owner,'BOTTOMLEFT',3,1)
   p[3]:SetPoint('BOTTOMRIGHT',owner,'BOTTOMRIGHT',-3,1)
  end
  art.width,art.height,art.cap=w,hh,cw
 end
 if owner.HookScript then owner:HookScript('OnSizeChanged',layout) end
 if owner.GetWidth and owner.GetHeight then layout(owner,owner:GetWidth(),owner:GetHeight()) end
 art:Paint(names);art:Hide()
 return art
end
local function foreverListButton(owner)
 if not (getAtlas(FOREVER_LIST) and getAtlas(FOREVER_LIST_HOVER)) then return nil end
 local a=foreverTriplet(owner,{FOREVER_LIST,FOREVER_LIST,FOREVER_LIST},14,26)
 if not a then return nil end
 -- Slice the source atlas's two 14-unit caps instead of stretching them.
 function a:Paint(hovered)
  local atlas=hovered and FOREVER_LIST_HOVER or FOREVER_LIST
  local info=getAtlas(atlas)
  if not info then return end
  local cap=math.min(14/info.width,.45)
  for i,t in ipairs(self.pieces) do t:SetAtlas(atlas,false) end
  uv(self.pieces[1],info,0,cap,0,1)
  uv(self.pieces[2],info,cap,1-cap,0,1)
  uv(self.pieces[3],info,1-cap,1,0,1)
  if hovered then
   for _,t in ipairs(self.pieces) do t:SetVertexColor(1,1,1,1) end
  else
   for _,t in ipairs(self.pieces) do t:SetVertexColor(.95,.95,.94,1) end
  end
 end
 a:Paint(false)
 return a
end
local function foreverNavButton(owner)
 if not (getAtlas(FOREVER_NAV.hover) and getAtlas(FOREVER_NAV.selected)) then return nil end
 local tx=owner:CreateTexture(nil,'ARTWORK',nil,2)
 tx:SetPoint('LEFT',owner,'LEFT',6,0)
 tx:SetPoint('RIGHT',owner,'RIGHT',-6,0)
 tx:SetHeight(22)
 tx:Hide()
 local a={texture=tx}
 function a:Paint(selected,hovered)
  if selected or hovered then
   tx:SetAtlas(selected and FOREVER_NAV.selected or FOREVER_NAV.hover,false)
   tx:SetVertexColor(1,1,1,1)
   tx:Show()
  else tx:Hide() end
 end
 function a:Hide()tx:Hide() end
 function a:Show()tx:Show() end
 return a
end
local function foreverTabButton(owner)
 if not (hasAtlasSet(FOREVER_TABS.rest) and hasAtlasSet(FOREVER_TABS.selected)) then return nil end
 local a=foreverTriplet(owner,FOREVER_TABS.rest,7,23,'bottom')
 if not a then return nil end
 function a:Paint(selected,hovered)
  -- Hover uses the game's selected-tab image, slightly muted until clicked.
  local lit=selected or hovered
  local atlas=lit and FOREVER_TABS.selected or FOREVER_TABS.rest
  for i,t in ipairs(self.pieces) do t:SetAtlas(atlas[i],false) end
  local h=lit and 26 or 23
  self.height=h
  for _,t in ipairs(self.pieces) do
   t:SetHeight(h)
   t:SetVertexColor(1,selected and 1 or hovered and .91 or 1,
    selected and 1 or hovered and .77 or 1,1)
  end
 end
 a:Paint(false)
 return a
end
local function foreverMinimalTrack(host)
 if not hasAtlasSet(FOREVER_SLIDER) then return nil end
 local a=foreverTriplet(host,FOREVER_SLIDER,11,17)
 if not a then return nil end
 -- Track endpoints must meet the real thumb: the native bar is 17px tall.
 -- Both ends stay at 11px while only the 1px middle scales with width.
 a:Show()
 return a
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
 local surfaceArt=button._shaaenForeverSurfaceArt
 if surfaceArt then
  if style=='forever' and (hovered or button._shaaenChromeSelected) then surfaceArt:Show()
  else surfaceArt:Hide() end
 end
 if button._shaaenChromeSurface then return end
 local polestar=button._shaaenPolestarButtonArt
 if style=='forever' and polestar then
  if polestar.kind=='navigation' then
   polestar:Paint(button._shaaenChromeSelected,hovered)
  elseif polestar.kind=='tab' then
   polestar:Paint(button._shaaenChromeSelected,hovered)
   polestar:Show()
  else
   polestar:Paint(hovered or pressed or button._shaaenChromeSelected)
   polestar:Show()
   if not enabled then
    for _,t in ipairs(polestar.pieces) do t:SetVertexColor(.48,.48,.48,1) end
   elseif pressed then
    for _,t in ipairs(polestar.pieces) do t:SetVertexColor(.75,.75,.75,1) end
   end
  end
 elseif button._shaaenButtonUsesForeverAtlas then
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
 button._shaaenNativeStyle=style
 button._shaaenChromeSurface=surface
 if style=='modern' or surface then
  shown(tx,false);shown(bg,true);shown(stripe,true)
  if button._shaaenForeverButtonArt then button._shaaenForeverButtonArt:Hide() end
  if button._shaaenPolestarButtonArt then button._shaaenPolestarButtonArt:Hide() end
  if button._shaaenClassicButtonArt then button._shaaenClassicButtonArt:Hide() end
  -- Appearance preview cards and accent chips are large click surfaces, not
  -- short buttons: use the REAL native inner-panel corners on hover/selection
  -- rather than stretching a 26px button image over a 215px card.
  if style=='forever' and surface and foreverClient() then
   if not button._shaaenForeverSurfaceArt then
    button._shaaenForeverSurfaceArt=self:ForeverInsetRim(button,2)
   end
   bindButtonState(button)
   refreshButtonState(button)
   if button._skinHover and button._shaaenForeverSurfaceArt then
    button._skinHover:SetAlpha(0);button._skinHover:Hide()
   elseif button._skinHover then button._skinHover:Show() end
  else
   if button._shaaenForeverSurfaceArt then button._shaaenForeverSurfaceArt:Hide() end
   if button._skinHover then button._skinHover:Show() end
  end
  -- Never call SetPushedTexture(nil) or SetHighlightTexture(nil) on Forever.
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
 local polestar
 if style=='forever' and foreverClient() then
  if not button._shaaenPolestarButtonArt then
   if role=='navigation' then polestar=foreverNavButton(button)
   elseif role=='tab' then polestar=foreverTabButton(button)
   else polestar=foreverListButton(button) end
   if polestar then polestar.kind=role or 'action';button._shaaenPolestarButtonArt=polestar end
  else polestar=button._shaaenPolestarButtonArt end
 end
 if polestar then
  paint(tx,{.074,.076,.079},role=='navigation' and .2 or .85)
  if button._shaaenForeverButtonArt then button._shaaenForeverButtonArt:Hide() end
  if button._shaaenClassicButtonArt then button._shaaenClassicButtonArt:Hide() end
  polestar:Show()
  button._shaaenButtonUsesForeverAtlas=false
 elseif useFrame then
  paint(tx,{.072,.073,.075},.98)
  if not button._shaaenForeverButtonArt then
   button._shaaenForeverButtonArt=foreverButtonFrame(button,native)
  end
  button._shaaenForeverButtonArt:Show()
  if button._shaaenClassicButtonArt then button._shaaenClassicButtonArt:Hide() end
  button._shaaenButtonUsesForeverAtlas=true
 else
  paint(tx,style=='forever' and {.085,.087,.09} or {.18,.12,.064},.85)
  if not button._shaaenClassicButtonArt then
   button._shaaenClassicButtonArt=panelButtonArt(button)
  end
  button._shaaenClassicButtonArt:Show()
  if button._shaaenForeverButtonArt then button._shaaenForeverButtonArt:Hide() end
  if button._shaaenPolestarButtonArt then button._shaaenPolestarButtonArt:Hide() end
  button._shaaenButtonUsesForeverAtlas=false
 end
 shown(bg,false);shown(stripe,false);shown(tx,true)
 -- The three pieces switch up/down/disabled art through hooked events.
 -- Do not clear Button state textures using nil; it is an invalid asset in
 -- WoW Forever. These plain addon buttons have no state textures to clear.
 -- Stop the old Modern hover from tinting through native textured buttons.
 if button._skinHover then button._skinHover:SetAlpha(0);button._skinHover:Hide() end
 bindButtonState(button)
 refreshButtonState(button)
end
function chrome:SkinFrameButton(button,style) self:SkinButton(button,style) end
function chrome:UpdateButtonState(button) if button then refreshButtonState(button) end end

-- Native ON/OFF switches share the same 68x24 geometry on every look.
-- Skin the TRACK (never the parent clickable row): the ON/OFF text remains
-- in OVERLAY and the slider thumb can move independently of the bezel.
function chrome:SkinSwitch(track,background,knob,state,style,on,skin)
 if not track or not background or not knob then return end
 style=(style=='forever' or style=='blizzard') and style or 'modern'
 if style=='modern' then
  if track._shaaenForeverSwitch then track._shaaenForeverSwitch:Hide() end
  if track._shaaenPolestarSwitch then track._shaaenPolestarSwitch:Hide() end
  if track._shaaenClassicSwitch then track._shaaenClassicSwitch:Hide() end
  background:Show()
  paint(background,on and skin.accent or {.26,.30,.37})
  paint(knob,{.97,.98,1})
  if state then state:SetTextColor(on and .16 or .96,on and .18 or .97,on and .22 or .99) end
  return
 end
 local useForever=style=='forever' and foreverClient() and getAtlas(FOREVER_BOX)
 local polestar=style=='forever' and foreverClient() and hasAtlasSet(FOREVER_SLIDER)
  and getAtlas(FOREVER_THUMB)
 local art
 if polestar then
  if not track._shaaenPolestarSwitch then
   track._shaaenPolestarSwitch=foreverMinimalTrack(track)
  end
  art=track._shaaenPolestarSwitch
  if track._shaaenForeverSwitch then track._shaaenForeverSwitch:Hide() end
  if track._shaaenClassicSwitch then track._shaaenClassicSwitch:Hide() end
  art:Show()
  for _,region in ipairs(art.pieces) do
   region:SetVertexColor(on and 1 or .73,on and .96 or .75,on and .88 or .74,1)
  end
 elseif useForever then
  if not track._shaaenForeverSwitch then
   track._shaaenForeverSwitch=foreverButtonFrame(track,useForever)
  end
  art=track._shaaenForeverSwitch
  if track._shaaenClassicSwitch then track._shaaenClassicSwitch:Hide() end
  for _,region in pairs(art.pieces) do
   region:SetVertexColor(on and 1 or .59,on and .83 or .54,on and .58 or .48,1)
  end
 else
  if track._shaaenPolestarSwitch then track._shaaenPolestarSwitch:Hide() end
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
 if polestar and knob.SetAtlas then knob:SetAtlas(FOREVER_THUMB,false);knob:SetSize(20,19)
 else knob:SetTexture('Interface\\Buttons\\UI-SliderBar-Button-Horizontal') end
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
  if parts.polestarTrack then parts.polestarTrack:Hide() end
  local thumb=slider.GetThumbTexture and slider:GetThumbTexture()
  -- Modern uses one compact, flat square: no nested inset, rim or shadow.
  -- Hide the legacy accent inset when re-skinning an existing slider.
  if parts.modernInset then parts.modernInset:Hide() end
  if thumb and thumb.SetTexture then
   thumb:SetTexture('Interface\\Buttons\\WHITE8X8')
   if thumb.SetTexCoord then thumb:SetTexCoord(0,1,0,1) end
   if thumb.SetSize then thumb:SetSize(15,15) end
   if thumb.SetVertexColor then thumb:SetVertexColor(.94,.96,1,1) end
  end
  track:Show()
  paint(track,modernColor or {.30,.35,.41})
  if track.SetHeight then track:SetHeight(parts.height>0 and parts.height or 4) end
  return
 end
 if parts.modernInset then parts.modernInset:Hide() end
 local height=math.max(10,math.min(16,slider:GetHeight() or 16))
 parts.host:SetHeight(height)
 local isForever=style=='forever' and foreverClient()
 local atlas=isForever and getAtlas(FOREVER_BOX) or nil
 local minimal=isForever and hasAtlasSet(FOREVER_SLIDER) and getAtlas(FOREVER_THUMB)
 if minimal then
  if not parts.polestarTrack then parts.polestarTrack=foreverMinimalTrack(parts.host) end
  if parts.polestarTrack then
   -- Polestar follows the Forever client's MinimalSliderWithSteppers art.
   -- Do not use the classic slider border or micro-menu bezel here.
   if parts.host.SetBackdrop then pcall(parts.host.SetBackdrop,parts.host,{}) end
   if parts.forever then parts.forever:Hide() end
   parts.host:SetHeight(17)
   parts.polestarTrack:Show()
   parts.host:Show();track:Hide()
   local thumb=slider.GetThumbTexture and slider:GetThumbTexture()
   if thumb and thumb.SetAtlas then thumb:SetAtlas(FOREVER_THUMB,false);thumb:SetSize(20,19) end
   return
  end
 end
 if parts.polestarTrack then parts.polestarTrack:Hide() end
 local thumb=slider.GetThumbTexture and slider:GetThumbTexture()
 if thumb and thumb.SetTexture then
  thumb:SetTexture('Interface\\Buttons\\UI-SliderBar-Button-Horizontal')
  if thumb.SetTexCoord then thumb:SetTexCoord(0,1,0,1) end
  if thumb.SetSize then thumb:SetSize(20,23) end
  if thumb.SetVertexColor then thumb:SetVertexColor(1,1,1,1) end
 end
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

-- FRAME's vertical content scrollbar is also a slider button. Preserve the
-- client's original vertical art in the two native looks; Modern gets the
-- same crisp square button as the horizontal sliders.
function chrome:SkinVerticalThumb(slider,style)
 if not slider or not slider.GetThumbTexture then return end
 local thumb=slider:GetThumbTexture()
 if not thumb or not thumb.SetTexture then return end
 if style=='modern' or (style~='forever' and style~='blizzard') then
  thumb:SetTexture('Interface\\Buttons\\WHITE8X8')
  if thumb.SetTexCoord then thumb:SetTexCoord(0,1,0,1) end
  -- Single unbordered square, slightly smaller than the native thumb.
  thumb:SetSize(13,13)
  if thumb.SetVertexColor then thumb:SetVertexColor(.93,.95,.99,1) end
 else
  thumb:SetTexture('Interface\\Buttons\\UI-SliderBar-Button-Vertical')
  thumb:SetSize(16,28)
  if thumb.SetVertexColor then thumb:SetVertexColor(1,1,1,1) end
 end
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
  paint(texture,{.103,.106,.112},.98)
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
   cache.foreverSettingsInset=self:ForeverInsetRim(parts.settingsBar,1)
  end
  cache.sidebarPanel=CreateFrame('Frame',nil,window)
  cache.sidebarPanel:SetPoint('TOPLEFT',window,'TOPLEFT',6,-76)
  cache.sidebarPanel:SetPoint('BOTTOMLEFT',window,'BOTTOMLEFT',6,6)
  cache.sidebarPanel:SetWidth(178)
  cache.sidebarPanel:EnableMouse(false)
  if cache.sidebarPanel.SetFrameLevel and window.GetFrameLevel then
   cache.sidebarPanel:SetFrameLevel(window:GetFrameLevel())
  end
  cache.foreverSidebarInset=self:ForeverInsetRim(cache.sidebarPanel,0)
  cache.foreverStreak=window:CreateTexture(nil,'BORDER',nil,1)
  cache.foreverStreak:SetPoint('TOPLEFT',window,'TOPLEFT',30,-16)
  cache.foreverStreak:SetPoint('TOPRIGHT',window,'TOPRIGHT',-30,-16)
  cache.foreverStreak:SetHeight(32)
  if foreverClient() and getAtlas('_UI-Frame-TopTileStreaks') then
   cache.foreverStreak:SetAtlas('_UI-Frame-TopTileStreaks',false)
  else cache.foreverStreak:SetTexture('Interface\\Buttons\\WHITE8X8') end
  cache.foreverStreak:SetVertexColor(1,1,1,.29)
  cache.settingsDivider=parts.settingsBar and parts.settingsBar:CreateTexture(nil,'BORDER') or nil
  if cache.settingsDivider then
   cache.settingsDivider:SetPoint('BOTTOMLEFT',parts.settingsBar,'BOTTOMLEFT',0,0)
   cache.settingsDivider:SetPoint('BOTTOMRIGHT',parts.settingsBar,'BOTTOMRIGHT',0,0)
   cache.settingsDivider:SetHeight(2)
   if foreverClient() and getAtlas('Options_HorizontalDivider') then
    cache.settingsDivider:SetAtlas('Options_HorizontalDivider',false)
   else cache.settingsDivider:SetColorTexture(.54,.46,.30,.8) end
  end
  window._shaaenAppearanceChrome=cache
 end
 shown(cache.forever,style=='forever')
 shown(cache.classic,style=='blizzard')
 shown(cache.header,style=='blizzard')
 shown(cache.settingsRim,style=='blizzard')
 if cache.foreverSettingsInset then
  if style=='forever' then cache.foreverSettingsInset:Show()
  else cache.foreverSettingsInset:Hide() end
 end
 if cache.foreverSidebarInset then
  if style=='forever' then cache.foreverSidebarInset:Show()
  else cache.foreverSidebarInset:Hide() end
 end
 shown(cache.foreverStreak,style=='forever')
 shown(cache.settingsDivider,style=='forever')
 if style=='forever' then
  -- The actual WoW Forever window chrome is the metal atlas, not dialog art.
  paint(parts.windowBG,{.061,.062,.066},.99)
  paint(parts.sidebar,{.089,.091,.096},.97)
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
 if style=='forever' then paint(bg,{.065,.066,.070})
 else bg:SetTexture(DIALOG_BG);bg:SetVertexColor(.70,.56,.34,1) end
 local sidebar=host:CreateTexture(nil,'BORDER')
 sidebar:SetPoint('TOPLEFT',host,'TOPLEFT',6,-8)
 sidebar:SetPoint('BOTTOMLEFT',host,'BOTTOMLEFT',6,8);sidebar:SetWidth(32)
 paint(sidebar,style=='forever' and {.095,.097,.100} or {.26,.18,.09})
 for i=1,3 do
  local nav=host:CreateTexture(nil,'ARTWORK');nav:SetSize(25,6)
  nav:SetPoint('TOPLEFT',host,'TOPLEFT',9,-21-(i-1)*15)
  local row=host:CreateTexture(nil,'ARTWORK')
  row:SetPoint('TOPLEFT',host,'TOPLEFT',47,-19-(i-1)*18)
  row:SetPoint('TOPRIGHT',host,'TOPRIGHT',-13,-19-(i-1)*18)
  row:SetHeight(13)
  if style=='forever' and foreverClient() then
   if getAtlas(i==1 and 'Options_List_Active' or 'Options_List_Hover') then
    nav:SetAtlas(i==1 and 'Options_List_Active' or 'Options_List_Hover',false)
   else paint(nav,{.54,.48,.34},i==1 and 1 or .45) end
   if getAtlas('common-button-list-small') then
    row:SetAtlas('common-button-list-small',false)
   else paint(row,{.24,.25,.26}) end
  else
   nav:SetTexture(BUTTON_UP);nav:SetVertexColor(1,.80,.62,1)
   row:SetTexture(BUTTON_UP);row:SetVertexColor(1,.77,.58,1)
  end
 end
 if style=='forever' then
  local title=host:CreateTexture(nil,'ARTWORK')
  title:SetPoint('TOPLEFT',host,'TOPLEFT',42,-7)
  title:SetPoint('TOPRIGHT',host,'TOPRIGHT',-11,-7)
  title:SetHeight(8)
  if foreverClient() and getAtlas('Options_HorizontalDivider') then
   title:SetAtlas('Options_HorizontalDivider',false)
  else paint(title,{.70,.57,.34}) end
  -- Settings tab and slider inside the thumbnail use the same Forever
  -- atlas kit as the real controls; previews are not combat-text graphics.
  local tab=host:CreateTexture(nil,'ARTWORK',nil,3)
  tab:SetPoint('TOPLEFT',host,'TOPLEFT',49,-8)
  tab:SetSize(49,12)
  if foreverClient() and getAtlas('Options_Tab_Active_Middle') then
   tab:SetAtlas('Options_Tab_Active_Middle',false)
  else paint(tab,{.50,.43,.32}) end
  local bar=CreateFrame('Frame',nil,host)
  bar:SetPoint('BOTTOMLEFT',host,'BOTTOMLEFT',50,9)
  bar:SetPoint('BOTTOMRIGHT',host,'BOTTOMRIGHT',-14,9)
  bar:SetHeight(17)
  local a=foreverClient() and foreverMinimalTrack(bar)
  if a then
   a:Show()
   if getAtlas(FOREVER_THUMB) then
    local thumb=bar:CreateTexture(nil,'ARTWORK',nil,4)
    thumb:SetAtlas(FOREVER_THUMB,false)
    thumb:SetSize(16,16)
    thumb:SetPoint('CENTER',bar,'CENTER',5,0)
   end
  else
   local generic=bar:CreateTexture(nil,'ARTWORK')
   generic:SetAllPoints(bar)
   paint(generic,{.44,.41,.35})
  end
  self:ForeverRim(host,.31):Show()
 else self:ClassicRim(host,.31):Show() end
end
return chrome
