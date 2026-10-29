# mechanics/mechanics_annex_vassals.lua
**MP status:** DISABLED — `Add_Annex_Vassals_Listeners()` is only called in the SP branch (`original/campaigns/main_attila/mechanics/main.lua:30`). Its save/load callbacks (`:437-451`) still register in MP at require time (harmless).
**Purpose:** Lets a master annex a vassal over `regions*3` turns after a 20-turn delay. A diplomacy-panel button starts or stops it, and the AI annexes automatically.

## Findings
### ANNEX-1 HIGH — Start/stop annexation is executed directly from a UI click
- Where: `original/campaigns/main_attila/mechanics/mechanics_annex_vassals.lua:46-52` (`ComponentLClickUp` listener), `:282-307` → `Start_Annexing_Vassal` (`:391-402`, `cm:apply_effect_bundle`, `FACTIONS_VASSALIZED_ANNEXING[...] = true`) / `Stop_Annexing_Vassal` (`:404-416`, `cm:remove_effect_bundle`, timer reset) + `cm:show_message_event` (`:297`).
- What: The acting faction is `cm:get_local_faction()` (`:284`). The target is `DIPLOMACY_SELECTED_FACTION`, a UI global set by the local diplomacy panel (`common/ui/mk1212_global_ui.lua:74`, `:151-164`).
- Why it would desync: host (Hungary) clicks "annex Croatia" → only the host applies `mk_bundle_annex_vassal_regions_N` to Hungary and sets the flag. On the client, Hungary has no bundle and its annexation timer never runs (`:121-169`), so ~N turns later only the host runs `cm:grant_faction_handover` → Croatia's regions belong to Hungary on the host only.
- Fix direction: Route the click through a synced UI→model event carrying (master, vassal, start|stop), and apply the change in that event's handler on all machines.

### ANNEX-2 HIGH — Population side-effects run even when Population is disabled
- Where: `:132-142`. `POPULATION_REGIONS_POPULATIONS` is initialised to `{}` at require time (`mechanics/population/mechanics_population.lua:48`), so the `if` is always true, and it calls `Apply_Region_Economy_Factionwide` (population).
- What/Why: If Annex is enabled in MP while Population stays SP-only, annexation applies `mk_bundle_population_bundle_region` and runs population economy code on empty population tables. That diverges from SP and is an enabling blocker, not a desync by itself (deterministic).
- Fix direction: Gate on Population actually being active (explicit flag), not on the global's existence.

### ANNEX-3 MEDIUM — Relies on vassal tracking and UI globals that are per-machine
- Where: `FACTIONS_TO_FACTIONS_VASSALIZED` (`common/mk1212_vassal_tracking.lua`, a separate auditor's area) at `:101-113`, `:161-166`, `:188-193`, `:418-431`; `DIPLOMACY_SELECTED_FACTION` at `:249-332`, `:368-381`.
- What/Why: The model-side annex logic is only as deterministic as vassal tracking. `DIPLOMACY_SELECTED_FACTION` is UI-local and must never leave the click handler as model input.
- Fix direction: Confirm vassal tracking is deterministic in MP before enabling.

## Safe local-only uses
- `OnComponentMouseOn_Annex_UI` (`:246-280`), `OnPanelOpenedCampaign_Annex_UI` (`:348-352`), `TimeTrigger_Annex_UI` (`:354-389`): tooltips and button states for `cm:get_local_faction()`. UI only.
- `pairs(FACTIONS_VASSALIZED_DELAYS)` (`:105-111`): each key is decremented independently, so order doesn't matter.

## Dependencies
- `FACTIONS_TO_FACTIONS_VASSALIZED_START` (`mechanics_lists.lua:153`), vassal tracking (common), `FACTIONS_DFN_LEVEL` (DFN), `FactionIsAlive`, `cm:grant_faction_handover`.
