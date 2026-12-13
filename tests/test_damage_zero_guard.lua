-- Heroic Strike, Raptor Strike and similar next-swing abilities may deliver
-- phantom readable zeros alongside true damage on the Forever client.
local secretValues={}
function issecretvalue(value) return secretValues[value] == true end
local allowedValues={}
function canaccessvalue(value) return allowedValues[value] ~= false end
assert(loadfile('DamageZeroGuard.lua'))('ShaaenFCT')
local filter = assert(ShaaenFCTZeroGuard)
for _,zero in ipairs({0,-0.0,'0','00','0.0','0,00','  000  ',' +0 ','-0.00'}) do
 assert(filter:IsPlaceholder(zero), 'zero must be filtered: '..tostring(zero))
end
for _,real in ipairs({1,32,1234,'1234','1234.00','1,234','0.5','0,5','MISS','DODGE','PARRY','BLOCK','0 CRIT',''}) do
 assert(not filter:IsPlaceholder(real), 'real damage or combat notice was hidden: '..tostring(real))
end
-- Sentinels emulate secret numbers/strings. Comparisons, regex and string
-- formatting must not happen when the value cannot be accessed.
secretValues[3317]=true
secretValues['opaque-amount']=true
allowedValues[4428]=false
assert(not filter:IsPlaceholder(3317))
assert(not filter:IsPlaceholder('opaque-amount'))
assert(not filter:IsPlaceholder(4428))
assert(not filter:IsPlaceholder(nil))
-- An unreadable secret zero cannot be distinguished from genuine damage;
-- never attempt to infer or overwrite it.
secretValues[0]=true
assert(not filter:IsPlaceholder(0))
secretValues[0]=nil
-- A true Forever secret cannot be examined by Lua. Model native Blizzard's
-- TruncateWhenZero+WrapString as an opaque operation, used on the whole line.
local secretZero,secretHit={},{}
function issecretvalue(v)
 return rawequal(v,secretZero) or rawequal(v,secretHit)
end
C_StringUtil={
 TruncateWhenZero=function(v)
  assert(rawequal(v,secretZero) or rawequal(v,secretHit))
  return v
 end,
 WrapString=function(v,prefix,suffix)
  if rawequal(v,secretZero) then return '' end
  assert(rawequal(v,secretHit))
  return prefix..'<secret>'..suffix
 end,
}
local fs={text=nil,calls=0}
function fs:SetText(v)self.text=v;self.calls=self.calls+1 end
function fs:SetFormattedText(fmt,v)
 assert(fmt=='%s' or fmt=='%s%s%s','bad Blizzard format')
 self.text=fmt=='%s' and v or tostring(v) -- ordinary amount only for readable direct formatting
 self.calls=self.calls+1
end
local ok,visible=filter:WriteDamage(fs,secretZero,'-',' HP')
assert(ok and visible and fs.text=='','secret zero must also hide - and HP')
ok,visible=filter:WriteDamage(fs,secretHit,'-',' HP')
assert(ok and visible and fs.text=='-<secret> HP','a real secret hit must be shown')
ok,visible=filter:WriteDamage(fs,secretHit)
assert(ok and visible and fs.text=='<secret>','secret nameplate value should appear')
ok,visible=filter:WriteDamage(fs,0,'-',' HP')
assert(ok and not visible and fs.text=='','readable zero must not show')
ok,visible=filter:WriteDamage(fs,nil,'-',' HP')
assert(ok and not visible and fs.text=='','missing amount must not leave suffix')
-- Without Blizzard string helpers, never fabricate a prefix/suffix for opaque
-- amounts. Fallback preserves readable nonzero values without crashes.
C_StringUtil=nil
ok,visible=filter:WriteDamage(fs,secretHit,'-',' HP')
assert(ok and visible and rawequal(fs.text,secretHit),'opaque fallback must have no orphan affixes')
ok,visible=filter:WriteDamage(fs,123,'-',' HP')
assert(ok and visible and fs.text=='-','SetFormattedText mock should be used for readable damage')
print('PASS damage zero guard: numeric/string zeros suppressed, nonzero preserved, secret values untouched')
