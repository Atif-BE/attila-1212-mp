# mechanics/mechanics_buffer_states.lua
**MP status:** DISABLED — `Add_Buffer_States_Listeners()` is only called in the SP branch (`original/campaigns/main_attila/mechanics/main.lua:31`).
**Purpose:** "Release buffer state" button on an owned settlement: spawns the liberation faction's army, makes it a vassal, and transfers the region to it.

## Findings
### BUFF-1 HIGH — Spawn/vassalise/transfer executed directly from a UI click
- Where: `original/campaigns/main_attila/mechanics/mechanics_buffer_states.lua:88-131` (`button_buffer_confirm` in a `ComponentLClickUp` listener, `:11-17`): `cm:create_force` (`:110-121`), `cm:force_make_vassal` (`:123`), `Faction_Vassalized` (`:127`, common vassal tracking), `Transfer_Region_To_Faction` (`:130`).
- What: All model changes happen only on the machine whose player clicked.
- Why it would desync: host releases Croatia from a Hungarian region → the host spawns the army, vassalises it and transfers the region. The client has none of this → immediate desync.
- Fix direction: Send (owner faction, region) through a synced UI→model event, and do the spawn/vassal/transfer in its handler.

### BUFF-2 HIGH — Region transfer delayed by a real-time TimeTrigger, reading a UI global
- Where: `:124` `cm:add_time_trigger("region_transfer", 0.1)` → `:200-203` `Transfer_Region_To_Faction(REGION_SELECTED, ...)`.
- What: The transfer happens 0.1 s of wall-clock time later, using `REGION_SELECTED` as it is *then* (set by the local SettlementSelected handler in common).
- Why: wall-clock timing and selection state differ per machine. Even inside a synced handler, the transfer would land at different model points on each machine, and could target a different region if the player selects another settlement within 0.1 s.
- Fix direction: Capture the region key at click time and do the transfer on a model event/callback, not a TimeTrigger.

### BUFF-3 MEDIUM — Acting faction taken from `FACTION_TURN` (assumes one human acting at a time)
- Where: `:91`, `:156`, `:177` (`cm:get_local_faction() == FACTION_TURN` gate for showing the button).
- What/Why: The releasing faction is whoever's FactionTurnStart fired last, not the clicking player. With several humans (or if MP turns are simultaneous; UNVERIFIED), this is wrong and differs from the clicker's faction.
- Fix direction: Use the clicking player's faction, passed explicitly in the synced event.

## Safe local-only uses
- `CreateBufferStateUI` (`:43-53`), `OnSettlementSelected_Buffer`/`OnSettlementDeselected_Buffer` (`:153-198`), `BufferPanelClosed` (`:206-218`): UI only.

## Dependencies
- `REGION_SELECTED` (common UI global), `REGIONS_LIBERATION_FACTIONS` / `BUFFER_STATE_SPEAR_UNITS` (`mechanics_lists.lua:198`, `:387`), `Transfer_Region_To_Faction` (`common/mk1212_common.lua:539-562`, which itself uses a 0.1 s `cm:callback` to clear governor immortality, a common-area issue), `Faction_Vassalized` (`common/mk1212_vassal_tracking.lua:219`), `mkHRE.factions_start/current_reform` (HRE).
