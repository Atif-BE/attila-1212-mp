# mechanics/hre/mechanics_hre_ui.lua
**MP status:** DISABLED — `mkHRE:Add_UI_Listeners()` is only called from `Add_HRE_Listeners()` (`mechanics/hre/mechanics_hre.lua:37`), which is SP-only (`mechanics/main.lua:28-34`). There is no top-level code apart from two file-local variables (`:10-11`).
**Purpose:** The HRE panel: map, faction info, vote and back-candidate buttons, decree and reform buttons, and the "Liberate Member State" relabel on the settlement-captured panel.

## Findings

### HREU-1 HIGH — UI clicks change model state directly, with no sync
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (no click reaches state in MP)
- **Fix:** In MP the panel's vote, back-candidate, decree and reform clicks change nothing, and their tooltips say the player will be asked at turn start. The dilemmas that replace them are slice C of `MP_PLAN.md`; until then a human has no say here.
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

## Safe local-only uses
- `OnComponentMouseOn_HRE_UI` (`:97-201`): tooltips. Uses the local faction at `:125, :128`.
- `OpenHREPanel` / `Setup_Faction_Info_UI` / `Update_Reforms_UI` / `Update_Active_Decrees_UI` / `Setup_Elector_Faction_Info_UI` (`:340-1043`): read only. Local-faction checks at `:411, :559, :564, :596, :885, :973, :990, :1029` only choose button states. `pairs(self.elector_votes)` at `:939` only fills a display.
- `OnPanelOpenedCampaign_HRE_UI` (`:290-338`): relabels or hides the liberate option, based on whether the local faction is the emperor. The player's actual occupation choice is an engine action, which the game syncs itself.
- `CreateHREPanel` (`:49-95`): UI creation.

## Dependencies
- `UI_LOCALISATION`, `Get_DFN_Localisation`, `NAMES_TO_LOCALISATION`, `REGIONS_NAMES_LOCALISATION`, `POPULATION_REGIONS_POPULATIONS`/`Get_Total_Population_Region` (population, SP-only: `:171-172` reads population tables, which may be empty in MP), `FACTIONS_WITH_IMAGES`.
