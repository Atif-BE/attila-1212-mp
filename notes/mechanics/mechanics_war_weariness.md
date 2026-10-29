# mechanics/mechanics_war_weariness.lua
**MP status:** ACTIVE — `Add_War_Weariness_Listeners()` is called in MP (`original/campaigns/main_attila/mechanics/main.lua:50`).
**Purpose:** Keeps a war-weariness score per faction in a Lua table, adjusted on turn start, battles and peace, and mirrors it into the model as `att_bundle_war_weariness_N` effect bundles.

## Findings
### WW-1 MEDIUM (UNVERIFIED; CRITICAL if confirmed) — Difficulty-scaled constant may differ per machine
- Where: `original/campaigns/main_attila/mechanics/mechanics_war_weariness.lua:67-79` (`TURN_AT_WAR` multiplied by a modifier chosen from `cm:model():difficulty_level()`), used at `:119`.
- What: `TURN_AT_WAR` is a Lua global computed once per session from difficulty. It then drives `Add_War_Weariness` → bundle level each turn.
- Why it could desync: if `difficulty_level()` returns the *local* player's difficulty in an MP campaign where players picked different difficulties, the host gets 1.5/turn and the client 1.0/turn → different `att_bundle_war_weariness_N` applied to the same faction. If MP campaigns have one shared difficulty, this is safe. To confirm, check whether the Attila MP lobby allows per-player difficulty, or log `difficulty_level()` on host and client.
- Fix direction: Use a value that is identical for all players (e.g. a fixed MP constant, or the host's value saved with `cm:save_value`).

### WW-2 LOW — Unhandled battle results raise a Lua error
- Where: `:214-216`, `:223-225` → `Add_War_Weariness` `:241` (`nil + number` if the result string isn't in `battle_result_values` `:33-42`).
- What/Why: Deterministic (the same error everywhere), but it aborts the listener midway, so the attacker may have been updated and the defender not. Not a desync.
- Fix direction: Default `ww_value` to 0.

### WW-3 LOW — Save string built with `pairs()`
- Where: `:314-319` → `SaveKeyPairTable` (`common/mk1212_common.lua:763-770`).
- What/Why: The save string order follows `pairs`; values reload into a keyed table, so state is the same after load. Order only matters if something later iterates these tables with `pairs` to make changes (nothing in this file does). Listed for completeness.

## Safe local-only uses
- No local-faction use. `is_human()` at `:88` and `:191` reads model state.

## Dependencies
- `cm:pending_battle_cache_get_attacker/defender` (CA campaign_manager cache, `:207-208`) must be populated identically on every machine. It is filled from model events; UNVERIFIED after a load between PendingBattle and BattleCompleted.
- `WarWearinessNerf()` (`:247-249`) is called by `challenges/challenge_this_is_total_war.lua:48` on every load. `Challenge_Initializer` runs before `Mechanic_Initializer` (`mk1212_start.lua:63`, `:68`), so the result is 0 either way. Consistent.
- `LoadKeyPairTableNumbers` / `LoadKeyPairTable` (`common/mk1212_common.lua`).
