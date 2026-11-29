-- ShaaenFCT | Test animation for each anchor, including disabled channels.
-- Previews are purely local; no combat-log or protected-source parsing is added.
local manager=_G.ShaaenFCTFrameManager
if not manager then return end

local samples={
 damageDeal={text='12840',critical=true},
 healingReceived={text='+5678',critical=false},
 damageReceived={text='-2350',critical=false},
 ability={text='OVERPOWER!',critical=false},
 extra={text='+120 XP',critical=false},
}
function manager:PreviewOne(id)
 local sample=samples[id]
 if not sample then return false end
 return self:ShowText(id,sample.text,sample.critical,true)
end
function manager:PreviewAll()
 local count=0
 for _,item in ipairs(self:Definitions()) do
  if self:PreviewOne(item.key) then count=count+1 end
 end
 return count
end
