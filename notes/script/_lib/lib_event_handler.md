# script/_lib/lib_event_handler.lua
**MP status:** ACTIVE — the shared event dispatcher (`eh`) used by the frontend (frontend_scripted.lua:37) and, through `custom_context`/`event_handler:trigger_event`, by the campaign's custom events. Whether `cm:add_listener` in campaign routes through this file or through the vanilla campaign_manager copy is UNVERIFIED (the vanilla lib is not in `original/`). The dispatch semantics below are what this file implements.
**Purpose:** Listener registry (array), per-event dispatch, non-persistent listener removal, and custom-event triggering with a `custom_context` wrapper.

## Findings

### EH-1 MEDIUM (E1) — One listener's error aborts every later listener for that event, on that machine only
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** `src/script/_lib/lib_event_handler.lua` (1212's copy of the dispatcher):
  - `event_callback` runs each listener under `pcall`;
  - a listener's condition runs under `pcall` too (`event_handler:check_condition`), and an erroring condition counts as no match;
  - errors are reported, with the listener name, the event and the failing listener's own stack trace (`xpcall` with `debug.traceback` where `debug` exists), through `script_error` and 1212's `dev.log`. Reporting can never raise. The helpers are local.
  - Custom events (`trigger_event`) go through the same dispatcher, so they are protected too.

  This applies in SP and MP (user decision, 2026-10-29), and in every place the 1212 dispatcher is used: campaign, frontend and the Las Navas battle script.
- **Proof:** `tests/script/_lib/lib_event_handler_test.lua`, which runs the real dispatcher:
  - an erroring listener no longer stops the later ones;
  - a machine where one listener fails still runs every other listener;
  - an erroring condition is no match and does not stop the event;
  - error-free behaviour is unchanged (order, non-persistent removal, a listener added during dispatch runs from the next dispatch);
  - custom events are protected, and a failing reporter is contained.

  Against `original/`, the error escapes the dispatcher and the later listeners never run.
- **Confidence reason:** the cause is fully understood, and the test exercises the real `event_callback`.
- **Assumption:** `script_error` only `print`s. Whether that reaches a log file in retail Attila is UNVERIFIED, so errors are also written to 1212's `dev.log`, which only writes when 1212 logging is on.
- **What it does not do:** the failing listener itself still stops partway. If that error happens on one machine only, that listener's own changes can still differ between machines. The fix limits a one-machine error to its own listener; it does not remove it.
- **SP change (deliberate):** after an error, SP now runs the remaining listeners for that event, which 1212 used to skip.
- **In-game:** not yet tested
- Where: `original/script/_lib/lib_event_handler.lua:119-158` (`event_callback`: collects matching callbacks, then calls `callbacks_to_call[i](context)` at `:156` with no `pcall`)
- What: callbacks run in registration order inside one Lua call. A runtime error in callback *i* skips *i+1..n*.
- Why it breaks MP: if an error happens on only one machine (UI-touching code inside a model-event listener, nil from a per-machine global like `LAST_CHARACTER_SELECTED`/`REGION_SELECTED`, local-file reads, the reload-only nil errors in vassal tracking VAS-2), the later gameplay listeners for that same event (`FactionTurnStart`, `BattleCompleted`, ...) run on the other machines but not this one, which is a desync. Registration order is set by `start_game_all_factions` (mk1212_start.lua:54-73), so the Stopgap/Discord/Slots/Common listeners precede Mechanics/Story/etc.
- Fix direction: wrap each callback in `pcall` (log the error but continue). That keeps the remaining listeners consistent even when one fails.

### EH-2 LOW — Non-persistent listeners are removed before callbacks run, in an order that depends on the condition
- Where: `:131-145`
- What: `condition(context)` is evaluated for every listener before any callback, and `to_remove` listeners are cleaned first. This is deterministic given an identical registration order. It is noted because conditions must not read per-machine state, or a one-shot listener would be consumed on one machine but not another.

### EH-3 LOW — `event_handler:new` returns an undefined `eh` when called twice
- Where: `:21-23` returns global `eh` (not `__event_handler`). Harmless when `eh` is the global set by the frontend; noted only.

## Dependencies
- `events` table (lua_scripts/events.lua, which declares the custom MK1212 events `FactionReligionConverted`, `FactionUnvassalized`, `FactionVassalized`, `RegionResettled`, `UnitDisbanded`), `lua_scripts/dev.lua`.
