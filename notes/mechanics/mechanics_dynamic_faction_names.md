# mechanics/mechanics_dynamic_faction_names.lua
**MP status:** PARTIAL — `Add_Dynamic_Faction_Names_Listeners()` is called in MP (`original/campaigns/main_attila/mechanics/main.lua:44`); the decision registration/Add_Decision branches are gated `cm:is_multiplayer() == false` (`:44`, `:127`, `:255`, `:280`, `:291`), and in MP humans are auto-promoted instead (`:165`, `:179`, `:192`).
**Purpose:** Tracks a rank (county/kingdom/empire) per faction in `FACTIONS_DFN_LEVEL`, renames factions via `set_faction_name_override` when they reach region thresholds; in SP humans get "Found a Kingdom/Empire" decisions instead.

## Findings
### DFN-1 MEDIUM — State changes run at load time from the initializer
- **Status:** FIXED (2026-11-03) | Confidence: MEDIUM
- **Fix:** on a loaded MP game, `Add_Dynamic_Faction_Names_Listeners` no longer runs `Global_DFN_Check`; it only rebuilds the MP panel entries (`DFN_MP_Panel_Sync`, Lua-only, from saved levels and the model). A promotion earned since the last human turn start lands at the next human turn start, on every PC. New MP games and SP unchanged (`src/campaigns/main_attila/mechanics/mechanics_dynamic_faction_names.lua`, end of `Add_Dynamic_Faction_Names_Listeners`).
- **Proof:** `tests/mechanics/dfn_load_mp_test.lua`: a loaded MP game renames no one at the first tick (against the old code the AI faction was promoted there); a PC that loads the save alone and one that kept playing (listeners only, no load path) give identical logs and draws from the load through the next human turn start, with the promotion at that turn start (against the old code the lone PC renamed before it); the panel still lists each human's rank-ups after a load; a new MP game and an SP load still promote at the first tick.
- **Confidence reason:** the fix removes every model change from this load path in MP, so it holds whatever Q5 answers. MEDIUM because the case it guards (one PC reloading alone) is not known to happen in Attila MP, and the test stands in for it. MP difference, deliberate: a save loaded mid-round promotes at the next human turn start instead of at load, as a campaign that kept running would. Until then a human who crossed a threshold still sees that rank-up in the MP panel (cosmetic; the button already says it happens automatically).
- **In-game:** not yet tested (Q5)
- Where: `original/campaigns/main_attila/mechanics/mechanics_dynamic_faction_names.lua:140` (`Global_DFN_Check()` at end of `Add_Dynamic_Faction_Names_Listeners`), which can call `DFN_Set_Faction_Rank` (`:166`, `:180`, `:193`) → `Rename_Faction` (`common/mk1212_common.lua:566-567`, `cm:set_faction_name_override`) + `cm:show_message_event` (`:268`).
- What: Every time the campaign is started *or loaded*, the first-tick initializer promotes any faction that crossed a threshold since the last human FactionTurnStart. This is a model change that no game event triggers.
- Why it matters for MP: deterministic as long as every machine runs the initializer on the same save at the same point (normal MP load). It breaks if any join/reload path runs the first-tick initializer on only one machine (e.g. a client-only reload/resync): that machine renames factions and fires events the others don't. It also makes "save → reload" give different results from "keep playing" (rank applied mid-round instead of at the next human turn start). UNVERIFIED whether Attila has any single-machine reload path in MP; confirm by testing a drop/rejoin.
- Fix direction: Don't change state in the initializer on loaded games (only on `is_new_game()`); leave promotion to FactionTurnStart.

### DFN-2 MEDIUM — HRE exclusions use a never-initialised `mkHRE` in MP
- **Status:** RESOLVED by HREF-1 (2026-10-31), no change | Confidence: HIGH
- **Reason:** HRE is on in MP since slice B (`notes/mechanics/hre/MP_PLAN.md`), so `mkHRE.factions` and `emperor_key` are live and saved there, and the exclusions work as in SP. Covered by `tests/mechanics/dfn_panel_mp_test.lua`.
- Where: `:52`, `:81`, `:164`, `:178`, `:191`, `:229-234`, `:316-321`. `mkHRE` is created unconditionally by `require("mechanics/hre/mechanics_hre")` (`mechanics/main.lua:25`, `mechanics/hre/mechanics_hre.lua:10`), `mkHRE.factions = {}` (`mechanics/hre/mechanics_hre_factions.lua:31`), and it is populated only in `mkHRE:Add_Faction_Listeners` on a new game (`mechanics_hre_factions.lua:107-108`), which is SP-only (`mechanics/main.lua:34`).
- What: In MP `mkHRE` is truthy but `mkHRE.factions` is empty and `emperor_key` stays `"mk_fact_hre"`, so the "not an HRE member" check for empire formation always passes in MP.
- Why it matters for MP: not a desync (same on every machine), but MP rules differ from SP: HRE member factions (including human ones) auto-become empires in MP. This matters when HRE is re-enabled in MP, because DFN ranks already granted would conflict with HRE state.
- Fix direction: Gate the HRE checks on HRE actually being active (e.g. a flag set by Add_HRE_Listeners), or make it consistent when HRE gets enabled.

### DFN-3 HIGH — SP decision path is single-human and UI-driven (blocks enabling Decisions in MP)
- **Status:** RESOLVED by decision (2026-10-30), see DFN-5: MP keeps 1212's automatic rank-up; nothing is enacted from the panel in MP (DEC-UI-1), so the click path never runs there.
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

### DFN-5 (DEC-UI-4) — MP panel shows the rank-ups, which stay automatic
- **Decided (user, 2026-10-30):** in MP the rank-ups and the Roman Empire stay automatic, as their effect is only a rename (plus the rank number, a message and, for Rome, the "the Glorious" nickname); no bonuses or effect bundles. They are shown in the Decisions panel with 1212's own conditions, and the accept button says they happen automatically.
- **Status:** DONE (2026-10-30) | Confidence: HIGH
- **Confidence reason:** the entries come only from saved ranks and 1212's static lists inside events every machine runs; the rank-up itself is 1212's unchanged automatic path. UI only otherwise.
- **Limits (LOW):** after a formation in a dilemma answer, the panel catches up at the next human turn start; a dead human faction keeps its entries. Both cosmetic and the same on every machine.
- **Fix:** `src/.../mechanics/mechanics_dynamic_faction_names.lua`. Both `Register_Decision` calls now also run in MP (tooltips read the local faction, UI only; they show the required regions, 4 and 18, and the current total). In MP, `Global_DFN_Check` ends with `DFN_MP_Panel_Sync`, which gives every human faction the rank-ups it can still reach, from saved ranks and 1212's own lists (the same on every machine): "Found a kingdom" at rank 1 unless a scripted kingdom event covers it, "Found an empire" at rank 1-2 unless a scripted empire event covers it, or at rank 4 when 1212 has a rank-5 name for the faction (the four Persian factions have none, so a Persia former gets no entry; its tooltip would fail on hover. SP has the same latent tooltip error, untouched). Entries are never enabled (the rank-up is automatic) and go once the rank is reached. `Global_DFN_Check` runs on load and at each human's turn start, so older MP saves get the entries. The accept button's MP tooltip is "This happens automatically once the conditions are met." (`mechanics_decisions_ui.lua`, DEC-UI-4). The automatic rank-up itself is unchanged.
- **Proof:** `tests/mechanics/dfn_panel_mp_test.lua` (11 tests): both entries per human duchy, the same list and saved value on machines with different local factions, none for AI; registered in MP; reaching 4 and 18 regions still ranks up on its own and drops the entry; rank 4 holds "Found an empire"; a scripted-kingdom faction holds no "Found a kingdom"; a rank-4 faction without a rank-5 name gets no entry, and the real lists lack it only for the four Persian factions; an older save gets the entries; state log and draws identical across machines; SP unchanged. 7 fail without the change.
- **In-game:** not yet tested.

### DFN-6 — 1212 25.11.26's guards for ranks with no name (Persian factions), taken into our copy (S-006)
- Where: `original/.../mechanics_dynamic_faction_names.lua:96` (the "Found an empire" tooltip falls back to the current name), `:191-195` (a rank-4 faction with no `_lvl5` name is not promoted; SP removes its "Found an empire"), `:232` (`Get_DFN_Localisation` keeps the base name instead of nil), `:261-264` (`DFN_Set_Faction_Rank` returns for a rank with no name).
- MP: model state from 1212's static name lists, the same on every PC. `DFN_MP_Panel_Sync` already gave such a faction no "Found an empire" (DFN-5), and still does.
- **Status:** FIXED (rebase, 2026-11-27) | Confidence: HIGH
- **Fix:** upstream's four changes taken verbatim into `src/`, over DFN-1 (no promotion at an MP load), DFN-5 (registration and the panel in MP, `DFN_MP_Panel_Sync`).
- **Proof:** `tests/mechanics/dfn_panel_mp_test.lua`, "S-006": a Persian human at rank 4 with 18 regions is not promoted in MP, its name is the base name, the log and draws are equal on two machines; a rank-up to a nameless rank does nothing; a save at a nameless rank keeps the base name; SP drops "Found an empire" and the tooltip shows the base name. The made-up test factions in `dfn_panel_mp_test.lua` and `dfn_load_mp_test.lua` now have rank names, as 1212's real ones do, since a rank without a name is now refused.
- **Confidence reason:** upstream's code unchanged; static lists only.
- **In-game:** not yet tested. A Persian faction past 18 regions shows it.

## Dependencies
- `FACTIONS_DFN_LEVEL` is also written by kingdoms/* and byzantium (`kingdoms/kingdom_*.lua`, `byzantium/byzantium_reconquest.lua:264`) and read by Annex, Pope and HRE. It is saved via `SaveKeyPairTable` (`:374-377`; string order follows `pairs`, but it reloads into a keyed table).
- `FactionIsAlive` (`common/mk1212_common.lua:357`, also redefined in `civil_war_fix.lua:85`), `Rename_Faction` (`common/mk1212_common.lua:566`), decisions API (`mechanics/decisions/mechanics_decisions.lua`).
- UNVERIFIED: whether the game save persists `set_faction_name_override`. If not, names would revert after load on all machines (consistent, but wrong).
