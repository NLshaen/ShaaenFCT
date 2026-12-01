-- The header and minimap images use one shared, strict preset mapping.
local logo=assert(loadfile('./LogoAssets.lua'))()
local changed={}
local tx={SetTexture=function(_,path)changed[#changed+1]=path end}
for _,style in ipairs({'ember','glacier','emerald','amethyst','graphite'}) do
 local name=style:gsub('^%l',string.upper)
 assert(logo:Path(style,'header')=='Interface\\AddOns\\ShaaenFCT\\Textures\\NLHeader'..name..'.tga')
 assert(logo:Path(style,'minimap')=='Interface\\AddOns\\ShaaenFCT\\Textures\\NLMinimap'..name..'.tga')
 logo:Apply(tx,style,'header')
 assert(changed[#changed]==logo:Path(style,'header'))
 logo:Apply(tx,style,'minimap')
 assert(changed[#changed]==logo:Path(style,'minimap'))
end
assert(logo:Path(nil,'header')==logo:Path('ember','header'))
assert(logo:Path('invalid','minimap')==logo:Path('ember','minimap'))
assert(logo:Apply(nil,'ember','minimap')==nil)
print('PASS NL metallic branding: header/minimap presets, fallback and switching')
