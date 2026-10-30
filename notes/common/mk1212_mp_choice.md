# common/mk1212_mp_choice.lua (new, MP fixes submod)

**MP status:** ACTIVE in SP and MP, loaded by `common/main.lua` (src). The `DilemmaChoiceMadeEvent_MP_Choice` listener is registered in `Common_Initializer`. Used by: Crusade join (PUI-1), Poland's kingdom formation (KPOL-2).
**Purpose:** blocker 1, phase 2 (`notes/BLOCKER1.md`). It gives any feature a synced path from a player's choice to game state:
- `MP_Choice_Register(dilemma_key, handler)` runs when the feature's script loads.
- `MP_Choice_Offer(faction, dilemma_key, data)` runs from a model event. It issues `cm:trigger_dilemma` and stores the offer with explicit keys.
- When `DilemmaChoiceMadeEvent` arrives for that faction and dilemma, the pending offer is removed and the handler gets `(faction, choice, data)`. `choice` is 0-based. Other dilemmas (e.g. 1212's own) are ignored.

## Design rules (from PLAYBOOK U1)
- **Only offer from model events.** An offer from a click handler would issue the dilemma on one machine only. The library cannot check where it is called from, so each feature's tests must.
- **`data` holds explicit keys only** (faction/region keys as strings without `; | , =`). Never UI globals or `cm:get_local_faction()`. Faction keys and data are validated, and the data is copied at offer time. Anything invalid raises an error.
- **Dilemma keys must start with `mpfix_`.** Our own DB records only, so a 1212 or vanilla dilemma can never be taken over.
- **Human factions only, during their own turn.** An offer to an AI faction, or to a human outside its own turn (1212's saved `FACTION_TURN`), returns false. AI factions keep 1212's automatic paths. An offer made in another faction's turn could expire at the target's next turn start before being answered.
- **Unmatched answers are reported.** An answer to an `mpfix_` dilemma with no pending offer raises a `script_error` (an `SERR` line in tracer logs) instead of vanishing.
- **Pending offers are saved** as `MP_CHOICE_PENDING` (`faction|dilemma|turn|k=v,...;`, data keys sorted), so a reload or rejoin before the answer still applies it. Older saves load with nothing pending.
- **Expiry.** At a faction's turn start, its offers from earlier turns are dropped: a human must answer before ending the turn, so they are stuck (e.g. the dilemma failed to appear). Offers made during this turn start are kept, whatever the listener order. Each new offer also drops that faction's offers from earlier turns first, so a feature listener that runs before the library's turn-start listener is not blocked by last turn's unanswered offer.
- **No duplicate pop-ups.** A second offer of a dilemma already pending for that faction returns false and keeps the first offer's data.
- **The offer is removed before the handler runs,** so a failing handler cannot leave it pending. EH-1 keeps a handler error from stopping other listeners. A saved offer whose handler is not registered (e.g. the feature is off) is dropped with a `script_error`. A handler may make a new offer.

## Proof
`tests/common/mk1212_mp_choice_test.lua`:
- offer → dilemma → handler with the saved keys;
- other dilemmas or factions are ignored;
- two factions with the same dilemma are answered separately;
- duplicates are refused;
- a pending offer survives save/load;
- an old save loads with nothing pending;
- machines with different local factions apply the same answers;
- invalid data raises;
- `common/main.lua` wiring;
- expiry at the faction's next turn start (kept within the same turn);
- AI factions refused;
- `mpfix_` and key validation;
- data copied;
- unregistered handler dropped with a script error;
- identical save strings whatever the data insertion order;
- re-offer from a handler;
- a stale offer from an earlier turn does not block a new offer made before the expiry listener runs.

## Depends on
Q6 (the choice reaches every machine with the same index). The SP dry run passed; the two-PC check is pending. 1212's own story dilemmas already rely on this in MP.

## Findings

### MPC-1 MEDIUM: "Not yet" asks again at every turn start (UX, not a desync)
- **Status:** FIXED (2026-10-30) | Confidence: MEDIUM
- **Fix:** `MP_Choice_Register(key, handler, true)` makes a dilemma snoozable: SECOND/THIRD/FOURTH = ask again next turn / in 15 turns / never (`MP_CHOICE_SNOOZE_TURNS`). A table of choice index to turns (or `MP_CHOICE_NEVER`) sets a dilemma's own lengths, as the crusade join's 5-turn snooze does. The library saves `MP_CHOICE_SNOOZED` (`faction|dilemma|turn;`, -1 = never) per faction and dilemma, `MP_Choice_Offer` refuses while snoozed, `MP_Choice_Clear_Snooze` lifts a timed snooze (never a "never"), `MP_Choice_Snoozed_Until` feeds the MP Decisions tooltip (UI only). The 9 decisions opt in. Clearing: the 7 region kingdoms on their own mid-turn capture that completes the regions (`turn_start ~= true and had_regions ~= true`: the tracker global is shared, and other factions' captures and other candidates' turn starts overwrite it; review finding); Byzantium when a successor's turn start finds Constantinople not held; Rome when the Byzantine Empire's turn start finds the conditions unmet. Pope money stays non-snoozable. DB: THIRD/FOURTH choice and payload rows (ids 7712120-7712137) and loc.
- **Proof:** `tests/common/mk1212_mp_choice_test.lua` (15 turns, next turn, never survives clear and save, per faction and dilemma, non-snoozable ignored, clear, save/load and old saves, identical offers and save strings on two machines); each of the 8 kingdom tests and `tests/byzantium/byzantium_reconquest_panel_test.lua` (15-turn snooze, recapture asks, "never" holds after recapture, another faction's capture and another candidate's turn start do not end a snooze, one successor's "never" does not stop another); `tests/mechanics/decisions/mechanics_decisions_test.lua` (tooltip).
- **Confidence reason:** MEDIUM. The logic is model-only and saved, but our four-choice `mpfix_` dilemmas have not been shown in game (1212's own four-choice dilemmas work), and a choice index above 1 across two PCs is still unseen (Q6 saw 0 and 1). Regaining regions without a capture (diplomacy, trade) does not clear a 15-turn snooze; it is asked when the 15 turns run out.
- **In-game:** not yet tested.
- Where: every snoozable MP decision offers again at the human's next turn start after "Not yet": `src/campaigns/main_attila/kingdoms/kingdom_poland.lua:114-116` and the same in Armenia, Spain, Italy, the Golden Horde, the Ilkhanate and Persia; `kingdoms/kingdom_byzantium.lua:142-144`; `byzantium/byzantium_reconquest.lua:275-277`.
- What: the only "later" answer is "next turn". A player who wants to wait 30 turns has to dismiss 30 pop-ups. In SP the decision just stays in the panel.
- Why no other route: a click runs on one PC only, and script state (saved values included) is never exchanged between PCs, so "flip a saved switch from the button, read it at turn start" would issue the dilemma on the clicking PC only (PLAYBOOK U1). The other synced player orders (commandments, recruitment, construction, tax) cannot name a target and are unverified as MP events. The choice itself has to carry "when to ask again".
- Fix direction (user, 2026-10-30): every decision dilemma gets the same four choices: do it / "Not yet." (ask next turn) / "Not for 15 turns." / "Never.". The library keeps the snooze per faction and dilemma, saved, so every PC skips the same offers. Meeting the requirements again after losing them (a capture) clears a timed snooze and asks again (kingdoms at once, Byzantium and Rome at the next turn start). "Never" is permanent: nothing clears it, and the view-only MP panel cannot take the decision either. Ask the Pope for money (PFAV-7) keeps its two choices and its once-per-unlock rule.
