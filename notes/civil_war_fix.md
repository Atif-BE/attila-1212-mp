# civil_war_fix.lua
**MP status:** DISABLED (dead code in SP and MP) — `Add_CivilWarFix_Listeners()` (`civil_war_fix.lua:11`) is never called; grep over `original/` finds only its definition. The file is `require`d last (scripting.lua:140), so its top-level code (the `require("civil_war_string")` data and the global function definitions) does run.
**Purpose:** Removes a civil-war effect bundle from a human faction once its separatist faction is dead or no longer at war with it.

## Findings

### CWF-1 MEDIUM — Silently overrides the shared `FactionIsAlive` helper
- Where: `original/campaigns/main_attila/civil_war_fix.lua:85-93` redefines global `FactionIsAlive`, which is already defined at `common/mk1212_common.lua:357-367`.
- What: the two bodies are currently identical, so there is no behaviour change. Because this file loads last, its copy wins. Any future fix to the common version would be silently undone.
- Fix direction: delete the duplicate (or rename it) before changing either.

### CWF-2 HIGH (if enabled) — Unguarded nil lookups would throw inside model-event listeners
- Where: `:39-42`, `:53-57`, `:63-68`, `:77-80`: `FACTION_SEPARATSIT[player_faction:name()]` may be nil for factions missing from `civil_war_string.lua:9`. Then `faction_by_key(nil)` and `separatist_faction:at_war_with(...)` / `FactionIsAlive(nil)` (which returns nil, not false) lead to a nil-method error.
- What: the logic itself is deterministic (`is_human()` is model state, and it works per faction with 2+ humans). But it would throw in `FactionTurnStart`/`BattleCompleted`/`GarrisonOccupiedEvent`, and lib_event_handler aborts all later-registered listeners for that event (see notes/script/_lib/lib_event_handler.md).
- Fix direction: guard nil separatist and bundle keys before enabling.

## Dependencies
- `civil_war_string.lua` (DATA-ONLY tables `FACTION_SEPARATSIT`, `CIVIL_EFFECT`).
