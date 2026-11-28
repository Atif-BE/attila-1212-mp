# mechanics/pope/mechanics_pope_college.lua
**MP status:** ENABLED in SP and MP since S-012 (2026-11-27); the conclave in MP since S-014 (2026-11-27). `src/` is 1212 25.11.26's file with the PCOL-3, PCOL-7, PCOL-8 and PCOL-9 hunks. `Add_Pope_College_Listeners` is registered in both branches of `Add_Pope_Listeners` (`src/.../mechanics/pope/mechanics_pope.lua:62`). In MP the College keeps every realm's cardinals, pensions and approaches, and elects the Pope. Since S-014 the conclave panel opens in MP too, and sends its vote through MP_Send. The College panel's actions stay off in MP until S-013.
**Purpose:** 1212's College of Cardinals (new in 25.11.26, 3,282 lines). A roster of named cardinals, each supporting the Curia or a Catholic realm. Realms win them with gifts or pressure and pay human-held cardinals a pension. The Pope names new cardinals once a year and raises realms' priests. When the See falls vacant, the College elects the next Pope (conclave).

## MP design note (S-012)
Each human runs the College as an SP player would, side by side.
- **Roster.** One shared `COLLEGE_OF_CARDINALS`. Each cardinal's `support` is a faction key, so each human has their own cardinals, their own Friends at the Curia bundle (`Update_Friends_Bundle_Pope_College(faction_name)`), and their own proteges (`COLLEGE_OF_CARDINALS_PROTEGES[faction]`). Nothing reads the local faction.
- **Pensions.** `Pay_Pensions_Pope_College(faction)` runs at each Catholic faction's own turn start (`original/.../mechanics_pope_college.lua:435-437`). A human pays only for their own cardinals, from their own treasury. The AI pays none. With two humans, each pays once a round.
- **Approaches.** Every approach limit is keyed by the acting faction: `COLLEGE_OF_CARDINALS_ENVOY`, `_ENVOY_COUNT`, `_PRESSURE_TURN`, `_INTERCESSION`, `POPE_BRIBE_TRIED`, `POPE_THREAT_TRIED` and `POPE_ASSASSINATION_TRIED`. Two humans each send their own envoy in the same turn. The clicks that make a human's approach come through MP_Send in S-013. This story only proves the state behind them is per faction.
- **Turn processing.** The yearly business runs on the Papal States' own turn start (`:402-432`): deaths, new cardinals, priests raised, the AI's attempts and the Curia's reclaim. That is once per round however many humans there are, so no `MP_Once_Per_Round` guard is needed. It is an AI turn. It issues effect bundles, messages and model draws, and never a kill or a treasury change for a human. Favour already applies bundles at AI turns in MP. Only kills are known to break there (PLAYBOOK K1).
- **Excommunication.** Through S-008's favour file, a realm whose favour falls to 0 has its cardinals plead once per Pope (`COLLEGE_OF_CARDINALS_INTERCESSION[faction]`), and an excommunicated realm loses its own cardinals (`Revoke_Support_Pope_College(faction_name)`). Both run from favour updates, which are model events, and both are keyed by that realm.
- **Saves.** Every College value that affects a later decision is already saved by upstream (`:3160-3282`). The one unsaved global, `CONCLAVE_LAST_CENSUS_TURN`, only gates the test log. No saved key changed, so SP saves load as before.
- **Not in S-012:** the conclave and its get_local_faction() reads (S-014), the panel actions (S-013), the Rome dilemma's installed Pope (S-011), and the Pope naming a pretender (S-016, done: HREF-12 in `notes/mechanics/hre/mechanics_hre_factions.md`). See "Handed on".

## MP design note (S-014): who votes, and when
The conclave runs in MP as in SP, with "the player" read as "each human".
- **The See falls vacant** as in SP. `Pope_Succession` (`src/.../mechanics_pope.lua:307`) opens it in MP too when the favour system is on. Upstream's MP-only `AUTOMATIC_POPE_SELECTION = true` (`original/.../mechanics_pope.lua:67`) is removed, because it no longer decides anything. An older MP save still loads it as `true`, and `Pope_Succession` opens the See in MP either way. The succession still runs once per round, at the first human's turn start (POPE-2). `Open_Sede_Vacante_Pope_College` tells every Catholic human, and no Pope is seated yet.
- **Who votes:** every Catholic human with cardinals that can stand (`Count_Faction_Votes_Pope_College > 0`). Each directs only its own cardinals, as the SP player does. An AI realm's cardinals vote as in SP (their realm's man, a stray choice, or a front-runner they went over to). Humans' cardinals never go over to a front-runner (`Accession_Pope_College`) and never stray, as the SP player's don't.
- **Offers of votes come at each human's own turn start.** In SP the AI realm with the most cardinals offers the player its votes when the See falls vacant (`Offer_Votes_Pope_College`). In MP each Catholic human is considered once per vacancy, at its first own turn start in it (`COLLEGE_VOTE_OFFERED_MP`). That is the opening turn start for the human whose turn opened it. The dilemma is 1212's own `mk_dilemma_college_vote_offer_<n>`, issued to that human in its own turn. Its answer is `DilemmaChoiceMadeEvent`, a model event. A realm already pledged in this vacancy, or offered to another human and not yet answered, is not offered again, so two humans never buy the same votes. The waiting offer, the pledge and its buyer are per human: `COLLEGE_VOTE_OFFER_MP[human]` and `COLLEGE_VOTE_PLEDGE_BUYER[realm]`.
- **Votes come at each human's own turn.** The conclave panel is UI only. Its vote is `Send_Conclave_Vote_Pope_College(candidate)`: `MP_Send("conclave_vote", {vacancy, ballot, candidate})`. `candidate` is a standing man's cardinal id, or `"curia"` for the Curia's candidate. The handler (`Conclave_Vote_MP_Pope_College`) runs on every PC. It takes the vote only during the sender's own turn (`FACTION_TURN`), for this vacancy and the next ballot, from a human with votes, for a cardinal who exists. The vote is stored as `CONCLAVE_MP_VOTES[human]` (saved). A later vote in the same ballot replaces it. A vote names a man rather than a row, so a list that changed between the click and the ballot can't move it to someone else.
- **The conclave panel in MP** (`src/.../mechanics_pope_ui.lua`, UI only):
  - **When it opens:** at the local human's own turn start (`FactionTurnStart_Pope_UI_MP`, `:280`), while the See is vacant, MP_Send is on (`MP_Send_Available`) and that human has votes (`Count_Faction_Votes_Pope_College > 0`, `Can_Vote_Conclave_Pope_UI_MP`, `:362`). The UI listener is registered after the College's, so the panel opens after that turn start's ballot and offers its next ballot. It closes at that human's turn end, so a click can't come outside its turn.
  - **What it shows:** the Curia's man is taken from `CONCLAVE_VACANCY_NAME` (`CONCLAVE_PENDING_NAME` is SP's and stays empty in MP). The rows come from `Peek_Conclave_Candidates_Pope_College()` (`mechanics_pope_college.lua:2348`), a read-only copy of the candidate list: it prunes nothing (`Get_Pruned_Support_Pope_College`, `:952`, says who a cardinal would support after a prune) and draws no tie roll (an undrawn roll counts as 0). The panel runs on one PC only, and `Get_Conclave_Candidates_Pope_College` and `Get_Members_Pope_College` change state.
  - **Confirm** sends `Send_Conclave_Vote_Pope_College` with the ticked row's man, `parties[i].candidate.key`, or `"curia"` for the Curia's row (`Send_Conclave_Vote_MP_Pope_UI`, `:2388`). **Decline** sends nothing, and the human's cardinals vote for its own man, as SP's Decline. In MP the panel never calls `Cast_Conclave_Vote_Pope_UI` or `Resolve_Pending_Conclave_Pope_College`. The panel closes by its own timer (`Pope_Conclave_Close`), on that PC only.
  - The panel's list can differ from the ballot's in order (a tie roll not yet drawn) or by a man the next prune removes. That is harmless: the vote names a man, and a man who doesn't stand at the ballot counts as no vote.
- **The ballot is held at a deterministic point:** a human's turn start, once a round. That is the first human turn start after the last ballot's turn (`CONCLAVE_LAST_BALLOT_TURN`), while no Rome dilemma waits. As in SP, the first ballot comes the turn after the See falls vacant, so every human has a turn to win cardinals, answer the offer and vote. Each ballot uses the votes cast since the last one, then clears them. The ballot is `Hold_Conclave_Pope_College` with every human's vote (`Begin_Conclave_MP_Pope_College`). There the old Pope's kill is queued in `Seat_Pope_Character` (S-007, POPE-6), and so is an elected priest's (PCOL-8). Both come at that human turn start, the moment proven on two PCs.
- **A human who doesn't vote** (no TWASE, the panel not shown, or simply no click) has its cardinals vote for its own candidate, or for the Curia's if it stands none. That is SP's Decline and SP's turn-end fallback, the same on every PC. A vote for a man who no longer stands counts as no vote.
- **Rewards and goodwill are per human.** Every human whose cardinals helped elect another realm's man gets the favour and that realm's goodwill (`Reward_Backing_Winner_Pope_College`). In MP each goodwill is keyed `winner|helper`, and ends at that helper's own turn start (PCOL-9).
- **Without MP_Send** (a PC without TWASE), no panel opens and no vote can be sent, and every human's cardinals vote as above. Offers of votes still come: they are dilemmas.
- **Saves:** `COLLEGE_VOTE_PLEDGE_BUYER`, `COLLEGE_VOTE_OFFER_MP`, `COLLEGE_VOTE_OFFERED_MP` and `CONCLAVE_MP_VOTES` are new saved keys. Older saves load them empty. An MP save never had a vacancy before S-014, and SP never uses these keys.
- **SP is unchanged.** The new tables stay empty in SP. "The player" is still `cm:get_local_faction()` there (`Get_Pledge_Buyer_Pope_College`, `Get_Conclave_Players_Pope_College`). The vote still comes through `Resolve_Pending_Conclave_Pope_College`, and the goodwill is keyed by the winner alone.

## S-014: the conclave in MP
- **Status:** DONE (2026-11-27) | Confidence: MEDIUM
- **Fix (`src/.../mechanics/pope/mechanics_pope.lua`):**
  - `Pope_Succession` opens the See in MP too (`:307`).
  - Upstream's MP-only `AUTOMATIC_POPE_SELECTION = true` is removed (it decided nothing any more).
  - PCOL-6's MP hunk in `Pope_Changeover_Automatic` is gone: in MP the conclave now removes the Curia's candidate when it elects him, as in SP. The automatic changeover runs only with the favour system off, as in SP.
- **Fix (`src/.../mechanics/pope/mechanics_pope_college.lua`):** PCOL-7 (`:384`, `:461-469`, `:2396-2619`, `:2669-2681`, `:2728-3033`, `:3209-3233`), PCOL-8 (`:3011`), PCOL-9 (`:3037-3077`), the saved keys (`:3447-3450`, `:3522-3525`), and the panel's read-only list (`Get_Members_Pope_College(read_only)` `:916`, `Get_Pruned_Support_Pope_College` `:952`, `Get_Conclave_Candidates_Pope_College(read_only)` `:2289`, `Peek_Conclave_Candidates_Pope_College` `:2348`). Without `read_only`, both functions run as upstream's.
- **Fix (`src/.../mechanics/pope/mechanics_pope_ui.lua`):** the conclave panel in MP (design note above): the turn start and turn end listeners in `Add_Pope_UI_MP_Listeners` (`:280-293`), `Can_Vote_Conclave_Pope_UI_MP` and `Conclave_Turn_Start_Pope_UI_MP` (`:362-373`), the panel's clicks first in `OnComponentLClickUp_Pope_UI_MP` (`:376`), the MP branch of `Build_Conclave_Panel_Pope_UI` (`:2184-2211`), `Send_Conclave_Vote_MP_Pope_UI` (`:2388`), and the MP Confirm and Decline in `OnComponentLClickUp_Conclave_Pope_UI` (`:2405-2440`). SP takes none of these branches.
- **Fix (`src/.../common/mk1212_mp_send.lua`):** `MP_SEND_PROTOCOL` 16 (the `conclave_vote` handler).
- **Proof:** `tests/mechanics/pope/conclave_mp_test.lua`, with two machines (host France, client England) on the fake TWASE network, differing in local faction and `pairs` order:
  - AC1: France buys Sicily's votes, and England directs its cardinals to France's priest-cardinal at each of its turns. The ballots deadlock, cardinals go over to the front-runner, and France's man is elected and seated. Logs, draws and the College state are equal on both machines. The old Pope's kill and the priest's kill are queued, at France's turn start. Sicily is paid, and England gets France's goodwill.
  - AC1: one ballot a round, at the first human's turn start, with England's vote of the round before.
  - AC2: nobody votes, and the result is equal on both machines; it is also the result of each human voting for its own man. A vote for a man who no longer stands counts as no vote. Without TWASE on one PC, nothing can be sent and the conclave still resolves alike.
  - The vote message: an older ballot's, another vacancy's, an unknown or missing candidate, not the sender's turn, a human with no cardinals, and no vacancy are all dropped alike on both machines. A valid vote can be changed until the ballot.
  - The conclave panel, our UI file loaded on a fake UI tree on both machines:
    - England ticks France's man in its panel and confirms, on England's PC only, at each of its turns in the vacancy. Both machines record `CONCLAVE_MP_VOTES = {England = card_1}` and elect and seat the same Pope. Log (without the panel's own timer), draws and state equal AC1's run with the vote sent straight through MP_Send. Red with Confirm sending nothing.
    - The panel opens at the local human's own turn start only, on its own PC, while the See is vacant, and closes at its turn end. Decline sends nothing and records no vote. The Curia's row sends `"curia"`.
    - No panel for a human with no cardinals, or without MP_Send on every PC.
    - Opening the panel on one PC, with a dead cardinal still in the College and a tie roll not yet drawn, leaves log, draws and state equal on both machines. The panel lists the men the next synced list gives. Red with the panel built from `Get_Conclave_Candidates_Pope_College` (the prune's bundle change on one PC only).
    - In MP the panel never calls `Cast_Conclave_Vote_Pope_UI` or `Resolve_Pending_Conclave_Pope_College`.
    - An older MP save with upstream's `AUTOMATIC_POPE_SELECTION = true` still opens the See at the Pope's death.
  - Offers of votes: France gets Sicily's at its turn start and England gets Hungary's at its own. Each pays for its own, and at the ballot each realm's cardinals vote for their buyer's man. A refused offer is no pledge, and each human is offered once per vacancy. A late answer to an earlier vacancy's offer pays the realm, as in SP, but pledges nothing, so it can't take another human's pledge for this vacancy.
  - Goodwill: two humans who helped the same winner each have it, and each one's ends at its own turn start (red against upstream's winner-only key).
  - S1: a save between England's vote and the ballot, loaded into fresh machines with the local factions swapped, holds the ballot with that vote, and the rest matches the continuous run in log, draws and state. An MP save from before S-014 loads with nothing pending.
  - AC3: SP with an offer of votes accepted and the player declining to direct his cardinals, and SP with the player refusing an offer and electing another realm's priest (unqueued kill, reward, goodwill ending ten turns later), each equal to the new `original/` in log, draws and College state.
  - Updated: `tests/mechanics/pope/mechanics_pope_test.lua` (POPE-6 and S-007 MP: the kill now comes at the ballot, the round after the death) and `tests/mechanics/pope/mechanics_pope_college_test.lua` (PCOL-5's gate and PCOL-6 replaced by the synced ballot and the conclave removing the Curia's man).
- **Confidence reason:** MEDIUM. The ballot only issues commands already used at human turn starts in MP: queued kills, a spawn, bundles, messages, `treasury_mod` and stance promotions. The vote is an MP_Send message, like the HRE votes, and the offer is a dilemma issued in the human's own turn. The panel is upstream's, opened by our MP listener and checked on a fake UI tree only. Not yet seen in game: a conclave on two PCs, the panel in MP, and a queued kill of a priest (not a faction leader). S-018 covers it.
- **In-game:** not yet tested

## S-012: the College per faction in MP
- **Status:** DONE (2026-11-27) | Confidence: MEDIUM
- **Fix (`src/.../mechanics/pope/mechanics_pope.lua`):**
  - `Add_Pope_College_Listeners()` is registered in SP and MP (`:62`). In SP the order is unchanged (College, then the SP UI). The MP copy of `Init_Regnal_Count_Pope_College()` that S-007 added is gone, because the College's own registration does it (`original/.../mechanics_pope_college.lua:388-390`).
  - PCOL-6: in MP, `Pope_Changeover_Automatic` takes the Curia's candidate out of the College (`:317`).
- **Fix (`src/.../mechanics/pope/mechanics_pope_college.lua`):** PCOL-3 (sorted loops) and PCOL-5 (the conclave gate).
- **Proof:** `tests/mechanics/pope/mechanics_pope_college_test.lua`:
  - AC1: two Catholic humans with cardinals over 11 turns, on two machines that differ in local faction and `pairs` order. The College runs pensions, coerced men, deaths, proteges, priests, appointments, AI approaches and a succession. Logs, draws and the whole College state are equal.
  - AC2: a save after turn 5, loaded into a fresh Lua state with another local faction and another `pairs` order. The College state is restored for every human, and turns 6-12 match the continuous run in log, draws and state.
  - AC3: SP over 11 turns, including a Pope's death and the conclave, equals the new `original/` log for log, draw for draw and state for state.
  - M1: the yearly business runs once per round with one human or two. Each human pays their own pensions (450 each) at their own turn start, whoever the local faction is. Both envoys go out in the same turn, one each.
  - S1: an MP save from before S-007 (no College) or from S-007 (unseeded College) seeds the College of 1212 once at load, the same on both machines.
  - With S-008: S-008's cardinals' plea was inert in MP until now (no cardinals). Now a human's three cardinals plead once against excommunication by low favour; the next fall excommunicates, and the other two go back to the Curia. Only that human's cardinals are touched, and logs, draws and state are equal on two machines with different local factions and `pairs` order. Red against upstream's College (the plea prunes in `pairs` order, PCOL-3).
  - PCOL-5 and PCOL-6: their own tests.
  - `tests/mechanics/pope/mechanics_pope_test.lua`: the MP registration now includes the College, and the S-007 succession round counts only the new-Pope messages (the College adds its own).
- **Harness:** the mock's `character_details` gain `type`, `forename` and the cqi lookup (priests). `m.rng_state()` gives the model RNG's position, so a reloaded machine resumes it (`seed = m.rng_state()`), as the engine does from the save.
- **Confidence reason:** the College only issues commands already used in MP: effect bundles, messages, `treasury_mod`, and model draws at human and Papal States turn starts. No kill, no timer, no UI event. MEDIUM until a rig session shows a year of the College identical on two PCs (S-018): pensions charged, a cardinal raised, an AI approach.
- **In-game:** not yet tested

## Findings

### PCOL-3 HIGH (O1, R2) — `pairs()` order decides draws and state in the College's turn processing
- **Status:** FIXED (2026-11-27) | Confidence: HIGH
- **Fix:** `Sorted_Keys_Pope_College(tab)` (`src/.../mechanics_pope_college.lua:547`) returns a table's keys in a fixed order: cardinal ids (`card_N`) by number, other keys as strings. The loops that draw or change state go over it:
  - `Take_Protege` (`:789`), `Prune` (`:865`, `:883`), `Retire_Curia_Cardinal` (`:1135`), `Coerced_Cardinals_Leave` (`:1646`), `Revoke_Support` (`:1853`) and `Expire_Goodwill` (`:2841`).
  - Loops that only count, collect a set or pick a unique match keep `pairs`: `Count_*`, `Is_Title_Free`, `Elevate_Priests`' count, `Get_Best_Priest`, `Curia_Influence`'s set, `Get_Curia_Candidate` and `Init_Regnal_Count`. `Get_Members_Pope_College` already sorts with a full tie-break.
- **Where (original):**
  - `Prune_Pope_College` (`:838-866`): two cardinals of human realms dying on the same turn each draw for a protege (`Note_Protege_Pope_College`, `:759`), in `pairs` order. Each removal and release also re-tiers a Friends bundle.
  - `Take_Protege_Pope_College` (`:767`): with proteges waiting for two humans, `pairs` decides whose man takes the seat.
  - `Coerced_Cardinals_Leave_Pope_College` (`:1616-1619`): one draw per coerced cardinal, for his years.
  - `Retire_Curia_Cardinal_Pope_College` (`:1107`): a tie on `appointed` goes to whichever `pairs` visits first.
  - `Revoke_Support_Pope_College` (`:1821`) and `Expire_Goodwill_Pope_College` (`:2807`): commands in `pairs` order.
- **Why it desyncs:** the load callback rebuilds `COLLEGE_OF_CARDINALS` in a new insertion order (`:3218`). A reloaded or rejoined machine can then visit the cardinals in another order, giving draws to other men and seating another realm's protege.
- **Proof:**
  - AC1 is red against upstream's file with the listeners on: entry 156, France's turn-5 deaths in another order.
  - AC2 is red against it too: entry 53 after the load.
  - Both are green with the fix.
- **SP difference (deliberate):** where one loop handles several cardinals on the same turn, they now go by id rather than by `pairs` order. The set of outcomes is the same, but which draw falls to whom can differ from upstream. The AC3 SP scenario has no such turn and equals `original/` exactly.

### PCOL-4 MEDIUM (M1, gate) — The College's listeners were SP-only
- **Status:** FIXED (2026-11-27) | Confidence: MEDIUM
- **Where:** `original/.../mechanics/pope/mechanics_pope.lua:58-60` registers `Add_Pope_College_Listeners` in SP only.
- **What it meant in MP:**
  - The College was required (S-007) but never seeded.
  - No pensions, appointments or approaches ran.
  - Its save callbacks still saved an empty, unseeded College.
- **Fix:** registered in MP too (S-012 above). The once-per-round and per-faction checks are in the design note and the M1 tests.

### PCOL-5 HIGH (L1, latent) — The conclave reads the local faction
- **Status:** SUPERSEDED (2026-11-27) by PCOL-7: the MP gate stays as the head of the SP branch, and MP has its own synced ballot | Confidence: HIGH
- **Before S-014:** FIXED for S-012's scope (2026-11-27), gated in MP | Confidence: HIGH
- **Where:** `Begin_Conclave_Pope_College` (`:2402`), `Hold_Conclave_Pope_College` (`:2498`), `Accession_Pope_College` (`:2952`), `Is_Pledged_Pope_College` (`:2448`) and `Offer_Votes_Pope_College` (`:2320`, already returns early in MP at `:2316`). Each takes `cm:get_local_faction()` as "the player" for votes, pledges and draws.
- **Reachable in MP?** No. `Pope_Succession` takes the automatic changeover in MP (`src/.../mechanics_pope.lua`), so no vacancy opens. But the College's human turn start would begin a ballot for any vacancy (`:448`). That would mean a different branch and different draws on each PC.
- **Fix:** `cm:is_multiplayer() == false` heads that branch (`src/.../mechanics_pope_college.lua:448`). SP is unchanged. S-014 replaces this gate with a synced conclave.
- **Proof:** "S-012 MP: a vacant See starts no ballot from the local faction": red without the gate, green with it.

### PCOL-6 MEDIUM (M1) — Under the automatic succession, the Curia's candidate stayed in the College as Pope
- **Status:** RETIRED (2026-11-27, S-014). MP now elects through the conclave, which removes him as in SP (`:2939-2941`). The MP hunk in `Pope_Changeover_Automatic` is gone, so the automatic changeover (favour system off) leaves the College alone in MP as in SP. Proof: "S-014 MP: the Curia's candidate leaves the College when the conclave elects him, as in SP".
- **Before S-014:** FIXED (2026-11-27) | Confidence: HIGH
- **Where:** In SP, a conclave that elects the Curia's candidate removes him from the College (`original/.../mechanics_pope_college.lua:2732-2734`). MP has no conclave. There, `Pope_Changeover_Automatic` seats him, and he kept his seat: Cencio Savelli sat as cardinal and Pope until 1227.
- **Fix:** in MP, `Pope_Changeover_Automatic` removes the cardinal `Get_Curia_Candidate_Pope_College(CURRENT_POPE, name)` names (`src/.../mechanics_pope.lua:317`). SP is unchanged: there the automatic changeover runs only with the favour system off, and upstream leaves the College alone then.
- **Proof:** "S-012 MP: the Curia's candidate leaves the College when the succession seats him" (red before, green after).
- **Limit:** an MP save seeded after a Pope from the roster already reigns (see the old-save test) still lists him until his historical death. Upstream's SP saves from before the roster do the same.

## S-013: the panel's actions through MP_Send
- **Status:** DONE in tests (2026-11-28) | Confidence: MEDIUM (not yet seen on the rig; S-018)
- **Handlers (`src/.../mechanics/pope/mechanics_pope_college.lua:2213-2273`, registered at `:381-384` in MP):** `college_approach` (gifts, pressure or Force Him Out on a cardinal), `college_pope` (bribe or threaten the Pope), `college_assassinate` and `college_crusade`. Each runs on every PC, for the sender, only on the sender's own turn (`FACTION_TURN`), and through the SP functions (`Approach_Cardinal_Pope_College`, `Approach_Pope_Pope_College`, `Assassinate_Pope_Pope_College`, `Request_Crusade_Pope_College`), which check the action again. The Pope's messages carry `CURRENT_POPE`, so one sent for an earlier Pope is dropped. An unknown kind or cardinal is dropped too. `MP_SEND_PROTOCOL` 16.
- **Pensions:** 1212 25.11.26's panel has no pension button. Pensions are charged at each realm's own turn start (S-012), and a won cardinal's pension starts with the gifts or pressure that won him, so there is no separate pension message.
- **Assassination (K1):** a successful attempt sets `POPE_ASSASSINATION_SUCCESSION` (`:254`, saved) instead of calling `Pope_Succession` inside the message, because the succession kills the Pope. The See counts as vacant meanwhile (`Is_Sede_Vacante_Pope_College`). The next human turn start runs the succession once, with the queued kill (`Pope_Succession_After_Assassination_Pope`, `src/.../mechanics/pope/mechanics_pope.lua:288`); that turn start's own schedule waits. SP is unchanged: the succession runs at once.
- **Call a Crusade:** `Request_Crusade_Pope_College` calls `Begin_Crusade(region, owner, requester)` in the handler. In MP that completes the start at once, the same model point on every PC (S-009's design note: "or the synced handler that asks for it"); the requester is on it from the start and the other humans get the join dilemma at their own turn start.
- **Proof:** `tests/mechanics/pope/college_mp_send_test.lua` (13 tests): every action from the host and from the client gives equal logs, draws, saves and College state on both machines; each human's panel shows their own cardinals and options; Call a Crusade starts the crusade on both machines; stale, foreign-turn and invalid messages drop alike; the pending succession comes once, also after a save and load; with the path off, or a crusade confirmed once the turn has passed, nothing is sent; SP equals `original/`.

### PCOL-7 HIGH (L1, M1, U1) — The conclave is for one player: the local faction votes, buys votes and is spared accession
- **Status:** FIXED (2026-11-27, S-014) | Confidence: MEDIUM
- **Where (original):**
  - `Begin_Conclave_Pope_College` (`:2402`) takes the local faction as the voter.
  - `Hold_Conclave_Pope_College` (`:2498`) applies its choice and its pledges, and rewards it.
  - `Accession_Pope_College` (`:2952`) spares its cardinals.
  - `Is_Pledged_Pope_College` (`:2448`) is keyed by it.
  - `Offer_Votes_Pope_College` (`:2320`) offers to it, once per vacancy.
  - The answer and the offer are one global for "the player" (`COLLEGE_VOTE_OFFER`, `:255`).
  - The vote itself is a click (`Cast_Conclave_Vote_Pope_UI`, `original/.../mechanics_pope_ui.lua:2161`, U1).
- **Why it desyncs:** each PC would hold the ballot with its own human's choice and pledges, draw accession for the other human's cardinals, and offer votes to its own human only.
- **Fix:** the design note above. `Get_Conclave_Players_Pope_College` gives the humans: in MP every human with its vote, in SP the local faction with its choice. `Hold_Conclave_Pope_College` and `Accession_Pope_College` treat each of them as SP treats the player. `Get_Pledge_Buyer_Pope_College` gives the pledge's buyer: in MP the saved buyer, in SP the local faction. `Offer_Votes_Pope_College(faction)` and `Answer_Vote_Offer_MP_Pope_College` run per human. The vote comes through MP_Send (`conclave_vote`), sent by the conclave panel's Confirm (`Send_Conclave_Vote_MP_Pope_UI`) and never cast locally, and the ballot is held at the first human turn start of the round.
- **Proof:** `tests/mechanics/pope/conclave_mp_test.lua` (S-014 above). Red before the fix: no vacancy in MP, no vote path, no per-human offers.

### PCOL-8 HIGH (K1) — An elected priest is killed unqueued
- **Status:** FIXED (2026-11-27, S-014) | Confidence: MEDIUM
- **Where:** `Hold_Conclave_Pope_College`, `original/.../mechanics_pope_college.lua:2768`. When a realm's priest-cardinal is elected, the priest is killed (`kill_character(..., false, false)`) as he "leaves his realm for Rome".
- **Fix:** in MP the kill goes through the command queue (third argument `cm:is_multiplayer()`, `src/...:2975`). The ballot runs at a human turn start, the moment queued kills passed on two PCs. Nothing reads the priest again after the kill. SP is unchanged.
- **Proof:** AC1 above: `kill_character character_cqi:501,false,true` at France's turn start, on both machines. SP-B: `false` as in `original/`.
- **Confidence reason:** MEDIUM. Only a faction leader's queued kill has been seen on two PCs, not an agent's.

### PCOL-9 MEDIUM (M1) — Goodwill from backing the winner is keyed by the winner only
- **Status:** FIXED (2026-11-27, S-014) | Confidence: HIGH
- **Where:** `COLLEGE_GOODWILL[winner]` (`original/.../mechanics_pope_college.lua:2798`). `Expire_Goodwill_Pope_College(faction)` (`:2804`) ends it at the first human's turn start, and clears the stance between the winner and *that* human.
- **What it meant in MP:** with two helpers, the second's end turn overwrote the first's, and whichever human's turn came first cleared only its own stance. The other human's promoted stance was never cleared. With one helper, the other human's turn start could take the entry and clear the wrong pair.
- **Fix:** in MP the key is `winner|helper`. Expire takes only its own faction's entries. SP keeps the winner-only key, and its entries are read as before (`src/...:3001-3041`).
- **Proof:** "S-014 MP: two humans who helped elect the same realm's man each have its goodwill, and each one's ends at its own turn start" (red against upstream's key).

### PCOL-10 HIGH (U1, R1) — The tie draws could be made by a UI call, on one PC (see PUI-8)
- **Where:** `Get_Tie_Roll_Pope_College` (`mechanics_pope_college.lua:2355`) draws `cm:random_number(1000)` the first time a realm is compared on a tie; `Get_Conclave_Candidates_Pope_College` (`:2368`) and `Get_Members_Pope_College` (`:922`) run it and prune unless `read_only`.
- **Status:** FIXED (2026-11-28) | Confidence: MEDIUM
- **Fix:** the draws are made only on synced paths. `Get_Conclave_Candidates_Pope_College(read_only, roll_ties)` has a second argument that makes a read-only list draw its ties (`Roll_Conclave_Ties_Pope_College`), called from `FactionTurnStart_Pope_College` at each human's turn start while the See is vacant in MP. The ballot (`Hold_Conclave_Pope_College`), `Offer_Votes_Pope_College` and the other synced callers are unchanged, and SP is untouched.
- **Proof:** `tests/mechanics/pope/conclave_mp_test.lua` "A1 MP" tests (PUI-8).
- **In-game:** not yet tested.

## Handed on
- **The conclave's result in MP:** the panel offers the vote only. The ballot's result panel isn't shown in MP: every Catholic human gets the "new Pope" message, and a deadlocked ballot shows nothing but the next ballot's panel.
- **S-013 (College panel in MP):** `Populate_College_Panel_Pope_UI` (`src/.../mechanics_pope_ui.lua:1641`) calls `Get_Conclave_Candidates_Pope_College`, which prunes and can draw a tie roll. In MP it must use the read-only `Peek_Conclave_Candidates_Pope_College()`, as the conclave panel does.
- **S-013 (panel actions):** the MP_Send handlers for bribe, threat, unseat, pension, assassination and Call a Crusade. `POPE_CRUSADE_REQUESTED` (`:121`) is one value for every realm, which upstream gives "once per Pope". Only the realm the Pope backs can ask, so with two humans the first request also uses the second's, as in SP when the backing passes on.
- **Debug only:** `CONCLAVE_DEBUG` reads the local faction (`Debug_Keeps_Cardinal_Pope_College`, `:3131`, and the `Debug_*` functions). It is `false` in 1212's release and in ours. Never turn it on in MP.

## Superseded (1212 before 25.11.26)
PCOL-1 (`pairs` in the old election) and PCOL-2 (the UI-driven election) were found in the old, unfinished College. It was never loaded, and 1212 25.11.26 replaced it wholesale. Its findings and "other bugs" no longer apply. The new file's election is the conclave above.

## Dependencies
- `mechanics_pope.lua`: `PAPAL_STATES_KEY`, `CURRENT_POPE`, `Set_Papal_Controller`, `Pope_Changeover`, `Pope_Succession`, `Pope_Turns_Per_Year`, `Get_Roman_Candidate_Pope` and `Pope_Button_Check` (UI only).
- `mechanics_pope_favour.lua`: `FACTION_POPE_FAVOUR`, `FACTION_EXCOMMUNICATED`, `PAPAL_FAVOUR_SYSTEM_ACTIVE`, `Subtract_Pope_Favour`, `Add_Pope_Favour`, `Update_Pope_Favour`, `Force_Excommunication` and `Rome_Dilemma_Pending_Pope`. Our `src/` copy has them all (since S-008 it is upstream's file with our MP layer). The favour file calls back into the College:
  - In SP and MP: `Intercede_Pope_College` (the cardinals' plea, `src/.../mechanics_pope_favour.lua:1448`), `Revoke_Support_Pope_College` (`:1457`, `:1514`), and the sede-vacante calls (`Is_Sede_Vacante`, `End_Sede_Vacante`, `Suspend_Ballot`).
  - In SP and MP since S-015: the priests' cardinal reward (`src/.../mechanics_pope_favour.lua:544-550`, at a human realm's turn start; PFAV-8).
  - In SP and MP since S-011: `Install_Pope_Pope_College` (the Rome hand-over's "install", in MP at a human turn start or in the militia's `create_force` callback; `notes/mechanics/pope/mechanics_pope_favour.md`, S-011).
- `mechanics_pope_ui.lua`: `Open_Conclave_Panel_Pope_UI` and `Remove_Conclave_Panel_Pope_UI` (conclave; upstream's own since S-010, opened in MP too since S-014). The MP panel calls back `Peek_Conclave_Candidates_Pope_College`, `Get_Curia_Candidate_Pope_College`, `Count_Faction_Votes_Pope_College`, `Count_Pledged_Votes_Pope_College` and `Send_Conclave_Vote_Pope_College`.
- `common/mk1212_common.lua`: `SaveKeyPairTable(s)`, `LoadKeyPairTable*`, `FactionIsAlive`, `GetTurnFromYear` and `HasValue`.
