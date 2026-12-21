-- ShaaenFCT / Settings > Appearance.
-- Three independent window looks, with three native preview textures.
-- Accent colors and the existing user font settings remain unchanged.
local appearance = {}

appearance.Order = {
 {key='modern',title='MODERN',caption='Default ShaaenFCT settings window',image='AppearanceModern.tga'},
 {key='forever',title='WOW FOREVER',caption='WoW Forever style',image='AppearanceForever.tga'},
 {key='blizzard',title='CLASSIC BLIZZARD',caption='Native Blizzard dialog and panel buttons',image='AppearanceBlizzard.tga'},
}
appearance.Accents = {
 {key='ember',caption='EMBER',description='Warm orange — the original ShaaenFCT highlight.'},
 {key='glacier',caption='GLACIER',description='Cool blue — clear highlights against dark panels.'},
 {key='emerald',caption='EMERALD',description='Soft green — subtle selection and heading accents.'},
 {key='amethyst',caption='AMETHYST',description='Violet — distinctive active tabs and borders.'},
 {key='graphite',caption='GRAPHITE',description='Silver grey — restrained monochrome controls.'},
}
-- The skins use classic WoW's warm, low-saturation window palette, not
-- the previous mock navy/bronze recolors. Real stock artwork is handled by
-- AppearanceChrome.lua: palette changes alone cannot make a native WoW UI.
local looks = {
 forever = {
  window={.072,.075,.078},sidebar={.101,.103,.108},button={.152,.154,.159},
  hover={.30,.31,.33},border={.80,.68,.44},
 },
 blizzard = {
  window={.097,.079,.063},sidebar={.147,.117,.086},button={.240,.171,.098},
  hover={.54,.35,.13},border={.91,.73,.40},
 },
}

function appearance:Valid(key)
 return key=='modern' or key=='forever' or key=='blizzard'
end
function appearance:Palette(base,key)
 if type(base)~='table' then return base end
 local changes=looks[key]
 if not changes then return base end -- Modern must preserve the exact old look.
 local palette={}
 for field,value in pairs(base) do palette[field]=value end
 for field,value in pairs(changes) do palette[field]=value end
 return palette
end
function appearance:Preview(key)
 for _,item in ipairs(self.Order) do
  if key==item.key then
   return 'Interface\\AddOns\\ShaaenFCT\\Textures\\'..item.image
  end
 end
 return nil
end

-- Defer changes until the NEXT UI load; merely clicking APPLY must not
-- reskin the active window or change the current profile mid-session.
-- This also survives choosing "Later" in the reload suggestion.
function appearance:ActivatePending(db)
 if type(db)~='table' then return end
 local pending=db.pendingAppearancePreset
 if self:Valid(pending) then db.uiAppearancePreset=pending end
 db.pendingAppearancePreset=nil
end

-- Keep the confirmation in the ACTIVE interface style. The selected style
-- is only a pending SavedVariable until the player explicitly reloads.
-- Reusing the real settings button/label factories also preserves user font,
-- accent and active native chrome instead of showing an unrelated dialog.
local function colored(texture,c,alpha)
 if texture.SetColorTexture then
  texture:SetColorTexture(c[1],c[2],c[3],alpha or 1)
 else
  texture:SetTexture('Interface\\Buttons\\WHITE8X8')
  texture:SetVertexColor(c[1],c[2],c[3],alpha or 1)
 end
end
local function textLabel(parent,text,size)
 local fs=parent:CreateFontString(nil,'OVERLAY','GameFontNormal')
 if fs.SetFont then pcall(fs.SetFont,fs,'Fonts\\ARIALN.TTF',size,'') end
 fs:SetText(text)
 return fs
end
local function popupLabel(self,dialog,caption,size)
 local api=self._uiAPI
 if api and api.label then
  local fs=api.label(dialog,caption,0,0,size,1,.95,.92)
  fs:ClearAllPoints()
  return fs
 end
 return textLabel(dialog,caption,size)
end
local function popupAction(self,dialog,caption,width,onClick)
 local api=self._uiAPI
 local button
 if api and api.button then
  -- Use the same clickable controls (including hover and fonts) as Core.lua.
  button=api.button(dialog,caption,0,0,width,32,onClick)
  button._shaaenChromeRole='popup-action'
  button:ClearAllPoints()
 else
  -- Standalone fallback, including tests and partially initialized clients.
  button=CreateFrame('Button',nil,dialog)
  button:SetSize(width,32)
  button._skinBackground=button:CreateTexture(nil,'BACKGROUND')
  button._skinBackground:SetAllPoints(button)
  button._skinStripe=button:CreateTexture(nil,'ARTWORK')
  button._skinStripe:SetPoint('TOPLEFT',button,'TOPLEFT')
  button._skinStripe:SetPoint('BOTTOMLEFT',button,'BOTTOMLEFT')
  button._skinStripe:SetWidth(2)
  button.caption=popupLabel(self,button,caption,12)
  button.caption:SetPoint('CENTER',button,'CENTER')
  button:SetScript('OnClick',onClick)
 end
 -- Explicit click registration avoids client/template-specific defaults.
 if button.RegisterForClicks then button:RegisterForClicks('LeftButtonUp') end
 if button.EnableMouse then button:EnableMouse(true) end
 if button.SetFrameLevel and dialog.GetFrameLevel then
  button:SetFrameLevel(dialog:GetFrameLevel()+3)
 end
 return button
end
function appearance:ReloadFromPrompt()
 -- Same direct-first click order used by EllesmereUI.RequestReload.
 -- The selected style was persisted BEFORE the dialog opened; only the
 -- actual hardware click requests a UI reload. No pcall/timer/chat step may
 -- precede it, or WoW Forever can reject the protected Reload() call.
 _G.ShaaenFCTReloadHelper:RequestReload()
 self:DismissReload()
 return true
end
function appearance:CreateReloadDialog()
 if self.reloadDialog then return self.reloadDialog end
 -- A real modal host ensures the buttons stay above the settings window,
 -- rather than permitting mouse clicks to pass through to Appearance cards.
 local cover=CreateFrame('Frame',nil,UIParent)
 cover:SetAllPoints(UIParent)
 cover:SetFrameStrata('FULLSCREEN_DIALOG')
 cover:SetFrameLevel(220)
 cover:EnableMouse(true)
 local dim=cover:CreateTexture(nil,'BACKGROUND')
 dim:SetAllPoints(cover)
 colored(dim,{.015,.018,.025},.43)
 local dialog=CreateFrame('Frame',nil,cover)
 dialog:SetSize(444,199)
 dialog:SetPoint('CENTER',UIParent,'CENTER',0,35)
 dialog:SetFrameStrata('FULLSCREEN_DIALOG')
 dialog:SetFrameLevel(cover:GetFrameLevel()+5)
 dialog:EnableMouse(true)
 -- If any other UI code hides the prompt, never leave the full-screen mouse
 -- blocker behind and trap interaction with the game.
 dialog:SetScript('OnHide',function() cover:Hide() end)
 if dialog.SetClampedToScreen then dialog:SetClampedToScreen(true) end
 local backdrop=dialog:CreateTexture(nil,'BACKGROUND')
 backdrop:SetAllPoints(dialog)
 local band=dialog:CreateTexture(nil,'BORDER')
 band:SetPoint('TOPLEFT',dialog,'TOPLEFT',0,0)
 band:SetPoint('TOPRIGHT',dialog,'TOPRIGHT',0,0)
 band:SetHeight(49)
 local top=dialog:CreateTexture(nil,'ARTWORK')
 top:SetPoint('TOPLEFT',dialog,'TOPLEFT',0,0)
 top:SetPoint('TOPRIGHT',dialog,'TOPRIGHT',0,0)
 top:SetHeight(3)
 local divider=dialog:CreateTexture(nil,'ARTWORK')
 divider:SetPoint('TOPLEFT',dialog,'TOPLEFT',22,-52)
 divider:SetPoint('TOPRIGHT',dialog,'TOPRIGHT',-22,-52)
 divider:SetHeight(1)
 local headerArt=dialog:CreateTexture(nil,'BORDER',nil,1)
 headerArt:SetTexture('Interface\\DialogFrame\\UI-DialogBox-Header')
 headerArt:SetPoint('TOP',dialog,'TOP',0,5)
 headerArt:SetSize(310,61)
 headerArt:Hide()
 local heading=popupLabel(self,dialog,'SHAAENFCT  /  RELOAD UI',17)
 heading:SetPoint('TOPLEFT',dialog,'TOPLEFT',22,-24)
 local description=popupLabel(self,dialog,'Reload UI to apply the selected style. If needed, use /reload in chat.',12)
 description:SetPoint('TOPLEFT',dialog,'TOPLEFT',22,-69)
 description:SetWidth(400)
 if description.SetWordWrap then description:SetWordWrap(true) end
 local selected=popupLabel(self,dialog,'',12)
 selected:SetPoint('TOPLEFT',dialog,'TOPLEFT',22,-101)
 local reload=popupAction(self,dialog,'RELOAD UI',182,function()
  -- The reload request is the FIRST operation of this hardware click.
  self:ReloadFromPrompt()
 end)
 reload:SetPoint('BOTTOMLEFT',dialog,'BOTTOMLEFT',22,19)
 local later=popupAction(self,dialog,'LATER',182,function() self:DismissReload() end)
 later:SetPoint('BOTTOMRIGHT',dialog,'BOTTOMRIGHT',-22,19)
 local chrome=_G.ShaaenFCTAppearanceChrome
 local forever,classic
 if chrome then
  if chrome.ForeverRim then forever=chrome:ForeverRim(dialog,.6) end
  if chrome.ClassicRim then classic=chrome:ClassicRim(dialog,.6) end
 end
 dialog:Hide()
 cover:Hide()
 self.reloadDialog={frame=dialog,cover=cover,backdrop=backdrop,band=band,
  top=top,divider=divider,headerArt=headerArt,title=heading,
  description=description,selected=selected,
  buttons={reload,later},forever=forever,classic=classic}
 return self.reloadDialog
end
function appearance:SuggestReload(style)
 if not self:Valid(style) then return false end
 if InCombatLockdown and InCombatLockdown() then return false end
 local modal=self:CreateReloadDialog()
 local db=self._settingsDB or _G.shaaenFCTDB or {}
 local active=self:Valid(db.uiAppearancePreset) and db.uiAppearancePreset or 'modern'
 local api=self._uiAPI
 local skin=api and api.currentSkin and api.currentSkin() or nil
 if type(skin)~='table' then
  skin={window={.067,.078,.094},sidebar={.080,.092,.113},
   button={.135,.15,.19},accent={1,.59,.30},soft={1,.77,.54}}
 end
 local window=skin.window or {.067,.078,.094}
 local sidebar=skin.sidebar or window
 local buttonColor=skin.button or {.135,.15,.19}
 local accent=skin.accent or {1,.59,.30}
 local soft=skin.soft or {.91,.92,.96}
 -- Match the CURRENT ShaaenFCT appearance, not the requested future style.
 -- An accent update immediately affects the popup without applying a preset.
 if active=='blizzard' then
  modal.backdrop:SetTexture('Interface\\DialogFrame\\UI-DialogBox-Background')
  modal.backdrop:SetVertexColor(.75,.62,.44,.98)
 else colored(modal.backdrop,window,.99) end
 colored(modal.band,sidebar,.95)
 colored(modal.top,accent,1)
 colored(modal.divider,accent,.65)
 modal.headerArt:SetShown(active=='blizzard')
 modal.title:SetTextColor(soft[1],soft[2],soft[3])
 modal.description:SetTextColor(.88,.90,.94)
 modal.selected:SetText('Selected appearance: '..(style=='modern' and 'Modern' or
  style=='forever' and 'WoW Forever' or 'Classic Blizzard')..'  (pending)')
 modal.selected:SetTextColor(soft[1],soft[2],soft[3])
 if modal.forever then modal.forever:SetShown(active=='forever') end
 if modal.classic then modal.classic:SetShown(active=='blizzard') end
 local chrome=_G.ShaaenFCTAppearanceChrome
 for _,button in ipairs(modal.buttons) do
  colored(button._skinBackground,buttonColor,1)
  colored(button._skinStripe,accent,1)
  button.caption:SetTextColor(.94,.95,.98)
  if chrome and chrome.SkinButton then chrome:SkinButton(button,active) end
 end
 modal.cover:Show()
 modal.frame:Show()
 if modal.frame.Raise then modal.frame:Raise() end
 return true
end
function appearance:DismissReload()
 if self.reloadDialog then
  self.reloadDialog.frame:Hide()
  self.reloadDialog.cover:Hide()
 end
end

-- Core supplies the existing themed button/font primitives; the page stays
-- isolated from combat data, FRAME preferences and the user's saved profiles.
function appearance:Build(parent,db,api)
 self._settingsDB=db
 self._uiAPI=api
 local scroll=CreateFrame('ScrollFrame',nil,parent)
 scroll:SetPoint('TOPLEFT',parent,'TOPLEFT',215,-213)
 scroll:SetPoint('BOTTOMRIGHT',parent,'BOTTOMRIGHT',-35,83)
 scroll:EnableMouseWheel(true)
 local content=CreateFrame('Frame',nil,scroll)
 content:SetSize(505,528)
 scroll:SetScrollChild(content)
 local function caption(text,x,y,size,bright)
  local t=api.label(content,text,x,y,size or 12,bright and 1 or .73,bright and .75 or .79,bright and .48 or .85)
  if bright then api.accentTexts[#api.accentTexts+1]=t end
  return t
 end
 caption('APPEARANCE PRESETS',10,-9,12,true)
 local cards={}
 local result
 local function choosePreset(key)
  if InCombatLockdown and InCombatLockdown() then return end
  if key==db.uiAppearancePreset then return end
  -- Persist the next style but keep the entire live interface untouched.
  -- Other actions (accent selection, tabs, fonts) continue using the active
  -- uiAppearancePreset until ADDON_LOADED consumes this pending value.
  db.pendingAppearancePreset=key
  if result then result:Refresh(api.currentSkin()) end
  self:SuggestReload(key)
 end
 for i,item in ipairs(self.Order) do
  local key=item.key
  local card=api.button(content,'',10,-39,154,215,function() choosePreset(key) end)
  card._shaaenChromeRole='surface' -- a preview card, never a 215px-tall stock button
  card.caption:Hide()
  local name=api.label(card,item.title,10,-10,12,1,.95,.94)
  local image=card:CreateTexture(nil,'ARTWORK')
  image:SetPoint('TOPLEFT',card,'TOPLEFT',9,-38)
  image:SetPoint('TOPRIGHT',card,'TOPRIGHT',-9,-38)
  image:SetHeight(84)
  image:SetTexture(self:Preview(key))
  if image.SetTexCoord then image:SetTexCoord(0,1,0,1) end
  -- A live miniature made from the same Blizzard assets as the selected
  -- window replaces the old flat color thumbnail (which is kept as fallback).
  local chrome=_G.ShaaenFCTAppearanceChrome
  if key~='modern' and chrome and chrome.DrawPreview then
   local mini=CreateFrame('Frame',nil,card)
   mini:SetPoint('TOPLEFT',image,'TOPLEFT')
   mini:SetPoint('BOTTOMRIGHT',image,'BOTTOMRIGHT')
   mini:EnableMouse(false)
   chrome:DrawPreview(mini,key)
   image:Hide()
  end
  local description=api.label(card,item.caption,10,-133,10,.70,.75,.81)
  description:SetWidth(135)
  if description.SetWordWrap then description:SetWordWrap(true) end
  local apply=api.button(card,'APPLY',9,-175,136,29,function() choosePreset(key) end,true)
  apply._shaaenChromeRole='action'
  cards[i]={key=key,frame=card,name=name,preview=image,description=description,action=apply}
 end
 caption('ACCENT COLORS',10,-274,12,true)
 local accents={}
 for i,item in ipairs(self.Accents) do
  local key=item.key
  local b=api.button(content,item.caption,10,-302,91,58,function()
   if db.uiColorStyle~=key then db.uiColorStyle=key;api.applySkin() end
  end)
  b._shaaenChromeRole='swatch' -- swatch holder keeps its own 58px height
  b.caption:SetText(item.caption)
  b.caption:ClearAllPoints()
  b.caption:SetPoint('BOTTOM',b,'BOTTOM',0,8)
  local swatch=b:CreateTexture(nil,'ARTWORK')
  swatch:SetSize(32,13)
  swatch:SetPoint('TOP',b,'TOP',0,-8)
  accents[i]={key=key,frame=b,swatch=swatch}
 end
 -- Accent is independent of the window skin. Explain exactly what it changes.
 local accentDescription=caption('',10,-381,11,false)
 if accentDescription.SetWordWrap then accentDescription:SetWordWrap(true) end
 local accentInfo=caption('Accent colors update selected tabs, option highlights and the NL logo. '
  ..'They do not change floating combat numbers or replace Blizzard window artwork.',10,-416,10,false)
 accentInfo:SetWidth(480)
 if accentInfo.SetWordWrap then accentInfo:SetWordWrap(true) end
 local function relayout(extra)
  local width=505+math.max(0,extra or 0)
  content:SetWidth(width)
  local gap=10
  local cardWidth=(width-20-gap*2)/3
  for i,item in ipairs(cards) do
   item.frame:ClearAllPoints()
   item.frame:SetPoint('TOPLEFT',content,'TOPLEFT',10+(i-1)*(cardWidth+gap),-39)
   item.frame:SetSize(cardWidth,215)
   item.action:SetWidth(cardWidth-18)
   item.description:SetWidth(cardWidth-20)
  end
  local chipGap=7
  local chipWidth=(width-20-chipGap*4)/5
  for i,item in ipairs(accents) do
   item.frame:ClearAllPoints()
   item.frame:SetPoint('TOPLEFT',content,'TOPLEFT',10+(i-1)*(chipWidth+chipGap),-302)
   item.frame:SetSize(chipWidth,58)
  end
  accentInfo:SetWidth(width-20)
  accentDescription:SetWidth(width-20)
  local limit=math.max(0,content:GetHeight()-(scroll:GetHeight() or 0))
  if scroll:GetVerticalScroll()>limit then scroll:SetVerticalScroll(limit) end
 end
 scroll:SetScript('OnMouseWheel',function(self,delta)
  local maximum=math.max(0,content:GetHeight()-(self:GetHeight() or 0))
  local now=self:GetVerticalScroll() or 0
  self:SetVerticalScroll(math.max(0,math.min(maximum,now-delta*42)))
 end)
 api.addResponsive(relayout)
 relayout(0)
 result={scroll=scroll,cards=cards,accentCards=accents}
 function result:Refresh(skin)
  for _,item in ipairs(cards) do
   local active=db.uiAppearancePreset==item.key
   local pending=db.pendingAppearancePreset==item.key and not active
   item.frame._shaaenChromeSelected=active or pending
   local chrome=_G.ShaaenFCTAppearanceChrome
   if chrome and chrome.UpdateButtonState then chrome:UpdateButtonState(item.frame) end
   item.action.caption:SetText(active and 'IN USE' or pending and 'RELOAD UI' or 'APPLY')
   item.action:SetEnabled(not active)
   api.tint(item.frame._skinStripe,(active or pending) and skin.accent or {.30,.35,.42})
   local c=(active or pending) and skin.soft or {.88,.90,.94}
   item.name:SetTextColor(c[1],c[2],c[3])
   api.tint(item.action._skinBackground,active and skin.sidebar or skin.button)
  end
  for _,item in ipairs(accents) do
   local active=db.uiColorStyle==item.key
   item.frame._shaaenChromeSelected=active
   local chrome=_G.ShaaenFCTAppearanceChrome
   if chrome and chrome.UpdateButtonState then chrome:UpdateButtonState(item.frame) end
   local color=api.colors[item.key].accent
   api.tint(item.swatch,color)
   api.tint(item.frame._skinStripe,active and skin.accent or {.30,.35,.42})
   item.frame.caption:SetTextColor(active and 1 or .82,active and .96 or .85,active and .98 or .89)
  end
  for _,definition in ipairs(appearance.Accents) do
   if definition.key==db.uiColorStyle then
    accentDescription:SetText(definition.caption..' — '..definition.description)
    accentDescription:SetTextColor(skin.soft[1],skin.soft[2],skin.soft[3])
    break
   end
  end
 end
 return result
end

-- Deliberately hide only this addon-owned settings frame on combat entry.
-- The Core window's OnHide callback also exits anchor-edit mode.
function appearance:CloseOnCombat(settings,settingsFrame)
 self:DismissReload()
 if type(settings)~='table' or not settingsFrame
    or type(settingsFrame.IsShown)~='function' then return false end
 if not settingsFrame:IsShown() then return false end
 settingsFrame:Hide()
 return true
end
_G.ShaaenFCTAppearancePresets=appearance
