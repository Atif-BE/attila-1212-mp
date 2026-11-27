# mechanics/pope/mechanics_pope_ui.lua
**MP status:** PARTLY ON. With TWASE on every PC, the "Join crusade" army button acts in MP (PUI-5, `Add_Pope_UI_MP_Listeners`: only the join button's listeners). Since S-009 every Catholic human is also asked with 1212's own join dilemma at its own turn start, with or without TWASE (CRUS-14). Recruitment stays SP-only for now (PUI-2). The rest of the Pope UI (`Add_Pope_UI_Listeners()`) runs in SP only, as in 1212 (`original/campaigns/main_attila/mechanics/pope/mechanics_pope.lua:53-56`). The file is `require`d unconditionally (`mechanics_pope.lua:19`), so its save/load callbacks (`:875-887`) run in MP too, and they carry `CHARACTERS_ON_CRUSADE`.
**Purpose:** The "Join crusade" army button, the crusader-unit recruitment panel, mission and tooltip text tweaks, and an unfinished Pope-election and College-of-Cardinals panel.

**Bridge from S-007 (2026-11-27):** until S-010 rebases this file, our copy has `Open_Conclave_Panel_Pope_UI` (returns `false`), an empty `Remove_Conclave_Panel_Pope_UI` and `POPE_BUTTON_HIDDEN_POPE_UI = true`, because the College, now required, calls the first two in SP, and `button_pope` has no click handler here. S-010 replaces them with upstream's file and drops the `POPE_BUTTON_HIDDEN_POPE_UI` condition in `mechanics_pope.lua`'s `Pope_Button_Check`. See `notes/mechanics/pope/mechanics_pope.md`, S-007.

## Findings

### PUI-1 HIGH — Joining a crusade changes model state from a UI click
- Where: `original/campaigns/main_attila/mechanics/pope/mechanics_pope_ui.lua:306-349` (`ComponentLClickUp` "button_join_crusade").
- What: The click handler directly calls `apply_effect_bundle_to_characters_force` (`:311`), `force_declare_war` (`:317`), `force_diplomacy` (`:320-321`), `trigger_mission` (`:322`), `Remove_Excommunication_Manual` (`:334`) and `Add_Pope_Favour` (`:337`). It also edits the saved globals `CURRENT_CRUSADE_FACTIONS_JOINED` (`:314`) and `CHARACTERS_ON_CRUSADE` (`:349`, saved at `:878`). The character comes from `LAST_CHARACTER_SELECTED` (`common/mk1212_common.lua:193`), which is set by the local-only `CharacterSelected` event.
- Why it desyncs: When the host clicks Join, only the host declares war on the target and applies the bundles and favour. The client's model has none of it, so the desync is immediate.
- Fix direction: send the click through a synced UI-trigger event carrying the faction and the character cqi, and do every state change in the synced handler.
- **Status:** FIXED in MP (2026-10-30). Without TWASE the button never shows in MP, because the Pope UI does not run there. With TWASE on every PC the button acts instead (PUI-5).
- **Fix:** `src/.../mechanics/pope/mechanics_pope_crusades.lua`. At its turn start, a human Catholic with a field army of more than one unit (a garrison does not count) that has not joined is asked `mpfix_crusade_join_<crusade>`: "Join the Crusade!", "Not yet.", "Not for 5 turns.", "Not this Crusade.". One dilemma per crusade, so the last choice does not carry over (`tools/gen_crusade_dilemmas.py`). `MP_Choice_Register` takes the 5-turn snooze as a table. Joining does what the SP button does (`Crusade_Join_MP`). As in SP, an excommunicated faction can join, and joining lifts the excommunication.
- **Differences from SP (user, 2026-10-30):** the crusade bundle goes on the faction leader's army only, if they lead one, because a dilemma cannot pick an army. In co-op, the human ally of a human target owner is not asked.
- **Proof:** `tests/mechanics/pope/mechanics_pope_crusades_test.lua`, "PUI-1".
- **Replaced by S-009 (2026-11-27):** 1212 25.11.26 asks every Catholic player with its own join dilemma (`mk_dilemma_crusades_join[_city]`: join or refuse). In MP each human gets that dilemma at its own turn start through MP_Choice (CRUS-14, `mechanics_pope_crusades.md`), with or without TWASE, and the `mpfix_crusade_join_<n>` dilemmas are retired. The leader's-army pledge stays when the button path is off.
- **Confidence:** MEDIUM. It uses the proven `MP_Choice` path (ANNEX-1 passed in game), but the join itself has only been tested against mocks.
- **In-game:** not yet tested (test campaign turn 3).

### PUI-5 — the "Join crusade" army button acts in MP through TWASE (TWASE_PLAN phase 6, step 3; user, 2026-11-03)
- **Plan:** SP is the baseline. When `MP_Send_Available()` (every human runs our TWASE build, `notes/common/mk1212_mp_send.md`), MP gets SP's button instead of the join dilemma:
  - `Add_Pope_UI_MP_Listeners` (MP only, from `mechanics_pope.lua`) registers only the join button's three listeners. Recruitment (`button_crusaders`, PUI-2) is not registered and stays hidden.
    - **Show/hide on `CharacterSelected`:** the button shows for the local faction's selected army when the faction may join (`Crusade_Join_MP_Click_Allowed`, the same model checks as the handler), and is active if that army hasn't joined. UI only.
    - **Tooltip:** SP's.
    - **Click:** sends `MP_Send("crusade_join", {character = <cqi>, crusade = <number>})`. The selected character goes into the message as a key, so no UI state reaches the handler. The click changes no state.
  - On every PC, `Crusade_Join_MP_Click(sender, data)` (`mechanics_pope_crusades.lua`) acts only on model and saved state. All of these must hold:
    - it's the current crusade, and it is active
    - it is the sender's turn (`FACTION_TURN`)
    - the character exists, is the sender's, and leads a field army (upkeep above 0) of more than one unit
    - that army isn't in `CHARACTERS_ON_CRUSADE`
    - a faction that hasn't joined yet must pass the dilemma's own rules (`Crusade_Join_MP_Eligible`: Catholic, not the target owner, not a human target owner's ally). A faction that has joined must still be Catholic.
  - Then it does what SP's click does: the crusade bundle on **that** army, and, on the faction's first join, the faction joins (war, no peace with the target, the mission, the message, the excommunication lifted, +2 favour). The cqi goes into `CHARACTERS_ON_CRUSADE`, as in SP. Further armies of a joined faction can join one by one. On the sending PC only, the handler then redraws the button for the selected army (`CharacterSelected_Pope_UI_MP`, UI only). The click sends only when that army may join by the same model check (see the rig note below).
  - So the PUI-1 difference ("the bundle on the leader's army only") is gone while the path is on.
  - **Rig, 2026-11-03: the click sent nothing.** The tracer showed six `ComponentLClickUp button_join_crusade` after `CharacterSelected` of Lesser Poland's army (turn 3, crusade active), and TWASE logged no `crusade_join` send. The click's gate was "the button's `CurrentState()` is `active`". At `ComponentLClickUp` the button isn't in its `active` state (it's in a hover or pressed state), so the check always failed. SP's join click has no state check. **Fix:** the click now sends when `Crusade_Join_MP_Click_Allowed(local faction, selected army)` holds, which is the handler's own model check (UI only: the handler re-checks on every PC). The recruitment cards keep their `active` check, because SP's card click uses it and works in SP. Test: "a click sends while the button reports its hover or pressed state"; the inactive-button test became "an army already on crusade sends nothing, whatever the button's state".
  - **Rig, 2026-11-03, after the fix: PASSED (2 instances, 1 PC).** On turn 3, Hungary (general 187) and Lesser Poland (208) each joined by the button. Both PCs ran both `crusade_join` messages, and both tracers show `mk_bundle_army_crusade` on forces 187 and 208, in the same order. The user confirmed it works in game.
  - **No join dilemma while the path is on.** One offered before is still answered, and `Crusade_Join_MP_Choice` re-checks (a joined faction isn't eligible).
- With the path off, nothing changes (PUI-1).
- `MP_SEND_PROTOCOL` goes to 4.
- **As in SP, the button ignores the dilemma's snoozes:** a faction that answered "Not this Crusade." or "Not for 5 turns." while the path was off can join by the button once it's on.
- **Dilemma joins are recorded too:** the dilemma path (`Crusade_Join_MP`) now also puts the leader's army into `CHARACTERS_ON_CRUSADE`. So once the path is on, that army's button can't give it the bundle a second time (found in review; MP only).
- **Status:** DONE (2026-11-03) | Confidence: MEDIUM. The same proven pattern as Decisions (passed in game), with every check from model state. Not seen in game yet.
- **Fix:**
  - `mechanics_pope_crusades.lua`: `Crusade_Join_MP_Click_Path`, `Crusade_Join_MP_Click_Allowed` and `Crusade_Join_MP_Click`, registered as `crusade_join` in MP. `Crusade_Join_Faction` is split out of `Crusade_Join_MP` (unchanged steps). `FactionTurnStart_Crusade_Join_MP` returns while the path is on.
  - `mechanics_pope_ui.lua` (now in `src`): `Add_Pope_UI_MP_Listeners`, `CharacterSelected_Pope_UI_MP`, `OnComponentLClickUp_Pope_UI_MP`.
  - `mechanics_pope.lua`: the MP branch registers them.
  - The mock finds force generals by cqi.
- **Proof:** `tests/mechanics/pope/crusade_join_mp_send_test.lua`, 12 tests:
  - the clicked army's bundle and the faction's join, identical on both machines with equal saves
  - a second army joins with its bundle only
  - stale or invalid clicks dropped: already joined, not the sender's turn, one unit, a garrison, another faction's army, no crusade, an unknown or dead general, an old crusade
  - the client's own click
  - no dilemma with the path on; with it off, the dilemma, and the button sends nothing
  - a pending dilemma answered after a click does nothing more
  - an inactive button sends nothing
  - a dilemma join is recorded
  - the button's visibility; SP unchanged

  The PUI-1 and CRUS tests still pass.
- **Review (separate agent):** no desync, no SP change beyond PUI-6, no save change. Fixed from it: the dilemma join recorded, the inactive-button send, more tests. Accepted, as for Decisions and Annex: reading `MP_Send_Available()` at the turn start (the Limits window of `mk1212_mp_send.md`).
- **In-game:** not yet tested (`TEST_CAMPAIGN.md` turn 3).

### PUI-6 LOW — 1212 never clears `CHARACTERS_ON_CRUSADE` (the same on every PC)
- **Where:** `original/campaigns/main_attila/mechanics/pope/mechanics_pope_ui.lua:10` declares it, and `:349` appends each army that joins. It is saved and loaded (`:878`, `:885`). No 1212 code removes an entry or resets the list when a crusade ends.
- **Effect:** in SP, an army that joined one crusade shows its join button inactive in every later crusade, so that army can't join again (other armies can). MP with the button (PUI-5) does the same, as SP is the baseline. It's deterministic.
- **Decided (user, 2026-11-03):** "if a crusade ends that CHARACTERS_ON_CRUSADE list should get wiped until a new crusade begins". This is a deliberate SP change (bug fix).
- **Fix:** `mechanics_pope_crusades.lua` sets `CHARACTERS_ON_CRUSADE = {}` in `End_Crusade` and in `Begin_Crusade`. The second clears a stale list from a save made after a crusade ended before this fix. The saved key and format are unchanged.
- **Proof:** `tests/mechanics/pope/crusade_join_mp_send_test.lua`, "PUI-6" (MP and SP, at the end and at the start).

### PUI-2 HIGH — Recruiting crusader units from a UI click
- Where: `:369-447`. `cm:add_unit_to_force` at `:379`, the cap decrement `CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS[unit_name]` at `:387` (saved at `mechanics_pope_crusades.lua:1038`), plus `TriggerShortcut("auto_merge_units")` (`:413`) and `SimulateClick` (`:435`, `:442`, `:547`, `:551`) driven by `TimeTrigger` (`:516-567`).
- Why it desyncs: The unit is added and the cap decremented only on the clicking machine. The caps table then diverges and is saved differently on each machine.
- Fix direction: use a synced UI-trigger event for the recruit action, and keep the caps per faction in synced state.
- **Status:** DONE with TWASE (2026-11-03), still off in MP without it | Confidence: MEDIUM. The same proven pattern as Decisions (passed in game), with every check from model state and caps per faction. Not seen in game yet. Before: OPEN, off in MP by decision (user, 2026-10-30).
- **Plan (user, 2026-11-03; TWASE_PLAN phase 6, step 4):** with TWASE on every PC (`MP_Send_Available()`), recruitment works in MP as in SP.
  - **Separate caps per faction** (user: "obviously they should have separate caps because they are separate factions"). The new saved table `MP_CRUSADE_RECRUITED` (faction → unit → number recruited this crusade, save key `MP_CRUSADE_RECRUITED`, `faction|unit|n;`) is reset when a crusade begins. A faction has 1212's cap for the crusade (`CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS`, which MP never decrements) minus what it has recruited. `Crusade_Recruit_Units_Left(unit, faction)` gives that. In SP it returns 1212's single table, so SP is unchanged.
  - **The click** on a unit card in the crusader panel sends `MP_Send("crusade_recruit", {character, unit, crusade})`. The click changes no state.
  - **On every PC, `Crusade_Recruit_MP_Click(sender, data)`** (`mechanics_pope_crusades.lua`) checks from model and saved state that:
    - it's the current crusade, active, and the sender's turn
    - the character is the sender's and leads an army that is in `CHARACTERS_ON_CRUSADE` and stands in a region of Catholic majority (when SP's `button_crusaders` shows)
    - the army has fewer than 20 units
    - the unit is one of this crusade's, and the sender has some left

    Then it does SP's part, `cm:add_unit_to_force(unit, force cqi)`, and counts it for the sender.
  - **UI:**
    - `Add_Pope_UI_MP_Listeners` also creates SP's panel and shows `button_crusaders` for an army on crusade in a Catholic region. The panel's open, close, cards and counts are SP's own functions, reading the local faction's units left. All UI only.
    - After a recruit, the handler queues a 0 s timer on the sending PC only. Through it, the panel's counts and the army's unit list are refreshed outside the command processing.
    - **One deliberate difference:** SP refreshes the army list either by firing the "auto merge" shortcut, which issues a real merge command, or by re-selecting the army's row. MP always re-selects the row (UI only), so the script never puts a command of its own into the queue. The SP code is moved into `Crusader_Recruitment_Refresh_Army_UI(allow_merge)` unchanged, and SP calls it with the merge allowed.
  - Without the path, nothing changes (off in MP).
  - `MP_SEND_PROTOCOL` goes to 5.
  - **SP parity (found in review):** as SP shows `button_crusaders` only then, the button and the handler also require a Catholic faction and an army of more than one unit. SP's excommunication check (`HasValue` on a table keyed by faction) never blocks anything in SP, so MP doesn't add one.
  - **The rest of SP's panel UI in MP:** the panel closes when another panel opens, and refreshes after a disband (UI only).
- **Fix:**
  - `mechanics_pope_crusades.lua`: `MP_CRUSADE_RECRUITED` with `Save_MP_Crusade_Recruited` / `Load_MP_Crusade_Recruited` (keys sorted), `Crusade_Recruit_Units_Left`, and `Crusade_Recruit_MP_Click`, registered as `crusade_recruit` in MP. Reset in `Begin_Crusade`.
  - `mechanics_pope_ui.lua`: the MP listeners for the crusaders button, the cards, panel close, the refresh timer (`TimeTrigger_Pope_UI_MP`), panel opened and unit disbanded. The cap reads go through `Crusade_Recruit_Units_Left`. `Crusader_Recruitment_Refresh_Army_UI` is SP's refresh, moved unchanged.
  - The mock adds `has_region` and unit strength (real API).
- **Proof:** `tests/mechanics/pope/crusade_recruit_mp_send_test.lua`, 9 tests:
  - a recruit on both machines with equal saves, the shared cap untouched in MP
  - caps per faction: one faction using a unit up leaves the other's
  - dropped alike on every machine: not on crusade, 20 units, non-Catholic region, another faction's army, not the sender's turn, no crusade, a foreign unit, a faction no longer Catholic, an old crusade
  - save and load, old saves, reset at a new crusade
  - path off: nothing sent; the refresh queued on the sending PC only
  - the button's visibility, including a lone general
  - the refresh never fires auto-merge in MP and fires it once in SP
  - SP unchanged
- **Review (separate agent):** no desync, no SP change, no save change. Fixed from it: the Catholic and army-size parity (MEDIUM), the panel-open and disband UI, the merge test. Accepted: near 20 units, two messages in flight could both pass the check before the engine updates the unit list. The result is the same on every PC (LOW).
- **In-game:** not yet tested (`TEST_CAMPAIGN.md` turn 3).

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
