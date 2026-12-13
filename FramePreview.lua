-- ShaaenFCT | Test animation for each anchor, including disabled channels.
-- Previews are purely local; no combat-log or protected-source parsing is added.
local manager=_G.ShaaenFCTFrameManager
if not manager then return end

local samples={
 damageDeal={text='12840',critical=true},
 healingReceived={text='+5678',critical=false},
 damageReceived={text='2350',critical=false},
 ability={text='OVERPOWER!',critical=false},
 extra={text='+120 XP',critical=false},
}
function manager:PreviewOne(id)
 local sample=samples[id]
 if not sample then return false end
 return self:ShowText(id,sample.text,sample.critical,true)
end
-- Preview Current starts both normal and critical samples for the selected
-- channel. Safe, fixed local values are used, never secret combat amounts.
local pairSamples={
 damageDeal={'1284','12840'},
 healingReceived={'+5678','+12840'},
 damageReceived={'2350','9840'}, -- ShowText writes one secure conditional '-amount HP' line
 ability={'OVERPOWER!','EXECUTE!'},
 extra={'+120 XP','+250 XP'},
}
function manager:PreviewPair(id)
 local pair=pairSamples[id]
 if not pair then return false end
 local normal=self:ShowText(id,pair[1],false,true)
 local critical=self:ShowText(id,pair[2],true,true)
 return normal or critical
end
function manager:PreviewAll()
 local count=0
 for _,item in ipairs(self:Definitions()) do
  if self:PreviewOne(item.key) then count=count+1 end
 end
 return count
end
