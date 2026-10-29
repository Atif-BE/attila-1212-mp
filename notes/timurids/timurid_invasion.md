# timurids/timurid_invasion.lua
**MP status:** ACTIVE — `Timurid_Initializer` (`original/campaigns/main_attila/timurids/main.lua:15-16`, called from `mk1212_start.lua:73`) always registers the listeners; no MP gate.
**Purpose:** Turn-337 Timurid invasion (16 armies), army top-ups for 5 turns after it, precursor incident at turn 332.

## Findings
### TIM-1 CRITICAL — spawn coordinates from unsynced `math.random`
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** `src/campaigns/main_attila/timurids/timurid_invasion.lua:127-128` uses `cm:random_number(zone.x2, zone.x1)` / `cm:random_number(zone.y1, zone.y2)`.
- **Proof:** `tests/timurids/timurid_invasion_test.lua`:
  - identical logs and draws across different `math.random` streams;
  - the draws come from the model RNG;
  - the coordinates stay in the zone, and both ends of x and y are produced.

  Reverting to `original/` fails the test.
- **SP change (accepted):** each spawn now takes at least 8 `random_percent` draws from the model RNG (about 9-11 on average, more on rejection), where `math.random` took none. This shifts later synced rolls in SP. The coordinate distribution (uniform, inclusive) is unchanged.
- **Confidence reason:** same as MONG-1. The `PendingBattle`/`BattleCompleted` spawn path relies on Q7.
- **In-game:** not yet tested.
- Where: `original/campaigns/main_attila/timurids/timurid_invasion.lua:127-128` in `SpawnTimuridArmyInZone`, feeding `cm:create_force` at `:130-141` (x, y and army id).
- What: 16 armies at turn 337 (`:64-70`), plus top-ups from `TimuridArmyChecks` (`:156-157`, `:181-182`), are placed at random tiles.
- Why it desyncs / breaks MP: each machine places armies at different coordinates, so the model desyncs on the invasion turn. Same pattern as MONG-1.
- Fix direction: deterministic or synced-RNG coordinates.

### TIM-2 MEDIUM — TimeTrigger listener for a state-changing action (dormant)
- Where: `:40-46` registers a `TimeTrigger` listener; `:187-202` declares wars on `"timurid_war"`. The only `add_time_trigger("timurid_war", ...)` is commented out (`:73`).
- Why it desyncs / breaks MP: dormant today. If re-enabled, the timing is real-time and per machine, so the war declarations could land at different model points.
- Fix direction: declare the wars directly in the turn-337 FactionTurnStart branch.

### TIM-3 MEDIUM — multi-human assumptions
- Where: the precursor incident (`:52-60`) fires on each human faction's turn start at turn 332, so it is duplicated with 2+ humans. The invasion message only goes to `HUMAN_FACTIONS[1]`/`[2]` (`:75-95`).
- Fix direction: saved "issued" flag; loop all humans.

### TIM-4 LOW — army id can repeat within a turn (deterministic, not a desync)
- Same as MONG-6, for `SpawnTimuridArmyInZone` (`timurid_invasion.lua:136`).

## Dependencies
- `HUMAN_FACTIONS` (common, model-derived), `REGIONS_ILKHANATE` (kingdoms/list_regions.lua), `TIMURID_SPAWN_ZONE`/army strings (timurids/timurid_lists.lua, data only), `SetFactionsHostile` (common).
