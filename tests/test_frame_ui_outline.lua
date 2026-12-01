_G.shaaenFCTDB={uiFont='Arial Narrow',outline=false}
local manager={FontFor=function(self,name) return 'Fonts\\ARIALN.TTF' end}
_G.ShaaenFCTFrameManager=manager
dofile('FrameUITheme.lua')
local observed={}
local fs={SetFont=function(self,path,size,flags)
 observed[#observed+1]={path=path,size=size,flags=flags}
 return true
end,SetTextColor=function()end}
manager:StyleText(fs,'title',13)
assert(observed[#observed].flags=='', 'FRAME text must honor global outline OFF')
_G.shaaenFCTDB.outline=true
manager:ApplyFrameTheme()
assert(observed[#observed].flags=='OUTLINE','FRAME text must honor global outline ON')
_G.shaaenFCTDB.outline=false
manager:ApplyFrameTheme()
assert(observed[#observed].flags=='','FRAME text must update live when outline is off again')
print('FRAME UI typography outline mock PASS')
