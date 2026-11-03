# mechanics/population/mechanics_population_ui.lua
**MP status:** DISABLED — `Add_Population_UI_Listeners()` is only called from `Add_Population_Listeners()` (`mechanics_population.lua:219`), which is SP-only (`mechanics/main.lua:29,38`). Top-level code only sets globals (`:10-13`).
**Purpose:** Population tooltips, recruitment-panel manpower gating, and manpower spend/refund on recruit, dequeue, disband and general replacement.

## Findings

### POPUI-1 HIGH — Recruit click spends manpower and population on the clicking machine only
- **Status:** FIXED in part (2026-11-04, Population slice B) | Confidence: HIGH (no click reaches state in MP)
- **Fix:** in MP this click changes no state on the clicking PC (`OnComponentLClickUp_Population_UI`, the `_recruitable` branch). TWASE's synced path is slice C (`MP_PLAN.md`). SP is unchanged.
- **Proof:** `tests/mechanics/population/population_enable_test.lua`: one machine using every Population click gives the same model log, state and save as one that didn't. SP's clicks match `original/`.
- **Confidence reason:** HIGH for the desync: the state change is gone in MP. The player cost (no manpower spent without TWASE) is the user's decision (`MP_PLAN.md`).
- **In-game:** not yet tested.
- Where: `original/campaigns/main_attila/mechanics/population/mechanics_population_ui.lua:237-261` (ComponentLClickUp `*_recruitable` -> `Change_Manpower_Region(..., -cost)` at `:249`, queue insert at `:256`).
- Why it desyncs: Host (faction A) clicks recruit; only the host deducts `POPULATION_REGIONS_MANPOWER`/`POPULATIONS` for region R. That changes `CheckArmyReplenishment` bundles (`mechanics_population.lua:389`) and growth/size bundles on the host only -> model desync.
- Fix direction: move the spend to a synced path (UITriggerScriptEvent with faction/region/unit, or a model recruitment event) and apply it on all machines.

### POPUI-2 HIGH — Dequeue refund from a UI click
- **Status:** FIXED in part (2026-11-04, Population slice B) | Confidence: HIGH (no click reaches state in MP)
- **Fix:** in MP this click changes no state on the clicking PC (the `QueuedLandUnit` click returns at once). The queued-unit tooltip skips a missing recruitment entry in MP instead of raising. TWASE's synced path is slice C (`MP_PLAN.md`). SP is unchanged.
- **Proof:** `tests/mechanics/population/population_enable_test.lua`: one machine using every Population click gives the same model log, state and save as one that didn't. SP's clicks match `original/`.
- **Confidence reason:** HIGH for the desync: the state change is gone in MP. The player cost (no manpower spent without TWASE) is the user's decision (`MP_PLAN.md`).
- **In-game:** not yet tested.
- Where: `:262-281` (`QueuedLandUnit` click -> `Change_Manpower_Region(..., +cost)` `:277`, `table.remove` `:280`).
- Why it desyncs: Same as POPUI-1 in reverse. It also indexes `POPULATION_UNITS_IN_RECRUITMENT[cqi]`, which only exists on the recruiting machine (nil index on others, and after reload on a machine whose save lacks it).
- Fix direction: synced event carrying the queue index; validate it against the model.

### POPUI-3 HIGH — Disband refund driven by button click + real-time TimeTrigger + local faction
- **Status:** FIXED in part (2026-11-04, Population slice B) | Confidence: HIGH (no click reaches state in MP)
- **Fix:** in MP this click changes no state on the clicking PC (the `Check_Disbanded_Units` timer returns at once). The `UnitDisbanded` script event still fires locally. Its consumers are the Pope UI's, including `UnitDisbanded_Pope_UI_MP` (`mechanics_pope_ui.lua:130-135`), which only refreshes the crusader panel. That is UI only. TWASE's synced path is slice C (`MP_PLAN.md`). SP is unchanged.
- **Proof:** `tests/mechanics/population/population_enable_test.lua`: one machine using every Population click gives the same model log, state and save as one that didn't. SP's clicks match `original/`.
- **Confidence reason:** HIGH for the desync: the state change is gone in MP. The player cost (no manpower spent without TWASE) is the user's decision (`MP_PLAN.md`).
- **In-game:** not yet tested.
- Where: `:297-304` (`button_tick` "Accept" after `button_disband`/shortcut `:313-315,330`) -> `cm:add_time_trigger("Check_Disbanded_Units", 0.1)` and `cm:trigger_event("UnitDisbanded")` `:299-300`; handler `:360-434` uses `cm:get_local_faction()` (`:362`), `LAST_CHARACTER_SELECTED`/`ARMY_SELECTED_*` (set from local CharacterSelected, `mk1212_common.lua:192-195,272-288`) and `Change_Manpower_Region` (`:395,398,430`).
- Why it desyncs: Only the disbanding player's machine refunds manpower. The 0.1 s real-time delay and the local selection snapshot also make the amount depend on local UI timing. `trigger_event("UnitDisbanded")` fires only locally; it is consumed by Pope UI (`mechanics_pope_ui.lua:67-70,569-575`, ACTIVE in MP but UI-only there).
- Extra bug: `:397` `FindClosestPort(x, y, ...)` uses the loop index `x` and an undefined global `y` -> arithmetic error on nil for at-sea armies.
- Fix direction: refund from a model event (or a synced UI event with the unit list), never from a local TimeTrigger.

### POPUI-4 HIGH — General-replacement re-keys the queue from UI state
- **Status:** FIXED in part (2026-11-04, Population slice B) | Confidence: HIGH (no click reaches state in MP)
- **Fix:** in MP this click changes no state on the clicking PC (the `Update_Force_CQI` timer returns at once). TWASE's synced path is slice C (`MP_PLAN.md`). SP is unchanged.
- **Proof:** `tests/mechanics/population/population_enable_test.lua`: one machine using every Population click gives the same model log, state and save as one that didn't. SP's clicks match `original/`.
- **Confidence reason:** HIGH for the desync: the state change is gone in MP. The player cost (no manpower spent without TWASE) is the user's decision (`MP_PLAN.md`).
- **In-game:** not yet tested.
- Where: `:305-308` (`button_replace_general` stores `LAST_CHARACTER_SELECTED:cqi()`; `button_accept_general` -> TimeTrigger `Update_Force_CQI` 0.5 s) -> `:435-445` rewrites `POPULATION_UNITS_IN_RECRUITMENT` (saved state). `:445` assigns the typo `POPULATION_COMMANDER_TO_REPLACE` (never reset). If the old cqi has no entry, `#nil` at `:438` errors.
- Why it breaks MP: Saved table changes on one machine only (see POP-3).
- Fix direction: re-key from a model event (character replaced or appointed) on all machines.

### POPUI-5 MEDIUM — Recruitment cap is UI-only
- Where: `:334-359` (`Unit_Cards` TimeTrigger disables recruit cards when manpower < cost).
- Why it matters: Not a desync by itself (UI only), but the cap is enforced only on the local UI and only with that machine's (possibly diverged) manpower. The AI is never capped, and a human could bypass it via a queue path that does not go through the card (UNVERIFIED: e.g. the global recruitment or auto-recruit UI). The model never enforces it.
- Fix direction: if a hard cap is needed, enforce it via synced restriction (e.g. `add_restricted_unit_record` per faction on all machines) computed from synced manpower.

## Safe local-only uses
- `:457-458` `cm:get_local_faction()` for the faction-panel population text — UI only, SAFE.
- `:77-81` resets `POPULATION_CURRENT_TOOLTIP_SELECTED` (tooltip cycle index, UI only) on human FactionTurnEnd — SAFE.
- `:130-208`, `:210-236`, `:282-296`, `:462-604` tooltip text/hover/cycle handlers only touch UI components — SAFE. (`:114` references an undefined `population` global in `Population_UI_Get_Growth_Factor`; this function is never called.)

## Dependencies
- `mk1212_common.lua` globals that are local UI state: `LAST_CHARACTER_SELECTED`, `ARMY_SELECTED_TABLE`, `ARMY_SELECTED_STRENGTHS_TABLE`, `ARMY_SELECTED_REGION`, `REGION_SELECTED` (`:16-22,192-195,224-227,272-288`), `Check_Last_Character_Force`, `FindClosestPort`.
- `Round_Number_Text` (`common/ui/mk1212_global_ui.lua:169`), `UI_LOCALISATION`, `REGIONS_NAMES_LOCALISATION`.
- Mutators `Change_Manpower_Region`/`Change_Population_Region` in `mechanics_population.lua:825-841`.
- `UnitDisbanded` custom event consumed by `mechanics_pope_ui.lua:67-70`.
