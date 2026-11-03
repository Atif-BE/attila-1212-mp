# One co-op test campaign: the HRE (8 turns)

One throwaway MP campaign that checks the HRE in MP: slice D of `mechanics/hre/MP_PLAN.md`, HREU-4 (the panel through TWASE), HRER-6 (reform 9) and Q13. The test-trigger pack forces what normal play would take dozens of turns to reach (`mk1212_mp_testtrigger.md`). Afterwards, delete the campaign and start the real one **without** the test-trigger pack.

The earlier campaign's scenarios left the pack on 2026-11-03 (user). Their results are in the session log below. STOP-1 and crusader recruitment (PUI-2) never passed and need another way (`STATUS.md`).

## Setup (both PCs, identical)
- Packs: `!!1212ad_mp_desync_fixes.pack`, `!!1212ad_mp_tracer.pack`, `!!1212ad_mp_testtrigger.pack` (from `build/`), above the 1212 packs. Same files on both PCs, tracer v14 or later (v14 adds each region's population to its `D` line). Nobody applies the slots patch.
- **TWASE (our fork's build) on both PCs.** After loading, `print(MP_Send_Available())` in each TWASE console must print `true`. The tracer header shows `twase` per PC. Without TWASE the HRE panel stays view only and this campaign tests nothing.
- New co-op campaign. **Player 1 (host): the Holy Roman Empire. Player 2 (client): Bohemia.** Both are HRE members. The host is emperor from turn 1, and Sicily is its pretender.
- The pack only acts in a campaign it was in from turn 1. Added to an existing campaign, it does nothing.
- **First, one SP turn with the tracer** (the tracer reads deep into the engine, and a crash in the engine cannot be caught): end a turn, check that `D` lines appear, and that few fields show `?`.
- Check the launcher before starting and before any rejoin: both PCs must have exactly the same packs ticked, in the same order.

## What happens each turn, and what you do

The HRE panel opens from `button_hre`. Its first tab shows factions: click a flag or a region on the map to select that faction, then use **Vote** (vote for the selected faction) or **Back candidate** (vote for whoever the selected faction votes for). The policies tab holds the six decrees and the reform button. **A button only acts on your own turn.** With TWASE it acts on both PCs at once. On the clicking PC it greys out until the panel refreshes. **Turn order:** if the host moves before the client, the host passes reform 1 first. The client's turn-2 reform vote then counts for reform 2 and stays until turn 5. That's expected: the puppets alone carry reform 1. In each `hre_state` line, compare `reform_votes=` with `members=`: a puppet at war with the emperor, or hostile to it, drops out of the reform vote (1212's `State_Check`).

| Turn | Forced by the pack | You do |
|---|---|---|
| 1 | — | Both: the HRE button shows, and the panel opens. The host's panel names it emperor; the client's names Bohemia a member and elector. Hover Vote, Back candidate, a decree and the reform button: 1212's SP tooltips, no "needs TWASE" line. The host may get "Survive the pretender" (Sicily) and, later, HRE event dilemmas: answer them normally. |
| 2 | The AI members become puppets, and imperial authority goes to 100 | **Client, on its turn:** select Saxony and click **Vote** (Bohemia now votes Saxony). Select a member that votes for someone else, e.g. Brandenburg, and click **Back candidate** (Bohemia takes its candidate). In the policies tab, click the reform button (**vote for the reform**). **Host, on its turn:** the reform button is active (authority 100/100, enough votes): **click it to pass reform 1**. Expect, on both PCs: the reform message, authority 0, the reform's bundle on the HRE, the prince-electors chosen. |
| 3 | Authority goes to 100 again | **Host:** click one decree. Expect, on both PCs: the decree message, its bundle on every member, including Bohemia, and authority 85. The other decree buttons grey out. **Client:** vote again (it's an elector now), e.g. for itself: select Bohemia and click Vote. **The host saves at the end of the turn** (`after_3`). |
| 4 | A forced election at the first human turn start: every AI vote goes to Bohemia, and 1212's own election code runs | Expect, on both PCs, all at that same turn start: the election message naming Bohemia; Bohemia as emperor; Sicily no longer pretender; **Frankfurt handed to Bohemia**. If the host moves first, that is at the host's own turn start, so note any desync there. 1212 makes peace between the *new* emperor (Bohemia) and Sicily, not the HRE, so any HRE–Sicily war goes on. Also expected, all 1212's own, the same on both PCs: a `SERR` from `random_number` (HRE event timer, `MP_PLAN.md`), so Bohemia gets an HRE event dilemma soon. It can come several turns later: 1212 adds a turn whenever its random pick finds no faction, and the engine delivers one trigger per turn. It came on turn 7 in the 2026-11-03 run; and the host keeps its turn-3 emperor decree bundle (1212 removes the member bundle instead). The client's panel now shows the emperor's buttons; the host's shows a member's. |
| 5 | Authority 100 for the new emperor | **Client:** click a decree (the old one ended with the old emperor). **Host:** click the reform button twice: the support for reform 2 is cast, then withdrawn. The count in the tab goes up, then back down, on both PCs. |
| 6 | A new pretender is named (the strongest Catholic non-member AI), and the pretender mission is reset so the new emperor gets one | Expect, on both PCs: the pretender message and war on Bohemia. **The client gets "Survive the pretender"** at Bohemia's next turn start (turn 6 or 7). The host's turn-1 mission stays open: 1212 never ends it on an emperor change. **The host saves at the end of the turn** (`after_6`): reform 9 is next. |
| 7 | The reform before the last (8), authority 100, AI members puppets again | **Client:** pass **reform 9 first**. Answering an HRE event can cost authority, and reform 9 needs exactly 100: that blocked it in the 2026-11-03 run. If an event comes before, choose its first option. Expect, on both PCs: every AI member handed to Bohemia, the HRE (host) **not** annexed and still independent, and the HRE panel button gone. The handovers can take until the next turn. |
| 8 | — | Play the turn. The annexed AI factions are gone, and the host still plays. Note any desync or crash. |

After a crash, reload the latest save (`after_3` or `after_6`) and carry on. A reload replays every scenario after that save. A desync with resync needs no reload. If you play on after a desync without a resync, say so: the later turns' logs can't be read then.

## Population (since 2026-11-04, `mechanics/population/MP_PLAN.md` slice D)

Population now runs in MP. Do these alongside the HRE turns, by hand, each on your own turn. The tracer's `D region:` lines carry each region's population and manpower (`pop=`/`mp=`), so the logs show whether both PCs agree. Hover a settlement's population bundle to read a class's available manpower.
- **Turn 1, both:** each player hovers the population bundle of one of its own settlements, and a recruit card there. The tooltips show population and manpower. The real comparison is the `D region:` lines in the logs.
- **Host, turn 2:** in a settlement, recruit two units of the same class. On both PCs, that class's manpower in the region drops by both units' cost. Then click the first queued unit to dequeue it, and manpower goes back up by one unit's cost.
- **Client, turn 2:** the same in one of Bohemia's settlements.
- **Either player, turn 3:** select an army standing in its own region and disband one damaged unit. Manpower goes up by that unit's cost times its strength, on both PCs. Note the unit, its strength and the manpower before and after. In the logs, also note where the refund lands: the `D region:` line with the higher `mp=` comes a little after the disband (the clicking PC waits for the disband to land, then sends the refund).
- **If offered, turn 4 or later:** replace the general of an army that has a unit in its recruitment queue. Note whether the army's `D force:<cqi>` line keeps its number with the new `general=` (MP_PLAN slice C assumes it does).
- **An old save, at the end:** load the 2026-11-03 run's `after_3` save (made before Population ran in MP) in MP with the new packs on both PCs. Population is set up at load (POP-1). The tooltips work, there is no population `SERR`, and the `D region:` lines match on both PCs. Play one round only, then quit: the load replays the test-trigger's HRE scenarios after turn 3, and those aren't under test here.
- **SP, once, any time (the open question in MP_PLAN slice C):** in an SP campaign, disband one unit of a full army in its own region. Note whether manpower goes up by that unit alone or by the whole army. "Whole army" means 1212's SP refunds every disband in full.

## Also during these turns (optional, if easy)
- **Battles (Q7, PFAV-2):** fight one battle against an AI (autoresolve is fine), then release or slaughter the captives.
- **Liberation (Q9):** if either player can, liberate a faction (note which one and whether as vassal).

## After the last turn
Both: save, quit, and send the tracer logs. Compare by hand, because the usual diff drops `A` lines:
- **`A scenario hre_state`** at each human turn start: the same on both PCs, turn by turn (emperor, authority, reform, votes, Frankfurt's owner).
- **`A hre_stance` (Q13):** any difference blocks HRE in MP.
- The scenario notes: `hre_election new_emperor=mk_fact_bohemia`, `hre_pretender pretender=...`, `hre_reform_ready puppets=...`.

The logs also show, by themselves:
- every script error (`SERR`), including any `MP_Send: the handler of hre_... failed`;
- each TWASE message, in the TWASE log on both PCs;
- the slots-patch state;
- what differs after a desync: the first `D` line that differs names the faction, character, force or region, and the field.

If the game desyncs at any point, note the turn and what was being clicked. Send the logs from both PCs.

## Session log

**2026-11-03 23:24, MP co-op, 2 instances on 1 PC (host: HRE, client: Bohemia), the HRE campaign, TWASE 1.4.0 on both (`twase_send true`), through turn 9. No desync.**
Logs: `C:\Sandbox\Atif\Attila1\drive\C\AttilaTest\Host\MK1212_mptrace\MK1212_mptrace_mk_fact_hre_20261103_232423.log`, `Attila2\...\Player2\...\MK1212_mptrace_mk_fact_bohemia_20261103_232424.log`.
- **Both PCs agree:** every `D` (11,533), `S` (1,665) and `E` (3,244) line is identical. So are all `C` lines, apart from 1212's real-time `add_time_trigger` calls, which are per PC. Every `A scenario` line is identical, `hre_state` included.
- **Q13: identical.** All 162 `A hre_stance` lines are the same on both PCs.
- **Turn 2 (HREU-4):** 17 AI members were made puppets, which gave 17 reform votes. The host passed reform 1 from the panel: `mk_effect_bundle_reform_1` on the HRE and authority 0 on both PCs. Bohemia's vote moved from Sicily to the HRE (the client's vote or back).
- **Turn 3:** with authority 100 the host passed **reform 2** rather than a decree. A human emperor's decree was seen on turn 5 instead.
- **Turn 4:** the forced election made Bohemia emperor (`ai_votes=7`), cleared the pretender and moved Frankfurt to Bohemia within that turn's turn starts. The expected `random_number` `SERR` came on both PCs.
- **Turn 5 (HREU-4):** Bohemia, the new emperor, issued "Promote Commerce": member bundles on every member, authority 100 → 85, on both PCs. The host's reform vote was cast (17 → 18 votes). A withdrawal is not in the logs.
- **Turn 6:** England was named pretender. **Bohemia got "Survive the pretender"** (`trigger_mission` and `MissionIssued`) at its turn-6 start. The host's turn-2 mission stayed open, as noted.
- **HRE event for the new emperor (user: none on turn 4):**
  - It came late, through 1212's own rules. The timer was 0 after the election (the `SERR`), but at Bohemia's turn-4 start 1212's random pick found no faction for its event and added a turn (`hre_events_timer` 1). That reached 0 on turn 5.
  - On turn 6 `mk_dilemma_hre_imperial_immediacy` was triggered. The engine delivered it on turn 7 (one trigger per turn, MPC-2), and Bohemia answered choice 1. Identical on both PCs.
- **Reform 9 (HRER-6): passed, on turn 9 (user).**
  - Turn 7's event answer (choice 1, -15 authority) blocked it then, because it needs exactly 100. Authority grew back to 100 at Bohemia's turn-9 start, and Bohemia passed it from the panel (`hre_reform|reform=9` ran on both PCs, `mk_effect_bundle_reform_9`).
  - At turn 10 every AI member holds 0 regions, Bohemia went from 2 regions to 24, and **the HRE (human) kept its region**: identical on both PCs (`D`/`S`/`E`/`A` for turns 9-10).
  - The tracer doesn't log `grant_faction_handover` as a `C` line, so the handovers show only in the `S` lines.
- **Reform vote withdrawal (user: "it just kept adding"):**
  - The host clicked the reform button three times on turn 5. TWASE sent and ran `reform=3,support=yes`, then `support=no`, then `support=yes` on both PCs. So the second click withdrew the vote and the third cast it again. The net vote counted (17 → 18) is right.
  - What the panel showed in between is not logged. Open as HREU-5 (`mechanics_hre_ui.md`).
- **Seen, harmless:** at the host's turn-1 start `hre_state` shows `members=0`, because HRE had not been set up yet when the pack ran. The known `SERR`s came on both PCs: `CharacterEntersGarrison_Constantinople` and `RegionRebels_Global` (COM-9).

**2026-11-03 20:41 (continued), the same campaign through the end of turn 6, into turn 8. No desync, no drop-out.**
- Through turn 7: all 15,301 model lines and 93,769 game commands are identical on both PCs. The 81 `SERR` lines are identical too, apart from each PC's own faction-script line.
- The rig starved steadily (36 heap and 27-28 starvation warnings per PC), but there was no tick-data error.
- **COM-6 (turn 3), explained.**
  - Brigantium's governor (cqi 12, Castile, which kept other regions) was made immortal, then the region went to Scotland.
  - The governor is `gone` at the very next snapshot, and the region has no governor under Scotland. So in Attila the transfer removes the governor from the game. The later clear finds no character, which is why no `false` ever logs (here and in the 2026-10-29/30 sessions).
  - Nothing is left immortal.
- **ANNEX-1 (turns 4-7), "Not yet." seen.** Hungary answered "Not yet." on Croatia on turn 4, it came back on turn 5, and it was answered "Never." on turn 7. Lesser Poland answered "Not for 15 turns." on Bulgaria. All identical on both PCs.
- **Crusade join.** Hungary's "Not yet." on turn 3 came back on turn 4 (joined on turn 5). Lesser Poland joined on turn 3.
- **STOP-1 (turn 6), not tested: the scenario failed to set up.**
  - `stop1_separatist_region` sent Dyrrhachium (Epirus's last region) to `mk_fact_separatists_cumans`. The region stayed Epirus's on turns 6 and 7, and the Cumans own nothing.
  - So a transfer to a separatist faction that isn't in play is ignored, and the stopgap had no separatist to act on.
  - The scenario needs another way to make a separatist faction (open).
- **New, the same on every PC:** `RegionRebels_Global` is called by `mk1212_common.lua`'s `RegionRebels` listener but never defined, in 1212's original too (COM-9). Each rebellion logs a `SERR`. It's harmless.

**2026-11-03 20:41, MP co-op, 2 instances on 1 PC (host: Lesser Poland, client: Hungary), a new campaign with the same packs as the run below, through the end of turn 3. No desync, no drop-out.**
- Logs: tracer `..._20261103_204100.log`, TWASE `twase-2026-11-03-20-38-49.log` / `...-20-38-51.log`.
- **Turn 2 (DEC-UI-5/6) passed.**
  - The handshake ran identically.
  - Hungary's `accept_decision=ask_pope_for_money` (20:42:08) and Lesser Poland's `accept_decision=form_kingdom_poland` (20:42:22) ran on both PCs in the same order.
  - `treasury_mod mk_fact_hungary,5000` and Lesser Poland's `set_faction_name_override` are on both PCs.
  - No dilemma came for either decision.
- Through turn 3:
  - All 7,280 model lines (E, D, S, R, X, A) and 42,264 game commands are identical, and the human turn hashes match on every turn.
  - The engine logs show no tick-data error, though the rig still starved (14-15 heap and starvation warnings per PC).
  - 26 identical `SERR` lines on each PC. They are the known ones, plus CRUS-13: 1212 calls `allied_with` on a character in `CharacterCompletedBattle_Crusades`, which fails the same way on every PC.

**2026-11-03 20:26, MP co-op, 2 instances on 1 PC (host: Lesser Poland, client: Hungary), TWASE build `script-messages`, fixes pack `2ed00e0`, tracer v13.**
- Logs:
  - tracer `MK1212_mptrace_mk_fact_lesserpoland_20261103_202634.log` / `..._mk_fact_hungary_...`
  - TWASE `twase-2026-11-03-20-24-29.log` / `...-20-24-31.log`
  - the engine's `AppData\Roaming\The Creative Assembly\Attila\logs\mp_log.txt` in each sandbox (its clock runs an hour behind).
- **Turn 2, the panel decisions (DEC-UI-5/6): worked on both PCs.**
  - The handshake ran identically (4 hellos, protocol 2).
  - Hungary's `accept_decision=ask_pope_for_money` (sent 20:27:46) and Lesser Poland's `accept_decision=form_kingdom_poland` (20:28:13) ran on both PCs in the same order, about 0.4 s after sending.
  - No dilemma was triggered for either decision.
  - Every tracer model line (E, D, S, R, X, A) and every game command (C, without the per-PC timers) is identical on both PCs, through the end of the host's log (turn 2, Pomerania, the AI phase after Poland's turn).
- **Then the client left the game. Not a desync: a tick-data overflow on the client.**
  - The client's `mp_log.txt` at 20:28:48 reads "resetting tick data due to write error" and "leaving game due to tick-data error". The host only saw the player leave (reason 11).
  - That message comes from `submit_tick_data` (`empire.retail.dll` `0x1337C70`). It writes each tick's commands and network messages into an 8 KB buffer, and leaves the game when a write overflows it.
  - In the minutes before, during a battle-heavy AI phase:
    - "Update starvation" warnings of 1.6–2.0 s, 12 on the client
    - `message_list` "allocating from heap; this should be rare", 14 on the client and 59 on the host, the first at 20:27:17, before either decision click
    - about 1.4 timeout announces per second from each PC, and a burst of them received in the same second as the error
  - The likely cause is the one-PC rig: two instances starving each other. The client's stalled loop let a tick's messages pile up past 8 KB.
  - Not ruled out: that our TWASE build plays a part. Its sends were 35 s earlier and add about 60 bytes each to a tick.
- **Next:**
  - Reload the autosave from 20:28:24 (both PCs) and play on.
  - If it happens again in the AI phase, play that turn once more with no decision clicks. If it happens then too, it's the rig and the engine.
The Blocker 1 probes (`q14_queued_click`, `q15_relay`, `u1_click_dilemma`) left the pack on 2026-11-03: the synced click is TWASE's script message (`TWASE_PLAN.md`). Their results stay below.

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
