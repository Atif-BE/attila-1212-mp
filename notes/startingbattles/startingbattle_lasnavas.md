# startingbattles/startingbattle_lasnavas.lua
**MP status:** ACTIVE — `Starting_Battles_Initializer` (`original/campaigns/main_attila/startingbattles/main.lua:12-13`, called from `mk1212_start.lua:71`) always calls `Add_Las_Navas_Listeners()`; no MP gate. Advertised as enabled in MP by `lua_scripts/frontend_mp_campaign.lua:12`.
**Purpose:** On a new game, forces the battle of Las Navas de Tolosa (human Almohads/Aragon/Castile/Navarre attack) and gives the winner a 10-turn bundle. If none of them is human, it reinforces AI Navarre.

## Findings
### NAV-1 MEDIUM — only the first human in the priority list gets the battle setup
- Where: `original/campaigns/main_attila/startingbattles/startingbattle_lasnavas.lua:44-54` (if/elseif chain Almohads > Aragon > Castile > Navarre) and `Las_Navas_Setup` `:76-126` (`cm:attack(...)` at first tick).
- What: with two humans among these four (e.g. Castile and Almohads), only the Almohads human's general attacks Castile's general. That is a human-vs-human forced battle on the first tick of an MP campaign.
- Why it desyncs / breaks MP: deterministic (model `is_human()`), but it assumes one player. Forcing an MP battle with `cm:attack` during the first tick is UNVERIFIED in MP; it needs an in-game test (MP battle/autoresolve flow, plus both clients executing `cm:attack` in the same tick).
- Fix direction: in MP, skip the forced attack when 2+ of the four factions are human, or test the MP behaviour in game.

### NAV-2 LOW — `override_ui("disable_prebattle_retreat")` is per-machine UI state, not saved
- Where: `:115`, `:137`. Set on new game and cleared after the first qualifying battle. After a reload before the battle, it is not re-applied. UI-only (SAFE for sync), but it changes behaviour after a reload.

### NAV-3 LOW — first battle by any of the four factions consumes the event
- Where: `:128-148`. Any battle whose attacker is one of the four factions (even elsewhere) sets `BATTLE_LAS_NAVAS_OCCURED` and awards the bundle. Deterministic.

## Safe local-only uses
- `ComponentLClickUp` → `CampaignUI.OverrideLoadingScreenText` (`:35-41`, `:150-156`): UI-only, fires only on the clicking machine, changes no model state.

## Dependencies
- `get_closest_commander_to_position_from_faction`, `char_lookup_str` (vanilla cm helpers), `FACTION_TURN` (common).
- `startingbattles/battles/battle_lasnavas/*.lua` are battle-side scripts (battle_manager), not campaign Lua; out of scope for campaign sync.
