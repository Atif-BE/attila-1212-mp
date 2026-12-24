# mk1212_mp_testtrigger.lua (test-trigger pack `src-testtrigger/`)

Forces what is still unseen in game early in a throwaway test campaign. Unlike the tracer, this **changes** the game: every player in an MP test must have the same version installed, or none. Never give it to ordinary players. The turn-by-turn session: `notes/TEST_CAMPAIGN.md`.

Each scenario runs once per campaign, at the first human turn start of its turn (or of a later turn in its window). The pack's listener is registered before 1212's (`scripting.lua` requires it right after the tracer), so a scenario runs before 1212's own turn-start code for that faction. The exception is `region_transfer`, which runs in a second listener added after 1212's (see Design). With the tracer installed, each writes `A scenario <name> ...` lines (`begin`, its facts, then `done`, `skipped <why>`, `waiting <why>`, `gave_up <why>`, `expired` or `error <text>`); the game's own effects show as the tracer's usual `C`/`E` lines.

**Safety:** everything only runs in a campaign that had this pack from its first turn (saved flag `MK1212_TESTTRIGGER_ACTIVE`, set on turn 1). Added to an existing campaign by mistake, the pack does nothing (a test compares its log and draws with a campaign without the pack).

## Design (S-018)

- **The feature under test is never replaced.** A scenario sets the feature's own saved state (favour, cardinals, crusade counter, HRE votes), or calls its own entry function (`Pope_Succession`, `Transfer_Region_To_Faction`, `Process_Election_Result_HRE_Elections`) at a human turn start. The feature's real MP code then runs unmodified: ballots, offers, dilemmas, messages, hand-overs.
- **Nothing bypasses a synced path.** No MP_Send, MP_Choice or dilemma answer is made by the pack, no kill is issued (the Pope's is queued by the feature at the ballot), and every change comes at a human turn start. Things that are the player's own click stay manual: College panel actions, the conclave vote, the crusade panel's join and recruit buttons, every dilemma answer, capturing Rome, the spy action, a skill purchase.
- **Deterministic.** Choices read only model and saved state, in sorted order (factions, regions, cardinal ids, HRE members in their saved order). No local-faction check, no `math.random`, no UI event. State is saved: `MK1212_TESTTRIGGER_DONE`, `_TRIED` (the turn of the last attempt) and `_WARS`.
- **`region_transfer` runs after 1212's turn-start code.** The transfer fills `TEMP_IMMORTAL_CHARACTERS`, and `FactionTurnStart_Global`'s safety net (`mk1212_common.lua:166-168`) clears it at every turn start, so a transfer made before that listener would be cleared in the same dispatch and the MP turn-end clear (`mk1212_common.lua:195-197`) would never run. The pack therefore adds a second `FactionTurnStart` listener (`FactionTurnStart_MK1212_TestTrigger_Late`) that runs only the scenarios marked `late`. A UI-created callback registers a first-tick callback, which adds it. UI created comes before the first tick (`scripting.lua` loads the faction script, which defines `start_game_for_faction`, in the UI-created callback and calls it at the first tick), and first-tick callbacks run in registration order (`lib_campaign_manager.lua`), so it comes after `start_game_all_factions` (`mk1212_start.lua`), which registers 1212's listeners. It registers the same way on every machine and again after every load. `FactionTurnStart_Global` has set `FACTION_TURN` to the human by then, so `Transfer_Region_To_Faction` is not postponed (`mk1212_common.lua:594`); the pack no longer sets `FACTION_TURN` itself.
- **A scenario with a window** (`last`): if its precondition isn't met yet it says `waiting <why>` and tries again at the first human turn start of the next turn, up to its last turn, then `gave_up`. A scenario whose window went by with no turn start is closed with `expired`.
- **A vacant See is waited out, however long** (since 2026-11-28). `crusade_ready`, `hre_pretender` and `rome_ready` need a reigning Pope, and a conclave can last up to the lock-in (see the 14:04 entry). Their windows run to `HARD_STOP_TURN` (40): a vacant See or a pending Rome dilemma only ever says `waiting see_vacant_or_rome_pending`, and only turn 40 says `gave_up`. `hre_pretender` has one more wait, for a human emperor (`hre_election`, turn 7): at turn 12 (`EMPEROR_WAIT_TURN`) it says `skipped emperor_not_human` and ends.
- **At most one prompt-producing trigger per human turn start, and a fixed order.** The only forced war (the Papal States, for the human next to Rome) comes at that human's own turn start, as the old occupation wars did (two wars plus a pretender war on one turn left End Turn greyed on the rig, 2026-11-04). The Pope has no allies and joining his wars is switched off (`mechanics_pope.lua:81-83`), so no call to arms goes to the other human. If an "ally attacked" prompt from 1212's own turn-2 pretender war shows, answer it at once. The three events that can come together after a long vacancy are marked `one_a_turn`: when one of them has acted this turn (`MK1212_TESTTRIGGER_ACTED`, the turn number, saved) the next says `waiting one_event_a_turn` and is tried again at the next turn. Their order is the table's: `crusade_ready`, then `hre_pretender`, then `rome_ready`, which also says `waiting after_crusade_ready` / `after_hre_pretender` until both have ended (it is the one that gets Pisa excommunicated, so it is last in every flow, not only a late one). A scenario counts as having acted when it returns `true`: a skipped one (`skipped ...`) leaves the turn free.
- **`crusade_ready` and the scripted Fifth Crusade.** The pack's listener runs before 1212's at the first human turn start, so `crusade_ready` on turn 11 (the Fifth's scripted turn, `Get_Scripted_Crusade_Start_Turn_Crusades(5)` = 1 + (1217 - 1212) * 2) comes before `FactionTurnStart_Crusades_Main` starts it. `CURRENT_CRUSADE = 5` and `Schedule_Next_Crusade_Crusades()` then move `NEXT_CRUSADE_START_TURN` to `turn + a random interval` (no scripted sixth crusade exists), so the Fifth does not start on top. The turn-10 preliminary message (`NEXT_CRUSADE_START_TURN - 1`) has already gone out by then, so a player sees a warning of a crusade that doesn't come: expected. If the Fifth is already active (the vacancy ran past turn 11) `crusade_ready` says `skipped crusade_active` and touches neither the crusade nor the Pope's backing; the scripted crusade then covers the start, the join dilemma and the recruiting. Tests: "turn 11" and "turn 12" in `tests/testtrigger_test.lua`.
- **Every scenario skips with a `skipped` note, not an error,** when a feature is missing (no College, no HRE) or the factions don't fit (no human Catholic, none next to Rome, no human HRE member besides the emperor).

## The test campaign: host France, client Pisa

`mk_fact_france` and `mk_fact_pisa` (both exist in `original/`; `mk_fact_pisa` is in `mkHRE.factions_start`, `original/.../mechanics_hre_lists.lua:49`).

| Need | Who covers it |
|---|---|
| Both Catholic, neither excommunicated at the start | France and Pisa. Not the HRE or Portugal: both start excommunicated (`mechanics_pope_favour.lua:255-263`), which blocks every College action, the crusade and the Pope's backing |
| An HRE member who can be elected | Pisa (human member, not the emperor). The emperor `mk_fact_hre` is an AI |
| Cardinals at the start | France: Robert of Courson and Stephen Langton support it (`mechanics_pope_college.lua:217,222`). Pisa gets two from the scenario |
| Next to Rome | Pisa: `att_reg_italia_fiorentia` should border `att_reg_italia_roma` (judged from the region positions in `kingdoms/list_regions.lua`, not from the map's adjacency data; the pack reads the adjacency at run time and says `no_human_next_to_rome` if it doesn't) |
| Not an HRE member, for the Pope's pretender | France |
| At war with a Catholic realm, for a Papal Peace mission | Not forced: whoever is at war with a Catholic realm from turn 4 |

Other factions still work: each scenario picks its humans from the model (Catholic humans that aren't excommunicated, in sorted key order: the first one is the Pope's pick for the crusade and the money). Sicily (`mk_fact_sicily`) is the AI that gets a second cardinal so an offer of votes comes.

## Scenarios

| Turn | Name | What it forces | Not forced (the player does it) |
|---|---|---|---|
| 2 | `college_ready` | Each Catholic human not excommunicated gets cardinals up to two (ordinary Curia men who live 8+ turns, by cardinal id) through `Set_Support_Pope_College`, and 40000 gold through `treasury_mod`. Sicily (AI) gets cardinals up to two, so the vacancy's offer of votes comes | Every College panel action: gifts, pressure, Force Him Out, bribe, threat, assassination |
| 3 | `pope_money` | The first Catholic human's favour is set to at least 9 (`FACTION_POPE_FAVOUR`, then `Update_Pope_Favour`). 1212's own MP turn-start check then offers "Ask the Pope for money" at that human's own turn start | The answer |
| 3 (to 6) | `region_transfer` | `Transfer_Region_To_Faction` of a region (governed or not, see the 13:48 rig entry below) of an AI (outside the HRE, not allied to a human, not its capital, 2+ regions) to its neighbour AI: the governor is made immortal at the first human's turn start, after 1212's own turn-start code, and the clear comes at that human's turn end, 1212's MP path (COM-6). Waits for a governed region | Nothing |
| 4 (to 5) | `pope_succession` | `CURRENT_POPE + 1`, `LAST_POPE = turn`, `Pope_Succession()`: what the schedule does at a Pope's time. The See falls vacant, both humans are told, one is offered Sicily's votes at its turn start. The ballot comes at the next round's first human turn start; the old Pope's kill is queued there | The offer's answer, the conclave vote at each human's turn, a re-vote if no Pope is elected |
| 6 (to 40) | `crusade_ready` | Waits for a reigning Pope, however long the vacancy. Then: the Pope backs a Catholic human who is not next to Rome (France): kept if he already backs one, otherwise `Pope_Backs_Realm_Pope_College`, what a successful bribe does. `rome_ready` puts the Rome neighbour (Pisa) at war with the Pope and so excommunicates it, which would end its backing. If the only Catholic human is next to Rome it skips (`no_human_apart_from_rome_neighbour`). The Fifth Crusade counts as past (`CURRENT_CRUSADE = 5` and `Schedule_Next_Crusade_Crusades()`, so the scripted Fifth on turn 11 doesn't start). If a crusade is already active it skips (`skipped crusade_active`) and changes nothing. The note says whether the College now allows Call a Crusade and the first target. First of the three one-a-turn events | Call a Crusade, the join dilemma's answer (the other human, at its own turn start), the army join button, crusader recruiting |
| 7 | `hre_election` | The AI electors' votes are set to the first human member that isn't the emperor (`elector_votes`), then `Process_Election_Result_HRE_Elections()`: `Replace_Emperor`, the pretender (Sicily) is vanquished, the new emperor's event timer, Frankfurt's transfer at the next faction turn start or end (HREF-2) | The new emperor's event dilemma, decrees |
| 8 (to 40) | `hre_pretender` | Waits for a human emperor (to turn 12) and for a reigning Pope, however long the vacancy. If no pretender stands: the claimant is a Catholic human who is outside the HRE, no ally of the emperor, not excommunicated and not next to Rome (France). The Pope's backing is kept if it is already his; if he backs nobody, an AI realm or the Rome neighbour the pack makes him back that human (`Pope_Backs_Realm_Pope_College`, as `crusade_ready`), so it no longer depends on `crusade_ready` having run. Then pretender cooldown 0 and the emperor's favour 3 (so `Pope_Opposes_Emperor_Pope_College` holds). 1212's emperor turn start then names the Pope's realm; a human is offered the claim at its own next turn start (S-016). Second of the three | The dilemma's answer (accept = war with the emperor) |
| 7 (to 40) | `rome_ready` | Waits for `crusade_ready` and `hre_pretender` to have ended, then while the See is vacant or a Rome dilemma is pending. Then the human Catholic next to Rome (and not at war with the Pope) is noted, and gets `force_declare_war` on the Papal States at its own turn start (`pending_war` note), once. Last of the three: in the normal flow `crusade_ready` is turn 6, `hre_pretender` 8 and this 9 | Taking Rome with an army, the conquest dilemma (install / depose; spare is 1212's MP dilemma, restore only after a depose), the hand-over |

## Not forced, and why

- **The Fifth Crusade's start and end** (scripted turn 11, 25 turns): too late. The scenario skips it, and a crusade at the Pope's request needs its start only through the College.
- **A Pope naming a pretender after Rome's "install"** (S-011/S-016 `Pope_Names_Pretender`): only for a realm outside the HRE that took Rome. Pisa is a member. Route: a non-member Catholic next to Rome (Sicily) takes Rome and installs.
- **Priest Papal Favour skills, Undermine Papal Favour:** need a priest and a spy with skill points, a purchase and a settlement action. Route: both humans recruit a priest (and a spy) on turn 1; a new agent gets its 8 experience at the next human turn start (S-017), then buy the Papal Favour skill twice (the cardinal at the following turn start) and send the spy against the other human's settlement.
- **Papal Peace mission:** a 15% roll per turn from turn 4 for a human at war with a Catholic realm, 40 turns apart. An unsaved override of the chance would split a reloaded PC from a continuing one, so it isn't forced.
- **Agents created at an AI turn (S-017):** no engine call to create an agent is confirmed in `reference/vanilla` or in 1212's code (`create_agent` is in `empire.retail.dll`, its arguments are not known), so it isn't forced. AI factions recruit agents on their own within a few turns: the tracer's `E CharacterCreated` line at an AI turn, then `C add_agent_experience ...,8` at the next human turn start, on both PCs.
- **Old age:** `Check_All_Character_Ages` runs every round; `force_add_trait mk_trait_old` lines appear in the tracer's `C` lines from the first turns.
- **Population limit, DFN:** unconditional from the first turns, nothing to trigger.

## Proof

`tests/testtrigger_test.lua`, 45 tests on machines that load the real mechanics (`mk1212_common`, Pope, College, favour, crusades, HRE; only the UI file and the decisions panel are stubbed):
- Nothing happens in a campaign without the pack from turn 1: the log and the model draws equal a campaign with no pack at all. Turn 1 switches it on. Without the Pope, College, crusade and HRE scripts every scenario skips with a note and nothing raises; without the tracer nothing raises.
- Each scenario, with the feature's own code taking over: `college_ready` (cardinals, gold, only ordinary men who live; red if a dying, priest or Pope-to-be cardinal is picked); `pope_money` (the favour, then the real turn-start offer, whoever moves first; an excommunicated human skipped; a vacant See); `region_transfer` (immortality on and the transfer after 1212's turn-start code, immortality off after the human's turn end; not postponed by a stale `FACTION_TURN`; never a capital, an HRE member, a human's ally; waits and gives up); `pope_succession` (vacancy, messages, one offer of votes, the ballot at the next round and the queued kill; waits when vacant); `crusade_ready` (backing, counter, the College allows Call a Crusade; the human the Pope already backs keeps him unless he is next to Rome, and a Pope who backs Pisa is made to back France; no backer when the only human is next to Rome; a crusade under way is left; waits for the See through turn 14 and on, gives up only at turn 40; ready on turn 11 it runs before 1212's start of the scripted Fifth and stops it, with the same Fifth starting without the pack; ready after the Fifth has started it skips and changes nothing; a crusade then starts through `Request_Crusade_Pope_College`); `rome_ready` (the war at the human's own turn start once `crusade_ready` and `hre_pretender` have ended, kept across a save, once; waits for the See and a pending Rome dilemma, gives up only at turn 40; no human next to Rome; Rome not the Pope's; already at war; a target that became an ally or enemy); `hre_election` (the human member wins through the HRE's own code, Frankfurt moves; no human member; HRE destroyed); `hre_pretender` (France offered the claim at its own turn start, accepted: war with the emperor; the Pope backs nobody or Pisa: the pack makes him back France; the emperor isn't human: waits, skipped at turn 12; a pretender stands, the claimant is a member, allied or excommunicated: skipped). A long vacancy: the three wait, then act on successive turns in the fixed order and `rome_ready` is last; two ready on one turn: the second says `waiting one_event_a_turn`, and the turn used survives a save.
- A save and load keeps the flags and the tried turn; a window that passed is closed; a scenario runs at the first human turn start only.
- Two machines with different local factions, `pairs()` orders and human orders give the same log, draws and saved state over turns 1-12, and a machine that reloads after turn 5 gives the same log and draws as one that kept running.

The old scenarios (HRE reforms and decrees, Buffer States, occupation wars, the Blocker 1 probes) are in git history (`git log -- src-testtrigger`); their results are in `TEST_CAMPAIGN.md`'s session log.

## Risks in the scenarios themselves

- `pope_succession` brings the Pope's turn ten turns early with the real queued kill at the ballot (a queued kill at a human turn start is the proven path, POPE-6). A conclave that deadlocks keeps the See vacant until the lock-in (6 turns after the vacancy at 2 turns a year); the three events that need a Pope wait for it, up to turn 40.
- `rome_ready` puts Pisa at war with the Pope: Pisa is excommunicated at its next turn start and loses its cardinals and its conclave vote. It comes last on purpose: after `crusade_ready` (the crusade is called and joined) and `hre_pretender`, and `crusade_ready` backs France, never the Rome neighbour, so the excommunication cannot cost the crusade its backer. In the normal flow that is turn 9, after `hre_election` made Pisa emperor on turn 7.
- `hre_election` makes Pisa emperor while it is excommunicated and at war with the Pope. 1212's own event timer call for a new human emperor raises a `random_number` `script_error` with reversed bounds on every PC (known, the same on both: `MP_PLAN.md`).
- Accepting the pretender claim at `hre_pretender` is a war between the two humans.

**Review:** none yet (the first rig run is S-018).

## Quick schedule (default since 2026-12-24)

`MK1212_TESTTRIGGER_QUICK = true` at the top of the pack swaps the turns in `SCENARIOS` for `QUICK_PLANS`; `false` gives the long schedule back.

| Turn | Scenario | Why there |
|---|---|---|
| 2 | `college_ready`, `crusade_ready` | The first Pope still reigns, so nothing waits for a conclave (the 2026-11-28 run lost these events to a five-ballot vacancy) |
| 3 | `hre_election` | Makes Pisa emperor and ends Sicily's claim, which `hre_pretender` needs |
| 4 | `hre_pretender` | France gets the claim on turn 4 or 5 |
| 6 | `pope_succession`, after both events above | Pisa must still have cardinals: a war with the Pope excommunicates it and takes them |
| 7 or later | `rome_ready`, after `pope_succession` and once a Pope reigns | Last, because it costs Pisa its cardinals, and taking Rome can switch the papal system off |

`pope_money` is off in the quick schedule (done on the rig 2026-11-28). Tests: the `quick:` tests in `tests/testtrigger_test.lua`.

## Rig, 2026-11-28 13:36 (2 instances, 1 PC): crash on turn 3, fixed

Host France, client Pisa. `college_ready` (turn 2) and `pope_money` (turn 3) ran with the same notes on both PCs. `region_transfer` then stopped on both PCs with `mk1212_mp_testtrigger.lua:202: attempt to index local 'faction' (a nil value)`, and both games crashed about 20 log lines later. From the error line on, the tracer's turn column held `function: ...` on both PCs, so the script state was already broken.

**Cause.** A few desert regions (`att_reg_arabia_magna_dumatha`, `att_reg_phazania_garama`, `att_reg_arabia_felix_zafar`, `att_reg_libya_augila`) are owned by `rebels`, which is not in the world's `faction_list` (tracer snapshot, turn 3). The scan took `rebels` as a possible receiver once a region's other neighbours were refused, and looked it up with `faction_by_key`. Whether the crash came from that lookup or from the Lua error after it is not known; neither happens any more.

**Fix.** A receiver is only looked up when its key is in `faction_list`, and a missing faction is refused. Test: "a neighbouring region held by rebels is passed over" (`tests/testtrigger_test.lua`; mock option `rebel_regions`).

**Rule for this pack.** Only call `faction_by_key` with keys taken from `faction_list` or from 1212's own tables, never with an owner name read off a region.

## Rig, 2026-11-28 13:48 (2 instances, 1 PC): second crash on turn 3, scenario rewritten

With the rebels fix in, `region_transfer` ran its whole scan with no Lua error and noted `waiting no_governed_region`, but that note's turn column was again `function: ...` on both PCs and both games crashed right after it. So the scan itself breaks the script state, with or without the rebels lookup.

**Suspect, by elimination: `region:has_governor()` called on many regions in one handler.** Everything else the scan called was either in the 2026-11-04 scenario that ran clean on the rig (`region_list`, `adjacent_region_list`, `owning_faction`, `is_horde`, `has_home_region`, `home_region`, `allied_with`) or is used all over 1212 (`faction_by_key`, `FactionIsAlive`). 1212 itself calls `has_governor` once per transfer, never in a loop. NOT PROVEN: no single call was isolated.

**Change.**
- The pack calls neither `has_governor` nor `governor` nor `region_by_key` in the scan. It hands over the first eligible region (same rules, minus "governed") and lets 1212's `Transfer_Region_To_Faction` make its own single governor check. The note no longer has `governor=`; the waiting reason is `no_region`.
- A probe checks after each stage that `cm:model():turn_number()` is still a number. If not, the scenario stops with `error state_broken_after=<stage>` (`keys`, `party:<faction>`, `regions:<faction>`, `neighbours:<region>`, `receiver:<faction>`, `transfer`), which names the call that broke the state if it happens again.
- Cost: the immortality check (S-004) only shows when the region happens to be governed. Otherwise use Region Trading on a governed region by hand.

**Also seen in both runs, not from this pack (finding for the fixes pack, S-012):** at every `rebels` turn start, `FactionTurnStart_Pope_College` fails in `Update_Friends_Bundle_Pope_College` (`mechanics_pope_college.lua:743`) -> `FactionIsAlive("rebels")`: `attempt to call method 'has_home_region' (a nil value)`. `world:faction_by_key("rebels")` gives an object that is not a faction. Same on both PCs, the rest of that listener is skipped for the rebels only.

## Rig, 2026-11-28 13:57 (2 instances, 1 PC): third crash on turn 3, `region_transfer` switched off

The probe answered: `error state_broken_after=party:mk_fact_abbasids` on both PCs, then the crash. The state was still sound after the key lists (`keys`) and broken after the first faction's party check, which only calls `is_human`, `is_horde`, `FactionIsAlive` (`faction_by_key`, `has_home_region`) and `allied_with`. All of these ran clean on the rig in the 2026-11-04 scenario and are used all over 1212. So the 13:48 suspect (`has_governor`) is cleared: the pack no longer called it and the state broke anyway.

**What is left as a cause: where the scenario runs, not what it calls.** `region_transfer` is the only scenario in the late listener (`FactionTurnStart_MK1212_TestTrigger_Late`, added from a first-tick callback so it runs after 1212's own turn-start listeners). `college_ready` and `pope_money` run in the early listener, make the same kind of calls (`Human_Keys` walks every faction) and were clean in all three runs. NOT PROVEN, and not understood: whether it is the late position itself, something 1212's turn-start code leaves behind for France on turn 3, or the amount of interface objects made by then.

**Change.** `MK1212_TESTTRIGGER_REGION_TRANSFER = false` at the top of the pack: the scenario doesn't run and the late listener is not registered. The code and its tests stay (the tests switch it on) for when the cause is looked into. For the S-004 immortality check, trade a governed region by hand (Region Trading).

**To do.** Find out why engine calls in that late listener break the script state (first try: the same scan in the early listener, with the probe).

## Rig, 2026-11-28 14:04 (2 instances, 1 PC): 16 turns, what fired and what didn't

Host France (`mk_fact_france`), client Pisa (`mk_fact_pisa`), the fixes pack, the tracer and this pack (with `region_transfer` off). World hashes (`X`) and snapshots (`S`) equal on both PCs for all 16 turns.

| Scenario | Result |
|---|---|
| `college_ready` (turn 2) | done: France 0 given (it had two), Pisa +2, Sicily +1, 40000 gold each |
| `pope_money` (3) | done: France favour 9 |
| `pope_succession` (4) | done: `pope=2 vacant=true`; the See fell vacant on turn 4 |
| `crusade_ready` (6-9) | `waiting see_vacant_or_rome_pending` on turns 6, 7, 8, then `gave_up` on 9 |
| `hre_election` (7) | done: `old_emperor=mk_fact_sicily for=mk_fact_pisa ai_votes=19`, Pisa emperor |
| `rome_ready` (7-9) | `waiting` on 7 and 8, `gave_up` on 9 |
| `hre_pretender` (8) | `skipped pope_backs=mk_fact_papacy` (the Pope backed nobody, since `crusade_ready` had not run) |

**Why: the conclave deadlocked for five ballots.** The ballots came at turns 5-9 (`CONCLAVE_BALLOTS` 5 at turn 9). The humans' saved votes (`CONCLAVE_MP_VOTES`): both `card_9` at turns 4-6, both `card_1` at turns 7-8, both `curia` at turn 9. The Curia led from the first ballot: a cardinal went over to it after ballots 1 and 3 (`CONCLAVE_ACCESSION`: `card_11`, then `card_5`, `card_13`), and nobody got two thirds. The new Pope was seated on turn 10, by the lock-in: 3 years (`CONCLAVE_LOCK_IN_YEARS`) at 2 turns a year is 6 turns after the vacancy of turn 4, and from then the most votes decide (`mechanics_pope_college.lua:2967-2971`). So `crusade_ready`, `rome_ready` and `hre_pretender` ended `gave_up` or `skipped` for want of a Pope. How a vote gets a Pope elected, and what to vote, is in `TEST_CAMPAIGN.md` (turn 4/5).

**Then 1212's scripted Fifth Crusade started on turn 11** (nothing had marked it past). From turn 11 `CharacterCompletedBattle_Crusades` errors began (CRUS-13).

**Findings that came from this run, with their own notes:**
- **A1, a latent desync (PUI-8, PCOL-10; fixed in the fixes pack):** on turn 10 Pisa's click on `button_pope` made Player2 alone draw `R 1000,nil 464` and `R 1000,nil 714` (`mechanics_pope_ui.lua` `Populate_College_Panel_Pope_UI` called the non-read-only `Get_Conclave_Candidates_Pope_College`). From then the two `R` streams differ until they realign on turn 11, and the saved `CONCLAVE_TIE_ROLL` differed. `notes/mechanics/pope/mechanics_pope_ui.md`.
- **A2, errors identical on both PCs:** `allied_with` in the crusade battle listener, 62 times from turn 11 (CRUS-13, `notes/mechanics/pope/mechanics_pope_crusades.md`); `RegionRebels_Global` is never defined, 27 times from turn 5 (COM-9); `FactionIsAlive("rebels")` at every rebels turn start, 15 times (COM-10, `notes/common/mk1212_common.md`); the sack decision of a character with no region, 3 times on turn 4 (POP-12). Recorded, not fixed: `kingdom_byzantium.lua:118/122` (KBYZ-4, 41 times) and `mechanics_hre_events.lua:318` (HREV-5, UI, Player2 only, 8 times).

**Change after this run (the test-trigger pack, same day):** the three events wait out any vacancy (to turn 40), run one a turn in a fixed order (`crusade_ready`, `hre_pretender`, `rome_ready`), `hre_pretender` backs the eligible human itself, and `crusade_ready` skips when a crusade is already active. The conclave itself is not touched: the players' votes and the ballot stay what is tested, and the checklist says how to vote so that a Pope is seated at the first ballot.
