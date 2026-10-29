# MP status overview

The baseline audit was done on 2026-10-29. All 157 Lua files in `original/` were reviewed. Findings are in the per-script notes under `notes/`, at the same relative path as the script. IDs (e.g. `MONG-1`) refer to those notes.

Severity:
- **CRITICAL**: runs in MP today and can desync.
- **HIGH**: would desync or break if the disabled script were enabled.
- **MEDIUM**: fragile, or breaks with 2+ humans.
- **LOW**: cosmetic or minor.

## Questions already settled

| Question | Answer | Evidence |
|---|---|---|
| Is `cm:random_number` synced? | **Yes.** It is built from `cm:model():random_percent(50)` draws. It is safe only if every machine makes the same draws in the same order. | `reference/vanilla/script/_lib/lib_campaign_manager.lua:1868-1924` |
| Does the Pope UI run in MP? | **No.** Crusades and Pope UI listeners are SP-only. Favour, excommunication and succession do run in MP. | `original/.../mechanics/pope/mechanics_pope.lua:53-59` |
| Does `!1212ad_mp_fixes.pack` (Sol Invictus) touch scripts? | **No.** It holds variant meshes, 76 terrain capture-location XMLs and two `battlefield_buildings` DB tables. The LOD packs hold only models. There is no overlap with our Lua work. | `source-packs/!1212ad_*.pack`, `reference/1212ad_*/credits/` |

Consequence of the first answer: the remaining RNG risk is draws that happen on only one machine, not the RNG source itself. Any `cm:random_number` or `random_percent` call made from a UI handler, a real-time timer or a local-faction branch moves the shared model RNG sequence on that machine only. Known case: `HREV` `mechanics_hre_events.lua:277`, which is SP-only today. Plain `math.random` touching state is always a desync.

## Live in MP today: fix first

| ID | Script | Problem | Confidence |
|---|---|---|---|
| MONG-1 | mongols/mongol_invasion.lua:338-339 | `math.random` x/y fed into `create_force`. It hits pre-turn-15 AI top-ups and the turn-15 invasion. | Confirmed in code |
| TIM-1 | timurids/timurid_invasion.lua:127-128 | Same pattern as MONG-1, for the turn-337 invasion. | Confirmed in code |
| LUCK-1 | luckynations/lucky_nations.lua:16 | The enable flag is read from each machine's local registry (`svr:LoadBool`), with no MP gate. One machine alone applies `treasury_mod` +2500 and the bundles. | Confirmed in code |
| IRON-1..3 | ironman/ironman.lua | Same per-machine registry flag. Ticking Ironman also turns Lucky Nations on. `end_turn` is decided by the local faction. | Code. Frontend reset may hide it in practice. |
| CHAL-1 | challenges/main.lua | Same per-machine registry flag pattern. | Code. Frontend reset may hide it. |
| SLOT-1 | mk1212_slots.lua:211-237 | A UI click writes and runs `MK1212_10slots.exe`, which patches game slot limits on that PC only. | Mechanism confirmed. Impact on rules unverified. |
| VAS-1..4 | common/mk1212_vassal_tracking.lua:110-217 | The vassal table is changed from 0.1 s / 0.5 s real-time triggers through single-slot stashes. It feeds the Pope crusade logic. | Depends on timer semantics in MP (Q1) |
| PFAV-2 | mechanics/pope/mechanics_pope_favour.lua:529 | A real-time `TimeTrigger` gates a post-battle favour change. | Depends on Q1 |
| PFAV-x | mechanics/pope/mechanics_pope_favour.lua | Lifting excommunication always raises a Lua error (`FACTIONS_DFN_LEVEL(...)` is called as a function). It is the same on every machine, but it drops later listeners (see EH-1). | Code |
| WW-1 | mechanics/mechanics_war_weariness.lua:67-79 | `TURN_AT_WAR` is scaled by `difficulty_level()`. If that returns each player's own difficulty in MP, different bundles are applied on each machine. | Unverified (Q2) |
| MECCA-1 | mechanics/islam/mechanics_islam_mecca.lua:213 | Razing Mecca hits an undefined global and raises an error after some bundles have already been applied. Deterministic, but see EH-1. | Code |
| POPE (succession) | mechanics/pope/mechanics_pope.lua | Succession runs once per human turn start, so it rolls N times per round with N humans. Deterministic, but the odds differ from SP. | Code |

**EH-1** (`script/_lib/lib_event_handler.lua:156`): listener callbacks run without `pcall`. An error that happens on only one machine skips every later listener for that event on that machine. This turns any machine-local error into a desync and makes deterministic errors silently drop features.

## Open questions to settle in game

These are minor and **not blocking**. Work proceeds on the working assumptions in `PLAYBOOK.md`, and fixes that depend on an assumption are marked MEDIUM confidence.

| # | Question | Why it matters | Cheapest test |
|---|---|---|---|
| Q1 | Do `TimeTrigger` / `cm:callback` fire in model lockstep in MP, or on each machine's real-time clock? | VAS-1, PFAV-2, `Transfer_Region_To_Faction` (common:556, used by the England/France stories), and the HRE Frankfurt transfer. | Log the turn and the model state at each trigger on host and client. |
| Q2 | Does `cm:model():difficulty_level()` return the same value on every machine in MP? | WW-1 | Log it on host and client with different difficulty settings. |
| Q3 | Is `show_message_event(cm:get_local_faction(), ...)` model state or UI only? | It is used in almost every area. | Send one to the host's faction only and check whether the client still matches. |
| Q4 | Does the Las Navas forced `cm:attack` on the first tick behave in MP? | NAV-1..3 | First turn of an MP campaign as Castile/Navarre. |
| Q6 | Does a human's dilemma choice fire `DilemmaChoiceMadeEvent` on every machine with the same choice index? | Decides whether dilemmas can carry player choices (blocker 1) | Custom dilemma for the client's faction at turn start; log on both machines. |
| Q5 | Is `set_faction_name_override` saved? Does an MP drop/rejoin rerun the first-tick initializer on one machine only? | DFN-1 | Rename, save, reload or rejoin, then compare. |

## Shared blockers for enabling the disabled scripts

These come up again and again. Each needs one shared solution before any script that depends on it can be enabled:

1. **Synced path from a UI click to game state.** Annex Vassals, Buffer States, Region Trading, Decisions, Occupation decisions, HRE (6 buttons), Population UI, Pope UI/Crusades and Change Capital all change model state straight from `ComponentLClickUp`. Some go through a real-time timer. There is no existing sync: `mk1212_networking.lua` is a broken chat hack that is never required. **Attila's engine has no general way to sync a click** (`empire.retail.dll` has no `UITriggerScriptEvent`/`TriggerCampaignScriptEvent`; checked 2026-10-29). The options are, in order: make it automatic, use a dilemma issued from a model event, use a native synced action, or keep it SP-only. See `PLAYBOOK.md` U1 and Q6.
2. **Per-machine UI selection globals reaching state changes.** `LAST_CHARACTER_SELECTED`, `ARMY_SELECTED_*`, `REGION_SELECTED` and `DIPLOMACY_SELECTED_FACTION` (COM-3, GUI-2). The synced event must carry explicit keys (CQI, region key, faction key) in place of these globals.
3. **`cm:get_local_faction()` deciding state.** Examples: HRE electors, crusade mission keys, decision callbacks, annexation, the Ironman end-turn.
4. **Real-time timers deciding state.** This depends on Q1. The fix direction is to act directly on the model event or the next model event, not after a delay.
5. **Single-human assumptions.** `HUMAN_FACTIONS[1]/[2]` (Plague, Mongols, Timurids, Hajj), logic that runs on "the human's turn start" (Pope succession, age traits, HRE checks), decisions stored once per key, `FACTION_TURN` used as the acting faction.
6. **Save/load.** `SACKED_SETTLEMENTS` is saved with the array `SaveTable` and comes back empty (common:704/715). Floats are saved with `tostring`. Several flags are never saved (HRE `election_in_progress`, `AT_WAR_WITH_POPE`, `REGION_TO_TRANSFER`, Reconquista trackers). Population and HRE crash when enabled mid-campaign.
7. **Hidden coupling.** The `mkHRE` and `POPULATION_REGIONS_POPULATIONS` globals exist in MP even though their systems are off. Truthiness checks therefore take SP-only branches (DFN, Annex, HRE reforms). Islam and Pope share the sack token, so the result depends on listener order. Listener names collide.

## Per-area summary

| Area | MP state today | Worst | Notes |
|---|---|---|---|
| Boot (`scripting`, `mk1212_start`) | Active | MEDIUM | Initializers run with no `pcall`. `boot_req` hides failed loads. A per-machine `cm:shutdown()` check. |
| Slots / Change Capital | Slots active, Capital SP-only | CRITICAL / HIGH | External exes patch the local game or save. |
| common (`mk1212_common`, vassal tracking, region loc, global UI) | Active | CRITICAL (VAS) | See VAS, COM-2..8, LOC, GUI. |
| Occupation decisions | SP-only | HIGH | UI pick + local faction + timer |
| Networking | Never required | HIGH | Broken. Defines `TimeTrigger_Pope_UI`, which collides with the Pope UI handler. |
| Mongols / Timurids invasions | Active | CRITICAL | `math.random` spawns. Duplicate precursor incidents with 2+ humans. |
| Mongol historical army | Off (flag) | HIGH | Real-time callback retries |
| Lucky Nations / Ironman / Challenges | Registry flag | CRITICAL / HIGH / MEDIUM | Force off in MP |
| Kingdoms (8 formable) | Partial | HIGH (latent) | MP auto-forms deterministically. The SP decision path uses the local faction. |
| Byzantium (greek fire, reconquest) | Partial | HIGH | Greek fire `math.random` is hidden only by a nil bug. `BYZ_ANATOLA` typo. |
| Story (England, France, Reconquista, ...) | Active | MEDIUM | Nil errors, unsaved trackers, missions overridden when two humans play |
| Nicknames | Active | MEDIUM | `cm:random_number` inside `pairs()`, on display-only state |
| Starting battle Las Navas | Active | MEDIUM | Q4 |
| Mechanics: Settle Upkeep, Silk Road, Plague | Active | MEDIUM | Plague messages only `HUMAN_FACTIONS[1]/[2]` |
| Mechanics: War Weariness | Active | MEDIUM→CRITICAL? | Q2 |
| Mechanics: Dynamic Faction Names | Partial | HIGH (if Decisions enabled) | HRE members can become empires in MP (empty `mkHRE`) |
| Islam (Mecca active, Hajj not required) | Active | MEDIUM / HIGH | Mecca errors. Hajj is hard-coded to P1/P2. |
| Pope: favour, succession | Active | CRITICAL (PFAV-2, depends on Q1) | The excommunication-lift error. Double registration on revival. |
| Pope: crusades, UI, college | SP-only / not required | HIGH | Local faction, `pairs()` RNG order, real-time Jerusalem transfer |
| HRE (8 files) | SP-only | HIGH | UI votes and reforms, local elector, timers |
| Population (3 files) | SP-only | HIGH | UI-side manpower changes, recruitment mirror, mid-campaign enable crash |
| Annex / Buffer / Region Trading / Decisions | SP-only | HIGH | Blocker 1 |
| `lua_scripts` (dev, util, ancillaries, frontend) | Library / frontend | MEDIUM | Local file and registry reads. Frontend `svr` flags carry into the campaign. |

## Bugs that are the same on every machine (not desyncs, but noted)

These are not desyncs, but fixing them changes gameplay, so each fix needs a deliberate decision and an SP regression test:
- POP-6: rebellion population cost never applies (`toupper`). Raiders never cleared (`not a == b`). Replenishment cost overwritten.
- `pretender_crash_stopgap.lua:82`: a `< 0` check that is never true.
- HRE: calls to undefined functions (`elections:550`, `reforms` `grant_faction_handover`).
- Story: nil `faction_list`/`england` (France), undefined `mission_name` (England).

## Suggested order of work

1. **Cheap, high-value MP fixes:**
   - MONG-1 and TIM-1: replace `math.random` with `cm:random_number`.
   - LUCK-1, IRON and CHAL: force off when `cm:is_multiplayer()`.
   - SLOT-1: block in MP.

   Each one is test-first with a determinism test.
2. **Remove the real-time timer state changes** (T1: VAS, PFAV-2, `Transfer_Region_To_Faction`), on the safe assumption for Q1.
3. **Build blocker 1**, the U1 route (automatic, or a dilemma issued from a model event), plus its test harness support.
4. **Enable SP-only scripts one at a time**, in rough order of dependency and size: Region Trading → Buffer States → Annex Vassals → Decisions → Population → HRE → Crusades/Pope UI.

In-game sessions run whenever convenient, alongside this list, and work through the queue below.

## Queue for the next in-game session

Items that are FIXED or ENABLED but not yet seen in game, plus open questions to log while playing. Each item is cleared by recording its result on the finding's **In-game** line.

| Item | What to check | Environments |
|---|---|---|
| Q1–Q3, Q6 | Log timer turn/state, `difficulty_level()`, message events, and a client dilemma choice on host and client | 2 |
