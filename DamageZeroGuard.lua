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

_G.ShaaenFCTZeroGuard=guard
