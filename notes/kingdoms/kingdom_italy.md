# kingdoms/kingdom_italy.lua
**MP status (2026-10-30):** a human Italian faction is asked through a synced dilemma (KITA-2, as Poland's KPOL-2 and Spain's KSPA-2); the panel shows the decision view-only. Before: PARTIAL — formation listeners (FactionTurnStart / SettlementOccupied) run in MP via `Kingdom_Initializer` (`original/campaigns/main_attila/kingdoms/main.lua:21-31`, called from `mk1212_start.lua:66`); the decision UI/registration is SP-only (`if cm:is_multiplayer() == false` at `kingdom_italy.lua:43`).
**Purpose:** Forms the Kingdom of Italy (Italian factions) when the required regions are held; AI factions form it automatically; a human gets a decision in SP and a synced dilemma in MP (since 2026-10-30; before, MP formed it automatically for humans too).

## Findings
### KITA-1 HIGH — SP-only decision path keys off the local faction
- **Status:** FIXED (2026-10-30) with KITA-2 | Confidence: HIGH
- **Fix:** in MP the decision is added for every human faction in 1212's `ITALIAN_FACTIONS` (Bologna, Genoa, Milan, Naples, Pisa, Savoy, Sicily, Venice, Verona) from model data, with SP's `Add_Decision` arguments (not a priority decision), on every load while Italy has not formed, so every machine holds the same list (`src/.../kingdoms/kingdom_italy.lua`, `Add_Kingdom_Italy_Listeners`). Enactment goes through the synced dilemma (KITA-2). SP's new-game `Add_Decision` for the local faction is unchanged.
- **Proof:** `tests/kingdoms/kingdom_italy_test.lua`, "MP panel:" tests (both human Italian factions' entries, same list and saved value on machines with different local factions; removed on formation by either, and when an AI forms it).
- **Confidence reason:** only model data decides the list; the same code is verified in game for Poland (DEC-1).
- **In-game:** not yet tested.
- Where: `original/campaigns/main_attila/kingdoms/kingdom_italy.lua:77-83` (new-game `Add_Decision` for `cm:get_local_faction()`) and the condition-string builder in `Register_Decision` (uses `cm:get_local_faction()` for region ownership text).
- What: on a new game the decision is added only if the *local* faction is the eligible one. The condition text is UI-only (SAFE), but `Add_Decision` registers decision state.
- Why it desyncs / breaks MP: gated off in MP today. If the `is_multiplayer()` gate were removed, host (local faction eligible) would add the decision and clients would not → decision tables (and anything they save) would differ per machine; enacting it also comes from a UI click (decisions system).
- Fix direction: add decisions for every eligible human faction from model data (`is_human()`), and route enactment through a synced UI-trigger path.

### KITA-2 MEDIUM — MP auto-forms the kingdom for human players (no choice)
- **Status:** FIXED (2026-10-30), as Spain's KSPA-2 | Confidence: HIGH
- **Fix:** `src/.../kingdoms/kingdom_italy.lua`, Spain's change with `ITALIAN_FACTIONS` as the eligible factions: in MP a human Italian faction holding the ten regions (Milan, Turin, Genoa, Verona, Bologna, Pisa, Naples, Taranto, Reggio, Syracuse), and not the Emperor, gets `MP_Choice_Offer(faction, "mpfix_form_kingdom_italy", {})` from `Italian_Regions_Check` (at its turn start, or on a capture that completes the regions) instead of forming at once. `Italian_Kingdom_MP_Choice` forms it on choice 0 if Italy has not formed and that faction still holds the regions; "Not yet" or no answer asks again at the next turn start. On formation every Italian faction's panel entry is removed. AI factions and SP are unchanged (an AI faction completing the regions by capture still forms Italy, as in `original/`). Dilemma rows: `mpfix_form_kingdom_italy` (ids 7712009-7712011, 7712106-7712107). As for Spain, `ITALIAN_KINGDOM_REGIONS_OWNED` is one value for all nine factions (as in `original/`); each candidate's own turn start refreshes it, so it can only be stale for a faction that held all ten regions, lost one in the same turn without an occupation and took it back; then it is asked at its next turn start (LOW, no desync).
- **MP change (decided UX, as Poland):** a human faction outside `ITALIAN_FACTIONS` no longer forms Italy in MP (SP parity).
- **Proof:** `tests/kingdoms/kingdom_italy_test.lua` (23 tests: Spain's suite case for case with Genoa and Venice as the two humans and the other seven Italian factions in the world, plus a human Sicily asked). Against `original/` 18 fail; the 5 that pass are the AI, SP, missing-region and AI-panel cases, which must pass there.
- **Confidence reason:** the mechanism is verified in game with Poland on 2026-10-30, and Italy's code and rows copy Spain's and Poland's. Italy's own text rows are not seen in game yet.
- **Note:** 1212's formation message keys are spelled `..._Italian_kingdom_formed_...` (capital I); the `.loc` keys match, so the message shows. Unchanged.
- **In-game:** not yet tested.
- Where: `original/campaigns/main_attila/kingdoms/kingdom_italy.lua:101-102` (`if cm:is_multiplayer() == true or context:faction():is_human() == false then Italian_Kingdom_Formed(...)`).
- What: in MP a human who meets the conditions is renamed immediately (`Rename_Faction` → `cm:set_faction_name_override`, `FACTIONS_DFN_LEVEL` update).
- Why it desyncs / breaks MP: deterministic (uses model ownership + synced `is_human()`), so not a desync. Listed as a behaviour difference only; works with 2+ humans (first faction to qualify wins, then listeners are removed).
- Fix direction: none needed for determinism; would need the synced decisions path to restore player choice.

## Dependencies
- `Has_Required_Regions`, `Rename_Faction` (`common/mk1212_common.lua:566-592`), `FACTIONS_DFN_LEVEL` (saved by `mechanics/mechanics_dynamic_faction_names.lua:366-378`), `Register_Decision`/`Add_Decision`/`Enable_Decision` (mechanics decisions; SP-only).
- Saved state (`*_FACTION`, `*_REGIONS_OWNED`) is persisted consistently; listener registration depends only on the saved `*_FACTION` value, identical on every machine.
