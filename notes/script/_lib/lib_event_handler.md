# script/_lib/lib_event_handler.lua
**MP status:** ACTIVE — the shared event dispatcher (`eh`) used by the frontend (frontend_scripted.lua:37) and, through `custom_context`/`event_handler:trigger_event`, by the campaign's custom events. Whether `cm:add_listener` in campaign routes through this file or through the vanilla campaign_manager copy is UNVERIFIED (the vanilla lib is not in `original/`). The dispatch semantics below are what this file implements.
**Purpose:** Listener registry (array), per-event dispatch, non-persistent listener removal, and custom-event triggering with a `custom_context` wrapper.

## Findings

### EH-1 MEDIUM — One listener's error aborts every later listener for that event, on that machine only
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
