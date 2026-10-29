# common/mk1212_vassal_tracking.lua
**MP status:** ACTIVE — `Add_MK1212_Vassal_Tracking_Listeners()` is called from `Common_Initializer` with no MP gate (common/main.lua:32); the save/load callbacks register at require time (`:304-314`).
**Purpose:** Keeps `FACTIONS_TO_FACTIONS_VASSALIZED` (master → vassal list), since Attila has no vassal query, and fires custom `FactionVassalized` / `FactionUnvassalized` events.

## Findings

### VAS-1 CRITICAL (timing UNVERIFIED) — Vassal state is mutated from real-time `TimeTrigger`s and shared single-slot locals
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** in MP, `FactionBecomesLiberationVassal`, `FactionSubjugatesOtherFaction` and `PositiveDiplomaticEvent` queue `{kind, keys...}` entries in model order (`src/.../common/mk1212_vassal_tracking.lua` `pending_vassal_events`). No timers are used. `Resolve_Pending_Vassal_Events` runs them at the start of the next `FactionTurnStart`/`FactionTurnEnd` (any faction). It first does the liberation alliance check for the named vassal. Then it matches each subjugation to a positive diplomatic event in the same window: the one from the subjugating faction if there is one, otherwise the latest one to the vassal (what the original's overwritten `proposer` gave). The queue is saved as `VASSAL_TRACKING_PENDING_EVENTS`; old saves have no key and load with nothing pending. SP keeps the original timers unchanged.
- **Proof:** `tests/common/mk1212_vassal_tracking_test.lua`:
  - the same turn gives identical logs whether timers fire early or late. Against `original/`, the slow machine loses `sub→tgt`, never fires `FactionVassalized lib vas`, and hits a Lua error;
  - no time trigger is queued in MP;
  - a mid-turn save/load gives the same result;
  - an unrelated treaty doesn't make the wrong master;
  - subjugation before or after the diplomatic event;
  - resolution at `FactionTurnStart` as well;
  - the SP log matches the original.
- **Confidence reason:** the timers are gone, so the fix holds whatever the answer to Q1. The order of the model events used is the only input. The engine's order and context of `FactionSubjugatesOtherFaction` vs `PositiveDiplomaticEvent` is inferred from the original code, but every order is handled.
- **Deliberate MP-only differences:** 1212's table and the `FactionVassalized` event now update at the end of the current faction's turn, not 0.1–0.5 s after the action. The game's own vassalage (treaty, diplomacy panel, map) is immediate as before. Until then a liberated ally is still listed. A subjugation and its diplomatic event that straddle a turn boundary are never paired (rare). Revisit the timing when Annex Vassals is enabled in MP; it is the only `FactionVassalized` consumer. If Q9 shows the alliance is already set when the event fires, liberations can resolve at the event itself.
- **In-game:** MP session 2026-10-30 (2 PCs, co-op, host Lesser Poland, tracer v7): the test-trigger's `force_make_vassal` (France over Bohemia, turn 7) was followed on both PCs by `FactionSubjugatesOtherFaction`, not at once but later in that turn (just before Austria's `FactionAboutToEndTurn`), at the same point in both logs. No `FactionVassalized` was raised for it, the same on both PCs (why is not checked: possibly no paired `PositiveDiplomaticEvent` for a forced vassal). Earlier, 1212's own `FactionUnvassalized` (turn 6, Denmark) was missed by the tracer (fixed in v8).
- Where: `original/campaigns/main_attila/common/mk1212_vassal_tracking.lua:110-121` (`liberator = ...; cm:add_time_trigger("vassal_check", 0.1)`), `:123-125` (`vassal = ...`), `:127-131` (`proposer/recipient = ...; cm:add_time_trigger("diplo_vassal_check", 0.5)`), handler `:175-217` (mutates `FACTIONS_TO_FACTIONS_VASSALIZED`, calls `Faction_Vassalized` → `cm:trigger_event("FactionVassalized", ...)`); locals `:12-15`.
- What: model events stash data in four file-local variables. A wall-clock timer 0.1 s or 0.5 s later reads `liberator_faction:allied_with(...)` and the stash, then updates the table and fires events.
- Why it desyncs: during the AI turn, several diplomatic events can fire within 0.5 s. Each one overwrites `proposer`/`recipient`/`vassal`, and the check sees whatever survived. Which events fall inside the window depends on each machine's processing speed. So machine A can record `X vassal of Y` while machine B does not, or records a different pair. The `allied_with` read at `:180` likewise sees the model at a machine-dependent moment. Readers of the table: in MP only this file (`FactionLeaderDeclaresWar` and the turn-boundary unvassalize check). `mechanics/pope/mechanics_pope_crusades.lua:925-926` (crusade ally selection) is SP-only (`mechanics/pope/mechanics_pope.lua:53-54`), and so are `ironman_achievements.lua:222-224`, `mechanics_annex_vassals.lua` and `mechanics_hre_*`. So the MP impact today is a machine-local Lua error and a diverged hidden table, which blocks enabling Annex/HRE/Crusades in MP. Whether `TimeTrigger` fires in step on every MP machine is UNVERIFIED. If it does not, the table can diverge regardless of event bursts.
- Fix direction: resolve the vassal relationship synchronously inside the model event (or at the next `FactionTurnStart`, from model queries), with no timers and with queued, not single-slot, pending data.

### VAS-2 MEDIUM (S1) — After a reload, factions with no vassals have `nil` entries, so listeners throw
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** `FactionBecomesLiberationVassal_Vassal_Tracking` and `FactionLeaderDeclaresWar_Vassal_Tracking` create the missing `{}` entry first, as `FactionTurnStartEnd_Vassal_Tracking` already did. These were the only two unguarded accesses; the rest go through `HasValue`, existing guards, or a list found by `Get_Vassal_Overlord`. The save format is unchanged.
- **Proof:** `tests/common/mk1212_vassal_tracking_test.lua`, in MP and in SP. A machine that saved and reloaded gives the same log as one that kept running, for a liberation and for a vassal declaring war on its master. Against the previous code, the reloaded machine raises a listener error: the vassal is never recorded, or stays listed after the war.
- **Confidence reason:** the cause is fully understood (`LoadKeyPairTables` drops empty lists, `common/mk1212_common.lua:871`), and the test runs the real save/load callbacks.
- **SP change (bug fix):** after loading a save, SP no longer errors in these two listeners. Vassals are recorded and released as in a session that was never reloaded.
- **In-game:** not yet tested
- Where: new game fills `{}` for every faction (`:70-87`). The load at `:306` uses `LoadKeyPairTables`, which drops empty lists (common/mk1212_common.lua:871-873). After a load, `:115` `table.insert(FACTIONS_TO_FACTIONS_VASSALIZED[liberating_faction_name], ...)` and `:136` `#FACTIONS_TO_FACTIONS_VASSALIZED[faction_name]` (in `FactionLeaderDeclaresWar`) error with nil for any faction that had no vassals at save time.
- Why it breaks MP: behaviour differs between a continuous session and a reloaded one (errors leave vassal entries stale, and also abort later listeners for the same event, see notes/script/_lib/lib_event_handler.md). If one machine reloaded and another did not, they diverge.
- Fix direction: nil-guard (`or {}`) at every access, or persist empty lists.

### VAS-3 LOW — `Vassal_Make_Peace_With_Other_Vassals` never makes peace
- Where: `:286-299`, `:294` `HasValue(FACTIONS_TO_FACTIONS_VASSALIZED[faction:name()], current_faction)` compares name strings against a faction object, so it is always false and `cm:force_make_peace` (`:295`) never runs. Deterministic dead branch; noted so a "fix" does not suddenly introduce peace treaties.

### VAS-4 LOW (O1) — `Get_Vassal_Overlord` returns the first `pairs()` match
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** `Get_Vassal_Overlord` walks the master keys in sorted order, so the alphabetically first master wins for a vassal listed twice.
- **Proof:** `tests/common/mk1212_vassal_tracking_test.lua`, "overlord ... does not depend on pairs() order". The scenario's `pairs` is swapped for forward and reverse key order. Both the direct result and the `FactionLeaderDeclaresWar` release path must match. Against the previous code, the overlord came out as `lib` on one machine and `sub` on the other.
- **Confidence reason:** no `pairs` order reaches a decision any more. The sort is over faction key strings only.
- **SP change:** only when a vassal is listed under two masters (already an inconsistent table). The master picked is now the alphabetically first one rather than an arbitrary one.
- **In-game:** not yet tested
- Where: `:262-272`
- What: if a vassal ever appears under two masters (possible via the TimeTrigger races in VAS-1, or via `Faction_Vassalized(... add_to_table=false)` paths), the returned master depends on `pairs` order, which can differ per machine. Consumer: `mechanics/hre/mechanics_hre_elections.lua:535` (SP-only), `:154` here (FactionLeaderDeclaresWar).
- Fix direction: iterate sorted keys, or guarantee uniqueness.

## Dependencies
- `FACTIONS_TO_FACTIONS_VASSALIZED_START` (mechanics/mechanics_lists.lua:153), `FACTIONS_VASSALIZED_DELAYS`, `Get_Vassal_Currently_Annexing`, `Stop_Annexing_Vassal` (mechanics/mechanics_annex_vassals.lua, which is required in MP although its listeners are SP-only), `HasValue`, `LoadKeyPairTables`/`SaveKeyPairTables` (common).
