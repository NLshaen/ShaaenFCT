-- Mocked Blizzard Combat Log configuration and the explicit ShaaenFCT button.
COMBATLOG_FILTER_MINE=11
COMBATLOG_FILTER_MY_PET=13
COMBATLOG_EVENT_LIST={SPELL_DRAIN=true,SPELL_PERIODIC_LEECH=true,
 RANGE_DAMAGE=true,SWING_DAMAGE=true,ENVIRONMENTAL_DAMAGE=true}
local initial={{name='My Actions',keep='first'},{name='What happened to me?',keep='second'}}
Blizzard_CombatLog_Filters={filters=initial,currentFilter=2}
DEFAULT_COMBATLOG_FILTER_TEMPLATE={settings={dateFormat='test'},colors={default={.2,.3,.4}},filters={}}
local refreshes,updates=0,0
Blizzard_CombatLog_Update_QuickButtons=function()refreshes=refreshes+1 end
CombatConfig_Settings_Update=function()updates=updates+1 end
ChatConfigFrame={IsShown=function()return true end}
local module=dofile('CombatFilter.lua')
assert(module:Available() and not module:Exists())
local ok,index,status=module:Create()
assert(ok and index==3 and status=='created')
assert(#Blizzard_CombatLog_Filters.filters==3)
assert(#Blizzard_CombatLog_Filters==0, 'The filter was written into the wrong table level')
assert(Blizzard_CombatLog_Filters.currentFilter==2, 'Do not switch selected combat log tab')
assert(initial[1].keep=='first' and initial[2].keep=='second')
local created=initial[3]
assert(module:Exists() and created.name=='ShaaenFCT' and created.quickButtonName=='ShaaenFCT')
assert(created.hasQuickButton and created.quickButtonDisplay.raid)
assert(created.settings.dateFormat=='test' and created.colors.default[2]==.3)
assert(#created.filters==1)
local f=created.filters[1]
assert(f.sourceFlags[11] and f.sourceFlags[13] and f.destFlags==nil)
assert(f.eventList.SWING_DAMAGE and f.eventList.SWING_MISSED)
assert(f.eventList.RANGE_DAMAGE and f.eventList.RANGE_MISSED)
assert(f.eventList.SPELL_MISSED and f.eventList.SPELL_PERIODIC_LEECH and f.eventList.SPELL_DRAIN)
assert(not f.eventList.ENVIRONMENTAL_DAMAGE)
assert(updates==1 and refreshes==1)
created.settings.custom='preserve'
created.filters[1].sourceFlags[11]=nil
local again,idx,action=module:Create()
assert(again and idx==3 and action=='updated')
assert(#Blizzard_CombatLog_Filters.filters==3, 'Repeated clicks must not duplicate custom filters')
assert(created.settings.custom=='preserve' and created.filters[1].sourceFlags[11])
assert(updates==2 and refreshes==2)
ChatConfigFrame={IsShown=function()return false end}
assert(module:Create())
assert(updates==2, 'Do not refresh a hidden config window')
InCombatLockdown=function()return true end
local denied,reason=module:Create()
assert(not denied and reason:find('combat'))
assert(#Blizzard_CombatLog_Filters.filters==3)
InCombatLockdown=nil
Blizzard_CombatLog_Filters=nil
local loaded=0
C_AddOns={LoadAddOn=function(name)
 assert(name=='Blizzard_CombatLog')
 loaded=loaded+1
 Blizzard_CombatLog_Filters={filters={{name='Existing'}},currentFilter=1}
end}
assert(module:Create())
assert(loaded==1 and Blizzard_CombatLog_Filters.filters[2].name=='ShaaenFCT')
assert(Blizzard_CombatLog_Filters.currentFilter==1)
COMBATLOG_FILTER_MY_PET=nil
local bad,msg=module:Create()
assert(not bad and msg:find('flags'))
assert(#Blizzard_CombatLog_Filters.filters==2)
print('Blizzard combat-log custom filter mock PASS')
