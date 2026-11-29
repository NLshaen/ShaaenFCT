-- ShaaenFCT | Supported Blizzard event sources for movable non-damage channels.
-- Core.lua owns Coverage damage, incoming UNIT_COMBAT and experience bar deltas.
-- This module deliberately does NOT guess spell procs from cooldowns or auras;
-- only the actual client ability-ready notification is displayed.
local ADDON = ...
local events = CreateFrame('Frame')
local lastProc = {}
local lastMoney
local available = {}

local function active(id)
 local db=_G.shaaenFCTDB
 local manager=_G.ShaaenFCTFrameManager
 return type(db)=='table' and db.enabled~=false
  and (db.damageSource=='coverage' or db.damageSource=='all')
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
 if emit('ability',spell) then lastProc[spell]=now end
end
local function spellName(spellID)
 if not canInspect(spellID) then return nil end
 if type(spellID)=='string' and spellID~='' then return spellID end
 if type(spellID)~='number' then return nil end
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
 elseif event=='PLAYER_LOGIN' then
  lastMoney=money()
 elseif event=='COMBAT_TEXT_UPDATE' then
  -- SPELL_ACTIVE: Execute, Overpower, Riposte, and any other class ability
  -- announced by this client's Blizzard floating-combat-text event stream.
  local kind,spell=...
  if not canInspect(kind) then return end
  if kind~='SPELL_ACTIVE' and C_CombatText
      and type(C_CombatText.GetCurrentEventInfo)=='function' then
   local ok,eventType,eventSpell=pcall(C_CombatText.GetCurrentEventInfo)
   -- GetCurrentEventInfo may return a secret string even when the event
   -- argument 'kind' was readable. Never compare a protected return value.
   if ok and canInspect(eventType) then kind=eventType;spell=eventSpell end
  end
  if not canInspect(kind) then return end
  if kind=='SPELL_ACTIVE' then sendProc(spellName(spell) or spellName(select(3,...))) end
 elseif event=='SPELL_ACTIVATION_OVERLAY_SHOW' or event=='SPELL_ACTIVATION_OVERLAY_GLOW_SHOW' then
  sendProc(spellName((...)))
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
 'CHAT_MSG_COMBAT_FACTION_CHANGE',
 'PLAYER_MONEY',
 'CHAT_MSG_MONEY'
}) do watch(event) end
_G.ShaaenFCTFrameEventSources=available
