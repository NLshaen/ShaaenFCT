# ShaaenFCT

## v0.7.52 release notes

- WoW Forever and Classic Blizzard native-themed buttons, sliders and controls;
  per-style appearance cards and correctly deferred UI reload.
- Polestar-style WoW Forever preset uses client-provided `Options_List_*`,
  `Options_Tab_*`, `Minimal_SliderBar_*` and bronze `UI-Frame-Metal-*`
  atlases without requiring or importing the Polestar addon.
- WoW Forever native hover buttons and unscaled outer/inner corners now match
  the client Settings chrome throughout the addon window; Modern sliders use
  compact 15px borderless, shadow-free square thumb buttons (13px for scrollbars), not Blizzard's rounded thumb.
- FRAME > ANCHORS now labels the channel selector, FRAME > STYLE groups the
  frame-opacity and size controls under **Frame settings**, and FRAME > GLOBAL
  uses the matching **Frame global actions** header. The Appearance card uses
  the concise **WoW Forever style** description.
- Frame-specific font outline, Extra `+combat` / `-combat` notices and saved
  settings, with the configuration window automatically closing in combat.
- Overkill centered on enemy nameplates and held in place when plates vanish.
- Staggered combat-text positioning in all five animation types to reduce
  overlap, with **independent, rational 0–100% Spread** per style and profile.
- UI reload button and appearance confirmation use native direct-click reload,
  with `/reload` as a manual fallback on restricted clients.
- Validated with automated Lua tests; in-game verification remains necessary.


Floating combat text addon for **WoW Forever** (Interface `16001`).

**Current version:** `v0.7.52`.

## Local Overkill nameplate centering (NO PUSH)

- Overkill's first frame now appears at the **CENTER** of the matching enemy
  nameplate, not above its TOP edge. Arc, Popup, Float, Bounce and POW all
  subtract their configurable initial offsets before animating outward.
- When the nameplate vanishes after a killing blow, the effect keeps its last
  cached center in UIParent coordinates; ordinary combat numbers still use
  their own top-of-nameplate anchor.
- Overkill uses centered, light random motion only, not the large burst lanes
  reserved for repeated normal damage. Test using `/sfct overkilltest` on a
  target with a visible nameplate. Live WoW Forever verification is pending.
- Included in the v0.7.51 release.

## Local FRAME font typography controls (unpublished)

- **Settings > FRAME > STYLE > TYPOGRAPHY / FONTS**: all five channels now
  offer independent **Font Outline** and **Font Shadow** ON/OFF switches,
  **Font Opacity** (30-100%) and **Font Text Size** (18-100px) sliders.
- Font faces and the critical font multiplier remain under Settings > Fonts.
  Existing character configurations inherit their current shared font size
  when upgrading; afterwards each frame's size is independently adjustable.
- Font opacity multiplies existing frame opacity, so anchor/background
  opacity is unchanged. Normal/critical previews follow each frame's font
  size, shadow and transparency. Profiles save and export all three fields.
- Extra visibility switches remain accessible by scrolling the FRAME panel.
- Client validation is still required. No push, tag or release for this change.

## Local EXTRA combat events and per-frame Font Outline (NO PUSH)

- **Settings > FRAME > STYLE > EXTRA**: shows `+combat` on
  `PLAYER_REGEN_DISABLED` and `-combat` on `PLAYER_REGEN_ENABLED`.
  A **View Combat State** ON/OFF slider can disable these messages without
  disabling XP, money or reputation notices. The general Extra anchor and
  overall addon ON/OFF controls still apply.
- **Settings > FRAME > STYLE**: **Font outline** ON/OFF slider for each
  of the five channels. When a channel has never been adjusted, it inherits
  Settings > Fonts > Outline, preserving existing installations. Selecting
  an explicit state overrides the global setting on only that channel.
  Per-frame overrides and the Extra combat filter are included in profile
  save/load/export/import and animated style preview.
- No version bump, GitHub push, tag or release. Client validation remains necessary.

## Local Appearance presets and combat-safe settings (NO PUSH)

- **Settings > Appearance** replaces the old Settings > Style tab (the internal
  `style` section key is retained so existing SavedVariables still open correctly).
- The **Modern** (original charcoal), **WoW Forever** (Polestar-inspired black Settings frame, bronze metal trim, native Settings atlas tabs and sliders), and
  **Classic Blizzard** (native dialog artwork) cards each include a bundled 256×128 image preview and
  an `APPLY` / `IN USE` button. Selecting a preset offers an interface reload;
  the chosen appearance takes effect after `/reload`.
- The five existing accent colors (Ember, Glacier, Emerald, Amethyst, Graphite)
  remain independent of the look. The silver NL logo and accent-colored L on
  the header/minimap are preserved. Damage text colors are not changed.
- The settings window closes automatically on `PLAYER_REGEN_DISABLED`
  (without a user-facing toggle), leaving floating combat text running.
- The selected look is saved in profiles. Legacy combat-close preferences
  are ignored because the behavior is always enabled. Test coverage is offline mocked Lua; in-game verification is
  still required. Based on the preview-card workflow in EllesmereUI (not a copy
  of its UI/assets): https://github.com/EllesmereGaming/EllesmereUI
- **Included in the v0.7.51 release.**

## Local protected-zero and next-swing fix (NO PUSH)

- A secret/protected zero in outgoing nameplate text is blanked with Blizzard's
  `C_StringUtil.TruncateWhenZero` and `C_StringUtil.WrapString` APIs, when present.
  Plain readable zeros are discarded before matching and rendering.
- After a player-cast Heroic Strike, Raptor Strike, Cleave or Maul, a first
  physical hit on that nameplate waits up to 0.30s. When the second physical
  hit arrives, the placeholder first part is discarded; otherwise the one
  real hit is kept. Coverage credits are not matched to held first parts.
- Incoming **Damage Received** uses one securely wrapped `-N HP` line.
  Hidden zero damage cannot leave a lone `-` or `HP` fragment.
- Check client support and pairing counters with `/sfct zero status`.
- Compatible with interface 16001. Syntax and offline simulated regression
  tests pass; actual WoW Forever combat still needs in-game validation.
- **No new GitHub push, tag or release.**

## Ability proc hotfix carried into v0.7.50

The Ability frame now reads native `COMBAT_TEXT_UPDATE` events correctly:
Blizzard delivers `SPELL_ACTIVE` as the event type and
`C_CombatText.GetCurrentEventInfo()` returns the spell name/data (not a
second event type). The previous build silently skipped these notifications.

The frame also accepts supported spell overlay alerts, protected values
through guarded text rendering and a generic `PROC` fallback when an
explicit proc alert contains an unreadable spell name. Unknown passive buffs
cannot be reconstructed from secret Forever auras or combat-log data.

After `/reload`, enable Settings > FRAME > ANCHORS > Ability and run
`/sfct proc preview` to test rendering, then `/sfct proc status` after
triggering a class proc. If it stays at `native=0`, `overlays=0`,
`glows=0`, then the client did not expose a compatible notification.

## Local zero-damage hotfix

This local build filters readable `0`, `0.0` and `0,0` damage placeholders that can appear with on-next-swing abilities, including **Heroic Strike** and **Raptor Strike**. The filter runs before damage is queued for Coverage matching and before floating-text rendering. Real damage values and miss/block notices remain visible.

Secret/protected damage amounts cannot legally be compared or converted, so these cannot be reliably distinguished from a hidden zero. Further verification in the WoW Forever client is required.

## WoW Forever: Reload UI buttons

The main-window **RELOAD UI** button and Appearance confirmation use the
same direct-first click order as EllesmereUI: their first game action is
`ReloadUI()`, before closing a dialog or changing any other UI state. WoW
Forever may refuse requests made after a popup is dismissed or from a timer;
reload requests therefore run only inside the player's button click.

If a particular client build still blocks the protected action, type `/reload`
in the default chat box and press **Enter**. Profiles import continues to
prepare `/reload` in chat, because it may need additional operations first.
Appearance choices remain pending until the next successful UI reload.

## Per-animation Spread (v0.7.51 release)

In **Animation**, each movement tab (**Arc**, **Popup**, **Float**, **Bounce**,
**POW**) has an independent **Spread** slider, **0–100%** (75% initially).
The slider changes the initial positioning and subtle drift of combat numbers
for that preset; **0%** removes additional randomized spacing and drift.
Each tab remembers its own value, and **RESET THIS STYLE** restores that tab's
75% default without changing the others.

Spread follows the animation *actually used*: nameplate damage, independent
FRAME anchors with per-frame animation presets, and the separately configured
Overkill animation. Old settings and imported profiles using only `randomSpread`
are migrated to the five values without losing the previous percentage. The
current percentage is visible in the in-window animation preview.

Commands: `/sfct spread 40` changes the selected Animation style, while
`/sfct spread pow 40` updates a named style without switching the tab.
`/sfct spread` reports the active style's value. The original shared
`randomSpread` field is retained only for backward compatibility.

## Installation

Extract the `ShaaenFCT` folder to `Interface/AddOns/` (ensure the exact folder and TOC capitalization), then use `/reload` in game. Open options with `/sfct` or the minimap icon.

The addon includes Coverage-mode nameplate damage, five configurable combat-text frames, independent animations, normal/critical font and color controls, saved/shareable profiles, and Blizzard combat log integration.

For further details see `README.txt` and `README_FEATURES.md` (in the source archive).

**Included in the v0.7.51 release.**

### Animation Spread percentage

In **Animation > Arc / Popup / Float / Bounce / POW**, each style has its own
**Spread** slider from **0% to 100%** in whole 1% increments. The distance
between simultaneous combat texts now scales from zero at **0%** to the full
separation at **100%** (25% light, 50% medium, 75% high). Unlike earlier builds,
1% no longer spreads text almost as far as 75%. Profiles import/export and
`/sfct spread <0-100>` preserve these integer values separately by style.
