-- ShaaenFCT | User-triggered Blizzard combat-log filter creation.
-- This changes Blizzard's visual combat-log filtering only; it does not
-- bypass any WoW Forever protected combat events or infer damage sources.
local module={}
_G.ShaaenFCTCombatFilter=module
local NAME='ShaaenFCT'
local function copyTable(source)
 if type(source)~='table' then return {} end
 local out={}
 for k,v in pairs(source) do out[k]=type(v)=='table' and copyTable(v) or v end
 return out
end
local function eventList()
 local events={
  SWING_DAMAGE=true,SWING_MISSED=true,
  RANGE_DAMAGE=true,RANGE_MISSED=true,
  SPELL_DAMAGE=true,SPELL_MISSED=true,SPELL_HEAL=true,
  SPELL_PERIODIC_DAMAGE=true,SPELL_PERIODIC_HEAL=true,
  SPELL_PERIODIC_MISSED=true,SPELL_PERIODIC_ENERGIZE=true,
  SPELL_AURA_APPLIED=true,SPELL_AURA_REMOVED=true,
  SPELL_AURA_REFRESH=true,SPELL_DISPEL=true,
  SPELL_STOLEN=true,SPELL_INTERRUPT=true,
  SPELL_CAST_START=true,SPELL_CAST_SUCCESS=true,SPELL_CAST_FAILED=true,
 }
 -- Include all supported periodic and spell event names, including unusual
 -- variants present on this WoW build, not just known event spellings.
 if type(COMBATLOG_EVENT_LIST)=='table' then
  for name in pairs(COMBATLOG_EVENT_LIST) do
   if type(name)=='string' and
      (name:match('^SPELL_') or name:match('^RANGE_') or name:match('^SWING_')) then
    events[name]=true
   end
  end
 end
 return events
end
local function findFilter(filters)
 for idx,item in ipairs(filters) do
  if type(item)=='table' and item.name==NAME then return idx,item end
 end
end
function module:Create()
 -- Blizzard's module is load-on-demand on some Classic clients.
 if type(Blizzard_CombatLog_Filters)~='table' then
  if C_AddOns and type(C_AddOns.LoadAddOn)=='function' then
   pcall(C_AddOns.LoadAddOn,'Blizzard_CombatLog')
  elseif type(LoadAddOn)=='function' then
   pcall(LoadAddOn,'Blizzard_CombatLog')
  end
 end
 local filters=Blizzard_CombatLog_Filters
 if type(filters)~='table' then
  return false,'Blizzard combat-log filter API is unavailable on this client.'
 end
 local mine=rawget(_G,'COMBATLOG_FILTER_MINE')
 local pet=rawget(_G,'COMBATLOG_FILTER_MY_PET')
 if not mine or not pet then
  return false,'Blizzard personal/pet combat-log flags are unavailable.'
 end
 local idx,found=findFilter(filters)
 local template=type(DEFAULT_COMBATLOG_FILTER_TEMPLATE)=='table'
  and copyTable(DEFAULT_COMBATLOG_FILTER_TEMPLATE) or {}
 local entry=found or template
 entry.name=NAME
 entry.hasQuickButton=true
 entry.quickButtonName=NAME
 entry.tooltip='ShaaenFCT: my damage and my pet, melee/ranged damage+miss, all periodic and spell events.'
 entry.quickButtonDisplay={solo=true,party=true,raid=true}
 -- Do NOT add destination flags: the requested source is only player + pet.
 entry.filters={
  {eventList=eventList(),sourceFlags={[mine]=true,[pet]=true},destFlags=nil}
 }
 if not idx then
  table.insert(filters,entry)
  idx=#filters
 end
 if type(Blizzard_CombatLog_Update_QuickButtons)=='function' then
  pcall(Blizzard_CombatLog_Update_QuickButtons)
 end
 -- Do not call Blizzard_CombatLog_ApplyFilters on global active settings:
 -- it would silently change the user's currently selected combat-log tab.
 return true,idx
end
function module:Available()
 return type(Blizzard_CombatLog_Filters)=='table'
end
function module:Exists()
 return type(Blizzard_CombatLog_Filters)=='table' and
  findFilter(Blizzard_CombatLog_Filters)~=nil
end
