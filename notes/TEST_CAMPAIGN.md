# One co-op test campaign (8 turns)

One throwaway MP campaign that checks what is still unseen in game. The pack holds only those scenarios: a scenario leaves it once its result is recorded in `STATUS.md`. It moves the Fifth Crusade forward (from turns 7 and 11), so 1212's own code runs early. Afterwards, delete the campaign and start the real one **without** the test-trigger pack.

## Setup (both PCs, identical)
- Packs: `!!1212ad_mp_desync_fixes.pack`, `!!1212ad_mp_tracer.pack`, `!!1212ad_mp_testtrigger.pack` (from `build/`), above the 1212 packs. Same files on both PCs: the checks below need the tracer at v11 or later. Nobody applies the slots patch.
- New co-op campaign. **Player 1: Lesser Poland. Player 2: Hungary** (Catholic, for the crusade, and not England, Almohads or Castile). **Both players keep an army of 2+ units** for the crusade question.
- The pack only acts in a campaign it was in from turn 1. Added to an existing campaign, it does nothing.
- **First, one SP turn with the tracer** (tracer v11 reads more of the engine than before, and a crash in the engine cannot be caught): end a turn, check that `D` lines appear, and that few fields show `?`.
- Check the launcher before starting and before any rejoin: both PCs must have exactly the same packs ticked, in the same order (e.g. after unticking our packs for a normal campaign, tick them again).

## What happens each turn, and what you do

**Questions can come late (MPC-2).** The engine shows each player at most one per turn, in the order they were asked, so a question may come a turn or more after the table's turn. What must hold: **each question comes once**, and it comes back only after the answer says so. Note any question that comes twice in a row or after "Never".

| Turn | Forced by the pack | You do |
|---|---|---|
| 1 | — | Nothing. |
| 2 | P1 is given Gdansk, Poznan, Wroclaw and Krakow; if P2 holds one, P2 loses it. Fifth Crusade preliminary message for both | P1: "Form the Kingdom of Poland" comes. Pick **"Not for 15 turns."** It must not come back. **Open the Decisions panel:** the tooltip shows the snooze. |
| 3 | The Fifth Crusade starts (Cairo). An AI region with a governor changes hands (COM-6). Each human gets an AI vassal at the first human's turn start; 1212's tracking records them at the next AI turn | Each human is asked "The Fifth Crusade": **P1 picks "Not this Crusade."** It must not come back. **P2 picks "Not for 5 turns."** It must come back 5 turns later. |
| 4 | The vassals are made ready to annex | Each human is asked **"Annex Vassal: ..."** (four choices). P2's names Croatia, Hungary's starting vassal, not the new one. **Host: while your question is on screen, save if the game lets you, reload on both PCs, and check that it comes back** (MPC-2: if it does not, note it, and whether it comes back within 10 turns). **P1 picks "Not yet."**: it must come back the next turn; then pick **"Never."**, and it must not come back. **P2 picks "Not for 15 turns."** It must not come back. |
| 5 | — | Nothing new. **The host saves at the end of the turn** (`after_5`): turns 6-8 may desync or crash. |
| 6 | An AI faction's last region goes to the separatist Cumans, and 1212's stopgap kills the governor and abandons the region. That AI faction may die | Nothing. Note any desync or crash. If it passes, the host saves (`after_6`). |
| 7 | — | Play on. The host saves at the end of the turn (`after_7`). |
| 8 | Blocker 1: nothing by itself | P2: answer the crusade question if it is back. If it came late it returns on turn 9: play that turn too, unless the click below desynced. **Then, for a second result on DSYNC-8, each player clicks the objectives button** (top bar) once, **during their own turn**, one after the other, and avoids other clicks on it this turn. The clicker gets "The Fate of the Angevin": pick the **second** option. Note who clicked first, whether the other player saw anything, and whether the game desynced. |

After a crash, reload the latest of those saves and carry on: a reload replays every probe after that save, so the latest save skips the ones already done. A desync with resync needs no reload. If a turn desyncs and you play on without a resync, say so: the later turns' logs can't be read then. If the same turn crashes again after a reload, stop there and send the logs.

## Request by chat, relayed by the host (`q15_relay`, Blocker 1)

MP only, turns 1-7, needs a new campaign with the test pack. Q14 showed that a queued command reaches every PC only when the host sends it. This tests the two parts still missing: (A) a client's request reaching the host through the MP chat, the host's script then sending it on, and (B) the army each send leaves being removed again. Each objectives click types `#mpfix_q15 <faction> <n>` into the chat and sends it. In a campaign with no chat (the one-PC rig: `skipped no_chat`, 2026-11-03), the click sends the spawn straight away instead (`no_chat send_direct`), so only part B is tested there: the host's click should make an army that appears and goes again on both PCs, and the client's click nothing. Every PC reads the chat once a second, and for each new request sends a queued spawn of one `att_rom_cohors` army at the requester's capital. At the spawn event every PC queues that army's kill. Only the host's commands should run, so each request should make one army appear at the requester's capital and go again.

1. **Test A (the host requests).** At the host's turn, the host clicks the objectives button once. The message should show in both chats. Note whether an army appears at the host's capital and goes again, on both PCs.
2. **Test B (the client requests at its own turn).** At Player 2's turn, Player 2 clicks it once. The same at Player 2's capital.
3. **Test C (the client requests at the host's turn).** At the host's turn, Player 2 clicks it once.
4. Play to the end of turn 2 without resyncing. Note any desync and which test came before it. Send both logs.

Read in the logs: `q15_relay chat ui=` is the chat's layout on the clicking PC, `q15_relay request text=` the request typed, and `q15_relay relay request=... by=` each PC that read it and sent the spawn. If the command ran, both logs have `q14_event event=ScriptedForceCreated string=mpfix_q15_<faction>_<n>`, then `q15_cleanup id=... general_cqi=` and the army `gone` in `D` lines. Pass: the same lines in both logs, equal hashes, and no `att_rom_cohors` army left. A request with no `relay` line on the host means the chat did not reach it, or the read found no text: the `chat ui=` layout shows where the text is. A message that never shows in the chat means the scripted send failed.

## Also during these turns (optional, if easy)
- **Battles (Q7, PFAV-2):** P2 fights one battle against an AI (autoresolve is fine), ideally as a Catholic against Catholics, then releases or slaughters captives.
- **Liberation (Q9):** if either player can, liberate a faction (note which one and whether as vassal).

## After the last turn (8, or 9 for the crusade question)
Both: save, quit, and send the tracer logs. Compare between the two PCs: the leader and kill lines of turn 6 and `set_region_abandoned`. On turn 6, `kept_faction_region=true` means no kill was probably tested. The logs show by themselves:
- the slots-patch state (SLOT-1);
- every script error (`SERR`). Each PC must have `H script_error_wrapped true` and a `SERR` "Tried to load faction script ..." from the campaign start (TRC-1). If that `SERR` is missing, it still does not work, and a clean count still proves nothing. The header's `load_script_error*` lines and any `script_error_rewrapped` line show why (`PLAYBOOK.md`, TRC-1);
- every faction's leader per turn (`l=` in the `S` lines), and whose new leader each `CharacterBecomesFactionLeader` is (`character_faction=`);
- what differs after a desync: the first `D` line that differs names the faction, character, force or region, and the field.

If the game desyncs at any point, note the turn and what was happening, and whether a question was open: after the resync, note whether it came back. Send the logs from both PCs.

## Session log

**2026-11-03 17:18, MP co-op, 2 instances on 1 PC (host: Genoa, client: Sicily), `q15_relay`.** Logs `..._20261103_171849.log`. Both PCs logged `q15_relay request skipped no_chat` on each click: the campaign has no `multiplayer_chat` component on the rig, and the players could not open a chat either. Part A cannot be tested on this rig. All lines match. The probe now sends the spawn straight away when there is no chat, for part B.

**2026-11-03 17:00, MP co-op, 2 instances on 1 PC (host: Genoa, client: Sicily), tracer v11, `q14_queued_click`.** Logs: `..._mk_fact_genoa_20261103_170058.log` (Host instance), `..._mk_fact_sicily_20261103_170058.log` (Player2). Turn 1 only, no desync.
- Test 1 (host at its turn, 1 click): `ScriptedForceCreated string=mpfix_q14_mk_fact_genoa_1` in both logs; the new army `force:303` the same in both.
- Test 3 (client at its turn, 4 clicks): four `create_force` sends, no `ScriptedForceCreated` and no army on either PC; Sicily's hash unchanged.
- Test 2 (client at the host's turn, turn 2, 2 clicks): nothing on either PC. Test 4 (host at the client's turn, turn 3): `ScriptedForceCreated string=mpfix_q14_mk_fact_genoa_3` and `force:319` in both logs. All lines match through turn 3. Details and conclusion in `BLOCKER1.md`.

**2026-10-31 05:37, SP, `sim_click_build`, Sicily.** Log `..._mk_fact_sicily_20261031_053712.log`, Host instance. Variants 1 and 2 clicked a card with `visible=false` and were ignored. Variant 3, with the player's hover holding the popup open, built in Naples and cancelled in `building_slot_5`, with a build event, and the treasury ended on 13000 as in runs that built nothing. Details in `BLOCKER1.md`.

**2026-10-31 04:32, MP co-op, 2 instances on 1 PC (host: Pisa, client: Lorraine), tracer v11, `sim_click_recruit` probe.** Logs: `C:\Sandbox\Atif\Attila1\...\Host\MK1212_mptrace\..._mk_fact_pisa_20261031_043239.log`, `Attila2\...\Player2\...\..._mk_fact_lorraine_20261031_043237.log`. Reached turn 3 with no desync.
- SP dry run passed first (user), and both click calls queue a unit.
- Turn 1: Pisa recruited 1 by hand plus 4 simulated clicks, 5 `RecruitmentItemIssuedByPlayer` on both PCs. Lorraine 1 by hand plus 2 simulated, 3 on both. On the clicker the event comes after the click note, sometimes after a second click, as expected of a queued command.
- `E`, `D`, `S`, `R` and `X` lines (900, 2,910, 555, 143, 344) and the shared `A` lines are identical in order. Turn-end treasuries match: Pisa 4213, Lorraine 4297. 17 `SERR` lines on each PC, the same text apart from the faction-script line's faction name: 3 at startup and 14 from `CharacterEntersGarrison_Constantinople` (`kingdom_byzantium.lua:127`, `name` is a nil value), which is not a probe effect and is still to be looked at.
- The event's context has only `string` (empty) and `type`: see `BLOCKER1.md`.

**2026-10-29, MP co-op, 2 PCs (host: Lesser Poland, client: Austria), tracer v6.** Logs: host `MK1212_mptrace_mk_fact_lesserpoland_20261029_234103.log` (Attila folder), client `sessions/29102026/friend/MK1212_mptrace_mk_fact_austria_20261029_234109.log`.
- Turns 1-4: no desync. Apart from local lines (UI, nickname timers, dilemma starts), both logs match line for line. No `M`, `SERR` or `ERR` lines on either PC.
- Decisions panel opened with its tooltip for Lesser Poland (DEC-UI-3).
- Turn 2 (Q6): both players picked the first option; each choice appears in both logs (Q6 answered, see STATUS).
- Turn 3 (COM-6): Dyrrhachium went from Epirus to Scotland, the same on both PCs; it was Epirus's last region, so no immortality clear could be seen.
- Turn 4 (PFAV-3): Hungary excommunicated and lifted, the same on both PCs.
- Turn 5: Portugal's leader was killed at Austria's turn start. The client logged the new leader at once, the host did not, and the host crashed soon after (Q11, POPE-6). The leader kill now runs in SP only, and turn 5 tests 1212's own Pope succession instead.
- Afterwards the friend could not rejoin the reloaded campaign ("game versions are not the same"). Both PCs still had the same packs then (the host unticked ours only later, for a normal campaign), so the cause is unknown. Next time, note the exact message and which save was loaded (autosave or manual).

**2026-10-30, MP co-op, 2 PCs (host: Lesser Poland, client: Austria), tracer v7, difficulties 0 (host) and 1 (client).** Logs: host `MK1212_mptrace_mk_fact_lesserpoland_20261030_*.log` (Attila folder), client `sessions/29102026/friend/MK1212_mptrace_mk_fact_austria_20261030_*.log`. A first start (00:27) was left after turn 2; the test ran in the 00:31 campaign, resynced at turn 5 (00:39 logs).
- Turns 1-4: identical apart from local lines. Q6: the client picked 0 and the host 1 on turn 2, identical in both logs. COM-6: Cyzicus to Scotland, identical; the clear still unseen. PFAV-3 manual: identical.
- Turn 5: the forced Pope succession desynced (POPE-6 confirmed): the kill took effect at once on the client but not on the host. The game showed its desync message and offered a resync, which worked (state taken from the host).
- Turns 5-10 after the resync: identical line for line (68,503 lines each). KPOL-2 proclaimed on turn 6 and renamed on both PCs. VAS-1 forced vassal identical. MONG-1: the turn-8 Mongol armies spawned identically.
- Tracer: one `ERR` per PC (1212's own `FactionUnvassalized` has no character); fixed in v8, which also logs `force_make_vassal`.

**2026-10-30 evening, MP co-op, 2 PCs (host: Lesser Poland, client: Ayyubids), tracer v9.** Logs: host `MK1212_mptrace_mk_fact_lesserpoland_20261030_20*.log` (Attila folder), client `sessions/30102026/MK1212_mptrace_mk_fact_ayyubids_20261030_*.log`.
- Turns 1-8: identical up to the turn-9 probe (137,524 compared lines). MONG-1: the turn-8 armies again spawned identically.
- Turn 9: the old `q11_pope_ai_turn` probe (1212's own kill at the Papal States' AI turn) desynced in the first run and in 2 reloads, because the probe runs after the save a reload starts from. Result in `notes/mechanics/pope/mechanics_pope.md`, POPE-6. The AI-turn probes were then removed from the pack and TDD's queued kill moved to turn 9. The host went first this session (the client did on 2026-10-29/30), so turn 11's kill was made queued too: an unqueued kill at the client's turn is already answered. This campaign can be retested: a save from past the first human's turn 9 start runs the queued probe at the next human turn start, and turn 11 then uses the other human's turn. Both PCs need the new pack.
- **Retest (21:00, same campaign, loaded at the host's turn 9):** no desync. Logs: host `..._lesserpoland_20261030_210017.log`, client `sessions/30102026/..._ayyubids_20261030_210022.log`. All 173,664 compared lines are identical over turns 9-19, with no `M`, `SERR` or `ERR` lines.
  - Q11: the queued kill passed at the client's turn (Pope, turn 9) and at the host's (Portugal, turn 11). Details in POPE-6.
  - ANNEX-1: the client began annexing Mecca on turn 14 and got it on turn 17. The host was not asked: `no_tracked_vassal`, because the turn-13 forced Serbia was dropped from tracking at once. 1212's turn-start check (`mk1212_vassal_tracking.lua:111`) raised `FactionUnvassalized` at Lesser Poland's turn 13 start, the likely cause being that `force_make_vassal` had not landed yet, so Serbia still counted as at war. Bulgaria, the second human's, stayed tracked. Unconfirmed, and a test-pack timing effect, not a desync. The three other dilemma choices are still unseen.
  - Turn 13's click probe did not run: no objectives-button click on that turn. Blocker 1 is still open.
  - The game ended when the host's faction died: Brandenburg took Ascaucalis and Gothiscandza, and Kiev was besieging Belz, the last region, on turn 18. The logs end after the Latin Empire's turn 19, just before Kiev's, so the fall itself is not logged. `desync_report.txt` was not rewritten.

**2026-10-31, MP co-op, 2 instances on 1 PC (host: Lesser Poland, client: Hungary, Hungary's turn first), tracer v10, both difficulty 1, no slots patch, test pack on from turn 1.** Bran AI packs and `2xtechnology.pack` off. Logs: `C:\Sandbox\Atif\Attila1\drive\C\AttilaTest\Host\MK1212_mptrace\` and `Attila2\...\Player2\...`, `..._20261031_022819.log` (turns 1-8) and `..._024430.log` (after the resync). An earlier England/France start (02:18) had no test pack and does not count.
- Turns 1-7: identical. 103,299 compared lines, only per-PC UI lines, timers and `local_faction` differ; no `M`, `SERR` or `ERR` lines. 84 battles (Q7).
- Turn 2: Poland's regions moved, four-choice dilemma shown. Lesser Poland picked "Not yet", then "Not for 15 turns" on turn 3.
- Turn 3: crusade started, cutscene seen by both (user: each at their own turn start, no blocking). Hungary joined. COM-6: Brigantium, Castile to Scotland, governor 12 immortal, pending clear emptied, but no `false` line and no later line for him.
- Dilemmas came late and twice (MPC-2): triggered and shown were turn 3 kingdom (crusade held), turn 4 crusade (both annex held), turn 5 Croatia and Bulgaria, turn 6 stale Croatia and crusade, turn 8 stale Bulgaria. Lesser Poland joined the crusade on turn 6.
- Turn 5: POPE-6 passed (`mechanics_pope.md`).
- Turn 6: `stop1_separatist_region` errored at `mk1212_mp_testtrigger.lua:301`. Nothing ran, so STOP-1 is untested.
- Turn 7: queued kill at Hungary's turn end passed (Q11): the leader event came during Lesser Poland's turn, on 825, and on 826 after the reload below.
- Turn 8, first run (DSYNC-8): Hungary clicked the objectives button (the probe triggered a dilemma on that PC only, never issued in either log). Lesser Poland did not click. Hashes matched through Portugal's turn end and the Almohads' start (`d8464381`), then split at the Almohads' end (`acf117b7` / `f05ffaa4`). AI post-battle choices differ after that. `desync_report.txt`: tick 14101, Player2 out of sync.
- Turn 8, after the game's resync (02:44 logs; the user pressed no objectives button): the same again. Hashes matched through the Almohads' start, split at its end (`11bfbf82` / `546c7655`). `desync_report.txt`: tick 94, Player2 out of sync. The only script calls logged in that Almohads turn are effect bundles, one trait and turn events, the same on both.
- The tracer logs only a hash at each faction's turn, so the logs cannot say which field split. A 02:38 manual save exists on both (`multiplayer_campaign_3541_6`), the same size but different bytes between the two sandboxes, as are the autosaves; what differs is not known.
- **Reload, no click (`..._025007.log`, resumed at Lesser Poland's turn 7):** turns 7-11 ran with no desync and no objectives click. All 689 hashes compared are identical, and turn 8's Almohads end on `99e3aed2` on both. `desync_report.txt` not rewritten. So the click is the likely cause of both desyncs; one run each way.
- Turn 9: the queued kill at Portugal's AI turn start (leader 826) ran on both, with no desync. The only possible leader event is 908 at the end of the Hafsids' turn 9, the same on both, and the event names no faction. Portugal's character count stays 11. The user saw Maria leading Portugal afterwards.
- **Second reload (`..._030026.log`, from a turn 6-7 save), to see Portugal's leaders:** Afonso on turn 6, Urraca on turn 7, Maria on turn 10 (user, in game), so the turn 9 kill landed. The logs again show 908 at the Hafsids' turn end, on both, with no desync: 516 hashes identical through turn 10.
- Stale copies again: Bulgaria on turn 8, crusade on turns 9 and 10, all with no trigger that turn. Lesser Poland's "Not for 5 turns" and "Not this Crusade" answered those, after it had joined, so they prove nothing about those choices.
- Q9: the Teutonic Order liberated Lithuania on turn 9: `allied=false` at the event and at that turn's end, on both.
- **All the "no `SERR`" lines above prove nothing:** the tracer's `SERR` line did not work up to v10 (TRC-1, `PLAYBOOK.md`).
