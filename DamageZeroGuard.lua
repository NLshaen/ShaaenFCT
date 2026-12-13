-- ShaaenFCT readable-zero guard for damage display.
-- On-next-swing attacks (e.g. Heroic Strike / Raptor Strike) can emit a
-- placeholder zero in addition to the actual spell hit. Never inspect secret
-- combat payloads: they can legally be passed to a FontString, not compared.
local guard = {}

local function accessible(value)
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

function guard:IsPlaceholder(amount)
 if not accessible(amount) then return false end
 local kind=type(amount)
 if kind=='number' then
  -- Match the old numeric rule; an actual negative damage value is invalid.
  return amount<=0
 end
 if kind=='string' then
  -- Do not use tonumber(): avoid converting protected text or interpreting
  -- localized thousands separators. Only standalone zero representations.
  return amount:match('^%s*[+%-]?0+[.,]?0*%s*$')~=nil
 end
 return false
end

-- Ask Blizzard's secure string utilities to conditionally write an opaque
-- amount. Unlike a Lua comparison, TruncateWhenZero works on secret payloads.
-- WrapString hides the WHOLE line (including prefix/suffix) when the secret
-- amount is zero. This also prevents a stray '-' or 'HP' appearing alone.
-- Returns: setterSucceeded, mayHaveVisibleDamage. The second answer is only
-- knowable for readable values; never inspect a protected result in Lua.
function guard:WriteDamage(fontString,amount,prefix,suffix)
 if not fontString then return false,false end
 if amount==nil then
  local ok=pcall(fontString.SetText,fontString,'')
  return ok,false
 end
 if self:IsPlaceholder(amount) then
  local ok=pcall(fontString.SetText,fontString,'')
  return ok,false
 end
 prefix,suffix=prefix or '',suffix or ''
 if not accessible(amount) then
  local su=C_StringUtil
  if su and type(su.TruncateWhenZero)=='function' and type(su.WrapString)=='function' then
   local ok=pcall(function()
    fontString:SetFormattedText('%s',su.WrapString(su.TruncateWhenZero(amount),prefix,suffix))
   end)
   if ok then return true,true end
  end
  -- A client without secure string helpers cannot make the suffix conditional.
  -- Forward only the opaque amount, never orphaned affixes or a fabricated hit.
  local ok=pcall(fontString.SetText,fontString,amount)
  return ok,ok
 end
 if prefix=='' and suffix=='' then
  local ok=pcall(fontString.SetText,fontString,amount)
  return ok,ok
 end
 local ok=pcall(fontString.SetFormattedText,fontString,'%s%s%s',prefix,amount,suffix)
 return ok,ok
end

_G.ShaaenFCTZeroGuard=guard
