# mechanics/population/mechanics_population_ui.lua
**MP status:** DISABLED — `Add_Population_UI_Listeners()` is only called from `Add_Population_Listeners()` (`mechanics_population.lua:219`), which is SP-only (`mechanics/main.lua:29,38`). Top-level code only sets globals (`:10-13`).
**Purpose:** Population tooltips, recruitment-panel manpower gating, and manpower spend/refund on recruit, dequeue, disband and general replacement.

## Findings

### POPUI-1 HIGH — Recruit click spends manpower and population on the clicking machine only
- **Status:** FIXED (2026-11-04, Population slices B and C) | Confidence: MEDIUM
- **Fix:** with TWASE on every PC, the click goes through `MP_Send` (`src/.../population/mechanics_population_mp.lua`): `pop_recruit` (character, unit): the handler checks that the character belongs to the sender and that the unit has a population cost. Then it spends in the character's region, unless the faction is a horde or the character is at sea, and adds the unit to the recruitment mirror. Without the path, the click changes nothing (slice B). SP is unchanged.
- **Proof:** `tests/mechanics/population/population_mp_send_test.lua`: host and client clicks give the same log, state and save on both machines. The results match SP's for the same clicks. Senders and data are checked, and nothing is sent without the path. `population_enable_test.lua`: without TWASE, clicks change nothing. SP matches `original/`.
- **Confidence reason:** MEDIUM. The tests drive the real handlers on a fake TWASE network. When a native recruit, disband or replacement lands, relative to the message, is not yet seen in game (slice D).
- **In-game (rig, 2026-11-04, 2 instances, 1 PC): PASSED.** The host and the client each recruited two units and dequeued one (`pop_recruit`, `pop_dequeue`). Each ran on both PCs, and every `D region:` line, `pop=`/`mp=` included, is identical through turn 3 (`TEST_CAMPAIGN.md`, 2026-11-04 20:03). User: it worked. Not yet two real PCs.
- Where: `original/campaigns/main_attila/mechanics/population/mechanics_population_ui.lua:237-261` (ComponentLClickUp `*_recruitable` -> `Change_Manpower_Region(..., -cost)` at `:249`, queue insert at `:256`).
- Why it desyncs: Host (faction A) clicks recruit; only the host deducts `POPULATION_REGIONS_MANPOWER`/`POPULATIONS` for region R. That changes `CheckArmyReplenishment` bundles (`mechanics_population.lua:389`) and growth/size bundles on the host only -> model desync.
- Fix direction: move the spend to a synced path (UITriggerScriptEvent with faction/region/unit, or a model recruitment event) and apply it on all machines.

### POPUI-2 HIGH — Dequeue refund from a UI click
- **Status:** FIXED (2026-11-04, Population slices B and C) | Confidence: MEDIUM
- **Fix:** with TWASE on every PC, the click goes through `MP_Send` (`src/.../population/mechanics_population_mp.lua`): `pop_dequeue` (character, index): the handler refunds the mirror's entry at that index and removes it, as SP does. A dequeue of an entry `UnitTrained` already removed finds nothing. Without the path, the click changes nothing (slice B). SP is unchanged.
- **Proof:** `tests/mechanics/population/population_mp_send_test.lua`: host and client clicks give the same log, state and save on both machines. The results match SP's for the same clicks. Senders and data are checked, and nothing is sent without the path. `population_enable_test.lua`: without TWASE, clicks change nothing. SP matches `original/`.
- **Confidence reason:** MEDIUM. The tests drive the real handlers on a fake TWASE network. When a native recruit, disband or replacement lands, relative to the message, is not yet seen in game (slice D).
- **In-game (rig, 2026-11-04, 2 instances, 1 PC): PASSED.** The host and the client each recruited two units and dequeued one (`pop_recruit`, `pop_dequeue`). Each ran on both PCs, and every `D region:` line, `pop=`/`mp=` included, is identical through turn 3 (`TEST_CAMPAIGN.md`, 2026-11-04 20:03). User: it worked. Not yet two real PCs.
- Where: `:262-281` (`QueuedLandUnit` click -> `Change_Manpower_Region(..., +cost)` `:277`, `table.remove` `:280`).
- Why it desyncs: Same as POPUI-1 in reverse. It also indexes `POPULATION_UNITS_IN_RECRUITMENT[cqi]`, which only exists on the recruiting machine (nil index on others, and after reload on a machine whose save lacks it).
- Fix direction: synced event carrying the queue index; validate it against the model.

- **Fix:** with TWASE on every PC, pressing Disband takes a fresh snapshot of the local faction's selected army, and the accept starts a watch on it, on the sender (`src/.../population/mechanics_population_mp.lua`). Once the army has lost units from that snapshot (compared by key, as SP's diff does), `pop_disband` (character, region, c1..c5) carries the refund. The handler checks the region and that the amounts are whole numbers within a cap, drops a character of another faction, and applies the refund on every PC. A whole army gone refunds its snapshot to its region. After 30 empty checks the watch gives up with a local `script_error`. Without the path no watch starts and nothing is refunded (slice B). SP's own code is untouched. Open: whether SP's `general_character() == LAST_CHARACTER_SELECTED` is ever true in game (`MP_PLAN.md`, slice C).
- **Proof:** `tests/mechanics/population/population_mp_send_test.lua`: host and client clicks give the same log, state and save on both machines. The results match SP's for the same clicks. Senders and data are checked, and nothing is sent without the path. `population_enable_test.lua`: without TWASE, clicks change nothing. SP matches `original/`.
- **Confidence reason:** MEDIUM. The tests drive the real handlers on a fake TWASE network. When a native recruit, disband or replacement lands, relative to the message, is not yet seen in game (slice D).
- **In-game:** not yet tested.
- Where: `:297-304` (`button_tick` "Accept" after `button_disband`/shortcut `:313-315,330`) -> `cm:add_time_trigger("Check_Disbanded_Units", 0.1)` and `cm:trigger_event("UnitDisbanded")` `:299-300`; handler `:360-434` uses `cm:get_local_faction()` (`:362`), `LAST_CHARACTER_SELECTED`/`ARMY_SELECTED_*` (set from local CharacterSelected, `mk1212_common.lua:192-195,272-288`) and `Change_Manpower_Region` (`:395,398,430`).
- Why it desyncs: Only the disbanding player's machine refunds manpower. The 0.1 s real-time delay and the local selection snapshot also make the amount depend on local UI timing. `trigger_event("UnitDisbanded")` fires only locally; it is consumed by Pope UI (`mechanics_pope_ui.lua:67-70,569-575`, ACTIVE in MP but UI-only there).
- Extra bug: `:397` `FindClosestPort(x, y, ...)` uses the loop index `x` and an undefined global `y` -> arithmetic error on nil for at-sea armies.
- Fix direction: refund from a model event (or a synced UI event with the unit list), never from a local TimeTrigger.

- **Fix:** with TWASE on every PC, the replace click remembers the force and its old general. The accept's timer waits until that force has a new general, then sends `pop_replace` (force, old, new). The handler checks that the new general is the sender's and leads that force, and moves the queue as SP does. The selection plays no part. Without the path, nothing happens (slice B).
- **Proof:** `tests/mechanics/population/population_mp_send_test.lua`: host and client clicks give the same log, state and save on both machines. The results match SP's for the same clicks. Senders and data are checked, and nothing is sent without the path. `population_enable_test.lua`: without TWASE, clicks change nothing. SP matches `original/`.
- **Confidence reason:** MEDIUM. The tests drive the real handlers on a fake TWASE network. When a native recruit, disband or replacement lands, relative to the message, is not yet seen in game (slice D).
- **In-game:** not yet tested.
- Where: `:305-308` (`button_replace_general` stores `LAST_CHARACTER_SELECTED:cqi()`; `button_accept_general` -> TimeTrigger `Update_Force_CQI` 0.5 s) -> `:435-445` rewrites `POPULATION_UNITS_IN_RECRUITMENT` (saved state). `:445` assigns the typo `POPULATION_COMMANDER_TO_REPLACE` (never reset). If the old cqi has no entry, `#nil` at `:438` errors.
- Why it breaks MP: Saved table changes on one machine only (see POP-3).
- Fix direction: re-key from a model event (character replaced or appointed) on all machines.

### POPUI-6 LOW — The bundle tooltip hook can fail on hover (1212's own, UI only)
- Where: `OnComponentMouseOn_Population_UI`, `original/.../mechanics_population_ui.lua:197-207`: `oldToolTip` is `splitstr[1]`, which is nil when the hovered tooltip has no text yet, and `:207` concatenates it.
- Seen: rig, 2026-11-04, 3 `SERR` lines on the hovering PC only.
- Why it doesn't matter for MP: UI only, on the hovering PC; it changes no state. The same happens in SP.
- **Status:** FIXED (2026-11-04, user's go-ahead) | Confidence: HIGH
- **Cause, found on fixing:** `SplitString` (`common/mk1212_common.lua`) keeps only pieces followed by the delimiter, so any tooltip with no `||` (or, for the recruitable card, no line break) gave `nil`, not only an empty one.
- **Likely trigger:** 1212 writes the unit card's tooltip back as `name\n\n...Left-click to select.`, with no `||`. A second hover before the engine rebuilds it found no `||`.
- **Fix** (`src/.../mechanics_population_ui.lua`): the unit-card hover and click use `Population_UI_Unit_Card_Tooltip_Base`, which takes the text before `||`, else the text with 1212's own "Used Manpower" and "Left-click to select." lines removed, so a repeated hover gives the same tooltip instead of a longer one (found in review). The recruitable card takes the whole text when it has no line break; once 1212 has written it, it has one.
- **Proof:** `tests/mechanics/population/population_bugs_test.lua`, "POPUI-6": unit card hover and click and the recruitable card with no delimiter (each failed before), and three hovers plus a click on a tooltip that is never rebuilt give the same text each time.
- **Confidence reason:** UI only, on the hovering PC; tooltips with a delimiter are unchanged.
- **In-game:** not yet tested.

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
