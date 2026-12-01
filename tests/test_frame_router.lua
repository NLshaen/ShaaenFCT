-- In-memory mocks for the added FRAME event sources. No Blizzard client needed.
local objects={}
local Frame={}
Frame.__index=function(t,k)
 if Frame[k] then return Frame[k] end
 if k=='events' or k=='scripts' then return nil end
 if k=='SetValue' and t.kind~='Slider' then return nil end
 if type(k)=='string' and k:sub(1,1)=='_' then return nil end
 return function() end
end
function Frame:SetSize(w,h) self.w=w;self.h=h end
function Frame:CreateTexture()local t=setmetatable({kind='Texture',parent=self},Frame);objects[#objects+1]=t;return t end
function Frame:CreateFontString()local t=setmetatable({kind='FontString',parent=self},Frame);objects[#objects+1]=t;return t end
function Frame:Show()self.shown=true end
function Frame:Hide()self.shown=false end
function Frame:IsShown()return self.shown end
function Frame:RegisterEvent(n)self.events=self.events or {};self.events[n]=true end
function Frame:SetScript(n,fn)self.scripts=self.scripts or {};self.scripts[n]=fn end
function Frame:GetScript(n)return self.scripts and self.scripts[n] end
function Frame:SetFont(path,size,outline)self.font={path,size,outline};return true end
function Frame:SetText(value)self.text=value end
function Frame:SetTextColor(r,g,b)self.rgb={r,g,b} end
function Frame:SetAlpha(n)self.alpha=n end
function Frame:SetColorTexture(r,g,b,a)self.texture={r,g,b,a} end
function Frame:SetVertexColor(r,g,b,a)self.texture={r,g,b,a} end
function Frame:SetParent(f)self.parent=f end
function Frame:GetCenter()return self.cx or 0,self.cy or 0 end
function Frame:GetFrameLevel()return 10 end
function Frame:GetWidth()return self.w or 755 end
function Frame:GetHeight()return self.h or 760 end
function Frame:SetPoint(...)self.point={...} end
function CreateFrame(kind,name,parent)
 local f=setmetatable({kind=kind,name=name,parent=parent,scripts={},shown=true},Frame)
 objects[#objects+1]=f
 return f
end
local clock=20
function GetTime()return clock end
local wallet=10000
function GetMoney()return wallet end
function GetSpellInfo(id)if id==12345 then return 'OVERPOWER' end end
function issecretvalue()return false end
UIParent=CreateFrame('Frame','UIParent')
local base='./'
assert(loadfile(base..'FrameManager.lua'))('shaaenFCT')
local fm=assert(ShaaenFCTFrameManager)
local db={enabled=true,damageSource='coverage',size=22,critScale=1.5,font='Arial Narrow',critFont='Arial Narrow',outline=true,frameAnchors={
 damageDeal={enabled=true,x=-77,y=44,nameplateX=35,nameplateY=-10},
 healingReceived={enabled=true},damageReceived={enabled=true},
 ability={enabled=true},extra={enabled=true}}}
shaaenFCTDB=db
fm:Configure(db)
assert(db.frameAnchors.damageDeal.x==-77)
local x,y=fm:NameplateOffsets();assert(x==35 and y==-10)
assert(fm:Anchor('healingReceived',3))
local f
for _,o in ipairs(objects) do if o.name=='ShaaenFCTAnchor_healingReceived' then f=o;break end end
assert(f and f.shown)
local externalTicker
for _,o in ipairs(objects) do if rawget(o,'scripts') and o.scripts.OnUpdate then externalTicker=o end end
assert(externalTicker)
externalTicker.scripts.OnUpdate(externalTicker,1.2)
assert(f.shown,'externally animated healing was hidden too early')
clock=25
externalTicker.scripts.OnUpdate(externalTicker,1.2)
assert(not f.shown,'healing frame never disappeared after animation')
local fake=CreateFrame('Frame','sourceDisplay')
fm:StyleCombatText(fake,'damageDeal',true,1.5)
assert(fake.font[2]==math.floor(22*1.5*1.5+.5),'nameplate font styling did not apply')
local outputs={}
local original=fm.ShowText
function fm:ShowText(id,value,critical,preview)
 outputs[#outputs+1]={id=id,value=value}
 return original(self,id,value,critical,preview)
end
assert(loadfile(base..'FrameEventRouter.lua'))('shaaenFCT')
local router
for i=#objects,1,-1 do
 local o=objects[i]
 if rawget(o,'events') and o.events.COMBAT_TEXT_UPDATE then router=o;break end
end
assert(router and router.events.PLAYER_MONEY and router.events.CHAT_MSG_COMBAT_FACTION_CHANGE)
local function fire(event,...)
 assert(router.events[event],event..' not registered')
 router.scripts.OnEvent(router,event,...)
end
fire('PLAYER_LOGIN')
fire('COMBAT_TEXT_UPDATE','SPELL_ACTIVE','OVERPOWER')
assert(#outputs==1 and outputs[1].id=='ability' and outputs[1].value=='OVERPOWER')
fire('SPELL_ACTIVATION_OVERLAY_SHOW',12345)
assert(#outputs==1,'same proc shown twice')
clock=27
fire('COMBAT_TEXT_UPDATE','SPELL_ACTIVE','EXECUTE')
assert(#outputs==2 and outputs[2].value=='EXECUTE')
fire('CHAT_MSG_COMBAT_FACTION_CHANGE','Reputation with Stormwind increased by 10.')
assert(#outputs==3 and outputs[3].id=='extra')
wallet=11735;fire('PLAYER_MONEY')
assert(#outputs==4 and outputs[4].value=='+17s 35c',outputs[4] and outputs[4].value)
fire('CHAT_MSG_MONEY','Your share of the loot is 17 silver.')
assert(#outputs==4,'duplicated a monetary gain')
wallet=9735;fire('PLAYER_MONEY')
assert(outputs[5] and outputs[5].value=='-20s')
db.frameAnchors.ability.enabled=false
clock=29;fire('COMBAT_TEXT_UPDATE','SPELL_ACTIVE','RIPOSTE')
assert(#outputs==5,'disabled Ability frame displayed a proc')
db.enabled=false
wallet=9736;fire('PLAYER_MONEY')
assert(#outputs==5,'disabled addon displayed money')
-- Secret Value regressions: tainted combat text may arrive both as the event
-- argument and as the result of C_CombatText.GetCurrentEventInfo().
-- WoW's true secret strings cannot be created in ordinary Lua; these sentinels
-- verify the API guards and that no protected payload is rendered.
local secret=setmetatable({}, {__eq=function()error('secret compared')end})
function issecretvalue(value)return rawequal(value,secret)end
function canaccessvalue(value)return not rawequal(value,secret)end
db.enabled=true
db.frameAnchors.ability.enabled=true
clock=32
local count=#outputs
fire('COMBAT_TEXT_UPDATE',secret,'EXECUTE')
assert(#outputs==count,'secret event type must be ignored')
C_CombatText={GetCurrentEventInfo=function()return secret,'EXECUTE'end}
fire('COMBAT_TEXT_UPDATE','DAMAGE',12345)
assert(#outputs==count,'secret fallback event type must be ignored')
C_CombatText.GetCurrentEventInfo=function()return 'SPELL_ACTIVE',secret end
fire('COMBAT_TEXT_UPDATE','DAMAGE',secret)
assert(#outputs==count,'secret spell data must be ignored')
C_CombatText.GetCurrentEventInfo=function()return 'SPELL_ACTIVE',12345 end
fire('COMBAT_TEXT_UPDATE','DAMAGE',12345)
assert(#outputs==count+1 and outputs[#outputs].value=='OVERPOWER',
       'a public spell returned by the fallback must still work')
count=#outputs
fire('COMBAT_TEXT_UPDATE','SPELL_ACTIVE',secret)
fire('SPELL_ACTIVATION_OVERLAY_SHOW',secret)
assert(#outputs==count,'secret spell id must not be inspected')
wallet=secret
fire('PLAYER_MONEY')
assert(#outputs==count,'secret money must not be compared')
-- Some clients supply canaccessvalue() instead of issecretvalue().
issecretvalue=nil
C_CombatText.GetCurrentEventInfo=function()return secret,12345 end
fire('COMBAT_TEXT_UPDATE','DAMAGE',12345)
assert(#outputs==count,'canaccessvalue must also protect the fallback')
-- EXTRA's three switches must hide only their own event types. Money's
-- baseline still advances while hidden, preventing an accumulated payout.
local extra=db.frameAnchors.extra.style
assert(extra.viewXPText==true and extra.viewMoneyText==true and extra.viewReputationText==true)
local before=#outputs
extra.viewMoneyText=false;extra.viewReputationText=false
wallet=7500;fire('PLAYER_MONEY')
fire('CHAT_MSG_COMBAT_FACTION_CHANGE','Reputation increased with Stormwind.')
assert(#outputs==before,'hidden money/reputation still rendered')
assert(fm:IsExtraVisible('xp') and not fm:IsExtraVisible('money')
       and not fm:IsExtraVisible('reputation'))
extra.viewMoneyText=true
wallet=7515;fire('PLAYER_MONEY')
assert(#outputs==before+1 and outputs[#outputs].value=='+15c',
       'money switch ON must show only the latest difference')
extra.viewReputationText=true
fire('CHAT_MSG_COMBAT_FACTION_CHANGE','Reputation increased with Stormwind.')
assert(#outputs==before+2 and outputs[#outputs].id=='extra',
       'reputation switch ON did not restore events')
extra.viewXPText=false
assert(not fm:IsExtraVisible('xp') and fm:IsExtraVisible('money')
       and fm:IsExtraVisible('reputation'),'XP toggle affected other channels')
-- The CHAT_MSG_MONEY-only client fallback obeys the same Money switch.
GetMoney=nil
extra.viewMoneyText=false
fire('CHAT_MSG_MONEY','Received 50 silver.')
assert(#outputs==before+2,'legacy money fallback ignored OFF')
extra.viewMoneyText=true
fire('CHAT_MSG_MONEY','Received 50 silver.')
assert(#outputs==before+3,'legacy money fallback ignored ON')
print('PASS frame router: native proc events, dedup, reputation, money, protected event type/spell/wallet and EXTRA switches')
