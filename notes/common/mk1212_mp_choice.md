# common/mk1212_mp_choice.lua (new, MP fixes submod)

**MP status:** ACTIVE in SP and MP, loaded by `common/main.lua` (src). The `DilemmaChoiceMadeEvent_MP_Choice` listener is registered in `Common_Initializer`. Used by: the crusade join (1212's own `mk_dilemma_crusades_join[_city]` since S-009), the region kingdoms, Byzantium, Rome, annexation, Decisions and Pope money.
**Purpose:** blocker 1, phase 2 (`notes/BLOCKER1.md`). It gives any feature a synced path from a player's choice to game state:
- `MP_Choice_Register(dilemma_key, handler)` runs when the feature's script loads.
- `MP_Choice_Offer(faction, dilemma_key, data)` runs from a model event. It issues `cm:trigger_dilemma` and stores the offer with explicit keys.
- When `DilemmaChoiceMadeEvent` arrives for that faction and dilemma, the pending offer is removed and the handler gets `(faction, choice, data)`. `choice` is 0-based. Other dilemmas (e.g. 1212's own) are ignored.

## Usage

```lua
MP_Choice_Register("mpfix_dilemma_key", function(faction_name, choice, data) ... end); -- at load
MP_Choice_Offer(faction_name, "mpfix_dilemma_key", {vassal = "mk_fact_croatia"});     -- in a model event
```

**Snoozing (MPC-1):** a dilemma registered with `snoozable = true` has four choices. FIRST is the feature's own, SECOND/THIRD ask again in 1/15 turns (`MP_CHOICE_SNOOZE_TURNS`), FOURTH never asks again. The library keeps the snooze (saved as `MP_CHOICE_SNOOZED`) and refuses offers until then. `MP_Choice_Clear_Snooze` lifts a timed snooze early (e.g. the requirements were met again), never a "never". The handler still gets every answer. A feature can pass its own `{[choice index] = turns or MP_CHOICE_NEVER}` as `snoozable` instead of `true`.

## Design rules (from PLAYBOOK U1)
- **Only offer from model events.** An offer from a click handler would issue the dilemma on one machine only. The library cannot check where it is called from, so each feature's tests must.
- **`data` holds explicit keys only** (faction/region keys as strings without `; | , =`). Never UI globals or `cm:get_local_faction()`. Faction keys and data are validated, and the data is copied at offer time. Anything invalid raises an error.
- **Dilemma keys must start with `mpfix_`.** Our own DB records only, so a 1212 or vanilla dilemma can never be taken over by accident.
- **MPC-3 (S-009, 2026-11-27): one of 1212's own dilemmas is taken over only by name.** `MP_Choice_Register_1212(key, handler)` takes an `mk_` key and no snooze. The offer, pending, no-duplicate, own-turn and lost-offer rules are the same. An answer with no pending offer is not reported (1212's listeners may answer it themselves, e.g. a dilemma 1212 issued before the load), so the feature must keep 1212's own listener from applying the same answer in MP. Used by the crusade join (`notes/mechanics/pope/mechanics_pope_crusades.md`, CRUS-14). Proof: `tests/common/mk1212_mp_choice_test.lua`, the two S-009 tests.
- **Human factions only, during their own turn.** An offer to an AI faction, or to a human outside its own turn (1212's saved `FACTION_TURN`), returns false. AI factions keep 1212's automatic paths.
- **Unmatched answers are reported.** An answer to an `mpfix_` dilemma with no pending offer raises a `script_error` (an `SERR` line in tracer logs) instead of vanishing.
- **Pending offers are saved** as `MP_CHOICE_PENDING` (`faction|dilemma|turn|k=v,...;`, data keys sorted), so a reload or rejoin before the answer still applies it. Older saves load with nothing pending.
- **An offer stays pending until answered (MPC-2).** The engine queues dilemmas and delivers them late, so an unanswered offer is still on its way, and it is never triggered again. Handlers re-check their conditions, as the answer can come turns later. An offer unanswered for `MP_CHOICE_LOST_TURNS` (10) turns counts as lost: it is dropped with a `script_error` at that faction's turn start or next offer, so the feature can offer it again. Pope money does not: `POPE_MONEY_MP_ASKED` stays set until its favour streak ends.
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
- an unanswered offer stays pending and is not triggered again, across turns and a load;
- a late answer applies the first offer's data; two questions wait side by side; a lost offer is reported;
- AI factions refused;
- `mpfix_` and key validation;
- data copied;
- unregistered handler dropped with a script error;
- identical save strings whatever the data insertion order;
- re-offer from a handler;
- a lost offer does not block a new one.

## Depends on
Q6 (the choice reaches every machine with the same index). The SP dry run passed; the two-PC check is pending. 1212's own story dilemmas already rely on this in MP.

## Findings

### MPC-2 HIGH: a re-offer queues a second copy of the dilemma, and the player answers a stale one (not a desync)
- **Status:** FIXED (2026-10-31) | Confidence: MEDIUM
- **Fix:** `mp_choice_expire` (`src/campaigns/main_attila/common/mk1212_mp_choice.lua`) now drops an offer only after `MP_CHOICE_LOST_TURNS` (10) turns, with a `script_error`. Until then `MP_Choice_Offer` refuses, so there is one trigger per faction and dilemma. No change in the features: all 12 handlers (7 region kingdoms, Byzantium, Rome, annex, crusade, Pope money) already re-check their conditions when the answer arrives, the crusade join also checks the crusade number, and every offer site offers again at a later turn start, so a refused offer is not lost. After a lost offer Pope money is the exception (`POPE_MONEY_MP_ASKED`), and annexation can ask one turn later than the others, as it checks for a pending offer before the turn-start expiry may have run.
- **Proof:** `tests/common/mk1212_mp_choice_test.lua` (the MPC-2 tests: no second trigger across turns or a load, late answers, two questions side by side, a lost offer, identical on two machines); the 7 region-kingdom tests now assert one trigger over two turns.
- **Confidence reason:** MEDIUM. The cause is in the logs and the fix removes it, but it assumes an unanswered offer is still in the engine's hands. 9 of 9 triggers on 2026-10-31 were delivered, and queued copies survived a reload. Not seen: a save with a dilemma on screen and unanswered, the game's resync, or the engine refusing a `cm:trigger_dilemma` (its result is not read). In those cases the dilemma might not come back, and that question stays silent for 10 turns, where the old code retried the next turn; for annexation that holds up all of that master's vassals, and a crusade could end in that time. The 10-turn fallback has not run in game. If a queue ever takes longer, a stale copy can still arrive, and its answer is reported and dropped, as before the fix. A save from before the fix keeps its queued copies: those still arrive once.
- **In-game:** not yet tested.
- Where: `src/campaigns/main_attila/common/mk1212_mp_choice.lua`, `mp_choice_expire` as it was (dropping any offer from an earlier turn), called from `MP_Choice_Offer` and `FactionTurnStart_MP_Choice`, reached from every feature that offers at each turn start.
- What: the expiry assumes an offer not shown by the next turn start was lost. The engine in fact keeps it: `cm:trigger_dilemma` goes into a queue per faction, first in first out, delivered at most one per turn, and the queue survives a save and reload. So each turn's re-offer added a copy.
- Seen 2026-10-31 (2 instances, 1 PC): Lesser Poland's triggers kingdom T3, crusade T3, Bulgaria T4, crusade T4, Bulgaria T5, crusade T5, crusade T6 were delivered in that order on T3, T4, T5, T6, T8, T9 and T10 (none on T7). The longest wait was 4 turns. In the run reloaded from turn 7, copies triggered before the save still arrived.
- Effect: both PCs agree, so no desync, but the answer to a stale copy is dropped: Hungary's "Never" on Croatia (T6), Lesser Poland's "Not for 15 turns" on Bulgaria (T8). A "Never" can also be followed by the same question again.
- Decisions: the pending offer is the gate, per faction and dilemma, released by the answer (`DilemmaChoiceMadeEvent`, Q6). `DilemmaIssuedEvent` is not used: it has been the same on both PCs so far (Q12), but `CLAUDE.md` keeps it from driving state, and the answer already proves the dilemma was issued. It is not one question per faction: one feature's repeated "Not yet" would starve the others of a turn, while the engine's queue is fair.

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
