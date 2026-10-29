# common/ui/mk1212_global_ui.lua
**MP status:** PARTIAL — the listeners are registered in MP (common/main.lua:29). The only state-changing branch, religion conversion, is SP-only (`mk1212_global_ui.lua:62`). Everything else is UI.
**Purpose:** Tracks which panels are open and which faction is selected in diplomacy, hides some convert buttons, disables abandon/naval-recruit UI, and has `Round_Number_Text`.

## Findings

### GUI-1 HIGH (if MP gate removed) — Religion change detected from a UI click on the local faction
- Where: `original/campaigns/main_attila/common/ui/mk1212_global_ui.lua:61-67` (gate `if cm:is_multiplayer() == false`), `:104-106` (`Religion_Check(cm:model():world():faction_by_key(cm:get_local_faction()))`)
- What: after the convert panel closes, it runs `Religion_Check` for the local faction. That fires `FactionReligionConverted` (common/mk1212_common.lua:526-537), which Pope favour/crusades/UI, Islam Mecca and Nicknames listen to (state-changing).
- Why it would break MP: only the converting player's machine would fire the custom event, so those listeners' effects happen on one machine. In MP today, conversion is caught deterministically by `Religion_Check` in `FactionTurnStart/End_Global` (common `:158`, `:162`), just later. That is why the gate exists.
- Fix direction: keep the SP-only gate; rely on the turn-start/end check in MP.

### GUI-2 MEDIUM — Per-machine UI globals exported for other areas
- Where: `:14-17`, `:68-75`, `:79-101`, `:139-167`: `DIPLOMACY_SELECTED_FACTION`, `DIPLOMACY_PANEL_OPEN`, `MISSION_PANEL_OPEN`, `SETTLEMENT_PANEL_OPEN`. Fallback `:164` `DIPLOMACY_SELECTED_FACTION = cm:get_local_faction()`.
- What: these hold the local player's UI state.
- Why it matters: any consumer that turns them into a state change desyncs. Examples: `mechanics/mechanics_region_trading.lua:192` `Transfer_Region_To_Faction(..., DIPLOMACY_SELECTED_FACTION)` and `mechanics/mechanics_annex_vassals.lua:287,306` `Start/Stop_Annexing_Vassal(..., DIPLOMACY_SELECTED_FACTION)`. Both are SP-only today and are blockers to enabling them. Same class as COM-3.
- Fix direction: carry the selected faction in a synced UI-trigger payload.

## Safe local-only uses
- `:49-50` `ui_state.abandon_settlements/enlist_navy:set_allowed(false)`: UI permission, applied identically on every machine.
- `:112-127` hides `button_convert` for `att_rel_other`: UI.
- `:52-53` creates the `garbage` dummy component: UI.

## Dependencies
- `Religion_Check` (common), `mk1212_global_ui_lists.lua` (data).
