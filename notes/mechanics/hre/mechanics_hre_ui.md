# mechanics/hre/mechanics_hre_ui.lua
**MP status:** DISABLED — `mkHRE:Add_UI_Listeners()` is only called from `Add_HRE_Listeners()` (`mechanics/hre/mechanics_hre.lua:37`), which is SP-only (`mechanics/main.lua:28-34`). There is no top-level code apart from two file-local variables (`:10-11`).
**Purpose:** The HRE panel: map, faction info, vote and back-candidate buttons, decree and reform buttons, and the "Liberate Member State" relabel on the settlement-captured panel.

## Findings

### HREU-1 HIGH — UI clicks change model state directly, with no sync
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (no click reaches state in MP)
- **Fix:** In MP a click changes no state on the clicking machine. With TWASE on every PC it sends a synced message instead (HREU-4). Without TWASE, it does nothing and the tooltip says TWASE is needed.
- **Proof:** `tests/mechanics/hre/mechanics_hre_enable_test.lua`. In-game: not yet.
- Where: `OnComponentLClickUp_HRE_UI` (`:203-277`):
  - `:221` `Cast_Vote_For_Faction(cm:get_local_faction(), hre_faction_selected)` (election vote)
  - `:228` `Cast_Vote_For_Factions_Candidate_HRE(...)` (back a candidate)
  - `:235` `Activate_Decree(...)` (effect bundles on all members, authority cost)
  - `:244` `Pass_Reform(current_reform + 1)` (bundles, forced peace, annexation at reform 9)
  - `:249, :253` `Remove_Vote_Reform` / `Cast_Vote_Reform`
- What: `ComponentLClickUp` only fires on the clicking machine. None of these calls go through `UITriggerScriptEvent` or a custom UI event.
- Why it desyncs: host is the human emperor and clicks a decree. The host applies `mk_effect_bundle_hre_member_*` to every member and deducts 15 authority. The client does neither. Every later authority check, AI decree, reform condition and election result then differs.
- Fix direction: each button sends a synced UI event carrying (faction, action, argument). The handler, run on every machine, does the state change and then refreshes the UI locally.

### HREU-2 LOW — Turn-end handler closes the panel and disables the button on every human's turn end
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (UI only)
- **Fix:** In MP only this machine's own player ending their turn closes the panel.
- **Proof:** `tests/mechanics/hre/mechanics_hre_enable_test.lua`. In-game: not yet.
- Where: `:279-288`. It checks `context:faction():is_human()`, not whether the faction is the local one.
- Why it breaks MP: in MP, another human ending their turn closes this player's panel and sets `button_hre` to inactive. UI only, so no desync, but it hurts usability.
- Fix direction: compare with `cm:get_local_faction()`.

### HREU-3 LOW — UI code writes to the shared `emperors_names_numbers` table
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (UI only)
- **Fix:** In MP the panel no longer writes `emperors_names_numbers`.
- **Proof:** `tests/mechanics/hre/mechanics_hre_enable_test.lua`. In-game: not yet.
- Where: `:365-369`, `:389-393`.
- What: opening the panel stores `1` for an unseen forename. The model code at `mechanics_hre_factions.lua:887-891` increments the same table, so a machine that opened the panel gets a different count than one that did not. It only affects displayed regnal numbers, not model state. The table is not saved (HREF-5).

### HREU-4 HIGH — Humans have no say in the HRE in MP (slice C, through TWASE)
- **Status:** FIXED (2026-11-03) | Confidence: MEDIUM
- **Fix:** with `MP_Send_Available()`, the panel's buttons send their action (`HRE_MP_Click`, `mechanics_hre_ui.lua`). An inactive button sends nothing. The five handlers are in `mechanics_hre.lua` (`HRE_MP_Vote`, `HRE_MP_Back`, `HRE_MP_Decree`, `HRE_MP_Reform`, `HRE_MP_Reform_Vote`). They are registered in MP while the empire stands. Every handler checks `MP_Can_Act` (not destroyed, reform < 9, the sender's turn) and then its button's SP rule. Rules:
  - **Vote:** the sender can vote (`MP_Can_Vote`: a member, reform < 8, an elector after reform 1). The candidate is a member or the pretender, alive, and not already the sender's vote.
  - **Back:** the backed faction is a member and not the pretender, and it isn't the sender. Its candidate is alive. That candidate doesn't vote for the backed faction, and the sender doesn't already vote for that candidate.
  - **Decree:** the sender is the emperor, no decree is active, and the decree's cost is within authority.
  - **Pass a reform:** the sender is the emperor, the authority equals the reform cost, and there are enough votes. The message must carry the next reform's number.
  - **Reform vote:** the sender is a member and not the emperor. The message carries the next reform's number and the side ("yes" or "no").

  Then 1212's own function runs. Any PC with the panel open refreshes it (`Refresh_Panel_UI`, through `Protected_UI`). Without the path the panel stays view only, and the tooltip says TWASE is needed (`MP_HRE_VIEW_ONLY_TOOLTIP`). `MP_SEND_PROTOCOL` went to 6.
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_send_test.lua`, 18 tests. They run host and client over the fake TWASE network:
  - each action lands identically on both machines (log, draws, HRE state)
  - the client as sender
  - a repeated vote, reform vote or pass counts once
  - 33 messages the model doesn't allow are dropped the same way on both machines
  - an inactive button and a watching machine send nothing
  - no TWASE: nothing is sent, and the tooltips are right with and without the path

  The view-only tests in `mechanics_hre_enable_test.lua` still pass. Full suite 832.
- **Confidence reason:** the handlers read only saved model state and the message's keys, and the path is proven on the rig for Decisions, Annex and crusades. MEDIUM because HRE as a whole waits on Q13 (`STATUS.md`), and none of this has been seen in game yet.
- **Not matched on purpose:** SP hides the vote button for an elector looking at a member with no living candidate after reform 1. That comes from a scoping bug (`human_faction_name` is nil in that branch, `:1113` in `src/`). The handler allows that vote, which is the intended rule.
- **In-game (rig, 2026-11-03, HRE campaign, 2 instances, 1 PC): PASSED for what was clicked.** The host (emperor) passed reforms 1 and 2. Bohemia's election vote changed. The host cast a reform vote as a member. The new emperor (Bohemia) issued a decree. Each landed identically on both PCs, with every `D`/`S`/`E` line equal (`TEST_CAMPAIGN.md`). A reform vote was withdrawn and cast again (TWASE log), but the panel's display of it is HREU-5. Not seen: a decree by the first emperor. Reform 9 by Bohemia on turn 9 also went through the panel. Two real PCs still to do.
- Where: the HREU-1 fix leaves the panel view only in MP, so a human member never votes in an election or on a reform, and a human emperor never issues a decree or passes a reform. AI members do all of it. `STATUS.md` blocks release on this.
- **Decision (user, 2026-11-03):** slice C goes through TWASE (`notes/TWASE_PLAN.md`), as Decisions (DEC-UI-5), Annex (ANNEX-7) and the crusade join button (PUI-5) did. Without TWASE on every PC the panel stays view only: the planned `mpfix_hre_*` turn-start dilemmas are dropped.
- Fix direction: with `MP_Send_Available()`, each button sends its action with explicit keys in place of the per-machine `hre_faction_selected` and `cm:get_local_faction()` (blocker 2): `hre_vote{candidate}` (`:221`), `hre_back{faction}` (`:228`), `hre_decree{decree}` (`:235`), `hre_reform{reform}` (emperor passes, `:244`), `hre_reform_vote{reform, support}` (member, `:249, :253`). The reform messages carry the reform's number, and the vote carries the intended side rather than a toggle, so a stale or repeated click does nothing. On every PC the handler re-checks, from model state, the rules the SP panel uses to make each button active (`Setup_Elector_Faction_Info_UI` `:983-1043`, `Update_Active_Decrees_UI` `:602-650`, `Update_Reforms_UI` `:561-600`) plus the sender's turn (`FACTION_TURN`, as the other TWASE actions), then calls 1212's own function. The PC whose panel is open refreshes it.

### HREU-5 LOW — A member's reform vote looks like it only ever adds (user, rig 2026-11-03)
- **Status:** FIXED (2026-11-03) | Confidence: MEDIUM
- **Fix:** `HRE_MP_Click` greys out the reform button at the click, as the other HRE buttons, until the message lands. `Refresh_Panel_UI` then sets the button's tooltip from the local player's own vote, "retract vote" or "vote", as SP's click does (UI only).
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_send_test.lua`, "HREU-5: ..." (2 tests). The other PC's tooltip follows its own player.
- **Confidence reason:** MEDIUM, because the user reported the count going up on the second click. The logs show that click withdrew the vote and a third click cast it again, so the likely cause is the 0.4 s lag between clicks 2 s apart. Greying the button rules out a click in flight; whether the count display itself lagged further is unseen.
- **In-game (rig, 2026-11-04 20:36, 2 instances, 1 PC):** the model side again passed: Bohemia's eight clicks sent `support=yes` and `no` in turn, and each ran on both PCs. **PASSED (user): the count went up and down with each click, and it was clear.** Not yet two real PCs.
- What the user saw: as the HRE (a member), each click on the reform button seemed to add to the vote count, and withdrawing did not seem to work.
- What the logs show: the model side worked. The three clicks sent `support=yes`, `no`, `yes`, and each ran on both PCs. The final count (18) matches one net vote.
- Not known: what the panel displayed. In MP the click changes nothing locally. The count and button refresh only when the message comes back (`Refresh_Panel_UI`, about 0.4 s later). SP sets the "retract vote" tooltip at the click (`:256-270` in `original/`), but `HRE_MP_Click` never updates the tooltip, so it can still say "vote" after a vote. Needs the user's description of the count, or a UI log line, before a fix.
- UI only: no desync risk.

## Safe local-only uses
- `OnComponentMouseOn_HRE_UI` (`:97-201`): tooltips. Uses the local faction at `:125, :128`.
- `OpenHREPanel` / `Setup_Faction_Info_UI` / `Update_Reforms_UI` / `Update_Active_Decrees_UI` / `Setup_Elector_Faction_Info_UI` (`:340-1043`): read only. Local-faction checks at `:411, :559, :564, :596, :885, :973, :990, :1029` only choose button states. `pairs(self.elector_votes)` at `:939` only fills a display.
- `OnPanelOpenedCampaign_HRE_UI` (`:290-338`): relabels or hides the liberate option, based on whether the local faction is the emperor. The player's actual occupation choice is an engine action, which the game syncs itself.
- `CreateHREPanel` (`:49-95`): UI creation.

## Dependencies
- `UI_LOCALISATION`, `Get_DFN_Localisation`, `NAMES_TO_LOCALISATION`, `REGIONS_NAMES_LOCALISATION`, `POPULATION_REGIONS_POPULATIONS`/`Get_Total_Population_Region` (population, SP-only: `:171-172` reads population tables, which may be empty in MP), `FACTIONS_WITH_IMAGES`.
