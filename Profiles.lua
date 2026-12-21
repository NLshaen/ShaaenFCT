-- ShaaenFCT | Safe, copy/paste profile snapshots.
-- No load(), loadstring(), deserialization of executable Lua, or addon messages.
-- Imports can only modify known UI configuration keys and the five frame anchors.
local profile={}
_G.ShaaenFCTProfiles=profile
local db,defaults,ranges
local excluded={settingsSection=true,discordInvite=true}
local frameFields={x={-1500,1500},y={-1000,1000},scale={.5,2},
 nameplateX={-250,250},nameplateY={-250,250},enabled='boolean',locked='boolean',
 animationPreset='preset',}
local styleFields={opacity={.3,1},width={100,460},height={28,180},
 backgroundEnabled='boolean',borderEnabled='boolean',fontOutline='boolean',
 fontShadow='boolean',fontOpacity={.3,1},fontTextSize={18,100},
 viewXPText='boolean',viewMoneyText='boolean',viewReputationText='boolean',viewCombatText='boolean'}
local presets={global=true,arc=true,popup=true,float=true,bounce=true,pow=true}
local directions={left=true,right=true,alternate=true,random=true}
local vertical={up=true,down=true,alternate=true,random=true}
local sources={coverage=true,player=true,all=true}
local themes={ember=true,glacier=true,emerald=true,amethyst=true,graphite=true}
local appearancePresets={modern=true,forever=true,blizzard=true}
local animations={arc=true,popup=true,float=true,bounce=true,pow=true}
local ids={damageDeal=true,healingReceived=true,damageReceived=true,ability=true,extra=true}
local function scalar(value,kind,field)
 if kind=='boolean' then
  if type(value)=='boolean' then return value end
  return nil
 end
 if kind=='preset' then return presets[value] and value or nil end
 if type(kind)=='table' then
  if type(value)~='number' or value~=value or value==math.huge or value==-math.huge then return nil end
  return math.max(kind[1],math.min(kind[2],value))
 end
 if kind=='number' then
  if type(value)~='number' or value~=value or value==math.huge or value==-math.huge then return nil end
  local bounds=ranges and ranges[field]
  if bounds then
   value=math.max(bounds[1],math.min(bounds[2],value))
   if field=='randomSpread' or field:match('Spread$') then
    return math.floor(value+.5)
   end
   return value
  end
  if field=='windowScale' then return math.max(75,math.min(120,value)) end
  if field=='windowOpacity' then return math.max(30,math.min(100,value)) end
  return math.max(-100000,math.min(100000,value))
 end
 if kind=='string' and type(value)=='string' and #value<=96 then
  if field=='uiColorStyle' then return themes[value] and value or nil end
  if field=='uiAppearancePreset' then return appearancePresets[value] and value or nil end
  if field=='animationStyle' or field=='overkillAnimationPreset' then return animations[value] and value or nil end
  if field=='damageSource' then return sources[value] and value or nil end
  if field:find('VerticalDirection',1,true) or field=='verticalDirection' then return vertical[value] and value or nil end
  if field=='direction' or field:match('Direction$') then return directions[value] and value or nil end
  -- An imported custom font name may be absent locally; font registry has a fallback.
  return value
 end
 return nil
end
function profile:Configure(settings,template,limits)
 if type(settings)~='table' then return end
 db=settings;defaults=template;ranges=limits
 if type(db.savedProfiles)~='table' then db.savedProfiles={} end
end
local function normalize(data)
 if type(data)~='table' or type(defaults)~='table' then return nil end
 local out={}
 for k,default in pairs(defaults) do
  if not excluded[k] then
   local value=scalar(data[k],type(default),k)
   -- Profiles exported before per-animation Spread had only randomSpread.
   if value==nil and k:match('Spread$') and k~='randomSpread' then
    value=scalar(data.randomSpread,'number','randomSpread')
   end
   if value==nil then value=default end
   out[k]=value
  end
 end
 local anchors=type(data.frameAnchors)=='table' and data.frameAnchors or {}
 out.frameAnchors={}
 for id in pairs(ids) do
  local incoming=type(anchors[id])=='table' and anchors[id] or {}
  local current=db and db.frameAnchors and db.frameAnchors[id] or {}
  local anchor={}
  for key,kind in pairs(frameFields) do
   local value=scalar(incoming[key],kind,key)
   if value==nil then value=scalar(current and current[key],kind,key) end
   if value~=nil then anchor[key]=value end
  end
  local fromStyle=type(incoming.style)=='table' and incoming.style or {}
  local existing=current and type(current.style)=='table' and current.style or {}
  anchor.style={}
  for key,kind in pairs(styleFields) do
   local value=scalar(fromStyle[key],kind,key)
   if value==nil then value=scalar(existing[key],kind,key) end
   if value~=nil then anchor.style[key]=value end
  end
  local colors={'textColor'}
  if id=='damageDeal' then
   colors[#colors+1]='normalDamageColor'
   colors[#colors+1]='criticalDamageColor'
  end
  for _,color in ipairs(colors) do
   anchor.style[color]={}
   for i=1,3 do
    local incomingColor=type(fromStyle[color])=='table' and fromStyle[color][i] or nil
    local prior=type(existing[color])=='table' and existing[color][i] or nil
    local legacy=type(fromStyle.textColor)=='table' and fromStyle.textColor[i] or nil
    local fallback=id=='damageDeal' and
      (color=='normalDamageColor' or color=='criticalDamageColor') and legacy or nil
    anchor.style[color][i]=scalar(incomingColor,{0,1}) or scalar(fallback,{0,1})
     or scalar(prior,{0,1}) or 1
   end
  end
  out.frameAnchors[id]=anchor
 end
 return out
end
function profile:Snapshot()
 return normalize(db)
end
local function validName(name)
 if type(name)~='string' then return nil end
 name=name:match('^%s*(.-)%s*$')
 if #name<1 or #name>32 or not name:match('^[%w _%-]+$') then return nil end
 return name
end
-- The last explicitly saved or loaded profile is the active profile.  Its
-- identity is local account state, never a field in a shared configuration.
function profile:GetActiveName()
 local name=db and db.activeProfile
 if type(name)=='string' and validName(name) and type(db.savedProfiles)=='table'
  and type(db.savedProfiles[name])=='table' then return name end
 return 'Default'
end
function profile:Names()
 local list={}
 if not db then return list end
 for name,item in pairs(db.savedProfiles or {}) do
  if validName(name) and type(item)=='table' then list[#list+1]=name end
 end
 table.sort(list)
 return list
end
function profile:Save(name)
 name=validName(name)
 if not name then return false,'Profile name: 1-32 letters, numbers, spaces, _ or -' end
 if #self:Names()>=30 and not db.savedProfiles[name] then return false,'Maximum 30 saved profiles' end
 db.savedProfiles[name]=self:Snapshot()
 db.activeProfile=name
 return true,'Saved profile: '..name
end
function profile:Load(name)
 if InCombatLockdown and InCombatLockdown() then return false,'Cannot load a profile during combat' end
 if not db or not db.savedProfiles or not db.savedProfiles[name] then return false,'Profile not found' end
 local snapshot=normalize(db.savedProfiles[name])
 if not snapshot then return false,'Invalid saved profile' end
 for key in pairs(defaults or {}) do
  if not excluded[key] then db[key]=snapshot[key] end
 end
 db.frameAnchors=snapshot.frameAnchors
 db.activeProfile=name
 if _G.ShaaenFCTFrameManager then _G.ShaaenFCTFrameManager:Configure(db) end
 if type(_G.ShaaenFCTRefreshAppearance)=='function' then _G.ShaaenFCTRefreshAppearance() end
 return true,'Loaded profile: '..name
end
function profile:Delete(name)
 if not db or not db.savedProfiles or not db.savedProfiles[name] then return false,'Profile not found' end
 db.savedProfiles[name]=nil
 if db.activeProfile==name then db.activeProfile=nil end
 return true,'Deleted profile: '..name
end
local function escape(value)
 return value:gsub('([^%w%._%-])',function(c)return string.format('%%%02X',string.byte(c)) end)
end
local function unescape(value)
 if value:find('%%[^%x]') or value:find('%%$') then return nil end
 local decoded=value:gsub('%%(%x%x)',function(pair)return string.char(tonumber(pair,16)) end)
 -- A trailing incomplete escape is invalid even when its first digit is hex.
 if value:find('%%[%x]$') or decoded:find('%%[^%x]') then return nil end
 return decoded
end
local function flatten(snap)
 local fields={}
 for k in pairs(defaults or {}) do if not excluded[k] then fields[k]=snap[k] end end
 for id,anchor in pairs(snap.frameAnchors or {}) do
  for key in pairs(frameFields) do if anchor[key]~=nil then fields['frameAnchors.'..id..'.'..key]=anchor[key] end end
  for key in pairs(styleFields) do if anchor.style[key]~=nil then fields['frameAnchors.'..id..'.style.'..key]=anchor.style[key] end end
  local colors={'textColor'}
  if id=='damageDeal' then
   colors[#colors+1]='normalDamageColor'
   colors[#colors+1]='criticalDamageColor'
  end
  for _,color in ipairs(colors) do
   for index=1,3 do fields['frameAnchors.'..id..'.style.'..color..'.'..index]=anchor.style[color][index] end
  end
 end
 return fields
end
local function fieldValid(key,value)
 if excluded[key] then return false end
 if defaults and defaults[key]~=nil then return scalar(value,type(defaults[key]),key)~=nil end
 local id,sub,tail=key:match('^frameAnchors%.([%w]+)%.([%w]+)%.?(.*)$')
 if not ids[id] then return false end
 if sub=='style' then
  local styleKey,index=tail:match('^([%w]+)%.?(.*)$')
  if styleFields[styleKey] then return index=='' and scalar(value,styleFields[styleKey],styleKey)~=nil end
  -- Older exported profiles may contain borderColor: accept but discard it.
  if (styleKey=='textColor' or styleKey=='borderColor' or
    (id=='damageDeal' and (styleKey=='normalDamageColor' or styleKey=='criticalDamageColor')))
    and index:match('^[123]$') then
   return scalar(value,{0,1})~=nil
  end
  return false
 end
 return tail=='' and frameFields[sub]~=nil and scalar(value,frameFields[sub],sub)~=nil
end
function profile:Export(name)
 local snap
 if name and name~='' then
  if not db or type(db.savedProfiles[name])~='table' then return nil,'Profile not found' end
  snap=normalize(db.savedProfiles[name])
 else snap=self:Snapshot() end
 if not snap then return nil,'Profiles not initialized' end
 local entries={}
 for key,value in pairs(flatten(snap)) do
  if fieldValid(key,value) then
   local kind=type(value)=='number' and 'n' or type(value)=='boolean' and 'b' or 's'
   local encoded=kind=='b' and (value and '1' or '0') or kind=='n' and string.format('%.9g',value) or escape(value)
   entries[#entries+1]=key..'|'..kind..'|'..encoded
  end
 end
 table.sort(entries)
 local content='SFC1:'..table.concat(entries,';')
 if #content>32000 then return nil,'Profile too large to export' end
 return content
end
function profile:Import(source,name)
 name=validName(name)
 if not name then return false,'Enter a profile name before import' end
 if type(source)~='string' or #source<100 or #source>32000 or source:sub(1,5)~='SFC1:' then
  return false,'Invalid profile text or unsupported format (SFC1)' end
 local values,unique={},{}
 local count=0
 for entry in (source:sub(6)..';'):gmatch('(.-);') do
  local key,kind,encoded=entry:match('^([%w%.]+)|([nbs])|(.*)$')
  if not key or unique[key] or #key>100 or #encoded>400 then return false,'Malformed or duplicate profile entry' end
  unique[key]=true;count=count+1
  if count>350 then return false,'Too many profile values' end
  local value
  if kind=='b' then
   if encoded=='1' then value=true elseif encoded=='0' then value=false end
  elseif kind=='n' then value=tonumber(encoded)
  else value=unescape(encoded) end
  if value==nil or not fieldValid(key,value) then return false,'Unsupported or invalid profile key: '..key end
  values[key]=value
 end
 if count<10 then return false,'Profile contains too few settings' end
 local raw={frameAnchors={}}
 for key,value in pairs(values) do
  if defaults and defaults[key]~=nil then raw[key]=value
  else
   local id,field,tail=key:match('^frameAnchors%.([%w]+)%.([%w]+)%.?(.*)$')
   local frame=raw.frameAnchors[id] or {};raw.frameAnchors[id]=frame
   if field=='style' then
    frame.style=frame.style or {}
    local styleKey,index=tail:match('^([%w]+)%.?(.*)$')
    if index and index~='' then
     frame.style[styleKey]=frame.style[styleKey] or {}
     frame.style[styleKey][tonumber(index)]=value
    else frame.style[styleKey]=value end
   else frame[field]=value end
  end
 end
 if #self:Names()>=30 and not db.savedProfiles[name] then return false,'Maximum 30 saved profiles' end
 db.savedProfiles[name]=normalize(raw)
 return true,'Imported profile: '..name..' (select LOAD to apply)'
end
