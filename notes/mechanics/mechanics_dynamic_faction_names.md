# mechanics/mechanics_dynamic_faction_names.lua
**MP status:** PARTIAL — `Add_Dynamic_Faction_Names_Listeners()` is called in MP (`original/campaigns/main_attila/mechanics/main.lua:44`); the decision registration/Add_Decision branches are gated `cm:is_multiplayer() == false` (`:44`, `:127`, `:255`, `:280`, `:291`), and in MP humans are auto-promoted instead (`:165`, `:179`, `:192`).
**Purpose:** Tracks a rank (county/kingdom/empire) per faction in `FACTIONS_DFN_LEVEL`, renames factions via `set_faction_name_override` when they reach region thresholds; in SP humans get "Found a Kingdom/Empire" decisions instead.

## Findings
### DFN-1 MEDIUM — State changes run at load time from the initializer
- Where: `original/campaigns/main_attila/mechanics/mechanics_dynamic_faction_names.lua:140` (`Global_DFN_Check()` at end of `Add_Dynamic_Faction_Names_Listeners`), which can call `DFN_Set_Faction_Rank` (`:166`, `:180`, `:193`) → `Rename_Faction` (`common/mk1212_common.lua:566-567`, `cm:set_faction_name_override`) + `cm:show_message_event` (`:268`).
- What: Every time the campaign is started *or loaded*, the first-tick initializer promotes any faction that crossed a threshold since the last human FactionTurnStart. This is a model change that no game event triggers.
- Why it matters for MP: deterministic as long as every machine runs the initializer on the same save at the same point (normal MP load). It breaks if any join/reload path runs the first-tick initializer on only one machine (e.g. a client-only reload/resync): that machine renames factions and fires events the others don't. It also makes "save → reload" give different results from "keep playing" (rank applied mid-round instead of at the next human turn start). UNVERIFIED whether Attila has any single-machine reload path in MP; confirm by testing a drop/rejoin.
- Fix direction: Don't change state in the initializer on loaded games (only on `is_new_game()`); leave promotion to FactionTurnStart.

### DFN-2 MEDIUM — HRE exclusions use a never-initialised `mkHRE` in MP
- Where: `:52`, `:81`, `:164`, `:178`, `:191`, `:229-234`, `:316-321`. `mkHRE` is created unconditionally by `require("mechanics/hre/mechanics_hre")` (`mechanics/main.lua:25`, `mechanics/hre/mechanics_hre.lua:10`), `mkHRE.factions = {}` (`mechanics/hre/mechanics_hre_factions.lua:31`), and it is populated only in `mkHRE:Add_Faction_Listeners` on a new game (`mechanics_hre_factions.lua:107-108`), which is SP-only (`mechanics/main.lua:34`).
- What: In MP `mkHRE` is truthy but `mkHRE.factions` is empty and `emperor_key` stays `"mk_fact_hre"`, so the "not an HRE member" check for empire formation always passes in MP.
- Why it matters for MP: not a desync (same on every machine), but MP rules differ from SP: HRE member factions (including human ones) auto-become empires in MP. This matters when HRE is re-enabled in MP, because DFN ranks already granted would conflict with HRE state.
- Fix direction: Gate the HRE checks on HRE actually being active (e.g. a flag set by Add_HRE_Listeners), or make it consistent when HRE gets enabled.

### DFN-3 HIGH — SP decision path is single-human and UI-driven (blocks enabling Decisions in MP)
- Where: `:45-106` (`Register_Decision` tooltips use `cm:get_local_faction()`, which is UI only); the callback `DFN_Set_Faction_Rank` is invoked from the Decisions panel click (`mechanics/decisions/mechanics_decisions_ui.lua:214-221`, passes `cm:get_local_faction()`); `Add_Decision("found_a_kingdom", faction_name, ...)` (`:129`, `:133`, `:301`, `:305`); `Enable_Decision`/`Disable_Decision`/`Remove_Decision` act by key only (`:168`, `:172`, `:182`, `:186`, `:257-259`, `:284-285`).
- What: Decisions are stored once per key (see DEC-1), so with 2 humans the second human's `found_a_kingdom` is silently dropped, and Enable/Disable/Remove for one human affects the other. The rank change is executed from a UI click on the clicking machine only.
- Why it would desync: host (France) clicks "Found an Empire" → `set_faction_name_override` + `FACTIONS_DFN_LEVEL["mk_fact_france"]=3` on the host only; the client still has rank 2 → divergent names, then different decisions/promotions later.
- Fix direction: Per-faction decision storage plus a synced UI→model path (UITriggerScriptEvent-style) carrying the faction key; until then keep the MP auto-promote branch.

### DFN-4 LOW — `DFN_Refresh_Faction_Name` writes a local debug file
- Where: `:324-331` → `DebugLog` (`mechanics/hre/mechanics_hre.lua:65-72`, `io.open` on a hard-coded `C:\Users\mitch\...` path).
- What/Why: Only called from HRE (`mechanics_hre_factions.lua:775-782`, SP-only today). No model effect (`io.open` fails silently on other machines), but it is `io.*` in a gameplay path.
- Fix direction: Remove the logging or make it a no-op.

## Safe local-only uses
- `ComponentLClickUp`/`PanelOpenedCampaign`/`TimeTrigger` listeners (`:22-42`, `:208-218`, `:334-361`): only `add_time_trigger` + `SetStateText` on the local faction panel; `cm:get_local_faction()` at `:337` is display-only.
- `cm:get_local_faction()` in the decision tooltip closures (`:48`, `:77`): string building only.
- `is_human()` checks (`:127`, `:146`, `:165`, `:171`, `:267`) read model state, identical on every machine.

## Dependencies
- `FACTIONS_DFN_LEVEL` is also written by kingdoms/* and byzantium (`kingdoms/kingdom_*.lua`, `byzantium/byzantium_reconquest.lua:264`) and read by Annex, Pope and HRE. It is saved via `SaveKeyPairTable` (`:374-377`; string order follows `pairs`, but it reloads into a keyed table).
- `FactionIsAlive` (`common/mk1212_common.lua:357`, also redefined in `civil_war_fix.lua:85`), `Rename_Faction` (`common/mk1212_common.lua:566`), decisions API (`mechanics/decisions/mechanics_decisions.lua`).
- UNVERIFIED: whether the game save persists `set_faction_name_override`. If not, names would revert after load on all machines (consistent, but wrong).
