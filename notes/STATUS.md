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
| Does the Pope UI run in MP? | **No.** Pope UI listeners are SP-only. Favour, excommunication, crusades (since 2026-10-30) and the succession (queued kill, POPE-6) run in MP. | `original/.../mechanics/pope/mechanics_pope.lua:53-59` |
| Does `DillemaOrIncidentStarted` fire on every machine in MP? | **No.** For dilemmas aimed at a human, it fires only on the machine that shows the dilemma (that human's own PC). AI-targeted dilemmas and incidents are not checked. `DilemmaChoiceMadeEvent` does fire on every machine. Treat it as a local event; tracer v7 logs it as `L`. Its 1212 listeners: GF-4 (latent), HREV-3 (now HIGH), both SP-only or unreachable today; and CRUS-8, which runs in MP since 2026-10-30 and only sets a local UI variable there. | MP session 2026-10-29 (2 PCs, tracer v6): each log had only its own player's turn-2 dilemma start, and only the host's log had Lesser Poland's turn-4 political event start. Both logs had every `DilemmaChoiceMadeEvent`. |
| Is a human's dilemma choice seen on every machine with the same index (Q6)? | **Yes.** Each player's `DilemmaChoiceMadeEvent` (faction, dilemma, choice) appears in both logs at the same point in the event order. A non-zero index too: in the 2026-10-30 session the client picked 0 and the host 1, identical in both logs. | Same session: turn-2 choices of both factions and Lesser Poland's turn-4 political event choice, identical in both logs. |
| Are co-op partners `allied_with` each other (Q10)? | **Yes**, in co-op. Head-to-head is not checked (expected false). | Same session: `A humans_allied mk_fact_austria mk_fact_lesserpoland allied=true` in both logs. |
| Is `cm:model():difficulty_level()` the same on every machine (Q2)? | **No, it is per player.** The lobby lets each player pick a difficulty, and each PC returns its own. Never let it reach state in MP. WW-1 and DIFF-1 already use Normal in MP, Ironman is off in MP, and the crusade use is SP-only. The user's wish (host's difficulty drives MP scaling) has no synced value to read, so Normal stays. | MP session 2026-10-30 (2 PCs, co-op, host Lesser Poland, tracer v7): `H difficulty 0` on the host, `1` on the client. |
| Does `cm:kill_character` from a script take effect on every machine at once? | **No.** In two MP sessions a kill made at the client's (Austria's) turn start took effect at once on the client (`CharacterBecomesFactionLeader` straight after) but not on the host: no event, and the host's next `faction_leader()` read still returned the old leader. Whether the host would have applied it later is not known (the resync took the host's state, in which the old Pope is alive). A `force_make_vassal` at the same client turn did reach both PCs, so this is specific to kills. An unqueued kill at an AI turn start reached the host only (Q11). A queued kill passed at human turn starts (Q11). See POPE-6. | MP sessions 2026-10-29 (Portugal's leader; host crashed) and 2026-10-30 (the Pope; desync, then resync). |
| Does `cm:trigger_dilemma` show the dilemma at once? | **No, not always.** The engine queues a faction's triggers, first in first out, delivers at most one per turn and delivers every copy, so a re-offer adds a second copy (MPC-2). The queue survives a save and reload. The longest wait seen is 4 turns. Why a lone trigger waited a turn (Hungary, turn 4) and why no dilemma came on turn 7 are not known. | MP session 2026-10-31 (2 instances, 1 PC): Lesser Poland's 7 triggers (turns 3-6) were delivered in order on turns 3, 4, 5, 6, 8, 9, 10. The last 3 came in the run reloaded from turn 7, whose log has no trigger at all. |
| Does a clean `SERR` count mean no script errors? | **No, not up to tracer v10: the `SERR` line never worked, in any session (TRC-1).** So "no `SERR`" in the session notes before v11 proves nothing, and listener errors may have gone unseen. `C`, `E` and `ERR` lines are seen in the logs, so only this wrap failed. `M` lines have never appeared either, but that wrap does not go through `_G`, so a clean `M` count is unproven rather than known bad. Why is not known: the wrap skipped silently when it found nothing, so no log can say. v11 covers each candidate and its header tells them apart (`PLAYBOOK.md`, TRC-1). | Tracer logs of every session: no `SERR` line. 1212's packs hold faction scripts for 3 factions only, so `load_faction_script` called `script_error` at every campaign start in those sessions, and the 7 answers with no pending offer on 2026-10-31 called it too. |
| Does `!1212ad_mp_fixes.pack` (Sol Invictus) touch scripts? | **No.** It holds variant meshes, 76 terrain capture-location XMLs and two `battlefield_buildings` DB tables. The LOD packs hold only models. There is no overlap with our Lua work. | `source-packs/!1212ad_*.pack`, `reference/1212ad_*/credits/` |

Consequence of the first answer: the remaining RNG risk is draws that happen on only one machine, not the RNG source itself. Any `cm:random_number` or `random_percent` call made from a UI handler, a real-time timer or a local-faction branch moves the shared model RNG sequence on that machine only. Known case: `HREV` `mechanics_hre_events.lua:277`, which is SP-only today. Plain `math.random` touching state is always a desync.

## Live in MP today: fix first

| ID | Script | Problem | Confidence |
|---|---|---|---|
| DSYNC-8 | test pack's click probe (most likely) | Test campaign 2026-10-31 (2 instances, 1 PC) desynced twice on turn 8, both first at the end of the **Almohads'** turn: once after Hungary's click probe, and again after the game's resync with no new click. **Reloaded with no click, the same turn passed twice: 689 and 516 hashes identical through turn 10, no desync.** So the click is the likely cause, and the resync did not clear what it left behind. What it left is not known. Not a live issue: only the test pack does this. Details: `TEST_CAMPAIGN.md`. | MEDIUM |

Every other finding that ran in MP is fixed, accepted with a reason, or skipped by decision (save/reload, S1). What is left needs in-game evidence (open questions below) or belongs to the SP-only features.

**Not a desync, fixed but unseen in game:** VICT-1 (`notes/victory_objectives.md`): 1212's start position lacks the MP victory missions, so MP Objectives are empty. `tools/gen_mp_victory.py` now generates a start position with versus and co-op missions for all 58 playable factions. It only reaches new campaigns. **Seen 2026-10-31 (2 instances, 1 PC): a new co-op campaign loaded it and Objectives are shown (user).** Versus, SP and how co-op wins count are still unseen, so it stays MEDIUM.

## Fixed

Details, proof and the reasoning behind each confidence level are in the finding's status block in its note.

| ID | Script | Fix | Confidence | In-game |
|---|---|---|---|---|
| MPC-2 | common/mk1212_mp_choice.lua (+ every feature that offers at each turn start) | An offer stays pending until it is answered, and is never triggered twice, so the engine holds one copy per faction and dilemma. Unanswered for 10 turns it counts as lost: reported, and the feature can offer it again. SP unchanged (no SP offers). | MEDIUM (assumes an unanswered offer stays in the engine's hands: seen across a reload, not with a dilemma on screen or a resync; the fallback unseen) | not yet |
| TRC-1 | src-tracer (tracer v11) | **Fix candidate, cause unknown.** `script_error` is wrapped as the plain global and in `_G`, checked again at UI-created, first tick and each round, and the header records what load found. | LOW (only the next log can show it worked: each PC must have `SERR` "Tried to load faction script ...") | not yet |
| POPE-6 | mechanics/pope/mechanics_pope.lua | Pope succession on in MP again (2026-10-31): once per round at the first human's turn start, old Pope killed through the command queue, trait and hide from the leader event (saved). SP unchanged. It was off in MP from 2026-10-30, when an unqueued kill reached one PC only. | MEDIUM (1212's own path passed, on one PC only) | MP 2026-10-31 (2 instances, 1 PC): test turn 5, same queued kill (cqi 629), new leader 754, `cha_trait_pope` and hide on 754, messages to both, identical logs. Two real PCs not yet |
| STOP-1 | pretender_crash_stopgap.lua | In MP the stopgap runs only at human turn starts, with queued kills: not at start-up, at turn ends or at the separatist's own turn. A separatist can therefore play a turn in MP before it is purged (crash cause unknown). SP unchanged. | MEDIUM (this path has not run in MP; `set_region_abandoned` never seen there) | not yet: test turn 6 did not run on 2026-10-31, the test pack errored on a `FACTIONS_TO_FACTIONS_VASSALIZED` key that is not in the world (`is_human` on a null interface). Fixed; the scenario is ready |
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
| EH-1 | script/_lib/lib_event_handler.lua | Every listener and condition runs protected; an error is reported and the later listeners still run. SP and MP (user decision). | HIGH | Not yet: the "no `SERR`" of 2026-10-29 proves nothing (TRC-1) |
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
| COM-2 / POPE-2 / MONG-4 / TIM-3 | common, pope, mongols, timurids | In MP, the old-age check, the Pope succession and the Mongol/Timurid precursor incidents run once per round (`MP_Once_Per_Round`), not once per human | HIGH | not yet |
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
| ANNEX-1/2/4 | mechanics/mechanics_annex_vassals.lua (+ mechanics/main.lua, generated `mpfix_annex_*` dilemmas) | Annex Vassals on in MP: a human master is asked at its turn start when an AI vassal can be annexed ("Begin the annexation." / "Not yet." / "Not for 15 turns." / "Never.", per vassal), button view only, no manual abort in MP; Population side effects SP-only; old MP saves give existing vassals a fresh 20-turn delay. AI and SP unchanged. | MEDIUM ("Begin" and the handover seen in MP; "Not for 15 turns" and "Never" seen; "Not yet" unseen; dilemmas can come late, MPC-2) | MP 2026-10-30 (2 PCs): the client's Mecca: dilemma turn 14, choice 0, bundle, "annexed" message turn 17, Yathrib held by the Ayyubids at turn 18, identical on both PCs. MP 2026-10-31 (2 instances, 1 PC): Hungary "Not for 15 turns" on Croatia, Lesser Poland "Never" on Bulgaria, both turn 5, a turn late |
| CRUS-1..5, 7..12, PUI-1 | mechanics/pope/mechanics_pope_crusades.lua (+ mechanics_pope.lua, mechanics_pope_favour.lua, mk1212_mp_choice.lua, generated `mpfix_crusade_*` dilemmas) | Crusades on in MP, identical on every PC. A human Catholic with a field army is asked at its turn start: join / not yet / not for 5 turns / not this crusade. Bundle on the leader's army only, recruitment off, cutscene plays. Defence armies die queued at the next human turn start. SP unchanged. Old MP saves get the schedule. | MEDIUM (start and join seen on one PC only; the crusade's end unseen) | MP 2026-10-31 (2 instances, 1 PC): preliminary and start messages, target bundle and defence armies identical; cutscene played for both players (user: each at their own turn start); Hungary joined turn 3, Lesser Poland "Not yet" turn 4 and joined turn 6 (army bundle, mission `mk_mission_crusades_take_cairo_fifth_crusade`). "Not for 5 turns" and "Not this Crusade" unseen |
| MPC-1 | common/mk1212_mp_choice.lua (+ 8 kingdoms, byzantium_reconquest, decisions UI) | MP decision dilemmas offer "Not yet." / "Not for 15 turns." / "Never." (user, 2026-10-30), kept per faction and dilemma and saved; a recapture ends a timed snooze; the MP panel tooltip shows the snooze. Pope money unchanged. | MEDIUM (choices seen; the fix for repeated dilemmas unseen in game, MPC-2) | MP 2026-10-31 (2 instances, 1 PC): four-choice dilemmas show; indexes 1, 2 and 3 identical in both logs and the snoozes saved. A "Never" was followed by a stale copy of the same dilemma, fixed since (MPC-2); the snooze held. Panel tooltip not checked |
| HREL-1, HREF-2/4/6, HREG-1/2, HRED-3/4, HRER-3/4, HREV-2/3/4, HRE-1 | mechanics/hre/*.lua | HRE slice A (`notes/mechanics/hre/MP_PLAN.md`): the model no longer depends on the machine: electors, timers, once-per-round checks, events and messages. HRE is **still off in MP**. SP matches `original/` in a baseline test. | HIGH, HREF-2 MEDIUM (region transfer at a turn end unseen) | not yet |
| HREU-1/2/3, HREL-3, HRED-1, HRER-1/2, HRE-3, HREF-1/9, HREG-5, STORY-HRE | mechanics/hre/*.lua, mechanics/main.lua, story/main.lua, story/story_sicily.lua | HRE slice B: on in MP, panel view only, old MP saves set up once, set-up no longer reads `cm:is_new_game()`, one pretender offer at a time. 1212's HRE and Sicily story on in MP; Sicily's crusade dilemma stays SP-only. Twelve-round two-machine test. | MEDIUM (Q13 unanswered, nothing seen in game) | not yet |
| SLOT-1 | mk1212_slots.lua | No in-campaign patch in MP. Rule: all players in the same patch state (sessions here: nobody patches). | MEDIUM (depends on the player rule) | MP 2026-10-29 and 2026-10-31: both headers `slots_patch false`; panel button not checked |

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
| Q6 | *Answered 2026-10-29, and a non-zero index 2026-10-30, see "Questions already settled".* | Dilemma route for blocker 1 | — |
| Q8 | Does a mod pack that only one MP player has (e.g. the optional tracer pack) trip a lobby or data-checksum check? | Moot for our sessions: both players always run the tracer (decided 2026-10-29). Only matters if someone else ever runs it alone. | — |
| Q9 | **Seen once (2026-10-30, AI Lithuania liberating the Yotvingians, identical on both PCs): `allied=false` at the event, `allied=true` at Lithuania's turn end.** When `FactionBecomesLiberationVassal` fires, is the liberated faction already allied with the liberator (liberation), or is the alliance only set afterwards? | Why 1212 waits 0.1 s before checking. If it is already set, VAS-1 could resolve at the event itself instead of at turn end, which keeps MP timing closer to SP. | Tracer v4 `A liberation` lines log `allied_with` at the event and at the next `FactionTurnEnd`. Liberate one faction and liberate-as-vassal another, then read those lines. Note which was which: the line itself only shows `allied=`, so if vassals also count as allied the two cases look alike. |
| Q10 | *Answered for co-op 2026-10-29 (allied = true), see "Questions already settled".* | NAV-1 | — |
| Q7 | **Session 2026-10-31 (2 instances, 1 PC): 84 battles over turns 1-7, same count and order in both logs.** **Session 2026-10-30 evening: 229 battles over turns 9-19 identical on both PCs, and the host saw 16 pre-battle popups, so humans were involved. Which battles were fought by which human is not logged.** Do `PendingBattle` / `BattleCompleted` fire on every machine at the same model point, including autoresolve and battles fought by one player? Is the order always `PendingBattle` → `CharacterCompletedBattle` → `CharacterPostBattle*` (PFAV-2)? **Order confirmed on one machine (2026-10-29, SP, 79 battles):** `PendingBattle`, then `CharacterCompletedBattle` / `CharacterParticipatedAsSecondaryGeneralInBattle` per general, then `BattleCompleted`, then `CharacterPostBattle*` per winning general, before the next `PendingBattle`. Several post-battle events per battle are normal (the duplicates PFAV-2 debounces). Still open: same model point on both MP machines. | Spawns and RNG draws in Mongol/Timurid army checks (MONG-1, TIM-1), Pope post-battle favour, Lucky Nations battle hooks | Log the turn and the model RNG draw count in a `BattleCompleted` listener on host and client, for a battle the client fights. **Session 2026-10-29:** the 33 AI battles of turns 1-4 (with their post-battle events) came in the same order in both logs. A battle fought by a human is still unseen. |
| Q11 | Where does a script `kill_character` take effect in MP? **Partly answered (2026-10-30):** an unqueued kill landed on the client only at a client's turn start, and **on the host only at an AI turn start, where it never reached the client and the campaign desynced, 3 runs out of 3 (`notes/mechanics/pope/mechanics_pope.md`, POPE-6).** **Queued kill (`kill_character(..., true)`): reached both PCs at the client's turn start (the Pope) and at the host's (Portugal's leader), once each, with the leader event at the same point on both PCs (2026-10-30, tracer v9).** **A queued kill at a human's turn end passed (2026-10-31, 2 instances, 1 PC): Portugal's leader (cqi 1), killed at Hungary's turn 7 end; `CharacterBecomesFactionLeader` during Lesser Poland's turn on both PCs (825 in the first run, 826 after the reload), and the world stayed in sync.** **A queued kill at an AI turn start (Portugal's leader 826, turn 9) did not desync and landed, late (2 runs of turn 9).** Urraca led Portugal after the turn 7 kill and Maria by turn 10 (user, in game). The likely event is `CharacterBecomesFactionLeader` on 908, at the end of the Hafsids' turn 9, the same on both PCs in both runs; the event does not name the faction, so the exact landing point is not proven. On 2 instances, 1 PC only. Never read `faction_leader()` for the new leader in that turn: `leader_after_kill` still gave the old one, and act on the event. At load is not probed: nothing needs it (STOP-1). | Whether STOP-1's dropped checks can come back in MP, and every other script kill in MP Repeat on two real PCs. Tracer v11 logs each faction's leader per turn and the faction of each `CharacterBecomesFactionLeader`, so any later queued kill gives the exact landing point. The test pack no longer forces one, except STOP-1's. |
| Q12 | **`DilemmaIssuedEvent`: yes (2026-10-30, 4 events; 2026-10-31, 9 more over turns 1-7, 2 instances, 1 PC; same place in both logs). `IncidentOccuredEvent`: still unseen.** Do `IncidentOccuredEvent` and `DilemmaIssuedEvent` fire on every PC? TDD drives state from both; 1212 uses neither today. | Whether they may ever drive state in MP | Tracer v9 logs both as `E` lines: any that appears in one log only is local. |
| Q13 | Is `campaign_ai():strategic_stance_between_factions` the same on every machine? | `State_Check` sets HRE member states from it, and votes follow from those states. `mechanics_pope_favour.lua` already reads it in MP, but it is not logged. Blocks trusting HRE in MP. | A tracer line per HRE member at the emperor's turn start; compare the logs. |

## Shared blockers for enabling the disabled scripts

These come up again and again. Each needs one shared solution before any script that depends on it can be enabled:

1. **Synced path from a UI click to game state.** Annex Vassals, Buffer States, Region Trading, Decisions, Occupation decisions, HRE (6 buttons), Population UI, Pope UI/Crusades and Change Capital all change model state straight from `ComponentLClickUp`. Some go through a real-time timer. There is no existing sync: `mk1212_networking.lua` is a broken chat hack that is never required. **Attila's engine has no general way to sync a click** (`empire.retail.dll` has no `UITriggerScriptEvent`/`TriggerCampaignScriptEvent`; checked 2026-10-29). The options are, in order: make it automatic, use a dilemma issued from a model event, use a native synced action, or keep it SP-only. See `PLAYBOOK.md` U1 and Q6. **Click probe, 2026-10-31:** Hungary's click triggered a dilemma on that PC only; neither log shows it issued. A desync followed on the same turn, and the same turn passed on a reload with no click (DSYNC-8). **Treat a state change from a click as unsafe in MP**, on one run each way. The other player did not click.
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
| Pope: favour, succession | Active | MEDIUM (PFAV-2 fixed) | Succession uses a queued kill (POPE-6). The excommunication-lift error. Double registration on revival. |
| Pope: crusades | Enabled in MP (CRUS-1..11, PUI-1): humans join by synced dilemma | MEDIUM | Start and joins seen 2026-10-31 (2 instances, 1 PC); the crusade's end not yet |
| Pope: UI, college | SP-only / not required | HIGH | Crusader recruitment stays SP-only (PUI-2) |
| HRE (8 files) + HRE and Sicily story | **On in MP, humans view only** (`notes/mechanics/hre/MP_PLAN.md`). Do not release before slice C: humans have no vote, decree or reform choice yet, and reform 9 can still reach them | HIGH | Q13 unanswered; HREF-8 open |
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
4. **Enable SP-only scripts one at a time**, in rough order of dependency and size: Region Trading → Buffer States → Annex Vassals → Decisions → Population → HRE → Crusades/Pope UI. **Done:** Decisions (MP panel + dilemmas, MPC-1 snoozes), Annex Vassals (ANNEX-1) and Crusades (CRUS-1..11, PUI-1). **In progress:** HRE (slices A and B done, `notes/mechanics/hre/MP_PLAN.md`). Region Trading and Buffer States stay SP-only (user, 2026-10-29).

In-game sessions run whenever convenient, alongside this list, and work through the queue below.

## TODO (not now)

- **Test-trigger pack** (requested 2026-10-29). Since 2026-10-31 it holds only what is still unseen, in an 8-turn campaign (`notes/TEST_CAMPAIGN.md`), and a scenario leaves it once its result is recorded. It only acts in a campaign that had it on turn 1. A test-only pack, never given to players, like the tracer.

## Queue for the next in-game session

Items that are FIXED or ENABLED but not yet seen in game, plus open questions to log while playing. **The test-trigger's 8-turn campaign covers what it can force: follow `notes/TEST_CAMPAIGN.md`.** The rest needs ordinary play. Each item is cleared by recording its result on the finding's **In-game** line.

| Item | What to check | Environments |
|---|---|---|
| VICT-1 | **SP first, before anyone else gets the pack:** the faction-selection screen and a new campaign as England (four objectives), Milan and Portugal (none, as before). Then a new MP campaign in versus (co-op shown 2026-10-31). Does a co-op win need both allies, and do their provinces count together? | 1, then 2 |
| MPC-2 | Test campaign turns 2-8: each question comes once, late or not; an answer always counts; no question after "Never" or during a snooze. Turn 4: save and reload with a question on screen; it must come back. After any resync, note whether an open question comes back. | 2 |
| TRC-1 | Any session: each PC's log has `H script_error_wrapped true` and a `SERR` "Tried to load faction script ...". If the `SERR` is missing, "no `SERR`" still proves nothing. The header's `load_script_error*` lines tell the candidates apart (`PLAYBOOK.md`). | 1 |
| STOP-1 | Test campaign turn 6. The stopgap abandons a region and kills its governor, identical in both logs | 2 |
| Q1, Q3, Q7 | Log timer turn/state, message events, and `BattleCompleted` timing on host and client | 2 |
| TIM-1 | The Timurid invasion (or debug-trigger it); armies appear at the same tiles for both players, with no desync | 2 |
| LUCK-1 / IRON / CHAL | Host ticks Lucky Nations/Ironman in the SP menu, then hosts MP: no Lucky Nations bundle, no Ironman save lock | 2 |
| Test-trigger scenarios | **Turns 1-7 (Blocker 1), `q14_queued_click`:** answered in part (2026-11-03, 2 instances, 1 PC): a queued command sent by the host reaches both PCs with its id as text; a client's does not run anywhere (`BLOCKER1.md`). Still to see: a host send at a client's turn, and two real PCs. **Turn 8 (Blocker 1):** for a second result (first: DSYNC-8), each player clicks the objectives button once; compare whether the click-issued dilemma and its choice appear in both logs. **Turn 3 `com6_transfer`:** seen 2026-10-31: governor 12 made immortal and the pending clear emptied, but no `set_character_immortality ... false` and no later line for him, so the lookup likely found no character. Unexplained. | 1 or 2 |
| Q9 | Liberate one faction and liberate-as-vassal another (tracer v4 or later). Read the `A liberation` lines: `allied=` at `at=event` vs `at=turn_end`. | 1 |
| PFAV-2 | A human Catholic releases or slaughters captives after battles against Catholics: the favour change shows identically on both machines, once per battle | 2 |
| COM-6 / COM-5 | England's Magna Carta refusal (or France's survive-invasion success) hands London to the rebels: both tracer logs show the same `set_character_immortality` false at the same turn boundary | 2 |
| COM-6 (SP) | In SP, after a story handover of London, no script error in the log and the governor's immortality is removed (tracer `C set_character_immortality ... false` about 0.1 s later) | 1 |
| VAS-1 | A vassal made during an MP session (liberation or diplomacy) gives the same `FactionVassalized` line, at the same turn boundary, in both tracer logs | 2 |
| MPC-1 | **Choices done on the rig 2026-10-31.** After the MPC-2 fix: no re-ask after a snooze, and the panel tooltip shows it. | 2 |
| ANNEX-1 | **Begin path done 2026-10-30; "Not for 15 turns." and "Never." done 2026-10-31 (rig).** Left: "Not yet." on a vassal. The forced vassals were recorded in 1212's tracking this time; `annex1_ready` used Croatia for Hungary. | 2 |
| CRUS / PUI-1 | **Start, cutscene and joins done on the rig 2026-10-31.** Left: "Not for 5 turns." and "Not this Crusade.", two real PCs, and **the crusade's end** (`MissionFailed`, defence army kill, owned-target dilemma), 20 turns on; it needs a longer campaign. | 2 |
| SLOT-1 | In MP the settlement panel shows no slots/disclaimer button. | 2 |
| Q13 / HRE | **First, before trusting HRE:** an MP session with HRE on and tracer v12. Compare the `A hre_stance` lines between logs by hand: the usual diff drops `A` lines. Any difference blocks HRE. Also check that `button_hre` shows for members and comes back after each turn end (1212 only sets it inactive), and that the panel opens. | 2 |
