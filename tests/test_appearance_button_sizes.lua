-- Regression: stock WoW button caps cannot stretch across wide/oversized controls.
-- All objects are headless mock UI elements; this is NOT an in-game screenshot.
local Node={}
Node.__index=Node
local function mock(kind,parent)
 local o=setmetatable({kind=kind,parent=parent,visible=true,enabled=true,hooks={},points={}},Node)
 return o
end
function Node:CreateTexture()return mock('Texture',self) end
function Node:SetTexture(file)self.file=file end
function Node:SetVertexColor(...)self.vertex={...} end
function Node:SetColorTexture(...)self.fill={...};self.file=nil end
function Node:SetTexCoord(...)self.uv={...} end
function Node:SetAllPoints()self.all=true end
function Node:SetPoint(...)self.points[#self.points+1]={...} end
function Node:SetSize(w,h)self.width=w;self.height=h end
function Node:SetWidth(w)self.width=w end
function Node:SetHeight(h)self.height=h end
function Node:GetWidth()return self.width or 0 end
function Node:GetHeight()return self.height or 0 end
function Node:EnableMouse(v)self.mouse=v end
function Node:Show()self.visible=true end
function Node:Hide()self.visible=false end
function Node:IsEnabled()return self.enabled end
function Node:SetEnabled(v)
 self.enabled=v
 local hook=self.hooks[v and 'OnEnable' or 'OnDisable']
 if hook then hook(self) end
end
function Node:HookScript(name,callback)
 local previous=self.hooks[name]
 if previous then
  assert(name=='OnSizeChanged','only separate graphic layouts may share a hook')
  self.hooks[name]=function(...)previous(...);callback(...) end
 else self.hooks[name]=callback end
end
-- WoW Forever requires a valid asset; nil is NOT a valid way to clear a state texture.
function Node:SetPushedTexture(path)
 assert(path~=nil, 'SetPushedTexture(nil) is rejected by WoW Forever')
 self.pushed=path
end
function Node:SetHighlightTexture(path)
 assert(path~=nil, 'SetHighlightTexture(nil) is rejected by WoW Forever')
 self.highlight=path
end
function Node:CreateFontString()return mock('FontString',self) end
function Node:SetFrameLevel()end
function Node:GetFrameLevel()return 5 end
function Node:SetScript(name,fn)self[name]=fn end
_G.CreateFrame=function(kind,_,parent)return mock(kind,parent) end
_G.GetBuildInfo=function()return '1.60.0',70291,'',16001,16001 end
_G.C_Texture={GetAtlasInfo=function(name)
 if name=='UI-HUD-ActionBar-Frame' then
  return {file='Interface\\Atlas\\forever',width=55,height=55,
   leftTexCoord=.1,rightTexCoord=.9,topTexCoord=.1,bottomTexCoord=.9}
 end
 return nil
end}
local chrome=assert(dofile('AppearanceChrome.lua'))
local function widget(w,h,role)
 local b=mock('Button')
 b:SetSize(w,h)
 b._shaaenChromeRole=role
 b._skinBackground=b:CreateTexture()
 b._skinStripe=b:CreateTexture()
 return b
end
local function resize(b,w,h)
 b:SetSize(w,h)
 if b.hooks.OnSizeChanged then b.hooks.OnSizeChanged(b,w,h) end
end
local forever=widget(162,43,'navigation')
chrome:SkinButton(forever,'forever')
assert(forever:GetHeight()==43 and forever:GetWidth()==162)
local fArt=assert(forever._shaaenForeverButtonArt)
assert(fArt.height==30 and fArt.width==158,'Forever header ornament must be compact inside its 43px hitbox')
assert(fArt.pieces.tl.width==12 and fArt.pieces.te.height==6)
assert(fArt.pieces.tl.parent==forever,'native artwork stays in Button frame under the OVERLAY label')
assert(fArt.holder.kind=='Texture' and fArt.holder.fill[4]==0)
assert(fArt.pieces.tl.file=='Interface\\Atlas\\forever')
assert(forever._skinBackground.visible==false,'stock chrome replaces Modern background')
assert(forever.pushed==nil and forever.highlight==nil,'stock button must not receive stretched click textures')
resize(forever,210,61)
assert(fArt.height==30 and fArt.width==206,'resize only extends the frame horizontally')
resize(forever,162,43)
forever.hooks.OnMouseDown(forever)
assert(fArt.pieces.tl.vertex[1]<.93,'pressed Forever must darken its stock art')
forever.hooks.OnMouseUp(forever)
assert(fArt.pieces.tl.vertex[1]==.93)
forever.hooks.OnEnter(forever)
assert(fArt.pieces.tl.vertex[1]==1)
forever.hooks.OnLeave(forever)
assert(fArt.pieces.tl.vertex[1]==.93)

-- Long Forever setting rows must also keep their true native Forever bezel.
local longRow=widget(499,31,'toggle')
chrome:SkinButton(longRow,'forever')
assert(longRow._shaaenForeverButtonArt and not longRow._shaaenClassicButtonArt)
assert(longRow._shaaenForeverButtonArt.height==27)
assert(longRow._shaaenForeverButtonArt.width==495)
assert(longRow._shaaenForeverButtonArt.pieces.tl.width==12,
 'native corners never stretch with the row width')

-- On Classic, each end cap keeps its intrinsic UV instead of stretching
-- the complete BUTTON_UP sprite over a 499x31 settings option.
local classic=widget(499,31,'action')
chrome:SkinButton(classic,'blizzard')
local art=assert(classic._shaaenClassicButtonArt)
assert(art.height==28 and art.width==495 and classic:GetWidth()==499)
assert(art.left.uv[1]==0 and art.left.uv[2]==.09375)
assert(art.middle.uv[1]==.09375 and art.middle.uv[2]==.53125)
assert(art.right.uv[1]==.53125 and art.right.uv[2]==.625)
assert(art.middle.uv[4]==.6875)
assert(art.left.file=='Interface\\Buttons\\UI-Panel-Button-Up')
assert(art.left.parent==classic and art.middle.parent==classic and art.right.parent==classic,
 'Classic artwork must be beneath OVERLAY button text')
classic.hooks.OnMouseDown(classic)
assert(art.left.file=='Interface\\Buttons\\UI-Panel-Button-Down')
assert(art.middle.file==art.left.file and art.right.file==art.left.file)
classic.hooks.OnMouseUp(classic)
assert(art.left.file=='Interface\\Buttons\\UI-Panel-Button-Up')
classic:SetEnabled(false)
assert(art.left.file=='Interface\\Buttons\\UI-Panel-Button-Disabled')
classic:SetEnabled(true)
assert(art.left.file=='Interface\\Buttons\\UI-Panel-Button-Up')
resize(classic,700,34)
assert(art.width==696 and art.height==30 and classic:GetWidth()==700)
assert(art.cap<17)
local earlier=classic.hooks.OnMouseDown
chrome:SkinButton(classic,'blizzard')
assert(classic.hooks.OnMouseDown==earlier,'style refresh must not add event hooks')

-- Even the 43px-high navigation rows use a visually capped 30px Classic button.
local navClassic=widget(162,43,'navigation')
chrome:SkinButton(navClassic,'blizzard')
assert(navClassic._shaaenClassicButtonArt.height==30)
assert(navClassic:GetHeight()==43)

-- The Appearance cards and 58px swatches are panels, NOT giant buttons.
for _,entry in ipairs({{154,215,'surface'},{91,58,'swatch'}}) do
 local card=widget(entry[1],entry[2],entry[3])
 chrome:SkinButton(card,'forever')
 assert(card._skinBackground.visible==true and card._skinStripe.visible==true)
 assert(card._shaaenNativeButton==nil and card._shaaenForeverButtonArt==nil)
 chrome:SkinButton(card,'blizzard')
 assert(card._shaaenClassicButtonArt==nil)
end

chrome:SkinButton(classic,'modern')
assert(art.left.visible==false and art.middle.visible==false and art.right.visible==false)
assert(classic._skinBackground.visible==true and classic._skinStripe.visible==true)
assert(classic.pushed==nil and classic.highlight==nil)
chrome:SkinButton(classic,'forever')
assert(classic._shaaenForeverButtonArt and classic._shaaenForeverButtonArt.pieces.tl.visible==true
 and art.left.visible==false and classic:GetWidth()==700)
_G.GetBuildInfo=function()return '12.0.0',1,'',120000,120000 end
local fallback=widget(140,32,'navigation')
chrome:SkinButton(fallback,'forever')
assert(not fallback._shaaenForeverButtonArt and fallback._shaaenClassicButtonArt,
 'non-Forever clients use supported panel button slices')
print('PASS appearance button sizes: Forever compact native rim, Classic 3-slice, resize, disabled/pressed, cards and Modern restore')
