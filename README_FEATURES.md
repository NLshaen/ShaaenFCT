# ShaaenFCT 0.7.48 local source

Source baseline: the published v0.7.48 Core.lua and related addon files.
Future commits add native FCT fixes, frame controls and a combat-log filter. This is not a GitHub publication.


## FRAME visual styles (local changes, no GitHub tag)

Open `/sfct` > Settings > FRAME. Three internal panels are available:

- **ANCHORS**: toggle each of the five channels, lock/unlock drag, adjust X/Y and scale, or reset positions.
- **STYLE**: select Damage Deal, Healing Received, Damage Received, Ability or Extra, then set its own font from SharedMedia, size (10–70), outline ON/OFF, opacity (30–100%), frame width and height, preview background, text color palette and border color palette. The sample updates when a value changes. Use **PREVIEW CURRENT** to produce a sample in its on-screen anchor.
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
individual `textColor`, `borderColor`, fonts, alpha, positions and sizes.
No changes were made to game combat detection or native Blizzard FCT CVars.

**No push, tag or release**. Syntax and mocked UI/theme tests passed; WoW Forever
client validation remains outstanding.
