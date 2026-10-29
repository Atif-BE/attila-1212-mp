# ironman/ironman.lua
**MP status:** ACTIVE (initializer runs in MP; listeners only if the local flag is set) — `Ironman_Initializer` (`original/campaigns/main_attila/ironman/main.lua:13-15`, called from `mk1212_start.lua:65`) has no `is_multiplayer()` gate, although `lua_scripts/frontend_mp_campaign.lua:13` lists Ironman as disabled in MP.
**Purpose:** Ironman mode: disables manual saving, forces autosaves at turn start/end, battles, diplomacy and dilemmas, renames the autosave on disk, and force-ends the turn if loaded from an ended turn.

## Findings
### IRON-1 HIGH — enable flag from the per-machine ScriptedValueRegistry; ironman also forces Lucky Nations on
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** `src/campaigns/main_attila/ironman/ironman.lua:16-20`. In MP, `Add_Ironman_Listeners` sets `IRONMAN_ENABLED = false` and returns. The Lucky Nations coupling is covered by LUCK-1. All other `IRONMAN_ENABLED` readers are already SP-gated or only unlock achievements locally (checked by the review).
- **Proof:** `tests/frontend_flags_test.lua`:
  - MP new game with the registry on: off, nothing is registered;
  - MP loaded save with the flag on (through the load callback): off;
  - SP: unchanged.
- **Confidence reason:** same as LUCK-1.
- **SP change:** none.
- **In-game:** not yet tested.
- Where: `original/campaigns/main_attila/ironman/ironman.lua:16-21` (`IRONMAN_ENABLED = svr:LoadBool("SBOOL_IRONMAN_ENABLED")` on new game). Frontend: `original/lua_scripts/frontend_scripted.lua:107` (reset at frontend UI creation), `:133-138` (ticking ironman also sets `SBOOL_LUCKY_NATIONS_ENABLED` true).
- What: if true on a machine, that machine registers 9 listeners (`:23-86`), calls `cm:disable_saving_game(true)` (`:88`) and `cm:autosave_at_next_opportunity()` (`:182-190`).
- Why it desyncs / breaks MP: the ironman listeners themselves mostly touch save/UI state, not the model. The real hazard is the coupled Lucky Nations flag (LUCK-1, CRITICAL) and the end-turn below. The setting is per machine and is saved per machine (`:195-209`).
- Fix direction: force `IRONMAN_ENABLED = false` in MP before registering anything.

### IRON-2 HIGH — `cm:end_turn(true)` decided by local faction on load
- **Status:** FIXED (2026-10-29), as a side effect of IRON-1 | Confidence: HIGH
- **Fix:** the MP gate returns before the `IRONMAN_TURN_ENDED` / `cm:end_turn` path, so the local-faction end turn can't run in MP.
- **Proof:** covered by the IRON-1 MP tests: no listeners or commands are issued in MP.
- **In-game:** not yet tested.
- Where: `:90-94` (`if IRONMAN_TURN_ENDED and FACTION_TURN == cm:get_local_faction() then cm:end_turn(true)`).
- Why it desyncs / breaks MP: `IRONMAN_TURN_ENDED` is set on any human's turn end (`:106-112`), not the local player's. In MP, loading would end the turn of whichever machine owns `FACTION_TURN`, which is an action issued from one machine based on another player's state. Only reachable if IRON-1 lets ironman on in MP.
- Fix direction: disable in MP.

### IRON-3 MEDIUM — local clock/file I/O and local faction in saved values, even when ironman is off
- **Status:** FIXED for MP (2026-10-29), as a side effect of IRON-1 | Confidence: HIGH
- **Fix:** in MP the gate returns before the `os.date` / local-faction save name is built. In SP it is unchanged (a local save name; harmless).
- **In-game:** not yet tested.
- Where: `:16-21` runs on every new game regardless of the flag: `IRONMAN_SAVE_NAME = Get_DFN_Localisation(cm:get_local_faction()).." Ironman "..os.date(...)`, saved at `:206`. Also `Rename_Save_Ironman` `:160-180` (`os.getenv`, `os.date`, `os.remove`, `os.rename`, `util.fileExists`), driven by `TimeTrigger` (`:152-158`, `:185-188`) and `PanelClosedCampaign` (`:140-146`).
- Why it desyncs / breaks MP: `IRONMAN_SAVE_NAME` differs per machine (local faction + wall clock), so saved script values differ per machine. It doesn't feed the model today. The rename/file I/O is local-only. `IRONMAN_DIPLOMACY_OCCURED`/`IRONMAN_TURN_ENDED` are set on *any* human's events (single-player assumption).
- Fix direction: skip the save-name computation in MP; keep all ironman behaviour SP-only.

## Safe local-only uses
- `PanelClosedCampaign`/`TimeTrigger` listeners (`:66-86`) only drive autosave/disable-saving/file rename, with no model changes.

## Dependencies
- `svr` (`scripting.lua:26`), `util`/`dev` (lua_scripts/util.lua, dev.lua), `Get_DFN_Localisation` (mechanics_dynamic_faction_names.lua:220), `FACTION_TURN` (common).
