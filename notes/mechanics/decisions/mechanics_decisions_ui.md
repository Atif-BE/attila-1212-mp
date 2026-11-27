# mechanics/decisions/mechanics_decisions_ui.lua
**MP status:** ENABLED, view only (2026-10-29, DEC-UI-3). Originally DISABLED — `Add_Decisions_UI_Listeners()` is only reached via `Add_Decisions_Listeners()` (`original/campaigns/main_attila/mechanics/decisions/mechanics_decisions.lua:16-18`), which is SP-only (`mechanics/main.lua:32`).
**Purpose:** Decisions panel UI: lists decisions, shows tooltips and maps, and runs a decision's callback on click.

## Findings
### DEC-UI-1 HIGH — Decision callbacks (state-changing) run from a UI click with the local faction
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** in MP `OnComponentLClickUp_Decisions_UI` returns on a `_Decision_Button` click before the callback (no state change, button state untouched), and `OnComponentMouseOn_Decisions_UI` gives that button the tooltip "You will be asked at the start of your turn." (plain English text in the script, like 1212's own condition tooltips). SP unchanged.
- **Proof:** `tests/mechanics/decisions/mechanics_decisions_test.lua`: MP click runs no callback and leaves the lists unchanged; determinism: a machine that opens the panel, the map, hovers, clicks Accept, closes and ends its turn has the same `m.log`, `m.draws` and save as one that doesn't touch the panel; MP tooltip; SP click still runs the callback for the local faction.
- **In-game:** not yet tested
- Where: `original/campaigns/main_attila/mechanics/decisions/mechanics_decisions_ui.lua:214-224`: `REGISTRY_DECISIONS[decision_key].callback(cm:get_local_faction())` inside the `ComponentLClickUp` listener (`:26-32`).
- What: Callbacks include `DFN_Set_Faction_Rank` (rename + `FACTIONS_DFN_LEVEL`), kingdom formation in `kingdoms/*`, byzantium and pope. All of them change model state, and here they run on the clicking machine only.
- Why it would desync: host clicks "Found a Kingdom" → only the host renames its faction and updates DFN level, and Remove_Decision runs on the host only. The client's model and decision list differ from then on.
- Fix direction: Send (faction, decision_key) through a synced UI→model event and invoke the callback in its handler on all machines.
- Plan (user-decided UX, `notes/BLOCKER1.md`): there is no synced UI event in Attila, so in MP the panel is view only. Clicking a decision's accept button runs no callback; its tooltip reads "You will be asked at the start of your turn." The decision itself is taken through that faction's synced turn-start dilemma (`MP_Choice_Offer`, e.g. KPOL-2). SP unchanged.

### DEC-UI-2 MEDIUM — Panel lists every decision regardless of owner
- **Status:** FIXED (2026-10-29) | Confidence: HIGH (UI only)
- **Fix:** `Panel_Decisions` (SP: the list itself, as before; MP: the local faction's entries that have a `REGISTRY_DECISIONS` record, so a decision added in MP but registered only in SP can't break the panel) feeds `RefreshDecisionsPanel` and `CloseDecisionsPanel`. `FactionTurnEnd_Decisions_UI` closes the panel only on the local faction's turn end in MP.
- **Proof:** `tests/mechanics/decisions/mechanics_decisions_test.lua`: MP panel creates buttons for the local faction's decisions only; an unregistered entry is skipped without error; SP lists all; another human's turn end leaves the local panel open in MP.
- **In-game:** not yet tested
- Where: `RefreshDecisionsPanel` `:295-425` iterates all of `PRIORITY_DECISIONS`/`AVAILABLE_DECISIONS` without checking `[2]` (faction).
- What/Why: With 2+ humans, each player sees and can click the other's decisions. Multi-human assumption (see DEC-1).
- Fix direction: Filter by `cm:get_local_faction()` (UI-side) and re-check ownership in the synced handler.
- Plan: in MP, `RefreshDecisionsPanel` and `CloseDecisionsPanel` only use the entries whose faction is the local faction and that are registered (UI only; the lists themselves are identical on every machine). `FactionTurnEnd_Decisions_UI` only closes the panel on the local faction's turn end. SP unchanged.

### DEC-UI-3 — panel turned on in MP
- **Status:** ENABLED (2026-10-29) | Confidence: MEDIUM (UI code never run in an MP game before; 1212's panel layout and maps are unchanged)
- **Fix:** `src/.../mechanics/main.lua` MP branch calls `Add_Decisions_Listeners()`. Only Poland adds a decision in MP so far (KPOL-2); the other registrants are still SP-gated, so their decisions don't appear yet.
- **Proof:** `tests/mechanics/decisions/mechanics_decisions_test.lua`: `Mechanic_Initializer` runs the Decisions listeners in MP; the SP list of mechanics is unchanged.
- **In-game:** 2026-10-29, 2 environments (MP co-op, host Lesser Poland + Austria, tracer v6): the user opened the panel as Lesser Poland; it showed the decision with its tooltip. No `SERR` on either PC. Not yet reported: the other player's (empty) panel and the Accept message.
- Where: `original/campaigns/main_attila/mechanics/main.lua:30-32` (`Add_Decisions_Listeners` only in SP).
- Plan: also call `Add_Decisions_Listeners()` in the MP branch once DEC-1, DEC-UI-1 and DEC-UI-2 are fixed. Its listeners only touch UI in MP. MP saves already contain the (empty) decision lists.

### DEC-UI-4 — automatic decisions say so in MP
- **Decided (user, 2026-10-30):** in MP the rank-ups stay automatic, as their effect is only a rename (plus the rank number and a message); no bonuses or effect bundles. They are shown in the Decisions panel with 1212's own conditions, and the accept button says they happen automatically. (The Roman Empire was first kept automatic too; it became a synced choice, BYZR-4.)
- **Status:** DONE (2026-10-30) | Confidence: HIGH (UI text only)
- **Fix:** `src/.../mechanics/decisions/mechanics_decisions_ui.lua`: `MP_AUTOMATIC_DECISIONS` (`found_a_kingdom`, `found_an_empire`; `restore_roman_empire` was in it until it became a synced choice, BYZR-4) get the accept-button tooltip "This happens automatically once the conditions are met." in MP; the others keep "You will be asked at the start of your turn."; SP keeps 1212's "enact" text.
- **Proof:** `tests/mechanics/decisions/mechanics_decisions_test.lua`, "DEC-UI-4" tests (MP wording for both rank-ups, "asked at turn start" for Poland and the Roman Empire, SP unchanged).
- **In-game:** not yet tested.

### DEC-UI-5 — Accept acts at once in MP, through TWASE (TWASE_PLAN phase 6)
- **Plan:** when `MP_Send_Available()` (every human runs our TWASE build, `notes/common/mk1212_mp_send.md`), a click on an enabled, non-automatic decision's accept button sends `MP_Send("accept_decision", {decision = key})` instead of nothing. On every PC the handler `Decision_MP_Accept(sender, data)` (`mechanics_decisions.lua`) acts only if all of these hold, all model state:
  - it is the sender's turn (1212's `FACTION_TURN`, as `MP_Choice` offers require)
  - the decision is registered and not one of the automatic ones (DEC-UI-4)
  - the sender holds it enabled in the decision lists
  
  It then calls that decision's own synced handler, the one its turn-start dilemma uses (`MP_Choice` handler of `mpfix_<key>`), with choice 0. That handler re-checks the conditions and applies the decision exactly as the dilemma's first choice does. So the click and the dilemma share one code path.
- Every MP decision follows the same naming: `form_kingdom_poland` is asked by `mpfix_form_kingdom_poland`, and so on for the 10 decisions (7 region kingdoms, the Byzantine and Roman empires, Ask the Pope for money). A decision without such a handler is reported with a `script_error` and does nothing.
- **UI:** with the path on, the accept button shows 1212's SP tooltip (`decision_enact_decision`) and goes inactive after a click that was sent, as in SP. The panel refreshes when the decision lists change. With the path off, nothing changes: no send, and the "asked at the start of your turn" tooltip.
- **Snoozes:** a click is an explicit request, so it works even after the dilemma was answered "Never" or snoozed. Those choices only stop the pop-up (MPC-1).
- **A dilemma still pending when the click lands** (offered before the path came on) is answered later and handled by the same re-checking handler, which then finds the decision taken and does nothing.
- **Status:** DONE (2026-11-03) | Confidence: MEDIUM. The path is proven on the rig (TWASE_PLAN phases 4 and 5), and every gate and handler reads model state, all 10 handlers re-checking (review). But no click has gone through the panel in game yet.
- **Fix:**
  - `mechanics_decisions.lua`: `Decision_MP_Accept`, registered as the `accept_decision` action in `Add_Decisions_Listeners` (MP only). `MP_AUTOMATIC_DECISIONS` moved here from the UI file.
  - `mechanics_decisions_ui.lua`: the click and the tooltip.
  - `mk1212_mp_choice.lua`: `MP_Choice_Handler`.
  - `mk1212_mp_send.lua`: `MP_SEND_PROTOCOL` 2 (the new action).
  - `mechanics_pope_favour.lua`: `Update_Pope_Favour` enables or disables the MP entry per faction at once, as SP does (found in review). Before, an accepted entry looked active until the next turn start.
- **Proof:**
  - `tests/mechanics/decisions/mechanics_decisions_mp_send_test.lua`, 13 tests:
    - an Accept runs on both machines, and a watching machine changes nothing
    - path off: nothing sent
    - stale Accepts (not enabled, not the sender's turn, another faction's) dropped alike
    - automatic decisions never sent
    - a missing handler reported
    - snoozes don't block
    - tooltips, SP unchanged
    - Poland's and the Pope money's real decisions end to end: the kingdom formed, and 5000 gold paid once on both, with identical saves
    - every MP decision file's `mpfix_<key>` handler present
  - `tests/mechanics/pope/pope_money_mp_test.lua`: the mid-turn entry update.
- **Known, accepted:**
  - The Poland, Armenia, Italy and Spain handlers don't re-check the HRE emperor rule. An emperor elected after his entry was enabled can still form the kingdom by a click. SP's own click has the same gap, and it's deterministic.
  - A click dropped as stale leaves the clicker's button inactive until the panel reopens (UI only).
- **In-game:** passed on 2026-11-03 (MP co-op, 2 instances, 1 PC; host Lesser Poland, client Hungary). On turn 2 Hungary's "Ask the Pope for money" and Lesser Poland's "Form the Kingdom of Poland" were accepted from the panel and ran on both PCs in the same order: `treasury_mod mk_fact_hungary,5000` and the rename on both. No dilemma came. Through turn 3 all 7,280 tracer model lines and 42,264 game commands are identical, and every turn hash matches (`TEST_CAMPAIGN.md`). An earlier run's client left on an engine tick-data overflow, not a desync.

### DEC-UI-6 — no decision pop-ups while the panel acts (TWASE_PLAN phase 6)
- **Plan:** SP is the baseline. In SP a decision waits in the panel, with no pop-up. So with the path on, the 10 decision offers skip their turn-start dilemma: `Decision_MP_Offer(faction, dilemma, data)` returns false without offering when `MP_Send_Available()`, and otherwise calls `MP_Choice_Offer`. The answers still arrive for offers made before. Annexation and the crusade join keep their dilemmas: they aren't panel decisions.
- Risk (from `mk1212_mp_send.md`, Limits): `MP_Send_Available()` read in a model event differs between PCs only in the window after one PC's script state alone is new. A whole-session load is safe.
- **Status:** DONE (2026-11-03) | Confidence: MEDIUM. The decision is synced (the handshake ran identically on the rig), but no turn start with the path on has been seen in game. **Fix:** `Decision_MP_Offer` (`mechanics_decisions.lua`), used by the 10 decision offers. **Proof:** the DEC-UI-6 tests in `mechanics_decisions_mp_send_test.lua` (path on: no dilemma; off: the dilemma; a static check that the 10 files offer through it and that annexation and crusades keep `MP_Choice_Offer`), and the Poland and Pope money end-to-end tests. **In-game:** passed on 2026-11-03, 2 instances, 1 PC: no decision dilemma came on turn 2 on either PC (see DEC-UI-5).

### DEC-UI-7 — no decisions button flash (1212 25.11.26)
- **Status:** DONE (2026-11-27, S-003: adopted from 1212 25.11.26) | Confidence: HIGH
- **Fix:** `Highlight_Decisions_Button` is empty (`src/.../mechanics/decisions/mechanics_decisions_ui.lua:482-484`), as upstream's. The local-faction filter on the flash in `mechanics_decisions.lua` (`Highlight_Decision_For`) stays and now calls a no-op. UI only.
- **Proof:** `tests/mechanics/decisions/mechanics_decisions_test.lua`, DEC-1 MP and SP: enabling a decision flashes no button on any machine.
- **In-game:** not yet tested

## Safe local-only uses
- `CreateDecisionsPanel` (`:44-71`), `Create_Decisions_Map`/`Refresh_Decisions_Map` (`:73-169`, `get_local_faction` at `:144` only colours the map), `OnComponentMouseOn_Decisions_UI` (`:171-193`), `CloseDecisionsPanel` (`:255-293`), `Highlight/Unhighlight_Decisions_Button`: UI only.
- `FactionTurnEnd_Decisions_UI` (`:240-249`): on any human's turn end it closes the local panel. UI only; with 2 humans it may close a panel the other player has open (cosmetic).
- `DECISION_PANEL_OPEN` (`:9`) is local UI state, so it doesn't need saving.

## Dependencies
- `REGISTRY_DECISIONS`, `AVAILABLE_DECISIONS`, `PRIORITY_DECISIONS` (`mechanics_decisions.lua`), `Get_DFN_Localisation` (DFN), `highlight_component` (CA).
