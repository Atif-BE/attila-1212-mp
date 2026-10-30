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

## Safe local-only uses
- `CreateDecisionsPanel` (`:44-71`), `Create_Decisions_Map`/`Refresh_Decisions_Map` (`:73-169`, `get_local_faction` at `:144` only colours the map), `OnComponentMouseOn_Decisions_UI` (`:171-193`), `CloseDecisionsPanel` (`:255-293`), `Highlight/Unhighlight_Decisions_Button`: UI only.
- `FactionTurnEnd_Decisions_UI` (`:240-249`): on any human's turn end it closes the local panel. UI only; with 2 humans it may close a panel the other player has open (cosmetic).
- `DECISION_PANEL_OPEN` (`:9`) is local UI state, so it doesn't need saving.

## Dependencies
- `REGISTRY_DECISIONS`, `AVAILABLE_DECISIONS`, `PRIORITY_DECISIONS` (`mechanics_decisions.lua`), `Get_DFN_Localisation` (DFN), `highlight_component` (CA).
