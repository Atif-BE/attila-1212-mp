# kingdoms/kingdom_armenia.lua
**MP status (2026-10-30):** a human Cilicia is asked through a synced dilemma (KARM-2, as Poland's KPOL-2); the panel shows the decision view-only. Before: PARTIAL — formation listeners (FactionTurnStart / SettlementOccupied) run in MP via `Kingdom_Initializer` (`original/campaigns/main_attila/kingdoms/main.lua:21-31`, called from `mk1212_start.lua:66`); the decision UI/registration is SP-only (`if cm:is_multiplayer() == false` at `kingdom_armenia.lua:33`).
**Purpose:** Forms the Kingdom of Armenia (by Cilicia / any faction) when the required regions are held; in MP (or for AI) it is formed automatically, in SP a human gets a decision.

## Findings
### KARM-1 HIGH — SP-only decision path keys off the local faction
- **Status:** FIXED (2026-10-30) with KARM-2 | Confidence: HIGH
- **Fix:** in MP the decision is added for a human Cilicia from model data (`is_human()`), on every load while Armenia has not formed, so every machine holds the same list (`src/.../kingdoms/kingdom_armenia.lua`, `Add_Kingdom_Armenia_Listeners`). Enactment goes through the synced dilemma (KARM-2), never the panel click. SP's new-game `Add_Decision` for the local faction is unchanged.
- **Proof:** `tests/kingdoms/kingdom_armenia_test.lua`, "MP panel:" tests (same list and saved value on machines with different local factions).
- **Confidence reason:** only model data decides the list; the same code is verified in game for Poland (DEC-1).
- **In-game:** not yet tested.
- Where: `original/campaigns/main_attila/kingdoms/kingdom_armenia.lua:67-73` (new-game `Add_Decision` for `cm:get_local_faction()`) and the condition-string builder in `Register_Decision` (uses `cm:get_local_faction()` for region ownership text).
- What: on a new game the decision is added only if the *local* faction is the eligible one. The condition text is UI-only (SAFE), but `Add_Decision` registers decision state.
- Why it desyncs / breaks MP: gated off in MP today. If the `is_multiplayer()` gate were removed, host (local faction eligible) would add the decision and clients would not → decision tables (and anything they save) would differ per machine; enacting it also comes from a UI click (decisions system).
- Fix direction: add decisions for every eligible human faction from model data (`is_human()`), and route enactment through a synced UI-trigger path.

### KARM-2 MEDIUM — MP auto-forms the kingdom for human players (no choice)
- **Status:** FIXED (2026-10-30), as Poland's KPOL-2 | Confidence: HIGH
- **Fix:** `src/.../kingdoms/kingdom_armenia.lua`, the same change as `kingdom_poland.lua` (KPOL-2) line for line: in MP a human Cilicia (`ARMENIA_KEY`) holding Dvin and Van, and not the Emperor, gets `MP_Choice_Offer(faction, "mpfix_form_kingdom_armenia", {})` from `Armenian_Regions_Check` (at its turn start, or on a capture that completes the regions) instead of forming at once. `Armenian_Kingdom_MP_Choice` forms it on choice 0 if Armenia has not formed and the regions are still held; "Not yet" or no answer asks again at the next turn start. The decision panel shows it view-only (DEC-UI-3) and drops it on formation, whoever formed it. AI factions and SP are unchanged. Dilemma rows: `mpfix_form_kingdom_armenia` in `src/db/*/mpfix_*.tsv` (ids 7712003-7712005, 7712102-7712103) and `src/text/db/mpfix_dilemmas.loc.tsv`.
- **MP change (decided UX, as Poland):** a human faction other than Cilicia holding the regions no longer forms Armenia in MP (SP parity: in SP only Cilicia gets the decision).
- **Proof:** `tests/kingdoms/kingdom_armenia_test.lua` (21 tests, Poland's suite case for case): asked and nothing formed; proclaim forms it identically on machines with different local factions; "Not yet" and no answer ask again next turn but not on further captures; mid-turn completion asks; the answer re-checks formation and regions; a pending offer survives save/load; AI still auto-forms; another human is not asked; not asked with a region missing or as Emperor; SP decision and AI paths unchanged; the panel tests.
- **Confidence reason:** the mechanism (an MP_Choice dilemma, its `DilemmaChoiceMadeEvent` on both PCs, our DB rows showing in game) is verified in game with Poland on 2026-10-30, and Armenia's code and rows copy Poland's. Armenia's own text rows are not seen in game yet; seeing them would close that.
- **In-game:** not yet tested.
- Where: `original/campaigns/main_attila/kingdoms/kingdom_armenia.lua:91-92` (`if cm:is_multiplayer() == true or context:faction():is_human() == false then Armenian_Kingdom_Formed(...)`).
- What: in MP a human who meets the conditions is renamed immediately (`Rename_Faction` → `cm:set_faction_name_override`, `FACTIONS_DFN_LEVEL` update).
- Why it desyncs / breaks MP: deterministic (uses model ownership + synced `is_human()`), so not a desync. Listed as a behaviour difference only; works with 2+ humans (first faction to qualify wins, then listeners are removed).
- Fix direction: none needed for determinism; would need the synced decisions path to restore player choice.

## Dependencies
- `Has_Required_Regions`, `Rename_Faction` (`common/mk1212_common.lua:566-592`), `FACTIONS_DFN_LEVEL` (saved by `mechanics/mechanics_dynamic_faction_names.lua:366-378`), `Register_Decision`/`Add_Decision`/`Enable_Decision` (mechanics decisions; SP-only).
- Saved state (`*_FACTION`, `*_REGIONS_OWNED`) is persisted consistently; listener registration depends only on the saved `*_FACTION` value, identical on every machine.
