# mechanics/hre/mechanics_hre_reforms.lua
**MP status:** DISABLED — `mkHRE:Add_Reform_Listeners()` is only called from `Add_HRE_Listeners()` (`mechanics/hre/mechanics_hre.lua:32`), which is SP-only (`mechanics/main.lua:28-34`). Save/load callbacks (`:296-308`) run in MP. `mkHRE.current_reform` stays 0, which `mechanics_buffer_states.lua:171` reads, but buffer states is SP-only too.
**Purpose:** Nine reforms passed with Imperial Authority and member votes. Reform 5 forces peace between members, and reform 9 annexes all members into the emperor.

## Findings

### HRER-1 HIGH — A human emperor passes reforms from a UI click
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (as HREU-1)
- **Fix:** In MP the panel's vote, back-candidate, decree and reform clicks change nothing, and their tooltips say the player will be asked at turn start. The dilemmas that replace them are slice C of `MP_PLAN.md`; until then a human has no say here.
- **Proof:** `tests/mechanics/hre/mechanics_hre_enable_test.lua`. In-game: not yet.
- Where: `mechanics_hre_ui.lua:239-246` calls `Pass_Reform` (`:153-244`).
- What: `Pass_Reform` removes and applies effect bundles, rebuilds the electors, sets `force_diplomacy` and `force_make_peace` between all members (reform 5), runs `grant_faction_handover` to annex every member plus region bundles (reform 9), and deducts authority.
- Why it desyncs: only the clicking machine runs any of this. Wars, peace and whole factions then differ between machines.
- Fix direction: send it through a synced UI event and run it in the handler.

### HRER-2 HIGH — Human reform votes are cast and retracted from UI clicks
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (as HREU-1)
- **Fix:** In MP the panel's vote, back-candidate, decree and reform clicks change nothing, and their tooltips say the player will be asked at turn start. The dilemmas that replace them are slice C of `MP_PLAN.md`; until then a human has no say here.
- **Proof:** `tests/mechanics/hre/mechanics_hre_enable_test.lua`. In-game: not yet.
- Where: `mechanics_hre_ui.lua:247-256` calls `Cast_Vote_Reform` and `Remove_Vote_Reform` (`:246-256`). `Calculate_Reform_Votes` (`:101-121`) keeps a human's vote only if it is already in `reforms_votes` (`:113-116`).
- Why it desyncs: `reforms_votes` differs between machines, so the AI emperor's pass condition (`:91`) differs and an AI reform passes on one machine only.
- Fix direction: route through a synced UI event.

### HRER-3 MEDIUM — Reform votes recalculated on every human turn start
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (same helper as COM-2)
- **Fix:** `Calculate_Reform_Votes` uses `MP_Once_Per_Round`.
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_test.lua`, determinism and the SP baseline against `original/`. In-game: not yet (HRE is still off in MP).
- Where: `:95-97`.
- What: runs once per human per round. It is deterministic, but the code assumes one player.

### HRER-4 MEDIUM — Reform message sent to the local faction
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (as HRE-1)
- **Fix:** Through `Message_Factions` (HRE-1).
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_test.lua`, determinism and the SP baseline against `original/`. In-game: not yet (HRE is still off in MP).
- Where: `:231-239`. This is the same UNVERIFIED event-feed question as HRE-1.

### HRER-5 LOW — Uses an undefined global `context` in a model call
- Where: `:196-197`, `cm:grant_faction_handover(..., turn_number-1, turn_number-1, context)`. `context` is not defined in `Pass_Reform`, so it is nil unless a global named `context` exists. It behaves the same on every machine. UNVERIFIED whether the engine accepts nil there.
- **Status:** ACCEPTED, no change (2026-11-04). Reform 9 passed on the rig on 2026-11-03 (HRER-6): the AI members were annexed through this call, so the engine takes the nil. Dropping the argument would change the argument count the engine sees, which has not been seen in game.
- `Remove_Vote_Reform` (`:250-256`) removes from the table while iterating forward. That is harmless for a single entry.

### HRER-6 HIGH — Reform 9 annexes human members
- **Status:** VERIFIED (2026-11-03, rig) | Confidence: HIGH
- **Fix:** in MP, `Pass_Reform(9)`'s handover loop skips human factions. Reform 5 forbids war between every pair of non-emperor members, and nothing lifts that. So in MP, reform 9 also re-allows war (`force_diplomacy(a, b, "war", true, true)`) between every ordered pair of human ex-members that aren't the emperor. Otherwise two players would stay unable to fight each other for the rest of the game. AI members are annexed, so no other pair is left. SP is unchanged.
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_send_test.lua`:
  - "in MP reform 9 annexes only AI members": every AI non-emperor member, no human, identical on both machines
  - "lifts reform 5's war ban between the human ex-members, and only between them"
  - "SP's reform 9 still annexes the human member"
- **Confidence reason:** a plain loop over saved state, run from model code on every machine.
- **Known edge:** this could also lift a story war ban between two human members (Sicily's, the Pope's against the excommunicated). That would need a human Sicily or Papal States inside the HRE at reform 9, with the ban still active. Not handled. Members that left before reform 9 keep reform 5's ban, as in 1212.
- **In-game (rig, 2026-11-03, 2 instances, 1 PC): PASSED.** Reform 9 was passed by a human emperor (Bohemia) on turn 9. Every AI member was annexed, the human HRE kept its region, and both PCs were identical (`TEST_CAMPAIGN.md`). There was no human non-emperor pair, so the war re-enable wasn't exercised. Two real PCs still to do.
- Where: `:193-198`. `Pass_Reform(9)` runs `grant_faction_handover` on every member that isn't the emperor, humans included. In MP that hands a player's whole faction to the emperor, AI or human.
- **Decision (user, 2026-10-31, `MP_PLAN.md`):** in MP human members stay independent, and only AI members are annexed. A deliberate MP difference from SP; SP is unchanged.
- Fix direction: skip human factions in that loop when `cm:is_multiplayer()`. `self.factions` is emptied right after (`:220`), so the humans simply leave the empire.
- **Rebase on 1212 25.11.26 (S-005, 2026-11-27):** upstream's `Pass_Reform(9)` now starts with `Clear_All_Imperial_Expansion_Effect_Bundles` (the emperor and every member), before the handover. So in MP the human ex-members, who keep their factions, lose the expansionism penalty too. Before, only the emperor's was removed. HRER-6's handover skip and war re-allow are re-applied unchanged. Proof: `tests/mechanics/hre/mechanics_hre_mp_send_test.lua`, "S-005: reform 9 in MP clears the expansionism bundles and annexes no human member (HRER-6)" (failed before: the humans kept theirs), and "S-005: after reform 9 a human's turn start clears its expansionism bundles ..." (`mechanics_hre_regions.md`). Confidence HIGH.

### Rebase on 1212 25.11.26 (S-005, 2026-11-27): the rest
- Reform 1's `BuildPrinceElectors` seats every human member first, and only trims AI electors (`mechanics_hre_elections.md`, HREL-1).
- `Unlock_Achievement("achievement_renovatio_imperii", self.emperor_key)`: returns early in MP.
- Re-applied unchanged: HRE-3's `Is_First_Run` (twice), HRER-3's `MP_Once_Per_Round("hre_reform_votes")`, HRER-4's `Message_Factions`, the `Protected_UI` panel close.

## Safe local-only uses
- `CloseHREPanel(false)` and `Button_Check()` at `:217, :227`: UI only.

## Dependencies
- `POPULATION_REGIONS_POPULATIONS`, `Apply_Region_Economy_Factionwide` (population, SP-only), `Unlock_Achievement`/`IRONMAN_ENABLED` (ironman), `BuildPrinceElectors` uses `mkHRE.historical_electors` (lists).
