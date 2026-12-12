-- Three self-contained ShaaenFCT UI skins. Previews use stock WoW textures.
local appearance={}
_G.ShaaenFCTAppearance=appearance
local looks={
 {id='modern',title='MODERN INTERFACE',description='Clean charcoal panels and bright accents.',
  window={.067,.078,.094},sidebar={.080,.092,.113},button={.135,.15,.19},
  accent={1,.59,.30},soft={1,.77,.54}},
 {id='forever',title='WOW FOREVER INTERFACE',description='Warm copper details and dark mahogany.',
  window={.085,.065,.060},sidebar={.126,.083,.073},button={.204,.129,.100},
  accent={.98,.59,.28},soft={1,.82,.59}},
 {id='blizzard',title='CLASSIC BLIZZARD INTERFACE',description='Classic parchment, bronze and gold.',
  window={.19,.127,.073},sidebar={.27,.169,.091},button={.35,.233,.119},
  accent={.96,.79,.43},soft={1,.91,.67}},
}
appearance.looks=looks
local function tint(t,c,a)
 if t.SetColorTexture then t:SetColorTexture(c[1],c[2],c[3],a or 1)
 else t:SetTexture('Interface\\Buttons\\WHITE8X8')
  t:SetVertexColor(c[1],c[2],c[3],a or 1) end
end
local function rect(parent,layer,color,x,y,w,h)
 local t=parent:CreateTexture(nil,layer or 'ARTWORK')
 if x then t:SetPoint('TOPLEFT',parent,'TOPLEFT',x,y);t:SetSize(w,h)
 else t:SetAllPoints(parent) end
 tint(t,color)
 return t
end
local function font(parent,s,size,color)
 local f=parent:CreateFontString(nil,'OVERLAY','GameFontNormalSmall')
 if f.SetFont then pcall(f.SetFont,f,'Fonts\\ARIALN.TTF',size or 11,'') end
 f:SetText(s)
 if color then f:SetTextColor(color[1],color[2],color[3]) end
 return f
end
local function thumbnail(card,look)
 local p=CreateFrame('Frame',nil,card)
 p:SetSize(156,94);p:SetPoint('LEFT',card,'LEFT',12,0)
 if p.SetClipsChildren then p:SetClipsChildren(true) end
 rect(p,'BACKGROUND',look.window)
 rect(p,'ARTWORK',look.sidebar,0,0,43,94)
 rect(p,'ARTWORK',look.accent,0,0,156,look.id=='blizzard' and 4 or 2)
 rect(p,'ARTWORK',look.accent,43,3,1,89)
 rect(p,'ARTWORK',look.button,49,-18,100,21)
 rect(p,'ARTWORK',look.button,49,-44,100,16)
 rect(p,'ARTWORK',look.button,49,-65,100,18)
 rect(p,'ARTWORK',look.accent,49,-18,3,21)
 rect(p,'ARTWORK',look.soft,59,-27,64,2)
 rect(p,'ARTWORK',look.soft,58,-52,70,2)
 rect(p,'ARTWORK',look.accent,58,-73,40,2)
 local mark=font(p,look.id=='blizzard' and 'B' or 'NL',13,look.soft)
 mark:SetPoint('TOPLEFT',p,'TOPLEFT',10,-12)
 local note=font(p,look.id=='blizzard' and 'CLASSIC' or (look.id=='forever' and 'FOREVER' or 'MODERN'),7,look.soft)
 note:SetPoint('TOPLEFT',p,'TOPLEFT',4,-57)
 if look.id=='blizzard' then
  rect(p,'OVERLAY',look.accent,0,-91,156,3)
  rect(p,'OVERLAY',look.accent,153,0,3,94)
  rect(p,'OVERLAY',look.accent,0,0,3,94)
 elseif look.id=='forever' then rect(p,'OVERLAY',look.accent,0,-92,156,2) end
 return p
end
local function button(parent,caption,width,click)
 local b=CreateFrame('Button',nil,parent);b:SetSize(width,29)
 b.bg=rect(b,'BACKGROUND',{.20,.23,.27})
 b.rule=rect(b,'ARTWORK',{.96,.60,.30},0,0,3,29)
 b.text=font(b,caption,11,{1,1,1});b.text:SetPoint('CENTER',b,'CENTER',0,0)
 b:SetScript('OnClick',click)
 return b
end
local function reloadDialog(self)
 if self.reloadPopup then return self.reloadPopup end
 local p=CreateFrame('Frame',nil,UIParent)
 p:SetSize(410,184);p:SetPoint('CENTER',UIParent,'CENTER',0,40)
 p:SetFrameStrata('FULLSCREEN_DIALOG')
 if p.SetFrameLevel then p:SetFrameLevel(250) end
 p:EnableMouse(true)
 rect(p,'BACKGROUND',{.055,.065,.080})
 rect(p,'ARTWORK',{1,.65,.31},0,0,410,3)
 local heading=font(p,'INTERFACE RELOAD RECOMMENDED',16,{1,.84,.58})
 heading:SetPoint('TOPLEFT',p,'TOPLEFT',19,-23)
 local msg=font(p,'Appearance applied. Reload the interface to finish updating the style.',12,{.87,.90,.94})
 msg:SetPoint('TOPLEFT',p,'TOPLEFT',19,-64)
 msg:SetWidth(370);msg:SetJustifyH('LEFT')
 local now=button(p,'RELOAD UI',170,function()
  if InCombatLockdown and InCombatLockdown() then
   p:Hide()
   if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage('ShaaenFCT: Reload UI after combat.') end
   return
  end
  if type(ReloadUI)=='function' then ReloadUI()
  elseif type(_G.ReloadUI)=='function' then _G.ReloadUI()
  else p:Hide() end
 end)
 now:SetPoint('BOTTOMLEFT',p,'BOTTOMLEFT',19,21)
 local later=button(p,'LATER',170,function() p:Hide() end)
 later:SetPoint('BOTTOMRIGHT',p,'BOTTOMRIGHT',-19,21)
 p:Hide();self.reloadPopup=p
 return p
end
function appearance:DismissReload()
 if self.reloadPopup then self.reloadPopup:Hide() end
end
function appearance:Build(pane,db,update)
 self.db=db;self.update=update;self.cards={}
 for i,look in ipairs(looks) do
  local c=CreateFrame('Button',nil,pane)
  local y=-234-(i-1)*133
  c:SetPoint('TOPLEFT',pane,'TOPLEFT',220,y)
  c:SetPoint('TOPRIGHT',pane,'TOPRIGHT',-36,y)
  c:SetHeight(123)
  local bg=rect(c,'BACKGROUND',look.button)
  local rule=rect(c,'ARTWORK',look.accent,0,0,4,123)
  thumbnail(c,look)
  local heading=font(c,look.title,13,{.96,.97,.99})
  heading:SetPoint('TOPLEFT',c,'TOPLEFT',180,-17)
  local detail=font(c,look.description,11,{.69,.75,.80})
  detail:SetPoint('TOPLEFT',c,'TOPLEFT',180,-41)
  detail:SetWidth(287);detail:SetJustifyH('LEFT')
  local function apply()
   if db.interfaceStyle==look.id then return end
   if InCombatLockdown and InCombatLockdown() then return end
   db.interfaceStyle=look.id
   if self.update then self.update() end
   self:Refresh()
   reloadDialog(self):Show()
  end
  local choose=button(c,'APPLY',120,apply)
  choose:SetPoint('BOTTOMRIGHT',c,'BOTTOMRIGHT',-13,12)
  c:SetScript('OnClick',apply)
  self.cards[look.id]={card=c,background=bg,rule=rule,title=heading,button=choose}
 end
 self:Refresh()
end
function appearance:Refresh()
 if not self.db or not self.cards then return end
 local selected=self.db.interfaceStyle or 'modern'
 for _,look in ipairs(looks) do
  local c=self.cards[look.id]
  if c then
   local active=selected==look.id
   tint(c.background,active and look.sidebar or look.button)
   tint(c.rule,active and look.accent or {.25,.28,.32})
   c.title:SetTextColor(active and look.soft[1] or .93,
    active and look.soft[2] or .94,active and look.soft[3] or .97)
   c.button.text:SetText(active and 'IN USE' or 'APPLY')
   tint(c.button.bg,active and look.sidebar or look.window)
   tint(c.button.rule,active and look.accent or {.38,.41,.44})
   c.button:EnableMouse(not active)
  end
 end
end
return appearance
