# mechanics/pope/mechanics_pope_ui.lua
**MP status:** PARTLY ON. Rebased on 1212 25.11.26 (S-010, 2026-11-27). With TWASE on every PC, the "Join crusade" army button (PUI-5), crusader recruitment (PUI-2, PUI-7) and, since S-014, the conclave panel's vote act in MP through MP_Send (`Add_Pope_UI_MP_Listeners`). Since S-013 the College of Cardinals panel opens in MP too, each player's own, and its actions go through MP_Send. Since S-009 every Catholic human is also asked with 1212's own join dilemma at its own turn start, with or without TWASE (CRUS-14). The rest of the Pope UI (`Add_Pope_UI_Listeners()`) runs in SP only, as in 1212 (`original/campaigns/main_attila/mechanics/pope/mechanics_pope.lua:53-56`). The file is `require`d unconditionally (`mechanics_pope.lua:19`), so its save/load callbacks (`:875-887`) run in MP too, and they carry `CHARACTERS_ON_CRUSADE`.
**Purpose:** The "Join crusade" army button, the crusader-unit recruitment panel, mission and tooltip text tweaks, and an unfinished Pope-election and College-of-Cardinals panel.

## S-013: the College panel in MP (2026-11-28)
- **Opening:** `Add_Pope_UI_MP_Listeners` creates the panel, and `OnComponentLClickUp_College_Pope_UI_MP` (`:328`) opens and closes it from `button_pope`, selects rows and the Pope, and runs the crusade target panel. Everything it shows reads `cm:get_local_faction()`, so each player sees their own cardinals, pensions and options; none of it changes state. The hover tooltips of the panel and the Pope button run in MP too. Another panel opening closes it, as in SP.
- **Acting:** where upstream's click acts (`Click_College_Pope_UI`, `OnComponentLClickUp_Crusade_Pope_UI`), MP sends instead: `college_approach`, `college_pope`, `college_assassinate` (`College_Send_Pope_UI`, `:363`) and `college_crusade` (`:1546`). Outside the player's own turn or without TWASE on every PC the status line says why and nothing is sent (`College_MP_Reason_Pope_UI`, `:353`; checked again when the crusade target is confirmed, where the crusade panel stays open and shows the reason). The handlers are in `mechanics_pope_college.lua` (S-013 there); on the sender's PC they hand the outcome to `College_MP_Result_Pope_UI` (`:374`), which refreshes the list and shows the same outcome text as SP, or "Things changed..." for a dropped message.
- **SP:** every MP branch is behind `cm:is_multiplayer()`; the SP click path is upstream's (the SP test compares with `original/`).
- **Pope button (`mechanics_pope.lua:134`):** shown for a Catholic player in MP as in SP.

## S-010: rebased on 1212 25.11.26 (2026-11-27)
`src/` is now upstream's file (`original/.../mechanics_pope_ui.lua`, 2,400 lines: the College, conclave, crusade-request and spy panels, and the reworked join and recruitment) plus our MP block. SP runs upstream's code unchanged.

**The S-007 bridge is gone.** Upstream's `Open_Conclave_Panel_Pope_UI` and `Remove_Conclave_Panel_Pope_UI` replace the stubs, and `POPE_BUTTON_HIDDEN_POPE_UI` and its condition in `mechanics_pope.lua`'s `Pope_Button_Check` are removed. So the Pope button shows in SP as in 1212, and it stays hidden in MP (`Pope_Button_Check` is SP-only). The conclave runs in MP since S-014 (votes through `conclave_vote`, the ballot at a human turn start), and its panel opens there too (next section).

## S-014: the conclave panel in MP (2026-11-28)
- **Status:** DONE | Confidence: MEDIUM (fake UI tree only; the panel in MP not yet seen in game, S-018).
- **What it does:** with MP_Send on every PC, the panel opens at the local human's own turn start while the See is vacant and the human has votes, and closes at its turn end. Its rows come from the College's read-only `Peek_Conclave_Candidates_Pope_College()`, and the Curia's man from `CONCLAVE_VACANCY_NAME`. Confirm sends `Send_Conclave_Vote_Pope_College` with the ticked man's cardinal id, or `"curia"`. Decline sends nothing. In MP the panel never calls `Cast_Conclave_Vote_Pope_UI` or `Resolve_Pending_Conclave_Pope_College`. The design and proof are in `notes/mechanics/pope/mechanics_pope_college.md` (S-014).
- **Fix (`src/.../mechanics_pope_ui.lua`):**
  - `Add_Pope_UI_MP_Listeners`: `FactionTurnStart_Pope_UI_MP` and `FactionTurnEnd_Pope_UI_MP` (`:280-293`). The hover listener also takes the conclave panel's buttons.
  - `Can_Vote_Conclave_Pope_UI_MP`, `Conclave_Turn_Start_Pope_UI_MP` (`:362-373`). `OnComponentLClickUp_Pope_UI_MP` gives the conclave panel its clicks first (`:376`).
  - `Build_Conclave_Panel_Pope_UI` (`:2184-2211`), `OnComponentLClickUp_Conclave_Pope_UI` (`:2405-2440`) and the Confirm tooltip: an MP branch (`CONCLAVE_PANEL_MP_VOTE`, `CONCLAVE_PANEL_PARTIES`). `Send_Conclave_Vote_MP_Pope_UI` (`:2388`). SP takes none of these branches.
- **UI-only state:** `CONCLAVE_PANEL_MP_VOTE` and `CONCLAVE_PANEL_PARTIES` are per PC, never saved, and read by nothing in the model. The panel's close timer runs on its own PC only.

**Re-applied, MP only (`Add_Pope_UI_MP_Listeners`, registered by `mechanics_pope.lua`'s MP branch):**
- `CharacterSelected_Pope_UI_MP`: the join and crusaders buttons, as before (PUI-5, PUI-2). It shows the join button only when the path is on and the model rule `Crusade_Join_MP_Click_Allowed` holds. UI only.
- Hover: upstream's `OnComponentMouseOn_Pope_UI` for `button_join_crusade` and, while the crusader panel is open, for any component. The old `"_crusader"` filter never matched, because the game sends the hover for a component inside the card (upstream `:401-410`).
- `OnComponentLClickUp_Pope_UI_MP`:
  - **Join:** sends `crusade_join` with the selected army's cqi when `Crusade_Join_MP_Click_Allowed(local faction, army)` holds. The synced handler `Crusade_Join_MP_Click` (S-009) does what upstream's button does (`:459-490`): `Get_Crusade_Army_Bundle_Pope_College()` on that army, the realm joins on its first army with the excommunication lifted, and +`CRUSADE_ARMY_JOIN_FAVOUR_GAIN` favour for each army.
  - **Recruit:** the card is found with upstream's `Get_Crusader_Card_Pope_UI(context.component)` (`:521-545`) and goes to upstream's `Recruit_Crusader_Pope_UI` (`:549`). Its MP branch, after upstream's own checks (fewer than 20 units, places left), sends `crusade_recruit` and returns: no unit is added and no cap is changed on the click. The handler `Crusade_Recruit_MP_Click` (PUI-2) adds the unit and counts it for the sender.
  - **Panel:** `button_crusaders` fills and opens the panel, and the same buttons close it, as before.
- `TimeTrigger_Pope_UI_MP`: `Crusader_Recruit_MP_Refresh`, queued by the handler on the sending PC only, refills the cards with that faction's counts and refreshes the army's unit list through upstream's `Click_Army_Row_Pope_UI` / `Hide_Units_Dropdown`. Unlike SP, it never uses the auto-merge shortcut. Other timers go to upstream's `TimeTrigger_Pope_UI`.
- Panel opened closes the crusader panel; panel closed and unit disbanded use upstream's handlers.
- **Per-faction counts:** the card count, the card's greyed state, the hover tooltip and `Recruit_Crusader_Pope_UI`'s check read `Crusade_Recruit_Units_Left(unit, local faction)`. In SP that returns 1212's `CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS[unit]`, so SP reads the same values.
- PUI-6 (`CHARACTERS_ON_CRUSADE` wiped at each crusade's start and end) is in `mechanics_pope_crusades.lua` and unchanged.
- `MP_SEND_PROTOCOL` is 15: `crusade_recruit` now comes from upstream's card lookup.

**Protocol (AC3):** a peer on an older protocol (14, S-015's) announces itself, and the announcement check (`MP_Send_Available`, `notes/common/mk1212_mp_send.md`) refuses it, so the path is off on every PC. Neither the join button nor the cards send, and joining keeps 1212's dilemma (CRUS-14). As that note's design rules say, receivers don't re-check the path: an older pack never sends while the protocols differ.

**Proof:** `tests/mechanics/pope/crusade_join_mp_send_test.lua` ("S-010 AC1": the clicked army's bundle and the favour are identical on both machines, saves equal) and `tests/mechanics/pope/crusade_recruit_mp_send_test.lua`. In the recruit test the click now comes from the card's icon, under a `<unit>_crusader` card that only reports `NewState`, as in game. Its tests:
- "S-010 AC2": the unit, `MP_CRUSADE_RECRUITED` and the saves are identical on both machines.
- "S-010 AC3": an older-protocol peer, with nothing sent or changed.
- "S-010 SP": Join and three card clicks equal the new `original/`, call for call, draw for draw, caps and `CHARACTERS_ON_CRUSADE`.
- The PUI-2 and PUI-5 tests still pass.

`tests/mechanics/pope/mechanics_pope_test.lua` "S-010": the Pope button shows in SP, as in `original/`, and is hidden in MP. Against the old copy, AC2, AC3, the SP test, the Pope-button test and five PUI-2 tests fail. AC1 passes on both, because the join path was already right.

**Confidence:** MEDIUM. Mocks only. The card lookup is upstream's own, and the click path is the one PUI-5 proved on the rig for Join.

**In-game:** not yet tested (S-018: recruit a crusader card in MP on both PCs).

### PUI-7 HIGH (MP) — Our MP card click never matched a crusader card
- **Where:** our old `OnComponentLClickUp_Pope_UI_MP` sent `crusade_recruit` only when `context.string` contained `"_crusader"` and the clicked component's state was `active`.
- **Why it failed:** as 1212 25.11.26 found for SP (`original/.../mechanics_pope_ui.lua:516-520`), the game sends the click for a component inside the card, and the `<unit>_crusader` card's only state is `NewState`. Every MP recruit click was silently dropped. No desync, but recruiting never worked in MP. The same kind of state check had broken the join button before (PUI-5 rig fix).
- **Status:** FIXED (S-010). The click goes through `Get_Crusader_Card_Pope_UI` and `Recruit_Crusader_Pope_UI`, as in SP. Confidence MEDIUM (mocks only).

## Findings
Line numbers in the findings below (except PUI-7) point into 1212's earlier file, from before 25.11.26. The S-010 section above gives the current ones. PUI-5's "the recruitment cards keep their `active` check" no longer holds: see PUI-7.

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

### PUI-8 HIGH (U1, R1) — Opening the College panel drew from the model RNG and saved a roll on one PC only
- **Seen:** rig 2026-11-28 14:04 (2 instances, 1 PC), turn 10: Pisa's `L ComponentLClickUp string=button_pope` on Player2 was followed by Player2-only `R 1000,nil 464` and `R 1000,nil 714`. From there the two PCs' `R` lines differ for the rest of turn 10 and into turn 11 (they realign later: the draws were consumed in a different order, not lost), and Player2's saved `CONCLAVE_TIE_ROLL` was `mk_fact_hungary,714,;mk_fact_castile,464,;` while the Host's was empty from turn 10. World hashes stayed equal, so it was a latent desync, not yet a visible one.
- **Cause:** `Populate_College_Panel_Pope_UI` (`mechanics_pope_ui.lua:1790`) called `Get_Conclave_Candidates_Pope_College()` without `read_only`. That runs `Prune_Pope_College` (releases cardinals) through `Get_Members_Pope_College`, and the party sort calls `Get_Tie_Roll_Pope_College` (`mechanics_pope_college.lua`: `cm:random_number(1000)` into saved `CONCLAVE_TIE_ROLL`) for every pair of realms equal on cardinals, favour and regions. Hungary and Castile tied, so the click on one PC drew twice. `College_MP_Result_Pope_UI` (the sender's own refresh after an MP action) calls the same populate.
- **Status:** FIXED (2026-11-28) | Confidence: MEDIUM
- **Fix:** in MP the panel lists `Peek_Conclave_Candidates_Pope_College()` (read only: it prunes virtually and reads `CONCLAVE_TIE_ROLL`, 0 where nothing was rolled). SP keeps upstream's call. So that the panel and the ballot agree on which tied realms stand, the draws are made on a synced path: `FactionTurnStart_Pope_College` calls `Roll_Conclave_Ties_Pope_College()` (`Get_Conclave_Candidates_Pope_College(true, true)`: the same list, with the draws made) at every human's turn start while the See is vacant, in MP only. The draws then exist before any panel is drawn on a human's turn, and `Hold_Conclave_Pope_College` finds them already made. Between elections the panel shows a preview with zero rolls for ties (the rolls are cleared at every election, so no preview could be exact).
- **Audit (nothing else in the UI changes state in MP outside an `MP_Send` handler):** `Populate_College_Panel_Pope_UI` (fixed; callers: panel open `:1749`, `College_MP_Result_Pope_UI`, the SP action branches); the conclave panel's MP branch already peeked (`Build_Conclave_Panel_Pope_UI`; its `voting` branch with `Get_Conclave_Candidates_Pope_College()` is SP only, since `mp_vote = voting and cm:is_multiplayer()` takes the MP branch first); `Get_Approach_Pope_College`, `Get_Pope_Approach_Pope_College`, `Get_Pope_Assassination_Pope_College`, `Get_Crusade_Request_Pope_College`, `Get_Crusade_Targets_Pope_College`, `Get_Curia_Candidate_Pope_College`, `Count_*`, `Get_Votes_Needed_Pope_College`, `Is_Sede_Vacante_Pope_College`, `Get_Spy_Papal_Problem_Pope`: read only (no `random_number`, no writes; read in full). Click handlers: `Click_College_Pope_UI` acts only after `cm:is_multiplayer()` returns through `College_Send_Pope_UI`; the crusade confirm sends `college_crusade`; `button_join_crusade` in MP sends `crusade_join`; the SP-only branches (`Assassinate_Pope_Pope_College`, `Approach_*`, `Cast_Conclave_Vote_Pope_UI`, `Request_Crusade_Pope_College`, `Join_Crusade_Crusades`, `Add_Pope_Favour`) are in `Add_Pope_UI_Listeners`, which `mechanics_pope.lua:62-67` registers only in SP. `Get_Priest_Cardinal_Target_Pope_College` and `Intercede_Pope_College`, the other callers of the pruning `Get_Members_Pope_College()`, are reached from skill and turn-start events, not the UI.
- **Proof:** `tests/mechanics/pope/conclave_mp_test.lua`, "A1 MP": opening the College panel (button_pope twice, plus a direct populate) on one PC only, with the Pope seated, during the vacancy and after the election, gives equal `m.log`, `m.draws` and saved state to a session where nobody opens it (red before: 2 extra `random_percent` draws and a saved roll); the draws exist before the ballot; a tie made during one human's turn is drawn at the next human's turn start (red without `Roll_Conclave_Ties_Pope_College`); SP still draws when the panel opens.
- **Confidence reason:** the cause is the logged one and the test reproduces the exact draws; MEDIUM because the added turn-start draws are new MP behaviour (same on every PC, tested on two machines) and the UI is faked in the tests.
- **In-game:** not yet tested. A rig log should show no `R` line after a `button_pope` click, and equal `CONCLAVE_TIE_ROLL` on both PCs at every snapshot.

## Safe local-only uses
- `CharacterSelected_Pope_UI` `:183-221`: `get_local_faction()` (`:203`) only sets button visibility.
- `OnComponentMouseOn_Pope_UI` `:231-297`: `get_local_faction()` (`:234`, `:249`, `:261`) only sets tooltip text.
- `OnPanelOpenedCampaign_Pope_UI` `:473`: `get_local_faction()` only sets dilemma button states. The dilemma choice itself goes through `DilemmaChoiceMadeEvent`, which is a model event.
- `RefreshPopeElectionPanel` `:858`: `math.random(8)` only decides how many flag icons to draw. It is UI-only, and the panel is never opened because `POPE_ELECTION_PANEL_OPEN` is never set to true. It still advances the Lua `math.random` stream locally, which only matters if some other code uses `math.random` for state.
- The panel create, open, close and refresh functions and `TimeTrigger_Pope_UI` are UI-only, apart from the `TriggerShortcut` and `SimulateClick` calls tied to PUI-2.

## Dependencies
- `LAST_CHARACTER_SELECTED` (`common/mk1212_common.lua:22,193`, local-only), the crusade globals in `mechanics_pope_crusades.lua`, `Add_Pope_Favour` / `Remove_Excommunication_Manual` (`mechanics_pope_favour.lua`), `UI_LOCALISATION`, `UpdateUnitInformationPanel`, `find_uicomponent_by_table`.
