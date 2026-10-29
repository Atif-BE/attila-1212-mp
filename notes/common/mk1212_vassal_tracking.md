# common/mk1212_vassal_tracking.lua
**MP status:** ACTIVE — `Add_MK1212_Vassal_Tracking_Listeners()` is called from `Common_Initializer` with no MP gate (common/main.lua:32); the save/load callbacks register at require time (`:304-314`).
**Purpose:** Keeps `FACTIONS_TO_FACTIONS_VASSALIZED` (master → vassal list), since Attila has no vassal query, and fires custom `FactionVassalized` / `FactionUnvassalized` events.

## Findings

### VAS-1 CRITICAL (timing UNVERIFIED) — Vassal state is mutated from real-time `TimeTrigger`s and shared single-slot locals
- Where: `original/campaigns/main_attila/common/mk1212_vassal_tracking.lua:110-121` (`liberator = ...; cm:add_time_trigger("vassal_check", 0.1)`), `:123-125` (`vassal = ...`), `:127-131` (`proposer/recipient = ...; cm:add_time_trigger("diplo_vassal_check", 0.5)`), handler `:175-217` (mutates `FACTIONS_TO_FACTIONS_VASSALIZED`, calls `Faction_Vassalized` → `cm:trigger_event("FactionVassalized", ...)`); locals `:12-15`.
- What: model events stash data in four file-local variables. A wall-clock timer 0.1 s or 0.5 s later reads `liberator_faction:allied_with(...)` and the stash, then updates the table and fires events.
- Why it desyncs: during the AI turn, several diplomatic events can fire within 0.5 s. Each one overwrites `proposer`/`recipient`/`vassal`, and the check sees whatever survived. Which events fall inside the window depends on each machine's processing speed. So machine A can record `X vassal of Y` while machine B does not, or records a different pair. The `allied_with` read at `:180` likewise sees the model at a machine-dependent moment. The diverged table feeds MP-active logic: `mechanics/pope/mechanics_pope_crusades.lua:925-926` (crusade ally selection), plus `ironman_achievements.lua:222-224`, `mechanics_hre_*` (SP-only). Whether `TimeTrigger` fires in step on every MP machine is UNVERIFIED. If it does not, the table can diverge regardless of event bursts.
- Fix direction: resolve the vassal relationship synchronously inside the model event (or at the next `FactionTurnStart`, from model queries), with no timers and with queued, not single-slot, pending data.

### VAS-2 MEDIUM — After a reload, factions with no vassals have `nil` entries, so listeners throw
- Where: new game fills `{}` for every faction (`:70-87`). The load at `:306` uses `LoadKeyPairTables`, which drops empty lists (common/mk1212_common.lua:871-873). After a load, `:115` `table.insert(FACTIONS_TO_FACTIONS_VASSALIZED[liberating_faction_name], ...)` and `:136` `#FACTIONS_TO_FACTIONS_VASSALIZED[faction_name]` (in `FactionLeaderDeclaresWar`) error with nil for any faction that had no vassals at save time.
- Why it breaks MP: behaviour differs between a continuous session and a reloaded one (errors leave vassal entries stale, and also abort later listeners for the same event, see notes/script/_lib/lib_event_handler.md). If one machine reloaded and another did not, they diverge.
- Fix direction: nil-guard (`or {}`) at every access, or persist empty lists.

### VAS-3 LOW — `Vassal_Make_Peace_With_Other_Vassals` never makes peace
- Where: `:286-299`, `:294` `HasValue(FACTIONS_TO_FACTIONS_VASSALIZED[faction:name()], current_faction)` compares name strings against a faction object, so it is always false and `cm:force_make_peace` (`:295`) never runs. Deterministic dead branch; noted so a "fix" does not suddenly introduce peace treaties.

### VAS-4 LOW — `Get_Vassal_Overlord` returns the first `pairs()` match
- Where: `:262-272`
- What: if a vassal ever appears under two masters (possible via the TimeTrigger races in VAS-1, or via `Faction_Vassalized(... add_to_table=false)` paths), the returned master depends on `pairs` order, which can differ per machine. Consumer: `mechanics/hre/mechanics_hre_elections.lua:535` (SP-only), `:154` here (FactionLeaderDeclaresWar).
- Fix direction: iterate sorted keys, or guarantee uniqueness.

## Dependencies
- `FACTIONS_TO_FACTIONS_VASSALIZED_START` (mechanics/mechanics_lists.lua:153), `FACTIONS_VASSALIZED_DELAYS`, `Get_Vassal_Currently_Annexing`, `Stop_Annexing_Vassal` (mechanics/mechanics_annex_vassals.lua, which is required in MP although its listeners are SP-only), `HasValue`, `LoadKeyPairTables`/`SaveKeyPairTables` (common).
