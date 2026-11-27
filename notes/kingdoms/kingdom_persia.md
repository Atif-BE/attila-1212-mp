# kingdoms/kingdom_persia.lua
**MP status (2026-10-30):** a human Ghurid, Hazaraspid, Ildegizid or Salghurid faction is asked through a synced dilemma (KPER-2, as Spain's KSPA-2); the panel shows the decision view-only. Before: PARTIAL — formation listeners (FactionTurnStart / SettlementOccupied) run in MP via `Kingdom_Initializer` (`original/campaigns/main_attila/kingdoms/main.lua:21-31`, called from `mk1212_start.lua:66`); the decision UI/registration is SP-only (`if cm:is_multiplayer() == false` at `kingdom_persia.lua:35`).
**Purpose:** Forms the Persian Empire (Ghurids/Hazaraspids/Ildegizids/Salghurids) when the required regions are held; AI factions form it automatically; a human gets a decision in SP and a synced dilemma in MP (since 2026-10-30; before, MP formed it automatically for humans too).

## Findings
### KPER-1 HIGH — SP-only decision path keys off the local faction
- **Status:** FIXED (2026-10-30) with KPER-2 | Confidence: HIGH
- **Fix:** in MP the decision is added for every human among the Ghurids, Hazaraspids, Ildegizids and Salghurids (`PERSIAN_EMPIRE_CANDIDATES`) from model data, as a priority decision like SP's, on every load while Persia has not formed, so every machine holds the same list (`src/.../kingdoms/kingdom_persia.lua`). Enactment goes through the synced dilemma (KPER-2). SP's new-game `Add_Decision` for the local faction is unchanged.
- **Proof:** `tests/kingdoms/kingdom_persia_test.lua`, "MP panel:" tests (both human Persian factions' entries, same list and saved `PRIORITY_DECISIONS` on machines with different local factions; removed on formation by either, and when an AI forms it).
- **Confidence reason:** only model data decides the list; the same code is verified in game for Poland (DEC-1).
- **In-game:** not yet tested.
- Where: `original/campaigns/main_attila/kingdoms/kingdom_persia.lua:67-73` (new-game `Add_Decision` for `cm:get_local_faction()`) and the condition-string builder in `Register_Decision` (uses `cm:get_local_faction()` for region ownership text).
- What: on a new game the decision is added only if the *local* faction is the eligible one. The condition text is UI-only (SAFE), but `Add_Decision` registers decision state.
- Why it desyncs / breaks MP: gated off in MP today. If the `is_multiplayer()` gate were removed, host (local faction eligible) would add the decision and clients would not → decision tables (and anything they save) would differ per machine; enacting it also comes from a UI click (decisions system).
- Fix direction: add decisions for every eligible human faction from model data (`is_human()`), and route enactment through a synced UI-trigger path.

### KPER-2 MEDIUM — MP auto-forms the kingdom for human players (no choice)
- **Status:** FIXED (2026-10-30), as Spain's KSPA-2 | Confidence: HIGH
- **Fix:** `src/.../kingdoms/kingdom_persia.lua`, Spain's change with this file's own conditions kept: in MP a human Persian faction holding the 18 regions (Erbil, Baghdad, Basra, Nishapur, Herat, Merv, Hormuz, Zaranj, Pahrah, Hamadan, Tabriz, Ray, Kerman, Bushehr, Shiraz, Yazd, Isfahan, Ahvaz) that is not a member of the Holy Roman Empire (1212's own check here) gets `MP_Choice_Offer(faction, "mpfix_form_empire_persia", {})` at its turn start, or on a capture that completes the regions, instead of forming at once. `Persian_Empire_MP_Choice` forms it on choice 0 if Persia has not formed and that faction still holds the regions; "Not yet" asks again at the next turn start. On formation every Persian faction's panel entry (a priority decision) is removed. The formation itself is 1212's: rename to level 4, the message, and the "the Glorious" nickname for the new leader (read from the model, no kill, so the same on every PC); the Ironman achievement stays SP-only. AI factions and SP are unchanged (an AI faction completing the regions by capture still forms Persia, as in `original/`). As for Spain, `PERSIAN_EMPIRE_REGIONS_OWNED` is one shared value; each candidate's own turn start refreshes it (LOW, no desync). Dilemma rows: `mpfix_form_empire_persia` (ids 7712018-7712020, 7712112-7712113), titled "Restore the Persian Empire", with "Proclaim the Empire!" / "Not yet.".
- **MP change (decided UX, as Poland):** a human faction other than the four no longer forms Persia in MP (SP parity: in SP only they get the decision).
- **Reachability:** 1212's MP co-op faction list (`campaign_mp_coop_groups_to_factions`, in `1212compbuild_v2.pack`) has the Ghurids and Ildegizids but not the Hazaraspids or Salghurids, so in MP probably only those two can be human (unverified; harmless, as the code checks `is_human()`). The Ilkhanate's 15 regions are all among Persia's 18, so both offers can't be pending for different humans at once; each answer re-checks its own regions anyway.
- **Proof:** `tests/kingdoms/kingdom_persia_test.lua` (24 tests: Spain's suite case for case, with the HRE-member exclusion, the Hazaraspids as the second human and the Ildegizids asked too, plus the "the Glorious" nickname being the same on machines with different local factions). Against `original/` 18 fail; the 5 that pass are the AI, SP, missing-region and AI-panel cases, which must pass there.
- **Confidence reason:** the mechanism is verified in game with Poland on 2026-10-30, and this code copies Spain's (generated by script, differing only where the originals do). The dilemma's own text rows are not seen in game yet; seeing them would close that.
- **In-game:** not yet tested.
- Where: `original/campaigns/main_attila/kingdoms/kingdom_persia.lua:91-92` (`if cm:is_multiplayer() == true or context:faction():is_human() == false then Persian_Empire_Formed(...)`).
- What: in MP a human who meets the conditions is renamed immediately (`Rename_Faction` → `cm:set_faction_name_override`, `FACTIONS_DFN_LEVEL` update).
- Why it desyncs / breaks MP: deterministic (uses model ownership + synced `is_human()`), so not a desync. Listed as a behaviour difference only; works with 2+ humans (first faction to qualify wins, then listeners are removed).
- Fix direction: none needed for determinism; would need the synced decisions path to restore player choice.

### KPER-3 LOW — nickname side-effect is Lua-only
- Where: `original/campaigns/main_attila/kingdoms/kingdom_persia.lua:121-123`; achievement unlock gated SP at `:104-110`.
- What: `Add_Character_Nickname` only writes the Lua table `CHARACTERS_TO_NICKNAMES` (display state, saved). Deterministic here. See notes/nicknames/nicknames_tracking.md.

### KPER-4 — achievement names the forming faction (1212 25.11.26)
- **Status:** FIXED (2026-11-27, S-003: adopted from 1212 25.11.26) | Confidence: HIGH
- **Fix:** `Persian_Empire_Formed` passes `faction_name` to `Unlock_Achievement("achievement_king_of_kings", ...)` (`src/.../kingdoms/kingdom_persia.lua:142`), so an AI realm forming Persia unlocks nothing. SP only: the call sits in the SP branch, and upstream's `Unlock_Achievement` (`ironman/ironman_achievements.lua:287-290`) returns at once in MP.
- **Proof:** `tests/kingdoms/kingdom_persia_test.lua`, "KPER-4 SP".
- **Confidence reason:** one argument, SP only.
- **In-game:** not yet tested

## Dependencies
- `Has_Required_Regions`, `Rename_Faction` (`common/mk1212_common.lua:566-592`), `FACTIONS_DFN_LEVEL` (saved by `mechanics/mechanics_dynamic_faction_names.lua:366-378`), `Register_Decision`/`Add_Decision`/`Enable_Decision` (mechanics decisions; SP-only).
- Saved state (`*_FACTION`, `*_REGIONS_OWNED`) is persisted consistently; listener registration depends only on the saved `*_FACTION` value, identical on every machine.
