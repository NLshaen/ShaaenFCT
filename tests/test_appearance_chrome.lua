-- Native appearance chrome: actual Forever atlas use, classic dialog border,
-- consistent button treatment and modern fallback. Does not launch WoW.
local nodes={}
local Frame={}
Frame.__index=Frame
function Frame:SetSize(w,h) self.width=w;self.height=h end
function Frame:SetHeight(n)self.height=n end
function Frame:SetWidth(n)self.width=n end
function Frame:GetFrameLevel()return self.level or 9 end
function Frame:SetFrameLevel(n)self.level=n end
function Frame:CreateTexture()return newNode('Texture',self) end
function Frame:SetColorTexture(...)self.color={...};self.path=nil end
function Frame:SetTexture(path)self.path=path end
function Frame:SetAtlas(name)self.atlas=name end
function Frame:SetVertexColor(...)self.tint={...} end
function Frame:SetPoint(...)self.point=self.point or {};table.insert(self.point,{...}) end
function Frame:SetAllPoints()self.all=true end
function Frame:EnableMouse(flag)self.mouse=flag end
function Frame:Hide()self.shown=false end
function Frame:Show()self.shown=true end
function Frame:SetBackdrop(details)self.backdrop=details end
function Frame:SetBackdropBorderColor(...)self.borderColor={...} end
function Frame:SetFrameStrata(s)self.strata=s end
function Frame:SetTexCoord(...)self.uv={...} end
function Frame:SetScript(key,fn)self.scripts=self.scripts or {};self.scripts[key]=fn end
function Frame:GetWidth()return self.width or 755 end
function Frame:GetHeight()return self.height or 760 end
-- Reproduce the client API error: nil cannot be passed as a Texture asset.
function Frame:SetPushedTexture(path)
 assert(path~=nil, 'SetPushedTexture(nil) is rejected by WoW Forever')
 self.pushed=path
end
function Frame:SetHighlightTexture(path)
 assert(path~=nil, 'SetHighlightTexture(nil) is rejected by WoW Forever')
 self.highlight=path
end
function Frame:HookScript(key,fn)self.hooks=self.hooks or {};self.hooks[key]=fn end
function Frame:CreateFontString()return newNode('Text',self) end
function Frame:SetText(s)self.text=s end
function Frame:SetFont()end
function Frame:SetTextColor()end
function Frame:SetClipsChildren()end
function Frame:SetScrollChild()end
-- Lua function declarations resolve newNode as an upvalue defined here.
function newNode(kind,parent)
 local node=setmetatable({kind=kind,shown=true,parent=parent},Frame)
 nodes[#nodes+1]=node
 return node
end
_G.CreateFrame=function(kind,_,parent) return newNode(kind,parent) end
_G.UIParent=newNode('Frame')
_G.C_Texture={GetAtlasInfo=function(name)
 if name:find('UI%-Frame%-Metal') then return {width=60,height=60,file='Interface\\Atlas\\metal',leftTexCoord=.2,rightTexCoord=.8,topTexCoord=.1,bottomTexCoord=.9} end
 if name=='UI-HUD-ActionBar-Frame' then return {width=55,height=55,file='Interface\\Atlas\\forever',leftTexCoord=.1,rightTexCoord=.9,topTexCoord=.1,bottomTexCoord=.9} end
 return nil
end}
_G.GetBuildInfo=function()return '1.60.0',70291,'',16001,16001 end
local chrome=assert(dofile('AppearanceChrome.lua'))
local win=newNode('Frame',UIParent)
local bg=win:CreateTexture()
local side=win:CreateTexture()
local button=newNode('Button',win)
button._skinStripe=button:CreateTexture()
button._skinBackground=button:CreateTexture()
button._shaaenChromeRole='navigation'
button:SetSize(170,43)
local settingsBar=newNode('Frame',win)
local parts={windowBG=bg,sidebar=side,settingsBar=settingsBar,buttons={button}}
chrome:Apply(win,'forever',parts)
local frames=win._shaaenAppearanceChrome
assert(frames and frames.forever.native and frames.forever.shown,'Forever uses actual native metal atlas border')
assert(not frames.classic.shown,'classic border should remain hidden')
local atlases={}
for _,v in ipairs(nodes) do if v.atlas then atlases[v.atlas]=true end end
assert(frames.forever.p.tl.path=='Interface\\Atlas\\metal' and frames.forever.p.te.path=='Interface\\Atlas\\metal', 'native Forever corners/edges missing')
assert(bg.color and not bg.path,'Forever must use its own native metal with a dark body, not the Classic Dialog background')
assert(button._shaaenForeverButtonArt,'navigation should use real bronze border fragments')
assert(button._shaaenForeverButtonArt.pieces.tl.path=='Interface\\Atlas\\forever')
assert(button._shaaenForeverButtonArt.pieces.te.uv,'bronze borders must sample and tile native image rather than stretching one atlas')
assert(frames.forever.p.te.uv[1]>=0 and frames.forever.p.te.uv[2]<=1 and frames.forever.p.tl.uv[2]<=1,
 'window edges must sample the atlas, not repeat the entire texture sheet')
assert(button._shaaenNativeButton.color and not button._shaaenNativeButton.path, 'Forever navigation should show its tiled bronze border with a solid body')
assert(button._skinStripe.shown==false)
chrome:Apply(win,'blizzard',parts)
assert(frames.classic.shown and not frames.forever.shown,'Blizzard uses the stock dialog border')
assert(button._shaaenForeverButtonArt.pieces.tl.shown==false,'switching to Classic must hide Forever button border')
assert(frames.classic.backdrop.edgeFile=='Interface\\DialogFrame\\UI-DialogBox-Border')
assert(frames.header.shown and button._shaaenNativeButton.shown)
assert(frames.settingsRim.shown,'Classic settings tabs must have a stock dialog outline')
assert(bg.path=='Interface\\DialogFrame\\UI-DialogBox-Background')
chrome:Apply(win,'modern',parts)
assert(not frames.classic.shown and not frames.forever.shown and not frames.header.shown and not frames.settingsRim.shown)
assert(not button._shaaenNativeButton.shown and button._skinStripe.shown and button._skinBackground.shown,'Modern is unchanged')
assert(button.pushed==nil and button.highlight==nil,'Modern restores its previous custom hover state')
local mini=newNode('Frame',win)
chrome:DrawPreview(mini,'blizzard')
chrome:DrawPreview(mini,'forever')
local panel=newNode('Texture',win)
chrome:SkinPanelTexture(panel,'blizzard')
assert(panel.path=='Interface\\DialogFrame\\UI-DialogBox-Background')
chrome:SkinPanelTexture(panel,'forever')
assert(panel.color and not panel.path,'Forever insets must not inherit Blizzard Dialog parchment')
chrome:SkinPanelTexture(panel,'modern') -- Core's own palette will repaint this
_G.GetBuildInfo=function()return '12.0.0',1,'',120000,120000 end
local other=chrome:ForeverRim(newNode('Frame'),.4)
assert(not other.native and #other.edges==4,'non-Forever clients fall back gracefully')
-- Exercise the real popup against the real Chrome adapter, not only the
-- lighter fake adapter in test_appearance.lua. This catches layering and
-- return-to-Modern regressions on popup buttons.
function Frame:ClearAllPoints()self.point={} end
function Frame:SetShown(yes)if yes then self:Show() else self:Hide() end end
function Frame:IsShown()return self.shown~=false end
function Frame:RegisterForClicks(when)self.registeredClick=when end
function Frame:Raise()self.raised=true end
function Frame:SetWordWrap()end
dofile('AppearancePresets.lua')
local modalAppearance=assert(_G.ShaaenFCTAppearancePresets)
local current={window={.07,.08,.09},sidebar={.09,.10,.11},button={.16,.17,.19},
 accent={.78,.58,1},soft={.89,.77,1}}
modalAppearance._settingsDB={uiAppearancePreset='forever',pendingAppearancePreset='blizzard'}
local created=0
modalAppearance._uiAPI={
 button=function(parent,label,_,_,w,h,click)
  local b=newNode('Button',parent)
  b:SetSize(w,h)
  b._skinBackground=b:CreateTexture()
  b._skinStripe=b:CreateTexture()
  b.caption=b:CreateFontString()
  b.caption:SetText(label)
  b:SetScript('OnClick',click)
  created=created+1
  return b
 end,
 label=function(parent,caption)
  local fs=parent:CreateFontString()
  fs:SetText(caption)
  return fs
 end,
 currentSkin=function()return current end,
}
_G.GetBuildInfo=function()return '1.60.0',70291,'',16001,16001 end
_G.InCombatLockdown=function()return false end
local called=0
local prepared
_G.ChatFrame_OpenChat=function(cmd)prepared=cmd end
dofile('ReloadHelper.lua')
assert(modalAppearance:SuggestReload('blizzard'))
local popup=assert(modalAppearance.reloadDialog)
assert(created==2 and popup.cover:IsShown() and popup.frame:IsShown())
assert(popup.buttons[1].registeredClick=='LeftButtonUp')
assert(popup.buttons[1]._shaaenForeverButtonArt,'native Forever button not created for reload modal')
assert(popup.forever.shown and not popup.classic.shown, 'active Forever chrome is mandatory')
assert(popup.top.color[1]==current.accent[1], 'current accent not applied to popup')
-- A successful hardware click requests direct reload BEFORE dismissing modal.
_G.ReloadUI=function()
 assert(popup.cover:IsShown() and popup.frame:IsShown(),
  'EllesmereUI reload order: call ReloadUI first')
 assert(prepared==nil,'native reload never prepares chat first')
 called=called+1
 return true
end
popup.buttons[1].scripts.OnClick()
assert(called==1 and not popup.cover:IsShown() and prepared==nil,
 'successful native click does not open chat')
modalAppearance._settingsDB.uiAppearancePreset='blizzard'
assert(modalAppearance:SuggestReload('modern'))
assert(popup.classic.shown and not popup.forever.shown)
assert(popup.buttons[1]._shaaenClassicButtonArt,'native Classic button not created')
modalAppearance._settingsDB.uiAppearancePreset='modern'
assert(modalAppearance:SuggestReload('forever'))
assert(not popup.classic.shown and not popup.forever.shown)
assert(not popup.buttons[1]._shaaenNativeButton.shown,'modern popup must hide native chrome')
assert(popup.buttons[1]._skinBackground.shown and popup.buttons[1]._skinStripe.shown)
modalAppearance:DismissReload()
assert(not popup.cover:IsShown() and not popup.frame:IsShown())
print('PASS reload popup: actual native Chrome, active theme, buttons, and reload action')

print('PASS appearance chrome: Forever native atlases, Blizzard classic dialog, three previews, modern fallback')
