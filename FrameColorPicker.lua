-- ShaaenFCT: custom FRAME color picker. Original implementation, standalone,
-- and deliberately independent from other addons or protected combat values.
-- One lazy popup is shared between every normal, critical and channel swatch.
local manager=_G.ShaaenFCTFrameManager
if not manager then return end

local min,max,floor,format=math.min,math.max,math.floor,string.format
local fallbackSkin={accent={1,.59,.30},soft={1,.77,.54},window={.067,.078,.094},
 sidebar={.080,.092,.113},button={.135,.15,.19},hover={.85,.42,.15}}
local function currentSkin()
 return manager.GetUISkin and manager:GetUISkin() or fallbackSkin
end
local function clamp(v) return max(0,min(1,v or 0)) end
local function rgb(h,s,v)
 h=(h or 0)%1;s=clamp(s);v=clamp(v)
 local i=floor(h*6);local f=h*6-i
 local p,q,t=v*(1-s),v*(1-f*s),v*(1-(1-f)*s)
 if i==0 then return v,t,p elseif i==1 then return q,v,p
 elseif i==2 then return p,v,t elseif i==3 then return p,q,v
 elseif i==4 then return t,p,v else return v,p,q end
end
local function hsv(r,g,b)
 r=clamp(r);g=clamp(g);b=clamp(b)
 local hi=max(r,g,b);local lo=min(r,g,b);local delta=hi-lo
 local h=0
 if delta>0 then
  if hi==r then h=((g-b)/delta)%6/6
  elseif hi==g then h=((b-r)/delta+2)/6
  else h=((r-g)/delta+4)/6 end
 end
 return h,hi==0 and 0 or delta/hi,hi
end
local function hex(c)
 return format('#%02X%02X%02X',floor(clamp(c[1])*255+.5),floor(clamp(c[2])*255+.5),floor(clamp(c[3])*255+.5))
end
local function fromHex(value)
 if type(value)~='string' then return nil end
 value=value:gsub('^%s*#?',''):gsub('%s+$','')
 if #value==3 and value:match('^%x%x%x$') then
  value=value:sub(1,1):rep(2)..value:sub(2,2):rep(2)..value:sub(3,3):rep(2)
 end
 if #value~=6 or not value:match('^%x%x%x%x%x%x$') then return nil end
 return {tonumber(value:sub(1,2),16)/255,tonumber(value:sub(3,4),16)/255,tonumber(value:sub(5,6),16)/255}
end
local function color(tex,c,a)
 if tex.SetColorTexture then tex:SetColorTexture(c[1],c[2],c[3],a or 1)
 else tex:SetTexture('Interface\\Buttons\\WHITE8X8');tex:SetVertexColor(c[1],c[2],c[3],a or 1) end
end
local function label(parent,value,size,role)
 local f=parent:CreateFontString(nil,'OVERLAY','GameFontNormal')
 local ok,worked=pcall(f.SetFont,f,'Fonts\\ARIALN.TTF',size or 12,'OUTLINE')
 if not ok or worked==false then pcall(f.SetFont,f,'Fonts\\FRIZQT__.TTF',size or 12,'OUTLINE') end
 f:SetText(value)
 f:SetTextColor(.93,.94,.97)
 if manager.StyleText then manager:StyleText(f,role or 'normal',size or 12) end
 return f
end
local function block(parent,w,h,c)
 local f=CreateFrame('Frame',nil,parent);f:SetSize(w,h)
 local tx=f:CreateTexture(nil,'BACKGROUND');tx:SetAllPoints();color(tx,c or {.12,.14,.18})
 if manager.StyleFill then manager:StyleFill(tx,'window',.99) end
 f._color=tx
 return f
end
local function button(parent,value,w,action)
 local b=CreateFrame('Button',nil,parent);b:SetSize(w or 96,28)
 local fill=b:CreateTexture(nil,'BACKGROUND');fill:SetAllPoints();color(fill,{.18,.20,.25})
 local t=label(b,value,11);t:SetPoint('CENTER')
 b:SetScript('OnClick',action)
 b._bg=fill;b._text=t
 if manager.StyleButton then
  manager:StyleButton(b,t,function() return value=='APPLY COLOR' end,11)
 else
  b:SetScript('OnEnter',function()color(fill,currentSkin().hover)end)
  b:SetScript('OnLeave',function()color(fill,currentSkin().button)end)
 end
 return b
end
local function entry(parent,width,value)
 local e=CreateFrame('EditBox',nil,parent)
 e:SetSize(width,25);e:SetAutoFocus(false)
 e:SetFont('Fonts\\ARIALN.TTF',12,'OUTLINE')
 e:SetTextColor(1,.94,.83)
 if e.SetTextInsets then e:SetTextInsets(6,6,0,0) end
 if e.SetMaxLetters then e:SetMaxLetters(8) end
 local bg=e:CreateTexture(nil,'BACKGROUND');bg:SetAllPoints();color(bg,{.10,.12,.16})
 if manager.StyleFill then manager:StyleFill(bg,'window',1) end
 if manager.StyleText then manager:StyleText(e,'normal',12) end
 e:SetText(value or '')
 return e
end
local recent={}
local popup
function manager:RefreshFrameColorPickerTheme()
 if popup and popup:IsShown() and self.ApplyFrameTheme then
  -- Entries are registered with StyleText/StyleFill/StyleButton/StyleSwatch;
  -- ApplyFrameTheme already recolors them, so no nested refresh is needed.
  popup._lastSkin=self:GetUISkin()
 end
end
local function build()
 local p=CreateFrame('Frame',nil,UIParent)
 p:SetSize(397,427);p:SetPoint('CENTER',UIParent,'CENTER',0,0)
 p:SetFrameStrata('FULLSCREEN_DIALOG');p:EnableMouse(true)
 if p.SetFrameLevel then p:SetFrameLevel(500) end
 p.base=block(p,397,427,{.075,.086,.11});p.base:SetAllPoints(p)
 local top=p:CreateTexture(nil,'ARTWORK');top:SetPoint('TOPLEFT');top:SetPoint('TOPRIGHT');top:SetHeight(3)
 color(top,{1,.58,.25})
 if manager.StyleSlider then manager:StyleSlider(top,true) end
 local title=label(p,'SHAAENFCT  /  COLOR PICKER',17,'title')
 title:SetPoint('TOPLEFT',p,'TOPLEFT',18,-16)
 local sub=label(p,'Saturation & brightness',11,'muted')
 sub:SetPoint('TOPLEFT',p,'TOPLEFT',18,-47)
 local map=CreateFrame('Frame',nil,p);map:SetSize(231,154);map:SetPoint('TOPLEFT',p,'TOPLEFT',18,-74)
 map:EnableMouse(true)
 local tiles={}
 local NX,NY=21,14
 for yi=1,NY do
  for xi=1,NX do
   local tile=map:CreateTexture(nil,'ARTWORK')
   tile:SetSize(11,11)
   tile:SetPoint('TOPLEFT',map,'TOPLEFT',(xi-1)*11,-(yi-1)*11)
   tiles[#tiles+1]={texture=tile,x=(xi-.5)/NX,v=1-(yi-.5)/NY}
  end
 end
 local point=map:CreateTexture(nil,'OVERLAY')
 point:SetTexture('Interface\\Buttons\\WHITE8X8');point:SetVertexColor(1,1,1)
 point:SetSize(9,9)
 local hueBar=CreateFrame('Frame',nil,p)
 hueBar:SetSize(24,154);hueBar:SetPoint('TOPLEFT',map,'TOPRIGHT',12,0);hueBar:EnableMouse(true)
 for yi=1,14 do
  local line=hueBar:CreateTexture(nil,'ARTWORK');line:SetSize(24,11)
  line:SetPoint('TOPLEFT',hueBar,'TOPLEFT',0,-(yi-1)*11)
  local r,g,b=rgb((yi-.5)/14,1,1);color(line,{r,g,b})
 end
 local hueMark=hueBar:CreateTexture(nil,'OVERLAY');hueMark:SetSize(32,3)
 hueMark:SetTexture('Interface\\Buttons\\WHITE8X8');hueMark:SetVertexColor(1,1,1)
 local oldCaption=label(p,'PREVIOUS',10,'muted');oldCaption:SetPoint('TOPLEFT',p,'TOPLEFT',299,-78)
 local currentCaption=label(p,'NEW',10,'muted');currentCaption:SetPoint('TOPLEFT',p,'TOPLEFT',299,-134)
 p.oldTex=p:CreateTexture(nil,'ARTWORK');p.oldTex:SetSize(79,29);p.oldTex:SetPoint('TOPLEFT',p,'TOPLEFT',298,-94)
 p.newTex=p:CreateTexture(nil,'ARTWORK');p.newTex:SetSize(79,29);p.newTex:SetPoint('TOPLEFT',p,'TOPLEFT',298,-151)
 local hexTitle=label(p,'HEX',11);hexTitle:SetPoint('TOPLEFT',p,'TOPLEFT',18,-243)
 local hexInput=entry(p,113,'#FFFFFF');hexInput:SetPoint('TOPLEFT',p,'TOPLEFT',18,-260)
 local rgbTitle=label(p,'RGB (0-255)',11);rgbTitle:SetPoint('TOPLEFT',p,'TOPLEFT',147,-243)
 local rgbInputs={}
 for i=1,3 do
  local input=entry(p,50,'255');input:SetPoint('TOPLEFT',p,'TOPLEFT',147+(i-1)*59,-260)
  rgbInputs[i]=input
 end
 local notice=label(p,'Enter a HEX or RGB color to apply.',10,'muted')
 notice:SetPoint('TOPLEFT',p,'TOPLEFT',18,-294)
 local recents=label(p,'RECENT',11,'accent');recents:SetPoint('TOPLEFT',p,'TOPLEFT',18,-315)
 local chips={}
 for i=1,5 do
  local b=CreateFrame('Button',nil,p);b:SetSize(34,20);b:SetPoint('TOPLEFT',p,'TOPLEFT',78+(i-1)*44,-311)
  local tx=b:CreateTexture(nil,'ARTWORK');tx:SetAllPoints()
  chips[i]={button=b,texture=tx}
  if manager.StyleSwatch then manager:StyleSwatch(b) end
 end
 local themeCaption=label(p,'UI PRESETS',11,'accent')
 themeCaption:SetPoint('TOPLEFT',p,'TOPLEFT',18,-349)
 local presetColors={
  {name='Ember',value={1,.59,.30}},
  {name='Glacier',value={.34,.72,1}},
  {name='Emerald',value={.33,.87,.62}},
  {name='Amethyst',value={.78,.58,1}},
  {name='Graphite',value={.84,.87,.92}},
 }
 local presetChips={}
 for i,preset in ipairs(presetColors) do
  local swatch=CreateFrame('Button',nil,p)
  swatch:SetSize(34,21)
  swatch:SetPoint('TOPLEFT',p,'TOPLEFT',103+(i-1)*44,-344)
  local tx=swatch:CreateTexture(nil,'ARTWORK');tx:SetAllPoints()
  color(tx,preset.value)
  swatch:SetScript('OnClick',function()p:SetCurrentColor(preset.value)end)
  if manager.StyleSwatch then manager:StyleSwatch(swatch) end
  presetChips[#presetChips+1]={button=swatch,hex=hex(preset.value),name=preset.name}
 end
 local cancel=button(p,'CANCEL',108,function()
  if p._callback and p._previous then p._callback({p._previous[1],p._previous[2],p._previous[3]}) end
  p:Hide()
 end)
 cancel:SetPoint('BOTTOMLEFT',p,'BOTTOMLEFT',18,15)
 local apply=button(p,'APPLY COLOR',138,function()
  local c=p._chosen
  if c then
   for i=#recent,1,-1 do if hex(recent[i])==hex(c) then table.remove(recent,i) end end
   table.insert(recent,1,{c[1],c[2],c[3]})
   while #recent>5 do table.remove(recent) end
  end
  p:Hide()
 end)
 apply:SetPoint('BOTTOMRIGHT',p,'BOTTOMRIGHT',-18,15)
 p._controls={hex=hexInput,rgb=rgbInputs,tiles=tiles,hue=hueBar,point=point,hueMark=hueMark,notice=notice,chips=chips,presetChips=presetChips}
 function p:SetCurrentColor(c,external)
  local r,g,b=clamp(c[1]),clamp(c[2]),clamp(c[3])
  local previousHue=self._h or 0
  local h,s,v=hsv(r,g,b)
  self._h=(s==0 and previousHue or h);self._s=s;self._v=v
  self._chosen={r,g,b}
  color(self.newTex,self._chosen)
  hexInput:SetText(hex(self._chosen))
  for i=1,3 do rgbInputs[i]:SetText(tostring(floor(self._chosen[i]*255+.5))) end
  for _,tile in ipairs(tiles) do
   local cr,cg,cb=rgb(self._h,tile.x,tile.v)
   color(tile.texture,{cr,cg,cb})
  end
  point:ClearAllPoints();point:SetPoint('CENTER',map,'BOTTOMLEFT',s*231,v*154)
  hueMark:ClearAllPoints();hueMark:SetPoint('CENTER',hueBar,'TOP',0,-self._h*154)
  if not external and self._callback then self._callback({r,g,b}) end
 end
 local function chosenByHSV(h,s,v)
  local r,g,b=rgb(h,s,v)
  p:SetCurrentColor({r,g,b})
 end
 local function position(frame)
  if type(GetCursorPosition)~='function' or not frame.GetLeft or not frame.GetBottom then return nil end
  local scale=frame.GetEffectiveScale and frame:GetEffectiveScale() or 1
  local x,y=GetCursorPosition();local left,bottom=frame:GetLeft(),frame:GetBottom()
  if type(x)~='number' or type(y)~='number' or type(left)~='number' or type(bottom)~='number' then return nil end
  return clamp((x/scale-left)/frame:GetWidth()),clamp((y/scale-bottom)/frame:GetHeight())
 end
 local function updateMap()
  local s,v=position(map)
  if s then chosenByHSV(p._h,s,v) end
 end
 local function updateHue()
  local _,bottomToTop=position(hueBar)
  if bottomToTop then chosenByHSV(1-bottomToTop,p._s,p._v) end
 end
 local function attachDrag(frame,fn)
  frame:SetScript('OnMouseDown',function(_,mouse)
   if mouse and mouse~='LeftButton' then return end
   fn();frame:SetScript('OnUpdate',function()
    if type(IsMouseButtonDown)=='function' and not IsMouseButtonDown('LeftButton') then
     frame:SetScript('OnUpdate',nil);return
    end
    fn()
   end)
  end)
  frame:SetScript('OnMouseUp',function()frame:SetScript('OnUpdate',nil)end)
  frame:SetScript('OnHide',function()frame:SetScript('OnUpdate',nil)end)
 end
 attachDrag(map,updateMap);attachDrag(hueBar,updateHue)
 hexInput:SetScript('OnEnterPressed',function(self)
  local new=fromHex(self:GetText())
  if new then p:SetCurrentColor(new);notice:SetText('Color updated - choose Apply Color to confirm.')
  else notice:SetText('Use a valid 3- or 6-digit HEX code.');self:SetText(hex(p._chosen)) end
  self:ClearFocus()
 end)
 hexInput:SetScript('OnEscapePressed',function(self) self:SetText(hex(p._chosen));self:ClearFocus() end)
 local function setRGB()
  local c={}
  for i=1,3 do
   local n=tonumber(rgbInputs[i]:GetText())
   if not n or n<0 or n>255 then
    notice:SetText('RGB values must be between 0 and 255.');return
   end
   c[i]=floor(n+.5)/255
  end
  p:SetCurrentColor(c);notice:SetText('RGB updated - choose Apply Color to confirm.')
 end
 for i=1,3 do
  rgbInputs[i]:SetScript('OnEnterPressed',function(self)setRGB();self:ClearFocus()end)
  rgbInputs[i]:SetScript('OnEscapePressed',function(self)
   self:SetText(tostring(floor(p._chosen[i]*255+.5)));self:ClearFocus()
  end)
 end
 for i,chip in ipairs(chips) do
  chip.button:SetScript('OnClick',function()
   if recent[i] then p:SetCurrentColor(recent[i]) end
  end)
 end
 function p:ShowRecent()
  for i,chip in ipairs(chips) do
   if recent[i] then chip.button:Show();color(chip.texture,recent[i])
   else chip.button:Hide() end
  end
 end
 function p:Open(value,callback)
  local c={clamp(value[1]),clamp(value[2]),clamp(value[3])}
  self._previous=c;self._callback=callback
  color(self.oldTex,c)
  self:SetCurrentColor(c,true);self:ShowRecent()
  notice:SetText('Choose a color, then Apply or Cancel.')
  self:Show()
 end
 p:Hide()
 return p
end
function manager:CloseFrameColorPicker(cancel)
 if popup and popup:IsShown() then
  local callback=popup._callback
  local previous=popup._previous
  popup._callback=nil
  popup:Hide()
  if cancel and callback and previous then
   callback({previous[1],previous[2],previous[3]})
  end
 end
end
function manager:OpenFrameColorPicker(value,onChange)
 if type(value)~='table' or type(onChange)~='function' then return end
 if not popup then popup=build() end
 if popup:IsShown() then
  if popup._callback and popup._previous then
   popup._callback({popup._previous[1],popup._previous[2],popup._previous[3]})
  end
  popup:Hide()
 end
 popup:Open(value,onChange)
 self._frameColorPicker=popup
end
-- Pure utility exports make conversion testable on every supported client.
manager.FrameColorToHex=hex
manager.FrameHexToColor=fromHex
manager.FrameHSVtoRGB=rgb
manager.FrameRGBtoHSV=hsv
