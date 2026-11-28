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
- **At most one prompt-producing trigger per human turn start.** The only forced war (the Papal States, for the human next to Rome) comes at that human's own turn start, as the old occupation wars did (two wars plus a pretender war on one turn left End Turn greyed on the rig, 2026-11-04). The Pope has no allies and joining his wars is switched off (`mechanics_pope.lua:81-83`), so no call to arms goes to the other human. If an "ally attacked" prompt from 1212's own turn-2 pretender war shows, answer it at once.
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
| 6 (to 9) | `crusade_ready` | Waits for a reigning Pope. Then: the Pope backs a Catholic human who is not next to Rome (France): kept if he already backs one, otherwise `Pope_Backs_Realm_Pope_College`, what a successful bribe does. `rome_ready` puts the Rome neighbour (Pisa) at war with the Pope and so excommunicates it, which would end its backing. If the only Catholic human is next to Rome it skips (`no_human_apart_from_rome_neighbour`). The Fifth Crusade counts as past (`CURRENT_CRUSADE = 5` and `Schedule_Next_Crusade_Crusades()`, so the scripted Fifth on turn 11 doesn't start). The note says whether the College now allows Call a Crusade and the first target | Call a Crusade, the join dilemma's answer (the other human, at its own turn start), the army join button, crusader recruiting |
| 7 | `hre_election` | The AI electors' votes are set to the first human member that isn't the emperor (`elector_votes`), then `Process_Election_Result_HRE_Elections()`: `Replace_Emperor`, the pretender (Sicily) is vanquished, the new emperor's event timer, Frankfurt's transfer at the next faction turn start or end (HREF-2) | The new emperor's event dilemma, decrees |
| 7 (to 9) | `rome_ready` | Waits while the See is vacant or a Rome dilemma is pending. Then the human Catholic next to Rome (and not at war with the Pope) is noted, and gets `force_declare_war` on the Papal States at its own turn start (`pending_war` note), once | Taking Rome with an army, the conquest dilemma (install / depose; spare is 1212's MP dilemma, restore only after a depose), the hand-over |
| 8 (to 10) | `hre_pretender` | If the emperor is human, no pretender stands and the Pope backs a human outside the HRE who isn't the emperor's ally: pretender cooldown 0 and the emperor's favour 3 (so `Pope_Opposes_Emperor_Pope_College` holds). 1212's emperor turn start then names the Pope's realm; a human is offered the claim at its own next turn start (S-016) | The dilemma's answer (accept = war with the emperor) |

## Not forced, and why

- **The Fifth Crusade's start and end** (scripted turn 11, 25 turns): too late. The scenario skips it, and a crusade at the Pope's request needs its start only through the College.
- **A Pope naming a pretender after Rome's "install"** (S-011/S-016 `Pope_Names_Pretender`): only for a realm outside the HRE that took Rome. Pisa is a member. Route: a non-member Catholic next to Rome (Sicily) takes Rome and installs.
- **Priest Papal Favour skills, Undermine Papal Favour:** need a priest and a spy with skill points, a purchase and a settlement action. Route: both humans recruit a priest (and a spy) on turn 1; a new agent gets its 8 experience at the next human turn start (S-017), then buy the Papal Favour skill twice (the cardinal at the following turn start) and send the spy against the other human's settlement.
- **Papal Peace mission:** a 15% roll per turn from turn 4 for a human at war with a Catholic realm, 40 turns apart. An unsaved override of the chance would split a reloaded PC from a continuing one, so it isn't forced.
- **Agents created at an AI turn (S-017):** no engine call to create an agent is confirmed in `reference/vanilla` or in 1212's code (`create_agent` is in `empire.retail.dll`, its arguments are not known), so it isn't forced. AI factions recruit agents on their own within a few turns: the tracer's `E CharacterCreated` line at an AI turn, then `C add_agent_experience ...,8` at the next human turn start, on both PCs.
- **Old age:** `Check_All_Character_Ages` runs every round; `force_add_trait mk_trait_old` lines appear in the tracer's `C` lines from the first turns.
- **Population limit, DFN:** unconditional from the first turns, nothing to trigger.

## Proof

`tests/testtrigger_test.lua`, 39 tests on machines that load the real mechanics (`mk1212_common`, Pope, College, favour, crusades, HRE; only the UI file and the decisions panel are stubbed):
- Nothing happens in a campaign without the pack from turn 1: the log and the model draws equal a campaign with no pack at all. Turn 1 switches it on. Without the Pope, College, crusade and HRE scripts every scenario skips with a note and nothing raises; without the tracer nothing raises.
- Each scenario, with the feature's own code taking over: `college_ready` (cardinals, gold, only ordinary men who live; red if a dying, priest or Pope-to-be cardinal is picked); `pope_money` (the favour, then the real turn-start offer, whoever moves first; an excommunicated human skipped; a vacant See); `region_transfer` (immortality on and the transfer after 1212's turn-start code, immortality off after the human's turn end; not postponed by a stale `FACTION_TURN`; never a capital, an HRE member, a human's ally; waits and gives up); `pope_succession` (vacancy, messages, one offer of votes, the ballot at the next round and the queued kill; waits when vacant); `crusade_ready` (backing, counter, the College allows Call a Crusade; the human the Pope already backs keeps him unless he is next to Rome, and a Pope who backs Pisa is made to back France; no backer when the only human is next to Rome; a crusade under way is left; waits for the See; gives up after turn 9; a crusade then starts through `Request_Crusade_Pope_College`); `rome_ready` (the war at the human's own turn start on turn 7, kept across a save, once; waits for the See and a pending Rome dilemma, gives up after turn 9; no human next to Rome; Rome not the Pope's; already at war; a target that became an ally or enemy); `hre_election` (the human member wins through the HRE's own code, Frankfurt moves; no human member; HRE destroyed); `hre_pretender` (France offered the claim at its own turn start, accepted: war with the emperor; the Pope backs nobody, the emperor isn't human, a pretender stands, the claimant is a member, allied or excommunicated).
- A save and load keeps the flags and the tried turn; a window that passed is closed; a scenario runs at the first human turn start only.
- Two machines with different local factions, `pairs()` orders and human orders give the same log, draws and saved state over turns 1-12, and a machine that reloads after turn 5 gives the same log and draws as one that kept running.

The old scenarios (HRE reforms and decrees, Buffer States, occupation wars, the Blocker 1 probes) are in git history (`git log -- src-testtrigger`); their results are in `TEST_CAMPAIGN.md`'s session log.

## Risks in the scenarios themselves

- `pope_succession` brings the Pope's turn ten turns early with the real queued kill at the ballot (a queued kill at a human turn start is the proven path, POPE-6). A conclave that deadlocks keeps the See vacant, which delays `crusade_ready` (window to turn 9).
- `rome_ready` puts Pisa at war with the Pope: Pisa is excommunicated at its next turn start and loses its cardinals and its conclave vote. It comes after the ballot and a round after `crusade_ready` on purpose (the crusade is called and joined on turn 6), and `crusade_ready` backs France, never the Rome neighbour, so the excommunication cannot cost the crusade its backer. It runs on turn 7 with `hre_election`: Pisa is made emperor and put at war with the Pope in the same round (France's `hre_pretender` follows on turn 8); a clash between the two is possible and is what the session shows.
- `hre_election` makes Pisa emperor while it is excommunicated and at war with the Pope. 1212's own event timer call for a new human emperor raises a `random_number` `script_error` with reversed bounds on every PC (known, the same on both: `MP_PLAN.md`).
- Accepting the pretender claim at `hre_pretender` is a war between the two humans.

**Review:** none yet (the first rig run is S-018).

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
