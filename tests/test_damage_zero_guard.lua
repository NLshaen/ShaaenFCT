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
print('PASS damage zero guard: numeric/string zeros suppressed, nonzero preserved, secret values untouched')
