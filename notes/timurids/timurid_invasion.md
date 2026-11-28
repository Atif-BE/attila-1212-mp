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

### TIM-3 MEDIUM (M1) — multi-human assumptions
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** the precursor incident in `FactionTurnStart_Timurid_Preservation` is guarded by `MP_Once_Per_Round` (`src/.../common/mk1212_common.lua`): in MP it runs only at the first human turn start of each round. The guard is saved as `MP_ROUND_CHECKS`; older saves load it empty. SP is unchanged (the guard always passes).
- **Proof:** `tests/m1/once_per_round_test.lua`, "TIM-3 MP". Against the previous code it ran twice per round with two humans.
- **Side effect (MP only):** region owners are checked once per round. A target region taken later that turn by the other human no longer triggers the incident, as in SP.
- **Confidence reason:** `turn_number` is the round count on every machine; the guard only reads model state and its own saved table.
- **In-game:** not yet tested
- **Message part: not applicable** (two players at most in Attila MP).
- Where: the precursor incident (`:52-60`) fires on each human faction's turn start at turn 332, so it is duplicated with 2+ humans. The invasion message only goes to `HUMAN_FACTIONS[1]`/`[2]` (`:75-95`).
- Fix direction: saved "issued" flag; loop all humans.

### TIM-4 LOW — army id can repeat within a turn (deterministic, not a desync)
- **Status:** FIXED (2026-11-03, user's go-ahead) | Confidence: HIGH
- **Fix:** as MONG-6: `SpawnTimuridArmyInZone` takes its tile from `Timurid_Free_Spawn_Tile` (`src/campaigns/main_attila/timurids/timurid_invasion.lua`), which rolls again (up to 10 tries, synced RNG) while the tile was used by a spawn this turn or holds one of the faction's armies. SP bug fix, recorded; the first roll is 1212's.
- **Proof:** `tests/timurids/timurid_invasion_test.lua`, "TIM-4": the same five cases as MONG-6. The first two fail against the previous code.
- **Confidence reason:** as MONG-6.
- **In-game:** not yet tested
- **Status:** FIXED (2026-11-03, user's go-ahead) | Confidence: HIGH
- **Fix:** as MONG-6: `SpawnTimuridArmyInZone` takes its tile from `Timurid_Free_Spawn_Tile` (`src/campaigns/main_attila/timurids/timurid_invasion.lua`), which rolls again (up to 10 tries, synced RNG) while the tile was used by a spawn this turn or holds one of the faction's armies. SP bug fix, recorded; the first roll is 1212's. The same 10-try fallback and the same residual (an army placed off the rolled tile by the engine) as MONG-6.
- **Proof:** `tests/timurids/timurid_invasion_test.lua`, "TIM-4": the same five cases as MONG-6. The first two fail against the previous code.
- **Confidence reason:** as MONG-6.
- **In-game:** not yet tested
- Same as MONG-6, for `SpawnTimuridArmyInZone` (`timurid_invasion.lua:136`).

### TIM-5 — invasion cutscene (1212 25.11.26)
- **Status:** FIXED (2026-11-27, S-003: adopted from 1212 25.11.26) | Confidence: HIGH
- **Fix:** as MONG-7: the invasion start calls `Cutscene_Play("mk1212_timurid_invasion")` (`src/.../timurids/timurid_invasion.lua:75`), inside the saved `TIMURID_INVASION_STARTED == false` branch (`:255`, `:261`). UI only.
- **Proof:** `tests/timurids/timurid_invasion_test.lua`, "TIM-5": over turns 336-338 with two humans, `Cutscene_Play` is called once per machine and two machines' logs and draws are equal; not played again after a save and load. Against the previous code it was never called.
- **Confidence reason:** as MONG-7.
- **In-game:** not yet tested

### TIM-6 LOW — The war on the Ilkhanate's owners asks the rebels (or a destroyed owner) for diplomacy (1212's own)
- **Where:** `TimeTrigger_Timurid_Invasion` (`timurid_invasion.lua:238-246`): `region:owning_faction():at_war_with(...)` and `allied_with(...)` for every region of the zone. The rebels' faction object has no `allied_with` (rig 2026-11-28, see COM-10), and a razed region has a null owner. The Mongol invasion already skips both (`mongol_invasion.lua:131`).
- **Status:** FIXED (2026-11-28) | Confidence: MEDIUM (not seen in game: the war comes at turn 337). **Fix:** the same guard as the Mongols' (null owner, `rebels`). **Proof:** `tests/timurids/timurid_invasion_test.lua`, "E1".

## Dependencies
- `HUMAN_FACTIONS` (common, model-derived), `REGIONS_ILKHANATE` (kingdoms/list_regions.lua), `TIMURID_SPAWN_ZONE`/army strings (timurids/timurid_lists.lua, data only), `SetFactionsHostile` (common).
