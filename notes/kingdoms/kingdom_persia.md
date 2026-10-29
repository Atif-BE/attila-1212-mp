# kingdoms/kingdom_persia.lua
**MP status:** PARTIAL — formation listeners (FactionTurnStart / SettlementOccupied) run in MP via `Kingdom_Initializer` (`original/campaigns/main_attila/kingdoms/main.lua:21-31`, called from `mk1212_start.lua:66`); the decision UI/registration is SP-only (`if cm:is_multiplayer() == false` at `kingdom_persia.lua:35`).
**Purpose:** Forms the Persian Empire (Ghurids/Hazaraspids/Ildegizids/Salghurids) when the required regions are held; in MP (or for AI) it is formed automatically, in SP a human gets a decision.

## Findings
### KPER-1 HIGH — SP-only decision path keys off the local faction
- Where: `original/campaigns/main_attila/kingdoms/kingdom_persia.lua:67-73` (new-game `Add_Decision` for `cm:get_local_faction()`) and the condition-string builder in `Register_Decision` (uses `cm:get_local_faction()` for region ownership text).
- What: on a new game the decision is added only if the *local* faction is the eligible one. The condition text is UI-only (SAFE), but `Add_Decision` registers decision state.
- Why it desyncs / breaks MP: gated off in MP today. If the `is_multiplayer()` gate were removed, host (local faction eligible) would add the decision and clients would not → decision tables (and anything they save) would differ per machine; enacting it also comes from a UI click (decisions system).
- Fix direction: add decisions for every eligible human faction from model data (`is_human()`), and route enactment through a synced UI-trigger path.

### KPER-2 MEDIUM — MP auto-forms the kingdom for human players (no choice)
- Where: `original/campaigns/main_attila/kingdoms/kingdom_persia.lua:91-92` (`if cm:is_multiplayer() == true or context:faction():is_human() == false then Persian_Empire_Formed(...)`).
- What: in MP a human who meets the conditions is renamed immediately (`Rename_Faction` → `cm:set_faction_name_override`, `FACTIONS_DFN_LEVEL` update).
- Why it desyncs / breaks MP: deterministic (uses model ownership + synced `is_human()`), so not a desync. Listed as a behaviour difference only; works with 2+ humans (first faction to qualify wins, then listeners are removed).
- Fix direction: none needed for determinism; would need the synced decisions path to restore player choice.

### KPER-3 LOW — nickname side-effect is Lua-only
- Where: `original/campaigns/main_attila/kingdoms/kingdom_persia.lua:121-123`; achievement unlock gated SP at `:104-110`.
- What: `Add_Character_Nickname` only writes the Lua table `CHARACTERS_TO_NICKNAMES` (display state, saved). Deterministic here. See notes/nicknames/nicknames_tracking.md.

## Dependencies
- `Has_Required_Regions`, `Rename_Faction` (`common/mk1212_common.lua:566-592`), `FACTIONS_DFN_LEVEL` (saved by `mechanics/mechanics_dynamic_faction_names.lua:366-378`), `Register_Decision`/`Add_Decision`/`Enable_Decision` (mechanics decisions; SP-only).
- Saved state (`*_FACTION`, `*_REGIONS_OWNED`) is persisted consistently; listener registration depends only on the saved `*_FACTION` value, identical on every machine.
