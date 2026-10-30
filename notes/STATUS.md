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
| Does the Pope UI run in MP? | **No.** Pope UI listeners are SP-only. Favour, excommunication and (since 2026-10-30) crusades run in MP; the succession is off (POPE-6). | `original/.../mechanics/pope/mechanics_pope.lua:53-59` |
| Does `DillemaOrIncidentStarted` fire on every machine in MP? | **No.** For dilemmas aimed at a human, it fires only on the machine that shows the dilemma (that human's own PC). AI-targeted dilemmas and incidents are not checked. `DilemmaChoiceMadeEvent` does fire on every machine. Treat it as a local event; tracer v7 logs it as `L`. Its 1212 listeners: GF-4 (latent), HREV-3 (now HIGH), both SP-only or unreachable today; and CRUS-8, which runs in MP since 2026-10-30 and only sets a local UI variable there. | MP session 2026-10-29 (2 PCs, tracer v6): each log had only its own player's turn-2 dilemma start, and only the host's log had Lesser Poland's turn-4 political event start. Both logs had every `DilemmaChoiceMadeEvent`. |
| Is a human's dilemma choice seen on every machine with the same index (Q6)? | **Yes.** Each player's `DilemmaChoiceMadeEvent` (faction, dilemma, choice) appears in both logs at the same point in the event order. A non-zero index too: in the 2026-10-30 session the client picked 0 and the host 1, identical in both logs. | Same session: turn-2 choices of both factions and Lesser Poland's turn-4 political event choice, identical in both logs. |
| Are co-op partners `allied_with` each other (Q10)? | **Yes**, in co-op. Head-to-head is not checked (expected false). | Same session: `A humans_allied mk_fact_austria mk_fact_lesserpoland allied=true` in both logs. |
| Is `cm:model():difficulty_level()` the same on every machine (Q2)? | **No, it is per player.** The lobby lets each player pick a difficulty, and each PC returns its own. Never let it reach state in MP. WW-1 and DIFF-1 already use Normal in MP, Ironman is off in MP, and the crusade use is SP-only. The user's wish (host's difficulty drives MP scaling) has no synced value to read, so Normal stays. | MP session 2026-10-30 (2 PCs, co-op, host Lesser Poland, tracer v7): `H difficulty 0` on the host, `1` on the client. |
| Does `cm:kill_character` from a script take effect on every machine at once? | **No.** In two MP sessions a kill made at the client's (Austria's) turn start took effect at once on the client (`CharacterBecomesFactionLeader` straight after) but not on the host: no event, and the host's next `faction_leader()` read still returned the old leader. Whether the host would have applied it later is not known (the resync took the host's state, in which the old Pope is alive). A `force_make_vassal` at the same client turn did reach both PCs, so this is specific to kills. Kills at the host's own or an AI turn are not observed yet. Until known, any script kill in MP is a desync risk. See POPE-6. | MP sessions 2026-10-29 (Portugal's leader; host crashed) and 2026-10-30 (the Pope; desync, then resync). |
| Does `!1212ad_mp_fixes.pack` (Sol Invictus) touch scripts? | **No.** It holds variant meshes, 76 terrain capture-location XMLs and two `battlefield_buildings` DB tables. The LOD packs hold only models. There is no overlap with our Lua work. | `source-packs/!1212ad_*.pack`, `reference/1212ad_*/credits/` |

Consequence of the first answer: the remaining RNG risk is draws that happen on only one machine, not the RNG source itself. Any `cm:random_number` or `random_percent` call made from a UI handler, a real-time timer or a local-faction branch moves the shared model RNG sequence on that machine only. Known case: `HREV` `mechanics_hre_events.lua:277`, which is SP-only today. Plain `math.random` touching state is always a desync.

## Live in MP today: fix first

| ID | Script | Problem | Confidence |
|---|---|---|---|
| STOP-1 | pretender_crash_stopgap.lua | **Latent (K1).** Kills every character of a separatist faction (Cumans, Golden Horde, Ilkhanate) once it holds land or an army, without the command queue, at human turn starts and ends, at the separatist faction's own turn start, and at start-up (new game and every load). The same kind of kill, made at the client's turn start, took effect on the client but not yet on the host for the Pope, and made at the Papal States' AI turn start it took effect on the host only and desynced (2026-10-30), so this file's AI-turn path has the same risk. A queued kill passed at human turn starts (Q11); AI-turn, turn-end and load-time queued kills are not probed yet. Not seen in a session. | MEDIUM |
| — | — | Nothing else known. Every finding that ran in MP is fixed, accepted with a reason, or skipped by decision (save/reload, S1). What is left needs in-game evidence (open questions below) or belongs to the SP-only features. | — |

**Not a desync, fixed but unseen in game:** VICT-1 (`notes/victory_objectives.md`): 1212's start position lacks the MP victory missions, so MP Objectives are empty. `tools/gen_mp_victory.py` now generates a start position with versus and co-op missions for all 58 playable factions. It only reaches new campaigns. MEDIUM until a new campaign has loaded it in game.

## Fixed

Details, proof and the reasoning behind each confidence level are in the finding's status block in its note.

| ID | Script | Fix | Confidence | In-game |
|---|---|---|---|---|
| POPE-6 | mechanics/pope/mechanics_pope.lua | Pope succession (which kills the old Pope; in MP that kill reached one PC only, 2026-10-30) is off in MP: no scripted Pope change. SP unchanged. Bringing it back in MP is now possible, not yet done: the first turn-9 probe (2026-10-30) ruled out moving the unqueued kill to the Papal States' AI turn, and the queued kill then passed at both humans' turns. | HIGH | not yet (turn 10 should pass quietly) |
| MONG-1 | mongols/mongol_invasion.lua | Spawn x/y from `cm:random_number` (synced) instead of `math.random` | HIGH (relies on Q7 for the battle-triggered spawns) | MP 2026-10-30 (2 PCs): turn-8 invasion (test-moved) spawned the same 5 Golden Horde and 5 Ilkhanate armies at the same tiles on both PCs |
| TIM-1 | timurids/timurid_invasion.lua | Same as MONG-1 | HIGH (Q7) | not yet |
| LUCK-1 | luckynations/lucky_nations.lua | Forced off in MP, both for a new game and a loaded save | HIGH | not yet |
| IRON-1..3 | ironman/ironman.lua | Forced off in MP. This also removes the local-faction `end_turn` and the local save name. | HIGH | not yet |
| CHAL-1 | challenges/main.lua | All challenges forced off in MP | HIGH | not yet |
| VAS-1 | common/mk1212_vassal_tracking.lua | In MP, vassal events are queued in model order and resolved at the next faction turn start/end, with no timers. The queue is saved. SP unchanged. | HIGH | MP 2026-10-30 (2 PCs): forced vassal identical on both PCs; no `FactionVassalized` raised for it |
| VAS-2 | common/mk1212_vassal_tracking.lua | Missing vassal list after a load is created before use. Also fixes the SP error after a reload. | HIGH | not yet |
| VAS-4 | common/mk1212_vassal_tracking.lua | `Get_Vassal_Overlord` uses sorted keys, not `pairs` order | HIGH | not yet |
| PFAV-2 | mechanics/pope/mechanics_pope_favour.lua | In MP the post-battle debounce is cleared at the next `PendingBattle`, not by a 1 s timer | HIGH (Q7) | not yet |
| COM-6 | common/mk1212_common.lua | The governor's temporary immortality around `Transfer_Region_To_Faction` was never removed (the original called a function Attila doesn't have). It is now removed with Attila's real lookup: in MP at the next faction turn start/end, in SP by the 0.1 s callback. The pending set is saved. **SP gameplay change, decided.** | HIGH | MP 2026-10-29 (2 PCs): transfer identical; clear not observable (governor left with the region) |
| COM-5 | common/mk1212_common.lua | `REGION_TO_TRANSFER` is saved. Single slot kept as 1212 plays (decided). | HIGH | not yet |
| WW-1 | mechanics/mechanics_war_weariness.lua | MP uses the Normal war weariness rate regardless of difficulty (user decision) | HIGH | MP 2026-10-30: players on different difficulties, turns 5-10 identical (no wars checked) |
| EH-1 | script/_lib/lib_event_handler.lua | Every listener and condition runs protected; an error is reported and the later listeners still run. SP and MP (user decision). | HIGH | MP 2026-10-29 (2 PCs, 5 turns): no `SERR` on either PC |
| DIFF-1 | common/mk1212_common.lua | Story rebel armies (`CreateCivilWarArmy`) use the Normal composition in MP | HIGH | not yet |
| BOOT-1 | scripting.lua | MP decides the script shutdown from the human factions (shared), not each machine's own faction | HIGH | not yet |
| GF-1 | byzantium/byzantium_greek_fire.lua | Explosion damage from `cm:random_number` instead of `math.random` (latent: unreachable today) | HIGH | n/a (unreachable) |
| START-1 / BOOT-3 | mk1212_start.lua | Each area initializer runs protected: an error or a failed-to-load area is reported, and the other areas still start (SP and MP) | HIGH | not yet |
| PFAV-3 | mechanics/pope/mechanics_pope_favour.lua | Lifting excommunication no longer errors with 2+ humans; others are told with the right faction name | HIGH | SP both paths 2026-10-29; MP manual path 2026-10-29 (2 PCs), identical on both; MP new-leader path 2026-10-30 (2 PCs): Portugal's excommunication lifted at its new leader's event, identical on both |
| MECCA-1 | mechanics/islam/mechanics_islam_mecca.lua | Razing Mecca passes the razer's faction instead of an undefined global, so it completes | HIGH | not yet |
| WW-2 | mechanics/mechanics_war_weariness.lua | Unknown battle results count as 0 instead of erroring halfway | HIGH | not yet |
| FRA-1 | story/story_france.lua | "Make peace" choice no longer errors; also makes peace with England's allies | HIGH | not yet |
| ENG-3 | story/story_england.lua | Normandy mission success reads the real mission key | HIGH | not yet |
| NICK-2 | nicknames/nicknames_tracking.lua | New-game historical faction-leader nicknames use the right faction key | HIGH | not yet |
| NAV-1 | startingbattles/startingbattle_lasnavas.lua | MP co-op skips the forced Almohads-vs-Castile battle between partners; head-to-head keeps it (user decision) | MEDIUM (Q10 confirmed for co-op 2026-10-29; Las Navas not played) | not yet |
| ENG-1 / FRA-2 | story/story_england.lua | France's survive mission is decided only by France's script (who holds Rouen); England's no longer forces success (user decision) | HIGH | not yet |
| COM-2 / POPE-2 / MONG-4 / TIM-3 | common, pope, mongols, timurids | In MP, the old-age check and the Mongol/Timurid precursor incidents run once per round (Pope succession did too, until POPE-6 turned it off in MP) (`MP_Once_Per_Round`), not once per human | HIGH | not yet |
| KPOL-2 | kingdoms/kingdom_poland.lua | First MP decision (blocker 1, phase 3): a human Lesser Poland is asked through a synced dilemma ("Proclaim the Kingdom!" / "Not yet.", asked again each turn) instead of auto-forming. AI and SP unchanged. | HIGH (raised 2026-10-30: Q6 answered, the dilemma rows worked in game) | MP 2026-10-30 (2 PCs): dilemma on turn 6, "Proclaim" (choice 0) renamed Lesser Poland on both PCs, identical logs |
| KARM-1 / KARM-2 | kingdoms/kingdom_armenia.lua | Armenia as Poland (KPOL-2): a human Cilicia is asked through a synced dilemma instead of auto-forming; the panel shows the decision view-only. AI and SP unchanged. | HIGH (mechanism verified with Poland; Armenia's own rows unseen) | not yet |
| KSPA-1 / KSPA-2 | kingdoms/kingdom_spain.lua | Spain as Poland (KPOL-2), for a human Aragon, Castile or Navarre: asked through a synced dilemma instead of auto-forming; the panel shows the decision view-only to each of them. AI and SP unchanged. | HIGH (mechanism verified with Poland; Spain's own rows unseen) | not yet |
| KITA-1 / KITA-2 | kingdoms/kingdom_italy.lua | Italy as Spain (KSPA-2), for any human of the nine Italian factions: asked through a synced dilemma instead of auto-forming; the panel shows the decision view-only to each of them. AI and SP unchanged. | HIGH (mechanism verified with Poland; Italy's own rows unseen) | not yet |
| KGH-1 / KGH-2 | kingdoms/kingdom_golden_horde.lua | The Golden Horde as Armenia (KARM-2): a human Ulus of Jochi is asked through a synced dilemma instead of auto-forming; the panel shows the decision view-only. AI and SP unchanged. | HIGH (mechanism verified with Poland; own rows unseen) | not yet |
| KILK-1 / KILK-2 | kingdoms/kingdom_ilkhanate.lua | The Ilkhanate as Armenia (KARM-2): a human Ulus of Tolui is asked through a synced dilemma instead of auto-forming; the panel shows the decision view-only. AI and SP unchanged. | HIGH (mechanism verified with Poland; own rows unseen) | not yet |
| KBYZ-1 / KBYZ-2 | kingdoms/kingdom_byzantium.lua | Restoring the Byzantine Empire: a human Epirus, Nicaea or Trebizond holding Constantinople is asked through a synced dilemma at its turn start instead of the empire restoring itself; the panel shows the decision view-only. AI and SP unchanged. | HIGH (mechanism verified with Poland; own rows unseen) | not yet |
| PFAV-7 | mechanics/pope/mechanics_pope_favour.lua | "Ask the Pope for money" in MP: a human Catholic above favour 7 is asked once at its turn start through a synced dilemma (decided UX); not asked again until the favour has dropped to 7 or below and risen again. Panel view-only per faction. SP unchanged. | HIGH (mechanism verified with Poland; own rows unseen) | not yet |
| DFN-5 / BYZR-3 / DEC-UI-4 | mechanics_dynamic_faction_names.lua, byzantium/byzantium_reconquest.lua, decisions UI | The rank-ups stay automatic in MP (only a rename; user's decision), but the panel shows them per human faction with 1212's conditions (regions needed and held), and the accept button says they happen automatically. The panel also shows the Roman Empire. SP unchanged. | HIGH (entries from saved/model state only; otherwise UI) | not yet |
| BYZR-4 | byzantium/byzantium_reconquest.lua | Restoring the Roman Empire is a synced choice in MP (user's decision): a human Byzantine Empire meeting 1212's conditions is asked at its turn start; mid-turn only enables the panel entry. AI and SP unchanged. | HIGH (mechanism verified with Poland; own rows unseen) | not yet |
| KPER-1 / KPER-2 | kingdoms/kingdom_persia.lua | Persia as Spain (KSPA-2), for a human Ghurid, Hazaraspid, Ildegizid or Salghurid faction: asked through a synced dilemma instead of auto-forming; the panel shows the decision view-only to each of them. AI and SP unchanged. | HIGH (mechanism verified with Poland; own rows unseen) | not yet |
| DEC-1 / DEC-UI-1..3 | mechanics/decisions, mechanics/main.lua | Decisions panel on in MP, view only: each player sees their own faction's decisions (per-faction lists), Accept runs nothing and says "You will be asked at the start of your turn." SP unchanged. | MEDIUM (UI never run in MP before) | MP 2026-10-29/30 (2 PCs): panel opens with tooltip; clicking Accept changed nothing (logs identical); Austria (no decisions) saw an empty panel |
| ANNEX-1/2/4 | mechanics/mechanics_annex_vassals.lua (+ mechanics/main.lua, generated `mpfix_annex_*` dilemmas) | Annex Vassals on in MP: a human master is asked at its turn start when an AI vassal can be annexed ("Begin the annexation." / "Not yet." / "Not for 15 turns." / "Never.", per vassal), button view only, no manual abort in MP; Population side effects SP-only; old MP saves give existing vassals a fresh 20-turn delay. AI and SP unchanged. | MEDIUM ("Begin the annexation." and the handover seen in MP; "Not yet", "Not for 15 turns" and "Never" unseen) | MP 2026-10-30 (2 PCs): the client's Mecca: dilemma turn 14, choice 0, bundle, "annexed" message turn 17, Yathrib held by the Ayyubids at turn 18, identical on both PCs |
| CRUS-1..5, 7..12, PUI-1 | mechanics/pope/mechanics_pope_crusades.lua (+ mechanics_pope.lua, mechanics_pope_favour.lua, mk1212_mp_choice.lua, generated `mpfix_crusade_*` dilemmas) | Crusades on in MP, identical on every PC. A human Catholic with a field army is asked at its turn start: join / not yet / not for 5 turns / not this crusade. Bundle on the leader's army only, recruitment off, cutscene plays. Defence armies die queued at the next human turn start. SP unchanged. Old MP saves get the schedule. | MEDIUM (mocks only) | not yet |
| MPC-1 | common/mk1212_mp_choice.lua (+ 8 kingdoms, byzantium_reconquest, decisions UI) | MP decision dilemmas offer "Not yet." / "Not for 15 turns." / "Never." (user, 2026-10-30), kept per faction and dilemma and saved; a recapture ends a timed snooze; the MP panel tooltip shows the snooze. Pope money unchanged. | MEDIUM (four-choice `mpfix_` dilemmas unseen in game) | not yet |
| SLOT-1 | mk1212_slots.lua | No in-campaign patch in MP. Rule: all players in the same patch state (sessions here: nobody patches). | MEDIUM (depends on the player rule) | MP 2026-10-29: both headers `slots_patch false`; panel button not checked |

**EH-1** (`script/_lib/lib_event_handler.lua:156`): FIXED 2026-10-29, in SP and MP. Each listener and condition now runs under `pcall`, and errors are reported, so one listener's error no longer skips the later listeners. The failing listener itself still stops partway, so a machine-local error can still desync its own listener's changes. START-1 (an initializer erroring at startup) is fixed separately in the same way.

## Open questions to settle in game

These are minor and **not blocking**. Work proceeds on the working assumptions in `PLAYBOOK.md`, and fixes that depend on an assumption are marked MEDIUM confidence.

| # | Question | Why it matters | Cheapest test |
|---|---|---|---|
| Q1 | Do `TimeTrigger` / `cm:callback` fire in model lockstep in MP, or on each machine's real-time clock? | No live MP case left (VAS-1, PFAV-2 and COM-6 fixed). Still relevant to SP-only scripts before they are enabled (HRE, Buffer States, Occupation). | Log the turn and the model state at each trigger on host and client. |
| Q2 | *Answered 2026-10-30: per player, see "Questions already settled".* | WW-1, DIFF-1 stay on Normal in MP | — |
| Q3 | Is `show_message_event(cm:get_local_faction(), ...)` model state or UI only? | It is used in almost every area. | Send one to the host's faction only and check whether the client still matches. |
| Q4 | Does the Las Navas forced `cm:attack` on the first tick behave in MP? | NAV-1..3 | First turn of an MP campaign as Castile/Navarre. |
| Q5 | Is `set_faction_name_override` saved? Does an MP drop/rejoin rerun the first-tick initializer on one machine only? | DFN-1 | Rename, save, reload or rejoin, then compare. |
| Q6 | *Answered 2026-10-29, see "Questions already settled".* Still to see once: a non-zero choice index on both machines (KPOL-2, turn 7 of the test campaign). | Dilemma route for blocker 1 | — |
| Q8 | Does a mod pack that only one MP player has (e.g. the optional tracer pack) trip a lobby or data-checksum check? | Moot for our sessions: both players always run the tracer (decided 2026-10-29). Only matters if someone else ever runs it alone. | — |
| Q9 | **Seen once (2026-10-30, AI Lithuania liberating the Yotvingians, identical on both PCs): `allied=false` at the event, `allied=true` at Lithuania's turn end.** When `FactionBecomesLiberationVassal` fires, is the liberated faction already allied with the liberator (liberation), or is the alliance only set afterwards? | Why 1212 waits 0.1 s before checking. If it is already set, VAS-1 could resolve at the event itself instead of at turn end, which keeps MP timing closer to SP. | Tracer v4 `A liberation` lines log `allied_with` at the event and at the next `FactionTurnEnd`. Liberate one faction and liberate-as-vassal another, then read those lines. Note which was which: the line itself only shows `allied=`, so if vassals also count as allied the two cases look alike. |
| Q10 | *Answered for co-op 2026-10-29 (allied = true), see "Questions already settled".* | NAV-1 | — |
| Q7 | **Session 2026-10-30 evening: 229 battles over turns 9-19 identical on both PCs, and the host saw 16 pre-battle popups, so humans were involved. Which battles were fought by which human is not logged.** Do `PendingBattle` / `BattleCompleted` fire on every machine at the same model point, including autoresolve and battles fought by one player? Is the order always `PendingBattle` → `CharacterCompletedBattle` → `CharacterPostBattle*` (PFAV-2)? **Order confirmed on one machine (2026-10-29, SP, 79 battles):** `PendingBattle`, then `CharacterCompletedBattle` / `CharacterParticipatedAsSecondaryGeneralInBattle` per general, then `BattleCompleted`, then `CharacterPostBattle*` per winning general, before the next `PendingBattle`. Several post-battle events per battle are normal (the duplicates PFAV-2 debounces). Still open: same model point on both MP machines. | Spawns and RNG draws in Mongol/Timurid army checks (MONG-1, TIM-1), Pope post-battle favour, Lucky Nations battle hooks | Log the turn and the model RNG draw count in a `BattleCompleted` listener on host and client, for a battle the client fights. **Session 2026-10-29:** the 33 AI battles of turns 1-4 (with their post-battle events) came in the same order in both logs. A battle fought by a human is still unseen. |
| Q11 | Where does a script `kill_character` take effect in MP? **Partly answered (2026-10-30):** at a client's turn start, on the client only; **at an AI turn start, on the host only: the kill never reached the client and the campaign desynced, 3 runs out of 3 (turn 9 probe, `notes/mechanics/pope/mechanics_pope.md`, POPE-6).** **Queued kill (`kill_character(..., true)`): reached both PCs at the client's turn start (the Pope) and at the host's (Portugal's leader), once each, with the leader event at the same point on both PCs (2026-10-30, tracer v9).** Still open: a queued kill at an AI turn, at turn end and at load. An unqueued kill at the host's own turn start is no longer probed. | Decides whether the Pope succession can come back in MP (POPE-6: option 2 at an AI turn is ruled out, only the queued kill is left; it is off in MP for now), and every other script kill in MP | Test-trigger turns 9-11 (MP only; the AI-turn probes are removed, answered): turn 9 (or the next human turn start, for a save from past that moment) replaces the Pope TDD's way (kill through the command queue, `kill_character(..., true)`, and the trait from `CharacterBecomesFactionLeader`) at the first human's turn start, turn 10 is quiet, and turn 11 kills through the command queue at the other human's turn start, so together they cover both humans' turns (which PC goes first varies; `turn_of=` says whose). Both must pass before a queued kill is trusted. Compare the `leader_after_*` notes and `CharacterBecomesFactionLeader` in both logs. |
| Q12 | **`DilemmaIssuedEvent`: yes (2026-10-30, 4 events, same place in both logs). `IncidentOccuredEvent`: still unseen.** Do `IncidentOccuredEvent` and `DilemmaIssuedEvent` fire on every PC? TDD drives state from both; 1212 uses neither today. | Whether they may ever drive state in MP | Tracer v9 logs both as `E` lines: any that appears in one log only is local. |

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
| Slots / Change Capital | Slots SP-only since SLOT-1 fix, Capital SP-only | HIGH (Capital) | SLOT-1 fixed, relying on the same-patch-state rule. Change Capital: external exe edits the save. |
| common (`mk1212_common`, vassal tracking, region loc, global UI) | Active | MEDIUM | VAS-1, VAS-2, VAS-4 fixed (VAS-3 is a dead branch, left as is). See COM-2..8, LOC, GUI. |
| Occupation decisions | SP-only | HIGH | UI pick + local faction + timer |
| Networking | Never required | HIGH | Broken. Defines `TimeTrigger_Pope_UI`, which collides with the Pope UI handler. |
| Mongols / Timurids invasions | Active | MEDIUM | MONG-1/TIM-1 fixed (synced spawns). Remaining: duplicate precursor incidents with 2+ humans; MONG-6/TIM-4 id collisions (LOW). |
| Mongol historical army | Off (flag) | HIGH | Real-time callback retries |
| Lucky Nations / Ironman / Challenges | Off in MP (fixed) | — | LUCK-1, IRON-1..3, CHAL-1 fixed |
| Kingdoms (8 formable) | Partial | HIGH (latent) | MP auto-forms deterministically. The SP decision path uses the local faction. Poland, Armenia, Spain, Italy, the Golden Horde, the Ilkhanate, Persia and Byzantium: human asked by synced dilemma in MP (KPOL-2, KARM-2, KSPA-2, KITA-2, KGH-2, KILK-2, KPER-2, KBYZ-2); all formations done. |
| Byzantium (greek fire, reconquest) | Partial | HIGH | Greek fire `math.random` is hidden only by a nil bug. `BYZ_ANATOLA` typo. |
| Story (England, France, Reconquista, ...) | Active | MEDIUM | Nil errors, unsaved trackers, missions overridden when two humans play |
| Nicknames | Active | MEDIUM | `cm:random_number` inside `pairs()`, on display-only state |
| Starting battle Las Navas | Active | MEDIUM | Q4 |
| Mechanics: Settle Upkeep, Silk Road, Plague | Active | MEDIUM | Plague messages only `HUMAN_FACTIONS[1]/[2]` |
| Mechanics: War Weariness | Active | LOW | WW-1 fixed (Normal rate in MP). WW-2/3 remain. |
| Mechanics: Dynamic Faction Names | Partial | HIGH (if Decisions enabled) | HRE members can become empires in MP (empty `mkHRE`) |
| Islam (Mecca active, Hajj not required) | Active | MEDIUM / HIGH | Mecca errors. Hajj is hard-coded to P1/P2. |
| Pope: favour, succession | Active | MEDIUM (PFAV-2 fixed) | The excommunication-lift error. Double registration on revival. |
| Pope: crusades | Enabled in MP (CRUS-1..11, PUI-1): humans join by synced dilemma | MEDIUM | Not yet tested in game |
| Pope: UI, college | SP-only / not required | HIGH | Crusader recruitment stays SP-only (PUI-2) |
| HRE (8 files) | SP-only | HIGH | UI votes and reforms, local elector, timers |
| Population (3 files) | SP-only | HIGH | UI-side manpower changes, recruitment mirror, mid-campaign enable crash |
| Annex Vassals | Enabled in MP (ANNEX-1): human masters choose by synced dilemma with snooze choices; AI unchanged | MEDIUM | ANNEX-5 (1212 loop error after a handover, same on every machine) open |
| Buffer / Region Trading | SP-only | HIGH | Blocker 1; stay SP-only (user, 2026-10-29) |
| Decisions | MP: panel view only (DEC-UI-3); Poland, Armenia, Spain, Italy, Golden Horde, Ilkhanate, Persia and Byzantium decisions done (KPOL-2, KARM-2, KSPA-2, KITA-2, KGH-2, KILK-2, KPER-2, KBYZ-2); and Ask the Pope for money (PFAV-7); the Roman Empire (BYZR-4); the rank-ups stay automatic but are shown in the panel (DFN-5). Every 1212 decision is now in the MP panel. Snooze choices on every decision dilemma (MPC-1). | HIGH | Blocker 1, phase 3 |
| `lua_scripts` (dev, util, ancillaries, frontend) | Library / frontend | MEDIUM | Local file and registry reads. Frontend `svr` flags carry into the campaign. |

## Bugs that are the same on every machine (not desyncs, but noted)

These are not desyncs, but fixing them changes gameplay, so each fix needs a deliberate decision and an SP regression test:
- POP-6: rebellion population cost never applies (`toupper`). Raiders never cleared (`not a == b`). Replenishment cost overwritten.
- `pretender_crash_stopgap.lua:82`: a `< 0` check that is never true.
- HRE: calls to undefined functions (`elections:550`, `reforms` `grant_faction_handover`).
- Story: nil `faction_list`/`england` (France), undefined `mission_name` (England).

## Save/reload findings (S1): skipped by decision (2026-10-29)

These sessions resume a dropped campaign by creating a new lobby and loading the save, so every machine starts again from the same save. A value that is missing from the save therefore cannot make machines disagree. The remaining S1 findings are ordinary reload bugs, the same in SP and MP: a reloaded game behaves a little differently from one that kept running. The user chose to skip them: COM-4 (sacked settlements saved empty), PFAV-5 (`AT_WAR_WITH_POPE` rebuilt), PFAV-6/POPE-3 (listeners registered twice on revival), RECQ-1 (Reconquista trackers), BYZR-1, MONG-3, MECCA-2, COM-8, WW-3, NICK-3. This rests on the assumption (UNVERIFIED) that a resumed MP campaign gives every machine the same save data.

## Suggested order of work

1. **Done (2026-10-29): cheap, high-value MP fixes.** See the Fixed table.
   - MONG-1 and TIM-1: replace `math.random` with `cm:random_number`.
   - LUCK-1, IRON and CHAL: force off when `cm:is_multiplayer()`.
   - SLOT-1: block in MP.

   Each one is test-first with a determinism test.
2. **Done (2026-10-29): remove the real-time timer state changes** (T1: VAS-1, PFAV-2, COM-6).
2b. **Done (2026-10-29): remaining live MP items.**
    - C1: WW-1 and DIFF-1 (Normal difficulty in MP until Q2).
    - E1: EH-1 and START-1 (protected listeners and initializers).
    - Same-on-every-machine errors: PFAV-3, MECCA-1, WW-2, FRA-1, ENG-3, NICK-2.
    - L1: BOOT-1.
    - M1: NAV-1, ENG-1, COM-2, POPE-2, MONG-4, TIM-3.
    - S1: skipped by decision.
3. **Build blocker 1**, the U1 route (automatic, or a dilemma issued from a model event), plus its test harness support.
4. **Enable SP-only scripts one at a time**, in rough order of dependency and size: Region Trading → Buffer States → Annex Vassals → Decisions → Population → HRE → Crusades/Pope UI. **Done:** Decisions (MP panel + dilemmas, MPC-1 snoozes), Annex Vassals (ANNEX-1) and Crusades (CRUS-1..11, PUI-1). Region Trading and Buffer States stay SP-only (user, 2026-10-29).

In-game sessions run whenever convenient, alongside this list, and work through the queue below.

## TODO (not now)

- **Test-trigger pack** (requested 2026-10-29). Now covers turns 2-8 (Q6, COM-6, PFAV-3 x2, KPOL-2, VAS-1, Mongol invasion moved to turn 8) and only acts in a campaign that had it on turn 1; run order in `notes/TEST_CAMPAIGN.md`. New decisions get a scenario as they are built. **Started:** `src-testtrigger/` now holds the Q6 scenario (below). Still to add: the scenarios listed next. A test-only pack, never given to players, like the tracer. On turn 1 of a throwaway campaign it forces the rare situations directly, so one ended turn answers the engine questions that would otherwise need hundreds of turns. Examples: lift an excommunication through both paths, hand London to the rebels via `Transfer_Region_To_Faction`, run the Mecca raze path, complete England's Normandy mission, a France peace choice. The tracer logs the results.

## Queue for the next in-game session

Items that are FIXED or ENABLED but not yet seen in game, plus open questions to log while playing. **The whole queue fits in one ~8-turn co-op test campaign with the test-trigger pack: follow `notes/TEST_CAMPAIGN.md`.** Each item is cleared by recording its result on the finding's **In-game** line.

| Item | What to check | Environments |
|---|---|---|
| Q1–Q3, Q6, Q7 | Log timer turn/state, `difficulty_level()`, message events, a client dilemma choice, and `BattleCompleted` timing on host and client | 2 |
| MONG-1 / TIM-1 | Mongols reach turn 15 (or debug-trigger the invasion); armies appear at the same tiles for both players, with no desync | 2 |
| LUCK-1 / IRON / CHAL | Host ticks Lucky Nations/Ironman in the SP menu, then hosts MP: no Lucky Nations bundle, no Ironman save lock | 2 |
| Test-trigger scenarios (turns 3-13) | **Turn 13 (Blocker 1):** each player clicks the objectives button once; compare whether the click-issued dilemma and its choice appear in both logs. **Turns 9-11 (Q11, POPE-6):** host saves at the end of turn 8 and after each probe turn that passes; then each probe's logs are compared (see Q11). Turns 3-4 seen in MP 2026-10-29 (see the session in `TEST_CAMPAIGN.md`). Still open: **turn 3 `com6_transfer`** now picks an owner that keeps another region, so look for `set_character_immortality ... false` at the next turn boundary. Turn 5 runs nothing in MP (both scenarios kill a leader; SP only). **In a normal MP campaign** (no test pack), turn 10 passes with no "new Pope" message and no desync (POPE-6). | 1 or 2 |
| Q6 | Seen 2026-10-29 with both players on the first option. Next session: **P1 picks the first option, P2 the second**, so a non-zero index shows in both logs. | 2 |
| Q2 | Compare `H difficulty` in both tracer logs; note whether the lobby offers one difficulty (host) or one per player | 2 |
| Q9 | Liberate one faction and liberate-as-vassal another (tracer v4 or later). Read the `A liberation` lines: `allied=` at `at=event` vs `at=turn_end`. | 1 |
| PFAV-2 | A human Catholic releases or slaughters captives after battles against Catholics: the favour change shows identically on both machines, once per battle | 2 |
| COM-6 / COM-5 | England's Magna Carta refusal (or France's survive-invasion success) hands London to the rebels: both tracer logs show the same `set_character_immortality` false at the same turn boundary | 2 |
| COM-6 (SP) | In SP, after a story handover of London, no script error in the log and the governor's immortality is removed (tracer `C set_character_immortality ... false` about 0.1 s later) | 1 |
| EH-1 | No visible change expected. Any `SCRIPT ERROR: event_handler: listener [...]` line (script log, or 1212's dev log with logging on) names a 1212 bug worth a finding | 1 |
| VAS-1 | A vassal made during an MP session (liberation or diplomacy) gives the same `FactionVassalized` line, at the same turn boundary, in both tracer logs | 2 |
| KPOL-2 | Co-op with one player as Lesser Poland. Once it holds Gdansk, Poznan, Wroclaw and Krakow, at its turn start the "Form the Kingdom of Poland" dilemma appears with readable text (check the blank line in the description renders). "Not yet." asks again next turn; "Proclaim the Kingdom!" renames it on both PCs, with the same `C set_faction_name_override` line in both tracer logs. | 2 |
| MPC-1 | On a decision dilemma (e.g. the test pack's Poland on turn 7), P1 picks "Not for 15 turns." and P2 picks "Never." on another: all four choices show with text, both tracer logs show the same `DilemmaChoiceMadeEvent` index (2 or 3), no re-ask next turn, and the panel tooltip shows the snooze. | 2 |
| DEC-UI-3 | In MP, open the Decisions panel as each player. Lesser Poland's player sees "Form the Kingdom of Poland" with its conditions tooltip and map; the other player sees an empty panel. Hovering Accept shows "You will be asked at the start of your turn."; clicking it changes nothing. No `SERR` lines. | 2 |
| ANNEX-1 | **Begin path done 2026-10-30 (client, Mecca). Still open: the other three choices; the first human's forced vassal was dropped from tracking (`TEST_CAMPAIGN.md` session log).** Test campaign turns 13-14 (`TEST_CAMPAIGN.md`): each human gets a vassal on turn 13 and is asked "Annex Vassal: ..." at its turn-14 start. P1 begins, P2 picks 15 turns: the same bundle and, a few turns later, the same `grant_faction_handover` in both logs; P2 not asked again before turn 29. A `no_tracked_vassal` note means the forced vassal was not recorded. | 2 |
| CRUS / PUI-1 | Test campaign turns 7 and 11 (`TEST_CAMPAIGN.md`): preliminary message and crusade messages on both PCs, the cutscene, P1 joins and the bundle lands on the leader's army, P2 snoozes 5 turns; then the crusade's end (`MissionFailed`, defence army kill, owned-target dilemma). | 2 |
| SLOT-1 | In MP the settlement panel shows no slots/disclaimer button, and both tracer headers show the same `slots_patch` value (expected: false for both). | 2 |
