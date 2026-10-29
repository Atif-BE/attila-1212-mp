# mechanics/mechanics_region_trading.lua
**MP status:** DISABLED — `Add_Region_Trading_Listeners()` is only called in the SP branch (`original/campaigns/main_attila/mechanics/main.lua:39`).
**Purpose:** Adds a "trade regions" mode to diplomacy: the player ticks own/other regions, a value heuristic enables "Send", and the regions are transferred.

## Findings
### RT-1 HIGH — Region transfers executed directly from a UI click
- Where: `original/campaigns/main_attila/mechanics/mechanics_region_trading.lua:313-314` (`button_send` in `ComponentLClickUp`) → `Process_Region_Trade` `:177-200`: `Transfer_Region_To_Faction(regions_giving[i], DIPLOMACY_SELECTED_FACTION)` and `Transfer_Region_To_Faction(regions_recieving[i], cm:get_local_faction())`.
- What: The lists come from the local UI checkbox state (`:122-153`). The receiver is the local faction. All of this runs on the clicking machine only.
- Why it would desync: host gives region X to an AI → only the host transfers it, so the client's map differs immediately.
- Fix direction: Send (giver, receiver, region list) through a synced UI→model event, and validate and transfer in its handler.

### RT-2 HIGH — No acceptance logic at commit; another human can be the target
- Where: acceptance is only the UI button state (`:155-174`). `Process_Region_Trade` does no re-check. `DIPLOMACY_SELECTED_FACTION` can be any faction, including another human (`:264`, `:341-357` only exclude hordes and war).
- What/Why: In MP a player could take ("demand") another human's regions with no consent. Even with a synced path, the trade has no counter-party acceptance for human targets. Multi-human assumption.
- Fix direction: Disallow human targets (or require a synced accept from the other human); re-validate value server-side in the synced handler.

## Safe local-only uses
- `Calculate_Region_Value`/`Calculate_Region_Trade_Value` (`:39-175`) only set UI states (reads `campaign_ai():strategic_stance_between_factions`). `Open_Region_Trading_Panel` (`:210-260`), `OnPanelOpenedCampaign_Region_Trading_UI`, `TimeTrigger_Region_Trading_UI` (`:324-364`): UI only, using `cm:get_local_faction()`.
- File-local `regions_giving`/`regions_recieving`/`region_trade_panel_open` (`:11-13`) are transient UI state, so they don't need saving.

## Dependencies
- `DIPLOMACY_SELECTED_FACTION`, `DIPLOMACY_PANEL_OPEN` (`common/ui/mk1212_global_ui.lua`), `Transfer_Region_To_Faction` (`common/mk1212_common.lua:539-562`, which defers AI-owned transfers on that AI's turn via `REGION_TO_TRANSFER` and uses a 0.1 s `cm:callback`), `FACTIONS_VASSALIZED_ANNEXING` (Annex), `REGION_TRADING_*` tables (`mechanics_lists.lua:659`, `:2209`).
