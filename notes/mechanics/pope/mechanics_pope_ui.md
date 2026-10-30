# mechanics/pope/mechanics_pope_ui.lua
**MP status:** DISABLED, and stays so: joining is a dilemma in MP (PUI-1), and recruitment stays SP-only (PUI-2). `Add_Pope_UI_Listeners()` is only called in SP (`original/campaigns/main_attila/mechanics/pope/mechanics_pope.lua:53-56`). The file is `require`d unconditionally (`mechanics_pope.lua:19`), so its save/load callbacks (`:875-887`) also run in MP. They save the defaults and are inert.
**Purpose:** The "Join crusade" army button, the crusader-unit recruitment panel, mission and tooltip text tweaks, and an unfinished Pope-election and College-of-Cardinals panel.

## Findings

### PUI-1 HIGH — Joining a crusade changes model state from a UI click
- Where: `original/campaigns/main_attila/mechanics/pope/mechanics_pope_ui.lua:306-349` (`ComponentLClickUp` "button_join_crusade").
- What: The click handler directly calls `apply_effect_bundle_to_characters_force` (`:311`), `force_declare_war` (`:317`), `force_diplomacy` (`:320-321`), `trigger_mission` (`:322`), `Remove_Excommunication_Manual` (`:334`) and `Add_Pope_Favour` (`:337`). It also edits the saved globals `CURRENT_CRUSADE_FACTIONS_JOINED` (`:314`) and `CHARACTERS_ON_CRUSADE` (`:349`, saved at `:878`). The character comes from `LAST_CHARACTER_SELECTED` (`common/mk1212_common.lua:193`), which is set by the local-only `CharacterSelected` event.
- Why it desyncs: When the host clicks Join, only the host declares war on the target and applies the bundles and favour. The client's model has none of it, so the desync is immediate.
- Fix direction: send the click through a synced UI-trigger event carrying the faction and the character cqi, and do every state change in the synced handler.
- **Status:** FIXED in MP (2026-10-30). The button never shows in MP, because the Pope UI does not run there.
- **Fix:** `src/.../mechanics/pope/mechanics_pope_crusades.lua`. At its turn start, a human Catholic with a field army of more than one unit (a garrison does not count) that has not joined is asked `mpfix_crusade_join_<crusade>`: "Join the Crusade!", "Not yet.", "Not for 5 turns.", "Not this Crusade.". One dilemma per crusade, so the last choice does not carry over (`tools/gen_crusade_dilemmas.py`). `MP_Choice_Register` takes the 5-turn snooze as a table. Joining does what the SP button does (`Crusade_Join_MP`). As in SP, an excommunicated faction can join, and joining lifts the excommunication.
- **Differences from SP (user, 2026-10-30):** the crusade bundle goes on the faction leader's army only, if they lead one, because a dilemma cannot pick an army. In co-op, the human ally of a human target owner is not asked.
- **Proof:** `tests/mechanics/pope/mechanics_pope_crusades_test.lua`, "PUI-1".
- **Confidence:** MEDIUM. It uses the proven `MP_Choice` path (ANNEX-1 passed in game), but the join itself has only been tested against mocks.
- **In-game:** not yet tested (test campaign turn 11).

### PUI-2 HIGH — Recruiting crusader units from a UI click
- Where: `:369-447`. `cm:add_unit_to_force` at `:379`, the cap decrement `CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS[unit_name]` at `:387` (saved at `mechanics_pope_crusades.lua:1038`), plus `TriggerShortcut("auto_merge_units")` (`:413`) and `SimulateClick` (`:435`, `:442`, `:547`, `:551`) driven by `TimeTrigger` (`:516-567`).
- Why it desyncs: The unit is added and the cap decremented only on the clicking machine. The caps table then diverges and is saved differently on each machine.
- Fix direction: use a synced UI-trigger event for the recruit action, and keep the caps per faction in synced state.
- **Status:** OPEN, off in MP by decision (user, 2026-10-30). It could return if the turn-13 click-issued dilemma probe works.

### PUI-3 MEDIUM — UI handler clears a saved crusade flag
- Where: `:458-484`, where `CRUSADE_END_EVENT_OPEN = false` is set at `:484`.
- See `notes/mechanics/pope/mechanics_pope_crusades.md` CRUS-8.

### PUI-4 LOW — Listener name collision
- Where: `:25` registers `"FactionReligionConverted_Pope"`, and `mechanics_pope_favour.lua:188` registers the same name. `Deactivate_Papal_Favour_System` (`mechanics_pope_favour.lua:264`) removes both, so the UI refresh stops after the favour system turns off. Only matters in SP today.
- Fix direction: give it a unique name.

## Safe local-only uses
- `CharacterSelected_Pope_UI` `:183-221`: `get_local_faction()` (`:203`) only sets button visibility.
- `OnComponentMouseOn_Pope_UI` `:231-297`: `get_local_faction()` (`:234`, `:249`, `:261`) only sets tooltip text.
- `OnPanelOpenedCampaign_Pope_UI` `:473`: `get_local_faction()` only sets dilemma button states. The dilemma choice itself goes through `DilemmaChoiceMadeEvent`, which is a model event.
- `RefreshPopeElectionPanel` `:858`: `math.random(8)` only decides how many flag icons to draw. It is UI-only, and the panel is never opened because `POPE_ELECTION_PANEL_OPEN` is never set to true. It still advances the Lua `math.random` stream locally, which only matters if some other code uses `math.random` for state.
- The panel create, open, close and refresh functions and `TimeTrigger_Pope_UI` are UI-only, apart from the `TriggerShortcut` and `SimulateClick` calls tied to PUI-2.

## Dependencies
- `LAST_CHARACTER_SELECTED` (`common/mk1212_common.lua:22,193`, local-only), the crusade globals in `mechanics_pope_crusades.lua`, `Add_Pope_Favour` / `Remove_Excommunication_Manual` (`mechanics_pope_favour.lua`), `UI_LOCALISATION`, `UpdateUnitInformationPanel`, `find_uicomponent_by_table`.
