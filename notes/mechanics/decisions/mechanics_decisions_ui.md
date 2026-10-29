# mechanics/decisions/mechanics_decisions_ui.lua
**MP status:** DISABLED — `Add_Decisions_UI_Listeners()` is only reached via `Add_Decisions_Listeners()` (`original/campaigns/main_attila/mechanics/decisions/mechanics_decisions.lua:16-18`), which is SP-only (`mechanics/main.lua:32`).
**Purpose:** Decisions panel UI: lists decisions, shows tooltips and maps, and runs a decision's callback on click.

## Findings
### DEC-UI-1 HIGH — Decision callbacks (state-changing) run from a UI click with the local faction
- Where: `original/campaigns/main_attila/mechanics/decisions/mechanics_decisions_ui.lua:214-224`: `REGISTRY_DECISIONS[decision_key].callback(cm:get_local_faction())` inside the `ComponentLClickUp` listener (`:26-32`).
- What: Callbacks include `DFN_Set_Faction_Rank` (rename + `FACTIONS_DFN_LEVEL`), kingdom formation in `kingdoms/*`, byzantium and pope. All of them change model state, and here they run on the clicking machine only.
- Why it would desync: host clicks "Found a Kingdom" → only the host renames its faction and updates DFN level, and Remove_Decision runs on the host only. The client's model and decision list differ from then on.
- Fix direction: Send (faction, decision_key) through a synced UI→model event and invoke the callback in its handler on all machines.

### DEC-UI-2 MEDIUM — Panel lists every decision regardless of owner
- Where: `RefreshDecisionsPanel` `:295-425` iterates all of `PRIORITY_DECISIONS`/`AVAILABLE_DECISIONS` without checking `[2]` (faction).
- What/Why: With 2+ humans, each player sees and can click the other's decisions. Multi-human assumption (see DEC-1).
- Fix direction: Filter by `cm:get_local_faction()` (UI-side) and re-check ownership in the synced handler.

## Safe local-only uses
- `CreateDecisionsPanel` (`:44-71`), `Create_Decisions_Map`/`Refresh_Decisions_Map` (`:73-169`, `get_local_faction` at `:144` only colours the map), `OnComponentMouseOn_Decisions_UI` (`:171-193`), `CloseDecisionsPanel` (`:255-293`), `Highlight/Unhighlight_Decisions_Button`: UI only.
- `FactionTurnEnd_Decisions_UI` (`:240-249`): on any human's turn end it closes the local panel. UI only; with 2 humans it may close a panel the other player has open (cosmetic).
- `DECISION_PANEL_OPEN` (`:9`) is local UI state, so it doesn't need saving.

## Dependencies
- `REGISTRY_DECISIONS`, `AVAILABLE_DECISIONS`, `PRIORITY_DECISIONS` (`mechanics_decisions.lua`), `Get_DFN_Localisation` (DFN), `highlight_component` (CA).
