-- Pair only confirmed on-next-swing casts with victim-only physical hits.
-- WoW Forever may report Heroic Strike / Raptor Strike as a hidden zero part
-- and a real hit, sometimes separated by one frame. Do not inspect amounts.
-- Inspired by BattleText Forever's HoldFirstPart and SecondPart approach.
local parts = {}
local PART_WAIT = 0.30
local CAST_LIFETIME = 6.0
local spellBases = {
 {6807,'Maul'}, {78,'Heroic Strike'}, {845,'Cleave'}, {2973,'Raptor Strike'},
}
local armed = setmetatable({}, {__mode='k'})
local pending = setmetatable({}, {__mode='k'})
local stats = {armed=0,held=0,paired=0,released=0,unknown=0}
parts.stats = stats
parts.WAIT = PART_WAIT

local function public(value)
 if type(issecretvalue)=='function' then
  local ok,secret=pcall(issecretvalue,value)
  if not ok or secret then return false end
 end
 if type(canaccessvalue)=='function' then
  local ok,allowed=pcall(canaccessvalue,value)
  if not ok or allowed==false then return false end
 end
 return true
end

local names
local function nextSwingName(id)
 if not public(id) or type(id)~='number' then return nil end
 if not names then
  names={}
  for _,spell in ipairs(spellBases) do
   names[spell[2]:lower()]=spell[2]
   if type(GetSpellInfo)=='function' then
    local ok,name=pcall(GetSpellInfo,spell[1])
    if ok and public(name) and type(name)=='string' then names[name:lower()]=spell[2] end
   elseif C_Spell and type(C_Spell.GetSpellInfo)=='function' then
    local ok,info=pcall(C_Spell.GetSpellInfo,spell[1])
    if ok and public(info) and type(info)=='table' and public(info.name)
      and type(info.name)=='string' then names[info.name:lower()]=spell[2] end
   end
  end
 end
 for _,spell in ipairs(spellBases) do if id==spell[1] then return spell[2] end end
 local name
 if type(GetSpellInfo)=='function' then
  local ok,found=pcall(GetSpellInfo,id)
  if ok and public(found) and type(found)=='string' then name=found end
 elseif C_Spell and type(C_Spell.GetSpellInfo)=='function' then
  local ok,info=pcall(C_Spell.GetSpellInfo,id)
  if ok and public(info) and type(info)=='table' and public(info.name)
    and type(info.name)=='string' then name=info.name end
 end
 return name and names[name:lower()] or nil
end

function parts:Reset()
 armed=setmetatable({}, {__mode='k'})
 pending=setmetatable({}, {__mode='k'})
end

-- Blizzard may recycle a nameplate frame for a different creature. Pending
-- amounts must never follow the recycled plate or steal a new target's hit.
function parts:Forget(plate)
 if not plate then return end
 local first=pending[plate]
 if first and first.immediate then first.hit._nextSwingDropped=true end
 pending[plate]=nil
 armed[plate]=nil
end

function parts:NoteCast(spellId,plate,now)
 if not plate then return false end
 local name=nextSwingName(spellId)
 if not name then return false end
 armed[plate]={name=name,at=now}
 stats.armed=stats.armed+1
 return true
end

-- All Damage: held events are displayed only when the wait ends.
-- Coverage: held hits are queued immediately but tagged to block matching
-- until the wait ends, so combat-log credits can still match the real hit.
function parts:Route(hit,now,mode,emit)
 self:Tick(now)
 local plate=hit and hit.plate
 local cast=plate and armed[plate]
 if not cast or now<cast.at or now-cast.at>CAST_LIFETIME or hit.notice
    or hit.kind~='physical' or (hit.action~='WOUND' and hit.action~='DAMAGE') then
  emit(hit)
  return 'regular'
 end
 local first=pending[plate]
 if first and first.cast==cast and now>=first.at and now-first.at<=PART_WAIT then
  -- A second physical hit on the same target: the first was the empty part.
  pending[plate]=nil
  armed[plate]=nil
  if first.immediate then first.hit._nextSwingDropped=true end
  stats.paired=stats.paired+1
  emit(hit)
  return 'paired'
 end
 hit._nextSwingHoldUntil=now+PART_WAIT
 local immediate=mode=='coverage'
 pending[plate]={hit=hit,at=now,untilAt=now+PART_WAIT,cast=cast,
                 emit=emit,immediate=immediate}
 stats.held=stats.held+1
 if immediate then emit(hit) end
 return 'held'
end

function parts:Tick(now)
 for plate,first in pairs(pending) do
  if now>=first.untilAt then
   pending[plate]=nil
   if armed[plate]==first.cast then armed[plate]=nil end
   stats.released=stats.released+1
   if not first.immediate then first.emit(first.hit) end
  end
 end
 for plate,cast in pairs(armed) do
  if now-cast.at>CAST_LIFETIME then armed[plate]=nil end
 end
end

_G.ShaaenFCTNextSwingParts=parts
