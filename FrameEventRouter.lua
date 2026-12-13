-- ShaaenFCT | Supported Blizzard event sources for movable non-damage channels.
-- Core.lua owns Coverage damage, incoming UNIT_COMBAT and experience bar deltas.
-- Ability uses client-confirmed reactive ability, spell overlay and button-glow
-- notifications, with a guarded action-bar overlay query as a fallback.
-- Never infer a proc from a mere cooldown/usable spell or a generic aura.
local ADDON = ...
local events = CreateFrame('Frame')
local lastProc = {}
local overlayStates = {}
local procCounters = {shown=0, combatText=0, overlay=0, glow=0, button=0, scan=0, rejected=0, protected=0, generic=0}
local installedHooks = {}
local lastScan = -10000
local lastGenericProc = -10000
local lastMoney
local available = {}

local function active(id)
 local db=_G.shaaenFCTDB
 local manager=_G.ShaaenFCTFrameManager
 -- Non-damage channels are independent of Coverage vs Blizzard FCT.
 -- The combat damage source selector must not suppress player's own procs.
 return type(db)=='table' and db.enabled~=false
  and (id~='damageDeal' or db.damageSource=='coverage' or db.damageSource=='all')
  and manager and manager:IsEnabled(id) and manager or nil
end
-- WoW Forever marks some COMBAT_TEXT_UPDATE fields as secret even when
-- the event itself is delivered. No comparisons or conversions are legal then.
local function canInspect(value)
 if type(issecretvalue)=='function' and issecretvalue(value) then return false end
 if type(canaccessvalue)=='function' and not canaccessvalue(value) then return false end
 return true
end
local function readable(value)
 return canInspect(value) and type(value)=='string' and value~=''
end
local function emit(id,value,category)
 local manager=active(id)
 if not manager then return false end
 if id=='extra' and category and manager.IsExtraVisible
     and not manager:IsExtraVisible(category) then return false end
 -- Secret combat values only pass into FontString:SetText; they are not parsed.
 local ok,shown=pcall(manager.ShowText,manager,id,value,false)
 return ok and shown==true
end
local function sendProc(spell)
 if not readable(spell) then return end
 local now=(type(GetTime)=='function' and GetTime()) or 0
 if now-(lastProc[spell] or -10000)<.85 then return end
 if emit('ability',spell) then lastProc[spell]=now;procCounters.shown=procCounters.shown+1 end
end
-- A public reactive alert with a secret spell ID still proves that *a*
-- proc happened. Avoid guessing its name or reading the secret ID in Lua.
-- Throttle generic alerts because several Blizzard widgets can report the
-- same activation in a single frame.
local function confirmedGenericProc()
 local now=(type(GetTime)=='function' and GetTime()) or 0
 if now-lastGenericProc<.85 then return end
 if emit('ability','PROC') then
  lastGenericProc=now
  procCounters.shown=procCounters.shown+1
  procCounters.generic=procCounters.generic+1
 end
end
local function spellName(spellID)
 if not canInspect(spellID) then return nil end
 if type(spellID)=='string' and spellID~='' then return spellID end
 if type(spellID)~='number' then return nil end
 if C_Spell and type(C_Spell.GetSpellInfo)=='function' then
  local ok,info=pcall(C_Spell.GetSpellInfo,spellID)
  if ok and canInspect(info) and type(info)=='table' and readable(info.name) then return info.name end
 end
 if C_Spell and type(C_Spell.GetSpellName)=='function' then
  local ok,name=pcall(C_Spell.GetSpellName,spellID)
  if ok and readable(name) then return name end
 end
 if type(GetSpellInfo)=='function' then
  local ok,name=pcall(GetSpellInfo,spellID)
  if ok and readable(name) then return name end
 end
 return nil
end
-- The live game's secure action button glow is a stronger signal than a
-- generic UNIT_AURA or ACTIONBAR_UPDATE_USABLE event. All classes share it.
local function buttonSpell(button)
 if not canInspect(button) or (type(button)~='table' and type(button)~='userdata') then return nil end
 -- Some game versions expose the spell ID directly on a custom action button.
 local direct=button.spellID
 if canInspect(direct) and ((type(direct)=='number' and direct>0)
     or (type(direct)=='string' and direct~='')) then
  local name=spellName(direct)
  if name then return name end
 end
 local slot=button.action
 if (not canInspect(slot) or type(slot)~='number')
    and type(button.GetAttribute)=='function' then
  local ok,value=pcall(button.GetAttribute,button,'action')
  if ok and canInspect(value) then slot=value end
 end
 if not canInspect(slot) or type(slot)~='number' or slot<=0
    or type(GetActionInfo)~='function' then return nil end
 local ok,kind,id=pcall(GetActionInfo,slot)
 if not ok or not canInspect(kind) or not canInspect(id) then return nil end
 if kind=='spell' then return spellName(id) end
 if kind=='macro' and type(GetMacroSpell)=='function' then
  local got,macroSpell=pcall(GetMacroSpell,id)
  if got then return spellName(macroSpell) end
 end
end
local function hookActionGlows()
 if type(hooksecurefunc)~='function' then return end
 if not installedHooks.button and type(ActionButton_ShowOverlayGlow)=='function' then
  local ok=pcall(hooksecurefunc,'ActionButton_ShowOverlayGlow',function(button)
   procCounters.button=procCounters.button+1
   sendProc(buttonSpell(button))
  end)
  if ok then installedHooks.button=true end
 end
 -- Some current UI builds use the newer alert manager instead of the
 -- legacy ActionButton_ShowOverlayGlow function.
 local alert=_G.ActionButtonSpellAlertManager
 if not installedHooks.alert and alert and type(alert.ShowAlert)=='function' then
  local ok=pcall(hooksecurefunc,alert,'ShowAlert',function(_,button)
   procCounters.button=procCounters.button+1
   sendProc(buttonSpell(button))
  end)
  if ok then installedHooks.alert=true end
 end
end
-- Some Forever versions expose IsSpellOverlayed but do not deliver overlay
-- events to addons. Scan only spells on the player's action bars; a transition
-- from NOT-overlayed to overlayed is a real proc, not mere spell usability.
local function scanActionOverlays(force)
 local query=C_SpellActivationOverlay and C_SpellActivationOverlay.IsSpellOverlayed
 if type(query)~='function' or type(GetActionInfo)~='function' then return end
 local now=(type(GetTime)=='function' and GetTime()) or 0
 if not force and now-lastScan<.35 then return end
 lastScan=now
 procCounters.scan=procCounters.scan+1
 local seen={}
 for slot=1,120 do
  local ok,kind,id=pcall(GetActionInfo,slot)
  if ok and canInspect(kind) and canInspect(id) then
   if kind=='macro' and type(GetMacroSpell)=='function' then
    local good,macroId=pcall(GetMacroSpell,id)
    if good then id=macroId end
   end
   if (kind=='spell' or kind=='macro') and canInspect(id) and type(id)=='number'
      and id>0 and not seen[id] then
    seen[id]=true
    local checked,overlay=pcall(query,id)
    if checked and canInspect(overlay) and type(overlay)=='boolean' then
     if overlay and overlayStates[id]~=true and (not force) then
      sendProc(spellName(id))
     end
     -- A login/world baseline is silent; later new action spells can proc.
     overlayStates[id]=overlay
    end
   end
  end
 end
end
_G.ShaaenFCTAbilityProcStatus=function()
 return {
  shown=procCounters.shown,combatText=procCounters.combatText,rejected=procCounters.rejected,
  overlay=procCounters.overlay,glow=procCounters.glow,protected=procCounters.protected,generic=procCounters.generic,
  button=procCounters.button,scan=procCounters.scan,
  buttonHook=installedHooks.button==true,alertHook=installedHooks.alert==true,
  overlayQuery=type(C_SpellActivationOverlay)=='table'
    and type(C_SpellActivationOverlay.IsSpellOverlayed)=='function',
 }
end
_G.ShaaenFCTAbilityProcPreview=function()
 return emit('ability','PROC PREVIEW')
end

local function money()
 if type(GetMoney)~='function' then return nil end
 local ok,value=pcall(GetMoney)
 if ok and canInspect(value) and type(value)=='number' and value>=0 and value==value then return value end
 return nil
end
local function formatMoney(delta)
 local amount=math.abs(delta)
 local gold=math.floor(amount/10000)
 local silver=math.floor(amount%10000/100)
 local copper=amount%100
 local parts={}
 if gold>0 then parts[#parts+1]=gold..'g' end
 if silver>0 or (gold>0 and copper>0) then parts[#parts+1]=silver..'s' end
 if copper>0 or #parts==0 then parts[#parts+1]=copper..'c' end
 return (delta>0 and '+' or '-')..table.concat(parts,' ')
end

local function onEvent(_,event,...)
 if event=='ADDON_LOADED' then
  local name=...
  if name~=ADDON and name~='shaaenFCT' and name~='ShaaenFCT' then return end
  -- Snapshot at login so the first event never reports one's entire purse.
  lastMoney=money()
  hookActionGlows()
 elseif event=='PLAYER_LOGIN' then
  lastMoney=money()
  hookActionGlows()
  scanActionOverlays(true)
 elseif event=='PLAYER_ENTERING_WORLD' then
  hookActionGlows()
  scanActionOverlays(true)
 elseif event=='ACTIONBAR_UPDATE_USABLE' or event=='ACTIONBAR_SLOT_CHANGED'
     or event=='SPELLS_CHANGED' or event=='UNIT_AURA' then
  if event~='UNIT_AURA' or (...)=='player' then
   if not installedHooks.button or not installedHooks.alert then hookActionGlows() end
   scanActionOverlays(false)
  end
 elseif event=='COMBAT_TEXT_UPDATE' then
  -- WoW Forever/current Blizzard UI delivers the *message type* as event
  -- arg1. C_CombatText.GetCurrentEventInfo() returns (data, arg3, arg4),
  -- not (messageType, spellName)! Previous code compared `data` against
  -- SPELL_ACTIVE and silently dropped genuine class procs.
  local kind,eventData=...
  if not canInspect(kind) or kind~='SPELL_ACTIVE' then return end
  procCounters.combatText=procCounters.combatText+1
  local data=eventData
  if C_CombatText and type(C_CombatText.GetCurrentEventInfo)=='function' then
   local ok,payload=pcall(C_CombatText.GetCurrentEventInfo)
   -- Trust this API's payload for the current event. A secret payload must
   -- stay opaque; passing it to FontString:SetText is guarded by emit().
   if ok then
    if not canInspect(payload) then data=payload
    elseif payload~=nil then data=payload end
   end
  end
  -- Older client builds sometimes attach a readable name directly to the
  -- event. Prefer any public name over forwarding a protected payload.
  local name=spellName(data) or spellName(eventData) or spellName(select(3,...))
  if name then
   sendProc(name)
  elseif not canInspect(data) then
   procCounters.protected=procCounters.protected+1
   -- A SPELL_ACTIVE event itself confirms a reactive ability, even when its
   -- name is secret. First try native protected FontString forwarding; if
   -- the client rejects that, show only a generic confirmed-proc message.
   if emit('ability',data) then procCounters.shown=procCounters.shown+1
   else confirmedGenericProc() end
  else
   procCounters.rejected=procCounters.rejected+1
  end
 elseif event=='SPELL_ACTIVATION_OVERLAY_SHOW' or event=='SPELL_ACTIVATION_OVERLAY_GLOW_SHOW' then
  local id=(...)
  if event=='SPELL_ACTIVATION_OVERLAY_SHOW' then procCounters.overlay=procCounters.overlay+1
  else procCounters.glow=procCounters.glow+1 end
  if canInspect(id) and type(id)=='number' then overlayStates[id]=true end
  if not canInspect(id) then confirmedGenericProc()
  else sendProc(spellName(id)) end
 elseif event=='SPELL_ACTIVATION_OVERLAY_HIDE' or event=='SPELL_ACTIVATION_OVERLAY_GLOW_HIDE' then
  local id=(...)
  if canInspect(id) and type(id)=='number' then overlayStates[id]=false end
 elseif event=='PLAYER_REGEN_DISABLED' then
  -- Combat transitions come from Blizzard events, not combat-log parsing.
  emit('extra','+combat','combat')
 elseif event=='PLAYER_REGEN_ENABLED' then
  emit('extra','-combat','combat')
 elseif event=='CHAT_MSG_COMBAT_FACTION_CHANGE' then
  -- Text is localized by Blizzard; never assume the reputation language.
  local line=...
  if readable(line) then emit('extra',line,'reputation') end
 elseif event=='PLAYER_MONEY' then
  local current=money()
  if current then
   if lastMoney~=nil and current~=lastMoney then
    emit('extra',formatMoney(current-lastMoney),'money')
   end
   lastMoney=current
  end
 elseif event=='CHAT_MSG_MONEY' then
  -- Legacy fallback: do not duplicate PLAYER_MONEY on clients with GetMoney.
  if type(GetMoney)~='function' then
   local line=...
   if readable(line) then emit('extra',line,'money') end
  end
 end
end
events:SetScript('OnEvent',onEvent)
local function watch(event)
 local ok=pcall(events.RegisterEvent,events,event)
 if ok then available[event]=true end
end
watch('ADDON_LOADED')
watch('PLAYER_LOGIN')
for _,event in ipairs({
 'COMBAT_TEXT_UPDATE',
 'SPELL_ACTIVATION_OVERLAY_SHOW',
 'SPELL_ACTIVATION_OVERLAY_GLOW_SHOW',
 'SPELL_ACTIVATION_OVERLAY_HIDE',
 'SPELL_ACTIVATION_OVERLAY_GLOW_HIDE',
 'PLAYER_ENTERING_WORLD',
 'PLAYER_REGEN_DISABLED',
 'PLAYER_REGEN_ENABLED',
 'ACTIONBAR_UPDATE_USABLE',
 'ACTIONBAR_SLOT_CHANGED',
 'SPELLS_CHANGED',
 'UNIT_AURA',
 'CHAT_MSG_COMBAT_FACTION_CHANGE',
 'PLAYER_MONEY',
 'CHAT_MSG_MONEY'
}) do watch(event) end
_G.ShaaenFCTFrameEventSources=available
