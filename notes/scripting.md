# scripting.lua
**MP status:** ACTIVE — campaign entry point, runs on every machine (no `cm:is_multiplayer()` gate anywhere in the file).
**Purpose:** Builds `cm`, loads `dev`/`util`, runs a per-local-faction script from the UI-created callback, registers the first-tick callback that calls `start_game_all_factions()`, and `require`s every area through the `boot_req` pcall wrapper.

## Findings

### BOOT-1 MEDIUM (L1) — `cm:shutdown()` decided per machine from the local faction
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** in MP, the UI-created callback in `src/campaigns/main_attila/scripting.lua` shuts the scripts down only if *no* human faction's key contains `mk_fact`. The human factions are the same on every machine, so all machines decide alike. SP keeps the local-faction check.
- **Proof:** `tests/scripting_test.lua`, which boots the real `scripting.lua` with every other campaign script stubbed:
  - MP machines with a 1212 and a non-1212 local faction make the same decision. Against the previous code, only the non-1212 machine shut down;
  - MP keeps running while any human plays a 1212 faction, and shuts down everywhere when none does;
  - SP is unchanged.
- **Confidence reason:** the decision now depends only on model state. The 1212 `factions` table does contain vanilla `att_fact_*` factions, so a non-1212 local faction could not be ruled out from data. The fix makes that question moot. What `cm:shutdown()` itself does is still UNVERIFIED, but it is now called identically everywhere.
- **In-game:** not yet tested
- Where: `original/campaigns/main_attila/scripting.lua:45-61` (`register_ui_created_callback`), `:47` `local_faction = cm:get_local_faction()`, `:48` `if not string.find(local_faction, "mk_fact") then cm:shutdown() end`
- What: each machine checks its own local faction key. If it does not contain `mk_fact`, that machine shuts the script down.
- Why it breaks MP: the outcome is per machine. Suppose the host plays `mk_fact_*` and a client plays a faction whose key lacks `mk_fact`, or has an empty local faction (spectator/observer, if possible). The client stops running script listeners while the host keeps them, so every scripted state change after that happens only on the host. All requires (`:118-140`) and their save/load callbacks are already registered when the UI-created callback fires. What `cm:shutdown()` tears down (listeners? the first-tick callback?) is UNVERIFIED. Whether any non-`mk_fact` faction can be picked in the 1212 MP lobby is also UNVERIFIED (frontend_scripted.lua does handle `att_fact` component ids). If one can be picked, this is CRITICAL.
- Fix direction: decide once from synced state (e.g. "any human faction lacks mk_fact"), so every machine makes the same decision, or remove the shutdown in MP.

### BOOT-2 MEDIUM — Per-local-faction script loading (pattern hazard)
- Where: `scripting.lua:54` `load_faction_script(local_faction)` and `load_faction_script(local_faction .. "_intro")`; files in `original/campaigns/main_attila/factions/*.lua`
- What: each machine `require`s `factions/<its local faction>.lua`. Today only `mk_fact_epirus/nicaea/trebizond.lua` exist, and they only call `set_intro_cinematic(...)` (UI-only, see common/mk1212_campaign_cutscenes.lua:70). No `*_intro.lua` exist, so `script_error` fires every time (harmless).
- Why it matters for MP: it is SAFE today. Any listener or state change that is ever added to a faction script would run only on the machine that plays that faction, a guaranteed desync.
- Fix direction: keep faction scripts UI-only; put gameplay logic in shared area scripts.

### BOOT-3 MEDIUM — `boot_req` swallows require failures, so the loaded area set can differ per machine
- **Status:** MITIGATED (2026-10-29) by the START-1 fix (`notes/mk1212_start.md`). A failed area's nil initializer is now reported and skipped, so the other areas still start on that machine. The failed area itself still differs, because its cause is a pack mismatch. `boot_req` is unchanged.
- Where: `scripting.lua:104-114` (`pcall(require, path)`), used for every area at `:118-140`
- What: a failing require is logged (`dev.log`, local file) and `script_error`'d, but boot continues without that area.
- Why it breaks MP: if one machine fails to load an area (different pack version, a local file problem in `dev.lua`'s config read, etc.), its `*_Initializer` global is nil. `start_game_all_factions()` then errors at that call on that machine only (mk1212_start.lua:62-73), and every later initializer is skipped there too. Listener sets diverge with no visible failure. Packs should match in MP, so this is fragile rather than a live bug.
- Fix direction: in MP, treat a boot failure as fatal for everyone (or at least make it loud), never a silent partial load.

### BOOT-4 LOW — `start_game_for_faction` is never defined
- Where: `scripting.lua:89-93`
- What: no file in `original/` defines `start_game_for_faction`, so `script_error` fires on every first tick. `start_game_all_factions()` still runs (`:95`). This is harmless; noted so nobody mistakes it for a load failure.

## Safe local-only uses
- `scripting.lua:47`/`:54`: the local faction picks which intro cinematic is set (UI only) for the current faction files.
- `dev.log` at `:42`, `:105-112`: writes to a local log file only (logging disabled by default, see notes/lua_scripts/dev.md).

## Dependencies
- `lua_scripts/dev.lua` (local file I/O on require), `lua_scripts/util.lua`, `mk1212_start.lua` (`start_game_all_factions`), every area `main.lua`.
