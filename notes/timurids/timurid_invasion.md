# timurids/timurid_invasion.lua
**MP status:** ACTIVE — `Timurid_Initializer` (`original/campaigns/main_attila/timurids/main.lua:15-16`, called from `mk1212_start.lua:73`) always registers the listeners; no MP gate.
**Purpose:** Turn-337 Timurid invasion (16 armies), army top-ups for 5 turns after it, precursor incident at turn 332.

## Findings
### TIM-1 CRITICAL — spawn coordinates from unsynced `math.random`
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

## Dependencies
- `HUMAN_FACTIONS` (common, model-derived), `REGIONS_ILKHANATE` (kingdoms/list_regions.lua), `TIMURID_SPAWN_ZONE`/army strings (timurids/timurid_lists.lua, data only), `SetFactionsHostile` (common).
