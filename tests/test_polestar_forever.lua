-- Polestar-style WoW Forever: mock all client Settings atlas names, then
-- exercise live skin changes. Art must remain native and independent of Polestar.
local Node={}
Node.__index=Node
local function mock(kind,parent)
 return setmetatable({kind=kind,parent=parent,width=164,height=34,visible=true,hooks={}},Node)
end
function Node:CreateTexture()return mock('Texture',self) end
function Node:CreateFontString()return mock('FontString',self) end
function Node:SetTexture(file)self.file=file;self.atlas=nil end
function Node:SetAtlas(name)self.atlas=name;self.file=nil end
function Node:SetVertexColor(...)self.vertex={...} end
function Node:SetColorTexture(...)self.fill={...};self.file=nil end
function Node:SetTexCoord(...)self.uv={...} end
function Node:SetAllPoints()self.all=true end
function Node:SetPoint(...)self.point={...} end
function Node:ClearAllPoints()self.point=nil end
function Node:SetSize(w,h)self.width=w;self.height=h end
function Node:SetWidth(w)self.width=w end
function Node:SetHeight(h)self.height=h end
function Node:GetWidth()return self.width end
function Node:GetHeight()return self.height end
function Node:GetFrameLevel()return 10 end
function Node:SetFrameLevel()end
function Node:SetScript(key,fn)self.hooks[key]=fn end
function Node:SetBackdrop(data)self.backdrop=data end
function Node:SetBackdropColor(...)self.backdropColor={...} end
function Node:SetBackdropBorderColor(...)self.backdropBorderColor={...} end
function Node:EnableMouse()end
function Node:Hide()self.visible=false end
function Node:Show()self.visible=true end
function Node:SetText(t)self.text=t end
function Node:SetTextColor(...)self.textColor={...} end
function Node:IsEnabled()return self.enabled~=false end
function Node:HookScript(name,callback)
 local previous=self.hooks[name]
 if previous then
  assert(name=='OnSizeChanged','native state hooks should register exactly once')
  self.hooks[name]=function(...)previous(...);callback(...) end
 else self.hooks[name]=callback end
end
_G.CreateFrame=function(kind,_,parent)return mock(kind,parent) end
_G.GetBuildInfo=function()return '1.60.1',70532,'',16001,16001 end
local wanted={
 'UI-HUD-ActionBar-Frame','_UI-Frame-TopTileStreaks','Options_HorizontalDivider',
 'Options_List_Hover','Options_List_Active',
 'Options_Tab_Left','Options_Tab_Middle','Options_Tab_Right',
 'Options_Tab_Active_Left','Options_Tab_Active_Middle','Options_Tab_Active_Right',
 'common-button-list-small','common-button-list-small-hover',
 'Minimal_SliderBar_Left','_Minimal_SliderBar_Middle','Minimal_SliderBar_Right',
 'Minimal_SliderBar_Button',
 'UI-Frame-InnerTopLeft','UI-Frame-InnerTopRight',
 'UI-Frame-InnerBotLeftCorner','UI-Frame-InnerBotRight',
 '_UI-Frame-InnerTopTile','_UI-Frame-InnerBotTile',
 '!UI-Frame-InnerLeftTile','!UI-Frame-InnerRightTile',
}
local atlases={}
for _,v in ipairs(wanted) do atlases[v]=true end
for _,k in ipairs({'UI-Frame-Metal-CornerTopLeft','UI-Frame-Metal-CornerTopRight',
 'UI-Frame-Metal-CornerBottomLeft','UI-Frame-Metal-CornerBottomRight',
 '_UI-Frame-Metal-EdgeTop','_UI-Frame-Metal-EdgeBottom',
 '!UI-Frame-Metal-EdgeLeft','!UI-Frame-Metal-EdgeRight'}) do atlases[k]=true end
_G.C_Texture={GetAtlasInfo=function(name)
 if atlases[name] then return {file='Interface\\Atlas\\'..name,width=(name=='UI-HUD-ActionBar-Frame' and 55 or 187),height=26,
  leftTexCoord=.2,rightTexCoord=.8,topTexCoord=.1,bottomTexCoord=.9} end
 return nil
end}
local chrome=assert(dofile('AppearanceChrome.lua'))
local function button(role)
 local b=mock('Button');b:SetSize(190,43);b._shaaenChromeRole=role
 b._skinBackground=b:CreateTexture();b._skinStripe=b:CreateTexture()
 b._skinHover=b:CreateTexture()
 function b._skinHover:SetAlpha(a)self.alpha=a end
 return b
end
local win=mock('Frame');win:SetSize(875,710)
local bg=win:CreateTexture();local side=win:CreateTexture()
local tabBar=mock('Frame',win);tabBar:SetSize(555,42)
local nav=button('navigation');local tab=button('tab');local action=button('action')
local parts={windowBG=bg,sidebar=side,settingsBar=tabBar,buttons={nav,tab,action}}
chrome:Apply(win,'forever',parts)
assert(bg.fill[1]<.08 and math.abs(bg.fill[1]-bg.fill[2])<.01,
 'Polestar Forever window body must be dark neutral, not warm brown')
assert(win._shaaenAppearanceChrome.forever.native)
assert(win._shaaenAppearanceChrome.forever.p.tl.vertex[1]==1,'metal corners must not be gold-tinted')
assert(win._shaaenAppearanceChrome.settingsDivider.atlas=='Options_HorizontalDivider')
assert(win._shaaenAppearanceChrome.foreverStreak.atlas=='_UI-Frame-TopTileStreaks')
local decor=win._shaaenAppearanceChrome
assert(decor.foreverSettingsInset and decor.foreverSidebarInset,
 'Forever settings strip and sidebar need matching native panel corners')
assert(decor.foreverSettingsInset.pieces.tl.atlas=='UI-Frame-InnerTopLeft' and
 decor.foreverSidebarInset.pieces.br.atlas=='UI-Frame-InnerBotRight',
 'native inner corners must be drawn without replacement art')
assert(decor.foreverSettingsInset.pieces.tl.width==6 and
 decor.foreverSettingsInset.pieces.br.height==6,
 'native inset corners must not stretch on resize')
assert(nav._shaaenPolestarButtonArt and nav._shaaenPolestarButtonArt.kind=='navigation')
assert(nav._shaaenPolestarButtonArt.texture.visible==false,'unselected list row stays dark')
nav._shaaenChromeSelected=true;chrome:UpdateButtonState(nav)
assert(nav._shaaenPolestarButtonArt.texture.atlas=='Options_List_Active')
nav._shaaenChromeSelected=false;chrome:UpdateButtonState(nav)
nav.hooks.OnEnter(nav)
assert(nav._shaaenPolestarButtonArt.texture.atlas=='Options_List_Hover')
nav.hooks.OnLeave(nav)
assert(nav._shaaenPolestarButtonArt.texture.visible==false)
assert(tab._shaaenPolestarButtonArt and tab._shaaenPolestarButtonArt.pieces[1].atlas=='Options_Tab_Left')
tab.hooks.OnEnter(tab)
assert(tab._shaaenPolestarButtonArt.pieces[1].atlas=='Options_Tab_Active_Left',
 'Forever tab hover must use native active/hover art')
tab.hooks.OnLeave(tab)
assert(tab._shaaenPolestarButtonArt.pieces[1].atlas=='Options_Tab_Left',
 'resting Forever tab art must be restored')
tab._shaaenChromeSelected=true;chrome:UpdateButtonState(tab)
assert(tab._shaaenPolestarButtonArt.pieces[1].atlas=='Options_Tab_Active_Left')
assert(tab._shaaenPolestarButtonArt.pieces[2].atlas=='Options_Tab_Active_Middle')
assert(action._shaaenPolestarButtonArt and action._shaaenPolestarButtonArt.pieces[1].atlas=='common-button-list-small')
action.hooks.OnEnter(action)
assert(action._shaaenPolestarButtonArt.pieces[1].atlas=='common-button-list-small-hover')
assert(action._shaaenPolestarButtonArt.cap==14,'native button ends must retain their size')
local surface=button('surface');surface:SetSize(190,215)
chrome:SkinButton(surface,'forever')
assert(surface._shaaenForeverSurfaceArt and not surface._shaaenForeverSurfaceArt.pieces.tl.visible,
 'native inset corners should be prepared but invisible on resting Appearance cards')
surface.hooks.OnEnter(surface)
assert(surface._shaaenForeverSurfaceArt.pieces.tl.visible and
 surface._shaaenForeverSurfaceArt.pieces.tl.atlas=='UI-Frame-InnerTopLeft',
 'Appearance card hover must use native Forever corner art')
surface.hooks.OnLeave(surface)
assert(not surface._shaaenForeverSurfaceArt.pieces.tl.visible,
 'Appearance card hover should not persist after mouse leaves')
surface._shaaenChromeSelected=true
chrome:UpdateButtonState(surface)
assert(surface._shaaenForeverSurfaceArt.pieces.tl.visible,
 'selected Appearance cards must retain native Forever chrome')
chrome:SkinButton(surface,'modern')
assert(not surface._shaaenForeverSurfaceArt.pieces.tl.visible and surface._skinHover.visible,
 'Modern appearance cards must restore original hover and no Forever corners')
local control=mock('Frame');control:SetSize(68,24)
local background=control:CreateTexture();local knob=control:CreateTexture();local state=control:CreateFontString()
chrome:SkinSwitch(control,background,knob,state,'forever',true,{accent={1,.8,.2}})
assert(control._shaaenPolestarSwitch and control._shaaenPolestarSwitch.pieces[1].atlas=='Minimal_SliderBar_Left')
assert(knob.atlas=='Minimal_SliderBar_Button' and not background.visible)
chrome:SkinSwitch(control,background,knob,state,'blizzard',false,{accent={1,.8,.2}})
assert(not control._shaaenPolestarSwitch.pieces[1].visible and knob.file)
local slider=mock('Slider');slider:SetSize(256,16)
local thumb=slider:CreateTexture()
function slider:GetThumbTexture()return thumb end
local track=slider:CreateTexture();track:SetHeight(4)
chrome:SkinSlider(slider,track,'forever',{.3,.3,.3})
local sl=slider._shaaenNativeSlider
assert(sl.polestarTrack and sl.polestarTrack.pieces[1].atlas=='Minimal_SliderBar_Left')
assert(sl.polestarTrack.pieces[2].atlas=='_Minimal_SliderBar_Middle')
assert(thumb.atlas=='Minimal_SliderBar_Button' and thumb.width==20 and thumb.height==19)
assert(sl.host.visible and not track.visible)
assert(not sl.modernInset or not sl.modernInset.visible)
chrome:SkinSlider(slider,track,'blizzard',{.3,.3,.3})
assert(not sl.polestarTrack.pieces[1].visible and thumb.file=='Interface\\Buttons\\UI-SliderBar-Button-Horizontal')
chrome:SkinSlider(slider,track,'modern',{.3,.3,.3})
assert(track.visible and not sl.host.visible)
assert(thumb.file=='Interface\\Buttons\\WHITE8X8' and thumb.width==15 and thumb.height==15,
 'Modern sliders must use smaller, plain square thumbs without Blizzard rounded art')
assert(sl.modernInset==nil,
 'Modern sliders must not create an accent inset/border or a separate shadow texture')
-- A stale inset from an earlier live skin refresh must be hidden as well.
sl.modernInset=slider:CreateTexture();sl.modernInset:Show()
chrome:SkinSlider(slider,track,'forever',{.3,.3,.3})
assert(not sl.modernInset.visible and thumb.atlas=='Minimal_SliderBar_Button',
 'Forever slider must hide any legacy Modern decoration')
chrome:SkinSlider(slider,track,'modern',{.3,.3,.3})
assert(not sl.modernInset.visible and thumb.file=='Interface\\Buttons\\WHITE8X8'
 and thumb.width==15 and thumb.height==15,
 'Modern slider must restore the smaller borderless square without stale inset')
local vertical=mock('Slider')
local verticalThumb=vertical:CreateTexture()
function vertical:GetThumbTexture()return verticalThumb end
chrome:SkinVerticalThumb(vertical,'modern')
assert(verticalThumb.file=='Interface\\Buttons\\WHITE8X8' and verticalThumb.width==13 and verticalThumb.height==13,
 'Modern content scrollbar must use a square thumb')
chrome:SkinVerticalThumb(vertical,'forever')
assert(verticalThumb.file=='Interface\\Buttons\\UI-SliderBar-Button-Vertical' and verticalThumb.height==28,
 'native scrollbar artwork must come back on Forever')
chrome:Apply(win,'modern',parts)
assert(not nav._shaaenPolestarButtonArt.texture.visible and nav._skinBackground.visible)
assert(not tab._shaaenPolestarButtonArt.pieces[1].visible)
chrome:Apply(win,'blizzard',parts)
assert(win._shaaenAppearanceChrome.classic.visible and not win._shaaenAppearanceChrome.forever.visible)
assert(not decor.foreverSettingsInset.pieces.tl.visible and not decor.foreverSidebarInset.pieces.br.visible,
 'Classic must hide all Forever metal corner decorations')
assert(not action._shaaenPolestarButtonArt.pieces[1].visible)
chrome:Apply(win,'forever',parts)
assert(action._shaaenPolestarButtonArt.pieces[1].visible)
print('PASS Polestar-style native Forever: Settings atlas tabs/nav/buttons/sliders/toggles, state and theme restore')
