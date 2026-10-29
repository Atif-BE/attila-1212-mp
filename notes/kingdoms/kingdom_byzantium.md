# kingdoms/kingdom_byzantium.lua
**MP status:** PARTIAL — formation listeners (FactionTurnStart / SettlementOccupied) run in MP via `Kingdom_Initializer` (`original/campaigns/main_attila/kingdoms/main.lua:21-31`, called from `mk1212_start.lua:66`); the decision UI/registration is SP-only (`if cm:is_multiplayer() == false` at `kingdom_byzantium.lua:40`).
**Purpose:** Forms the Byzantine Empire (Nicaea/Trebizond/Epirus taking Constantinople) when the required regions are held; in MP (or for AI) it is formed automatically, in SP a human gets a decision.

## Findings
### KBYZ-1 HIGH — SP-only decision path keys off the local faction
- Where: `original/campaigns/main_attila/kingdoms/kingdom_byzantium.lua:68-74` (new-game `Add_Decision` for `cm:get_local_faction()`) and the condition-string builder in `Register_Decision` (uses `cm:get_local_faction()` for region ownership text).
- What: on a new game the decision is added only if the *local* faction is the eligible one. The condition text is UI-only (SAFE), but `Add_Decision` registers decision state.
- Why it desyncs / breaks MP: gated off in MP today. If the `is_multiplayer()` gate were removed, host (local faction eligible) would add the decision and clients would not → decision tables (and anything they save) would differ per machine; enacting it also comes from a UI click (decisions system).
- Fix direction: add decisions for every eligible human faction from model data (`is_human()`), and route enactment through a synced UI-trigger path.

### KBYZ-2 MEDIUM — MP auto-forms the kingdom for human players (no choice)
- Where: `original/campaigns/main_attila/kingdoms/kingdom_byzantium.lua:113-114` (`if cm:is_multiplayer() == true or context:faction():is_human() == false then Byzantine_Empire_Restored(...)`).
- What: in MP a human who meets the conditions is renamed immediately (`Rename_Faction` → `cm:set_faction_name_override`, `FACTIONS_DFN_LEVEL` update).
- Why it desyncs / breaks MP: deterministic (uses model ownership + synced `is_human()`), so not a desync. Listed as a behaviour difference only; works with 2+ humans (first faction to qualify wins, then listeners are removed).
- Fix direction: none needed for determinism; would need the synced decisions path to restore player choice.

### KBYZ-3 MEDIUM — restoration registers the reconquest listeners at runtime
- Where: `original/campaigns/main_attila/kingdoms/kingdom_byzantium.lua:125` (`Add_Byzantium_Reconquest_Listeners()`), plus `byzantium/main.lua:22-24` on load.
- What: listeners for byzantium_reconquest are added mid-game when the empire is restored, and on reload by `Byzantium_Initializer` if `BYZANTINE_EMPIRE_FACTION ~= "NIL"`.
- Why it desyncs / breaks MP: deterministic (same event on all machines; the save value drives reload). Fragile only if the two registration paths ever both run in one session (they don't: Initializer runs once at first tick, before any restoration). Also SP-only `Add_Decision("restore_roman_empire")` at `:127-133` uses `is_human()` correctly.
- Fix direction: keep; test reload after restoration registers listeners exactly once.

## Dependencies
- `Has_Required_Regions`, `Rename_Faction` (`common/mk1212_common.lua:566-592`), `FACTIONS_DFN_LEVEL` (saved by `mechanics/mechanics_dynamic_faction_names.lua:366-378`), `Register_Decision`/`Add_Decision`/`Enable_Decision` (mechanics decisions; SP-only).
- Saved state (`*_FACTION`, `*_REGIONS_OWNED`) is persisted consistently; listener registration depends only on the saved `*_FACTION` value, identical on every machine.
