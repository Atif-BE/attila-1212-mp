# mongols/mongol_historical_army.lua
**MP status:** DISABLED — only required when `_G.MK_HISTORICAL_ARMY_ENABLED` is truthy (`original/campaigns/main_attila/mongols/main.lua:6-8` defaults it to false; the require/init at `:25-41` and `:46-50` is gated on it). Nothing in `original/` sets it true.
**Purpose:** Optional "Hulegu" historical-army flow: a dilemma for human Abbasids, then spawning Hulegu plus two Ilkhanate armies, appointing the general and applying upkeep bundles.

## Findings
### HIST-1 HIGH — state changes scheduled with real-time `cm:callback`
- Where: `original/campaigns/main_attila/mongols/mongol_historical_army.lua:161-168` (bundle retry), `:274` (spawn probe retried every 0.25 s up to 12 times, then other tiles tried), `:287` (zero AP), `:367-372` (appointment retries at 0.05/0.15/0.35 s), `:420-429` (bundles plus `set_saved_value` after 0.2 s), `:470+` (bundle retry).
- What: model-changing calls (`apply_effect_bundle_to_characters_force`, `appoint_character_to_most_expensive_force`, `zero_action_points`, `create_force` on fallback tiles) run after wall-clock delays, and their outcomes decide further branches.
- Why it desyncs / breaks MP: callbacks fire at different model points on each machine. The probe can succeed on the host on try 1 and on the client on try 3, or fall through to another tile, so the machines end up with different armies and saved CQIs.
- Fix direction: drive the flow only from model events (create_force callback, next FactionTurnStart), without timed retries.

### HIST-2 MEDIUM — overrides `ApplyMongolInvasionBundle`; several init paths
- Where: `:444` redefines the global that mongol_invasion.lua:350 uses. `MK_HISTARMY_Init` is called from main.lua:29, main.lua:47 and `:591` (`register_first_tick_callback`). `_ADDED` (`:585-589`) prevents double registration, but it is an unsaved Lua guard.
- Fix direction: keep a single init path and rename the function.

### HIST-3 MEDIUM — single-human assumptions
- Where: `:483-485` (dilemma only if Abbasids are human), `:534` (the announcement fires on the "next human FactionTurnStart", which is whichever human starts a turn first, not necessarily the affected one), `:559`. Deterministic.

### HIST-4 MEDIUM (K1, latent: the script is disabled) — Hülegü's CQI is guessed by a list scan straight after his spawn
- Where: `spawn_hulegu_statesman_once` (`original/campaigns/main_attila/mongols/mongol_historical_army.lua:320-335`) spawns him with `spawn_character_into_family_tree`, then at once scans the Ilkhanate's `character_list` and saves the last character without an army as his CQI.
- Why it would break MP: a read straight after a spawn (PLAYBOOK K1); if the spawn lands at different times on the PCs, they save different CQIs. Even in SP the scan picks the last non-army character in list order, not necessarily Hülegü.
- Fix direction: take the CQI from an event about the new character, or look him up by name at a later turn event. Only matters if `MK_HISTORICAL_ARMY_ENABLED` is ever turned on.

## Dependencies
- `cm:get_saved_value`/`set_saved_value` (persisted by cm), `cm:register_first_tick_callback` (UNVERIFIED whether Attila's cm has it), mongol_invasion.lua globals.
