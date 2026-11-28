# mechanics/population/mechanics_population.lua
**MP status:** DISABLED (listeners) — `Add_Population_Listeners()` is only called in the SP branch of `Mechanic_Initializer` (`original/campaigns/main_attila/mechanics/main.lua:29,38`). BUT the file is `require`d unconditionally (`mechanics/main.lua:26`), so its top-level globals and its save/load callbacks (`mechanics_population.lua:904-930`) ARE registered in MP today.
**Purpose:** Per-region, per-class (5 classes) population and manpower simulation; growth applied each faction turn; manpower gates army replenishment via effect bundles; requires the economy/UI/lists sub-files.

## Findings

### POP-1 MEDIUM — Save/load callbacks registered at require time, also in MP
- **Status:** FIXED (2026-11-04, Population slice A) | Confidence: HIGH
- **Fix:** `Add_Population_Listeners` (`src/.../mechanics_population.lua`) sets Population up as for a new game when an MP campaign loads with empty population tables, and `Add_Population_Economy_Listeners(setup)` then applies the size bundles a new game gets. SP is unchanged: the setup still runs only on a new game.
- **Proof:** `tests/mechanics/population/population_model_test.lua`: the setup at load gives the same tables and size bundles as a new game. A save that has population keeps it. Host and client give the same log. SP's new game and load match `original/`.
- **Confidence reason:** HIGH. The crash and its cause (`:802` indexing a missing region) are reproduced and removed, and the setup runs from the first tick on every PC. Population is still off in MP until slice B, so nothing reaches it in game yet.
- **In-game:** not yet tested.
- Noted in review (2026-11-04), none a desync:
  - The setup's technology pass refreshes `FACTION_TURN`'s regions once per researched technology. `FACTION_TURN` is loaded from the save, so it is the same on every PC. It is a one-off cost on the first load.
  - The setup's bundles go out at the first tick of that load. A PC loading such a save alone (a rejoin) would issue them alone. Every PC loading the save together is the S1 assumption (`STATUS.md`).
  - Units already queued in the old save aren't in the recruitment mirror, so `UnitTrained` finds nothing for them. That is the same on every PC.
- Where: `original/campaigns/main_attila/mechanics/population/mechanics_population.lua:904-930` (top level, not inside `Add_Population_Listeners`).
- What: In MP, the 9 population tables stay `{}` (declared at `:48-56`), so each save writes 9 empty-string keys and each load restores empty tables.
- Why it matters for MP: Not a desync today (every machine writes/reads the same empty values). It becomes a problem if Population is turned on for an EXISTING MP save: the loaded tables are empty, `cm:is_new_game()` is false so the init block at `:174-211` is skipped, and the unconditional loop at `:213-216` -> `Update_Faction_Total_Population` (`:802`) indexes `POPULATION_REGIONS_POPULATIONS[region][i]` on nil -> script error. `Add_Population_Economy_Listeners` / `Add_Population_UI_Listeners` (`:218-219`) never run. Same applies to any save from before the mechanic was turned on.
- Fix direction: when enabling, seed missing regions from `POPULATION_REGIONS_STARTING_POPULATIONS` on load (lazy init), and keep the save/load path identical for every machine.

### POP-2 HIGH — Manpower/population state is mutated from UI-only code (via mechanics_population_ui.lua) and then drives model effect bundles here
- Where: `Change_Manpower_Region` / `Change_Population_Region` `:825-841` are called from `mechanics_population_ui.lua:249,277,395,398,430` (ComponentLClickUp / TimeTrigger, local only). This file then reads the diverged values in `CheckArmyReplenishment` `:386-391` (applies/removes `mk_bundle_population_no_replenishment*` with `cm:apply_effect_bundle_to_characters_force` at `:347-348,362,389`) and in growth `Apply_Region_Growth_Factionwide` `:714-788`.
- What: Recruiting a unit deducts manpower AND population (`Change_Manpower_Region` also calls `Change_Population_Region`, `:840`) only on the machine that clicked.
- Why it desyncs: Host (faction A) recruits a unit in region R: host's `POPULATION_REGIONS_MANPOWER[R]` drops by e.g. 130, client's does not. Next `CharacterTurnStart` on R's armies, the host applies `mk_bundle_population_no_replenishment` and the client does not -> model desync. Population totals then diverge and feed growth (`math.ceil(pop*rate)`) and the population-size effect bundles in `mechanics_population_economy.lua:67-84`.
- Fix direction: drive manpower spending from model events (UnitTrained / recruitment-queued model event, or a synced UITriggerScriptEvent carrying faction+region+unit) so all machines apply the same delta.

### POP-3 HIGH — `POPULATION_UNITS_IN_RECRUITMENT` is built per machine and saved
- Where: populated by UI at `mechanics_population_ui.lua:252-256,280,436-444`; consumed here at `:267-301` (BattleCompleted), `:315,329` (Character turn start/end), `:532-548` (UnitTrained); saved at `:914`, loaded at `:928`.
- What: Recruitment queue mirror keyed by general cqi, filled only on the clicking machine.
- Why it breaks MP: The table differs per machine, so each machine's save contains a different value; after a reload, refund-on-dequeue (`ui.lua:262-281`) uses a queue index into a list that may not exist on that machine (nil index -> error) or refunds a different unit. Not itself an effect-bundle desync, but it carries the POP-2 divergence across saves.
- Fix direction: rebuild the queue mirror from synced events only, or drop it and refund from the model.

### POP-4 MEDIUM — Float state persisted through `tostring` (14 significant digits)
- Where: `SavePopulationNumbersTable` `:932-940` saves `POPULATION_FACTION_TECH_BONUSES` (sums of 0.0025/0.005/0.002/... from `mechanics_population_lists.lua:844-891`) and `POPULATION_REGIONS_GROWTH_RATES`; loaded with `tonumber` `:952-968`.
- What: `tostring` in Lua 5.1 uses `%.14g`, so values like `0.0025+0.0025+0.005` do not round-trip bit-exactly.
- Why it matters for MP: All machines load the same save, so they stay in sync with each other. But a continued session and a reloaded session can diverge (`math.ceil(pop * rate)` at `:732,752` flips on near-integer products). If any machine ever continues with in-memory values while another reloads (rejoin), they differ. `GROWTH_RATES` is recomputed before use (`:722`), so only `TECH_BONUSES` matters for logic.
- Fix direction: store tech bonuses as integer basis points (e.g. 25 = 0.0025) or recompute from `POPULATION_FACTION_TECH_RESEARCHED` on load.

### POP-5 MEDIUM — `pairs()` order decides float accumulation order of tech bonuses
- **Status:** FIXED (2026-11-04, Population slice A) | Confidence: HIGH
- **Fix:** in MP, `Check_Technologies_Population` iterates over sorted keys (`population_pairs`). SP keeps `pairs`, so its float sums are unchanged.
- **Proof:** `tests/mechanics/population/population_model_test.lua`, "O1 (POP-5)": the technology table rebuilt with a different `pairs` order gives the same log, bonuses and researched list. Before the fix the researched list's order differed.
- **Confidence reason:** HIGH. The order no longer depends on how the table was built.
- **In-game:** not yet tested.
- Where: `Check_Technologies_Population` `:854-866` (`pairs(POPULATION_TECHNOLOGIES_TO_GROWTH)`, `+ v[i]` at `:858`, `table.insert` at `:861`).
- What: At new game (`:198`) several techs can be added in one call; the float sum order follows hash order.
- Why it matters for MP: Same binary + same table constructor gives the same order on every machine, so it is deterministic in practice (no desync seen). Fragile: float addition is not associative, so any machine-specific table history would change the last bit. Low practical risk; flag for the fix together with POP-4 (integer math removes it).
- Fix direction: iterate sorted keys, or use integer math.

### POP-9 MEDIUM — The raiding cleanup at a human's turn start follows `pairs` order (O1)
- **Status:** FIXED (2026-11-04, Population slice A) | Confidence: HIGH
- Where: `FactionTurnStart_Population` `:234-249` (`pairs(POPULATION_REGIONS_CHARACTERS_RAIDING)`): each entry removes stale raiders and recomputes its region's growth, which re-applies `mk_bundle_population_bundle_region` (POP-8).
- Why it matters for MP: the bundles are applied in `pairs` order. That order comes from how the table was built, and a table rebuilt from a save, or built in a different order, iterates differently (PLAYBOOK O1). The end state is the same, but the command order isn't.
- **Fix:** in MP the loop iterates over sorted keys (`population_pairs`). SP keeps `pairs`. `Compute_Region_Growth`'s own raiding loop (`:694`) only subtracts the same constant per match, so its order can't change the result. It is left as is.
- **Proof:** `tests/mechanics/population/population_model_test.lua`, "O1: the raiding cleanup": two machines whose raiding tables iterate differently give the same log and state. Before the fix the bundle order differed.
- **Confidence reason:** HIGH. The order no longer depends on the table.
- **In-game:** not yet tested.

### POP-6 MEDIUM — Runtime errors in listeners (deterministic, but they abort the handler)
- Where: `RegionRebels_Population` `:507-508` calls `toupper(...)`, which is not defined anywhere in `original/` (grep: no `function toupper`), so the RegionRebels listener errors on the first iteration and does nothing. `CharacterTurnEnd_Population` `:333` `not a == b` is always false (precedence bug), so raiders are never cleared there. `CheckArmyReplenishment` `:382` overwrites (`=`) instead of summing cost per class. `Apply_Region_Growth_Factionwide` `:735` checks the pre-update alias (works only because it is the same table).
- Why it matters for MP: Same on every machine, so no desync. Listed because a fix-and-enable pass will change behaviour (e.g. fixing `toupper` turns on rebellion losses).
- Fix direction: fix while enabling, with tests.
- **Status:** FIXED (2026-11-04, user's go-ahead; this reverses the 2026-11-04 "leave as in SP" in `MP_PLAN.md`) | Confidence: HIGH
- **Fix** (`src/.../mechanics_population.lua` unless noted):
  - `RegionRebels_Population`: `math.floor` instead of the undefined `toupper`, as 1212's other losses round (`* 0.95`, `* 0.80`). A rebellion now costs the region 5% of each class's population and manpower.
  - `CharacterTurnEnd_Population`: `region():name() ~= raided region` instead of `not a == b`, so a raider who left the raided region is cleared at turn end, as at turn start.
  - `CheckArmyReplenishment`: the missing manpower is summed per class (`+`), so the army needs enough for all its damaged units of a class, not only the last one.
  - Disband at sea (SP, `mechanics_population_ui.lua`, `Check_Disbanded_Units`): `FindClosestPort` gets the general's own position instead of the loop index `x` and an undefined `y`. MP's disband (`mechanics_population_mp.lua`) refunds at sea to the same port, sent in the message, where it refunded nothing before.
  - Still open, as in 1212: a faction with no region disbanding at sea errors in `FindClosestPort` (`home_region()` is a null interface). In MP that is caught by the watch's `pcall`, reported locally, and nothing is sent.
  - `Apply_Region_Growth_Factionwide`'s alias (`:735` in `original/`) is the same table, so it is not a bug and is left.
- **SP change, deliberate (bug fixes):** rebellions cost population, raiders clear at turn end, replenishment is blocked more often (any class short of the army's total), and a disband at sea refunds to the closest own port (the home region if there is none).
- **Proof:** `tests/mechanics/population/population_bugs_test.lua` ("POP-6": rebellion loss, raider at turn end, replenishment sum, SP disband at sea) and `population_mp_send_test.lua` ("POP-6: a disband at sea ... on every machine"). Each failed before. The SP disband test needs the mock's `stable_interfaces` (SP's disband only diffs the army when the general compares equal to the selection, which the engine's objects are assumed to do, `MP_PLAN.md` slice D).
- **Confidence reason:** each is a plain code bug with the intent visible in the code next to it; model state only. The SP disband line rests on the `==` assumption above, which only decides whether that line is reached.
- **In-game:** not yet tested.

### POP-10 LOW — The character turn-start and turn-end listeners fail for a character with no region (1212's own)
- Where: `CharacterTurnStart_Population` and `CharacterTurnEnd_Population`, `original/.../mechanics_population.lua:314` and `:328`: `context:character():region():owning_faction()`. For a character with no region (at sea), `region()` is a null interface, which has no `owning_faction`.
- Seen: rig, 2026-11-04, 378 + 322 `SERR` lines over turns 1-3, identical on both PCs. The same with `ForceAdoptsStance_Population` (`:516` in `src/`, `general:region():name()` for a force at sea): 12 on 2026-11-04 20:36, identical on both PCs.
- What it skips: the rest of that handler, i.e. the recruitment-mirror and raiding cleanup for that character. `CheckArmyReplenishment` runs first, so replenishment is unaffected.
- Why it doesn't matter for MP: model state only, the same on every PC, and the same in SP (Population has always run there). A fix changes what is cleaned up, so it needs a deliberate decision and an SP regression test, as POP-6.
- **Status:** FIXED (2026-11-04, user's go-ahead) | Confidence: HIGH
- **Fix:** a character with no region (`has_region() == false`) has his recruitment and raid entries cleared and the handler ends there, at turn start and turn end. 1212's rule clears the recruitment entry outside the character's own region, and no raid is possible at sea. `ForceAdoptsStance_Population` clears the raid entry for a force at sea and returns, so no raid is recorded there and no growth is recomputed for a region it is not in.
- **SP change, deliberate (bug fix):** the cleanup now happens for characters at sea, where 1212's handler errored before reaching it. About 230 `SERR` per turn should go from the logs.
- **Proof:** `tests/mechanics/population/population_bugs_test.lua`, "POP-10" (both character events, SP and MP, and the stance change). The mock now gives a character at sea a null region, as the engine does.
- **Confidence reason:** the error is gone and model state only; what the engine does with a queue at sea is not checked, but the clear follows 1212's own "not in own region" rule.
- **In-game:** not yet tested. A rig log should show no POP-10 `SERR`.

### POP-11 — 1212 25.11.26's settlement limit, taken into our copy (S-006)
- Where: `original/.../mechanics_population.lua:40` (`POPULATION_REGION_LIMIT = 1000001`), `:630` (no growth at the limit), `:788` and `:866` (`Enforce_Population_Limit_Region` after each region's growth and after `Change_Population_Region`), `:796-822` (the function), `:841` (`Unlock_Achievement(..., faction:name())`).
- MP: model state only. The scale is a float division and `math.floor`, the same on every PC; the largest class is found in index order (ties go to the lowest index), so there is no `pairs` order. It runs from `FactionTurnStart` growth and from the population changes, which MP already reaches through synced paths (POP-2/3, `MP_Send`).
- **Status:** FIXED (rebase, 2026-11-27) | Confidence: HIGH
- **Fix:** upstream's five changes taken verbatim into `src/`, over POP-1/5/6/9/10 and the `has_region()` guards, which stay. `src/` now differs from the new `original/` only by our MP layer and the recorded bug fixes.
- **Proof:** `tests/mechanics/population/population_limit_test.lua`: a region above the limit is scaled to the same numbers on host and client at growth (log and draws equal), the exact split (rounding to the largest class, manpower within population), a change past the limit is held to it, a region under it is untouched, and SP growth above the limit matches the new `original/`.
- **Confidence reason:** upstream's code unchanged, pure arithmetic in index order, tested on two machines and against SP.
- **In-game:** not yet tested. Only a settlement past 1,000,001 shows it.

### POP-12 LOW — The loot and sack decisions fail for a character with no region (1212's own)
- **Where:** `CharacterPerformsOccupationDecisionLootSack_Population` (`mechanics_population.lua:479`, `original/` the same): `SackExploitCheck_Population(context:character():region():name())`. The line before it says the character's own region may be wrong at sea or across a strait, and takes the closest region from the position instead; the exploit check still asked the character's own region.
- **Seen:** rig 2026-11-28 14:04, 3 `SERR` on turn 4 (`mk_fact_aragon`), identical on both PCs: `attempt to call method 'name' (a nil value)`.
- **Status:** FIXED (2026-11-28) | Confidence: MEDIUM
- **Fix:** a character with no region (`has_region() == false`, as POP-10) uses the closest region's key for the check. SP: where 1212's handler stopped with the error (no 20 % cut, no growth recompute, no total update), it now does the cut once per region, as it does for a character that has a region. Bug fix, recorded.
- **Proof:** `tests/mechanics/population/population_bugs_test.lua`, "POP-12" (loot and sack: `original/` raises, ours cuts the closest region by 20 % once, and a second sack of it does not cut again).
- **Confidence reason:** why `region()` was empty there is not known (the log has no position); `has_region()` is the engine's own test, as in POP-10.
- **In-game:** not yet tested.

### POP-7 LOW — `is_human()` checks are model state (deterministic), but run once per human
- Where: `:233` (raider cleanup on human `FactionTurnStart`), `:535` (UnitTrained only tracks human recruitment).
- What/why: `is_human()` is the same on all machines, so it is fine. With 2+ humans the raider cleanup just runs more often (harmless). AI recruitment never spends manpower (only the UI path does), so the cap is a human-only UI rule, not a model rule.
- Fix direction: none for determinism; note for design.

### POP-8 LOW — Effect bundle re-applied inside a "compute" function
- Where: `Compute_Region_Growth` `:707` calls `cm:apply_effect_bundle_to_region` every time it runs, including from `Refresh_Region_Growths_Population` `:869-899` (uses global `FACTION_TURN`, `:887`, not the faction that researched) and from UI-adjacent recomputes.
- Why it matters: Idempotent and all callers here are model events, so no desync. Any future call of `Compute_Region_Growth` from a UI path would become a state change on one machine.
- Fix direction: separate the pure calculation from the bundle re-apply.

### Save-data size/format
- 9 keys, each a single `,`/`;`-delimited string built with `pairs` (`:932-950`, `mk1212_common.lua:763-797`). 187 regions (`mechanics_population_lists.lua:44`, matches `REGIONS_NAMES_LOCALISATION`), so populations/manpower are about 8-10 KB each; `POPULATION_REGIONS_GROWTH_FACTORS` (UI text such as `buildings_1#0.5#@...`) is the largest, roughly 40-60 KB (estimate). The key order in the string differs by hash order, but load parses back into a hash, so that is harmless. Growth-factor strings are UI-only and need not be saved.

## Safe local-only uses
- None in this file (the local-faction uses are in `mechanics_population_ui.lua`).

## Dependencies
- `mk1212_common.lua`: `FindClosestRegion`/`FindClosestPort` (`:369,409`), `SackExploitCheck_Population` (`:636`, uses saved `SACKED_SETTLEMENTS2`), `DeepCopy` (`:905`), `FACTION_TURN`, `SaveKeyPairTable(s)`/`LoadKeyPairTable(s)` (`:763-815`), `SplitString`, `HasValue`.
- `mechanics_plague.lua:399` `RegionHasPlague` and `PLAGUE_PHASE` (Plague is ACTIVE in MP), `mkHRE` (HRE is disabled in MP).
- `IRONMAN_ENABLED` / `Unlock_Achievement` (`:805-807`).
- External callers (all currently MP-disabled): `mechanics_hre_decrees.lua:133,159` (`Refresh_Region_Growths_Population(true)`), `mechanics_hre_reforms.lua:202-210` and `mechanics_annex_vassals.lua:132-141` (`if POPULATION_REGIONS_POPULATIONS then` is always true because the global is `{}` even when Population is off, so those paths run economy code on empty tables), `mechanics_hre_ui.lua:171-172,817`.
