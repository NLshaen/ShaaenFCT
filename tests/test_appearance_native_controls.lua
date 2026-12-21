-- Native appearance controls regression: WoW Forever, Classic Blizzard,
-- and a clean return to Modern without changing control geometry or values.
local Node={}
Node.__index=Node
local function mock(kind,parent)
 return setmetatable({kind=kind,parent=parent,width=0,height=0,visible=true,hooks={}},Node)
end
function Node:CreateTexture()return mock('Texture',self) end
function Node:CreateFontString()return mock('FontString',self) end
function Node:SetTexture(file)self.file=file;self.fill=nil end
function Node:SetVertexColor(...)self.vertex={...} end
function Node:SetColorTexture(...)self.fill={...};self.file=nil end
function Node:SetTexCoord(...)self.uv={...} end
function Node:SetAllPoints()self.all=true end
function Node:SetPoint(...)self.point={...} end
function Node:SetSize(w,h)self.width=w;self.height=h end
function Node:SetWidth(w)self.width=w end
function Node:SetHeight(h)self.height=h end
function Node:GetWidth()return self.width end
function Node:GetHeight()return self.height end
function Node:GetFrameLevel()return 10 end
function Node:SetFrameLevel()end
function Node:SetBackdrop(data)self.backdrop=data end
function Node:SetBackdropColor(...)self.backdropColor={...} end
function Node:SetBackdropBorderColor(...)self.backdropBorderColor={...} end
function Node:EnableMouse()end
function Node:Hide()self.visible=false end
function Node:Show()self.visible=true end
function Node:SetText(t)self.text=t end
function Node:SetTextColor(...)self.textColor={...} end
function Node:HookScript(name,callback)
 local previous=self.hooks[name]
 if previous then
  assert(name=='OnSizeChanged','a state hook may not be duplicated')
  self.hooks[name]=function(...)previous(...);callback(...) end
 else self.hooks[name]=callback end
end
_G.CreateFrame=function(kind,_,parent)return mock(kind,parent) end
_G.GetBuildInfo=function()return '1.60.0',70291,'',16001,16001 end
_G.C_Texture={GetAtlasInfo=function(name)
 if name=='UI-HUD-ActionBar-Frame' then return {
  file='Interface\\Atlas\\forever',width=55,height=55,
  leftTexCoord=.1,rightTexCoord=.9,topTexCoord=.1,bottomTexCoord=.9} end
 return nil
end}
local chrome=assert(dofile('AppearanceChrome.lua'))
local base={accent={1,.59,.30}}
local track=mock('Frame');track:SetSize(68,24)
local background=track:CreateTexture()
local knob=track:CreateTexture();knob:SetSize(19,19)
local state=track:CreateFontString()
chrome:SkinSwitch(track,background,knob,state,'forever',true,base)
assert(track._shaaenForeverSwitch and track._shaaenForeverSwitch.pieces.tl.file=='Interface\\Atlas\\forever')
assert(background.visible==false and knob.file=='Interface\\Buttons\\UI-SliderBar-Button-Horizontal')
assert(state.textColor[1]==1 and track.width==68 and track.height==24)
local art=track._shaaenForeverSwitch
local pieces=art.pieces.tl
chrome:SkinSwitch(track,background,knob,state,'forever',false,base)
assert(track._shaaenForeverSwitch==art and pieces.vertex[1]<.7,'do not leak/duplicate art on refresh')
chrome:SkinSwitch(track,background,knob,state,'blizzard',true,base)
assert(track._shaaenClassicSwitch and not art.pieces.tl.visible)
assert(track._shaaenClassicSwitch.left.file=='Interface\\Buttons\\UI-Panel-Button-Down')
chrome:SkinSwitch(track,background,knob,state,'blizzard',false,base)
assert(track._shaaenClassicSwitch.left.file=='Interface\\Buttons\\UI-Panel-Button-Up')
chrome:SkinSwitch(track,background,knob,state,'modern',true,base)
assert(background.visible and background.fill and knob.fill,'Modern restores flat toggle and thumb')
assert(track._shaaenClassicSwitch.left.visible==false)

local slider=mock('Slider');slider:SetSize(236,16)
local bar=slider:CreateTexture();bar:SetHeight(4)
chrome:SkinSlider(slider,bar,'forever',{.29,.32,.38})
local parts=assert(slider._shaaenNativeSlider)
assert(parts.host.backdrop.bgFile=='Interface\\Buttons\\UI-SliderBar-Background')
assert(parts.host.backdrop.tile and parts.host.backdrop.tileSize==8, 'stock background must tile, not stretch')
assert(parts.host.backdrop.edgeFile==nil, 'Forever uses its own bronze border instead of Classic')
assert(parts.forever and parts.forever.pieces.tl.file=='Interface\\Atlas\\forever', 'Forever must use client atlas')
assert(parts.forever.holder.height<=14 and parts.host.height==16, 'native slider ornaments must not exceed slider hitbox')
assert(bar.visible==false and parts.host.visible, 'no Modern flat bar behind native track')
slider:SetWidth(430)
slider.hooks.OnSizeChanged(slider,430,16)
assert(parts.forever.width==430 and parts.forever.height<=14 and slider.width==430, 'Forever width resizes without warping edges')
chrome:SkinSlider(slider,bar,'blizzard',{.29,.32,.38})
assert(slider._shaaenNativeSlider==parts, 'no duplicated native slider art')
assert(parts.host.backdrop.edgeFile=='Interface\\Buttons\\UI-SliderBar-Border', 'Classic uses actual stock border')
assert(parts.host.backdrop.tile and parts.host.backdrop.edgeSize==8, 'Classic must use Blizzard BackdropTemplate tiling')
assert(parts.forever.pieces.tl.visible==false and bar.visible==false, 'Forever bronze art must be hidden in Classic')
assert(slider.width==430 and parts.host.height==16)
chrome:SkinSlider(slider,bar,'modern',{.29,.32,.38})
assert(bar.fill and not bar.file and bar.height==4 and bar.visible and not parts.host.visible)
-- This mock has no thumb; ensure skinning adds no decorative inset anyway.
assert(parts.modernInset==nil, 'Modern cannot add a decorative thumb border')
assert(not parts.forever.pieces.tl.visible, 'Modern must not retain native trim')
-- Without a BackdropTemplate, the original Blizzard texture is a safe fallback.
parts.host.SetBackdrop=false
chrome:SkinSlider(slider,bar,'blizzard',{.29,.32,.38})
assert(bar.file=='Interface\\Buttons\\UI-SliderBar-Background' and not parts.host.visible)
chrome:SkinSlider(slider,bar,'modern',{.29,.32,.38})
assert(bar.fill and bar.visible)
print('PASS native appearance controls: Forever and Blizzard ON/OFF, native sliders, Modern restoration')
