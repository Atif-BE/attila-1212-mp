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

## Simulated click on a native button (`sim_click_recruit`, Blocker 1)

Runs on turns 1-7, needs a new campaign with the test pack. It answers whether a simulated click on a native button goes to every PC as a synced command. If it does, any script button can reach every PC through the native event.

1. **SP dry run (a minute).** Open an army's recruitment list, click the objectives button. A unit must join the queue. Click it again for the second call (`SimulateLClick`). No unit on either: check the log first. `skipped recruitment_list_closed`, or the objectives panel covering the list, means the probe's own button got in the way, not that the route failed. A `state=` other than `active` on the `sim_click_recruit` line means the card itself may not have been usable.
2. **MP, first player.** During your own turn, recruit one unit by hand (the control). Then, with the recruitment list still open, click the objectives button: once if the dry run queued a unit on its first click, twice if only on its second (each PC's clicks start at `SimulateClick`, and a new session starts there again). Note whether a unit was queued.
3. **Second player.** Same, in their turn, after the first.
4. Play to the end of turn 2 or 3, without resyncing if nothing happens. Note any desync. Send both logs.

Read in the logs: `A scenario sim_click_event event=RecruitmentItemIssuedByPlayer` must appear in both logs for the hand recruitment (the control) and for the simulated one (the line after `sim_click_recruit clicked_by=`), with the same data. The hashes must stay equal. `methods=` lists what the event's context offers. A `skipped` note names why no click was made.

## Scripted build and cancel (`sim_click_build`, Blocker 1)

Runs on turns 1-7. It answers whether a script alone can raise the building event, which names a region on every PC, and take it back at no cost.

1. **SP dry run, three times.** Note the treasury. Each time, with no recruitment list open: click the objectives button (this arms the probe), close the Objectives panel, click a settlement that can build or upgrade something, and wait 3 seconds. Use another settlement each time. **On the third click of a card, keep the mouse on a building that can be upgraded until the popup shows, and hold it there for 3 seconds:** the script clicks then. A `no_card` run does not count, so the log's `variant=` shows which way each run used. The treasury must end unchanged, and the queue empty.
2. **Result in the log:** `sim_click_build built_by= ... variant=` (a card was clicked), `sim_click_event ... BuildingConstructionIssuedByPlayer residence_region=` (the game acted), `sim_click_build cancel slot=` (the cancel click). `skipped no_card` means the popup offered nothing affordable. `cancel skipped card_not_in_a_slot=` with a build event, or an `error` note, means the building may still be queued: cancel it by hand. `cancel skipped` with no build event means the click was ignored. `skipped already_running` means another settlement panel opened too soon and did nothing.
3. **MP, if the dry run passes.** Each player does the same in their own turn, in different settlements, then play to turn 3. Compare `residence_region` and hashes in both logs.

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
