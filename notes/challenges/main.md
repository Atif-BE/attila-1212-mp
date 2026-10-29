# challenges/main.lua
**MP status:** ACTIVE (initializer runs in MP; challenges normally off) — `Challenge_Initializer` (`original/campaigns/main_attila/challenges/main.lua:20-38`, called from `mk1212_start.lua:63`) has no `is_multiplayer()` gate, although `lua_scripts/frontend_mp_campaign.lua:13` lists Challenges as disabled in MP.
**Purpose:** Reads which challenges (Judgement Day, No Retreat, This Is Total War) were picked in the frontend, saves them, and registers each challenge's listeners.

## Findings
### CHAL-1 MEDIUM — challenge flags come from the per-machine ScriptedValueRegistry
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** `src/campaigns/main_attila/challenges/main.lua:21-27`. In MP, `Challenge_Initializer` sets every `CHALLENGES_ENABLED` entry to false and returns before any registry read or listener.
- **Proof:** `tests/frontend_flags_test.lua`:
  - MP new game with every registry flag on: none registered;
  - MP loaded save with all challenges on (through the load callback): none registered;
  - SP: all three registered, as before.
- **Confidence reason:** same as LUCK-1. The challenge files have no top-level side effects.
- **SP change:** none.
- **In-game:** not yet tested.
- Where: `original/campaigns/main_attila/challenges/main.lua:21-25` (`svr:LoadBool("SBOOL_challenge_"..k)` on new game), then `:27-37`.
- What: the frontend resets all `SBOOL_challenge_*` to false on every frontend screen transition (`original/lua_scripts/frontend_challenges.lua:51-56`) and only offers the menu for `sp_grand_campaign` (`:58`). So reaching an MP lobby resets them, and in practice every machine reads false.
- Why it desyncs / breaks MP: protection relies only on that frontend reset (UNVERIFIED for a client joining by invite or another path that skips a FrontendScreenTransition). If one machine read true, it alone would register e.g. `This_Is_Total_War` (`force_declare_war`, `force_diplomacy` for every AI vs every human) or `Judgement_Day` (`force_change_cai_faction_personality`) → immediate desync.
- Fix direction: force all `CHALLENGES_ENABLED` to false when `cm:is_multiplayer()`.

### CHAL-2 LOW — `pairs()` over CHALLENGES_ENABLED
- Where: `:22`. Order only affects which LoadBool runs first; there are no state changes in the loop. SAFE.

## Dependencies
- challenge_judgement_day.lua / challenge_no_retreat.lua / challenge_this_is_total_war.lua: each is deterministic once enabled (model `is_human()` only). `this_is_total_war` also sets `STORY_EVENTS_ENABLED = false`, calls `Force_Stop_Papal_Favour_System()`, `WarWearinessNerf()` and per-machine `ui_state` (UI). Its "FactionTurnEnd" listener is actually bound to `FactionTurnStart` (challenge_this_is_total_war.lua:20-26), which is harmless. No Retreat's `override_ui` is UI-only.
- `SaveBooleanPairTable`/`LoadBooleanPairTable` (common).
