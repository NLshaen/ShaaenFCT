-- Tests focus on crowding and direction stability without a game client.
local now=100
GetTime=function()return now end
math.randomseed(30451)
local scatter=assert(dofile('MotionScatter.lua'))
local plate={}
local burst={}
for i=1,16 do
 local value=scatter:Reserve(plate,i%3==0 and 41 or 27,1.4,80)
 assert(type(value.x)=='number' and type(value.y)=='number')
 assert(value.speed>.86 and value.speed<1.14)
 burst[#burst+1]=value
end
-- Four overlapping labels should be separated by a readable distance.
for i=1,4 do
 for j=i+1,4 do
  local a,b=burst[i],burst[j]
  assert(math.abs(a.x-b.x)>35 or math.abs(a.y-b.y)>23,
   'first four hits occupy near-identical starts: '..i..', '..j)
 end
end
-- New hits can reserve new positions without inspecting a combat amount.
local other=scatter:Reserve({},27,1.4,80)
assert(math.abs(other.x)<15 and math.abs(other.y)<15,'independent anchors need independent lanes')
local driftX,driftY=scatter:Motion(burst[3],.65)
assert(type(driftX)=='number' and type(driftY)=='number')
local sameX,sameY=scatter:Motion(burst[3],.65)
assert(driftX==sameX and driftY==sameY,'randomness must be chosen at spawn, not OnUpdate')
local off=scatter:Reserve(plate,40,1.4,0)
assert(off.x==0 and off.y==0 and off.speed==1,'zero intensity must disable scatter')
now=103
local new=scatter:Reserve(plate,27,1.0,80)
assert(math.abs(new.x)<15 and math.abs(new.y)<15,'expired hits must release lanes')
scatter:Clear(plate)
local clear=scatter:Reserve(plate,27,1.0,80)
assert(math.abs(clear.x)<15 and math.abs(clear.y)<15,'explicit cleanup must release lanes')
print('PASS motion scatter: per-anchor lane spacing, bounded history, drift and defaults')
-- Each preset resolves its own SavedVariable without leaking to other styles.
local db={animationStyle='float',randomSpread=66,
 arcSpread=0,popupSpread=20,floatSpread=60,bounceSpread=100,powSpread=45}
for style,expected in pairs({arc=0,popup=20,float=60,bounce=100,pow=45}) do
 assert(scatter:Intensity(db,style)==expected,style..' per-animation spread mismatch')
end
assert(scatter:Intensity(db,'global')==60,'invalid preset must use active style')
assert(scatter:Intensity({animationStyle='pow',randomSpread=38},'popup')==38,
 'legacy configuration must preserve its global spread')
assert(scatter:Intensity({arcSpread=-25,randomSpread=75},'arc')==0)
assert(scatter:Intensity({powSpread=250,randomSpread=75},'pow')==100)
assert(scatter:Intensity(nil,'arc')==75)
local none=scatter:Reserve({},28,1.3,scatter:Intensity(db,'arc'))
assert(none.x==0 and none.y==0 and none.speed==1,
 'arc 0% should have no random offset or speed changes')
local plenty=scatter:Reserve({},28,1.3,scatter:Intensity(db,'bounce'))
assert(type(plenty.x)=='number' and type(plenty.y)=='number')
print('PASS independent spread: Arc/Popup/Float/Bounce/POW, 0-100%, legacy fallback')

-- A low percentage must no longer inherit a large minimum lane gap.
-- Fresh anchors + identical random seeds isolate the physical Spread scale.
local function laneDistance(pct)
 math.randomseed(9314)
 local anchor={}
 scatter:Reserve(anchor,28,1.2,pct)
 local second=scatter:Reserve(anchor,28,1.2,pct)
 return math.sqrt(second.x*second.x+second.y*second.y)
end
local distances={}
for _,pct in ipairs({0,1,25,50,75,100}) do
 distances[pct]=laneDistance(pct)
end
assert(distances[0]==0, '0% must remove all extra lane offsets')
for _,pair in ipairs({{0,1},{1,25},{25,50},{50,75},{75,100}}) do
 assert(distances[pair[2]]>distances[pair[1]],
  ('Spread %d%% must be visibly lower than %d%%'):format(pair[1],pair[2]))
end
for _,pct in ipairs({1,25,50,75}) do
 local ratio=distances[pct]/distances[100]
 assert(math.abs(ratio-pct/100)<.02,
  ('Spread %d%% should be proportional, got %.4f'):format(pct,ratio))
end
assert(scatter:Intensity({arcSpread=24.49},'arc')==24)
assert(scatter:Intensity({arcSpread=24.5},'arc')==25)
assert(scatter:Intensity({arcSpread=101},'arc')==100)
assert(scatter:Intensity({arcSpread=-1},'arc')==0)
assert(scatter:Intensity({randomSpread=35.6},'arc')==36)
assert(scatter:Intensity({arcSpread=0/0},'arc')==75)
local function centerDrift(pct)
 math.randomseed(1001)
 local value=scatter:CenterMotion(pct)
 assert(value.x==0 and value.y==0,'Overkill must remain centered')
 return math.abs(value.drift)+math.abs(value.wiggle)+math.abs(value.lift)
end
assert(centerDrift(0)==0)
assert(math.abs(centerDrift(50)/centerDrift(100)-.5)<.00001)
print('PASS rational spread: linear lane distances, integer percentages, and centered Overkill motion')
