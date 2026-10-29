# common/ui/mk1212_occupation_decisions.lua
**MP status:** DISABLED — it is neither required nor registered in MP (common/main.lua:21-23 and :34-36, both `if not cm:is_multiplayer()`).
**Purpose:** Adds a "gift region to ally/vassal" option to the settlement-captured panel. After the player picks Occupy, it transfers the region to the chosen faction.

## Findings

### OCC-1 HIGH — Region transfer depends on a UI selection, the local faction and a real-time timer
- Where: `original/campaigns/main_attila/common/ui/mk1212_occupation_decisions.lua:55-67` (`CharacterPerformsOccupationDecisionOccupy`: `if selected_faction_name` and `context:character():faction():name() == cm:get_local_faction()` → `cm:add_time_trigger("Gift_Region_Occupation_Decisions", 0.1)`), `:117-118` (`selected_faction_name` from `ComponentLClickUp` "faction_row_*"), `:238-247` (`cm:transfer_region_to_faction(selected_region_name, selected_faction_name)`)
- What: `selected_faction_name` exists only on the capturing player's machine, and the local-faction check also limits it to that machine. The transfer then runs from a `TimeTrigger`.
- Why it would desync: host captures a city and gifts it to ally Z, and only the host runs `transfer_region_to_faction`. The client still shows the host owning it. This is the textbook UI→state pattern.
- Fix direction: send (region, recipient) through a synced UI-trigger event and transfer in its handler on every machine; drop the local-faction gate and the timer.

### OCC-2 MEDIUM — Gift candidates come from the local faction's vassal list
- Where: `:141-171`
- What: allies and vassals are computed for `cm:get_local_faction()` from `FACTIONS_TO_FACTIONS_VASSALIZED`, whose MP consistency is itself doubtful (notes/common/mk1212_vassal_tracking.md VAS-1). The list is UI-only, but it feeds OCC-1's selection.

## Dependencies
- `FindClosestRegion`, `FactionIsAlive`, `HasValue` (common), `FACTIONS_TO_FACTIONS_VASSALIZED` (vassal tracking), `Get_DFN_Localisation`, `FACTIONS_WITH_IMAGES`, `UI_LOCALISATION`.
