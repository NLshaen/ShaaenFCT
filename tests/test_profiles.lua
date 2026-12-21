-- Profiles are data, never executable Lua. Test saved settings and strict import.
local frameManager={}
function frameManager:Configure(db) self.last=db;self.refreshes=(self.refreshes or 0)+1 end
_G.ShaaenFCTFrameManager=frameManager
local service=assert(loadfile('Profiles.lua'))('shaaenFCT') or _G.ShaaenFCTProfiles
service=assert(_G.ShaaenFCTProfiles)
local defaults={font='Arial',size=27,enabled=true,critScale=1.5,outline=true,
 animationStyle='arc',overkillAnimationPreset='arc',popupDuration=.85,damageSource='coverage',uiColorStyle='ember',uiAppearancePreset='modern',closeSettingsOnCombat=true,
 uiFont='Arial Narrow',windowScale=100,discordInvite='',settingsSection='general'}
local ranges={size={10,70},critScale={1,2.5},popupDuration={.3,2.5}}
local db={font='Custom Font',size=33,enabled=false,critScale=1.7,outline=false,
 animationStyle='pow',overkillAnimationPreset='bounce',popupDuration=1.5,damageSource='coverage',uiColorStyle='glacier',uiAppearancePreset='blizzard',closeSettingsOnCombat=false,
 uiFont='Arial Narrow',windowScale=103,discordInvite='PRIVATE_INVITE',settingsSection='frame',
 frameAnchors={damageDeal={x=-121,y=45,scale=1.1,enabled=true,
   animationPreset='bounce',style={opacity=.75,textColor={1,.45,.24},normalDamageColor={.12,.34,.56},criticalDamageColor={.91,.83,.17},width=215,borderEnabled=false,fontOutline=false,fontShadow=true,fontOpacity=.45,fontTextSize=88}},
 extra={x=30,animationPreset='pow',style={viewXPText=false,
     viewMoneyText=true,viewReputationText=false,viewCombatText=false,fontOutline=true,fontShadow=false,fontOpacity=.85,fontTextSize=22}}}}
service:Configure(db,defaults,ranges)
assert(service:GetActiveName()=='Default')
assert(service:Save('Raid profile'))
assert(service:GetActiveName()=='Raid profile' and db.activeProfile=='Raid profile')
assert(db.savedProfiles['Raid profile'].font=='Custom Font')
assert(db.savedProfiles['Raid profile'].frameAnchors.damageDeal.animationPreset=='bounce')
local shared=assert(service:Export('Raid profile'))
assert(shared:find('uiAppearancePreset|s|blizzard',1,true) and shared:find('closeSettingsOnCombat|b|0',1,true))
assert(shared:sub(1,5)=='SFC1:')
assert(shared:find('overkillAnimationPreset|s|bounce',1,true))
assert(shared:find('frameAnchors.extra.style.viewXPText|b|0',1,true)
       and shared:find('frameAnchors.extra.style.viewReputationText|b|0',1,true)
       and shared:find('frameAnchors.extra.style.viewMoneyText|b|1',1,true),
       'EXTRA visibility flags must be included in shared profiles')
assert(shared:find('frameAnchors.extra.style.viewCombatText|b|0',1,true)
       and shared:find('frameAnchors.extra.style.fontOutline|b|1',1,true)
       and shared:find('frameAnchors.damageDeal.style.fontOutline|b|0',1,true),
       'new EXTRA combat switch and per-frame outline must round-trip in profiles')
assert(shared:find('frameAnchors.damageDeal.style.fontShadow|b|1',1,true)
 and shared:find('frameAnchors.damageDeal.style.fontOpacity|n|0.45',1,true)
 and shared:find('frameAnchors.damageDeal.style.fontTextSize|n|88',1,true),
 'font shadow/opacity/size must survive saved profile export')
assert(shared:find('normalDamageColor',1,true) and shared:find('criticalDamageColor',1,true),
       'separate normal and critical colors missing from exported profile')
assert(not shared:find('PRIVATE_INVITE',1,true),'private Discord invitation must not export')
assert(not shared:find('settingsSection',1,true),'current GUI tab must not export')
assert(not shared:find('borderColor',1,true),'obsolete border colors must not export')
-- Import old SFC1 exports with borderColor but silently discard the obsolete value.
local legacy=shared..';frameAnchors.damageDeal.style.borderColor.1|n|0.5'
local okLegacy,errLegacy=service:Import(legacy,'Legacy border')
assert(okLegacy,errLegacy)
assert(db.activeProfile=='Raid profile', 'legacy import must not activate automatically')
assert(db.savedProfiles['Legacy border'].frameAnchors.damageDeal.style.borderColor==nil)
service:Delete('Legacy border')

-- The portable code must reconstruct the same settings in a different account.
local fresh={frameAnchors={},font='Arial',size=27,enabled=true}
service:Configure(fresh,defaults,ranges)
local ok,msg=service:Import(shared,'Shared build');assert(ok,msg)
assert(fresh.savedProfiles['Shared build'].frameAnchors.damageDeal.animationPreset=='bounce')
assert(fresh.savedProfiles['Shared build'].frameAnchors.damageDeal.style.opacity==.75)
assert(fresh.savedProfiles['Shared build'].frameAnchors.damageDeal.style.normalDamageColor[1]==.12)
assert(fresh.savedProfiles['Shared build'].frameAnchors.damageDeal.style.criticalDamageColor[2]==.83)
assert(fresh.font=='Arial','import must NOT auto-load over active settings')
assert(service:GetActiveName()=='Default', 'import must NOT activate a shared profile')
local appearanceRefreshes=0
_G.ShaaenFCTRefreshAppearance=function() appearanceRefreshes=appearanceRefreshes+1 end
assert(service:Load('Shared build'))
assert(appearanceRefreshes==1, 'profile load should refresh the current appearance immediately')
assert(service:GetActiveName()=='Shared build')
assert(fresh.overkillAnimationPreset=='bounce')
assert(fresh.font=='Custom Font' and fresh.animationStyle=='pow' and fresh.size==33)
assert(fresh.frameAnchors.damageDeal.x==-121 and fresh.frameAnchors.damageDeal.animationPreset=='bounce')
assert(fresh.frameAnchors.damageDeal.style.normalDamageColor[2]==.34)
assert(fresh.frameAnchors.damageDeal.style.criticalDamageColor[1]==.91)
assert(fresh.frameAnchors.extra.animationPreset=='pow')
assert(fresh.frameAnchors.damageDeal.style.fontOutline==false)
assert(fresh.frameAnchors.damageDeal.style.fontShadow==true and
 fresh.frameAnchors.damageDeal.style.fontOpacity==.45 and
 fresh.frameAnchors.damageDeal.style.fontTextSize==88 and
 fresh.frameAnchors.extra.style.fontShadow==false and
 fresh.frameAnchors.extra.style.fontOpacity==.85 and
 fresh.frameAnchors.extra.style.fontTextSize==22,
 'five-frame font settings must round-trip through shared profiles')
assert(fresh.frameAnchors.extra.style.fontOutline==true)
assert(fresh.frameAnchors.extra.style.viewCombatText==false)
assert(fresh.frameAnchors.extra.style.viewXPText==false
       and fresh.frameAnchors.extra.style.viewMoneyText==true
       and fresh.frameAnchors.extra.style.viewReputationText==false,
       'Shared EXTRA toggles must restore exact boolean OFF/ON values')
assert(fresh.enabled==false and fresh.outline==false)
assert(fresh.uiAppearancePreset=='blizzard' and fresh.closeSettingsOnCombat==false)
assert(frameManager.last==fresh and frameManager.refreshes==1)
assert(fresh.savedProfiles['Shared build']~=nil)
assert(service:Save('Another'))
assert(service:GetActiveName()=='Another')
assert(#service:Names()==2)
assert(service:Delete('Another') and #service:Names()==1)
assert(service:GetActiveName()=='Default', 'deleting active profile must clear its identity')
assert(not service:Save('invalid/name'))
assert(not service:Import('SFC1:foo', 'Bad'))
local tampered=shared:gsub('size|n|33','size|n|oops')
assert(not service:Import(tampered,'Tampered'))
local unknown=shared:gsub('size|n|33','execute_code|n|33')
assert(not service:Import(unknown,'Unknown'))
local invalidPreset=shared:gsub('overkillAnimationPreset|s|bounce','overkillAnimationPreset|s|execute')
assert(not service:Import(invalidPreset,'Bad preset'))
local invalidOutline=shared:gsub('frameAnchors.extra.style.fontOutline|b|1',
 'frameAnchors.extra.style.fontOutline|n|1')
assert(not service:Import(invalidOutline,'Invalid outline'),
       'per-frame outline must require a boolean')
local invalidAppearance=shared:gsub('uiAppearancePreset|s|blizzard','uiAppearancePreset|s|fake')
assert(not service:Import(invalidAppearance,'Bad appearance'))
local sneaky=shared:gsub('criticalDamageColor','unauthorizedColor')
assert(not service:Import(sneaky,'Bad Color Key'))
local duplicate=shared..';size|n|33'
assert(not service:Import(duplicate,'Duplicate'))
local malicious=shared:gsub('font|s|Custom%%20Font','font|s|%%GG')
assert(not service:Import(malicious,'Bad Escape'))
-- Combat is protected from loading a new profile mid-combat.
InCombatLockdown=function()return true end
local was=fresh.font
assert(not service:Load('Shared build'))
assert(fresh.font==was)
print('PASS profiles: named saving, safe portable export/import, validated ranges, combat protection')
