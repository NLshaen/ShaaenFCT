-- NL metallic logo textures based on the guild artwork.
-- Keep the silver N unchanged; the L and the minimap badge follow the UI preset.
-- This module contains no widget state and uses only bundled WoW-compatible TGAs.
local logo = {}
local root = 'Interface\\AddOns\\ShaaenFCT\\Textures\\'
local variants = {
 ember='Ember', glacier='Glacier', emerald='Emerald',
 amethyst='Amethyst', graphite='Graphite',
}
function logo:Path(style,kind)
 local preset = variants[style] or variants.ember
 local image = kind == 'minimap' and 'NLMinimap' or 'NLHeader'
 return root .. image .. preset .. '.tga'
end
function logo:Apply(texture,style,kind)
 if not texture or type(texture.SetTexture) ~= 'function' then return end
 texture:SetTexture(self:Path(style,kind))
end
_G.ShaaenFCTLogoAssets = logo
return logo
