local all={}
local Frame={}
Frame.__index=function(t,k)
 if k=='SetValue' and t.kind~='Slider' then return nil end
 if Frame[k] then return Frame[k] end
 if type(k)=='string' and k:sub(1,1)=='_' then return nil end
 if k=='SetValue' and t.kind~='Slider' then return nil end
 return function(self,...) return nil end
end
function Frame:SetSize(w,h) self.w=w;self.h=h end
function Frame:SetScrollChild(child) self.scrollChild=child end
function Frame:SetVerticalScroll(offset) self.verticalScroll=offset end
function Frame:GetVerticalScroll() return self.verticalScroll or 0 end
function Frame:EnableMouseWheel(enabled) self.mouseWheel=enabled end
function Frame:SetMinMaxValues(min,max) self.minValue=min;self.maxValue=max end
function Frame:SetValueStep(step) self.valueStep=step end
function Frame:SetWidth(w) self.w=w end
function Frame:SetHeight(h) self.h=h end
function Frame:CreateTexture() local t=setmetatable({scripts={},parent=self},Frame);t.kind='Texture';all[#all+1]=t;return t end
function Frame:CreateFontString() local t=setmetatable({scripts={},parent=self},Frame);t.kind='FontString';all[#all+1]=t;return t end
function Frame:Show() self.shown=true end
function Frame:SetShown(v) self.shown=v end
function Frame:Hide() self.shown=false end
function Frame:IsShown() return self.shown end
function Frame:SetScript(which,fn) self.scripts=self.scripts or {};self.scripts[which]=fn end
function Frame:SetValue(n)
 self.value=n
 if self.scripts and self.scripts.OnValueChanged then self.scripts.OnValueChanged(self,n) end
end
function Frame:SetFont(path,size,outline) self.font={path,size,outline};return true end
function Frame:SetScale(value) self.scale=value end
function Frame:GetStringWidth()
 if self.kind=='FontString' then return #(self.text or '')*(self.font and self.font[2] or 12)*.62 end
end
function Frame:GetStringHeight()
 if self.kind=='FontString' then return (self.font and self.font[2] or 12)*1.15 end
end
function Frame:SetText(value) self.text=value end
function Frame:SetFormattedText(fmt,...) self.text=string.format(fmt,...) end
function Frame:GetText() return self.text end
function Frame:ClearFocus() self.focus=false end
function Frame:SetTextColor(r,g,b) self.rgb={r,g,b} end
function Frame:SetAlpha(n) self.alpha=n end
function Frame:SetShadowColor(r,g,b,a) self.shadow={r,g,b,a} end
function Frame:SetShadowOffset(x,y) self.shadowOffset={x,y} end
function Frame:SetColorTexture(r,g,b,a) self.texture={r,g,b,a} end
function Frame:SetVertexColor(r,g,b,a) self.texture={r,g,b,a} end
function Frame:SetParent(f) self.parent=f end
function Frame:GetFrameLevel()return 10 end
function Frame:GetCenter()return 0,0 end
function Frame:GetWidth()return self.w or 755 end
function Frame:GetHeight()return self.h or 760 end
function Frame:SetPoint(...) self.point={...} end
function Frame:GetScript(which) return self.scripts and self.scripts[which] end
function CreateFrame(kind,name,parent)
 local f=setmetatable({kind=kind,name=name,parent=parent,shown=true,scripts={}},Frame)
 all[#all+1]=f
 return f
end
UIParent=CreateFrame('Frame','UIParent')
shaaenFCTMedia={
 Fetch=function(_,kind,name) return name=='TESTFONT' and 'Interface\\AddOns\\custom.ttf' or 'Fonts\\ARIALN.TTF' end,
 List=function()return {'Arial Narrow','TESTFONT'} end,
}
local base='./'
assert(loadfile(base..'DamageZeroGuard.lua'))('ShaaenFCT')
for _,name in ipairs({'FrameManager.lua','FrameMotion.lua','FrameUITheme.lua','FrameColorPicker.lua','FrameStyles.lua','FramePreview.lua','FrameGlobal.lua'}) do
 assert(loadfile(base..name))('ShaaenFCT')
end
local mgr=assert(ShaaenFCTFrameManager)
local db={font='TESTFONT',critFont='Arial Narrow',size=29,critScale=1.7,outline=false,
 frameAnchors={damageDeal={enabled=true,x=-77,y=44,style={font='OLD_FONT',fontSize=62,outline=true,borderColor={.2,.3,.4}}},extra={enabled=false}}}
mgr:Configure(db)
assert(db.frameAnchors.damageDeal.style.borderColor==nil)
assert(db.frameAnchors.damageDeal.style.criticalDamageColor[1]==1
   and db.frameAnchors.damageDeal.style.criticalDamageColor[2]==1
   and db.frameAnchors.damageDeal.style.criticalDamageColor[3]==0,
   'default critical must use Blizzard #FFFF00')
assert(mgr.FrameColorToHex({1,1,0})=='#FFFF00')
assert(mgr.FrameHexToColor('#A2B3C4')[1]==162/255)
assert(mgr.FrameHexToColor('invalid')==nil)
assert(db.frameAnchors.damageDeal.x==-77)
assert(db.frameAnchors.damageDeal.enabled==true)
assert(db.frameAnchors.damageDeal.style.font==nil and db.frameAnchors.damageDeal.style.fontSize==nil and db.frameAnchors.damageDeal.style.outline==nil)
assert(db.frameAnchors.damageDeal.style.width==205)
assert(db.frameAnchors.extra.style.opacity==1)
for _,definition in ipairs(mgr:Definitions()) do
 local style=db.frameAnchors[definition.key].style
 assert(style.fontShadow==false and style.fontOpacity==1 and style.fontTextSize==29,
  'legacy styles must initialize independent shadow, text alpha and size from global font')
end
assert(mgr:ShowText('extra','123',false)==false)
assert(mgr:PreviewOne('extra')==true)
assert(mgr:PreviewAll()==5)
-- Combat anchors must remain invisible even if the user has enabled editor
-- preview backgrounds/borders. Only animated text is visible in the game.
local received
for _,widget in ipairs(all) do
 if widget.name=='ShaaenFCTAnchor_damageReceived' then received=widget;break end
end
assert(received and received._background.alpha==0)
assert(received._border[1].alpha==0 and received._label.alpha==0)
db.frameAnchors.damageReceived.style.backgroundEnabled=true
db.frameAnchors.damageReceived.style.borderEnabled=true
mgr:Refresh()
assert(received._background.alpha==0 and received._border[1].alpha==0,
       'live damage anchor showed a panel instead of text only')
-- Model the secure Blizzard string helpers: an unreadable zero hides the
-- whole line, including '-' and 'HP'. No Lua amount comparison is permitted.
local protectedAmount=setmetatable({}, {
 __tostring=function()error('secret amount converted')end,
 __concat=function()error('secret amount concatenated')end,
 __lt=function()error('secret amount compared')end,
})
local protectedZero=setmetatable({}, {
 __tostring=function()error('secret zero converted')end,
 __concat=function()error('secret zero concatenated')end,
})
function issecretvalue(value)
 return rawequal(value,protectedAmount) or rawequal(value,protectedZero)
end
C_StringUtil={
 TruncateWhenZero=function(v)return v end,
 WrapString=function(v,prefix,suffix)
  if rawequal(v,protectedZero) then return '' end
  assert(rawequal(v,protectedAmount))
  return prefix..'<secret>'..suffix
 end,
}
assert(mgr:ShowText('damageReceived',protectedAmount,false))
local numeric
for _,widget in ipairs(all) do
 if widget.kind=='FontString' and widget.parent==received and widget.text=='-<secret> HP' then numeric=widget end
end
assert(numeric and numeric.shown, 'secret damage must render as one conditional -amount HP line')
assert(mgr:ShowText('damageReceived',protectedZero,false))
local blank=false
for _,widget in ipairs(all) do
 if widget.kind=='FontString' and widget.parent==received and widget.text=='' then blank=true end
end
assert(blank,'secret 0 must hide the entire line')
assert(not mgr:ShowText('damageReceived',0,false),'readable 0 must not show')
assert(received.shown and received._background.alpha==0 and received._border[1].alpha==0,
       'text rendering made the frame skin visible')
mgr:SetEditMode(true)
assert(received._background.alpha>0 and received._border[1].alpha>0,
       'frame guides should be visible only when moving anchors')
mgr:SetEditMode(false)
assert(received._background.alpha==0 and received._border[1].alpha==0)
local deal=db.frameAnchors.damageDeal
local style=deal.style
style.opacity=.75
style.width=245
style.height=72
style.textColor={.12,.34,.56}
style.normalDamageColor={.12,.34,.56}
style.criticalDamageColor={.98,.87,.03}
mgr:Refresh()
local frame
for _,widget in ipairs(all) do
 if widget.name=='ShaaenFCTAnchor_damageDeal' then frame=widget;break end
end
assert(frame and frame.w==245 and frame.h==72)
assert(frame._label.rgb[1]==.12)
assert(frame._border[1].texture[1]==1, 'editor guide border must use default channel tint')
assert(deal.style.borderColor==nil)
-- Font opacity applies to the actual number, not to the frame's editor border.
style.fontOpacity=.50
style.fontTextSize=42
style.fontShadow=true
mgr:Refresh()
assert(mgr:ShowText('damageDeal',4444,false))
local styledNumber
for _,widget in ipairs(all) do
 if widget.kind=='FontString' and widget.parent==frame and widget.text==4444 then
  styledNumber=widget;break
 end
end
assert(styledNumber and styledNumber.font[2]==42 and
       styledNumber.alpha==.375 and styledNumber.shadow[4]==.9 and
       styledNumber.shadowOffset[1]==1 and styledNumber.shadowOffset[2]==-1,
       'font text size/shadow/opacity must apply to the real combat number')
assert(math.abs(mgr:StyleCombatText(styledNumber,'damageDeal',true,.5)-.375)<.001,
       'text alpha must multiply frame opacity by font opacity')
assert(styledNumber.font[2]==36,'critical scale and motion scale must use per-frame base')
style.fontShadow=false
mgr:ApplyCombatFont(styledNumber,false,1,'damageDeal')
assert(styledNumber.shadow[4]==0 and styledNumber.shadowOffset[1]==0,
       'turning Font shadow OFF must also clear pooled FontString shadows')
style.fontOpacity=1
style.fontTextSize=29
mgr:Refresh()
assert(mgr:ShowText('damageDeal',1234,false))
assert(mgr:ShowText('damageDeal',9999,true))
-- The text channel on nameplates must expose separate normal/critical colors.
local normalColor,criticalColor=nil,nil
for _,w in ipairs(all) do
 if w.kind=='FontString' and w.parent==frame then
  if w.text==1234 then normalColor=w.rgb end
  if w.text==9999 then criticalColor=w.rgb end
 end
end
assert(normalColor and normalColor[1]==.12 and normalColor[2]==.34)
assert(criticalColor and criticalColor[1]==.98 and criticalColor[2]==.87)
local routed=CreateFrame('Frame',nil,frame):CreateFontString()
assert(mgr:StyleCombatText(routed,'damageDeal',true,.8)==.75)
assert(routed.rgb[1]==.98 and routed.rgb[2]==.87)
assert(mgr:StyleCombatText(routed,'damageDeal',false,1)==.75)
assert(routed.rgb[1]==.12 and routed.rgb[2]==.34)
local healing=CreateFrame('Frame',nil,frame):CreateFontString()
assert(mgr:StyleCombatText(healing,'healingReceived',false,1))
assert(healing.rgb[1]==db.frameAnchors.healingReceived.style.textColor[1])
local fs=all[#all] -- Might be an unrelated frame; check the anchor directly instead.
local found=false
for _,widget in ipairs(all) do
 if widget.kind=='FontString' and widget.parent==frame and widget.text==1234 then
  found=true;assert(widget.font[1]=='Interface\\AddOns\\custom.ttf');assert(widget.font[2]==29);assert(widget.font[3]=='');assert(widget.rgb[1]==.12)
 end
end
assert(found,'frame text did not use custom style')
-- Font face and outline still follow Settings > Fonts, but each FRAME now
-- preserves its font size independently; critical retains critFont/critScale.
local critPath,critSize,critOutline=mgr:CombatTypography(true)
assert(critPath=='Fonts\\ARIALN.TTF' and critSize==49 and critOutline=='')
db.font='Arial Narrow';db.size=33;db.outline=true
mgr:Refresh()
assert(mgr:ShowText('healingReceived','+500',false))
local receivedFont
for _,widget in ipairs(all) do
 if widget.kind=='FontString' and widget.text=='+500' then receivedFont=widget end
end
assert(receivedFont and receivedFont.font[2]==29 and receivedFont.font[3]=='OUTLINE',
       'font face and outline should update without overriding FRAME font size')
assert(mgr:ShowText('damageReceived',123,false))
local sharedLine
for _,widget in ipairs(all) do
 if widget.kind=='FontString' and widget.text=='-123 HP' and widget.shown then sharedLine=widget end
end
assert(sharedLine and sharedLine.font[2]==29 and sharedLine.font[3]=='OUTLINE',
       'complete incoming text must honor independent FRAME size')
assert(mgr:ShowText('damageReceived',9840,true),'critical damage must render')
local criticalLine
for _,widget in ipairs(all) do
 if widget.kind=='FontString' and widget.parent==received and widget.text=='-9840 HP' then criticalLine=widget end
end
assert(criticalLine and criticalLine.font[2]==49,
 'critical incoming damage must use per-frame base size times crit scale')

-- Each of the five channels may override outline independently. Unchanged
-- channels continue to inherit Settings > Fonts (legacy save compatibility).
assert(mgr:OutlineEnabled('damageDeal') and mgr:OutlineEnabled('extra'))
assert(db.frameAnchors.damageDeal.style.fontOutline==nil,
       'obsolete style.outline must not override global font settings')
db.frameAnchors.damageDeal.style.fontOutline=false
mgr:Refresh()
assert(not mgr:OutlineEnabled('damageDeal') and mgr:OutlineEnabled('healingReceived'))
assert(mgr:ShowText('damageDeal',4567,false))
local dealOutline,healOutline
for _,widget in ipairs(all) do
 if widget.kind=='FontString' and widget.text==4567 then dealOutline=widget.font[3] end
end
assert(dealOutline=='','damageDeal outline OFF must affect gameplay text')
assert(mgr:StyleCombatText(healing,'healingReceived',false,1))
assert(healing.font[3]=='OUTLINE','another channel should remain outlined')
db.frameAnchors.extra.style.fontOutline=false
assert(not mgr:OutlineEnabled('extra') and mgr:OutlineEnabled('ability'),
       'EXTRA outline OFF must not disable Ability outline')
db.outline=false
assert(not mgr:OutlineEnabled('ability'),'untouched frame should inherit new global OFF')
db.frameAnchors.healingReceived.style.fontOutline=true
assert(mgr:OutlineEnabled('healingReceived'), 'per-frame ON must override global OFF')
db.outline=true
mgr:Refresh()
mgr:CopyStyleToAll('damageDeal')
assert(db.frameAnchors.healingReceived.style.font==nil)
assert(db.frameAnchors.healingReceived.style.width==245)
assert(db.frameAnchors.healingReceived.style.normalDamageColor==nil)
assert(db.frameAnchors.healingReceived.style.criticalDamageColor==nil)
assert(db.frameAnchors.damageDeal.style.normalDamageColor[1]==.12)
assert(db.frameAnchors.damageDeal.style.criticalDamageColor[1]==.98)
style.textColor[1]=.01
assert(db.frameAnchors.healingReceived.style.textColor[1]==.12,'shared color table!')
local oldX=deal.x
mgr:ResetStyle('damageDeal')
assert(deal.x==oldX and deal.enabled==true)
assert(deal.style.fontSize==nil)
mgr:LockAll(false)
for _,def in ipairs(mgr:Definitions()) do assert(not db.frameAnchors[def.key].locked) end
mgr:ResetAllStyles()
assert(db.frameAnchors.healingReceived.style.fontSize==nil)
local pane=CreateFrame('Frame',nil,UIParent)
assert(mgr:BuildOptions(pane)==nil)
-- FRAME content must be clipped above the persistent bottom action bar.
-- The sub-tab selectors stay outside the scroll viewport, so they remain
-- available while the options scroll below them.
local scroll=assert(mgr._frameOptionScroll,'FRAME options need a footer-safe viewport')
assert(scroll.viewport.kind=='ScrollFrame' and scroll.viewport.parent==pane)
assert(scroll.viewport.scrollChild==scroll.content,
       'ScrollFrame is missing its real scroll child')
assert(scroll.canvas.parent==scroll.content)
assert(scroll.viewport.mouseWheel==true,'wheel scrolling should be enabled')
assert(scroll.viewport.point[1]=='BOTTOMRIGHT' and scroll.viewport.point[2]==pane
       and scroll.viewport.point[4]==0 and scroll.viewport.point[5]==70,
       'FRAME viewport must end ABOVE the Reload UI/Close footer')
local function frameSubtab(name)
 for _,widget in ipairs(all) do
  if widget.kind=='Button' and rawget(widget,'label') and widget.label.text==name then
   widget.scripts.OnClick(widget)
   return
  end
 end
 error('FRAME sub-tab missing: '..name)
end
local function assertBelowViewport(labelName)
 for _,widget in ipairs(all) do
  local display=(rawget(widget,'label') and widget.label.text) or (rawget(widget,'_text') and widget._text.text)
  if widget.kind=='Button' and display==labelName then
   assert(widget.parent and widget.parent.parent==scroll.canvas,
          'FRAME control '..labelName..' can paint over footer without clipping')
   return
  end
 end
 error('FRAME control missing: '..labelName)
end
assertBelowViewport('RESET ALL FRAMES')
assertBelowViewport('RESET STYLE')
assertBelowViewport('LOCK ALL FRAMES')
for _,widget in ipairs(all) do
 if widget.kind=='Button' and rawget(widget,'_text') and widget._text.text=='CHOOSE SOURCE' then
  local menu=widget._frameDropdownSkin and widget._frameDropdownSkin.popup
  assert(menu and menu.point and menu.point[1]=='TOPLEFT' and menu.point[2]==widget
         and menu.point[3]=='BOTTOMLEFT',
         'GLOBAL dropdown popup must open below the selector, within the clipped viewport')
 end
end
mgr:RelayoutOptions(755,760)
assert(scroll.mode()=='anchors' and scroll.range()>=20,
       'ANCHORS must scroll at minimum window height to reveal final controls')
assert(scroll.bar.shown==true,'visible overflow needs a scrollbar')
scroll.viewport.scripts.OnMouseWheel(scroll.viewport,-1)
assert(scroll.viewport:GetVerticalScroll()>0 and
       scroll.viewport:GetVerticalScroll()<=scroll.range(),
       'wheel did not scroll safely inside the clipped options area')
frameSubtab('STYLE')
assert(scroll.mode()=='style' and scroll.range()>0,
       'STYLE preview and reset button must scroll above the footer')
assert(scroll.viewport:GetVerticalScroll()==0,'switching FRAME tabs must reset scroll')
frameSubtab('GLOBAL')
assert(scroll.mode()=='global' and scroll.range()==0,
       'GLOBAL actions should fit at the minimum window size')
frameSubtab('ANCHORS')
assert(scroll.mode()=='anchors')
mgr:RelayoutOptions(1100,940)
assert(scroll.range()==0 and scroll.bar.shown==false,
       'resizing taller must remove overflow and hide the scroll control')
mgr:RelayoutOptions(755,760)
assert(scroll.range()>=20 and scroll.bar.shown==true,
       'resizing back to minimum must restore the scroll viewport')
mgr:SetEditMode(true)
-- CHECK FRAME must be under the X/Y/Scale sliders, not beside the
-- size/scale value, and must never affect gameplay text or saved dimensions.
local guideButton=nil
for _,w in ipairs(all) do
 if w.kind=='Button' and rawget(w,'label') and w.label.text=='CHECK FRAME' then
  guideButton=w;break
 end
end
assert(guideButton,'CHECK FRAME toggle missing from ANCHORS')
assert(guideButton.point and guideButton.point[5]==-664,
 'CHECK FRAME must be below numeric X/Y/Scale values')
assert(mgr:AreGuidesVisible() and received._border[1].alpha>0)
local widthBefore=db.frameAnchors.damageReceived.style.width
local scaleBefore=db.frameAnchors.damageReceived.scale
guideButton.scripts.OnClick(guideButton)
assert(not mgr:AreGuidesVisible() and guideButton.label.text=='CHECK FRAME' and
       guideButton._frameToggleSkin.state.text=='OFF')
assert(received._border[1].alpha==0 and received._background.alpha==0,
 'CHECK FRAME OFF did not hide editor guides')
assert(db.frameAnchors.damageReceived.style.width==widthBefore and
       db.frameAnchors.damageReceived.scale==scaleBefore,
 'CHECK FRAME changed size/scale settings')
assert(mgr:ShowText('damageReceived',237,false),
 'CHECK FRAME must not disable or affect combat text')
guideButton.scripts.OnClick(guideButton)
assert(mgr:AreGuidesVisible() and guideButton._frameToggleSkin.state.text=='ON')
assert(received._border[1].alpha>0,'CHECK FRAME ON did not show editor guides')
mgr:Select('ability')
assert(mgr:SelectedId()=='ability')
assert(mgr._refreshStyleOptions)
assert(mgr._refreshGlobalOptions)
-- Each FRAME style preview must show BOTH actual configured font variants,
-- independent of channel or the selected gameplay animation preset.
local live=assert(mgr._liveStylePreview,'in-panel FRAME live preview missing')
assert(live.normalLegend.text=='NORMAL' and live.criticalLegend.text=='CRITICAL')
assert(live.normal.text=='OVERPOWER!' and live.critical.text=='EXECUTE!',
 'non-damage frames must preview a normal and a critical sample')
for _,channel in ipairs({
 {'damageDeal','1,284','12,840'},
 {'healingReceived','+5,678','+12,840'},
 {'damageReceived','-2,350 HP','-9,840 HP'},
 {'ability','OVERPOWER!','EXECUTE!'},
 {'extra','+120 XP','+250 XP'},
}) do
 mgr:Select(channel[1])
 assert(live.normal.text==channel[2] and live.critical.text==channel[3],
  'both live preview labels must update for '..channel[1])
end
mgr:Select('ability')
local livePane=assert(live.stage.parent)
livePane:SetShown(true)
local onLive=assert(livePane:GetScript('OnUpdate'))
onLive(livePane,.18)
assert(live.normal.font[2]==33 and live.critical.font[2]==56,
 'preview must use Settings > Fonts normal size and critical multiplier')
assert(live.normal.scale<=1 and live.critical.scale<=1,
 'live preview should shrink text only if it cannot fit its own window')
assert(live.normal.scale>0 and live.critical.scale>0)
-- Check selected damage styles and that each pair updates in-place.
mgr:Select('damageDeal')
assert(live.normal.text=='1,284' and live.critical.text=='12,840')
assert(live.normal.rgb[1]==db.frameAnchors.damageDeal.style.normalDamageColor[1])
assert(live.critical.rgb[2]==db.frameAnchors.damageDeal.style.criticalDamageColor[2])
-- A change made through Settings > Fonts must appear live, even without
-- changing FRAME tabs or clicking Preview Current.
db.font='TESTFONT';db.critFont='TESTFONT'
db.size=62;db.critScale=1.9;db.outline=false
-- New per-frame field changes this frame independently of the global size.
db.frameAnchors.damageDeal.style.fontTextSize=62
onLive(livePane,.18)
assert(live.normal.font[1]=='Interface\\AddOns\\custom.ttf')
assert(live.critical.font[1]=='Interface\\AddOns\\custom.ttf')
assert(live.normal.font[2]==62 and live.critical.font[2]==118)
assert(live.critical.scale<1,'large crit font should fit inside compact preview')
livePane:SetSize(1135,980)
mgr:RelayoutOptions(1135,980)
assert(live.stage.w>232 and live.stage.h>126,
 'preview window must expand with Settings window')
assert(live.critical.scale<=1 and live.critical.scale>0)
assert(live.trigger.w>232,'Preview Current button must resize with its stage')
-- Preview Current should emit a normal and critical sample at the selected
-- movable anchor without attempting to convert protected combat payloads.
live.trigger:GetScript('OnClick')(live.trigger)
assert(mgr:PreviewPair('damageDeal'))
local pairNormal,pairCrit=false,false
for _,widget in ipairs(all) do
 if widget.kind=='FontString' and widget.text=='1284' then pairNormal=true end
 if widget.kind=='FontString' and widget.text=='12840' then pairCrit=true end
end
assert(pairNormal and pairCrit,'Preview Current did not render both font types')
-- Return to default layout so legacy control-position checks remain valid.
livePane:SetSize(755,760)
mgr:RelayoutOptions(755,760)
local normalLabel,criticalLabel
for _,w in ipairs(all) do
 if w.kind=='FontString' and w.text=='Normal damage color' then normalLabel=w end
 if w.kind=='FontString' and w.text=='Critical damage color' then criticalLabel=w end
end
assert(normalLabel and criticalLabel,'damage dealt color controls are missing')
mgr:Select('damageDeal')
assert(normalLabel.shown~=false and criticalLabel.shown~=false,'damage dealt options should be visible')
mgr:Select('ability')
assert(normalLabel.shown==false and criticalLabel.shown==false,'damage-only color controls leaked onto another frame')
-- Settings > Style palette updates FRAME controls and the selected states,
-- without rewriting any per-frame combat-text color or saved position.
local originalTextColor={table.unpack(db.frameAnchors.damageDeal.style.textColor)}
local originalX=db.frameAnchors.damageDeal.x
shaaenFCTDB=db
db.uiFont='TESTFONT'
local glacier={accent={.34,.72,1},soft={.69,.87,1},window={.063,.08,.104},sidebar={.073,.101,.132},button={.116,.163,.206},hover={.20,.53,.82}}
mgr:SetUISkin(glacier)
local themed,labels=0,0
for _,widget in ipairs(all) do
 if widget.kind=='Button' and widget._frameSkinStripe then
  themed=themed+1
  assert(math.abs(widget._frameSkinStripe.texture[1]-glacier.accent[1])<.001 or widget._frameSkinStripe.texture[1]==.29)
 end
 if widget.kind=='FontString' and widget.text=='FRAME STYLES  /  CHOOSE A CHANNEL' then
  assert(widget.font[1]=='Interface\\AddOns\\custom.ttf')
  labels=labels+1
 end
end
assert(themed>=25,'FRAME controls not themed')
assert(labels==1,'FRAME headings not themed')
assert(db.frameAnchors.damageDeal.x==originalX)
assert(db.frameAnchors.damageDeal.style.textColor[1]==originalTextColor[1])
assert(frame._label.rgb[1]==originalTextColor[1],'UI preset affected combat-number label')
local emerald={accent={.33,.87,.62},soft={.68,1,.84},window={.057,.08,.073},sidebar={.070,.103,.092},button={.112,.160,.139},hover={.17,.64,.39}}
mgr:SetUISkin(emerald)
local sawSelected=false
for _,widget in ipairs(all) do
 if widget._frameSkinStripe and widget._frameSkinStripe.texture and
    math.abs(widget._frameSkinStripe.texture[1]-emerald.accent[1])<.001 then
  sawSelected=true;break
 end
end
assert(sawSelected,'changing Settings Style palette did not recolor FRAME controls')
assert(frame._label.rgb[1]==originalTextColor[1],'theme change recolored gameplay')
local function click(label)
 for _,widget in ipairs(all) do
  if widget.kind=='Button' and widget.scripts and widget.scripts.OnClick then
   for _,child in ipairs(all) do
    if child.kind=='FontString' and child.parent==widget and child.text==label then
     widget.scripts.OnClick(widget)
     return true
    end
   end
  end
 end
 return false
end
assert(click('GLOBAL'),'GLOBAL tab missing')
assert(click('CHOOSE SOURCE'),'GLOBAL source dropdown missing')
assert(click('HEALING RECEIVED FRAME'),'GLOBAL source popup could not select a frame')
assert(mgr:SelectedId()=='healingReceived','GLOBAL dropdown did not change source')
assert(click('COPY SELECTED STYLE TO ALL'),'copy all missing')
assert(db.frameAnchors.extra.style.width==db.frameAnchors.ability.style.width)
assert(click('PREVIEW ALL FRAMES'),'preview all missing')
assert(click('RESET ALL FRAME STYLES'),'reset all missing')
assert(db.frameAnchors.extra.style.fontSize==nil)
assert(click('LOCK ALL FRAMES'))
assert(db.frameAnchors.damageDeal.locked)
assert(click('UNLOCK ALL FRAMES'))
assert(not db.frameAnchors.damageDeal.locked)
assert(click('STYLE'))
assert(mgr._refreshStyleOptions)
-- Test our original custom color picker through its actual FRAME > STYLE button.
-- HEX and RGB inputs must update the saved channel immediately, while Cancel
-- restores the previous value even when a live preview has been shown.
mgr:Select('damageDeal')
local pickerButton
for _,widget in ipairs(all) do
 if widget.kind=='Button' and widget.point and widget.point[4]==689
    and widget.point[5]==-385 and widget.scripts.OnClick then
  pickerButton=widget;break
 end
end
assert(pickerButton,'normal damage RGB picker button missing')
local previousNormal={table.unpack(db.frameAnchors.damageDeal.style.normalDamageColor)}
pickerButton.scripts.OnClick(pickerButton)
local picker=assert(mgr._frameColorPicker,'custom picker popup was not created')
assert(picker:IsShown() and picker._controls.hex,'popup must open with a HEX input')
assert(#picker._controls.rgb==3 and #picker._controls.tiles>=200,
       'Ellesmere-like picker must have RGB boxes and an interactive saturation square')
local hexBox=picker._controls.hex
hexBox:SetText('#2A6ABC')
hexBox.scripts.OnEnterPressed(hexBox)
local newNormal=db.frameAnchors.damageDeal.style.normalDamageColor
assert(math.abs(newNormal[1]-42/255)<.0001 and
       math.abs(newNormal[2]-106/255)<.0001 and
       math.abs(newNormal[3]-188/255)<.0001,'HEX did not update live color')
assert(mgr.FrameColorToHex(newNormal)=='#2A6ABC' or mgr.FrameColorToHex(newNormal)=='#2A6ABC')
local function popupAction(text)
 for _,w in ipairs(all) do
  if w.kind=='Button' and w.parent==picker and w.scripts.OnClick then
   for _,c in ipairs(all) do
    if c.kind=='FontString' and c.parent==w and c.text==text then
     w.scripts.OnClick(w);return true
    end
   end
  end
 end
 return false
end
assert(popupAction('CANCEL'),'Cancel button absent')
assert(not picker:IsShown())
assert(math.abs(db.frameAnchors.damageDeal.style.normalDamageColor[1]-previousNormal[1])<.0001,
       'Cancel must restore old color')
pickerButton.scripts.OnClick(pickerButton)
hexBox:SetText('#FF00AA')
hexBox.scripts.OnEnterPressed(hexBox)
assert(popupAction('APPLY COLOR'),'Apply Color button absent')
assert(db.frameAnchors.damageDeal.style.normalDamageColor[1]==1
       and db.frameAnchors.damageDeal.style.normalDamageColor[2]==0,
       'Apply did not save the new normal color')
pickerButton.scripts.OnClick(pickerButton)
assert(picker._controls.chips[1].button.shown==true,'recent color chip not populated')
picker._controls.rgb[1]:SetText('63')
picker._controls.rgb[2]:SetText('127')
picker._controls.rgb[3]:SetText('191')
picker._controls.rgb[3].scripts.OnEnterPressed(picker._controls.rgb[3])
assert(math.abs(db.frameAnchors.damageDeal.style.normalDamageColor[1]-63/255)<.0001,
       'RGB entry did not apply')
mgr:CloseFrameColorPicker(true)
assert(not picker:IsShown())
assert(db.frameAnchors.damageDeal.style.normalDamageColor[1]==1,
       'closed picker did not restore previous color')
-- Preserve a custom critical yellow; only the exact old default should migrate.
local customCritical={.91,.77,.31}
local legacy=db.frameAnchors.damageDeal.style.criticalDamageColor
legacy[1],legacy[2],legacy[3]=1,.86,.12
mgr:Configure(db)
assert(db.frameAnchors.damageDeal.style.criticalDamageColor[2]==1,
       'legacy crit yellow did not migrate to Blizzard yellow')
local current=db.frameAnchors.damageDeal.style.criticalDamageColor
current[1],current[2],current[3]=table.unpack(customCritical)
mgr:Configure(db)
assert(math.abs(db.frameAnchors.damageDeal.style.criticalDamageColor[2]-.77)<.001,
       'custom critical color was overwritten during migration')
-- Every FRAME dropdown uses the same standalone right-side arrow as Fonts.
local dropdownCount,previewButton,frameHeader=0,nil,nil
for _,widget in ipairs(all) do
 if widget._frameDropdownCaret then
  dropdownCount=dropdownCount+1
  assert(widget._frameDropdownCaret.kind=='Texture', 'dropdown arrow must be an image, not an old font glyph')
  assert(widget._frameDropdownCaret.point[1]=='RIGHT', 'caret not attached to right edge')
  assert(widget._frameDropdownCaret.w==18 and widget._frameDropdownCaret.h==13, 'incorrect chevron dimensions')
  assert(rawget(widget._frameDropdownCaret,'text')==nil, 'old arrow glyph still rendered')
 end
 if widget.kind=='FontString' and widget.text=='PREVIEW CURRENT' then previewButton=widget.parent end
 if widget.kind=='FontString' and widget.text=='Frame' then frameHeader=widget end
 assert(not(widget.kind=='FontString' and widget.text=='Border color'),
        'obsolete border color UI must not be shown for any frame')
end
assert(dropdownCount==2,'FRAME STYLE preset and GLOBAL source must both be dropdowns')
assert(previewButton and previewButton.w==232 and previewButton.h==30,
       'PREVIEW CURRENT needs a legible full-width 232x30 control at minimum size')
assert(mgr.RelayoutOptions,'FRAME must expose responsive geometry for every sub-tab')
mgr:RelayoutOptions(1000,900)
assert(previewButton.w>232,'PREVIEW CURRENT button did not grow with resized settings window')
assert(mgr._relayoutStyleOptions and mgr._relayoutGlobalOptions,
       'FRAME STYLE/GLOBAL did not register responsive layouts')
local largePreviewWidth=previewButton.w
mgr:Select('damageReceived')
local receivedExample=false
for _,w in ipairs(all) do
 if w.kind=='FontString' and w.text=='-2,350 HP' then receivedExample=true end
end
assert(receivedExample, 'Damage Received preview should show its minus sign')
mgr:Select('healingReceived')
local healingExample=false
for _,w in ipairs(all) do
 if w.kind=='FontString' and w.text=='+5,678' then healingExample=true end
end
assert(healingExample,'Healing preview should show a plus sign')
mgr:RelayoutOptions(755,760)
assert(previewButton.w==232 and largePreviewWidth>previewButton.w,
       'Resizing to minimum should restore the fitted preview button')
mgr:Select('ability')
local abilityExample=false
for _,w in ipairs(all) do
 if w.kind=='FontString' and w.text=='OVERPOWER!' then abilityExample=true end
end
assert(abilityExample,'Ability preview must display a proc, not damage')
mgr:Select('extra')
local xpExample=false
for _,w in ipairs(all) do
 if w.kind=='FontString' and w.text=='+120 XP' then xpExample=true end
end
assert(xpExample,'Extra preview must display XP')
mgr:Select('damageDeal')
assert(frameHeader and frameHeader.point[5]==-134,
       'FRAME title must use Settings > General/Fonts header alignment')
mgr:Select('healingReceived')
assert(click('MOTION: GLOBAL'))
assert(click('POW'))
assert(db.frameAnchors.healingReceived.animationPreset=='pow', 'FRAME animation preset selection failed')
for _,widget in ipairs(all) do
 if widget.scripts and widget.scripts.OnUpdate then widget.scripts.OnUpdate(widget,1.20) end
end
assert(numeric.shown==false and criticalLine.shown==false,
 'conditional incoming damage lines must be recycled after animation')
-- Other frames must not gain the HP suffix.
assert(mgr:ShowText('healingReceived','+987',false))
local healNumber
for _,widget in ipairs(all) do
 if widget.kind=='FontString' and widget.text=='+987' then healNumber=widget end
end
assert(healNumber and healNumber.parent~=received, 'healing text should be unaffected')
-- Shared interface-theme controls must update immediately without touching
-- the independently configured combat-damage colors.
local glacier={accent={.34,.72,1},soft={.69,.87,1},window={.063,.080,.104},
 sidebar={.073,.101,.132},button={.116,.163,.206},hover={.20,.53,.82}}
local oldNormal=deal.style.normalDamageColor[1]
local oldCrit=deal.style.criticalDamageColor[2]
mgr:SetUISkin(glacier)
assert(mgr:GetUISkin()==glacier)
for _,widget in ipairs(all) do
 if widget._frameDropdownSkin then
  local info=widget._frameDropdownSkin
  assert(info.caret.texture and math.abs(info.caret.texture[1]-glacier.soft[1])<.001,
         'FRAME dropdown arrow does not follow interface accent')
  assert(info.popupBG.texture and math.abs(info.popupBG.texture[1]-glacier.sidebar[1])<.001,
         'FRAME dropdown popup does not follow interface sidebar palette')
 end
end
assert(deal.style.normalDamageColor[1]==oldNormal and
       deal.style.criticalDamageColor[2]==oldCrit,
       'UI preset must never recolor gameplay text')
-- Old Core/PROFILE arrows must be retired and replaced by one graphic chevron.
local sample=CreateFrame('Button',nil,UIParent)
sample._text=sample:CreateFontString(nil,'OVERLAY','GameFontNormal')
sample._text:SetFont('Fonts\\ARIALN.TTF',12,'OUTLINE')
sample._text:SetText('PRESET')
local existing=sample:CreateFontString(nil,'OVERLAY','GameFontNormal')
existing:SetFont('Fonts\\ARIALN.TTF',12,'OUTLINE')
existing:SetText('▼')
local samplePopup=CreateFrame('Frame',nil,UIParent)
local newArrow=mgr:StyleDropdown(sample,samplePopup,existing)
assert(newArrow~=existing and newArrow.kind=='Texture')
assert(sample._frameDropdownCaret==newArrow)
assert(existing.text=='' and existing.shown==false, 'obsolete text caret still visible')
assert(mgr:StyleDropdown(sample,samplePopup)==newArrow, 'repeated styling created a duplicate chevron')
assert(sample._frameDropdownSkin.popupBG.texture[1]==glacier.sidebar[1])
-- The standalone color picker is skinned and offers the five theme accent
-- swatches while still allowing completely custom RGB/HEX combat colors.
local changed
mgr:OpenFrameColorPicker({.3,.4,.5},function(value) changed=value end)
local themedPicker=assert(mgr._frameColorPicker)
assert(themedPicker._controls.presetChips and #themedPicker._controls.presetChips==5)
assert(themedPicker.base._color.texture and
       math.abs(themedPicker.base._color.texture[1]-glacier.window[1])<.001,
       'color picker window must use active theme background')
themedPicker._controls.presetChips[2].button.scripts.OnClick()
assert(changed and math.abs(changed[1]-.34)<.001 and math.abs(changed[2]-.72)<.001,
       'theme accent swatch did not apply its new RGB color')
mgr:CloseFrameColorPicker(true)
assert(changed and math.abs(changed[1]-.3)<.001,
       'closing themed picker must cancel unconfirmed color selection')
local emerald={accent={.33,.87,.62},soft={.68,1,.84},window={.057,.080,.073},
 sidebar={.070,.103,.092},button={.112,.160,.139},hover={.17,.64,.39}}
mgr:SetUISkin(emerald)
assert(math.abs(sample._frameDropdownCaret.texture[1]-.68)<.001,
       'switching Settings > Style did not refresh existing dropdown caret')
assert(math.abs(sample._frameDropdownSkin.popupBG.texture[1]-.070)<.001,
       'switching Settings > Style did not refresh existing popup')
assert(math.abs(themedPicker.base._color.texture[1]-.057)<.001,
       'switching Settings > Style did not refresh picker chrome')

-- FRAME > ANCHORS uses the same graphic switches as General, with a
-- white knob and the live theme accent. A second click restores the state.
assert(guideButton._frameToggleSkin and guideButton._frameToggleSkin.track)
assert(guideButton._frameToggleSkin.trackBG.texture[1]==emerald.accent[1])
local anchorSwitch
for _,w in ipairs(all) do
 if w.kind=='Button' and rawget(w,'label') and rawget(w,'_frameToggleSkin')
    and w.label.text=='OFF' then anchorSwitch=w;break end
end
assert(anchorSwitch and anchorSwitch._frameToggleSkin,
       'ANCHORS enable/disable switches must have real slider chrome')
-- EXTRA STYLE provides independent XP, Money, Reputation and Combat state switches.
frameSubtab('STYLE')
mgr:Select('extra')
local extraStyle=db.frameAnchors.extra.style
assert(extraStyle.viewXPText==true and extraStyle.viewMoneyText==true
       and extraStyle.viewReputationText==true and extraStyle.viewCombatText==true,
       'existing installations must enable all EXTRA sources by default')
assert(scroll.range()>=95,'Extra toggles must be reachable in the scroll area')
local found={}
for _,w in ipairs(all) do
 if w.kind=='Button' and rawget(w,'_frameToggleSkin') and rawget(w,'_text') then
  for _,key in ipairs({'VIEW XP TEXT','VIEW MONEY TEXT','VIEW REPUTATION TEXT','VIEW COMBAT STATE','Font outline'}) do
   if w._text.text==key then found[key]=w end
  end
 end
end
assert(found['VIEW XP TEXT'] and found['VIEW MONEY TEXT'] and found['VIEW REPUTATION TEXT'] and found['VIEW COMBAT STATE'] and found['Font outline'],
       'EXTRA toggle rows missing')
local combatButton=found['VIEW COMBAT STATE']
assert(combatButton._frameToggleSkin.state.text=='ON' and combatButton.shown)
combatButton.scripts.OnClick(combatButton)
assert(extraStyle.viewCombatText==false and combatButton._frameToggleSkin.state.text=='OFF')
combatButton.scripts.OnClick(combatButton)
assert(extraStyle.viewCombatText==true and combatButton._frameToggleSkin.state.text=='ON')
local shadowButton
for _,w in ipairs(all) do
 if w.kind=='Button' and rawget(w,'_frameToggleSkin') and rawget(w,'_text')
    and w._text.text=='Font shadow' then shadowButton=w;break end
end
assert(shadowButton and shadowButton._frameToggleSkin and
       shadowButton._frameToggleSkin.state.text=='OFF',
       'shadow must be an ON/OFF slider in the selected FRAME style')
shadowButton.scripts.OnClick(shadowButton)
assert(extraStyle.fontShadow==true and shadowButton._frameToggleSkin.state.text=='ON'
       and db.frameAnchors.ability.style.fontShadow==false,
       'shadow switch must update only the selected FRAME')
shadowButton.scripts.OnClick(shadowButton)
assert(extraStyle.fontShadow==false and shadowButton._frameToggleSkin.state.text=='OFF')
local fontOpacitySlider,fontSizeSlider
for _,w in ipairs(all) do
 if w.kind=='Slider' and w.parent and w.parent.parent==scroll.canvas
    and w.minValue==30 and w.maxValue==100 and w.valueStep==1 then
  fontOpacitySlider=w
 elseif w.kind=='Slider' and w.parent and w.parent.parent==scroll.canvas
    and w.minValue==18 and w.maxValue==100 then
  fontSizeSlider=w
 end
end
assert(fontOpacitySlider and fontSizeSlider,'font opacity/size sliders missing in FRAME style')
fontOpacitySlider:SetValue(30)
fontSizeSlider:SetValue(100)
assert(extraStyle.fontOpacity==.30 and extraStyle.fontTextSize==100,
       'font opacity and size should persist exact bounds')
mgr:Select('ability')
assert(db.frameAnchors.ability.style.fontOpacity==1 and
       db.frameAnchors.ability.style.fontTextSize~=100,
       'font sliders must be independent per frame')
mgr:Select('extra')
assert(fontOpacitySlider.value==30 and fontSizeSlider.value==100,
       'selected frame slider values must refresh on tab switch')
local frameOutlineButton=found['Font outline']
-- Previous tests disabled EXTRA's outline. UI switch must display the active
-- state and change only this channel, not the global Fonts checkbox.
assert(frameOutlineButton._frameToggleSkin.state.text=='OFF')
frameOutlineButton.scripts.OnClick(frameOutlineButton)
assert(extraStyle.fontOutline==true and frameOutlineButton._frameToggleSkin.state.text=='ON')
assert(db.outline==false and db.frameAnchors.ability.style.fontOutline==nil,
       'EXTRA outline button should not change global or other frame settings')
frameOutlineButton.scripts.OnClick(frameOutlineButton)
assert(extraStyle.fontOutline==false and frameOutlineButton._frameToggleSkin.state.text=='OFF')
local xp=found['VIEW XP TEXT']
assert(xp._frameToggleSkin.state.text=='ON' and xp.shown,
       'EXTRA XP switch ON presentation missing')
xp.scripts.OnClick(xp)
assert(extraStyle.viewXPText==false and xp._frameToggleSkin.state.text=='OFF',
       'Extra XP toggle did not disable output independently')
assert(extraStyle.viewMoneyText==true and extraStyle.viewReputationText==true)
xp.scripts.OnClick(xp)
assert(extraStyle.viewXPText==true)
mgr:Select('damageDeal')
assert(xp.shown==false,'EXTRA-only switches leaked into another frame style')
print('PASS: secret-safe conditional incoming -amount HP, critical font, previews and EXTRA controls')
