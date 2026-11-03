# mechanics/population/mechanics_population_economy.lua
**MP status:** DISABLED — `Add_Population_Economy_Listeners()` is only called from `Add_Population_Listeners()` (`mechanics_population.lua:218`), which is SP-only (`mechanics/main.lua:29,38`). `Apply_Region_Economy_Factionwide` is also called from `mechanics_hre_reforms.lua:210` and `mechanics_annex_vassals.lua:141`, both MP-disabled too. No top-level code runs except function definitions.
**Purpose:** Applies one population-size effect bundle per region (`mk_bundle_population_size_*`) from total population, on FactionTurnStart and CharacterEntersGarrison.

## Findings

### POPECON-1 HIGH — Size bundles follow population, which UI code changes per machine
- Where: `original/campaigns/main_attila/mechanics/population/mechanics_population_economy.lua:67-84` (`Get_Total_Population_Region` -> remove all size bundles -> apply the first threshold bundle via `cm:apply_effect_bundle_to_region`).
- What: The logic itself is deterministic (integer comparison against `POPULATION_SIZES`, ordered `ipairs`-style loop).
- Why it desyncs if enabled: `POPULATION_REGIONS_POPULATIONS` is changed by UI-only recruit/disband handlers (`mechanics_population_ui.lua:249,277,395,430` via `Change_Manpower_Region` -> `Change_Population_Region`). Once one machine's population crosses a 100k threshold and another's does not, different effect bundles are applied -> model desync.
- Fix direction: no change needed here once the population mutators are synced (see POPUI-1..3).

### POPECON-2 MEDIUM — Errors on regions missing from the population table
- **Status:** RESOLVED (2026-11-04, Population slice B) | Confidence: HIGH
- **Fix:** none needed here. Population now runs in MP, and old MP saves are set up at load (POP-1), so the tables are filled wherever these callers run. HRE's and Annex's MP-only guards were removed (HRED-4, ANNEX-2).
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_test.lua` (HRED-4) and `tests/mechanics/mechanics_annex_vassals_test.lua` (ANNEX-2) expect the population calls in MP.
- **In-game:** not yet tested.
- Where: `:68` -> `Get_Total_Population_Region` (`mechanics_population.lua:819-823`) indexes `POPULATION_REGIONS_POPULATIONS[region_name][1]`.
- Why it matters: If called with empty tables (e.g. from `mechanics_hre_reforms.lua:202-210` / `mechanics_annex_vassals.lua:132-141`, whose guard `if POPULATION_REGIONS_POPULATIONS then` is always true), it errors. Deterministic, but it aborts those handlers when HRE/Annex are turned on in MP without Population.
- Fix direction: callers should check that Population is active (or the region entry exists).

## Dependencies
- `Get_Total_Population_Region` (`mechanics_population.lua:819`), `POPULATION_SIZES`/`POPULATION_SIZES_TO_EFFECT_BUNDLES` (`mechanics_population_lists.lua:893,952`).
