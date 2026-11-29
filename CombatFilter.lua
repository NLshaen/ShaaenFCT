-- ShaaenFCT | Explicit creation/update of the standard Blizzard Combat Log filter.
-- Add entries to Blizzard_CombatLog_Filters.filters (NOT to the outer settings
-- table). Blizzard's Combat Log configuration reads this exact array.
-- No secret combat-event payloads are read, and the user's selected filter is
-- never changed by this button.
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
 local enabled={
  SWING_DAMAGE=true, SWING_MISSED=true,
  RANGE_DAMAGE=true, RANGE_MISSED=true,
  SPELL_DAMAGE=true, SPELL_MISSED=true, SPELL_HEAL=true,
  SPELL_PERIODIC_DAMAGE=true, SPELL_PERIODIC_HEAL=true,
  SPELL_PERIODIC_MISSED=true, SPELL_PERIODIC_ENERGIZE=true,
  SPELL_AURA_APPLIED=true, SPELL_AURA_REMOVED=true,
  SPELL_AURA_REFRESH=true, SPELL_DISPEL=true,
  SPELL_STOLEN=true, SPELL_INTERRUPT=true,
  SPELL_CAST_START=true, SPELL_CAST_SUCCESS=true, SPELL_CAST_FAILED=true,
 }
 -- All available SPELL / SPELL_PERIODIC events, not only hard-coded ones.
 if type(COMBATLOG_EVENT_LIST)=='table' then
  for event in pairs(COMBATLOG_EVENT_LIST) do
   if type(event)=='string' and
      (event:match('^SPELL_') or event:match('^RANGE_') or event:match('^SWING_')) then
    enabled[event]=true
   end
  end
 end
 return enabled
end

local function list()
 local root=rawget(_G,'Blizzard_CombatLog_Filters')
 if type(root)~='table' or type(root.filters)~='table' then return nil end
 return root.filters
end
local function findFilter(filters)
 if type(filters)~='table' then return nil end
 for i,entry in ipairs(filters) do
  if type(entry)=='table' and entry.name==NAME then return i,entry end
 end
end
local function ensureLoaded()
 if list() then return true end
 if C_AddOns and type(C_AddOns.LoadAddOn)=='function' then
  pcall(C_AddOns.LoadAddOn,'Blizzard_CombatLog')
 elseif type(LoadAddOn)=='function' then
  pcall(LoadAddOn,'Blizzard_CombatLog')
 end
 return list()~=nil
end
local function defaultTemplate()
 local template=rawget(_G,'DEFAULT_COMBATLOG_FILTER_TEMPLATE')
 if type(template)=='table' then return copyTable(template) end
 -- Some Classic builds only expose the saved default filters.
 local defaults=rawget(_G,'Blizzard_CombatLog_Filter_Defaults')
 if type(defaults)=='table' and type(defaults.filters)=='table'
     and type(defaults.filters[1])=='table' then
  return copyTable(defaults.filters[1])
 end
 return nil
end

function module:Create()
 if InCombatLockdown and InCombatLockdown() then
  return false,'Cannot edit Blizzard combat-log filters during combat.'
 end
 if not ensureLoaded() then
  return false,'Blizzard Combat Log filter configuration is unavailable on this client.'
 end
 local filters=list()
 local mine=rawget(_G,'COMBATLOG_FILTER_MINE')
 local pet=rawget(_G,'COMBATLOG_FILTER_MY_PET')
 if type(mine)~='number' or type(pet)~='number' then
  return false,'Blizzard player/pet filter flags are unavailable.'
 end
 local idx,existing=findFilter(filters)
 local entry=existing
 if not entry then
  entry=defaultTemplate()
  if not entry then
   return false,'Blizzard did not provide a usable combat-log filter template.'
  end
 end
 entry.name=NAME
 entry.hasQuickButton=true
 entry.quickButtonName=NAME
 entry.tooltip='ShaaenFCT: damage and spells by me and my pet; melee/ranged hits and misses.'
 entry.quickButtonDisplay={solo=true,party=true,raid=true}
 -- These are the same nested event/source structures consumed by Blizzard's
 -- Combat Log settings window. Do not include target filters or other players.
 entry.filters={
  {eventList=eventList(),sourceFlags={[mine]=true,[pet]=true},destFlags=nil},
 }
 if not idx then
  table.insert(filters,entry)
  idx=#filters
 end
 -- The filter is saved in Blizzard's own saved-variable table. Refresh a
 -- currently open configuration window without changing the selected filter.
 local view=rawget(_G,'ChatConfigFrame')
 if view and type(view.IsShown)=='function' and view:IsShown() then
  local update=rawget(_G,'CombatConfig_Settings_Update')
  if type(update)=='function' then pcall(update) end
 end
 local quick=rawget(_G,'Blizzard_CombatLog_Update_QuickButtons')
 if type(quick)=='function' then pcall(quick) end
 return true,idx,existing and 'updated' or 'created'
end
function module:Available()
 return list()~=nil
end
function module:Exists()
 return findFilter(list())~=nil
end
return module
