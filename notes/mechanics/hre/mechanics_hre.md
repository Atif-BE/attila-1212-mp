# mechanics/hre/mechanics_hre.lua
**MP status:** DISABLED — `Add_HRE_Listeners()` is only called in the SP branch of `Mechanic_Initializer` (`original/campaigns/main_attila/mechanics/main.lua:28-34`). Top-level code (the `mkHRE` table, sub-file requires, save/load callbacks at `:77-87`) still runs on every machine in MP.
**Purpose:** Entry point for the HRE system. Requires the 8 sub-files, registers all HRE listeners, shows the intro message, and toggles the HRE button.

## Findings

### HRE-1 MEDIUM — Intro message sent to the local faction only
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (same reason as every message fix: the calls are identical, whatever Q3 turns out to be)
- **Fix:** Messages go through `mkHRE:Message_Factions()`: every human in MP on every machine, the local faction in SP.
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_test.lua`, determinism and the SP baseline against `original/`. In-game: not yet (HRE is still off in MP).
- Where: `original/campaigns/main_attila/mechanics/hre/mechanics_hre.lua:24`, `:39-48`
- What: on a new game, if `cm:get_local_faction()` is an HRE member or the pretender, `cm:show_message_event(local_faction, ...)` is called.
- Why it matters in MP: each machine sends a different (or no) event-feed message. Host is `mk_fact_hre` and client is `mk_fact_france`: the host adds an event for HRE, the client adds nothing. This only matters if event-feed entries count as synced model state. That is UNVERIFIED and is the same question for every `show_message_event(cm:get_local_faction(), ...)` in this area (see HREF-6, HREG-2, HRED-3, HRER-4).
- Fix direction: loop over the human factions (`is_human()`) that qualify and send each its own message, so every machine issues the same calls.

### HRE-2 LOW — `DebugLog` writes to a hard-coded local file with `io.open`
- Where: `mechanics_hre.lua:65-72`. Called from model code all over the HRE files (for example `mechanics_hre_factions.lua:446`, `mechanics_hre_elections.lua:31-43`).
- What: appends to `C:\Users\mitch\...\mitch_debug_log.txt`. On other machines `io.open` returns nil and the write is skipped.
- Why it matters in MP: nothing reads the file back, so it does not feed logic. But if `io` is nil in the game sandbox (UNVERIFIED), every `DebugLog` call throws. Calls inside `pcall` would abort part-way, and `State_Check` (`factions.lua:446`) is not inside a `pcall`. It would fail the same way on every machine, so it is deterministic but breaks behaviour.
- Fix direction: route through the mod's normal logger or make it a no-op.
- **Status:** FIXED UPSTREAM (1212 25.11.26, taken in S-005, 2026-11-27) | Confidence: HIGH. `DebugLog` returns at once unless `HRE_DEBUG_LOG_ENABLED` (false in the release pack), and otherwise writes `MK1212_hre_debug_log.txt` in the game folder. `src/` now carries upstream's version. It never feeds logic.

### Rebase on 1212 25.11.26 (S-005, 2026-11-27)
- `Add_Region_Listeners` now runs after reform 9 too (upstream, `original/.../mechanics_hre.lua:35-36`), so its turn-start check can clear expansionism left on a save (`mechanics_hre_regions.md`). Our MP_Send handlers stay inside the `current_reform < 9` branch: after reform 9 no handler acts anyway (`MP_Can_Act`).
- Our layer is unchanged: `mp_started`/`Is_First_Run` (HRE-3), `Message_Factions` (HRE-1), `Protected_UI`, `Region_Owner_Name` (HREG-5), the five MP_Send handlers (HREU-4).

### HRE-3 HIGH — Set-up and reform votes read `cm:is_new_game()`, and old MP saves have no HRE state
- Where: `original/.../mechanics_hre_reforms.lua:109`, read each round. The `if cm:is_new_game()` set-up in each `Add_*_Listeners`.
- What: vanilla's `is_new_game()` is `__save_counter == 1` (`lib_campaign_manager.lua:655`), and the counter rises in the saving callback (`:504`). So it can differ between machines once one has saved. Whether a client runs that callback is not known. An old MP save is not new, so set-up would never run.
- Why it desyncs: a human member's reform vote is re-tallied on one machine and frozen on the other, so `reforms_votes` splits, and an AI emperor's reform can pass on one machine.
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (no per-machine read is left on this path)
- **Fix:** In MP, `mkHRE.mp_started` (saved) decides set-up, on a new campaign and on an old save alike. `Is_First_Run()` replaces `cm:is_new_game()` in set-up and in `Calculate_Reform_Votes`. `mp_started` is set before any UI work, and UI at boot and inside state changes runs protected in MP, so a UI error on one machine stops nothing else there. SP still uses `cm:is_new_game()`.
- **Proof:** `tests/mechanics/hre/mechanics_hre_enable_test.lua`. In-game: not yet.

## Safe local-only uses
- `mkHRE:Button_Check()` (`:53-63`): uses the local faction only to show or hide `button_hre`. UI only.
- Save/load callbacks (`:77-87`): registered unconditionally at require time, so identical on every machine. In MP they save and load the default `mkHRE.destroyed=false`. No issue.

## Dependencies
- `HasValue` (common), `mkHRE.factions`, `mkHRE.emperor_pretender_key`, `mkHRE.current_reform` (set in the sub-files).
- Other MP-active areas read `mkHRE` globals: see HREF-1.
