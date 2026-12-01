-- Each of five channel anchors can run its own animation preset.
local settings={
 damageDeal={animationPreset='bounce'},healingReceived={animationPreset='float'},
 damageReceived={animationPreset='popup'},ability={animationPreset='pow'},extra={animationPreset='arc'},
}
ShaaenFCTFrameManager={Setting=function(_,id)return settings[id]end}
shaaenFCTDB={animationStyle='float',duration=.9,startY=22,rise=65,arc=65,curve=40,
 popupDuration=.85,popupStartY=28,popupRise=35,popupTravel=28,popupPeak=1.8,popupIn=18,popupHold=22,popupFade=64,
 floatDuration=1.15,floatStartY=32,floatRise=110,floatDrift=24,floatSway=15,
 bounceDuration=1,bounceStartY=27,bounceHeight=62,bouncePeak=1.5,bounceDecay=3,bounceTravel=28,
 powDuration=1.9,powStartY=22,powRise=130,powTravel=24,powEnabled=true,
 powPhaseDuration=.11,powRatio=.25,powInitScale=1,powMidScale=2,powEndScale=1,
 direction='alternate',verticalDirection='up'}
assert(loadfile('FrameMotion.lua'))('shaaenFCT')
local m=ShaaenFCTFrameManager
for id,expected in pairs({damageDeal='bounce',healingReceived='float',damageReceived='popup',ability='pow',extra='arc'}) do
 assert(m:AnimationPreset(id)==expected)
 local c=m:BuildMotion(id,true)
 assert(c.mode==expected and c.duration>.2)
 local x,y,scale=m:MotionAt(c,.5)
 assert(type(x)=='number' and type(y)=='number' and type(scale)=='number')
 assert(y==y and math.abs(y)<1000)
end
-- Overkill picks its own preset using the SAME motion engine, not a frame's mode.
local independent=m:BuildPresetMotion('popup',true)
assert(independent.mode=='popup' and independent.duration==shaaenFCTDB.popupDuration)
local ix,iy,iscale=m:MotionAt(independent,.3)
assert(type(ix)=='number' and type(iy)=='number' and iscale>1)
assert(settings.damageDeal.animationPreset=='bounce','overkill choice mutated frame settings')
local defaulted=m:BuildPresetMotion('invalid',true)
assert(defaulted.mode=='float','invalid overkill preset must fall back safely')
settings.extra.animationPreset='global'
assert(m:AnimationPreset('extra')=='float')
settings.extra.animationPreset='missing'
assert(m:AnimationPreset('extra')=='float')
settings.extra.animationPreset='pow'
local pow=m:BuildMotion('extra',true)
local x,y,scale=m:MotionAt(pow,.05)
assert(scale>1,'POW critical should burst to its peak')
local normal=m:BuildMotion('extra',false)
local _,_,normalScale=m:MotionAt(normal,.05)
assert(normalScale==1,'non-critical POW must not pop')
print('PASS motion: five independent presets, inherited global, critical POW scaling')
