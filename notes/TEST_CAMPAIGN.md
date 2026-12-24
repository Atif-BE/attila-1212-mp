# Next MP test campaign: quick run on 1212's December 2026 release

Two instances on one PC, about 8 turns. The rig was switched to the release packs on 2026-12-24 (the old ones are in `C:\AttilaTest\old-1212-25.11.26\`), and the three packs of ours are built into both copies. The test-trigger pack runs its quick schedule (`mk1212_mp_testtrigger.md`).

**Start:** the desktop shortcuts `Attila Host`, then `Attila Player2`. Host a **new** LAN co-op campaign from Host as **France**; join from Player2 as **Pisa**. Old saves don't work for this. In each TWASE console `print(MP_Send_Available())` must print `true`. Nobody clicks the slots patch.

**Every turn:** answer each dilemma before ending the turn.

| Turn | France (Host) | Pisa (Player2) |
|---|---|---|
| 1 | Check that the Objectives screen lists victory missions. End turn | The same |
| 2 | Pope button: offer a gift to a cardinal. **Call a Crusade** (at the latest on turn 5) | Pope button: offer a gift to a cardinal |
| 3 | Select an army, press the crusade join button, recruit a crusader unit in a Catholic region | Answer the crusade join dilemma (from turn 2 or 3). Pisa becomes emperor |
| 4-5 | The Pope's claim to the Imperial throne: accept | Watch for France's war. **Don't act against the Pope yet** |
| 6 | The See is vacant. **Open and close the Pope panel twice**, then vote for the first row (the Curia) in the conclave | **Open and close the Pope panel twice** (this caused the 2026-11-28 difference), then vote for the first row |
| 7 on | Vote the first row again if there is no Pope yet | The same. Once a Pope reigns, Pisa gets a war with the Papal States |
| After that (optional) | Watch | Take Rome, and answer the dilemma at the next turn start |

**Stop** two turns after the new Pope is elected, or after Rome's dilemma. Save and quit both games. A desync message, a crash or a greyed-out End Turn: note the turn and the last click, and stop there.

**The logs then have to show:** equal world hashes (`X`), snapshots (`S`) and draws (`R`) on both PCs, no `R` line after a `button_pope` click, every `A scenario` ending in `done`, and none of the four error groups of 2026-11-28 (`allied_with`, `RegionRebels_Global`, `has_home_region`, the sack's `name`).

Logs: `C:\Sandbox\Atif\Attila1\drive\C\AttilaTest\Host\MK1212_mptrace\` and `C:\Sandbox\Atif\Attila2\drive\C\AttilaTest\Player2\MK1212_mptrace\`.

# Long version: the 1212 25.11.26 features (S-018)

Only with `MK1212_TESTTRIGGER_QUICK = false`. The notes on voting, the extras and the log reading below apply to the quick run too.

One throwaway co-op campaign on the rig (two instances, one PC, TWASE on both), about ten turns. The test-trigger pack brings each feature early (`mk1212_mp_testtrigger.md`); the players do the clicks. Afterwards, delete the campaign. The occupation-gift steps (OCC-3) ran on 2026-11-04: their result is the first entry of the session log below.

## Setup (both PCs, identical)
- **Packs, above the 1212 packs, same order on both PCs:** `!!1212ad_mp_desync_fixes.pack` (built from `develop`, MP_SEND_PROTOCOL 17: the TWASE handshake shows `p=17`), `!!1212ad_mp_tracer.pack` and `!!1212ad_mp_testtrigger.pack` (the S-018 version: its tracer notes start with `A scenario college_ready`). Nobody applies the slots patch. Check the launcher on both PCs before the start and before any rejoin.
- **TWASE (our fork's build) on both PCs.** After loading, `print(MP_Send_Available())` in each TWASE console must print `true`. Without it the College panel, conclave vote, crusade buttons and skill purchases do nothing in MP.
- **New co-op campaign. Host: France. Client: Pisa.** France: Catholic, outside the HRE, two cardinals from the start; 1212's money offer and the Pope's pretender claim are for it. Pisa: Catholic, an HRE member (so it can be elected), next to Rome. The pack only acts in a campaign that had it from turn 1. Who moves first each round doesn't matter: the list below goes by faction.
- **Turn 1, both:** recruit a priest (France also a spy) so they are ready at turn 2 (optional, for the Papal Favour and Undermine Papal Favour skills below).
- **Answer every dilemma and "ally attacked" prompt as soon as it shows, before ending your turn.** An unanswered one can leave End Turn greyed for everyone (rig, 2026-11-04). 1212's own pretender war (Sicily on the HRE) arrives on turn 2; if Pisa is allied to the HRE it gets a call to arms then.

## Turn by turn

Tracer log lines are `A scenario <name> ...` (the usual diff drops `A` lines: compare them by hand on the two logs). Every scenario ends with `done`, or says why not (`skipped`, `waiting`, `gave_up`). After a long vacancy `crusade_ready`, `hre_pretender` and `rome_ready` come on successive turns in that order, one a turn (`waiting one_event_a_turn` for the one that has to wait); the turns above are the earliest.

| Turn | The pack does | France | Pisa | Look for |
|---|---|---|---|---|
| 2 | `college_ready`: each human gets cardinals up to two and 40000 gold; Sicily gets two | Open the Pope button. Try gifts on a Curia cardinal, apply pressure if you have leverage, bribe the Pope (20000, 15%) | Force Him Out on a cardinal who supports France (or gifts). **Don't threaten the Pope yet** (a failed threat probably excommunicates; do it on turn 5) | `A scenario college_ready` lines; each action's MP_Send (`college_approach`, `college_pope`) on both PCs and the same result, gold and favour on both. Pensions at each human's own turn start |
| 3 | `pope_money`: France's favour 9 (its own turn start offers "Ask the Pope for money"). **`region_transfer` is switched off since 2026-11-28 (it crashed both PCs three times, see `mk1212_mp_testtrigger.md`); do the region-transfer check by hand with Region Trading on a governed region.** What it did: an AI region goes to its neighbour (runs after 1212's turn-start listeners, so a clear is the turn-end one). Since 2026-11-28 the pack no longer asks whether the region has a governor, so the immortality lines only show if it happens to have one; if they don't, trade a governed region by hand (Region Trading) for that check | Answer the money dilemma (take it: 7500 gold at favour 9, 10000 at favour 10; -3 favour). Assassinate the Pope (attempt) | College actions as turn 2 | `C set_character_immortality ...,true` and `transfer_region_to_faction` at the first human's turn start (after 1212's own turn-start code), `...,false` at that human's turn end (1212's MP turn-end clear), same on both; `A scenario region_transfer region= from= to= governor=`; the money dilemma once. If the assassination succeeds, the See is vacant at the next human turn start and `pope_succession` waits a turn |
| 4 | `pope_succession`: the See falls vacant | The first human to move gets the vote-offer dilemma (Sicily's two cardinals, 6000 gold): answer it either way. At your turn start the conclave panel opens: **tick the first row, the Roman Curia's candidate, and Confirm** (see "Voting in the conclave" below) | Conclave panel at its own turn start: **tick the Curia's candidate and Confirm** | `A scenario pope_succession pope=2 vacant=true`; the sede vacante message to both; the panel at each human's own turn start; `conclave_vote` with `candidate=curia` in both TWASE logs; no ballot yet |
| 5 | Nothing. The ballot is 1212's, at the first human turn start | If no Pope is elected, vote the Curia's candidate again | The same. Then threaten the Pope (risky) | A new Pope: the "new Pope" message to both; `kill_character character_cqi:<old Pope>,false,true` at that turn start, on both PCs; the Papal States' leader event later in the round; an elected priest-cardinal is killed queued too. A deadlocked ballot repeats each round, and at the latest the sixth turn after the vacancy (turn 10) the most votes decide. The three events below wait for the Pope, however long (to turn 40) |
| 6 (or the first turn with a Pope) | `crusade_ready` (the Pope backs France, the Catholic human who isn't next to Rome: he keeps France if he already backs it, and is made to back France if he backs Pisa or nobody; the Fifth Crusade counts as past, so the scripted one on turn 11 doesn't start). **If a crusade is already active it only says `skipped crusade_active`** and the scripted Fifth covers the start, the join and the recruiting | **Call a Crusade** from the College panel (target: the Ayyubids' city). Then select an army with 2+ units and press the crusade join button; recruit crusaders if the army is in a Catholic region | Join dilemma at Pisa's turn start (join or refuse). Then the join button on its army and recruiting. Move an army towards Rome | `crusade_ready ... allowed=true first_target=`; the start message and the intro movie on both PCs; `crusade_join` / `crusade_recruit` sends. After a late run: no crusade started by itself on turn 11 |
| 7 | `hre_election`: Pisa wins the vote (no Pope needed) | Watch | Pisa is emperor: the election message to the members. A call to arms or a prompt: answer it | `hre_election old_emperor= for= new_emperor=`; Frankfurt's `transfer_region_to_faction` at a turn start or end, the same on both PCs; the old emperor's bundles removed |
| 8 (or the turn after `crusade_ready`) | `hre_pretender`: needs a human emperor (Pisa) and a Pope; if the Pope backs nobody it makes him back France; Pisa's favour 3, cooldown 0 | At its turn start (this turn or the next) France gets the Pope's claim dilemma: accept (war with Pisa) or refuse (-2 favour; an AI is named) | The new emperor's event dilemma (`mk_dilemma_hre_imperial_immediacy` or another); decrees if you like. Move an army towards Rome. A `random_number` `script_error` on both PCs is 1212's reversed bounds (known) | `A scenario hre_pretender emperor= claimant= favour=3`; `trigger_dilemma ... mk_dilemma_hre_pretender_nomination` once, on France |
| 9 (or the turn after `hre_pretender`) | `rome_ready`, last of the three: war with the Papal States at Pisa's own turn start. It waits (`waiting after_crusade_ready`, `after_hre_pretender`, `see_vacant_or_rome_pending`) | Watch | Pisa's war on the Pope shows at its own turn start; answer any prompt. Pisa is excommunicated at its next turn start | `rome_ready human=mk_fact_pisa target=` then `pending_war human=mk_fact_pisa`; Pisa excommunicated at its next turn start |
| 6-12 | | | Take Rome (siege, occupy). At its next turn start Pisa gets the conquest dilemma (install, or depose); install hands Rome back at the next human turn start | The conquest dilemma's `trigger_dilemma`; with install: the militia `create_force`, peace, Rome's transfer, Pisa's own Pope and the queued kill at the following human turn start, on both PCs |

## Voting in the conclave (turn 4 on)

- **How many votes elect:** two thirds of all cardinals (`Get_Votes_Needed_Pope_College`, `mechanics_pope_college.lua:2804`): 11 of a College of 16 (`COLLEGE_OF_CARDINALS_SIZE`, `:17`), 12 of 17 or 18.
- **Who the candidates are:** the Curia's candidate (row 1 of the panel, `curia`) and up to two realms' leading cardinals, `card_N` (`COLLEGE_OF_CARDINALS_MAX_PARTY_CANDIDATES = 2`, `:19`; the two realms with the most cardinals, then favour, regions, a draw). The test gives each human up to two cardinals and Sicily two, so every realm has two or three and the Curia holds about a third of the College (`COLLEGE_OF_CARDINALS_CURIA_SHARE = 3`, `:61`).
- **What the others do each ballot:** the Curia's cardinals vote for the Curia's candidate; a standing realm's cardinals for its candidate; a cardinal whose realm stands no candidate backs the Curia's candidate half the time (`CONCLAVE_STRAY_CURIA_CHANCE`, `:173`) and a random realm's candidate otherwise, and keeps that for the vacancy. After a deadlocked ballot, each cardinal who isn't a candidate, isn't a human's and didn't vote for the leader goes over to the leader for the rest of the vacancy with 25 % (`CONCLAVE_ACCESSION_CHANCE`, `:172`). A tie for first has no leader and no one goes over. After three years of vacancy (6 turns, `CONCLAVE_LOCK_IN_YEARS`) the most votes decide, unless tied.
- **A human's cardinals vote as that human ticks;** with no vote they vote for the human's own candidate. The offer from Sicily (6000 gold for its two cardinals) puts them behind the buyer's candidate on every ballot and Sicily stops standing: it never helps the Curia.
- **Why 2026-11-28 took five ballots:** both humans voted a realm's `card_9`, then `card_1`, with four cardinals between them, against a Curia of about a third of the College that led from the first ballot and gained cardinals (accession) while nobody reached two thirds. A realm's man can't get 11 with 4 cardinals plus strays.
- **What to vote to seat a Pope at once: both humans tick the Curia's candidate (row 1) on the first ballot.** Four human cardinals, the Curia's third and about half of the strays are at or near two thirds on ballot 1, and each further ballot adds accessions to the Curia (the leader), so it is elected by ballot 2 or 3; the lock-in on turn 10 is the worst case. Vote the same way at every ballot of the vacancy.
- **If the test wants a human's man to win:** it can't with two cardinals each. Either give the humans more cardinals (`CARDINALS_EACH` in the pack, 6 each with both voting the same man is 12 of 16), or let the lock-in decide on turn 10 (the group with the most votes wins), which needs the humans' side to out-vote the Curia's. The pack does not force the result.

The College's yearly business (a cardinal named, a priest raised, AI approaches) runs on the Papal States' turns: from turn 3 on look for `mk_bundle_college_friends_*` bundle changes in the `C` lines.

## Also, if easy
- **Priest favour skills:** a priest recruited on turn 1 gets its 8 experience at the next human turn start. Buy the Papal Favour skill, then the second level: +1 favour at the next turn start, and a cardinal (level two). The purchase is a `priest_favour_skill` send.
- **Undermine Papal Favour:** France's spy, against a settlement of Pisa, a `spy_papal_intrigue` send with the result; the favour loss is the same on both PCs.
- **Papal Peace mission:** whoever is at war with a Catholic realm from turn 4 may get "Cease Hostilities" (15% a turn).
- **An agent created at an AI turn (Q14):** in the tracer, `E CharacterCreated` at an AI turn on both PCs, then `C add_agent_experience ...,8` at the next human turn start.
- **Old age:** `force_add_trait mk_trait_old` lines from turn 2, the same on both PCs.

## After the last turn
Both: save, quit, and send the tracer and TWASE logs from both PCs.

The logs show:
- whether every `D`, `S` and `E` line matches; the first differing `D` line names the faction, character, force or region, and the field;
- the `A scenario` lines on both PCs, by hand;
- every script error (`SERR`) and any `MP_Send: the handler of ... failed`;
- each MP_Send message (`college_*`, `conclave_vote`, `crusade_*`, `priest_favour_skill`, `spy_papal_intrigue`) in the TWASE log on both PCs.

If the game desyncs, note the turn and what was being clicked. After a crash, reload the latest save and carry on: a reload doesn't run a scenario that has run again, and a window scenario that was waiting is tried at the next turn. If you play on after a desync without a resync, say so: the logs of later turns can't be read then.

## Session log

**2026-12-24 22:44, MP co-op, 2 instances on 1 PC (host France, client Pisa), quick schedule, 1212's December 2026 release, TWASE 1.4.0-mp2 `p=17`, compared to France's start of turn 8. No desync.** World hashes, snapshots, draws, entity lines and events are identical, and so are all 199,810 game commands apart from saves and timers (only UI timers differ).

- **Worked, the same on both PCs:** new start position, victory missions screen opened, population recruiting (5), gifts to cardinals from both players, France's Call a Crusade, Pisa's join dilemma, HRE election, both players' `conclave_vote`, a Pope elected at the first ballot (turn 7) with the queued kill of the old one.
- **Errors:** the four groups of 2026-11-28 did not come back. Left, all harmless to sync: `pending_battle_cache_get_*` index errors, KBYZ-4 (6), the reversed `random_number` bounds (1), HREV-5 on Player2 only (4, UI).
- **Not reached:** `hre_pretender` was skipped, because France and Pisa are allies in co-op and a claimant may not be the emperor's ally: it needs a versus campaign or another pairing. The crusade was over on turn 3, before the join button or recruiting could be used: its target was Frankfurt, which the turn-3 election gave to Pisa, a crusader. `rome_ready` had not run yet. Nobody clicked the Pope button during the vacancy (turn 6), so PUI-8 is not confirmed, although the conclave panel itself drew nothing.

**2026-11-04 21:16, MP co-op, 2 instances on 1 PC (host: HRE, client: Bohemia), test-trigger `occupation_ready` (turn 3 version), TWASE `p=11`, into turn 6. No desync (user: "worked flawlessly").**
Logs: `..._mk_fact_hre_20261104_211642.log`, `..._mk_fact_bohemia_20261104_211642.log`, read while the game ran on.
- **Both PCs agree:** every `D` (7,083), `S` (925) and `E` (1,979) line through turn 5 is identical, every host `D` line so far matches the client's, and the `A scenario` lines match.
- **Turn 3:** targets Angulus (Denmark) for the HRE and Savaria (Hungary) for Bohemia. Each war came at its own human's turn start, and each call to arms opened alone and was answered. 1212's Sicily war on turn 2 was answered as usual.
- **OCC-3 passed for a gift to the other human:** turn 6, the HRE captured Angulus, picked Bohemia in the gift list and occupied. `occupation_gift` ran on both PCs; Angulus is Bohemia's in both logs.
- Not in the logs yet: Bohemia's gift to an AI (Savaria still Hungary's at turn 6).

**2026-11-04 21:06, MP co-op, 2 instances on 1 PC (host: HRE, client: Bohemia), test-trigger `occupation_ready` (first version), stuck on turn 2. No desync.**
- At the HRE's turn-2 start three wars came together: the pack's HRE–Denmark (target Angulus) and Bohemia–Hungary (target Savaria), and 1212's own HRE–Sicily. Bohemia's PC got two "ally attacked" prompts; the first closed unanswered when the second opened (`PanelClosedCampaign ally_attacked` with no click), the second was answered (join). The HRE answered its one prompt.
- The host's End Turn then stayed greyed (user); the host's log has no End Turn click on turn 2. Most likely the engine waits for Bohemia's lost answer.
- Both logs match. Fix: the wars moved to turn 3, each at its own human's turn start.

**2026-11-04 20:36, MP co-op, 2 instances on 1 PC (host: HRE, client: Bohemia), test-trigger `buffer_ready`, TWASE 1.4.0 on both (`p=10`), through turn 4. No desync.**
Logs: `..._mk_fact_hre_20261104_203633.log`, `..._mk_fact_bohemia_20261104_203633.log`; TWASE `twase-2026-11-04-20-34-27.log` / `...-20-34-28.log`.
- **Both PCs agree:** every `D` (5,535), `S` (740) and `E` (1,617) line is identical, and so are the `A scenario` lines.
- **Turn 2, `buffer_ready`:** Bohemia got Savaria from Hungary (liberation Bosnia), the HRE got Angulus from Denmark (liberation Granada), both next to their land.
- **BUFF-4 passed:** the HRE released Angulus. Granada's army, the vassal and the region's move ran on both PCs.
- **RT-2 passed:** turn 3, Bohemia offered Savaria and the host declined; turn 4, the same offer was accepted, and Savaria went to the HRE on both PCs.
- **HREU-5:** Bohemia's eight reform-button clicks alternated `support=yes` / `no`, each on both PCs. **Passed (user): the count went up and down with each click, and it was clear.**
- **Open, the trade panel (user):** the vanilla offer panel shows, a region must be ticked quickly, and then "the 1212 panel" appears, after which no region can be ticked. Nothing in the logs: no `SERR`, one `region_trading_open_panel` per click, and the tick and Send went through. To compare with SP.
- `SERR`: the same on both PCs (two lines differ: each PC's faction-script line). Mostly POP-10, now also from `ForceAdoptsStance_Population`.

**2026-11-04 20:03, MP co-op, 2 instances on 1 PC (host: HRE, client: Bohemia), no test-trigger pack, TWASE 1.4.0 on both (`p=10`), tracer v14, through turn 3. No desync.**
Logs: `C:\Sandbox\Atif\Attila1\drive\C\AttilaTest\Host\MK1212_mptrace\MK1212_mptrace_mk_fact_hre_20261104_200359.log`, `Attila2\...\Player2\...\MK1212_mptrace_mk_fact_bohemia_20261104_200359.log`; TWASE `twase-2026-11-04-20-01-26.log` / `...-20-01-28.log`.
- **Both PCs agree:** every `D` (3,736), `S` (555) and `E` (819) line is identical, `pop=`/`mp=` included.
- **Population (slice D), user: it worked.**
  - The host recruited two units (`pop_recruit`, character 146) and dequeued one (`pop_dequeue`). The client recruited two (`pop_recruit`, character 160) and dequeued one. Each ran on both PCs.
  - The "Population of" bundle is a **province effect** of the selected settlement (user).
  - Not done in this run: a disband, a general replacement, the old `after_3` save and the SP disband question.
- **RT-3 passed:** on turn 2 the host gave Tulifurdum to Bavaria (`region_trade`). The region is Bavaria's on both PCs from then on. That was the HRE's only region besides its capital, so the players had nothing left to trade with each other (RT-2 untested).
- **Region-trade panel "loads twice" (user):** 1212's own opening. The click presses the faction panel's OK (`SimulateClick`, line 271 of 1212's original), which opens vanilla's offer panel, and one frame later 1212 fills it with the region lists. One open per click on both PCs. Unchanged from SP.
- **`SERR`, the same 738 on both PCs** apart from each PC's faction-script line:
  - 378 `CharacterTurnStart_Population` and 322 `CharacterTurnEnd_Population`: `attempt to call method 'owning_faction' (a nil value)`, for characters with no region (at sea). 1212's own code (POP-10).
  - 3 on the host only, hovering: `OnComponentMouseOn_Population_UI` at `mechanics_population_ui.lua:207`, `oldToolTip` nil. UI only (POPUI-6).
  - The known ones: `pending_battle_cache` out of range (24), `CharacterEntersGarrison_Constantinople` (8), and the startup lines.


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
