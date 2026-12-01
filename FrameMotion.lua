-- Per-channel animation presets. All motion is derived from SavedVariables and
-- elapsed time; protected damage, heal and combat-event payloads are untouched.
local manager=_G.ShaaenFCTFrameManager
if not manager then return end
local valid={arc=true,popup=true,float=true,bounce=true,pow=true}
local alternating=0
function manager:Database() return shaaenFCTDB end
function manager:AnimationPreset(id)
 local setting=self:Setting(id)
 local value=setting and setting.animationPreset
 if not valid[value] then
  local db=self:Database()
  value=db and db.animationStyle or 'arc'
 end
 return valid[value] and value or 'arc'
end
local function direction(value,vertical)
 if value=='left' or value=='down' then return -1 end
 if value=='right' or value=='up' then return 1 end
 if value=='random' then return math.random(2)==1 and -1 or 1 end
 return alternating%2==0 and 1 or -1
end
-- The same animation engine powers frame channels and independent Overkill FX.
-- Passing an explicit preset never changes the global/channel animation choice.
function manager:BuildPresetMotion(mode,critical)
 local db=self:Database() or {}
 if not valid[mode] then mode=valid[db.animationStyle] and db.animationStyle or 'arc' end
 local horizontal={arc='direction',popup='popupDirection',float='floatDirection',bounce='bounceDirection',pow='powDirection'}
 local vertical={arc='verticalDirection',popup='popupVerticalDirection',float='floatVerticalDirection',bounce='bounceVerticalDirection',pow='powVerticalDirection'}
 alternating=alternating+1
 local motion={mode=mode,critical=critical==true,dir=direction(db[horizontal[mode]]),vdir=direction(db[vertical[mode]],true)}
 if mode=='popup' then
  motion.duration=db.popupDuration or .85;motion.start=db.popupStartY or 28
  motion.rise=db.popupRise or 35;motion.travel=db.popupTravel or 28
  motion.peak=db.popupPeak or 1.8;motion.intro=(db.popupIn or 18)/100
  motion.hold=(db.popupHold or 22)/100;motion.fade=db.popupFade or 64
 elseif mode=='float' then
  motion.duration=db.floatDuration or 1.15;motion.start=db.floatStartY or 32
  motion.rise=db.floatRise or 110;motion.drift=db.floatDrift or 24
  motion.sway=db.floatSway or 15;motion.fade=db.floatFade or 56
 elseif mode=='bounce' then
  motion.duration=db.bounceDuration or 1;motion.start=db.bounceStartY or 27
  motion.rise=db.bounceHeight or 62;motion.peak=db.bouncePeak or 1.5
  motion.decay=db.bounceDecay or 3;motion.travel=db.bounceTravel or 28
  motion.fade=db.bounceFade or 62
 elseif mode=='pow' then
  motion.duration=db.powDuration or 1.9;motion.start=db.powStartY or 22
  motion.rise=db.powRise or 130;motion.travel=db.powTravel or 24
  motion.fade=db.powFade or 68;motion.powEnabled=db.powEnabled~=false
  motion.phase=db.powPhaseDuration or .11;motion.ratio=db.powRatio or .25
  motion.initialScale=db.powInitScale or 1;motion.peak=db.powMidScale or 2
  motion.finalScale=db.powEndScale or 1
 else
  motion.duration=db.duration or .9;motion.start=db.startY or 22
  motion.rise=db.rise or 65;motion.arc=db.arc or 65
  motion.curve=db.curve or 40;motion.fade=db.fade or 55
 end
 motion.duration=math.max(.3,math.min(3,motion.duration))
 -- Use the global style's normal/critical offsets with the channel's own style.
 motion.offsetX=db[mode..(critical and 'CritX' or 'NormalX')] or 0
 motion.offsetY=db[mode..(critical and 'CritY' or 'NormalY')] or 0
 return motion
end
function manager:BuildMotion(id,critical)
 return self:BuildPresetMotion(self:AnimationPreset(id),critical)
end
function manager:MotionAt(m,p)
 local start=m.start or 0
 local x,y,scale=0,start,1
 if m.mode=='pow' then
  if m.powEnabled and m.critical then
   local phase=math.min(1,p/math.max(.01,m.phase))
   local ratio=math.max(.01,math.min(.99,m.ratio))
   if phase<ratio then scale=m.initialScale+(m.peak-m.initialScale)*phase/ratio
   else scale=m.peak+(m.finalScale-m.peak)*(phase-ratio)/(1-ratio) end
  end
  x=m.dir*(m.travel or 0)*p;y=start+m.rise*p
 elseif m.mode=='popup' then
  local intro=math.max(.05,m.intro)
  local hold=math.min(.9,m.hold)
  if p<intro then local t=p/intro;scale=1+(m.peak-1)*(1-(1-t)*(1-t))
  elseif p<intro+hold then scale=m.peak
  else local t=math.min(1,(p-intro-hold)/math.max(.05,1-intro-hold));scale=1+(m.peak-1)*(1-t)*(1-t) end
  local travel=1-(1-p)*(1-p)
  x=m.dir*(m.travel or 0)*travel;y=start+m.rise*travel
 elseif m.mode=='float' then
  local travel=1-math.pow(1-p,1.55)
  local sway=math.sin(p*math.pi*3)*(m.sway or 0)*(1-p*.25)
  x=m.dir*((m.drift or 0)*p+sway);y=start+m.rise*travel
 elseif m.mode=='bounce' then
  local bounce=math.abs(math.sin(3.5*math.pi*p))*math.exp(-(m.decay or 3)*p)
  local travel=1-math.exp(-4*p)
  x=m.dir*(m.travel or 0)*(.75*p+.25*bounce)
  y=start+m.rise*travel+m.rise*.4*bounce;scale=1+(m.peak-1)*bounce
 else
  x=m.dir*m.arc*p;y=start+m.rise*p+m.curve*4*p*(1-p)
 end
 return x+(m.offsetX or 0),start+(y-start)*m.vdir+(m.offsetY or 0),scale
end
