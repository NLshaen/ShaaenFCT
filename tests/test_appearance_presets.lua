-- Appearance preset smoke test (headless, no Blizzard client required).
local proto={}
proto.__index=proto
local function new(kind,parent)
 local o=setmetatable({kind=kind,children={},scripts={},shown=false},proto)
 if parent then parent.children[#parent.children+1]=o end
 return o
end
function proto:CreateTexture()return new('Texture',self) end
function proto:CreateFontString()return new('FontString',self) end
function proto:SetText(s)self.text=s end
function proto:SetTextColor(...)self.color={...} end
function proto:SetFont()return true end
function proto:SetScript(event,fn)self.scripts[event]=fn end
function proto:SetSize(w,h)self.width=w;self.height=h end
function proto:SetHeight(h)self.height=h end
function proto:SetWidth(w)self.width=w end
function proto:SetPoint(...)self.point={...} end
function proto:SetColorTexture(...)self.color={...} end
function proto:Show()self.shown=true end
function proto:Hide()self.shown=false end
function proto:IsShown()return self.shown end
function proto:EnableMouse(flag)self.enabled=flag end
function proto:SetFrameLevel(level)self.level=level end
function proto:SetFrameStrata(strata)self.strata=strata end
function proto:SetAllPoints()end
function proto:SetJustifyH()end
function proto:SetClipsChildren()end
local inCombat=false
local reloads=0
_G.InCombatLockdown=function()return inCombat end
_G.ReloadUI=function()reloads=reloads+1 end
_G.UIParent=new('Frame')
_G.CreateFrame=function(kind,_,parent)return new(kind,parent) end
local appearance=assert(dofile('AppearancePresets.lua'))
assert(#appearance.looks==3)
local db={interfaceStyle='modern'}
local applied=0
appearance:Build(new('Frame',UIParent),db,function()applied=applied+1 end)
assert(appearance.cards.modern.button.text.text=='IN USE')
assert(appearance.cards.modern.button.enabled==false)
assert(appearance.cards.forever.button.text.text=='APPLY')
appearance.cards.forever.button.scripts.OnClick()
assert(db.interfaceStyle=='forever' and applied==1)
assert(appearance.cards.forever.button.text.text=='IN USE')
assert(appearance.reloadPopup and appearance.reloadPopup:IsShown())
local function popupAction(label)
 for _,child in ipairs(appearance.reloadPopup.children) do
  if child.kind=='Button' and child.text and child.text.text==label then return child end
 end
 error('Missing reload prompt action '..label)
end
popupAction('LATER').scripts.OnClick()
assert(not appearance.reloadPopup:IsShown())
appearance.cards.blizzard.button.scripts.OnClick()
assert(db.interfaceStyle=='blizzard' and applied==2)
assert(appearance.reloadPopup:IsShown())
popupAction('RELOAD UI').scripts.OnClick()
assert(reloads==1)
appearance:DismissReload()
assert(not appearance.reloadPopup:IsShown())
inCombat=true
appearance.cards.modern.button.scripts.OnClick()
assert(db.interfaceStyle=='blizzard' and applied==2)
print('PASS Appearance: 3 presets, preview cards, reload suggestion and combat guard')
