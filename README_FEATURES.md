# ShaaenFCT v0.7.52 — Appearance and combat-aware closing

Settings > Style is displayed as **Appearance**, keeping the historical `style`
setting key for compatibility. The Appearance pane contains three live look
cards, each with a packaged preview image and an `APPLY` or `IN USE` button:

| Preset | Window appearance | Default |
| --- | --- | --- |
| Modern | Original charcoal panels with the player's accent | Yes |
| WoW Forever | Polestar-inspired dark native Settings look, unmodified Forever metal atlas, Options_List navigation, Options_Tab tabs, common-button-list buttons and Minimal_SliderBar controls | No |
| Classic Blizzard | Stock Blizzard dialog backgrounds, borders, and panel-button art | No |

Applying a style updates the configuration window immediately (including FRAME
controls). The separate Ember/Glacier/Emerald/Amethyst/Graphite accents continue
to drive labels, active control highlights and both NL logo variants. The style
does not reskin Blizzard's own unit frames, combat numbers or the game world.

On `PLAYER_REGEN_DISABLED` the configuration frame automatically closes
without any optional toggle. Its existing OnHide cleanup exits anchor-edit mode,
while combat text continues running. Older saved preferences that disabled the
behavior are ignored.

Preview artwork is distributed as own 32-bit uncompressed TGA textures, not
an external download. The implementation uses EllesmereUI's three style-card
model as a layout reference; art and code are independent:
https://github.com/EllesmereGaming/EllesmereUI/blob/main/EllesmereUI_StyleCards.lua

Included in v0.7.51. In-game verification still required. Offline Lua tests
verify application state, preview texture paths, scroll/resizing, protected
presets on profile import and combat-close behavior.

---

# Local 0.7.50 fix — hidden zeros and on-next-swing double hits (NO PUSH)

The addon now uses the same class of secure-string handling demonstrated by
BattleText Forever (`Display.lua`): `C_StringUtil.TruncateWhenZero` wrapped in
`C_StringUtil.WrapString` and sent to a FontString with `SetFormattedText`.
Opaque combat values are NEVER parsed, stringified, compared or converted in Lua.
The client may blank the complete line if the hidden amount is zero. When
those secure string APIs are missing, the addon keeps best-effort native
FontString rendering rather than dropping all protected damage.

Outgoing damage (both Coverage and All Damage modes) uses the formatter.
Incoming `Damage Received` now writes the whole `-amount HP` as ONE conditional
line, instead of leaving independent sign and HP labels visible for a secret
zero. Readable zeros continue to be discarded before rendering.

`NextSwingParts.lua` recognizes player casts of Maul (6807), Heroic Strike
(78), Cleave (845), and Raptor Strike (2973), including localized/ranked names.
When one physical UNIT_COMBAT hit follows such a cast on the matching target,
the addon holds it for 0.3 seconds. A second such hit in that window replaces
the first. With just one hit, the first is released instead of being lost.
Coverage's pending first part cannot consume the personal combat-log credit
during the wait. Recycled nameplates discard any held part.
`/sfct zero status` reports whether secure formatting is available and the
number of paired vs released events. No unrelated spells are suppressed.

This matches the **two independent ideas** used in BattleText Forever:
`Parse.lua` readable-zero miss treatment, `Display.lua` secret-zero native
formatting, and `Attribution.lua` 0.3-second next-swing part pairing.
Source: https://github.com/severd8/battletextforever/
Tests are simulated (including protected values), not real combat evidence.

---

# v0.7.49 local fix — Damage Received HP suffix (NO PUSH)

- **Settings > FRAME > Damage Received:** every incoming damage amount shows
  `-<amount> HP`, including normal and critical hits. The `-` and `HP` are
  independent animated FontStrings following the untouched numeric value.
- The HP label uses the same normal/critical font, size, outline, color,
  transparency, motion scaling, fade and object pooling as the number.
- **FRAME > STYLE** live NORMAL/CRITICAL examples display `-2,350 HP` and
  `-9,840 HP`; **PREVIEW CURRENT** also renders the suffix in the game anchor.
- No changes to nameplate Damage Deal, heals, Extra, Ability, profile data,
  addon version, or protected combat payloads. Simulated tests pass; live WoW
  Forever testing is still required.

---

# Ability FRAME native proc repair (v0.7.49 local fix, NO PUSH)

- Fix real Blizzard Forever API parsing: `COMBAT_TEXT_UPDATE` arg1 provides
  `SPELL_ACTIVE`; `C_CombatText.GetCurrentEventInfo()` returns spell data as
  its first result, **not** a second event type. The older parser discarded
  these valid notices. Do not treat other combat-text event types as procs.
- Try event names and Blizzard data safely. When the confirmed proc data is
  secret, attempt protected SetText without arithmetic or conversion; if the
  client blocks it, display a generic `PROC` notice (no fabricated spell name).
  Overlay alerts with private IDs may also produce rate-limited generic notices.
- Preserve the five channel settings, animation system, NL themed logos,
  profiles and damage zero guard.
- `/sfct proc status` now reports native registration, native data API, native
  reactive CVar, protected notifications and generic fallback counts.
- `proc preview` tests only rendering, not real native event availability.
- All-class coverage is limited to proc signals actually exposed by Forever;
  protected buffs are not queried and unavailable proc events cannot be
  reconstructed in combat. Syntax and mocked event regressions pass; actual
  in-game testing remains necessary.

---

# v0.7.49 local fix — Ability class procs (NO PUSH)

- **Settings > FRAME > ANCHORS > Ability** now receives actual player proc notifications even when Settings > General > Combat Text Mode is **Blizzard FCT**. The combat-damage source no longer gates independent Ability/Extra notifications.
- When COMBAT_TEXT_UPDATE reports `SPELL_ACTIVE` without an accompanying spell name, the Ability router attempts the **public** `C_CombatText.GetCurrentEventInfo()` description. Secret/unreadable payloads remain ignored.
- Additional class-neutral inputs: `SPELL_ACTIVATION_OVERLAY_SHOW`, `SPELL_ACTIVATION_OVERLAY_GLOW_SHOW`, classic `ActionButton_ShowOverlayGlow` hook, modern action-button alert hook, and an optional guarded transition scan of `C_SpellActivationOverlay.IsSpellOverlayed` for spells present on the action bar.
- The action bar fallback requires the game to expose actual proc overlay status. It never labels every cooldown or ordinary buff as a proc. Multiple signals for the same spell are deduplicated and disabled Ability frames still suppress their text.
- **Diagnostic commands:** `/sfct proc preview` renders `PROC PREVIEW` through the real Ability frame; `/sfct proc status` prints the frame, supported inputs, hook status and counts. Use these commands while a real proc triggers to distinguish game-client events from renderer issues.
- WoW Forever 1.60.x may protect some proc sources in combat; procs with no public spell name, overlay/glow or accessible event cannot be guaranteed or inferred. Tested with local simulated events and Lua syntax only: verify every class/spec in game.
- Addon version remains **0.7.49**; no GitHub push, tag or release.

---

# Local update — metallic NL branding, five live interface styles (no push)

- Replace the old font-string header monogram with the supplied metallic NL
  design, preserving the silver N while the L follows Ember, Glacier, Emerald,
  Amethyst or Graphite. The window title and addon version remain readable.
- Replace the minimap icon with the same logo on a transparent circular badge.
  Retain Blizzard's tracking ring and all existing click, drag, hide and reset
  behavior.
- The current `uiColorStyle` setting chooses both textures on load, and
  Settings > Style applies the correct pair live without reloading.
- Assets are 32-bit transparent uncompressed TGA files in Textures; no external
  fonts, image generation services or runtime recoloring are required.
- This local change does not alter combat text or saved profile data.
- Lua mocked tests pass; in-game WoW Forever verification remains required.
- No GitHub push, tag or release. Version stays v0.7.49.

---

# v0.7.49 local hotfix — Heroic Strike and Raptor Strike zero placeholders (NO PUSH)

Some on-next-swing attacks (Heroic Strike, Raptor Strike, Cleave and similar)
can cause victim-only UNIT_COMBAT reports whose **readable** damage payload
is numeric `0` or the string `"0"`. The original coverage check suppressed
only numeric zeros. `DamageZeroGuard.lua` now filters readable standalone
zero values (including local `0,0` forms) *before* enqueuing a pending
Coverage hit, and again before rendering to a FontString. Nonzero hits and
MISS/DODGE/PARRY/BLOCK notices are preserved. The check works in both
Coverage and All Damage modes. Secret values are never compared, formatted,
converted or inferred: on the restricted client, a secret zero may still be
indistinguishable from a genuine secret damage amount.

Use `/sfct diag` for Coverage's `zeros suppressed` count (where available).
Test Heroic Strike and Raptor Strike on a target nameplate in WoW Forever.
The hotfix keeps the published version `0.7.49` but is **local-only**;
no GitHub push, tag or release.

---

# v0.7.48 local maintenance — Combat Log filter and FRAME typography

- Fix **Settings > General > Create / Update ShaaenFCT Combat Log Filter**:
  write to Blizzard's actual `Blizzard_CombatLog_Filters.filters` array,
  preserving the other filters and current selected tab. Create on first
  click and update in place on later clicks. The source is the player and
  the player's pet; event types include melee/ranged damage + misses and
  supported spells/periodic events. The button reports created/updated.
- Match **Settings > FRAME** text outline to the shared typography options:
  honor **Settings > Fonts > Outline ON/OFF** on all frame settings pages;
  refresh both main and FRAME interface fonts on toggle.
- Lua syntax and simulated UI/API checks pass; in-game testing is required.
- No GitHub push or tag; version remains 0.7.48.

# One arrow per dropdown — v0.7.48 local fix (NO PUSH)

- Every dropdown uses a single small graphic down-chevron (new `Textures/DropdownChevron.tga`), aligned to the right and tinted by the active Settings > Style palette. The caret no longer depends on the selected interface font or Unicode glyph coverage.
- Removed the previous glyph-based arrows from **General > Overkill**, the three **Fonts** selectors, the ten **Animation** direction selectors, and **PROFILE**. The two FRAME selectors already used the shared control and now get the same graphic chevron automatically.
- Existing/obsolete text carets are hidden if passed to the shared dropdown styling helper. Reapplying a theme or restyling a dropdown reuses the same texture instead of adding another arrow.
- All popup choices, selected values, personal profiles, animations and custom combat colors are unchanged. Texture tint follows the UI theme, not the combat text settings.
- Local mocked Lua tests and ZIP checks pass. WoW Forever in-game validation remains necessary. No GitHub push, new tag or release.

---

# Unified color pickers and dropdowns — v0.7.48 local update (NO PUSH)

- **Settings > Style** is now the single source of UI colors for every existing
  dropdown and the custom color picker. Changing Ember, Glacier, Emerald,
  Amethyst or Graphite recolors selectors, arrows, popups, accent rails,
  hover states, picker backgrounds, inputs and action buttons without reload.
- Every existing dropdown has a real, right-aligned `▼` arrow, including
  General > Overkill, all three Fonts selectors, the ten Animation direction
  selectors, both FRAME selections and Profile > Selected Profile. Previously
  created arrows are reused (no doubled caret). Selected options use the
  active UI preset's highlight color.
- **FRAME > STYLE** keeps its independent normal/critical and channel colors.
  The color picker offers full HSV / HEX / RGB editing, Apply / Cancel, recent
  colors and five new **UI PRESETS** quick color swatches; its controls follow
  the interface theme. Choosing a UI preset color is optional and only updates
  the selected channel color when explicitly applied.
- Neither changing the UI theme nor opening any dropdown alters protected
  combat values, the colors used on nameplates, or saved profiles.
- Tested using Lua 5.4 syntax checks and mocked UI/theme events; **in-game
  validation on WoW Forever is still required**.

There are no new tags, pushes or published GitHub releases.

---

# Latest local fixes — FRAME dropdowns, style and preview (v0.7.48, no push)

- **Settings > General > Overkill Animation Preset** has a separate right-aligned
  dropdown caret, matching the Fonts picker and remaining aligned with a changed
  interface font. Preset selection is unchanged (Arc / Popup / Float / Bounce / POW).
- **Settings > General > Combat Log** now labels the switch **Add Combat Log
  Filter "ShaaenFCT"**. The separate create/update button remains available.
- **Settings > FRAME** uses the same title, subtitle, separators, active accent,
  theme colors and UI typography as the other Settings pages. STYLE animation
  and GLOBAL source menus have proper right-side carets and actual selection lists.
- The **Border color** palette has been removed from all five FRAME styles.
  Editor guide borders use fixed per-channel colors; the Preview border ON/OFF
  switch remains. Previous border-color settings are dropped from SavedVariables
  on configuration and omitted from profile exports. Old share codes containing
  the field can still be imported, but the value is ignored.
- The **PREVIEW CURRENT** button is 40% smaller (139×33 → 83×20 pixels).
  Its text stays visible; gameplay combat-text font sizes are unaffected.

All work is in separate local commits, without tag, GitHub push, or release.
Validation is local Lua syntax and mock UI/profiles tests; test in WoW Forever.

---

## Damage Deal: normal and critical text colors (local fix, no push)

In `/sfct` > **Settings > FRAME > STYLE > DEAL**, the right column now has
**Normal damage color** and **Critical damage color** swatch palettes, plus
both colors configured separately. Both damage types are shown in the
live preview using the shared Settings > Fonts values.

The chosen colors affect Coverage text attached to target nameplates. The
font, critical size, animation, protected damage payload, and nameplate
position are unchanged. Other channels retain their own single Text color.
Existing saved `textColor` values migrate to both new values to preserve the
previous appearance. A new frame defaults to orange normal and yellow critical.
Both colors are included in saved, imported and exported profiles.

# ShaaenFCT 0.7.48 local source

Source baseline: the published v0.7.48 Core.lua and related addon files.
Future commits add native FCT fixes, frame controls and a combat-log filter. This is not a GitHub publication.


## FRAME visual styles (local changes, no GitHub tag)

Open `/sfct` > Settings > FRAME. Three internal panels are available:

- **ANCHORS**: toggle each of the five channels, lock/unlock drag, adjust X/Y and scale, or reset positions.
- **STYLE**: select Damage Deal, Healing Received, Damage Received, Ability or Extra, then set its own animation preset, opacity (30–100%), anchor width and height, preview background and text color palettes. Font faces come from Settings > Fonts, while each frame has its own Font Outline and Font Shadow ON/OFF switches, Font Opacity (30–100%) and Font Text Size (18–100px). The critical multiplier still comes from Settings > Fonts. The sample updates when a value changes. Use **PREVIEW CURRENT** to produce a sample in its on-screen anchor.
- **GLOBAL**: copy the currently selected visual style to all five frames, restore all frame appearance defaults, trigger sample text on all frames, and lock or unlock the frames together. Neither copying nor resetting the visual styles overwrites saved frame positions.

All settings persist in `shaaenFCTDB.frameAnchors.<channel>.style`. Existing installations gain the new defaults without losing X/Y or enable values. Fonts must exist in Blizzard or an installed font-media package; no third-party font files are included.

**Testing:** These changes have only been checked by local syntax and mocked UI tests. Final WoW Forever in-game testing is required. No push, release or new tag was created.

## FRAME graphic interface harmonization (local changes)

FRAME > ANCHORS, STYLE and GLOBAL now use the **same interface theme as Settings > Style**:
Ember Orange, Glacier Blue, Emerald, Amethyst and Graphite. Selecting a preset
updates the FRAME buttons, active tabs, accent bars, sliders, swatch borders,
panel backgrounds, heading colors, hover effects and the shared interface font
without reloading. FRAME has no separate theme selector: the existing global
`uiColorStyle` setting is the single source of truth.

This affects the configuration UI only. The five combat frames retain their
individual combat-text colors, opacity, positions and sizes.
No changes were made to game combat detection or native Blizzard FCT CVars.

**No push, tag or release**. Syntax and mocked UI/theme tests passed; WoW Forever
client validation remains outstanding.

## FRAME live channel routing (local changes, no push)

In `/sfct` > **Settings > FRAME > ANCHORS**, enable the relevant channel and unlock it to position it. Every channel retains its own style, X/Y values, opacity and size. Saved enabled/disabled preferences from an older version are preserved. No external libraries are needed.

| FRAME channel | Real event source | Where the number appears |
| --- | --- | --- |
| **Damage Deal** | Existing **Coverage** nameplate attribution, including pets where verifiable | **Target's actual nameplate**; no second screen-center copy. In ANCHORS, X/Y are offsets relative to nameplates. |
| **Healing Received** | `UNIT_COMBAT` healing on the player | Healing Received movable anchor; unchanged fallback to the existing player frame when disabled. |
| **Damage Received** | `UNIT_COMBAT` WOUND / DAMAGE on player | Damage Received movable anchor. Unlike the outgoing channel, values are not attributed to nameplate targets. |
| **Ability** | `COMBAT_TEXT_UPDATE` `SPELL_ACTIVE` plus compatible spell activation overlays | Ability movable anchor, with no class-specific spell blacklist. The addon does not confuse DODGE/PARRY with ability procs. |
| **Extra** | `PLAYER_XP_UPDATE`, `CHAT_MSG_COMBAT_FACTION_CHANGE`, `PLAYER_MONEY` (localized fallback `CHAT_MSG_MONEY`), `PLAYER_REGEN_DISABLED` / `PLAYER_REGEN_ENABLED` | Extra movable anchor. Positive XP is calculated from the XP bar, reputation uses the client's localized message, and money shows gold/silver/copper net change. Combat transitions show `+combat` and `-combat` with an independent View Combat State switch. |

The game client must actually emit an activation event for a proc; not every talent or proc on every WoW Forever build does so. Blizzard's combat data/secret-value restrictions still apply. The addon does not parse protected damage values, fabricate attribution, query unsupported APIs, or show a proc merely because a spell became usable. Money notifications show both gains (+) and spending (-) and avoid duplicate chat/total-money displays.

This ZIP is a local v0.7.48 derivative with **no new GitHub tag, release or push**. Syntax checks and mock events passed; live WoW Forever checks remain necessary.

## WoW Forever protected combat events (local fix)

`COMBAT_TEXT_UPDATE` can provide an unreadable (secret) combat text type, and
`C_CombatText.GetCurrentEventInfo()` can return a secret type even if the
original event type was readable. The FrameEventRouter checks both values
*before comparing them* and also guards spell IDs/names and `GetMoney()` values.
Secret data is skipped rather than converted or guessed. If a protected
`SPELL_ACTIVE` notification cannot be inspected, the Ability frame may omit
that proc; this is a game-client API limitation, not a failed text renderer.

Regression tests simulate protected event types, ability IDs and wallet values.
These tests are not a substitute for an actual WoW Forever combat session.

## FRAME combat text only + incoming damage prefix (local fix)

Outside **Settings > FRAME**, the five anchor frames remain visually transparent:
no background, border or channel title is drawn, regardless of saved Preview
background/Preview border settings. These graphics are editor-only positioning
guides. During gameplay, the frames may be shown as invisible parents to render
their moving text; this does not display a panel on screen.

**Damage Received** now displays a `-` directly before incoming damage, including
amounts from `UNIT_COMBAT` that the WoW Forever client marks as secret. The sign
is a separate animated FontString next to the untouched amount: protected
values are not converted, concatenated or examined. Both parts fade together.
The sample preview uses `2350` as its raw value and produces `-2350` visually.

The patch preserves the existing `0.7.48` version, positions, colors and animations.
Tested with Lua syntax checks and mocked UI/protected-value tests; live WoW
Forever combat verification remains necessary. No GitHub push or new tag.

## Shared Settings > Fonts and minimap behavior (local changes, no push)

All five FRAME text channels (and their previews, including the incoming-damage
minus sign) inherit **normal font**, **critical font** and **critical scale**
from **Settings > Fonts**. The FRAME > STYLE panel has separate **Font Outline**
and **Font Shadow** ON/OFF switches, **Font Opacity** (30–100%) and **Font
Text Size** (18–100px) for each channel. Legacy font-size fields are ignored;
old profiles initialize the new per-frame size from their shared font size.
FRAME's colors, opacity, anchor size and positions remain independent.

The minimap launcher uses a bundled transparent circular TGA icon with the
Blizzard native tracking ring. Left click **opens or closes** the addon settings;
right click still opens the quick menu, and left dragging still changes icon
position. The live window state is checked for every click, so ESC and the
bottom Close button remain synchronized.

Syntax and mocked regression tests passed. The appearance and event timing
still require validation inside WoW Forever. No GitHub push/tag/release.

## FRAME: independent animation presets

The **Settings > FRAME > STYLE** page has an **ANIMATION PRESET** menu for
all five channels: Damage Deal (Coverage/nameplates), Healing Received,
Damage Received, Ability and Extra. Choose **GLOBAL** (default) to inherit
**Animation** settings, or Arc / Popup / Float / Bounce / POW separately.
Per-frame font overrides remain removed: text uses **Settings > Fonts**.
Frames stay invisible during combat; guides only appear in FRAME edit mode.
Protected WoW Forever combat amounts are never converted or inspected to
select an animation. Damage Deal stays anchored on the target's nameplate.

## PROFILE: save, load and copy/paste

Choose **PROFILE** in the left sidebar (immediately below Animation).
Use **SAVE CURRENT** to save the current addon and frame settings under a
name. Choose a saved profile from the scrollable **SELECTED PROFILE** dropdown, then **LOAD + RELOAD**
for it to become active. Loading is refused in combat. **DELETE PROFILE**
requires a second click for confirmation.

For sharing, use **EXPORT ACTIVE** (or **EXPORT SELECTED**), focus the text
box and press **Ctrl+C**. Send the complete `SFC1:`-prefixed text to another
player. They paste into the text box (**Ctrl+V**), choose a profile name and
click **IMPORT TEXT**. This saves but does not automatically activate the
imported profile. Choose **LOAD + RELOAD** to activate it.

Import accepts only a bounded, versioned, strict list of known setting keys
and values; it does **not** run Lua code. Profile exports omit Discord invite,
window's current menu selection, protected combat values and other runtime
state. Named profiles are stored in the addon SavedVariables, max 30 profiles.
A full client `/reload` is required when activating a profile to recreate all
UI sliders, font selectors and native FCT settings consistently.


## PROFILE and guild beta testers (local, no push)

The left sidebar is called **PROFILE** (singular), and contains only the
**SAVE & SHARE** interface. The redundant **GLOBAL STYLE** subtab and its
color-theme cards have been removed. Global interface themes are adjusted
only in **Settings > Style**. Complete profile exports can still contain
`uiColorStyle` and restore it when loaded, preserving existing profiles.

**HELP > MY GUILD / BETA TESTERS** and **ABOUT > MY GUILD** credit
**Cyradis**, with thanks for in-game debugging assistance.

These changes are local commits only. Lua syntax and mocked PROFILE UI
tests pass; gameplay and visual alignment should be checked in WoW Forever.

## PROFILE current name + Overkill animation preset (local, no push)

- **PROFILE > SAVE & SHARE > PROFILE NAME** shows the active saved/loaded
  profile on opening. **CURRENT PROFILE** displays the last explicitly
  loaded or saved profile (otherwise **Default**). Saving/loading updates this
  identity in local SavedVariables, while importing a share code does not
  silently activate it. Deleting the active profile reverts to **Default**.
- **SELECTED PROFILE** is now a dropdown with a visible arrow, six choices
  at once, and mouse-wheel scrolling for up to 30 named profiles. Previous
  and Next buttons were removed; choosing an entry fills PROFILE NAME but
  does not load it until **LOAD + RELOAD** is clicked.
- **Settings > General > Overkill** now has **ANIMATION PRESET** with Arc,
  Popup, Float, Bounce and POW. Final-hit text on the target nameplate uses
  the same per-style duration, fade, offsets, vertical/horizontal trajectory
  and (where applicable) critical scaling as Animation. This selector is
  independent of the global and five FRAME animation choices.
- The old **Overkill duration** and **Overkill shake intensity** controls are
  removed. Their legacy SavedVariables entries remain readable for backward
  compatibility but do not affect the new Overkill animation.
- The Overkill preset is included in `SFC1:` copy/paste profiles and is
  strictly validated; no executable import code is run.

Tests validate profile identity, dropdown selection, animation math,
export/import and Lua syntax. Live WoW Forever testing is still required.


## PROFILE cleanup, window resize and FRAME guides (local, no push)

- **PROFILE** no longer has a GLOBAL STYLE tab, palettes, or theme controls.
  Profiles can still save and restore the UI theme; its sole editor remains
  **Settings > Style**. Named saves, dropdown and copy/paste share work unchanged.
- The main window's bottom-right resize icon is visible again as a small
  themed grip. Drag to resize or double-click to reset. The saved size and
  screen position are kept.
- **Settings > FRAME > ANCHORS** displays **CHECK FRAME: ON/OFF** directly
  below the X, Y and Scale values. This only hides/shows the movable editor
  guides while inspecting settings. It never changes the scale/size setting,
  nor displays a frame border during ordinary combat. Reopening FRAME
  restores guides for editing.

Regression tests cover the removed PROFILE tab, preserved safe profile
export/import, invisible gameplay anchors and the independent CHECK FRAME
editor switch. No GitHub push, tag or release.

## Case-sensitive addon folder and TOC (local fix)
- Install using `Interface/AddOns/ShaaenFCT/ShaaenFCT.toc`.
- Remove the older `Interface/AddOns/shaaenFCT` directory if both folders exist to prevent duplicate loading.
- The saved-variable key remains `shaaenFCTDB` to preserve existing profiles and settings.
- The minimap icon and local custom-font paths now use the exact `ShaaenFCT` folder case.

## FRAME color picker, Blizzard critical yellow, and header cleanup (local)

- **Settings > FRAME > STYLE:** click **RGB** beside a color palette. The custom
  popup offers a saturation/value square, a vertical hue bar, HEX and RGB input
  (press Enter), recent colors, a before/after preview, and Apply / Cancel.
  Applying changes updates the corresponding live combat text; cancelling
  returns to the saved pre-picker color. The color picker does not require
  EllesmereUI to be installed.
- Critical damage defaults to **#FFFF00** (bright Blizzard-style yellow).
  Exact legacy default yellow values are migrated, while individual custom
  normal and critical colors survive.
- **Help:** remove the My Guild / Beta Testers line for Cyradis.
- **Profile:** use Core's shared header design rather than a separate font-size
  treatment for the `PROFILE / SAVE & SHARE` heading.
- Regression tests cover color changes, cancel/accept, recent colors, HEX/RGB,
  default-color migration and unchanged external settings. No push/tag.

## Responsive interface and FRAME preview (local v0.7.48, no push)

- The resizable main window updates General, Fonts, Style, Animation (Arc,
  Popup, Float, Bounce and POW), FRAME (Anchors/Style/Global) and Profile.
- All five FRAME channel buttons, position sliders, style fields, color
  palettes, dropdowns and global action buttons reflow with the window.
- PROFILE name/selector and Save/Load/Delete/Export/Import buttons grow with
  the window. The copy/paste text area uses available vertical room and
  preserves its text while resizing back down.
- FRAME > STYLE has a readable full-width `PREVIEW CURRENT` button and
  a preview window that adapts to both width and height. Normal/critical
  Damage Deal examples remain distinct and respect their saved colors.
  Healing, Damage Received, Ability and Extra preview their relevant texts
  rather than a generic damage number.
- Preview-only text is fitted into its window; in-game font sizes, combat
  animations, nameplate anchoring, FPS-sensitive UI events and SavedVariables
  are not altered. No per-frame OnUpdate polling is used for reflow.
- Lua syntax, simulated controls, reflow and ZIPs were checked. The changes
  still require validation in WoW Forever before publication.

## Live FRAME normal/critical preview (local v0.7.48, no push)

- FRAME > STYLE previews **both** normal and critical fonts for every channel:
  Damage Deal, Healing Received, Damage Received, Ability and Extra.
- It reads global font face and critical multiplier live, and the selected
  FRAME's own font size, font opacity, outline and shadow. Existing selected Damage Deal normal/critical colors are
  displayed separately; the other channels retain their own text colors.
- The preview area grows with the config window. Font strings are measured and
  scaled only *inside* the preview to avoid clipping; gameplay font sizes do
  not change. Both samples animate within their two rows with the currently
  configured frame preset.
- PREVIEW CURRENT triggers two unprotected sample texts (normal + critical)
  on the selected anchor. Actual combat values remain untouched and editor
  guides stay invisible during ordinary combat.
- Syntax, five-channel preview switching, dynamic font refresh, large-font
  fitting, min/max responsive layout and paired sample playback have mocked
  regression tests. In-game validation in WoW Forever is still recommended.


## FRAME: options clipped above the footer (v0.7.48 local)

- ANCHORS, STYLE and GLOBAL share a dedicated scroll viewport between the
  sub-tab header and the fixed Reload UI / Close action bar. The options
  cannot paint over the footer even at the minimum window size.
- A themed slim vertical scrollbar and mouse-wheel navigation appear when
  the options do not fit. Tab changes reset to the beginning of that tab.
- Growing the window removes unnecessary scrolling; shrinking it restores
  the safe clipped viewport without altering game anchors or saved options.
- The normal/critical live preview and its PREVIEW CURRENT / RESET STYLE
  buttons remain available by scrolling, with their typography untouched.
- This is local only: no GitHub push, tag or release was created.

## Header version, ANCHORS switches and EXTRA filters (v0.7.48 local)

- The addon's live `Version` metadata is now shown beneath **SHAAEN FCT / FLOATING COMBAT TEXT** at the top-left of the configuration window; the sidebar keeps only WoW client information.
- Settings > FRAME > ANCHORS uses the same themed, sliding ON/OFF graphics as Settings > General for each channel and for CHECK FRAME. The controls still work exactly as before, including editor-only guides.
- Settings > FRAME > STYLE > EXTRA exposes independent **VIEW XP TEXT**, **VIEW MONEY TEXT** and **VIEW REPUTATION TEXT** switches. All three are ON by default to preserve existing installations.
- EXTRA visibility is applied to actual XP updates, money deltas, and Blizzard reputation messages. Money changes continue to update the baseline even when hidden, so re-enabling the switch does not replay old income.
- The three choices persist in SavedVariables and travel with exported/imported profiles. Their controls live inside FRAME's scrollable options area, safely above the fixed Reload UI and Close bar.
- WoW Forever may keep some native texts outside addon control. These switches filter ShaaenFCT's own output; they do not claim to disable every possible Blizzard-origin text.
- Mocked Lua regression tests and ZIP integrity checks are included. No GitHub push, tag, or release.

## Per-preset random Spread sliders (local 0.7.50, no push)

Settings > Animation > Arc / Popup / Float / Bounce / POW each provide an
independent 0–100% **Spread** slider. The value is 75% by default and
influences the nameplate and FRAME combat-text spawn spacing and trajectory
jitter when that motion preset is in use. Overkill keeps its centered initial
position and applies only the selected preset's subtle motion jitter.

The settings are stored as `arcSpread`, `popupSpread`, `floatSpread`,
`bounceSpread`, and `powSpread`. Legacy `randomSpread` values migrate into
each newly created setting. Saved/shared profiles carry all five percentages;
older profile exports use their `randomSpread` value as a fallback. The
**Reset This Style** button resets only the currently visible style.

`/sfct spread <0-100>` adjusts the active animation; `/sfct spread pow 50`
adjusts the named preset. The slider and preview update from these stored
values. All client-sensitive combat amounts remain untouched.


## Polestar-inspired WoW Forever Appearance — local v0.7.51 change

The existing **WoW Forever** settings preset now follows the client-native
Settings UI composition documented in Polestar's public `Theme/Looks/GameSkins.lua`
and `Theme/Looks/GameArt.lua` (branch `next`): dark neutral window background,
untinted native metal nine-slice border, `Options_List_Active`/`Options_List_Hover`
sidebar highlights, `Options_Tab_*` selected/idle tab art, the
`common-button-list-small` three-part action buttons, and the
`Minimal_SliderBar_*` numeric and ON/OFF slider art. All artwork is loaded from
WoW Forever's `C_Texture.GetAtlasInfo` and `Texture:SetAtlas` APIs; **Polestar
is not an addon dependency and its textures are not bundled**. A mock graphic
preview is shipped as a TGA fallback; a live atlas preview is used on Forever.

The five user accent palettes, existing saved preset key (`forever`), deferred
reload behavior and the Modern / Classic Blizzard appearances are unchanged.
Tests cover native atlas presence, absent-asset fallback, button hover/selected
states, slider state and restoration when switching away. Requires a real client
for visual confirmation. No push, tag or release for this local edit.

Reference: https://github.com/Polestar-Guides/polestar/tree/next/addon/Polestar/Theme/Looks
