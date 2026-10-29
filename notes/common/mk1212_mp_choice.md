# common/mk1212_mp_choice.lua (new, MP fixes submod)

**MP status:** ACTIVE in SP and MP, loaded by `common/main.lua` (src). The `DilemmaChoiceMadeEvent_MP_Choice` listener is registered in `Common_Initializer`. Used by: Poland's kingdom formation (KPOL-2).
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
