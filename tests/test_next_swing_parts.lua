-- Pure timeline tests: NEVER read, compare, format, or stringify secret damage.
local secret0=setmetatable({}, {__tostring=function()error('hidden 0 converted')end,
  __eq=function()error('hidden 0 compared')end})
local secret25=setmetatable({}, {__tostring=function()error('hidden hit converted')end,
  __eq=function()error('hidden hit compared')end})
function issecretvalue(v)return rawequal(v,secret0) or rawequal(v,secret25)end
function GetSpellInfo(id)
 local map={[78]='Heroic Strike',[123]='Heroic Strike',[2973]='Raptor Strike',
  [1978]='Raptor Strike',[845]='Cleave',[6807]='Maul'}
 return map[id]
end
assert(loadfile('NextSwingParts.lua'))('ShaaenFCT')
local parts=assert(ShaaenFCTNextSwingParts)
-- Lua supports independently keyed frame objects as plate locators.
local warriorPlate,hunterPlate,otherPlate,bearPlate={},{},{},{}
local displayed={}
local function emit(h) displayed[#displayed+1]=h end
local function hit(plate,amount,action,kind)
 return {plate=plate,amount=amount,action=action or 'WOUND',kind=kind or 'physical'}
end
local function clear() parts:Reset();displayed={} end

clear()
assert(parts:NoteCast(78,warriorPlate,1))
local phantom=hit(warriorPlate,secret0)
assert(parts:Route(phantom,1.00,'all',emit)=='held')
assert(#displayed==0,'first part must not flash in All Damage')
local actual=hit(warriorPlate,secret25)
assert(parts:Route(actual,1.15,'all',emit)=='paired')
parts:Tick(1.35)
assert(#displayed==1 and displayed[1]==actual,'late Heroic Strike must replace empty part')

clear()
assert(parts:NoteCast(2973,hunterPlate,3.0))
local p=hit(hunterPlate,secret0)
assert(parts:Route(p,3.0,'coverage',emit)=='held')
assert(#displayed==1 and displayed[1]==p and p._nextSwingHoldUntil==3.3)
local r=hit(hunterPlate,secret25)
assert(parts:Route(r,3.15,'coverage',emit)=='paired')
assert(p._nextSwingDropped==true and displayed[2]==r,
 'Coverage first part must be discarded before matching log credits')
parts:Tick(3.35)
assert(#displayed==2, 'paired hit should not be emitted twice')

clear()
assert(parts:NoteCast(845,warriorPlate,6))
local alone=hit(warriorPlate,secret25)
parts:Route(alone,6.0,'all',emit)
parts:Tick(6.29)
assert(#displayed==0)
parts:Tick(6.31)
assert(#displayed==1 and displayed[1]==alone,'single legitimate Cleave must survive hold')

clear()
assert(parts:NoteCast(6807,bearPlate,8))
local a=hit(bearPlate,secret25)
parts:Route(a,8.0,'all',emit)
local unrelated=hit(otherPlate,secret25)
parts:Route(unrelated,8.10,'all',emit)
assert(#displayed==1 and displayed[1]==unrelated,'another mob must not be paired')
parts:Tick(8.35)
assert(#displayed==2 and displayed[2]==a,'Maul original hit should release')

clear()
assert(parts:NoteCast(78,warriorPlate,10))
local x=hit(warriorPlate,secret25,'WOUND','magical')
parts:Route(x,10,'all',emit)
assert(displayed[1]==x,'magical proc beside swing must not be suppressed')
local miss=hit(warriorPlate,'MISS','MISS','unknown');miss.notice='MISS'
parts:Route(miss,10.05,'all',emit)
assert(displayed[2]==miss,'MISS and avoidance notices remain visible')
local m=hit(warriorPlate,secret25)
parts:Route(m,10.15,'all',emit)
parts:Tick(10.47)
assert(displayed[3]==m,'physical unpaired hit must eventually show')

clear()
assert(not parts:NoteCast(99999,warriorPlate,12),'unknown spells must never arm pairing')
local normal=hit(warriorPlate,secret25)
parts:Route(normal,12,'all',emit)
assert(displayed[1]==normal,'normal attacks are never delayed')
assert(parts:NoteCast(78,warriorPlate,15))
local expired=hit(warriorPlate,secret25)
parts:Route(expired,22,'all',emit)
assert(displayed[2]==expired,'expired cast must not steal an attack')
clear()
assert(parts:NoteCast(78,warriorPlate,25))
local vanish=hit(warriorPlate,secret0)
parts:Route(vanish,25,'coverage',emit)
parts:Forget(warriorPlate)
assert(vanish._nextSwingDropped,'recycled nameplate must discard pending first part')
parts:Tick(25.35)
assert(#displayed==1,'recycled plate must not create another number')
print('PASS next-swing matching: Heroic Strike, Raptor Strike, Cleave, Maul, delayed hits, protected damage and miss preservation')
