# mk1212_mp_testtrigger.lua (new, test-trigger pack `src-testtrigger/`)

Forces what is still unseen in game early in a throwaway 8-turn test campaign. Unlike the tracer, this **changes** the game: every player in an MP test must have the same version installed, or none. Never give it to ordinary players. The order and what each player does: `notes/TEST_CAMPAIGN.md`.

Each scenario runs once per campaign, at the first human turn start of its turn. The pack's listener is registered before 1212's (`scripting.lua` requires it right after the tracer), so a scenario runs before 1212's own turn-start code for that faction. With the tracer installed, each writes `A scenario <name> ...` lines; the game's own effects show as the tracer's usual `C`/`E` lines.

**Safety:** everything only runs in a campaign that had this pack from its first turn (saved flag `MK1212_TESTTRIGGER_ACTIVE`, set on turn 1). Added to an existing campaign by mistake, the pack does nothing.

## Since 2026-11-03: the HRE campaign (slice D of `mechanics/hre/MP_PLAN.md`)

The user replaced the earlier scenarios: their results are recorded (`TEST_CAMPAIGN.md` session log) or they need ordinary play. Two of them never passed: **STOP-1** (the scenario failed to set up, `STATUS.md`) and **PUI-2** (crusader recruitment, a player step with no recorded result). Their earlier code is in git history (`git log -- src-testtrigger`).

The campaign is co-op, **host the HRE** (emperor from turn 1, Sicily its pretender), **client Bohemia** (a member and historical elector), TWASE on both PCs.

- **Every human turn start, `hre_state`** (read only): emperor, pretender, reform, authority, decree, the number of reform votes, members and electors, each human member's election vote, Frankfurt's owner, `destroyed`. Both PCs' lines must match.
- **Turn 2, `hre_reform_ready` (HREU-4 votes and pass):** every living AI member that isn't the emperor is set `puppet` with 1212's `Set_Faction_State`, and authority goes to 100. Puppets count for reforms (`Calculate_Reform_Votes`). 1212's `State_Check` leaves a puppet alone unless it is at war with the emperor or hostile (stance ≤ -3). Most AI members start discontent, so without this the reform could not reach half the votes. Authority isn't lost at the emperor's turn start: `Calculate_Imperial_Authority` adds and caps at 100.
- **Turn 3, `hre_decree_ready` (HREU-4 decree):** authority goes to 100 again. The reform on turn 2 spent it all.
- **Turn 4, `hre_election` (forced election, Frankfurt):** the first human member that isn't the emperor (Bohemia) is made to win:
  - 1212's `Refresh_HRE_Elections` runs, then every AI vote goes to Bohemia, then 1212's `Process_Election_Result_HRE_Elections`.
  - The human votes stand as cast.
  - That code runs `Replace_Emperor`, which vanquishes Sicily and queues Frankfurt's transfer. The pretender key and cooldown are cleared, and the peace is made between the *new* emperor and Sicily, because the key changed first (1212's order).
  - 1212's `FactionTurnStart_HRE_Factions` runs right after the pack in the same turn start and resolves the transfer there (`Resolve_Pending`, HREF-2). So Frankfurt moves at that same first human turn start.
  - Also from 1212, the same on every PC: `HRE_Event_Reset_Timer`'s reversed bounds raise a `script_error` and set the timer to 0, so the new emperor gets an event at its next turn start. `Deactivate_Decree` removes the member bundle from the old emperor, so the old emperor keeps its decree bundle.
- **Turn 5, `hre_new_emperor_decree_ready`:** authority 100 for the new emperor. `Replace_Emperor` reset it to 40.
- **Turn 6, `hre_pretender`:** the pretender cooldown goes to 0, and `emperor_mission_active` goes to false (with `emperor_mission_win_turn` 0, as `Pretender_End_Mission` does). 1212 only resets it in `Pretender_End_Mission`, so without this the new emperor would never get "Survive the pretender". Then 1212's `Assign_New_Pretender(true)` runs, as an excommunicated human emperor's turn start would. The strongest non-member Catholic AI that isn't allied to the emperor is named: a message, war on the emperor, and no peace. Skipped if there still is a pretender.
- **Turn 7, `hre_last_reform_ready` (HRER-6):** `current_reform` goes to 8 (reforms 2-7 are skipped, with no bundles or peace), the AI members are made puppets again, and authority goes to 100. The emperor can then pass reform 9.

The listener and the state line run under `pcall`. The pack's listener comes before 1212's, so an error in it would otherwise skip 1212's turn-start code for that faction. Every scenario skips with a `no_hre` note if the empire is destroyed or past reform 9. The election skips with `no_human_member_but_the_emperor` if there is no such member.

**Proof:** `tests/testtrigger_test.lua`, 14 tests, on top of 1212's real HRE scripts loaded after the pack. Each turn's precondition is checked by calling the MP handler that turn's click reaches: `HRE_MP_Vote`, `HRE_MP_Back` and `HRE_MP_Reform_Vote` on turn 2 and turn 5, `HRE_MP_Reform` on turns 2 and 7, `HRE_MP_Decree` on turns 3 and 5. Also checked:
  - the election after reform 1
  - Frankfurt at the host's own turn start
  - the vanquish peace between the new emperor and Sicily
  - the new pretender and the new emperor's mission

  Turn order in the tests is host first only. The reviewer's probe found client-first clean too. A full run of turns 1-8 gives the same log, draws and HRE state with either local faction. Each forced value was removed once to check that a test catches it.
