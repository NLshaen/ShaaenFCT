"""Local Lua 5.4 syntax and mocked event checks; no game client required.

Run: python tests/run_tests.py from any directory.
"""
import ctypes
from pathlib import Path
import os
import sys

root = Path(__file__).resolve().parents[1]
os.chdir(root)
lib = ctypes.CDLL('/usr/lib/x86_64-linux-gnu/liblua5.4.so.0')
lib.luaL_newstate.restype = ctypes.c_void_p
lib.luaL_openlibs.argtypes = [ctypes.c_void_p]
lib.luaL_loadfilex.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_char_p]
lib.luaL_loadfilex.restype = ctypes.c_int
lib.lua_pcallk.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_longlong, ctypes.c_void_p]
lib.lua_pcallk.restype = ctypes.c_int
lib.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.POINTER(ctypes.c_size_t)]
lib.lua_tolstring.restype = ctypes.c_void_p
lib.lua_close.argtypes = [ctypes.c_void_p]

def check(path, run=False):
    L = lib.luaL_newstate()
    if run:
        lib.luaL_openlibs(L)
    status = lib.luaL_loadfilex(L, str(path).encode(), None)
    if status == 0 and run:
        status = lib.lua_pcallk(L, 0, -1, 0, 0, None)
    if status:
        n = ctypes.c_size_t()
        msg = lib.lua_tolstring(L, -1, ctypes.byref(n))
        text = ctypes.string_at(msg, n.value).decode(errors='replace')
        raise RuntimeError(f'{path}: {text}')
    lib.lua_close(L)

for path in sorted(root.rglob('*.lua')):
    check(path)
print('Syntax PASS')
for script in ['test_frame_router.lua','test_frame_styles.lua','test_minimap_toggle.lua','test_profiles.lua','test_profile_animation_spread.lua','test_profile_save_share_ui.lua','test_frame_motion.lua', 'test_motion_scatter.lua', 'test_overkill_center.lua']:
    check(root / 'tests' / script, run=True)
for script in ['test_combat_filter.lua', 'test_frame_ui_outline.lua', 'test_damage_zero_guard.lua', 'test_next_swing_parts.lua', 'test_logo_theme.lua', 'test_reload_helper.lua', 'test_reload_footer.lua', 'test_appearance.lua', 'test_appearance_chrome.lua', 'test_appearance_button_sizes.lua', 'test_appearance_native_controls.lua', 'test_polestar_forever.lua']:
    check(root / 'tests' / script, run=True)
print('Combat Log and FRAME UI outline regression tests PASS')
print('Mocked tests PASS')

# The removed controls must not creep back into the General options UI.
core=(root/'Core.lua').read_text()
assert "valueSlider(general,'overkillDuration'" not in core
assert "valueSlider(general,'overkillShakeIntensity'" not in core
assert 'BuildPresetMotion(db.overkillAnimationPreset,true)' in core
assert "section(general,'OVERKILL ANIMATION PRESET'" in core
assert "StyleDropdown(overkillPresetButton,overkillPresetPopup)" in core
assert 'Add Combat Log Filter' in core and 'ShaaenFCT' in core
style=(root/'FrameStyles.lua').read_text()
assert "colorSelector('borderColor'" not in style
assert "button(pane,'PREVIEW CURRENT',232,30" in style
assert "manager._relayoutStyleOptions=relayout" in style
assert "{'viewCombatText','VIEW COMBAT STATE'}" in style
assert "save('fontOutline',not manager:OutlineEnabled(manager:SelectedId()))" in style
assert "'TYPOGRAPHY  /  FONTS'" in style
assert "save('fontShadow',not st.fontShadow)" in style
assert "numeric('fontOpacity','Font opacity',-536,30,100,1" in style
assert "numeric('fontTextSize','Font text size',-574,18,100,1" in style
assert "caption(pane,'FRAME SETTINGS',12" in style
assert "numeric('opacity','Frame opacity',-635,30,100,5" in style
assert "'FRAME ANCHORS  /  SELECT A CHANNEL'" in (root/'FrameManager.lua').read_text()
assert "'FRAME GLOBAL ACTIONS'" in (root/'FrameGlobal.lua').read_text()
assert "'GLOBAL FRAME STYLE ACTIONS'" not in (root/'FrameGlobal.lua').read_text()
assert "caption='WoW Forever style'" in (root/'AppearancePresets.lua').read_text()
assert 'topEdge:SetAlpha(foreverCorners and 0 or 1)' in core
assert 'gripSurface:SetAlpha(foreverCorners and 0 or 1)' in core
assert 'self:StyleScrollbarThumb(scrollbar)' in (root/'FrameManager.lua').read_text()
assert 'function chrome:ForeverInsetRim(host,inset)' in (root/'AppearanceChrome.lua').read_text()
assert 'fontShadow=false, fontOpacity=1, fontTextSize=inheritedSize' in (root/'FrameManager.lua').read_text()
assert 'alpha=alpha*_G.ShaaenFCTFrameManager:TextAlpha(a.channel)' in core
assert 'manager:TextAlpha(id)*fade' in style
assert "'PLAYER_REGEN_DISABLED'" in (root/'FrameEventRouter.lua').read_text()
assert "local previewSamples=" in style and "local criticalPreview=" in style
assert "normalPreview:SetText(samples[1]);criticalPreview:SetText(samples[2])" in style
assert "pane:SetScript('OnUpdate'" in style
assert "manager:PreviewPair(manager:SelectedId())" in style
assert "manager:StyleDropdown(preset,presetPopup)" in style
frame=(root/'FrameGlobal.lua').read_text()
assert "manager:StyleDropdown(choose,sourcePopup)" in frame

ui=(root/'ProfilesUI.lua').read_text()
assert "button('PREVIOUS'" not in ui and "button('NEXT'" not in ui
assert 'CURRENT PROFILE:' in ui and 'OnMouseWheel' in ui
assert 'GLOBAL STYLE' not in ui and 'themeCards' not in ui and 'swatchColors' not in ui
assert 'w._resizeGrip=resizeGrip' in core
assert 'local gripLines={}' in core and "resizeGrip:SetScript('OnDragStart'" in core
assert "local gripSurface=resizeGrip:CreateTexture" in core
frame=(root/'FrameManager.lua').read_text()
assert "'CHECK FRAME: ON'" in frame and "SetPoint('TOPLEFT',pane,'TOPLEFT',220,-664)" in frame
assert 'showGuides=editing and guidesVisible' in frame
assert "guard:WriteDamage(label,value,id=='damageReceived' and '-' or ''" in frame
assert "id=='damageReceived' and ' HP' or ''" in frame
assert 'signPool' not in frame and 'suffixPool' not in frame
print('PROFILE, resize handle, FRAME guides and Overkill structure PASS')

# Case-sensitive loader and media regression: folder and TOC must have one exact name.
assert (root/'ShaaenFCT.toc').is_file()
assert not (root/'shaaenFCT.toc').exists()
toc=(root/'ShaaenFCT.toc').read_text(encoding='utf-8')
assert '## SavedVariables: shaaenFCTDB' in toc, 'Keep existing saved profiles intact'
assert '## Version: 0.7.52' in toc
load_order=[line.strip() for line in toc.splitlines() if line.strip() and not line.startswith('#')]
assert all((root/filename).is_file() for filename in load_order)
assert 'Interface\\\\AddOns\\\\ShaaenFCT\\\\Textures\\\\NLMinimapEmber' in (root/'Integration.lua').read_text()
assert 'LogoAssets.lua' in load_order
for preset_name in ('Ember','Glacier','Emerald','Amethyst','Graphite'):
    for prefix in ('NLHeader','NLMinimap'):
        assert (root/'Textures'/f'{prefix}{preset_name}.tga').is_file()
assert not (root/'Textures'/'MinimapNL.tga').exists()
assert 'ShaaenFCTLogoAssets:Apply(emblemImage,db.uiColorStyle' in core
assert 'ShaaenFCTRefreshMinimapLogo(db.uiColorStyle)' in core
assert 'Interface\\\\AddOns\\\\ShaaenFCT\\\\Fonts\\\\' in (root/'Fonts'/'CustomFonts.lua').read_text()
assert 'Interface\\\\AddOns\\\\shaaenFCT' not in (root/'Integration.lua').read_text()
assert 'Interface\\\\AddOns\\\\shaaenFCT' not in (root/'Fonts'/'CustomFonts.lua').read_text()
print('Case-sensitive addon folder, TOC, media and saved-variable compatibility PASS')

# Direct-first native reload matches EllesmereUI_Popups.lua. The footer and
# Appearance button must call our helper immediately from the click event;
# profile import is permitted to use the manual chat handoff instead.
reload=(root/'ReloadHelper.lua').read_text()
assert "function helper:RequestReload(work)" in reload
assert "ReloadUI()\n if work then work() end" in reload
assert "ChatFrame_OpenChat" in reload and "'/reload'" in reload
import re
for source in ('Core.lua','ProfilesUI.lua','AppearancePresets.lua'):
    contents=(root/source).read_text()
    uncommented='\n'.join(line.split('--',1)[0] for line in contents.splitlines())
    assert not re.search(r'\bReloadUI\s*\(',uncommented), source
    assert not re.search(r'\bC_UI\.Reload\s*\(',uncommented), source
assert 'ReloadHelper.lua' in load_order and load_order.index('ReloadHelper.lua') < load_order.index('AppearancePresets.lua')
assert "button(w,'RELOAD UI',0,0,130,32,function()" in core
assert "button(w,'OPEN /RELOAD'" not in core
assert "_G.ShaaenFCTReloadHelper:RequestReload()" in core
assert "reloadFooterButton:RegisterForClicks('LeftButtonUp')" in core
assert "popupAction(self,dialog,'RELOAD UI'" in (root/'AppearancePresets.lua').read_text()
assert "_G.ShaaenFCTReloadHelper:RequestReload()" in (root/'AppearancePresets.lua').read_text()
assert 'pcall(ReloadUI)' not in (root/'AppearancePresets.lua').read_text()

# All animation paths share one secret-safe spawn-spacing engine.
scatter=(root/'MotionScatter.lua').read_text()
assert 'MotionScatter.lua' in load_order and load_order.index('MotionScatter.lua') < load_order.index('FrameManager.lua')
assert "scatter:Reserve(plate,baseSize,duration,scatter:Intensity(db,mode))" in core
assert "scatter:CenterMotion(scatter:Intensity(db,db.overkillAnimationPreset))" in core
assert "scatter:Reserve(plate,db.size*db.critScale,duration,db.randomSpread)" not in core
assert "scatter:Reserve(frame,size,lifetime,intensity)" in frame
assert "scatter:Intensity(config,preset)" in frame
assert 'local dx,dy=0,0' in frame, '0% Spread should disable Frame position jitter'
assert "scatter:Motion(hit.scatter,p)" in core and "Motion(a.scatter,p)" in frame
assert "randomSpread=75" in core and "randomSpread={0,100,1,0}" in core
assert "msg:match('^spread%s+(%d+)$')" in core
assert "msg:match('^spread%s+(%a+)%s+(%d+)$')" in core
assert 'function scatter:Reserve(anchor,fontSize,lifetime,intensity)' in scatter
assert 'function scatter:CenterMotion(intensity)' in scatter
assert 'function scatter:Intensity(settings,preset)' in scatter
for preset in ('arc','popup','float','bounce','pow'):
    key=preset+'Spread'
    assert f'{key}=75' in core and f'{key}={{0,100,1,0}}' in core
    assert f"compactSlider({preset}Pane,'{key}','Spread'" in core
    assert f"'{key}'" in core, 'reset this style needs Spread in the profile keys'
assert 'legacySpread' in core
assert 'SPREAD:' in (root/'AnimationPreview.lua').read_text()
assert "local isSpread=key:match('Spread$')~=nil" in core
assert "if math.abs(snapped-n)>.0001 then slider:SetValue(snapped);return end" in core
assert "db[key]=math.floor(db[key]+.5)" in core
assert "local width=max(74,size*3.05)*1.25*power" in scatter
assert "local height=max(37,size*1.55)*1.15*power" in scatter


assert "popupAction(self,dialog,'RELOAD UI'" in (root/'AppearancePresets.lua').read_text()
assert '_G.ShaaenFCTReloadHelper:RequestReload()' in (root/'AppearancePresets.lua').read_text()

# Appearance page is a real, scrollable set of image cards and live presets.
assert "{'general','GENERAL'},{'style','APPEARANCE'}" in core
assert "header(stylePane,'Appearance'" in core
assert "uiAppearancePreset='modern'" in core and "closeSettingsOnCombat=true" in core
assert 'AppearancePresets.lua' in load_order
assert load_order.index('AppearancePresets.lua') < load_order.index('Core.lua')
assert "engine:RegisterEvent('PLAYER_REGEN_DISABLED')" in core
assert "event=='PLAYER_REGEN_DISABLED'" in core
assert 'ShaaenFCTAppearancePresets:CloseOnCombat(db,window)' in core
# Appearance only explains accent color, never a combat-behavior setting.
appearance=(root/'AppearancePresets.lua').read_text()
assert 'COMBAT BEHAVIOR' not in appearance and 'Settings close automatically in combat.' not in appearance
assert 'Accent colors update selected tabs' in appearance
chrome=(root/'AppearanceChrome.lua').read_text()
assert "thumb:SetSize(15,15)" in chrome and "thumb:SetSize(13,13)" in chrome
assert "if parts.modernInset then parts.modernInset:Hide() end" in chrome
assert "parts.modernInset=slider:CreateTexture" not in chrome
frame_style=(root/'FrameStyles.lua').read_text()
assert frame_style.index("bar:SetThumbTexture(") < frame_style.index('manager:StyleSlider(track,true,bar)'), 'thumb must exist before Frame style skinning'
assert 'function chrome:SkinSlider(' in chrome and 'function chrome:SkinSwitch(' in chrome
assert 'local useFrame=type(native)==' in chrome and 'native~=nil' not in chrome
assert 'UI-SliderBar-Background' in chrome and 'UI-Panel-Button-Up' in chrome
assert 'BackdropTemplate' in chrome and 'tile=true,tileSize=8' in chrome
assert 'foreverButtonFrame(slider,atlas,true)' in chrome
for name in ('Modern','Forever','Blizzard'):
    preview=root/'Textures'/f'Appearance{name}.tga'
    assert preview.exists(), name
    data=preview.read_bytes()[:18]
    assert int.from_bytes(data[12:14], 'little')==256 and int.from_bytes(data[14:16], 'little')==128
    assert data[16]==32, '32-bit WoW-friendly preview art'
assert 'pendingAppearancePreset' in appearance
assert 'ActivatePending(db)' in core and 'currentSkin=currentUISkin' in core
assert 'StaticPopup_Show' not in appearance and 'function appearance:CreateReloadDialog()' in appearance
assert appearance.count('api.applySkin()') == 1, 'style presets may not apply UI without reload'
print('Three Appearance images, deferred presets, themed reload popup and combat closure PASS')

# Profile title follows Core.header() like Animation, Help and About.
profile_ui=(root/'ProfilesUI.lua').read_text()
assert "label('PROFILE  /  SAVE & SHARE'" not in profile_ui
assert "header(profilesPane,'Profile','Save & Share - manage your saved configurations')" in core
assert "section(help,'MY GUILD  /  BETA TESTERS'" not in core
assert 'Cyradis  -  Thanks for the in-game debugging help!' not in core
# The two separate gameplay-critical colors are never overridden by the UI theme.
assert 'FrameColorPicker.lua' in load_order
assert "criticalDamageColor=item.key=='damageDeal' and {1,1,0}" in (root/'FrameManager.lua').read_text()
# Every independent selector uses a right-aligned caret and the same live
# theme adapter, including choices created in Core and the PROFILE panel.
assert core.count('_G.ShaaenFCTFrameManager:StyleDropdown(')>=3
assert 'trackUI(arrow,15)' not in core, 'old text arrow still created in animation selectors'
assert 'StyleDropdown(pick,dropdownMenu)' in profile_ui
skin=(root/'FrameUITheme.lua').read_text()
assert 'function manager:GetUISkin()' in skin
assert 'function manager:StyleDropdown(control,popup,existingCaret)' in skin
assert "DropdownChevron.tga" in skin and "arrow:SetTexture(" in skin
assert (root/'Textures/DropdownChevron.tga').is_file()
# The old text-triangle is not rendered by any addon dropdown any more.
for source in ('Core.lua','FrameUITheme.lua','ProfilesUI.lua','FrameStyles.lua','FrameGlobal.lua'):
    assert '▼' not in (root/source).read_text(), f'old glyph remains in {source}'
assert core.count('_G.ShaaenFCTFrameManager:StyleDropdown(')>=3
assert "StyleDropdown(preset,presetPopup)" in style
assert "StyleDropdown(choose,sourcePopup)" in (root/'FrameGlobal.lua').read_text()
picker=(root/'FrameColorPicker.lua').read_text()
assert 'manager:StyleButton(b,t' in picker
assert 'UI PRESETS' in picker and 'presetChips' in picker
assert 'StyleSlider(top,true)' in picker
print('Universal graphic dropdown chevrons, theme selectors and color picker integration PASS')

frame_manager=(root/'FrameManager.lua').read_text()
assert "local viewport=CreateFrame('ScrollFrame',nil,outer)" in frame_manager
assert 'viewport:SetScrollChild(scrollChild)' in frame_manager
assert 'local scrollTop,scrollBottom=260,70' in frame_manager
assert "viewport:SetPoint('BOTTOMRIGHT',outer,'BOTTOMRIGHT',0,scrollBottom)" in frame_manager
assert 'updateScroll(width,height,false)' in frame_manager
assert 'updateScroll(outer:GetWidth(),outer:GetHeight(),true)' in frame_manager
assert 'function self:RelayoutOptions(width,height)' in frame_manager
assert 'function self:RelayoutOptions(width,height)' in (root/'ProfilesUI.lua').read_text()
assert 'self._relayoutGlobalOptions=function(width,height)' in (root/'FrameGlobal.lua').read_text()
assert 'FrameManager:RelayoutOptions(width,height)' in core
assert 'Profiles:RelayoutOptions(width,height)' in core
assert "local addonTitleVersion=label(w,'v'..addonVersion(),81,-55,10" in core
assert "addonTitleVersion:SetText('v'..addonVersion())" in core
assert 'addonFooter' not in core
assert 'function manager:StyleFrameToggle(' in skin
assert "manager:StyleFrameToggle(show" in frame_manager
assert "self:StyleFrameToggle(check" in frame_manager
assert 'viewXPText' in (root/'Profiles.lua').read_text()
assert "fm:IsExtraVisible('xp')" in core
assert "manager:IsExtraVisible(category)" in (root/'FrameEventRouter.lua').read_text()
print('Responsive panels, native previews, PROFILE, shared UI controls, header version, and EXTRA filters PASS')

# Readable phantom zero damage must be stopped before both Smart matching
# and actual number rendering. Protected combat values remain untouched.
assert "_G.ShaaenFCTZeroGuard:IsPlaceholder(amount)" in core
assert core.count("_G.ShaaenFCTZeroGuard:IsPlaceholder(amount)") == 2
assert 'DamageZeroGuard.lua' in load_order and 'NextSwingParts.lua' in load_order
assert load_order.index('DamageZeroGuard.lua') < load_order.index('FrameManager.lua')
assert load_order.index('NextSwingParts.lua') < load_order.index('Core.lua')
assert 'guard:WriteDamage(fs,amount)' in core
assert 'parts:Route(hit,now,db.damageSource,submitOutgoingUnitHit)' in core
assert 'hit._nextSwingDropped' in core and 'hit._nextSwingHoldUntil' in core
print('Heroic Strike / Raptor Strike zero-amount routing checks PASS')

# Ability procs are sourced independently from the damage mode; protected
# payloads remain unreadable and the client-provided overlay is optional.
router=(root/'FrameEventRouter.lua').read_text()
assert "(id~='damageDeal' or db.damageSource=='coverage' or db.damageSource=='all')" in router
assert "if not canInspect(kind) or kind~='SPELL_ACTIVE' then return end" in router
assert "local ok,payload=pcall(C_CombatText.GetCurrentEventInfo)" in router
assert "hooksecurefunc,'ActionButton_ShowOverlayGlow'" in router
assert "C_SpellActivationOverlay.IsSpellOverlayed" in router
assert "scanActionOverlays(false)" in router
assert "_G.ShaaenFCTAbilityProcStatus=function()" in router
assert "_G.ShaaenFCTAbilityProcPreview=function()" in router
assert "msg=='proc preview'" in core and "msg=='proc status'" in core
print('All-class Ability proc source, preview and diagnostics regression checks PASS')
