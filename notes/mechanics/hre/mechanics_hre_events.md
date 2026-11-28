# mechanics/hre/mechanics_hre_events.lua
**MP status:** DISABLED — `mkHRE:Add_Event_Listeners()` is only reached from `Add_HRE_Listeners()` (`mechanics/hre/mechanics_hre.lua:31`) and `Replace_Emperor` (`mechanics_hre_factions.lua:787-790`). Both are SP-only (`mechanics/main.lua:28-34`). Save/load callbacks (`:447-463`) run in MP.
**Purpose:** Random dilemmas for a human emperor (border dispute, imperial immediacy, noble conflict, imperial diet), the text fix-ups for those dilemmas, and their choice outcomes.

## Findings

### HREV-1 HIGH — `cm:random_number` drives event timing and target selection
- Where: `:84`, `:127`, `:333`, `:402`, `:429`, `:438-441`.
- What: these pick the dilemma timer, which dilemma fires, and which HRE factions it targets. The outcomes then call `Set_Faction_State` and `Change_Imperial_Authority` (`:130-173`).
- Why it desyncs: the same UNVERIFIED RNG question as HREF-3. The argument order is also inconsistent: (max, min) at `:84, :127` and (min, max) at `:438`. Check the real signature in CA's `campaign_manager`.
- Fix direction: use a synced RNG.

### HREV-2 HIGH — RNG drawn inside a UI-only handler
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (no model draw is left on the panel path)
- **Fix:** In MP the panel picks its wording from the turn number. SP keeps its draw.
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_test.lua`, determinism and the SP baseline against `original/`. In-game: not yet (HRE is still off in MP).
- Where: `:277` (`cm:random_number(2)` inside `PanelOpenedCampaign_HRE_Events`, which only changes description text).
- What: the roll is drawn when the dilemma panel opens on the emperor's machine.
- Why it desyncs: `PanelOpenedCampaign` only fires on the machine showing the panel. If `cm:random_number` uses the synced model RNG, that machine draws one extra number and every later roll (votes, decrees, AI) differs from other machines. If it is unsynced, every other `random_number` use in this area is a desync instead (HREF-3). Either way something breaks.
- Fix direction: in UI code, use a non-model random source, or pick the variant deterministically, for example from the turn number.

### HREV-3 HIGH (was MEDIUM) — `DillemaOrIncidentStarted` catches every dilemma and incident, from any faction
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (relies on Q6; `MP_Choice` cannot hold 1212's own dilemma keys, so this is a small gate of its own)
- **Fix:** In MP `DillemaOrIncidentStarted` only sets a local, unsaved panel variable. The event key is set at the trigger on every machine, the timer is drawn at the answer, and no new event starts until the last is answered or lost (`MP_CHOICE_LOST_TURNS`). A late answer to a lost event changes nothing. Saved: `hre_mp_event_turn`.
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_test.lua`, determinism and the SP baseline against `original/`. In-game: not yet (HRE is still off in MP).
- Where: `:125-128`.
- What: there is no filter on event key or faction. Any dilemma or incident overwrites `hre_current_event` and redraws `hre_events_timer`.
- Why it breaks MP: with 2+ humans (or AI incidents, if the event fires for them), another faction's incident overwrites the HRE event key before the panel opens. The text fix-up then fails or shows the wrong text, and the timer redraws an extra RNG value. The model stays deterministic only if every machine sees this event. **Confirmed local-only** (MP session 2026-10-29: each PC saw only its own player's dilemma starts), so in MP `hre_events_timer` and the model RNG diverge. Raised to HIGH; a gate for enabling HRE in MP.
- Fix direction: filter on the HRE dilemma keys and on the emperor faction, and move the timer draw and `hre_current_event` to the model event that triggers the dilemma (or to `DilemmaChoiceMadeEvent`).

### HREV-4 MEDIUM — Listeners are registered more than once, and removal does not match
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (one registration on every machine)
- **Fix:** In MP the listeners register once, for any emperor. The turn-start handler checks for a human emperor. SP unchanged.
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_test.lua`, determinism and the SP baseline against `original/`. In-game: not yet (HRE is still off in MP).
- Where: `Add_Event_Listeners` is called again from `Replace_Emperor` whenever a human becomes emperor (`mechanics_hre_factions.lua:786-790`) without removing earlier ones. `Remove_HRE_Event_Listeners` (`:90-99`) removes `"FactionTurnStart_HRE_Events"`, but the registered name is `"FactionTurnStart_HRE_Events_Wrapper"` (`:40`). Nothing calls `Remove_HRE_Event_Listeners`.
- Why it breaks MP: each time a human takes the throne, duplicate handlers pile up, so the timer decrements twice and the choice outcomes apply twice. It is deterministic across machines, but a reloaded session starts with one handler while a session that kept running has several. Rejoin/reload then diverges from a session that never reloaded.
- Fix direction: register once, unconditionally, and check the emperor faction inside the handler.

### HREV-5 LOW � `PanelOpenedCampaign_HRE_Events` fails on Player2 only: a UI component lookup answers a boolean (recorded 2026-11-28, not fixed)
- Rig 2026-11-28 14:04, 8 `SERR` on Player2 only (Pisa, turn 10): `mechanics_hre_events.lua:318: attempt to index local 'option1_effect1_text_uic' (a boolean value)`. UI text only (the event dilemma's option texts), no model state, so not a desync. The file is in `src/`; the component was not found on that PC's panel, cause not known. Not fixed.

## Safe local-only uses
- `OnComponentMouseOnOrClick_HRE_Events` (`:175-182`) and most of `PanelOpenedCampaign_HRE_Events` (`:184-330`): only change tooltip and label text. Everything there is UI-only except the RNG draw at `:277` (HREV-2).

## Dependencies
- `Does_Faction_Border_Faction` (`common/mk1212_common.lua:596`), `Get_DFN_Localisation`, `mkHRE.event_dilemmas` (lists), `Set_Faction_State`, `Change_Imperial_Authority`.
