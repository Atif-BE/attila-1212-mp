# mk1212_change_capital.lua
**MP status:** DISABLED — `Add_MK1212_Change_Capital_Listeners()` is only called in SP (`mk1212_start.lua:75-79`). The file is still `require`d in MP (scripting.lua:122), but that only defines functions and a local table.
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

## Safe local-only uses
- `:440` `region_owning_faction:name() == cm:get_local_faction()`: decides whether to show the button (UI only).

## Dependencies
- `REGION_SELECTED`, `SETTLEMENT_PANEL_OPEN`, `IRONMAN_ENABLED`/`Save_Game_Ironman` (ironman area), `util.fileExists` (local I/O), `find_uicomponent_by_table` (vanilla lib / logging_callbacks.lua).
