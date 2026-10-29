# mechanics/islam/mechanics_islam_mecca.lua
**MP status:** ACTIVE — `Add_Islamic_Listeners()` is called in MP (`original/campaigns/main_attila/mechanics/main.lua:45`) → `Add_Islam_Mecca_Listeners()` (`mechanics/islam/mechanics_islam.lua:15`).
**Purpose:** Applies the Mecca-ownership bundles (`mk_bundle_islam_mecca` to Muslim owner; `mk_bundle_islams_outcry` to non-Muslim occupier, `mk_bundle_islamic_dejection` to all Muslim factions) and shows messages to humans.

## Findings
### MECCA-1 MEDIUM — Raze branch indexes an undefined global; razer tracking is dead code
- Where: `original/campaigns/main_attila/mechanics/islam/mechanics_islam_mecca.lua:212-213` calls `Mecca_Destroyed(faction)`, but `faction` is only a local inside the `elseif` branch (`:215`), so it is the nil global here. `Mecca_Destroyed` then fails at `:42` (`faction:name()`), or at `:23` first if a human exists and `MECCA_OCCUPIED`. `MECCA_RAZER` is never assigned (only `:12`, `:243`, `:250`), so `:164-168` never runs.
- What: Razing Mecca applies `mk_bundle_islamic_dejection` and removes `mk_bundle_islam_mecca` for every faction (`:35-39`), then throws before setting `MECCA_OCCUPIED = true` (`:44`).
- Why it matters for MP: the error is the same on every machine, so no desync, but the model is left half-updated (dejection applied, outcry not, flag not set), and it runs in MP today.
- Fix direction: Pass `context:character():faction()` and record `MECCA_RAZER`.

### MECCA-2 MEDIUM — Shares the Pope's sack-exploit token; consumption depends on listener order and isn't persisted
- Where: `:214` `SackExploitCheck_Pope(region_name)` (`common/mk1212_common.lua:625-634`), also called by Pope (`mechanics/pope/mechanics_pope_favour.lua:390`). Islam's occupation listeners are registered before Pope's (`mechanics/main.lua:45` vs `:47`). It's also consumed on `"OCCUPY"` (`:136`), not just loot/sack. `SACKED_SETTLEMENTS` is a keyed table saved with the array helper `SaveTable` (`common/mk1212_common.lua:704`, `:715`, `:725-732`), so it is saved empty.
- What: The first listener to see the Mecca region marks it "sacked", so Pope's check for the same event sees `false`. Reloading mid-turn resets the token.
- Why: deterministic across machines (same registration order, same reload), so no desync today. But behaviour silently depends on initializer/registration order (changing it, e.g. when enabling more scripts in MP, changes outcomes), and save/reload changes results.
- Fix direction: Give Mecca its own token (or no token), and fix the SACKED_SETTLEMENTS save to use a key-pair save.

### MECCA-3 LOW — Listener name collides with Population's
- Where: `:140` uses the name `"CharacterPerformsOccupationDecisionRaze_Population"`, the same as `mechanics/population/mechanics_population.lua:123`.
- What/Why: Latent: no `remove_listener` for this name exists today. If one is added, it would remove both listeners (and only on whichever machines run that code path).
- Fix direction: Rename to `..._Islam_Mecca`.

## Notes (no finding)
- `FactionTurnStart_Islam_Mecca` (`:189-203`) runs on every human faction's turn. With N humans it removes and re-applies the bundles N times per round. Deterministic.
- `is_human()` checks for messages (`:22`, `:55`, `:85`) read model state, so they're safe.
- `MECCA_OCCUPIED`/`MECCA_RAZER` are saved and loaded (`:240-252`).

## Dependencies
- `FindClosestRegion` (`common/mk1212_common.lua:369`, float distance `^0.5`; deterministic on the same binary), `SackExploitCheck_Pope` + `SACKED_SETTLEMENTS` (common, reset each FactionTurnStart at `common/mk1212_common.lua:131`).
