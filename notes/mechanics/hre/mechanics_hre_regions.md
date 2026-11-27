# mechanics/hre/mechanics_hre_regions.lua
**MP status:** DISABLED — `mkHRE:Add_Region_Listeners()` is only called from `Add_HRE_Listeners()` (`mechanics/hre/mechanics_hre.lua:33`), which is SP-only (`mechanics/main.lua:28-34`). Save/load callbacks (`:206-220`) run in MP and save empty tables.
**Purpose:** Tracks which HRE regions are inside the empire. It applies expansionism bundles, gains or loses authority when regions are reconquered or lost, and applies the unlawful-territory bundle.

## Findings

### HREG-1 MEDIUM — Region checks run once per human turn
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (same helper as COM-2; the timer path is HREF-2)
- **Fix:** `Check_Regions_In_Empire` at human turn starts uses `MP_Once_Per_Round`.
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_test.lua`, determinism and the SP baseline against `original/`. In-game: not yet (HRE is still off in MP).
- Where: `:44-50`. `Check_Regions_In_Empire` runs on every human `FactionTurnStart`, and also from `GarrisonOccupiedEvent` (`mechanics_hre_factions.lua:387`) and the liberation timer (`mechanics_hre_factions.lua:426`, see HREF-2).
- What: every time it runs, it removes and re-applies the expansionism bundles on all members (`:54-56`, `:102-110`).
- Why it breaks MP: deterministic as long as the timer is fixed. With N humans it runs N times per round. When it is called from the timer (HREF-2), the bundle changes happen at different points in the model sequence on different machines.
- Fix direction: run once per round from a model event.
- **Rebase on 1212 25.11.26 (S-005, 2026-11-27):** upstream added a branch for after reform 9 (`original/.../mechanics_hre_regions.lua:49-52`). At each human's and the emperor's turn start it removes that faction's own expansionism bundles, which also mends old saves. The listener is registered after reform 9 now too (`mechanics_hre.md`). This branch is left per faction, not once per round: each run touches only the faction whose turn it is, from saved state, on every machine. Proof: "S-005: after reform 9 a human's turn start clears its expansionism bundles, the same on both machines". HREG-1, HREG-2 and HREG-5 are re-applied unchanged. `Clear_All_Imperial_Expansion_Effect_Bundles` is new upstream (HRER-6 note).

### HREG-2 MEDIUM — Reconquered/lost messages sent to the local faction
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (as HRE-1)
- **Fix:** Through `Message_Factions` (HRE-1).
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_test.lua`, determinism and the SP baseline against `original/`. In-game: not yet (HRE is still off in MP).
- Where: `:117-137`, `:143-163`.
- What: the message goes to `cm:get_local_faction()`. The authority change at `:139` and `:165` is outside the local check, which is correct. Only the message is local. This is the same UNVERIFIED event-feed question as HRE-1.

### HREG-3 LOW — `pairs()` order when applying bundles
- Where: `:102-110`.
- What: `pairs` over `factions_to_regions_in_empire`, a table built fresh in the same order on every machine, so in practice it iterates the same way. Each bundle targets a different faction, so order does not change the result. Listed only for completeness.

### HREG-4 LOW — `regions_unlawful_territory` is saved but never written
- Where: `:17`, `:209`, `:217`. Dead state. No MP impact.

### HREG-5 LOW — Region owner reads fail on an abandoned region
- Where: `original/.../mechanics_hre_regions.lua:31`, `:70`, `mechanics_hre_factions.lua:348`, `:428`, `mechanics_hre_ui.lua:168`, `:271`, `:442`, `:798`.
- What: `owning_faction():name()` on a null owner. The stopgap abandons regions in MP (STOP-1), so a whole region check or the panel could fail. Razed regions belong to the rebels (`mk1212_common.lua:353`), so razing does not cause this.
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (`is_null_interface` on an owner has precedent in 1212)
- **Fix:** `mkHRE:Region_Owner_Name` returns nil for an abandoned region, and every caller copes. **SP change, bug fix:** the same reads, for abandoned regions only.
- **Proof:** `tests/mechanics/hre/mechanics_hre_enable_test.lua`. In-game: not yet.

## Dependencies
- `mkHRE.regions`, `mkHRE.frankfurt_region_key`, `mkHRE.factions`, `Change_Imperial_Authority`.
