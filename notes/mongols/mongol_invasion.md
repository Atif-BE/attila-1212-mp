# mongols/mongol_invasion.lua
**MP status:** ACTIVE — `Mongol_Initializer` (`original/campaigns/main_attila/mongols/main.lua:43-45`, called from `mk1212_start.lua:69`) always calls `Add_Mongol_Invasion_Listeners()`; no MP gate.
**Purpose:** Turn-15 Mongol invasion (Golden Horde / Ilkhanate army spawns), AI Mongol army top-ups before turn 15, precursor incident, free-upkeep bundle tracking.

## Findings
### MONG-1 CRITICAL — spawn coordinates from unsynced `math.random`
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** `src/campaigns/main_attila/mongols/mongol_invasion.lua:338-339` uses `cm:random_number(zone.x2, zone.x1)` / `cm:random_number(zone.y1, zone.y2)` (synced model RNG; inclusive bounds, same zones).
- **Proof:** `tests/mongols/mongol_invasion_test.lua`:
  - with different `math.random` streams, the create_force logs *and* the model RNG draws are identical;
  - the draws come from the model RNG;
  - the coordinates stay in the zone, and both ends of x and y are produced.

  Reverting to `original/` fails the test.
- **SP change (accepted):** each spawn now takes at least 8 `random_percent` draws from the model RNG (about 9-11 on average, more on rejection), where `math.random` took none. This shifts later synced rolls in SP. The coordinate distribution (uniform, inclusive) is unchanged.
- **Confidence reason:** the only local input (`math.random`) is removed and the test varies exactly that input. Spawns also run from `BattleCompleted` (`MongolArmyChecks`), which is assumed to fire in step on every machine (Q7). If Q7 turned out false, those draws would become R2.
- **In-game:** MP session 2026-10-30 (2 PCs, co-op, host Lesser Poland, tracer v7): the invasion (moved to turn 8 by the test-trigger pack) spawned 5 Golden Horde armies plus the Ilkhanate's with identical `create_force` lines (units and tiles) on both PCs. The battle-triggered spawns (Q7) are not seen yet.
- Where: `original/campaigns/main_attila/mongols/mongol_invasion.lua:338-339` in `SpawnMongolArmyInZone`, feeding `cm:create_force` at `:341-352` (x, y and the army id string `faction..x..y..turn`).
- What: every invasion army (10 at turn 15, `:206-222`) and every top-up army from `MongolArmyChecks` (`:372-373`, `:397-398`) is placed at a random tile in the spawn zone. Top-ups run on each AI Jochi/Tolui turn before 15 (`:154-156`, `:196-198`) and after their battles (`:279-299`).
- Why it desyncs / breaks MP: host spawns an army at (897, 470), client at (899, 481), so the armies are in different positions and the model desyncs immediately. The id strings also differ per machine.
- Fix direction: derive x/y deterministically (fixed tile list indexed by spawn count/turn) or from the synced model RNG.

### MONG-2 MEDIUM — upkeep tracking loop removes during forward iteration
- Where: `:253-275` (`for i = 1, #BUNDLES_APPLIED_JOCHI do ... table.remove(BUNDLES_APPLIED_JOCHI, i)`).
- What: removing inside a numeric loop skips the next entry. The loop bound is fixed at start, so after a removal `BUNDLES_APPLIED_JOCHI[i]` becomes nil → "attempt to index nil" error that aborts the rest of the handler.
- Why it desyncs / breaks MP: deterministic (same on all machines), but it is a script error. It runs on the "host" turn = `HUMAN_FACTIONS[1]` (`:91`, `:252`). That list is built from the model (`common/mk1212_common.lua:121-125`), so it is the same on every machine (SAFE as a host notion).
- Fix direction: iterate backwards or rebuild the table.

### MONG-3 MEDIUM — Tolui save string includes Jochi entries
- Where: `:412-422`. `upkeep_savestring` is not reset before the Tolui loop, so `tolui_upkeep_savestring` holds Jochi + Tolui entries. The load at `:447-460` then puts Jochi forces into `BUNDLES_APPLIED_TOLUI`.
- Why it desyncs / breaks MP: every machine loads the same save, so they stay consistent, but state after a reload differs from state before it (duplicate upkeep warnings). `free_upkeep_warned_this_turn` (`:32`) is unsaved and never set true, so it has no effect.
- Fix direction: reset the string before the second loop.

### MONG-4 MEDIUM (M1) — multi-human assumptions
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** the turn-10 precursor incident in `FactionTurnStart_Mongols` is guarded by `MP_Once_Per_Round`, placed after the Jochi/Tolui check. So it runs at the first human turn start that is not a Mongol faction, and a human Golden Horde or Ilkhanate going first does not use it up. The guard is (`src/.../common/mk1212_common.lua`): in MP it runs only at the first human turn start of each round. The guard is saved as `MP_ROUND_CHECKS`; older saves load it empty. SP is unchanged (the guard always passes).
- **Proof:** `tests/m1/once_per_round_test.lua`, "MONG-4 MP", including a human Golden Horde going first. Against the previous code it ran twice per round with two humans.
- **Side effects (MP only, deterministic):**
  - the check now looks at region owners once per round. If no human held a target region at the first check but one takes one later that turn, the incident no longer fires (as in SP, which has one check per round);
  - the original `return` after issuing the incident skipped the host-only bundle-timer block at the end of the handler. When the non-host human uses up the guard, the host's turn on turn 10 now runs that block.
- **Confidence reason:** `turn_number` is the round count on every machine; the guard only reads model state and its own saved table.
- **In-game:** not yet tested
- **Message part: not applicable.** The invasion message goes to `HUMAN_FACTIONS[1]` and `[2]`, and Attila MP campaigns have at most two players.
- Where: the precursor incident (`:94-113`) runs on *each* human faction's turn start at turn 10. Each time, it re-issues the incident to the first human owner of an Ilkhanate/Golden Horde region, so with 2+ humans the incident is duplicated. The `return` at `:101`/`:110` also skips the rest of the handler. The invasion message only goes to `HUMAN_FACTIONS[1]` and `[2]` (`:229-249`).
- Why it desyncs / breaks MP: deterministic, but the behaviour is wrong with 2+ (or 3+) humans.
- Fix direction: saved "issued" flag; loop all `HUMAN_FACTIONS`.

### MONG-5 LOW — Tolui turn-1 war declares Jochi vs Khwarazm
- **Status:** FIXED (2026-11-27, S-003: adopted from 1212 25.11.26) | Confidence: HIGH
- **Fix:** upstream now declares `cm:force_declare_war(TOLUI_KEY, KHWARAZM_KEY)` in the Tolui branch (`original/.../mongols/mongol_invasion.lua:164-165`). Our `src/` copy was rebased onto it.
- **Proof:** `tests/mongols/mongol_invasion_test.lua`, "MONG-5": over a turn-1 round the wars are Golden Horde → Cumans and Ilkhanate → Khwarazm, in SP and MP. Against the previous code the second one was Golden Horde → Khwarazm.
- **Confidence reason:** a single deterministic engine call on model state (an AI Tolui, at war or not), the same on every PC.
- **In-game:** not yet tested
- Where: `:163-164` (`cm:force_declare_war(JOCHI_KEY, KHWARAZM_KEY)` in the Tolui branch). This is a bug in both SP and MP, and deterministic.

### MONG-6 LOW — army id can repeat within a turn (deterministic, not a desync)
- **Status:** FIXED (2026-11-03, user's go-ahead) | Confidence: HIGH
- **Fix:** `SpawnMongolArmyInZone` takes its tile from `Mongol_Free_Spawn_Tile` (`src/campaigns/main_attila/mongols/mongol_invasion.lua`): it rolls as before and rolls again (up to 10 tries, synced RNG) while the tile was already used by a spawn of that faction this turn, or holds one of the faction's armies. The tiles used this turn are kept in Lua only, reset when the turn number changes; a spawned army is a real army after a reload, so the army check covers it.
- **Why the tile and not only the id:** vanilla `create_force` (`lib_campaign_manager.lua:1710-1827`) finds the new army in `force_created` by its tile, not by its id. Two armies on one tile (a second spawn, or one already standing there) give the bundle to whichever comes first in the faction's list, and repeat the listener name `campaign_manager_create_force_<id>`. A free tile fixes both, since the id holds the tile and the turn.
- **SP change, deliberate (bug fix):** the first roll is the same as 1212's; only a taken tile draws more numbers, so later RNG use shifts only after a collision.
- **Proof:** `tests/mongols/mongol_invasion_test.lua`, "MONG-6": three spawns in a 9-tile zone never share a tile or an id (seeds 1-20); a spawn avoids the faction's army's tile; a new turn may reuse last turn's tiles; colliding spawns are identical across `math.random` streams (log and draws); a faction missing from the world still reaches `create_force`. The first two fail against the previous code.
- **Confidence reason:** only model state (turn number, the faction's forces) and the synced RNG decide the tile, the same on every PC.
- **In-game:** not yet tested
- **Status:** FIXED (2026-11-03, user's go-ahead) | Confidence: HIGH
- **Fix:** `SpawnMongolArmyInZone` takes its tile from `Mongol_Free_Spawn_Tile` (`src/campaigns/main_attila/mongols/mongol_invasion.lua`): it rolls as before and rolls again (up to 10 tries, synced RNG) while the tile was already used by a spawn of that faction this turn, or holds one of the faction's armies. The tiles used this turn are kept in Lua only, reset when the turn number changes; a spawned army is a real army after a reload, so the army check covers it. After 10 taken rolls it keeps the last tile, as 1212 would (the real zones hold about 200 and 350 tiles).
- **Residual, not fixed (pre-existing, the same on every PC):** only the faction's own armies are avoided. If the tile holds another faction's army or a settlement, or cannot be walked on, the engine presumably places the army elsewhere; `force_created` then never finds it, the bundle is skipped, and the listener stays until a reload (a later spawn on that tile could fire it).
- **Why the tile and not only the id:** vanilla `create_force` (`lib_campaign_manager.lua:1710-1827`) finds the new army in `force_created` by its tile, not by its id. Two armies on one tile (a second spawn, or one already standing there) give the bundle to whichever comes first in the faction's list, and repeat the listener name `campaign_manager_create_force_<id>`. A free tile fixes both, since the id holds the tile and the turn.
- **SP change, deliberate (bug fix):** the first roll is the same as 1212's; only a taken tile draws more numbers, so later RNG use shifts only after a collision.
- **Proof:** `tests/mongols/mongol_invasion_test.lua`, "MONG-6": three spawns in a 9-tile zone never share a tile or an id (seeds 1-20); a spawn avoids the faction's army's tile; a new turn may reuse last turn's tiles; colliding spawns are identical across `math.random` streams (log and draws); a faction missing from the world still reaches `create_force`. The first two fail against the previous code.
- **Confidence reason:** only model state (turn number, the faction's forces) and the synced RNG decide the tile, the same on every PC.
- **In-game:** not yet tested
- Where: `original/campaigns/main_attila/mongols/mongol_invasion.lua:347` builds the id as faction..x..y..turn.
- What: five spawns in the same zone and turn can produce the same (x, y), roughly 5% of the time for the Golden Horde zone. Vanilla `create_force` then registers a duplicate persistent listener and may apply `ApplyMongolInvasionBundle` to the wrong army, or skip it.
- Why it is not a desync: since MONG-1 the coordinates are identical on all machines, so the collision happens everywhere. It is a gameplay bug.
- Fix direction: add a per-turn spawn counter to the id.

### MONG-7 — invasion cutscene (1212 25.11.26)
- **Status:** FIXED (2026-11-27, S-003: adopted from 1212 25.11.26) | Confidence: HIGH
- **Fix:** the invasion start calls `Cutscene_Play("mk1212_mongol_invasion")` (`src/.../mongols/mongol_invasion.lua:230`), inside the `MONGOL_INVASION_STARTED == false` branch, which is saved (`:457`, `:477`). `Cutscene_Play` (`common/mk1212_campaign_cutscenes.lua:59-65`) only plays a movie and a sound (`play_movie_in_ui`, `play_sound`): UI on each PC, no model state. The branch runs at the same turn start on every PC, so each player sees the movie.
- **Proof:** `tests/mongols/mongol_invasion_test.lua`, "MONG-7": over turns 1-16 with two humans, `Cutscene_Play` is called once per machine, and the logs and draws of two machines (different local faction and `math.random` stream) are equal; after a save and load it is not played again. Against the previous code it was never called.
- **Confidence reason:** no state change; the guard is saved model-driven state.
- **In-game:** not yet tested. Whether the movie panel opening on an AI faction's turn start disturbs anything in MP is unseen; the crusade intro (`mechanics_pope_crusades.lua`) already does the same in MP.

## Dependencies
- `HUMAN_FACTIONS` (common/mk1212_common.lua:15,121-125), `Get_Strongest_Faction`/`SetFactionsHostile` (common, deterministic), `REGIONS_GOLDEN_HORDE`/`REGIONS_ILKHANATE` (kingdoms/list_regions.lua), spawn zones and army strings (mongols/mongol_lists.lua, data only).
- `ApplyMongolInvasionBundle` (`:301-316`) is a global and is overridden if mongol_historical_army.lua is loaded (see that note).
