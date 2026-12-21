ShaaenFCT v0.7.52 (WoW Forever release)
Settings > Appearance: select Modern, WoW Forever or Blizzard with preview cards.
Five accent colors continue to work independently. Click APPLY to change the
window look, and IN USE marks the active choice. The settings window closes
on entering combat by default; toggle this in Appearance to disable it.
The combat text system is never disabled by this option.

ShaaenFCT v0.7.50 local hidden-zero / next-swing hotfix (NO PUSH)
- Suppress protected phantom 0 on nameplates via Blizzard conditional string helpers.
- Keep whole Damage Received '-amount HP' line conditional, no orphaned affixes.
- Match Heroic Strike / Raptor Strike / Cleave / Maul double-hit parts (0.30s), preserving lone real hits.
- All Lua and mock regression tests are offline; real WoW Forever gameplay testing remains necessary.

ShaaenFCT v0.7.48 | Blizzard combat-log filter and FRAME typography fix (local, no push)
================================================================================
- Settings > General > CREATE / UPDATE ShaaenFCT COMBAT LOG FILTER now
  creates or updates a named filter in Blizzard's own Combat Log filter list.
- The button uses Blizzard_CombatLog_Filters.filters and the supported
  player/pet source flags; it includes melee/ranged damage + misses and
  the supported spell/periodic events. Repeated clicks update, not duplicate.
- The current Blizzard combat-log selection and all unrelated filters are
  preserved. Creation requires Blizzard's Combat Log module to be available.
- Settings > FRAME (ANCHORS / STYLE / GLOBAL) uses the same interface font
  outline setting as Settings > General/Fonts. Turning the global Outline
  switch on or off refreshes the settings text immediately.
- These are UI/filter settings only; protected combat events are not decoded.
- Tested with Lua syntax and mocked Blizzard filter/FRAME outline checks.
  Verify the new filter in Blizzard's Combat Log settings in WoW Forever.

ShaaenFCT v0.7.48 | LIVE normal & critical FRAME preview (LOCAL, NO PUSH)

- Settings > FRAME > STYLE: every channel has two always-visible LIVE font
  previews (NORMAL and CRITICAL), each using the configured font face, outline,
  font size and critical scale from Settings > Fonts.
- The preview window resizes horizontally and vertically with the addon;
  numbers and spell/XP samples are fitted separately to prevent clipping.
- Changing Settings > Fonts refreshes the FRAME examples automatically while
  the page is open. Normal and critical examples use their channel colors.
- Animated samples follow the channel animation preset in a small local area.
  PREVIEW CURRENT also emits one safe normal and one critical example at the
  selected anchor. No protected combat events are used for these samples.
- In-game combat typography and saved font settings are unchanged.
- All changes remain local. No GitHub push, tag or release.

ShaaenFCT v0.7.48 | Responsive settings and FRAME preview (LOCAL, NO PUSH)

- Window resizing now reflows controls throughout Settings, Animation,
  FRAME (ANCHORS, STYLE and GLOBAL), and PROFILE. The existing Settings tabs
  and animation selectors stay on one row and use available horizontal space.
- FRAME > STYLE: PREVIEW CURRENT is now a readable, full-width 232x30 button
  at the 755x760 minimum, expanding as the settings window grows.
  The preview area also expands and shrinks with the window; sample text
  fits the preview without modifying the actual combat font size.
- Frame examples: Damage Deal shows normal and critical colors, Healing shows
  +5,678, Damage Received shows -2,350 HP, Ability shows OVERPOWER!, Extra shows
  +120 XP. These are local preview samples, not protected combat amounts.
- PROFILE share text scroll area grows in taller windows. The option-row and
  dropdown widths follow the available width and return to minimum size.
- No remote changes: no push, tag, or GitHub release. Test in WoW Forever.

ShaaenFCT v0.7.48 | Unified themed color pickers and dropdowns (NO PUSH)

Settings > Style selects the theme shared by FRAME, General, Animation,
Fonts, Profile dropdowns and the custom FRAME color picker. All selectors
have right-aligned arrows, themed popup lists and selected-row highlights.
The color picker also has Ember/Glacier/Emerald/Amethyst/Graphite accent
swatches, alongside the HSV area, HEX/RGB entry and Apply/Cancel controls.
Combat text colors remain independent and are not recolored by UI themes.
WoW Forever in-game testing is still required. No push or tag was made.

ShaaenFCT v0.7.48 | Custom FRAME color picker and interface fixes (local, no push)

- Settings > FRAME > STYLE: the RGB button opens an independent color picker
  with an HSV saturation/brightness square, hue strip, previous/new swatches,
  HEX and RGB entry, five recent choices, Apply and Cancel. The existing
  presets remain available, and each channel keeps its selected text color.
- Damage Deal normal and critical colors have independent pickers. Critical
  damage now defaults to Blizzard-style bright yellow (#FFFF00). Old untouched
  critical-yellow defaults migrate; saved custom critical colors are kept.
- Help: removed the My Guild / Beta Testers (Cyradis) line. The other sections
  remain unchanged.
- Profile: title and subtitle now use the same section-header style as
  Animation, Help and About; Save & Share features remain available.
- Colors are ordinary settings. Protected combat amounts are never examined.
- All changes remain local: no GitHub push, tag or release.

ShaaenFCT v0.7.48 | FRAME dropdown/style cleanup (local, no push)

- Overkill animation selector has a right-aligned dropdown arrow like Fonts.
- General toggle reads: Add Combat Log Filter "ShaaenFCT".
- FRAME has consistent Settings header, theme and two caret dropdowns:
  STYLE > Animation Preset and GLOBAL > Choose Source.
- FRAME > STYLE no longer offers Border color. Editor guide borders use
  channel default colors; old profile border colors are ignored on import.
- Historical: PREVIEW CURRENT was once reduced from 139x33 to 83x20.
  The current responsive implementation uses at least 232x30.
- Previous FRAME routing, damage colors and profiles are unchanged.

ShaaenFCT v0.7.48 | PROFILE / Overkill changes (local, no push)
=================================================================
- PROFILE NAME now shows the current profile (last saved or loaded); CURRENT
  PROFILE displays its identity. Imports do not automatically activate it.
- SELECTED PROFILE now offers a scrollable dropdown instead of Previous/Next.
- Settings > General > Overkill: select Arc, Popup, Float, Bounce or POW.
  The legacy duration/shake sliders are gone, and the preset uses the
  corresponding Animation style parameters for nameplate final-hit text.
- Saved, exported and imported profiles include the selected Overkill preset.
- New changes are local only; no GitHub push, tag or release.

shaaenFCT 0.7.47 | WoW Forever (Interface 16001)
===================================

UNPUBLISHED LOCAL CHANGES (5 SEPARATE COMMITS, NO TAG OR PUSH)
==============================================================
- All switch rows now use matching, interface-font-aware ON/OFF typography.
- New VersionNotifier.lua warns about a newer addon version learned from
  another player via WoW addon messages, then offers the GitHub Releases
  URL (https://github.com/NLshaen/ShaaenFCT/releases/latest).
  IMPORTANT: WoW does not provide addons with direct HTTP requests. Peer
  announcements do NOT independently verify that GitHub published a release.
  Use /sfct versiontest for a demo popup, or /sfct versioncheck to re-check
  known peer versions and announce your installed build.
- Animation > POW is a fifth tab with Blizzard-native-inspired critical
  text: 1x -> 2x over about 0.05s, then back to 1x by ~0.20s. Total scroll
  duration is 1.90s and fading starts near 1.30s. POW uses directional
  travel, initial height and independent normal/crit offsets. All timings,
  travel, fade and scale values are adjustable. Existing customized POW
  presets are preserved when possible; older untouched defaults migrate.
  POW has HORIZONTAL (LEFT / RIGHT / ALTERNATE / RANDOM) and VERTICAL
  (UP / DOWN / ALTERNATE / RANDOM) dropdowns, like Arc/Popup/Float/Bounce.
  Side travel and vertical travel sliders set how far each direction moves.
- Settings > General > Blizzard FCT replaces Blizzard / Native damage.
- While Blizzard FCT is OFF, supported native floating-combat-text CVars
  are set to 0, including available experience-text aliases. The original
  values are saved and restored when selecting Blizzard FCT again.
  WoW Forever may still draw some XP notices as world text without any
  supported CVar; these cannot be guaranteed hidden via addon CVars.
  Unrelated XP bar CVars are never modified.
- The addon version stays 0.7.47. No GitHub tag/release/push was created.

LOCAL FEATURE BRANCH 0.7.47  (not pushed to GitHub)
- Settings > General: clickable on/off switches for addon, Coverage,
  Blizzard, All, Combat Log, own-pet target tracking and Overkill. Combat
  sources are mutually exclusive; turning off a selected source switches to
  another source rather than leaving an invalid mode.
- Combat Log OFF disables protected log credit matching, not the game's own
  Combat Log window or Coverage's best-effort solo victim event routing.
- Overkill duration is labelled Overkill; intensity uses a 0-100% slider.
  Previously saved presets light/medium/strong migrate to 25/50/85%.
- Settings > Fonts: outline is an on/off switch. Font pickers use explicit
  right-hand dropdown arrows and retain searchable font lists.
- Decorative bullet/diamond selection marks and resize-grip dots removed.
- Animation: in-panel font preview uses the selected Settings color theme
  for its panel and labels (combat font colors remain white/yellow). Each
  Arc/Popup/Float/Bounce profile now has independent horizontal and vertical
  dropdowns with UP/DOWN/ALTERNATE/RANDOM options for vertical motion.
- About: guild Discord link is https://discord.gg/T6dYnaPsh; select link
  and copy with Ctrl+C. The link is displayed, not auto-opened.
- Coverage: incoming green player heals render +[amount] HP using separate
  prefix and suffix FontStrings around the unmodified amount. This keeps
  WoW Forever secret combat numbers safe. XP stays violet.
- Six feature commits plus a pet tracking correction and release metadata.
  Built from the locally committed animation preview on top of v0.7.45.

HISTORICAL NOTES FROM 0.7.46 | Previous versions
===================================

ANIMATION LIVE FONT PREVIEW (0.7.46)
- The Animation tab now has an integrated dark preview panel directly above
  RESET THIS STYLE and PREVIEW STYLE. It shows normal white and critical yellow
  damage values using the active fonts, font outline and critical size ratio.
- The preview animates in the current Arc / Popup / Float / Bounce style using
  the same motionAt/fadeAt code as actual in-game combat numbers. It refreshes
  when animation style, direction, profile sliders or fonts are updated.
- Trajectory travel and large font sizes are scaled to fit the small preview.
  PREVIEW STYLE still shows the full-size animation in the game world.
- The Animation layout is compacted so the eight Popup sliders remain above
  the bottom action bar. No combat attribution or damage logic was changed.
- Local test build only; not pushed to GitHub.

HISTORICAL VERSION NOTES (0.7.40 and earlier)
The sections below describe previous versions, including the removed Smart mode.
Current versions offer COVERAGE, BLIZZARD PLAYER and ALL.

NAMEPLATE DISPLAY EXPERIMENT (0.7.40, based on stable 0.7.29)
- Inspired by the separation of event presentation and animation frames in
  Mik's Scrolling Battle Text (VadimTofan/MiksScrollingBattleText). This is
  original ShaaenFCT implementation; no MSBT source code is included.
- Create an independent HIGH-level anchor frame for each visible nameplate.
  Text is parented to that frame, not Blizzard's nameplate, so its alpha and
  clipping do not hide the combat numbers. The anchor follows the nameplate
  automatically and does not need protected screen coordinates.
- When Blizzard removes/reuses a plate, stop following that plate. Existing
  hits continue only if a readable last position was cached.
- The v0.7.29 event filtering, Smart mode, pet matching, critical hits,
  healing, four animations, and Final Hit settings are unchanged.
- Commands: /sfct plate on, /sfct plate off, /sfct plate preview,
  /sfct plate status, /sfct status. Default: plate on.
- This is a local test build; not a GitHub Release.

INSTALLATION
1. Extract shaaenFCT into Interface/AddOns/.
2. Make sure ShaaenFCT contains ShaaenFCT.toc and Core.lua.
3. In game, type /reload and /sfct.

TYPOGRAPHY COMPATIBILITY FIX (0.7.29)
- Initialize normal and critical preview FontStrings with GameFontNormal,
  and apply their selected fonts before calling SetText().
- Prevent Fonts/Typography panel construction from failing on WoW Forever
  with FontString:SetText(): Font not set.
- Preserves normal/critical font selection, Settings, Overkill and all
  existing damage and animation functionality.

SETTINGS UI REFRESH (0.7.28)
- A smooth hover highlight now animates when the pointer enters or leaves
  sidebar entries, Settings sub-tabs and standard addon option buttons.
- The top bar originally had WINDOW SCALE (70-130%, default 100%) and
  OPACITY (0-100%, default 100%). Both persist in shaaenFCTDB.
- WARNING: 0% opacity hides the window. Type /sfct ui reset (or
  /sfct windowreset) to restore both sliders to 100% without reloading.
- Former GENERAL sidebar entry is now SETTINGS with three sub-tabs:
    GENERAL: Addon status (Enable ON/OFF), Smart/Native/All modes,
             pet target filtering, final-hit duration and shake intensity.
    STYLE: Presets Ember Orange, Glacier Blue, Emerald, Amethyst, Graphite.
           Style colors apply to addon settings, not floating combat text.
    FONTS: Normal, critical and settings fonts, including custom fonts.
- Animation, Help and About remain accessible from the left sidebar.
- Existing combat, font and Overkill settings are preserved after upgrade.

BLOCKED DAMAGE AMOUNTS (0.7.27)
- BLOCK/BLOCKED events now display the amount supplied by UNIT_COMBAT,
  when positive or protected, with an accompanying gray BLOCKED status.
- A BLOCK event without a positive readable amount displays only BLOCK.
- WOUND/DAMAGE events with a BLOCK/BLOCKED descriptor show numeric damage
  with the BLOCKED label instead of losing the modifier.
- Protected amounts pass untouched to SetText; no concatenation/arithmetic.
- Numeric amounts on a BLOCK action are not treated as landed damage for
  Overkill, because the client may report the PREVENTED damage there.
- In Smart mode the filtered Combat Log must include blocked attacks.

GLANCING BLOWS (0.7.26)
- Detects the UNIT_COMBAT descriptor GLANCING on actual damage (WOUND/DAMAGE).
- Renders the real damage amount on the enemy nameplate in light gray, with
  a small GLANCING label that follows it through Arc/Popup/Float/Bounce.
- Protected WoW Forever damage values are never converted to strings.
- The damage still participates in Smart matching and can count for final hits.
- Glancing labels are hidden/recycled with their damage, including on kills.
- Smart filtering still depends on the combat log's My Actions filter; the
  UNIT_COMBAT descriptor itself does not identify the attacker.

INCOMING HEALS (0.7.25)
- UNIT_COMBAT healing received by the player is shown in green using the
  active FCT animation (Arc, Popup, Float or Bounce), including critical heals.
- The text is anchored to the visible player nameplate (if available),
  otherwise the ElvUI player unit frame or the Blizzard PlayerFrame.
  Without a visible player frame it uses a position near the on-screen player.
- Incoming heals from OTHER players count if you receive them. Healing of
  pets, party members or other targets is NOT shown.
- Heals are independent of Smart damage-log matching and never count as
  damage/last hits or cause Overkill. Active in Smart and All modes.
- Native mode remains Blizzard-managed to avoid duplicating its own healing text.
- PARRY is off-white; BLOCK is gray. MISS and DODGE retain their colors.

HISTORICAL SMART DAMAGE FILTER (REMOVED IN 0.7.42)
- Open the Blizzard Combat Log and choose the "My Actions" filter.
- Use /sfct source coverage (previously /sfct source smart) (default on new installs).
- Smart matches filtered log messages to UNIT_COMBAT nameplate events by
  timing, ONLY for your selected enemy or your own pet's current target.
- MISS, DODGE, PARRY and BLOCK notices use the normal nameplate animation styles.
  In Smart, the combat-log filter must include missed/parried/blocked attacks.
- Other players' pet attacks are not inferred as yours by pet-target proximity:
  unpaired UNIT_COMBAT hits are now DISCARDED, even in solo play.
- Matching is still approximate on WoW Forever: UNIT_COMBAT does not identify
  the attacker, and secret combat messages cannot always be source-verified.
  Simultaneous attacks on the SAME target may still be indistinguishable.
- All Damage mode explicitly displays everyone, including other players/pets.
  Select Smart to filter, and set the Combat Log to My Actions (include Pet).
- The combat damage amount may be a protected value on WoW Forever.
  Such amounts are sent directly to FontString:SetText without any math,
  string conversion, or comparison. The actual excess "overkill" damage
  is not exposed by the available API.

FINAL HIT / OVERKILL NUMBERS
- A matching personal killing blow displays the most recent matched damage
  amount in its OWN Frame + FontString, visually anchored to the TOP of the
  killed enemy's NAMEPLATE. It is not anchored to Blizzard's TargetFrame,
  ElvUF_Target, unit_target, or the center of the game screen.
- While the nameplate is visible the frame follows it; after removal or
  recycling, the frame freezes at the last known nameplate position and fades.
- Normal damage continues rendering directly on nameplates (0.7.14 behavior).
- No fake values: the displayed amount is the last Smart-matched personal hit,
  NOT the actual excess overkill, which WoW Forever does not expose via
  UNIT_COMBAT. Some deaths yield no usable damage amount.
- If the client does not supply a usable plate position after its removal,
  the final-hit effect is skipped instead of jumping to the screen center.
- Preview: target an enemy with a visible nameplate and type /sfct overkilltest.
- Duration is adjustable under General; custom fonts are supported.

ANIMATION STYLES / DIRECTIONS / PIXEL OFFSETS (0.7.9)
- Open /sfct > Animation and choose one of four right-panel tabs:
    ARC    Curved upward trajectory, direction, rise, curve and fade.
    POPUP  Text grows, holds its peak size, then settles and fades.
    FLOAT  Smooth upward travel, with lateral drift and oscillating sway.
    BOUNCE Spring-like rise and damped size pulses.
- Changing the tab selects the active style for new combat hits.
- Every style has its own independent saved settings and a Reset This Style button.
- Every animation style includes LEFT, RIGHT, ALTERNATE, and RANDOM direction:
    LEFT       movement towards the left
    RIGHT      movement towards the right
    ALTERNATE  each successive hit swaps sides
    RANDOM     each new hit independently picks a side
- Popup and Bounce have an additional Side travel slider (pixels) so their
  horizontal direction is visible. Float reverses its drift and sway.
- Direction values are independent of Normal/Critical offset X/Y fields.
- Saved 0.7.8 settings are preserved; new direction settings start at Alternate.
- Each style now has FOUR additional signed pixel offsets in the right-hand panel:
    Normal Damage:  Offset X / Offset Y
    Critical Damage: Offset X / Offset Y
  Both are separately configurable for Arc, Popup, Float, and Bounce.
- Offsets range from -250 to +250 px, with 1 px steps and editable numeric fields.
  X negative moves left, positive moves right. Y negative moves down,
  positive moves up. All offsets default to 0 for existing installations.
- Offsets apply during motion, after the nameplate disappears, and in previews.
  Final-hit animations preserve the relevant offset and do not apply it twice.
- Preview Style launches sample numbers; values are not real combat damage.
- Existing 0.7.6 Arc values and the Smart source setting are preserved.
- Final-hit numbers now use their own dedicated overlay Frame anchored to
  the enemy nameplate, independently of the regular damage style.

ENGLISH SETTINGS / SEARCHABLE TYPOGRAPHY / LIVE VERSIONS
- Five pages: General, Typography, Animation, Help, About (last).
- Header includes a small NL monogram, SHAAEN FCT, and FLOATING COMBAT TEXT.
- No Sleek Combat Text footer label.
- The addon version is read at runtime from the ## Version field in its TOC
  via C_AddOns.GetAddOnMetadata (legacy fallback when available).
- The game version comes from GetBuildInfo(); game family is determined from
  the live Interface version / WOW_PROJECT_ID, including WoW Forever.
- Compact graphite-and-copper styling inspired by modern WoW UI addons,
  with Arial Narrow as the default settings font. Normal damage and critical
  damage animations default to Arial (true Arial from SharedMedia when installed,
  otherwise the client's bundled Arial Narrow font).
- The options window can be enlarged using the lower-right orange grip.
  Minimum size: 755x760; maximum: 1100x940. Size and position are saved.
- About appears last in the sidebar; addon and detected WoW client name and
  patch version appear in orange at the bottom-left. SHAAEN and FCT are closer.
- Separate LibSharedMedia dropdowns for normal and critical fonts; a new
  third dropdown changes the settings UI font (without downloading fonts).
- Normal damage is white, critical damage is yellow; final-hit numbers
  use a gold accent and a longer floating animation.
- Your existing animation, font and Smart settings are preserved.

COMMANDS
/sfct                      Open or close settings
/sfct source coverage (previously /sfct source smart)         Filtered personal nameplate damage
/sfct pet on | off          Include own pet target for Smart matching
/sfct source player        Blizzard native personal damage
/sfct source all           All nameplate damage, including other players
/sfct on | /sfct off       Enable/disable addon
/sfct status               Brief diagnostic counters
/sfct finaltest            Preview 9999 on a visible target NAMEPLATE
/sfct overkilltest         Legacy alias for the same example

LIMITATIONS
- The Smart technique depends on "My Actions" being the active Blizzard
  Combat Log filter and is inherently approximate.
- PARTY_KILL may arrive when the nameplate and its GUID have vanished.
  Without a recent Smart-matched number there is no honest value to display.
- Additional fonts are provided only by installed LibSharedMedia providers.
- No commercial or third-party UI font assets are bundled.

TYPOGRAPHY FONT PICKER (0.7.11)
- Typography contains three searchable dropdowns: Normal Damage, Critical Damage,
  and Settings UI font. Lists refresh from LibSharedMedia when opened.
- Featured fonts: Numen, Ellesmere (mapped to the Expressway typeface), BigDam,
  plus matching registered options such as Inter Tight, Poppins, Russo One,
  Roboto Condensed, Gotham Narrow, Fira Sans Bold, and Expressway Bold.
- The first three featured names stay visible and are marked NOT INSTALLED
  when unavailable. You cannot accidentally select an unavailable font.
- LibSharedMedia registrations named Big Dam or BigDam are resolved as the
  same font. The picker also includes client-bundled Blizzard font options
  and every additional registered SharedMedia font.
- Two non-combat sample numbers preview the chosen normal and critical fonts.
- No third-party font files are bundled or redistributed with the addon.
  To use Numen, BigDam or Ellesmere/Expressway, install a font provider that
  registers the corresponding face with LibSharedMedia, then /reload.
- Existing saved font names remain selected; missing fonts fall back to
  Blizzard Friz Quadrata without errors.


0.7.11 HOTFIX - NAVIGATION / TYPOGRAPHY COMPATIBILITY
- Fixed missing Animation/Help content on clients where the new font-search EditBox lacks SetTextInsets or frame-level helpers.
- Typography initialization is guarded to prevent future font-picker errors from stopping other tab creation.
- Kept Typography featured fonts, filter search, font previews, four animation styles, independent X/Y positions and Smart filtering.
- No change to SavedVariables format.


0.7.11 - NL MINIMAP BUTTON / GAME OPTIONS INTEGRATION
- A native NL minimap launcher, built entirely with Blizzard textures and text (no external image/library required).
- Left-click opens the complete shaaenFCT settings. Right-click opens quick commands: Open, Smart, Blizzard, All damage, Enable/Disable, Status.
- Drag with the left mouse button to reposition the minimap icon; the angle is saved between logins.
- Tooltip includes the most useful slash commands.
- /sfct minimap show | hide | toggle | reset controls visibility and restores the default location.
- Game Menu > Options > AddOns > shaaenFCT exposes an addon information panel, buttons for full settings, mode shortcuts and minimap visibility.
- Modern Settings API used when available; fallback to InterfaceOptions_AddCategory on older clients.
- Integration.lua is independent of the combat/rendering engine to preserve Smart source and animations.
- All existing SavedVariables and UI tabs are preserved.


0.7.12 - UI / ABOUT / FONTS
- Addon version and WoW Forever version moved to the lower-left sidebar, read dynamically from .toc and GetBuildInfo().
- Typography subtitle and guidance corrected, including local-font installation details.
- Fonts/CustomFonts.lua is a user-editable font registry; put licensed .ttf/.otf files in Fonts/ then /reload.
- Libs/FontMedia.lua is a light, bundled, font-only adapter that delegates to the official LibSharedMedia-3.0 when installed and offers local fallback otherwise. It does not replace the full official LibSharedMedia library.
- NEW ABOUT sidebar tab: personal WoW guild description (Les No Life / NL), editable saved Discord invite URL.
- HELP is separate and contains only Quick Start + slash commands.
- Previous Smart filtering, animation profiles, minimap launcher and game options integration preserved.


0.7.13 - FINAL HIT / OVERKILL NAMEPLATE FIX
- Corrected PARTY_KILL payload: attackerGUID, victimGUID. Previous code used
  the attacker's GUID to find the enemy nameplate, often missing the kill.
- If the attacker GUID is readable, exclude other party members' killing blows,
  and prevent their UNIT_DIED/removal signals from triggering our own effect.
- Match UNIT_DIED to the victim's current or recently removed nameplate by GUID,
  retaining the last accepted damage value when PARTY_KILL isn't available.
- Detect readably dead mobs on nameplate removal as an additional fallback.
- Keep the number at the plate's last visible position when the plate is hidden
  before NAME_PLATE_UNIT_REMOVED arrives; the FX layer outlives the nameplate.
- Allow 0.60 seconds for delayed Smart damage attribution before finalizing.
- Protect against a cached number being displayed on an unrelated victim.
- The displayed value remains the last real UNIT_COMBAT amount accepted by the
  configured source (Smart or All), not the separately computed excess damage.
  Forever's exposed UNIT_COMBAT API has no overkill amount parameter, and raw
  CLEU damage events are unavailable to addons. If the client never sends the
  killing hit, shaaenFCT cannot reconstruct its exact number.
- Existing profiles, saved options, typography, minimap, and About UI unchanged.


0.7.14 - RESTORE REGULAR DAMAGE NUMBERS ON NAMEPLATES
- Fixed a Lua boolean error: `removed ~= nil` treated false as present,
  causing all normal combat numbers to be detached from their nameplates.
- Reverted the 0.7.13 change to ordinary damage number anchoring; regular
  nameplate hits now follow the tested 0.7.12 renderer and do not depend on
  screen-coordinate availability or a death-effect overlay.
- Retained corrected PARTY_KILL attacker/victim GUID handling and delayed
  final-hit effects from 0.7.13.
- Special detached rendering applies only after a killing blow has been
  scheduled and the hiding plate has a safely cached screen position.
- Settings and fonts are preserved; no SavedVariables reset needed.


0.7.15 - FINAL HITS ANCHORED TO TARGET UNIT FRAME
- Overkill/final-hit numbers now animate on the target unit frame
  (ElvUF_Target/ElvUI or Blizzard TargetFrame), never at the screen center.
- Incompatible/hidden/disappearing nameplates no longer change the target
  unit-frame anchor; no onscreen-position fallback is used for final hits.
- Ordinary damage continues to animate on enemy nameplates (0.7.14 fix).
- /sfct finaltest previews a 9999 final hit on the target unit frame.
- If no supported target unit frame exists, the addon skips the final FX
  instead of drawing it at the center. Check /sfct status for the count.
- The final-hit number is the last raw matched damage, not mathematically
  calculated overkill excess (not exposed by UNIT_COMBAT on Forever).


0.7.16 - FONT MEDIA FIX
- Corrected lexical declaration order for the internal fonts registry to
  prevent pairs(nil) when the official LibSharedMedia-3.0 bridge is used.

0.7.17 - FINAL HIT IN A DEDICATED NAMEPLATE FRAME
- Replaced the 0.7.15 target unit-frame anchor with a separate Frame holding
  the final-hit number. It attaches to the dying enemy's nameplate TOP.
- On nameplate removal/hide, freeze at the last cached plate position to keep
  the final-hit animation visible without following recycled nameplates.
- When the location cannot be determined, skip the effect (no screen center).
- Final numbers do not interfere with the normal nameplate damage renderer;
  active regular hits are hidden only after the dedicated final FX appears.
- The preview command /sfct overkilltest requires a visible target nameplate.
- Retains all fonts and the FontMedia.lua pairs(nil) fix from 0.7.16.


0.7.18 - DECAYING SHAKE FOR OVERKILL
- Added a short 0.42-second horizontal/vertical shake to the separate final-hit
  frame: strong on impact, smoothly easing to zero.
- Ordinary hits and the nameplate itself are not shaken or repositioned.
- Shake works while the nameplate is visible and after it disappears, using
  the last known position; no return to the center or to the target unit frame.
- Existing rise/fade timing, custom fonts, and user settings are preserved.
- Preview the effect on an enemy nameplate with /sfct overkilltest.


0.7.19 - SOFTER 1-SECOND OVERKILL SHAKE + GENERAL INTENSITY PRESETS
- Final-hit shake now eases out over 1 second, with gentler sine-wave
  motion (default MEDIUM: 5px horizontal / 2.5px vertical at peak).
- GENERAL now offers three saved settings: LÉGER / MOYEN / FORT,
  corresponding to 2.5/1.25, 5/2.5, and 8/4 pixel peak offsets.
- Shake intensity changes apply immediately to active and future final hits.
- Overkill numbers still appear on a separate frame above their nameplate,
  including freeze-on-death. Regular damage behavior and font settings
  are unchanged.
- Duration is 1 second, or shorter only if the user explicitly sets the
  final-hit lifetime below 1 second.
- Preview with /sfct overkilltest on a visible enemy nameplate.


0.7.21 — Responsive settings + footer actions
- Tab controls and typographic panels now expand as the settings window widens.
- General rows, typography font lists, animation sliders/tabs, and About fields adapt horizontally.
- Added bottom-right RELOAD UI and CLOSE buttons, in that order, anchored above the resize grip.
- The minimum settings height is 760 to reserve a non-overlapping footer.


0.7.22 - PET DAMAGE (WORLD OF WARCRAFT FOREVER)
- Smart matching includes pet hits when the Combat Log's My Actions filter
  includes Pet (enable the Pet category in the in-game log settings).
- NEW: a SOLO-only pet-target assist for otherwise unmatched UNIT_COMBAT
  hits. Enable/disable in General, next to Open Combat Log (default ON), or
  with /sfct pet on and /sfct pet off. A brief delay avoids double display
  when the proper log credit arrives. Pet hits retain your existing fonts,
  animations and enemy-nameplate placement.
- In a party/raid, solo pet-target assist is suppressed to avoid treating
  group members' hits as pet hits. Pet damage then depends on the My Actions
  combat-log Pet setting. /sfct status shows assist and candidate counters.
- IMPORTANT CLIENT LIMIT: Forever's UNIT_COMBAT does not identify the attacker.
  In solo play, unrelated hits that land on the pet's target may also appear,
  and spells from guardians without a controllable `pet` token cannot be
  identified with certainty. The addon does not claim precise pet ownership.
- Retains independent overkill nameplate frames, smooth shake, responsive UI,
  typography and the Reload UI / Close buttons from 0.7.21.

0.7.23 - MISS / DODGE + STRICTER PERSONAL / PET MATCHING
- Show MISS and DODGE over nameplates, using the same animation profile as
  regular damage, with muted grey / soft amber text respectively.
- In Smart mode, these notices require a matching filtered combat log event.
  Include misses and own-pet actions in the in-game My Actions filter.
- No numeric amount is synthesized for a miss or dodge; neither may trigger a
  killing-blow number.
- Removed the v0.7.22 SOLO pet-target damage guess (the main cause of displaying
  unrelated players' pet damage on the same target).
- Smart now only considers hits on the player's target or the player's OWN
  pet target, and unmatched unit hits are ignored. Pet target inclusion can
  be toggled in General or via /sfct pet on|off.
- Caveat: combat-log credits may be protected and UNIT_COMBAT does not expose
  an attacker GUID. Two simultaneous attackers on the very same selected
  target may still be indistinguishable. "All Damage" remains intentionally
  unfiltered.
- Kept the v0.7.22 UI, fonts, Overkill and Shake settings unchanged.

0.7.24 - PARRY / BLOCK COMBAT TEXT
- Added PARRY and BLOCK on nameplates alongside MISS and DODGE.
- PARRY: soft blue text; BLOCK: soft green text. Existing normal animation
  settings and configured damage font are reused for all combat notices.
- Works in Smart (requires a matching personal/pet filtered combat-log
  message) and All (shows all sources, including other players).
- Outcomes do not update the last damage amount or produce Overkill effects.
- Includes both PARRY/PARRIED and BLOCK/BLOCKED event aliases.
- No changes to the pet filter or the UI/overkill configuration.


COVERAGE MODE (0.7.41) — MELEE, SPELL AND DoT NUMBERS IN NAMEPLATE FRAMES
----------------------------------------------------------------------------
Use /sfct source coverage (automatically activates the independent nameplate
renderer), then /sfct plate on and /sfct plate traffic for category totals.
- Uses the v0.7.29 combat engine and the v0.7.40 independent nameplate frames.
- Matches personal combat-log credits first. If no credit matches, also shows
  available UNIT_COMBAT WOUND/DAMAGE reports on the player's current target
  and targets tracked when the player cast a spell or swung a weapon, for 35s.
  A brief 0.65-second post-spell window also tracks newly damaged nameplates
  for area-of-effect spells and subsequent DoT ticks.
  Thus periodic DoT ticks on a previously targeted enemy can appear after a
  target switch, provided the unit remains represented by a nameplate.
- The solo fallback is disabled while grouped to avoid claiming other party
  members' attacks. In solo, other players attacking the same enemy can still
  cause ambiguous damage: this cannot be resolved with victim-only events.
- WoW Forever may protect damage amounts and does not reveal the attacker's
  identity or DoT spell in UNIT_COMBAT. Zero amounts that are readable are
  dropped; protected values cannot safely be inspected or classified.
- 'Physical' and 'magical' traffic counts are based on readable school data.
  The addon cannot categorically identify DoT tick vs direct spell per hit.
- Different nameplate tokens are separated; target alias reports are
  de-duplicated to avoid doubling the same hit.
- Revert to old reliable behavior using /sfct source coverage (previously /sfct source smart), or to Blizzard
  combat numbers using /sfct source player.
- Debug: /sfct plate status, /sfct plate traffic, /sfct status.


RELEASE 0.7.43 - VIOLET EXPERIENCE
- XP gains (+N XP) now display in violet (#B86EFF) in the separate player-attached XP frame.
- Incoming healing remains green; damage and animation settings are unchanged.
- Preview /sfct player preview also shows violet XP.

RELEASE 0.7.42 - SETTINGS AND PLAYER NOTIFICATIONS
- Topbar WINDOW SCALE slider: 75-120%, fixed interactive control layer.
- Topbar WINDOW SCALE and OPACITY remain on one horizontal row when resizing.
- Smart is no longer selectable: older Smart settings migrate to Coverage.
- Coverage incoming HEAL: green numbers on a separate player-attached overlay frame.
- Coverage XP: green +N XP text on its own player-attached overlay using
  PLAYER_XP_UPDATE and readable UnitXP delta; the first snapshot is silent.
- Style preview now appears above animation style tabs, which are below it.
- Left-click minimap icon opens/recenters the addon settings.
- Player preview: /sfct player preview. Enemies: /sfct plate preview.
- Native and ALL modes remain available; no change to secret combat amounts.

MINIMAP OPEN RECOVERY (0.7.44)
- Left-click the minimap icon to open and recenter the settings window.
- If the saved opacity is below 10%, it is restored to 100% so the window is visible.
- The minimap launcher calls the settings window directly, with a slash-command fallback and error reporting.
- Partially constructed windows are not cached if UI setup fails.
- All Coverage, nameplate, healing and violet XP functions are unchanged.

LUA UPVALUES FIX (0.7.45)
- Fixed a WoW Forever Lua load error: the Core.lua OnEvent callback exceeded
  the client's 60-upvalue limit (previously 67).
- Nameplate-added and nameplate-removed processing now use dedicated local
  functions; their behavior and the combat routing are unchanged.
- Retains the v0.7.44 minimap-center/open recovery, violet XP notifications,
  green heals and Coverage damage frames.

v0.7.48 LOCAL (unpublished): Per-frame animation presets + Profiles.
- Settings > FRAME > STYLE: independent GLOBAL / ARC / POPUP / FLOAT / BOUNCE / POW
  for Damage Deal, Healing Received, Damage Received, Ability and Extra frames.
- Left menu > PROFILES: save configurations, choose and load a saved profile,
  export a safe SFC1: text code using Ctrl+C and import by Ctrl+V.
- Import saves without applying; LOAD + RELOAD applies settings outside combat.
- Export omits private Discord invite and runtime data. No code is executed.


v0.7.48 LOCAL (no push): PROFILE layout and saved themes.
- The sidebar section is now PROFILE (singular).
- PROFILE > SAVE & SHARE keeps the safe text export/import and named profiles.
- The redundant PROFILE > GLOBAL STYLE subtab is removed. Configure the five
  addon color themes exclusively in Settings > Style. Saved profiles can
  still capture and restore the chosen theme.
- HELP > MY GUILD / BETA TESTERS thanks Cyradis for in-game debugging.
- ABOUT > MY GUILD also shows the Cyradis beta-test credit.
- No GitHub push, new release or new tag was created.


v0.7.48 LOCAL (no push): PROFILE, resize handle and FRAME editor cleanup.
- PROFILE: remove GLOBAL STYLE subtab, its cards and controls. SAVE & SHARE
  remains available, with named profiles, dropdown and safe text export/import.
- Configure graphic themes only under Settings > Style; profiles still save
  the active UI theme as part of the complete configuration snapshot.
- Main addon window: restore the visible theme-colored lower-right resize grip.
  Drag the grip to resize; double-click it to restore default dimensions.
- Settings > FRAME > ANCHORS: CHECK FRAME ON/OFF is positioned beneath
  the X/Y/Scale values. It toggles editor guide visibility only, not the
  Size/Scale parameter and not the actual combat text.
- All changes are local; no remote push, tag, or release.

v0.7.48 LOCAL (no push): FRAME options and footer layout.
- Settings > FRAME > ANCHORS, STYLE and GLOBAL use a clipped scroll area
  ending above the persistent Reload UI and Close buttons.
- Scroll inside FRAME with the mouse wheel or the themed right-hand scrollbar
  when the controls do not fit at the current addon window size.
- Changing FRAME sub-tabs starts at the top of that page; increasing the
  window height hides unnecessary scrolling automatically.
- STYLE keeps its dynamic normal/critical text preview and Preview Current.
- GLOBAL source dropdown opens below the control, inside the safe options area.
- No GitHub push, tag, or release was created.

v0.7.48 LOCAL (no push): UI header version and EXTRA channel filtering.
- Addon version moved below SHAAEN FCT / FLOATING COMBAT TEXT.
- FRAME > ANCHORS: enable and CHECK FRAME use General-style graphical ON/OFF switches.
- FRAME > STYLE > EXTRA: independent VIEW XP TEXT, VIEW MONEY TEXT,
  VIEW REPUTATION TEXT switches (ON by default). The settings filter ShaaenFCT
  output, are preserved in profiles, and are independent of Blizzard FCT CVars.
- EXTRA controls scroll within the panel without covering Reload UI / Close.

ABILITY PROC ROUTING (local 0.7.49 maintenance)

In /sfct > Settings > FRAME > ANCHORS, enable Ability. Proc notifications are
independent of the damage text mode. The addon accepts the client's native
SPELL_ACTIVE events, spell activation overlays, action-button glow signals, and
readable public overlay state changes. It never interprets protected aura/combat
values or guesses procs from spell cooldowns. Some class procs may be unavailable
on Forever clients that do not emit a safe notification.

Run /sfct proc preview to test the Ability renderer. Run /sfct proc status
after a real proc to check if the game provided an overlay/FCT/glow signal.
