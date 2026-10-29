# mechanics/mechanics_plague.lua
**MP status:** ACTIVE — `Add_Plague_Listeners()` is called in MP (`original/campaigns/main_attila/mechanics/main.lua:46`).
**Purpose:** Scripted Black Death: from turn 269 it infects fixed region lists (`REGIONS_1346`…`REGIONS_1352`) and armies standing in them, based on sanitation.

## Findings
### PLAGUE-1 MEDIUM — Only the first two humans get the Black Death message
- **Status:** NOT APPLICABLE (2026-10-29). Attila MP campaigns have at most two players, so `HUMAN_FACTIONS[1]` and `[2]` cover everyone.
- Where: `original/campaigns/main_attila/mechanics/mechanics_plague.lua:100-120` (`HUMAN_FACTIONS[1]` and `HUMAN_FACTIONS[2]` only).
- What: The message event goes to human #1 and, if present, #2. With 3+ humans the rest get nothing.
- Why: multi-human assumption. Deterministic (no desync), since `HUMAN_FACTIONS` is built from the model faction list (`common/mk1212_common.lua:122-126`).
- Fix direction: Loop over all human factions.

## Notes (no finding)
- All infections are driven by `turn_number`, region sanitation/squalor and the model's force lists → deterministic. The RNG (`random_percent`) and kill-character code are commented out (`:45-55`, `:79-81`, etc.). If re-enabled, `cm:model():random_percent` is the model RNG, which is the right one to use.
- `PLAGUE_PHASE` and `REGIONS_TO_PLAGUE_TURNS` are saved and loaded (`:409-421`). `RegionHasPlague` is consumed by Population (`mechanics/population/mechanics_population.lua:573`, SP-only).

## Dependencies
- `HUMAN_FACTIONS` (common), the `REGIONS_13xx` lists, `cm:infect_region_with_plague`, `cm:infect_force_with_plague`.
