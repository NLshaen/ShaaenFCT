-- Appearance selector: deferred application, per-style reload dialog and combat.
local function newNode()
 local o={height=460,width=505,shown=true,scripts={},vertical=0}
 function o:SetPoint(...) self.anchor={...} end
 function o:ClearAllPoints() self.anchor=nil end
 function o:SetAllPoints() self.allPoints=true end
 function o:SetSize(w,h) self.width=w;self.height=h end
 function o:SetWidth(w) self.width=w end
 function o:SetHeight(h) self.height=h end
 function o:GetWidth() return self.width end
 function o:GetHeight() return self.height end
 function o:SetText(text) self.text=text end
 function o:SetTextColor(r,g,b) self.textColor={r,g,b} end
 function o:SetColorTexture(r,g,b,a) self.color={r,g,b,a} end
 function o:SetVertexColor(r,g,b,a) self.vertex={r,g,b,a} end
 function o:SetFont() return true end
 function o:SetAlpha(a) self.alpha=a end
 function o:SetTexture(path) self.texture=path end
 function o:SetTexCoord(...) self.texcoord={...} end
 function o:SetWordWrap(wrap) self.wordWrap=wrap end
 function o:SetScript(key,fn) self.scripts[key]=fn end
 function o:SetScrollChild(node) self.child=node end
 function o:EnableMouseWheel(on) self.wheel=on end
 function o:EnableMouse(on) self.mouse=on end
 function o:GetVerticalScroll() return self.vertical end
 function o:SetVerticalScroll(n) self.vertical=n end
 function o:SetEnabled(on) self.enabled=on end
 function o:SetFrameLevel(n) self.frameLevel=n end
 function o:GetFrameLevel() return self.frameLevel or 1 end
 function o:RegisterForClicks(which) self.registeredClick=which end
 function o:Raise() self.raised=true end
 function o:SetFrameStrata(s) self.frameStrata=s end
 function o:SetClampedToScreen(on) self.clamped=on end
 function o:SetShown(on) self.shown=on end
 function o:CreateTexture() return newNode() end
 function o:CreateFontString() return newNode() end
 function o:Hide() self.shown=false end
 function o:Show() self.shown=true end
 function o:IsShown() return self.shown end
 return o
end
_G.CreateFrame=function() return newNode() end
_G.UIParent=newNode()
local reloads=0
-- The Forever client accepts direct reload from the first hardware-click
-- operation (as in EllesmereUI); the mock checks modal state below.
_G.ReloadUI=function()reloads=reloads+1;return true end
local prepared={}
_G.ChatFrame_OpenChat=function(text)prepared[#prepared+1]=text end
dofile('ReloadHelper.lua')
local combat=false
_G.InCombatLockdown=function()return combat end
local chromeStyles={}
_G.ShaaenFCTAppearanceChrome={
 ForeverRim=function()return newNode() end,
 ClassicRim=function()return newNode() end,
 SkinButton=function(_,b,style) chromeStyles[#chromeStyles+1]=style;b.appearanceSkin=style end,
}
assert(loadfile('AppearancePresets.lua'))('ShaaenFCT')
local M=assert(_G.ShaaenFCTAppearancePresets)
assert(#M.Order==3 and M:Valid('modern') and M:Valid('forever') and M:Valid('blizzard'))
assert(not M:Valid('unknown'))
for _,entry in ipairs(M.Order) do
 assert(M:Preview(entry.key):find('Appearance',1,true))
end
local base={accent={1,.5,.3},soft={1,.8,.6},window={.06,.08,.09},sidebar={.08,.09,.11},button={.13,.14,.15},hover={.8,.4,.1}}
assert(M:Palette(base,'modern')==base, 'modern must preserve the existing palette object')
local forever=M:Palette(base,'forever')
local blizzard=M:Palette(base,'blizzard')
assert(forever.window[1]>.06 and blizzard.window[1]>.09 and blizzard.window[1]>forever.window[1], 'distinct native Forever and Blizzard palettes')
assert(forever.accent==base.accent and blizzard.accent==base.accent, 'keep five accents')
assert(base.window[1]==.06 and forever.window~=base.window and blizzard.window~=base.window, 'never mutate original skin')
local db={uiAppearancePreset='modern',uiColorStyle='ember',closeSettingsOnCombat=true}
local calls=0
local api={
 button=function(parent,title,x,y,w,h,callback)
  local b=newNode();b:SetSize(w,h);b:SetScript('OnClick',callback)
  b.caption=newNode();b.caption:SetText(title)
  b._skinStripe=newNode();b._skinBackground=newNode();b._skinHover=newNode()
  return b
 end,
 label=function(parent,text,x,y,size,r,g,b)
  local v=newNode();v:SetText(text);v:SetTextColor(r,g,b);return v
 end,
 tint=function(node,color)node.color=color end,
 colors={
  ember={accent={1,.59,.30}},glacier={accent={.34,.72,1}},
  emerald={accent={.33,.87,.62}},amethyst={accent={.78,.58,1}},
  graphite={accent={.84,.87,.92}},
 },
 currentSkin=function() return base end,
 accentTexts={},addResponsive=function(fn) _G.relayoutAppearance=fn end,
 applySkin=function() calls=calls+1 end,
}
local UI=M:Build(newNode(),db,api)
assert(UI.scroll.child~=nil and UI.scroll.wheel, 'scrollable live content')
assert(#UI.cards==3 and #UI.accentCards==5)
for i,entry in ipairs(UI.cards) do
 assert(entry.preview.texture==M:Preview(M.Order[i].key), 'preview image shown for every style')
end
UI:Refresh(base)
assert(UI.cards[1].action.caption.text=='IN USE' and UI.cards[1].action.enabled==false)
assert(UI.cards[2].action.caption.text=='APPLY' and UI.cards[2].action.enabled==true)
-- Applying Forever queues a new style WITHOUT repainting the current UI.
UI.cards[2].action.scripts.OnClick()
assert(db.uiAppearancePreset=='modern' and db.pendingAppearancePreset=='forever')
assert(calls==0,'style APPLY must not call applySkin before reload')
local modal=assert(M.reloadDialog)
assert(modal.frame:IsShown() and modal.selected.text:find('WoW Forever'))
assert(not modal.forever.shown and not modal.classic.shown, 'popup must match currently active Modern appearance')
assert(modal.buttons[1].appearanceSkin=='modern' and modal.buttons[2].appearanceSkin=='modern')
assert(modal.cover:IsShown() and modal.frame:IsShown() and modal.frame.raised, 'modal must be above the settings window')
assert(modal.buttons[1].registeredClick=='LeftButtonUp' and modal.buttons[2].registeredClick=='LeftButtonUp', 'Reload/Later must receive real mouse clicks')
assert(modal.buttons[1]._shaaenChromeRole=='popup-action','popup buttons must reuse the regular addon button style')
assert(modal.top.color[1]==base.accent[1] and modal.top.color[2]==base.accent[2], 'popup keeps current accent')
UI:Refresh(base)
assert(UI.cards[1].action.caption.text=='IN USE' and UI.cards[2].action.caption.text=='RELOAD UI')
modal.buttons[2].scripts.OnClick()
assert(not modal.frame:IsShown() and not modal.cover:IsShown() and db.pendingAppearancePreset=='forever','Later keeps pending preset')
-- A second selection updates the pending style and POPUP only, not the current skin.
UI.cards[3].frame.scripts.OnClick()
assert(db.uiAppearancePreset=='modern' and db.pendingAppearancePreset=='blizzard' and calls==0)
assert(modal.frame:IsShown() and not modal.classic.shown and not modal.forever.shown, 'selected future Classic cannot repaint active Modern popup')
assert(modal.buttons[1].appearanceSkin=='modern')
assert(modal.selected.text:find('Classic Blizzard'))
-- Accents are live and independent: they must not commit the pending look.
UI.accentCards[4].frame.scripts.OnClick()
assert(db.uiColorStyle=='amethyst' and db.uiAppearancePreset=='modern' and calls==1)
UI:Refresh(base)
assert(UI.cards[3].action.caption.text=='RELOAD UI')
-- All three styles must receive their own popup chrome, including Modern.
M:SuggestReload('modern')
assert(modal.frame:IsShown() and not modal.classic.shown and not modal.forever.shown)
assert(modal.buttons[1].appearanceSkin=='modern' and modal.selected.text:find('Modern'))
assert(not M:SuggestReload('not-a-style'))
M:SuggestReload('blizzard')
assert(modal.buttons[1].caption.text=='RELOAD UI','button must clearly request a UI reload')
_G.ReloadUI=function()
 assert(modal.frame:IsShown() and modal.cover:IsShown(),
  'EllesmereUI: direct native reload must come before modal hide')
 assert(db.uiAppearancePreset=='modern' and db.pendingAppearancePreset=='blizzard',
  'style remains pending when requesting reload')
 assert(#prepared==0,'Do not prepare chat before native reload request')
 reloads=reloads+1
 return true
end
modal.buttons[1].scripts.OnClick()
assert(reloads==1 and #prepared==0,'native reload click must not open chat')
assert(not modal.frame:IsShown() and not modal.cover:IsShown(), 'modal closes after native request')
assert(db.uiAppearancePreset=='modern' and db.pendingAppearancePreset=='blizzard', 'style stays queued until UI reload')
-- If a client refuses the protected request, do not hide the popup or
-- automatically try another protected call. Manual /reload stays available.
M:SuggestReload('forever')
_G.ReloadUI=function()
 assert(modal.frame:IsShown() and modal.cover:IsShown())
 reloads=reloads+1
 error('protected Reload')
end
local accepted,err=pcall(function()modal.buttons[1].scripts.OnClick() end)
assert(not accepted and err:find('protected Reload',1,true))
assert(modal.frame:IsShown() and modal.cover:IsShown() and #prepared==0)
M:DismissReload()
-- Successful clicks also work when switching back from the other themes.
local direct=0
_G.ReloadUI=function()
 assert(modal.frame:IsShown() and modal.cover:IsShown(),
  'direct reload must precede modal hide or other UI work')
 assert(db.uiAppearancePreset=='modern' and db.pendingAppearancePreset=='blizzard')
 direct=direct+1
 return true
end
M:SuggestReload('blizzard')
modal.buttons[1].scripts.OnClick()
assert(direct==1 and not modal.frame:IsShown(), 'direct reload succeeds from the button')
assert(db.uiAppearancePreset=='modern' and db.pendingAppearancePreset=='blizzard',
 'chosen style must stay pending until ADDON_LOADED after reload')

M:ActivatePending(db)
assert(db.uiAppearancePreset=='blizzard' and db.pendingAppearancePreset==nil)
db.pendingAppearancePreset='forever'
M:ActivatePending(db)
assert(db.uiAppearancePreset=='forever' and db.pendingAppearancePreset==nil)
-- Modern uses the same APPLY behavior when returning from another skin.
UI:Refresh(forever)
UI.cards[1].action.scripts.OnClick()
assert(db.uiAppearancePreset=='forever' and db.pendingAppearancePreset=='modern')
assert(modal.buttons[1].appearanceSkin=='forever' and modal.frame:IsShown(), 'returning to Modern is proposed in current Forever chrome')
M:ActivatePending(db)
assert(db.uiAppearancePreset=='modern' and db.pendingAppearancePreset==nil)
db.uiAppearancePreset='forever'
-- Bad saved values must not break startup or override last valid selection.
db.pendingAppearancePreset='invalid'
M:ActivatePending(db)
assert(db.uiAppearancePreset=='forever' and db.pendingAppearancePreset==nil)
-- Combat closes both the settings and an already-open reload suggestion.
db.closeSettingsOnCombat=false -- old saved preference is ignored
M:SuggestReload('forever')
assert(modal.frame:IsShown() and modal.forever.shown and modal.buttons[1].appearanceSkin=='forever', 'popup uses current Forever skin')
local f=newNode()
assert(M:CloseOnCombat(db,f) and not f.shown and not modal.frame:IsShown() and not modal.cover:IsShown())
f:Show();db.closeSettingsOnCombat=true
assert(M:CloseOnCombat(db,f) and not f.shown)
assert(not M:CloseOnCombat(db,f))
assert(not M:CloseOnCombat(nil,f) and not M:CloseOnCombat(db,nil))
combat=true
assert(not M:SuggestReload('modern'),'no reload prompts should open in combat')
UI.cards[2].action.scripts.OnClick()
assert(db.pendingAppearancePreset==nil,'combat must not queue changes')
combat=false
-- Relayout must keep all three cards visible when the window expands.
_G.relayoutAppearance(345)
assert(UI.cards[1].frame.width>150 and UI.accentCards[1].frame.width>90)
UI.scroll.scripts.OnMouseWheel(UI.scroll,-1)
assert(UI.scroll.vertical>=0)
print('PASS appearance: deferred style, three themed dialogs, Later/Reload, accents and combat')
