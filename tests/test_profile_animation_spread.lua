-- Named/shared profiles retain independent spread values, including their
-- exact OFF (0%) and full (100%) endpoints. Older profiles use randomSpread.
local p=assert(dofile('Profiles.lua') or _G.ShaaenFCTProfiles)
local names={'arc','popup','float','bounce','pow'}
local defaults={randomSpread=75,animationStyle='arc'}
local ranges={randomSpread={0,100}}
local db={randomSpread=33,animationStyle='bounce',frameAnchors={}}
local expected={arc=0,popup=17,float=45,bounce=81,pow=100}
for _,style in ipairs(names) do
 local key=style..'Spread'
 defaults[key]=75
 ranges[key]={0,100}
 db[key]=expected[style]
end
p:Configure(db,defaults,ranges)
local current=p:Snapshot()
for _,style in ipairs(names) do
 assert(current[style..'Spread']==expected[style],style..' did not snapshot')
end
assert(p:Save('Spread test'))
local exported=assert(p:Export('Spread test'))
for _,style in ipairs(names) do
 local key=style..'Spread'
 assert(exported:find(key..'|n|'..expected[style],1,true),key..' was not exported')
end
local other={randomSpread=75,animationStyle='arc',frameAnchors={}}
p:Configure(other,defaults,ranges)
local ok,message=p:Import(exported,'Imported spreads')
assert(ok,message)
assert(p:Load('Imported spreads'))
for _,style in ipairs(names) do
 assert(other[style..'Spread']==expected[style],style..' was not restored')
end
assert(other.animationStyle=='bounce')
-- A saved profile created before this change contains just randomSpread.
other.savedProfiles['Old global spread']={randomSpread=29,animationStyle='pow'}
assert(p:Load('Old global spread'))
for _,style in ipairs(names) do
 assert(other[style..'Spread']==29,style..' legacy migration failed')
end
assert(other.randomSpread==29,'legacy fallback must not overwrite old key')
-- Imported settings outside the 0..100 range are validated, not trusted.
local bad=exported:gsub('powSpread|n|100','powSpread|n|999')
assert(p:Import(bad,'Clamped spread'))
assert(other.savedProfiles['Clamped spread'].powSpread==100,
 'import must clamp out-of-range Spread to 100')
-- Out-of-date/foreign profiles may include fractional Spread values. Normalize
-- them to whole percentages instead of showing the rounded label with a
-- different physical intensity in-game.
local frac=exported:gsub('arcSpread|n|0','arcSpread|n|16.6')
assert(p:Import(frac,'Fractional spread'))
assert(other.savedProfiles['Fractional spread'].arcSpread==17)
other.arcSpread=32.49
assert(p:Snapshot().arcSpread==32)
other.arcSpread=32.5
assert(p:Snapshot().arcSpread==33)
print('PASS animation spread profiles: 5 independent integer values, export/import, endpoints, legacy')
