# ShaaenFCT

Floating combat text addon for **WoW Forever** (Interface `16001`).

**Current version:** `v0.7.50`.

## Ability proc hotfix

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

## Zero-damage fix

This local build filters readable `0`, `0.0` and `0,0` damage placeholders that can appear with on-next-swing abilities, including **Heroic Strike** and **Raptor Strike**. The filter runs before damage is queued for Coverage matching and before floating-text rendering. Real damage values and miss/block notices remain visible.

Secret/protected damage amounts cannot legally be compared or converted, so these cannot be reliably distinguished from a hidden zero. Further verification in the WoW Forever client is required.

## Installation

Extract the `ShaaenFCT` folder to `Interface/AddOns/` (ensure the exact folder and TOC capitalization), then use `/reload` in game. Open options with `/sfct` or the minimap icon.

The addon includes Coverage-mode nameplate damage, five configurable combat-text frames, independent animations, normal/critical font and color controls, saved/shareable profiles, and Blizzard combat log integration.

For further details see `README.txt` and `README_FEATURES.md` (in the source archive).

**Release v0.7.50:** Includes the new theme-aware metallic NL logos, guarded Ability proc handling, readable zero-damage suppression and the Damage Received `HP` suffix.
