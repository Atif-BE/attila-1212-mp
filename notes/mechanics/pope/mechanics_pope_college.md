# mechanics/pope/mechanics_pope_college.lua
**MP status:** ENABLED in SP and MP since S-012 (2026-11-27). `src/` is 1212 25.11.26's file with the PCOL-3 and PCOL-5 hunks. `Add_Pope_College_Listeners` is registered in both branches of `Add_Pope_Listeners` (`src/.../mechanics/pope/mechanics_pope.lua:62`). In MP the College keeps every realm's cardinals, pensions and approaches. The conclave stays SP-only until S-014. Since S-013 the panel's actions reach the College in MP through MP_Send (below). Rome's installed Pope is S-011.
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
- **Status:** FIXED for S-012's scope (2026-11-27), gated in MP; the conclave in MP is S-014 | Confidence: HIGH
- **Where:** `Begin_Conclave_Pope_College` (`:2402`), `Hold_Conclave_Pope_College` (`:2498`), `Accession_Pope_College` (`:2952`), `Is_Pledged_Pope_College` (`:2448`) and `Offer_Votes_Pope_College` (`:2320`, already returns early in MP at `:2316`). Each takes `cm:get_local_faction()` as "the player" for votes, pledges and draws.
- **Reachable in MP?** No. `Pope_Succession` takes the automatic changeover in MP (`src/.../mechanics_pope.lua`), so no vacancy opens. But the College's human turn start would begin a ballot for any vacancy (`:448`). That would mean a different branch and different draws on each PC.
- **Fix:** `cm:is_multiplayer() == false` heads that branch (`src/.../mechanics_pope_college.lua:448`). SP is unchanged. S-014 replaces this gate with a synced conclave.
- **Proof:** "S-012 MP: a vacant See starts no ballot from the local faction": red without the gate, green with it.

### PCOL-6 MEDIUM (M1) — Under the automatic succession, the Curia's candidate stayed in the College as Pope
- **Status:** FIXED (2026-11-27) | Confidence: HIGH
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

## Handed on
- **S-014 (conclave):**
  - The PCOL-5 gate.
  - The unqueued kill of an elected priest (`:2768`, K1).
  - `COLLEGE_GOODWILL`, keyed by the winning realm only (`:254`). With two humans, one human's goodwill would expire at the other's turn start and clear the wrong pair (`Expire_Goodwill_Pope_College`, `:2804`, M1). Only `Reward_Backing_Winner_Pope_College` (`:2787`) sets it, from the conclave, so it stays empty in MP until then.
  - `COLLEGE_VOTE_OFFER`, one offer for "the player" (`:255`).
- **S-013 (panel actions, done above):** the MP_Send handlers for bribe, threat, unseat, assassination and Call a Crusade. `POPE_CRUSADE_REQUESTED` (`:121`) is one value for every realm, which upstream gives "once per Pope". Only the realm the Pope backs can ask, so with two humans the first request also uses the second's, as in SP when the backing passes on.
- **Debug only:** `CONCLAVE_DEBUG` reads the local faction (`Debug_Keeps_Cardinal_Pope_College`, `:3131`, and the `Debug_*` functions). It is `false` in 1212's release and in ours. Never turn it on in MP.

## Superseded (1212 before 25.11.26)
PCOL-1 (`pairs` in the old election) and PCOL-2 (the UI-driven election) were found in the old, unfinished College. It was never loaded, and 1212 25.11.26 replaced it wholesale. Its findings and "other bugs" no longer apply. The new file's election is the conclave above.

## Dependencies
- `mechanics_pope.lua`: `PAPAL_STATES_KEY`, `CURRENT_POPE`, `Set_Papal_Controller`, `Pope_Changeover`, `Pope_Succession`, `Pope_Turns_Per_Year`, `Get_Roman_Candidate_Pope` and `Pope_Button_Check` (UI only).
- `mechanics_pope_favour.lua`: `FACTION_POPE_FAVOUR`, `FACTION_EXCOMMUNICATED`, `PAPAL_FAVOUR_SYSTEM_ACTIVE`, `Subtract_Pope_Favour`, `Add_Pope_Favour`, `Update_Pope_Favour`, `Force_Excommunication` and `Rome_Dilemma_Pending_Pope`. Our `src/` copy has them all (since S-008 it is upstream's file with our MP layer). The favour file calls back into the College:
  - In SP and MP: `Intercede_Pope_College` (the cardinals' plea, `src/.../mechanics_pope_favour.lua:1448`), `Revoke_Support_Pope_College` (`:1457`, `:1514`), and the sede-vacante calls (`Is_Sede_Vacante`, `End_Sede_Vacante`, `Suspend_Ballot`).
  - In SP and MP since S-015: the priests' cardinal reward (`src/.../mechanics_pope_favour.lua:544-550`, at a human realm's turn start; PFAV-8).
  - In SP and MP since S-011: `Install_Pope_Pope_College` (the Rome hand-over's "install", in MP at a human turn start or in the militia's `create_force` callback; `notes/mechanics/pope/mechanics_pope_favour.md`, S-011).
- `mechanics_pope_ui.lua`: `Open_Conclave_Panel_Pope_UI` and `Remove_Conclave_Panel_Pope_UI` (conclave, SP; upstream's own since S-010).
- `common/mk1212_common.lua`: `SaveKeyPairTable(s)`, `LoadKeyPairTable*`, `FactionIsAlive`, `GetTurnFromYear` and `HasValue`.
