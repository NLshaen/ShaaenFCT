-- ShaaenFCT / staggered combat-text spawns.
-- Reads only ordinary font sizes, timestamps and SavedVariables. Never inspect
-- (or even pass in) combat payloads: UNIT_COMBAT values may be secret on Forever.
local scatter={}
local recent=setmetatable({}, {__mode='k'})
local max,abs,min=math.max,math.abs,math.min
local lanes={
 {0,0},{-1,0},{1,0},{0,1},{-1,1},{1,1},
 {-2,0},{2,0},{-2,1},{2,1},{0,2},{-1,2},{1,2},
 {-2,2},{2,2},{-1,3},{1,3},{0,3},{-3,1},{3,1},
}
local function clock()
 return type(GetTime)=='function' and GetTime() or 0
end
local function clamp(v,lo,hi,fallback)
 if type(v)~='number' or v~=v then return fallback end
 return max(lo,min(hi,v))
end
-- All five Spread controls use whole percentages, including imported values.
local function percent(value)
 return math.floor(clamp(value,0,100,75)+.5)
end
-- All randomness is chosen ONCE when the number appears. Nothing is rerolled
-- each frame; scrolling text never vibrates or jumps unexpectedly.
function scatter:Reserve(anchor,fontSize,lifetime,intensity)
 local power=percent(intensity)/100
 if not anchor or power==0 then return {x=0,y=0,drift=0,wiggle=0,lift=0,speed=1} end
 local size=clamp(fontSize,10,110,28)
 -- The old nonzero baseline (.65/.75) made 1% nearly as scattered as
 -- 75%. Scale the actual lane separation from zero to the former 100%
 -- maximum, not merely the tiny random jitter around each lane.
 local width=max(74,size*3.05)*1.25*power
 local height=max(37,size*1.55)*1.15*power
 local now=clock()
 local group=recent[anchor]
 if not group then group={};recent[anchor]=group end
 -- A bounded per-anchor history handles many rapid DoT/cleave hits without a
 -- permanent registry or a per-frame collision check.
 for i=#group,1,-1 do
  if group[i].untilTime<=now then table.remove(group,i) end
 end
 local best,score
 for _,lane in ipairs(lanes) do
  local x,y=lane[1]*width,lane[2]*height
  local cost=(abs(lane[1])*.16+lane[2]*.17)+(math.random()*.12)
  for _,prev in ipairs(group) do
   -- Keep enough room for both normal and critical strings. Compare their
   -- approximate glyph footprint, never their damage amount or its digits.
   local dx=(x-prev.x)/max(width,prev.width)
   local dy=(y-prev.y)/max(height,prev.height)
   local d=dx*dx+dy*dy
   if d<1.1 then cost=cost+100/(.25+d)
   elseif d<2 then cost=cost+5/(.25+d) end
  end
  if not score or cost<score then score,best=cost,{x=x,y=y} end
 end
 local fuzz=power*8
 local x=best.x+((math.random()*2-1)*fuzz)
 local y=best.y+((math.random()*2-1)*fuzz*.5)
 group[#group+1]={x=x,y=y,width=width,height=height,
  untilTime=now+clamp(lifetime,.3,4,1)*1.05}
 if #group>20 then table.remove(group,1) end
 return {
  x=x,y=y,
  drift=(math.random()*2-1)*22*power,
  wiggle=(math.random()*2-1)*12*power,
  lift=(math.random()*2-1)*12*power,
  speed=1+(math.random()*2-1)*.12*power,
 }
end
-- Each animation preset has its own dispersion intensity. Missing settings
-- from old profiles fall back to the original global value. Only configuration
-- values are examined; combat payloads remain untouched (WoW Forever safe).
local validPresets={arc=true,popup=true,float=true,bounce=true,pow=true}
function scatter:Intensity(settings,preset)
 settings=type(settings)=='table' and settings or {}
 if not validPresets[preset] then
  preset=validPresets[settings.animationStyle] and settings.animationStyle or 'arc'
 end
 local value=settings[preset..'Spread']
 if type(value)~='number' then value=settings.randomSpread end
 return percent(value)
end
-- Centered effects (e.g. Overkill) share the animated jitter without taking
-- a lateral lane from ordinary damage. Their initial coordinates stay (0,0).
function scatter:CenterMotion(intensity)
 local power=percent(intensity)/100
 return {
  x=0,y=0,
  drift=(math.random()*2-1)*14*power,
  wiggle=(math.random()*2-1)*8*power,
  lift=(math.random()*2-1)*8*power,
  speed=1+(math.random()*2-1)*.08*power,
 }
end
function scatter:Motion(spread,p)
 if not spread then return 0,0 end
 p=clamp(p,0,1,0)
 -- Early drift is gentle: it will not undo the initial lane separation.
 local x=(spread.drift or 0)*p+(spread.wiggle or 0)*math.sin(math.pi*p)
 local y=(spread.lift or 0)*math.sin(math.pi*p*.7)
 return x,y
end
function scatter:Clear(anchor)
 if anchor then recent[anchor]=nil end
end
_G.ShaaenFCTMotionScatter=scatter
return scatter
