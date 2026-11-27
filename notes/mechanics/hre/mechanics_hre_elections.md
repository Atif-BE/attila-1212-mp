# mechanics/hre/mechanics_hre_elections.lua
**MP status:** DISABLED — `mkHRE:Add_Election_Listeners()` is only called from `Add_HRE_Listeners()` (`mechanics/hre/mechanics_hre.lua:30`), which is SP-only (`mechanics/main.lua:28-34`). Save/load callbacks (`:682-694`) run in MP and save empty tables.
**Purpose:** Picks the prince-electors, runs AI votes, counts votes, and calls `Replace_Emperor` for the winner.

## Findings

### HREL-1 HIGH — Elector list seeded with `cm:get_local_faction()`
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (the list no longer reads anything per machine)
- **Fix:** In MP every human member is added, in `mkHRE.factions` order, and is never trimmed. SP still adds the local faction.
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_test.lua`, determinism and the SP baseline against `original/`. In-game: not yet (HRE is still off in MP).
- **Rebase on 1212 25.11.26 (S-005, 2026-11-27): upstream's code now.** 1212 took this fix in its own form: `Get_Human_Members_HRE_Elections` (every living human member, in `mkHRE.factions` order, SP and MP alike) seeds `Add_New_Electors_HRE_Elections`, and a turn start also re-seats a human member without a seat (`Human_Member_Without_Seat_HRE_Elections`). Reform 1's `BuildPrinceElectors` puts the humans first too, so a human who isn't a historical elector keeps a seat (before, only the later fill-up could give one, and only when fewer than 7 were left). Our own MP loop is dropped. Proof: "S-005: a human member who isn't a historical elector keeps a seat ..." (failed before the rebase), plus the three HREL-1 tests, unchanged. Confidence HIGH: the list reads only `is_human()` and saved state.
- Where: `original/campaigns/main_attila/mechanics/hre/mechanics_hre_elections.lua:405-408`, and the weakest-elector trim that skips "the player" at `:418`.
- What: `Add_New_Electors_HRE_Elections` adds the local faction to `elector_factions` if it is an HRE member, and never removes it when trimming.
- Why it desyncs: host is `mk_fact_bavaria`, client is `mk_fact_saxony`, and both are HRE members. The host's elector list contains Bavaria and the client's contains Saxony, so the 7th elector slot differs. Vote counts, `Process_Election_Result` and `Replace_Emperor` then diverge, including effect bundles, wars and a region transfer.
- Fix direction: add every human HRE member (or none) using a deterministic rule that does not depend on the local machine.

### HREL-2 HIGH — `cm:random_number` decides AI votes
- Where: `:556` (neutral faction picks one of three options), `:576` (a random HRE member).
- What: the result picks the winner of the next election.
- Why it desyncs: the same UNVERIFIED RNG question as HREF-3. Also, how many times this runs depends on how often `Refresh_HRE_Elections` runs (`:371-401`). That is called from `Set_Faction_State`, `Remove_From_Empire`, and the UI vote handlers. So even with a synced RNG, a UI-only call (HREU-1) shifts the RNG sequence on one machine.
- Fix direction: use a synced RNG, and make sure votes are recalculated only from model events.

### HREL-3 HIGH — Human votes only enter through UI clicks
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (as HREU-1)
- **Fix:** In MP the panel's vote, back-candidate, decree and reform clicks change nothing, and their tooltips say the player will be asked at turn start. The dilemmas that replace them are slice C of `MP_PLAN.md`; until then a human has no say here.
- **Proof:** `tests/mechanics/hre/mechanics_hre_enable_test.lua`. In-game: not yet.
- Where: `Refresh_HRE_Elections` skips human factions (`:388, :396`). Human votes are written only by `Cast_Vote_For_Faction` and `Cast_Vote_For_Factions_Candidate_HRE` (`:617-664`), which are called from `ComponentLClickUp` (`mechanics_hre_ui.lua:221, :228`).
- Why it desyncs: the clicking machine stores the vote in `elector_votes` and other machines do not. The next `Process_Election_Result_HRE_Elections` (`:135-267`) counts different totals, so a different emperor is chosen. See HREU-1.
- Fix direction: send votes through a synced UI event (`UITriggerScriptEvent`-style) and change `elector_votes` only inside its handler.
- **Rebase on 1212 25.11.26 (S-005, 2026-11-27):** before, a human's vote cast through `MP_Send` (HREU-4) was overwritten at that human's next turn start, because `FactionTurnStart_HRE_Elections` ran `Check_Faction_Votes_HRE_Elections` for every voter. It did so on every machine, so it didn't desync, but the player's choice was lost. Upstream's `ai_voter` (`original/.../mechanics_hre_elections.lua:70`) now skips a human who already has a vote, in SP and MP. Proof: `tests/mechanics/hre/mechanics_hre_mp_send_test.lua`, "S-005: a human's vote cast through MP_Send isn't overwritten ...", before and after reform 1 (failed before the rebase). Confidence HIGH.

### HREL-4 MEDIUM — `election_in_progress` guard is not saved
- Where: `:137-143, :254, :260`.
- What: a re-entrancy flag kept in Lua and never saved. If an error escapes between setting and clearing it, elections stop until a reload clears it, and only on the machines that reload.
- Fix direction: save it or remove it. It is only needed because of the recursion from `Replace_Emperor` back into elections.

### HREL-5 LOW — Calls a function that does not exist
- **Status:** FIXED (2026-11-04, user's go-ahead) | Confidence: HIGH
- **Fix:** the call uses the plural `Find_Strongest_Factions_HRE_Elections({"loyal","puppet"})` and takes its first entry, falling back to the voter as before (`src/.../mechanics_hre_elections.lua`, `Check_Faction_Votes_HRE_Elections`).
- **SP change, deliberate (bug fix):** a loyal or puppet AI elector now votes for the strongest loyalist while the emperor is dead. Before, the error ended `Refresh_HRE_Elections` there, which is also why HREF-8's election never ran.
- **Proof:** `tests/mechanics/hre/mechanics_hre_enable_test.lua`, "HREL-5: a loyal elector votes ...", and the HREF-8 tests.
- **Rebase (S-005, 2026-11-27):** 1212 25.11.26 still calls the singular name, now at `original/.../mechanics_hre_elections.lua:582`. Re-applied there.
- **Confidence reason:** a plain missing function; the helper is model state only (regions, allies, treasury, armies) and draws no random numbers.
- **In-game:** not yet tested.
- Where: `:550` calls `self:Find_Strongest_Faction_HRE_Elections` (singular). Only `Find_Strongest_Factions_HRE_Elections` (plural) exists (`:297`).
- What: a loyal or puppet elector voting while the emperor is dead throws. The outer `pcall` in the wrapper (`:29`) catches it. It fails the same way on every machine, so it is not an MP issue on its own.

## Notes on iteration order (checked; no finding)
- `pairs(self.faction_states)` (`:306`) only builds a list used for membership tests, so order does not matter.
- `pairs(self.elector_votes)` (`:372`, deleting while iterating, which Lua allows; `:608`, counting): the result does not depend on order.
- `table.sort` (`:357`): same algorithm and same input on every machine, so ties resolve the same way.

## Dependencies
- `Get_Vassal_Overlord` (`common/mk1212_vassal_tracking.lua:262`), `FACTIONS_TO_FACTIONS_VASSALIZED`, `FactionIsAlive`, `mkHRE:Replace_Emperor` (factions file), `FACTIONS_DFN_LEVEL`.
