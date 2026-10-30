# kingdoms/kingdom_spain.lua
**MP status (2026-10-30):** a human Aragon, Castile or Navarre is asked through a synced dilemma (KSPA-2, as Poland's KPOL-2); the panel shows the decision view-only. Before: PARTIAL — formation listeners (FactionTurnStart / SettlementOccupied) run in MP via `Kingdom_Initializer` (`original/campaigns/main_attila/kingdoms/main.lua:21-31`, called from `mk1212_start.lua:66`); the decision UI/registration is SP-only (`if cm:is_multiplayer() == false` at `kingdom_spain.lua:36`).
**Purpose:** Forms the Kingdom of Spain (Aragon/Castile/Navarre) when the required regions are held; AI factions form it automatically; a human gets a decision in SP and a synced dilemma in MP (since 2026-10-30; before, MP formed it automatically for humans too).

## Findings
### KSPA-1 HIGH — SP-only decision path keys off the local faction
- **Status:** FIXED (2026-10-30) with KSPA-2 | Confidence: HIGH
- **Fix:** in MP the decision is added for every human among Aragon, Castile and Navarre (`SPANISH_KINGDOM_CANDIDATES`) from model data, as a priority decision like SP's, on every load while Spain has not formed, so every machine holds the same list (`src/.../kingdoms/kingdom_spain.lua`, `Add_Kingdom_Spain_Listeners`). Enactment goes through the synced dilemma (KSPA-2). SP's new-game `Add_Decision` for the local faction is unchanged.
- **Proof:** `tests/kingdoms/kingdom_spain_test.lua`, "MP panel:" tests (both human Spanish factions' entries, same list and saved value on machines with different local factions; removed on formation by either, and when an AI forms it).
- **Confidence reason:** only model data decides the list; the same code is verified in game for Poland (DEC-1).
- **In-game:** not yet tested.
- Where: `original/campaigns/main_attila/kingdoms/kingdom_spain.lua:70-76` (new-game `Add_Decision` for `cm:get_local_faction()`) and the condition-string builder in `Register_Decision` (uses `cm:get_local_faction()` for region ownership text).
- What: on a new game the decision is added only if the *local* faction is the eligible one. The condition text is UI-only (SAFE), but `Add_Decision` registers decision state.
- Why it desyncs / breaks MP: gated off in MP today. If the `is_multiplayer()` gate were removed, host (local faction eligible) would add the decision and clients would not → decision tables (and anything they save) would differ per machine; enacting it also comes from a UI click (decisions system).
- Fix direction: add decisions for every eligible human faction from model data (`is_human()`), and route enactment through a synced UI-trigger path.

### KSPA-2 MEDIUM — MP auto-forms the kingdom for human players (no choice)
- **Status:** FIXED (2026-10-30), as Poland's KPOL-2 | Confidence: HIGH
- **Fix:** `src/.../kingdoms/kingdom_spain.lua`, Poland's change with the eligible faction widened to the three Spanish factions: in MP a human Aragon, Castile or Navarre holding the twelve regions (Portugal excepted), and not the Emperor, gets `MP_Choice_Offer(faction, "mpfix_form_kingdom_spain", {})` from `Spanish_Regions_Check` (at its turn start, or on a capture that completes the regions) instead of forming at once. `Spanish_Kingdom_MP_Choice` forms it on choice 0 if Spain has not formed and that faction still holds the regions; "Not yet" or no answer asks again at the next turn start. On formation every Spanish faction's panel entry is removed. AI factions and SP are unchanged (an AI faction completing the regions by capture still forms Spain, as in `original/`). Only one faction can hold all twelve regions at a time; if a Spanish human answers an older offer after losing them to the other, the re-check forms nothing. `SPANISH_KINGDOM_REGIONS_OWNED` is one value for all three factions (as in `original/`), but each candidate's own turn start refreshes it, so a capture that completes the regions asks at once. It can only be stale for a faction that held all twelve, lost one in the same turn without an occupation (diplomacy or a script transfer) and took it back; then it is asked at its next turn start (LOW, no desync). Dilemma rows: `mpfix_form_kingdom_spain` (ids 7712006-7712008, 7712104-7712105).
- **MP change (decided UX, as Poland):** a human faction other than the three no longer forms Spain in MP (SP parity).
- **Proof:** `tests/kingdoms/kingdom_spain_test.lua` (23 tests: Poland's suite case for case, plus a human Castile asked and forming, which removes Aragon's entry too, and a human Navarre asked). Against `original/` 17 of them fail; the 5 that pass are the AI, SP, missing-region and AI-panel cases, which must pass there.
- **Confidence reason:** the mechanism is verified in game with Poland on 2026-10-30, and Spain's code and rows copy Poland's. Spain's own text rows are not seen in game yet.
- **In-game:** not yet tested.
- Where: `original/campaigns/main_attila/kingdoms/kingdom_spain.lua:94-95` (`if cm:is_multiplayer() == true or context:faction():is_human() == false then Spanish_Kingdom_Formed(...)`).
- What: in MP a human who meets the conditions is renamed immediately (`Rename_Faction` → `cm:set_faction_name_override`, `FACTIONS_DFN_LEVEL` update).
- Why it desyncs / breaks MP: deterministic (uses model ownership + synced `is_human()`), so not a desync. Listed as a behaviour difference only; works with 2+ humans (first faction to qualify wins, then listeners are removed).
- Fix direction: none needed for determinism; would need the synced decisions path to restore player choice.

## Dependencies
- `Has_Required_Regions`, `Rename_Faction` (`common/mk1212_common.lua:566-592`), `FACTIONS_DFN_LEVEL` (saved by `mechanics/mechanics_dynamic_faction_names.lua:366-378`), `Register_Decision`/`Add_Decision`/`Enable_Decision` (mechanics decisions; SP-only).
- Saved state (`*_FACTION`, `*_REGIONS_OWNED`) is persisted consistently; listener registration depends only on the saved `*_FACTION` value, identical on every machine.
