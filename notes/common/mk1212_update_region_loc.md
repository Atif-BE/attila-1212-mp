# common/mk1212_update_region_loc.lua
**MP status:** ACTIVE — `Add_MK1212_Update_Region_Name_Listeners()` is called from `Common_Initializer` with no MP gate (common/main.lua:30); the save/load callbacks register at require time.
**Purpose:** When a player renames a settlement, it copies the new name from the province panel UI into `REGIONS_NAMES_LOCALISATION`, which is then saved.

## Findings

### LOC-1 MEDIUM — A saved table is mutated from UI events on the renaming machine only
- **Status:** ACCEPTED, no change (2026-11-03) | Confidence: HIGH
- **Reason:** not a desync. Every reader is display text (decision condition strings, HRE panel text and tooltips, SP-only Buffer States and Region Trading lists); no model change reads `REGIONS_NAMES_LOCALISATION`, checked again on 2026-11-03 over `src/` and `original/`. The other PC also catches up when its own province panel closes, since it re-reads the (engine) region name then. A synced update would need `MP_Send`, whose data cannot carry free text (`; | , =` are reserved). Revisit if any model logic ever compares these names.
- Where: `original/campaigns/main_attila/common/mk1212_update_region_loc.lua:12-25` (`ComponentLClickUp`, `PanelClosedCampaign` listeners), `:42-59` (`Update_Region_Localisation`, writes `REGIONS_NAMES_LOCALISATION[region_1_key] = <UI text>` at `:56`), save `:72-76`, load `:64-70`.
- What: only the renaming player's machine updates the table. Other machines keep the default name. Each machine then saves its own version with `cm:save_value`. The rename's effect on the engine's own region name is synced by the game (UNVERIFIED), but this Lua copy is not.
- Why it breaks MP: the Lua state and save data differ across machines. Today every consumer is display text (kingdom/byzantium decision condition strings, buffer-states and change-capital prompts), so no model divergence was found. Any future logic that compares these names would desync. Also, `PanelClosedCampaign` fires for `province_details_panel` whenever the panel closes, not just after a rename, so it re-reads the UI each time (harmless).
- Fix direction: rebuild names from model/localisation at need, or treat the table as local UI cache and do not save it.

### LOC-2 LOW — Free-text names go through the comma/semicolon serializer
- Where: `:74` `SaveKeyPairTable(...)`, `:67` `LoadKeyPairTable(...)` (common/mk1212_common.lua:763-814)
- What: a player-entered name containing `,` or `;` corrupts the saved table on reload, on that machine.
- Fix direction: escape, or do not persist.

## Dependencies
- `REGIONS_NAMES_LOCALISATION` (common/mk1212_localisation_lists.lua:21), common serializers.
