# mk1212_slots.lua
**MP status:** ACTIVE — `Add_MK1212_Slots_Listeners()` is called unconditionally (`mk1212_start.lua:61`).
**Purpose:** Settlement-panel "disclaimer" button. On accept, it writes `MK1212_10slots.exe` from `lua_scripts/slots_binaries.lua` and runs it to patch the game's hardcoded building-slot limit, then records the result in the per-machine `ScriptedValueRegistry` (`svr`).

## Findings

### SLOT-1 CRITICAL (impact UNVERIFIED) — A UI click patches the game binary on the clicking machine only
- Where: `original/campaigns/main_attila/mk1212_slots.lua:63-75` (`button_exe_ok` → `ModifyHardcodedLimits()`), `:211-237` (`io.open("MK1212_10slots.exe","wb")`, `os.execute("MK1212_10slots.exe")`, `svr:SaveBool("SBOOL_Hardcoded_Limits_Modified", true)`), `:54` (`DISCLAIMER_ACCEPTED = svr:LoadBool(...)`)
- What: a `ComponentLClickUp` on one machine writes and runs an external exe that changes hardcoded game limits (building slots, going by the name and the frontend disclaimer). `svr` is local to the machine and persists across sessions.
- Why it breaks MP: game rules then differ between machines. Example: the host accepted the disclaimer earlier (patched), the client never did. The settlement slot count or building availability differs, and the simulation diverges as soon as anyone builds in the extra slot. What exactly the exe patches, and whether it needs a restart to take effect, is UNVERIFIED (the binary is opaque). The button is reachable in MP today.
- Fix direction: in MP, hide or disable the disclaimer and exe path, and require every player to have the same patch state before starting (it cannot be synced from Lua).

## Safe local-only uses
- `:101-104`, `:110-115`: `region_owning_faction:name() == cm:get_local_faction()` only schedules `Show_Slots_Button` (UI).
- `:119-199` `TimeTrigger_Slots_UI`: only UI (`SimulateClick` on the region tab and dropdown, `SetVisible`). Note: `SimulateClick` on the province list row is a local UI action, not a model change.
- `CreateDisclaimerPrompt` (`:201-209`): UI.

## Dependencies
- Globals `SETTLEMENT_PANEL_OPEN` (common/ui/mk1212_global_ui.lua:17,81,95), `REGION_SELECTED` (common/mk1212_common.lua:19,226; set from the UI-only `SettlementSelected`), `REGIONS_TO_PROVINCES_LIST`.
- `svr` (scripting.lua:26), `lua_scripts/slots_binaries.lua` (data).
- Frontend counterpart: `lua_scripts/frontend_disclaimer.lua` is not loaded (commented out at frontend_scripted.lua:78).
