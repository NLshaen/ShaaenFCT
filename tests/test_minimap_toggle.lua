-- Minimap click behavior regression, without a WoW client.
local frames={}
local Frame={}
Frame.__index=function(t,k)
 if Frame[k] then return Frame[k] end
 if type(k)=='string' and k:sub(1,1)=='_' then return nil end
 return function()return nil end
end
function Frame:SetSize(w,h)self.w=w;self.h=h end
function Frame:CreateTexture(layer)local o=setmetatable({kind='Texture',parent=self,layer=layer},Frame);frames[#frames+1]=o;return o end
function Frame:CreateFontString()local o=setmetatable({kind='FontString',parent=self},Frame);frames[#frames+1]=o;return o end
function Frame:SetTexture(path)self.texture=path end
function Frame:SetText(value)self.text=value end
function Frame:SetScript(key,fn)self.scripts[key]=fn end
function Frame:GetScript(key)return self.scripts[key] end
function Frame:RegisterEvent(event)self.events[event]=true end
function Frame:UnregisterEvent(event)self.events[event]=nil end
function Frame:GetFrameLevel()return 10 end
function Frame:Show()self.shown=true end
function Frame:Hide()self.shown=false end
function Frame:IsShown()return self.shown end
function Frame:SetPoint(...)self.point={...} end
function Frame:ClearAllPoints()self.point=nil end
local function create(kind,name,parent)
 local f=setmetatable({kind=kind,name=name,parent=parent,scripts={},events={},shown=false},Frame)
 frames[#frames+1]=f
 return f
end
CreateFrame=create
UIParent=create('Frame','UIParent')
Minimap=create('Frame','Minimap',UIParent)
shaaenFCTDB={minimapHidden=false}
local open=false
local count=0
_G.ShaaenFCTToggleSettings=function()
 open=not open;count=count+1
 return true
end
local fallback=0
SlashCmdList={SHAAENFCT=function(msg)if msg=='' then fallback=fallback+1 end end}
assert(loadfile('./LogoAssets.lua'))()
assert(loadfile('./Integration.lua'))('shaaenFCT')
local loader,icon
for _,f in ipairs(frames) do
 if f.events.PLAYER_LOGIN then loader=f end
end
assert(loader and loader.scripts.OnEvent)
loader.scripts.OnEvent(loader,'PLAYER_LOGIN')
for _,f in ipairs(frames) do
 if f.name=='shaaenFCTMinimapButton' then icon=f end
end
assert(icon and icon.scripts.OnClick and icon.w==32)
local circular,native,square=false,false,false
for _,f in ipairs(frames) do
 if f.parent==icon and f.texture=='Interface\\AddOns\\ShaaenFCT\\Textures\\NLMinimapEmber.tga' then circular=true end
 if f.parent==icon and f.texture=='Interface\\Minimap\\MiniMap-TrackingBorder' then native=true end
 if f.parent==icon and f.texture=='Interface\\Buttons\\WHITE8X8' then square=true end
end
assert(circular and native and not square,'minimap must have circular art, native ring, no square background')
-- Changing the UI preset updates the minimap artwork in-place, without
-- changing click/drag behavior or adding another button or icon texture.
shaaenFCTDB.uiColorStyle='glacier'
_G.ShaaenFCTRefreshMinimapLogo()
assert(icon._nlLogoTexture.texture=='Interface\\AddOns\\ShaaenFCT\\Textures\\NLMinimapGlacier.tga')
_G.ShaaenFCTRefreshMinimapLogo('graphite')
assert(icon._nlLogoTexture.texture=='Interface\\AddOns\\ShaaenFCT\\Textures\\NLMinimapGraphite.tga')

icon.scripts.OnMouseDown(icon,'LeftButton')
icon.scripts.OnClick(icon,'LeftButton');assert(open and count==1)
icon.scripts.OnMouseDown(icon,'LeftButton')
icon.scripts.OnClick(icon,'LeftButton');assert(not open and count==2)
-- An external close (ESC or bottom Close button) should not desynchronize clicks.
open=false
icon.scripts.OnMouseDown(icon,'LeftButton')
icon.scripts.OnClick(icon,'LeftButton');assert(open and count==3)
icon.scripts.OnDragStart(icon);icon.scripts.OnDragStop(icon)
icon.scripts.OnClick(icon,'LeftButton');assert(open and count==3,'drag must not toggle settings')
icon.scripts.OnMouseDown(icon,'LeftButton')
icon.scripts.OnClick(icon,'LeftButton');assert(not open and count==4)
_G.ShaaenFCTToggleSettings=nil
icon.scripts.OnMouseDown(icon,'LeftButton')
icon.scripts.OnClick(icon,'LeftButton');assert(fallback==1,'legacy slash toggle fallback missing')
print('PASS minimap: native ring, circular art, reliable open/close, drag suppression and fallback')
