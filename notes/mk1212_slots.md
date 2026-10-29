# mk1212_slots.lua
**MP status:** ACTIVE — `Add_MK1212_Slots_Listeners()` is called unconditionally (`mk1212_start.lua:61`).
**Purpose:** Settlement-panel "disclaimer" button. On accept, it writes `MK1212_10slots.exe` from `lua_scripts/slots_binaries.lua` and runs it to patch the game's hardcoded building-slot limit, then records the result in the per-machine `ScriptedValueRegistry` (`svr`).

## Findings

### SLOT-1 CRITICAL (impact UNVERIFIED) — A UI click patches the game binary on the clicking machine only
- **Status:** FIXED (2026-10-29) with a player rule | Confidence: MEDIUM
- **Fix:** in MP:
  - `src/campaigns/main_attila/mk1212_slots.lua:13-16` registers no slots UI;
  - `:217-219` makes `ModifyHardcodedLimits` a no-op even if it is called directly.

  This closes the in-campaign patch route.
- **Rule (decided 2026-10-29, revised the same day):** all MP players must be in the same patch state. The sessions here use *nobody patched*, which needs no setup. The ways to patch are the SP settlement-panel disclaimer or running `MK1212_10slots.exe` by hand. The main-menu route (`lua_scripts/frontend_disclaimer.lua`) is not loaded (`frontend_scripted.lua:78`). Whether the patch persists across launches is UNVERIFIED. The tracer header logs `slots_patch` per machine, so a mismatch is visible. See `CLAUDE.md` > Load order.
- **Proof:** `tests/slots_test.lua`:
  - MP: no click handler; a click and a direct call never write or run the exe (checked through the sandboxed `io`/`os` log);
  - SP: the button still patches.
- **Confidence reason:** campaign scripts can't see or enforce the patch state of each machine, so consistency rests on the player rule. A player who skips the disclaimer would still desync on building slots 6+. Possible later improvement: log `svr:LoadBool("SBOOL_Hardcoded_Limits_Modified")` per machine in MP.
- **SP change:** none.
- **In-game:** 2026-10-29, 2 environments: both tracer headers `slots_patch false`. The settlement panel (no slots button in MP) was not checked.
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
