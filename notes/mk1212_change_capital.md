# mk1212_change_capital.lua
**MP status:** ENABLED in MP with TWASE `1.4.0-mp2` on every PC (CAP-3, 2026-11-06); off in MP otherwise. In `original/` `Add_MK1212_Change_Capital_Listeners()` is only called in SP (`mk1212_start.lua:75-79`).
**Purpose:** Adds a "change capital" button to the settlement panel. On confirm, it autosaves, writes `faction_capital_change.exe` (from `lua_scripts/change_capital_binaries.lua`), runs it with the selected region index to rewrite the save, then `quick_load`s.

## Findings

### CAP-1 HIGH — The whole mechanic is "edit the save file on this PC, then reload", which cannot work in MP
- Where: `original/campaigns/main_attila/mk1212_change_capital.lua:239-254` (`button_change_capital_ok` → `cm:autosave_at_next_opportunity()` / `Save_Game_Ironman`, time triggers `Run_Change_Capital_Executable` 0.5 s and `Reload_Game` 3 s), `:296-302` (`root:TriggerShortcut("quick_load")`), `:303-434` (`io.open`, `os.remove`, `os.execute("faction_capital_change.exe <idx> attila")`)
- What: it is driven by a UI click (`ComponentLClickUp`) and real-time `TimeTrigger`s. It uses local file I/O and an external process that changes the local save, then a local quick-load.
- Why it breaks MP: only the clicking machine edits its save and reloads. Other machines keep the old capital, or the session breaks when one peer quick-loads. Even with a sync message, every machine would need to run the exe on an identical save at the same model point and reload together. That is not something Lua can coordinate.
- Fix direction: keep disabled in MP; a capital change would need an engine-supported, synced command (none known in Attila's `cm` API: UNVERIFIED).

### CAP-2 MEDIUM — Region index selection relies on UI-only `REGION_SELECTED`
- Where: `:306-310` (`regions_to_arrays[i] == REGION_SELECTED`), `:436-437`
- What: the target region comes from `REGION_SELECTED`, which `SettlementSelected` sets on the selecting machine only (common/mk1212_common.lua:223-227). This is a further blocker if the mechanic were ever made MP-aware.

### CAP-3 — Change Capital in MP through TWASE (U1 + L1, plan agreed with the user 2026-11-06)
- **Goal:** the settlement panel's button works in MP. The click goes through `MP_Send` (U1). The region travels as an explicit key instead of `REGION_SELECTED` (CAP-2, blocker 2). Every PC sets the capital at the same model point through a new TWASE function. **SP keeps 1212's exe path unchanged** (user, 2026-11-06).
- **What 1212's tool changes (decompiled with ilspycmd, 2026-11-06).** `faction_capital_change.exe` (`Program.cs`) loads the newest save in `%APPDATA%\The Creative Assembly\attila\save_games`. It goes to `COMPRESSED_DATA/CAMPAIGN_ENV/CAMPAIGN_MODEL/WORLD/FACTION_ARRAY`, takes the **first** faction's `FACTION` record, and sets its child nodes 21 and 22 to the region id passed on the command line. That id is the index into `regions_to_arrays`, which is the region's id in `REGIONS_ARRAY`. Nothing else is changed: the reload rebuilds the rest. Always editing the first faction is another reason the tool can't work in MP.
  - In 1212's start position, nodes 21 and 22 of every faction hold its capital's region id, e.g. England 101 (`att_reg_britannia_superior_londinium`) and Portugal 96 (Olisipo). Node 19 is `CAMPAIGN_SHROUD`. Read with `tools/attila_esf.py`.
- **Engine (`empire.retail.dll`, Steam build, RVAs; Ghidra 2026-11-06):**
  - No `CCQ_*` command changes a capital (all 198 checked).
  - `FACTION + 0x890` is `REGION*`, the current capital.
    - `home_region` (0x848DE0) reads it, and `has_home_region` (0x8480B0) checks it for null.
    - `REGION::is_capital` (0x949660) is live: `owner + 0x890 == region`.
  - `FACTION + 0x894` is `REGION*`, the home or original capital. Winning it back makes it the capital again (0x6F9690).
  - `FACTION + 0x898` is the home capital's `regions` record field `+0x94` (0x957740), a grouping the engine uses to choose a new capital (0x72C6F0). It is not saved.
  - Save: 0x6DF700 writes the region ids of `+0x890` and `+0x894` as nodes 21 and 22. Load: 0x6CA3C0 reads them. The post-load resolve (0x725CD0) turns the ids into pointers and sets `+0x898` from `+0x894`.
  - Losing the capital: 0x7082D0 clears `+0x890`, then 0x720CB0 stores the region 0x72C6F0 picks, which can be none. These are plain stores: no event, cache or UI refresh. The "capital lost" message is UI only.
  - Faction region list: data at `+0x8D8`, count at `+0x8D4`. Alive marker: `+0x800`.
- **Consequence:** writing `+0x890 = +0x894 = region` and `+0x898 = *(*(region + 0x50) + 0x94)` gives the same state as the tool's save edit after a reload. TWASE does this write in `twase.set_faction_capital(faction, region)`.
- **Risks:**
  - Something built at turn start or load may cache the old capital (AI, effects, the map icon). Not all ~130 readers of `+0x890` are traced. This runs the same on every PC, so it's a gameplay risk, not a desync. In-game check needed.
  - As with the tool, winning back the old capital no longer restores it, because `+0x894` moved.
- **Status:** FIXED (2026-11-06) | Confidence: MEDIUM
- **Fix:**
  - **TWASE fork:** `twase.set_faction_capital(faction, region)` (`src/core/FactionCapital.hpp`, `LuaApi.cpp`), in version `1.4.0-mp2`. It refuses a missing or destroyed faction, a missing region, a region the faction doesn't own, and the current capital, and then writes nothing.
  - **`src/campaigns/main_attila/mk1212_change_capital.lua`:**
    - In MP the button shows only with the path on (`Change_Capital_MP_Path`: `MP_Send_Available()` and the TWASE function), for the local faction's own region other than its capital, on its own turn (`Change_Capital_MP_Allowed`). Otherwise it is hidden.
    - OK sends `MP_Send("change_capital", {region})` and unlocks the prompt: no autosave, exe or reload. The prompt's header drops "Run Executable".
    - The handler (`Change_Capital_MP`) re-checks on every PC from the model: the sender's turn, region ownership, and not already the capital. Its only other gate is the TWASE function being present, not the per-machine handshake table. Then it calls TWASE and hides the button on the sender's PC.
  - **`mk1212_start.lua`:** the listeners start in MP too.
  - **`common/mk1212_mp_send.lua`:** the hello carries the capability (`c=capital` or `none`), so a PC whose TWASE lacks the function turns the whole path off for everyone, even with the same version string (review, HIGH). `MP_SEND_PROTOCOL` is 12.
  - **Tracer v15:** `cap=` on each faction's `D` line.
  - **SP:** unchanged.
- **Proof:**
  - `tests/mk1212_change_capital_test.lua`:
    - host and client each move their capital on their own turn, and both machines log the same `set_faction_capital`, draws and saves;
    - only the confirming PC sends;
    - refusals on every machine: not the sender's turn, a region not owned, the current capital, an unknown region, missing data;
    - the button rules, including hiding;
    - one PC with the function and one without (same version): the path is off and nothing is sent;
    - without TWASE: nothing;
    - SP matches `original/` (autosave, exe and reload triggers).
  - `tests/mk1212_start_test.lua` (MP initializers), `tests/tracer_test.lua`.
  - In the TWASE fork: `tests/faction_capital.cpp` (the write and each refusal on fake objects).
- **Confidence reason:**
  - The Lua path follows the other `MP_Send` features, which passed on the rig.
  - The engine write matches what 1212's save edit plus reload produces (decompiled and read in the engine).
  - Not traced: whether anything cached at turn start or load keeps the old capital until it is rebuilt. That would be the same on every PC. HIGH after a rig session shows the icon moved, identical `cap=` lines, a clean next turn and a save and reload that keeps it.
- **In-game, rig 2026-11-06 21:50 (2 instances, 1 PC, host Sicily, client Genoa): FAILED, fixed since.**
  - The click sent `change_capital` and both PCs ran the handler. 1212's rule passed, but TWASE refused: `Change_Capital_MP: mk_fact_sicily to att_reg_magna_graecia_rhegium refused (the faction does not own the region)`.
  - Cause: the faction's region list at `+0x8D8` holds pointers to slots that hold the `REGION*` (the Lua `region_list`, 0x85CC80, reads `**entry`), and the check compared the entries themselves. It now dereferences each entry (TWASE `FactionCapital.hpp`, test "an empty entry in the list"; the fake objects follow the real layout).
  - Nothing was written on either PC, so they stayed in sync.
  - Also seen: the prompt still showed 1212's text about saving, running an executable and reloading. That is the layout's body (`text_tx`, loc `text_tx_NewState_Text_100047`) and the OK tooltip ("Accept & Run Executable"). In MP both are now replaced.
- **In-game, rig 2026-11-06 21:57 (2 instances, 1 PC, host Sicily, client Ayyubids, TWASE `1.4.0-mp2` with the fix): PASSED on turn 1.**
  - Each player changed their capital from the settlement panel and accepted (user: "seems to work, just changed both capitals").
  - Both logs give `cap=att_reg_magna_graecia_rhegium` for Sicily and `cap=att_reg_aegyptus_oxyrhynchus` for the Ayyubids.
  - All 1767 `D` lines and 185 `S` hashes are identical. The state calls (`C`, without UI timers) are identical. The `E` lines are identical as far as the host's log goes; the client's log has 5 more of the Zengids' turn, cut when the game closed.
  - No `SERR` from Change Capital, and no desync.
  - **Final logs (game closed on turn 2):** both new capitals held through the round. All 268 `cap=` lines match, and so do all 1987 `D` lines, 370 `S` hashes and the `A`/`R`/`X` lines.
    - The only differences are the last event. On turn 2 the host answered 1212's `mk_dilemma_story_sicily_war_with_hre` and the game was closed right after the click.
    - The client's log already has the `DilemmaChoiceMadeEvent` (choice 0) and its effects (war on the HRE, the Frankfurt mission). The host's log stops before its own copy arrived through the command queue. That's where the logs end, not a desync.
  - Not yet seen: more turns after a change, a save and reload, the SP console check, and two real PCs.
- **In-game, still to check:**
  - in SP, from the console: `twase.set_faction_capital(...)`, then a save and reload;
  - on the rig: each human moves their capital, and 2+ turns pass with no desync.

## Safe local-only uses
- `:440` `region_owning_faction:name() == cm:get_local_faction()`: decides whether to show the button (UI only).

## Dependencies
- `REGION_SELECTED`, `SETTLEMENT_PANEL_OPEN`, `IRONMAN_ENABLED`/`Save_Game_Ironman` (ironman area), `util.fileExists` (local I/O), `find_uicomponent_by_table` (vanilla lib / logging_callbacks.lua).
