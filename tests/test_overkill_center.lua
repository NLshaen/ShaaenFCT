-- Exercise the real Core.lua positioning/spawn functions without a running WoW
-- client. Never fabricate combat amounts or inspect protected game values.
local f=assert(io.open('Core.lua','r'))
local source=f:read('*a');f:close()
local function snippet(first,last)
 local from=assert(source:find(first,1,true),first)
 local to=assert(source:find(last,from+1,true),last)
 return source:sub(from,to-1)
end
local plate={}
function plate:GetCenter() return 105,240 end
function plate:GetTop() return 262 end
function plate:GetEffectiveScale() return 2 end
function plate:IsShown() return true end
local host={GetEffectiveScale=function()return 1 end}
local layer={}
local env=setmetatable({safeValue=function(v)return v~=nil end,UIParent=host,fxLayer=layer},{__index=_G})
local getPosition=assert(load(snippet('local function getPosition(plate)','local function rememberPosition(plate)')..'return getPosition','getPosition','t',env))()
local position=getPosition(plate)
assert(position.x==210 and position.y==524 and position.centerY==480,
 'nameplate center must be cached independently from its top and at UIParent scale')
local placeOverkill=assert(load(snippet('local function placeOverkill(fx,rise)','local function freezeOverkillsForPlate(plate,position)')..'return placeOverkill','placeOverkill','t',env))()
local function frame()
 local obj={number={}}
 function obj:ClearAllPoints() self.cleared=true end
 function obj:SetPoint(...) self.anchor={...} end
 function obj:SetParent(parent) self.parent=parent end
 function obj:SetAlpha(alpha) self.alpha=alpha end
 function obj:Show() self.shown=true end
 function obj.number:SetText(value) self.text=value end
 function obj.number:SetTextColor(...) self.color={...} end
 return obj
end
local live=frame()
assert(placeOverkill({frame=live,plate=plate,travelX=0},0))
assert(live.anchor[1]=='CENTER' and live.anchor[2]==plate and live.anchor[3]=='CENTER'
 and live.anchor[4]==0 and live.anchor[5]==0,
 'visible Overkill must be centered on the nameplate, not the top')
local hidden=frame()
assert(placeOverkill({frame=hidden,plate=plate,position=position,frozen=true,travelX=0},0))
assert(hidden.anchor[1]=='CENTER' and hidden.anchor[2]==layer and hidden.anchor[3]=='BOTTOMLEFT'
 and hidden.anchor[4]==210 and hidden.anchor[5]==480,
 'hidden Overkill must freeze to the last cached nameplate center, not top')
-- Runtime uses the same FrameMotion presets that regular combat texts use.
local db={size=28,critScale=2,critFont='Arial',randomSpread=85,
 duration=1,popupStartY=28,floatStartY=32,bounceStartY=27,powStartY=22,
 popupCritX=18,arcCritX=15,floatCritX=14,bounceCritX=19,powCritX=21}
local manager={}
function manager:Database() return db end
function manager:Setting() return nil end
_G.ShaaenFCTFrameManager=manager
assert(dofile('FrameMotion.lua')==nil)
local scatter=assert(dofile('MotionScatter.lua'))
local centerSpread=scatter:CenterMotion(85)
assert(centerSpread.x==0 and centerSpread.y==0,'Overkill jitter must not reserve an offset lane')
local sx,sy=scatter:Motion(centerSpread,0)
assert(sx==0 and sy==0,'Overkill jitter must start at the actual nameplate center')
local spawned,failed={},{failed=0,noNameplate=0,noPosition=0,hiddenAnchor=0}
local numberFontCalls=0
local spawnEnv=setmetatable({
  db=db,platePositions={[plate]=position},
  recentForPlate=function()return nil end,
  rememberPosition=function()return position end,
  makeOverkillFrame=function()local result=frame();spawned[#spawned+1]=result;return result end,
  setFont=function()numberFontCalls=numberFontCalls+1 end,
  releaseOverkill=function()error('spawn unexpectedly failed') end,
  placeOverkill=placeOverkill,
  safeValue=function(v)return v~=nil end,
  fxLayer=layer,
  killFallbackStats=failed,smartStats=failed,
  overkills={},killStats={effects=0},
  _G={ShaaenFCTFrameManager=manager,ShaaenFCTMotionScatter=scatter},
},{__index=_G})
local spawn=assert(load(snippet('local function spawnFinalNumberAt(info,plate,forcedPosition,forceFrozen)','local function decorateKillingHit(hit,plate)')..'return spawnFinalNumberAt','spawn','t',spawnEnv))()
for _,style in ipairs({'arc','popup','float','bounce','pow'}) do
 db.overkillAnimationPreset=style
 assert(spawn({amount=9999},plate),'Overkill spawn failed in '..style)
 local fx=spawnEnv.overkills[#spawnEnv.overkills]
 local f=fx.frame
 assert(f.anchor[2]==plate and f.anchor[3]=='CENTER' and f.anchor[4]==0 and f.anchor[5]==0,
  'Overkill preset '..style..' must start exactly at nameplate center')
 local x,y=manager:MotionAt(fx.motion,0)
 assert(fx.originX==x and fx.originY==y,'incorrect motion origin in '..style)
 local dx,dy=manager:MotionAt(fx.motion,.5)
 assert(dx-fx.originX==dx-x and dy-fx.originY==dy-y,'relative motion must keep origin in '..style)
 assert(fx.scatter and fx.scatter.x==0 and fx.scatter.y==0)
end
-- Death fallback must preserve the correct center even if the plate no longer shows.
plate.IsShown=function()return false end
assert(spawn({amount=9999},plate,position,true))
local fx=spawnEnv.overkills[#spawnEnv.overkills]
assert(fx.frozen and fx.frame.anchor[2]==layer and fx.frame.anchor[4]==position.x
 and fx.frame.anchor[5]==position.centerY,'dead nameplate should not return to top or screen center')
assert(failed.failed==0 and numberFontCalls>=6)
assert(source:find('fx.travelX,fx.rise=x-(fx.originX or 0),y-(fx.originY or 0)',1,true),
 'animation tick must subtract motion origin in every animation preset')
print('PASS overkill center: live nameplate, frozen cache, all five animations and jitter')
