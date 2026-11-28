# mechanics/pope/mechanics_pope_crusades.lua
**MP status:** ENABLED by the fixes pack (since 2026-10-30; rebased on 1212 25.11.26 by S-009, 2026-11-27), not yet tested in game on the new flow. 1212 only calls `Add_Crusade_Event_Listeners()` in SP (`original/campaigns/main_attila/mechanics/pope/mechanics_pope.lua`); our `src/` copy of `mechanics_pope.lua` registers it in MP too (S-007).
**Purpose:** Periodic crusades. Schedules them (the scripted Fifth on its date, later ones at random), warns a turn ahead, picks a target (scripted or weighted-random, or at a realm's request through the College), declares wars for AI Catholics and gives their armies in the target's lands the crusade bundle, spawns defensive armies, asks every Catholic player to join with 1212's per-city join dilemma, issues missions, and settles the end (rewards, region hand-overs, the Fifth's Cairo choice).

## S-009: rebased on 1212 25.11.26 (2026-11-27)
`src/` now starts from upstream's file (`original/.../mechanics_pope_crusades.lua`, 1,492 lines) and re-applies our MP layer only. Upstream's mechanics are taken as they are: the calendar-scaled scheduling and the preliminary warning (`Schedule_Next_Crusade_Crusades`, `Announce_Preliminary_Crusade_Crusades`, `:155-179`), the `Begin_Crusade(target, owner, requester)` requester (`:827`, called by the College's `Request_Crusade_Pope_College`), `Join_Crusade_Crusades` (`:990`), the per-city `mk_dilemma_crusades_join[_city]` (`:254`, `:1031`), AI crusade armies (`Join_AI_Crusade_Crusades`, `Update_AI_Crusade_Armies`, `:201-250`), crusades against excommunicated Catholics (`CURRENT_CRUSADE_TARGET_CATHOLIC`, `Is_Crusade_Winner`, `End_Crusade_Effects` `:1077`) and the two-choice Fifth Crusade Cairo settlement (`:569-629`).

**Adopted from upstream, ours retired:** CRUS-2 (upstream names the Jerusalem mission holder, `MISSION_TAKE_JERUSALEM_FACTION`, and `Complete_Fifth_Jerusalem_Mission_Crusades` checks it; our `Crusade_Jerusalem_Mission_Faction` is gone), CRUS-12 (S-008), and the old bugs listed under "Other" (region lists from 0, `FACTION_EXCOMMUNICATED` read as a map, the `:230` region/faction mix-up). Our old-MP-save schedule block is gone: upstream's load callback recomputes the scripted start turn (`:1480-1490`), and `Begin_Crusade` sets `NEXT_CRUSADE_START_TURN` to the turn it begins, so a late start still runs its full `CRUSADE_DURATION` (25).

**Retired with the old flow:** PUI-1's `mpfix_crusade_join_<n>` dilemmas (four choices, a field army required, a human target's human ally not asked; the rows under `src/db/*/mpfix_crusade_*`, their loc and `tools/gen_crusade_dilemmas.py`), `FactionTurnStart_Crusade_Join_MP`, `Crusade_Join_Faction`, and `PanelOpenedCampaign_Crusades_MP` (it greyed choices 3 and 4 of the old four-choice Cairo dilemma, which now has two). An old MP save with an `mpfix_crusade_join_<n>` offer still pending drops it with a `script_error` (no handler) and asks with 1212's dilemma instead.

**Re-applied (all MP branches; SP makes the same calls as `original/`):**
- CRUS-1: `Crusade_Mission_Key(defending)`. In MP `CURRENT_CRUSADE_MISSION_KEY` is always the attack key, the one `Join_Crusade_Crusades` gives a joining realm, and a human target gets the defence key (`CURRENT_CRUSADE_DEFENSE_MISSION_KEY`, saved). SP keeps upstream's `get_local_faction()` choice (`:933`).
- CRUS-3: `Crusade_Human_Factions` / `Crusade_Show_Message`: the reveal (`:874`), the preliminary warning, the aborted and end messages (`:474`, `:1089-1136`) go to every human in MP.
- CRUS-4: `Crusade_Target_Keys`, sorted in MP, for the target walk (`:1268-1292`).
- CRUS-5: in MP the Jerusalem hand-over waits for the next `FactionTurnStart` (`Crusade_Transfer_Jerusalem`; upstream's saved `FIFTH_CRUSADE_TRANSFER_PENDING` is the flag, no 0.5 s timer, `:118`, `:412`). An older Rebirth save's `CRUSADE_JERUSALEM_TRANSFER_PENDING` is read into it.
- CRUS-7: `Crusade_Set_Mission_Status` resolves every joined human on a win at a turn start (`:493`) or at a garrison, and on the timeout (`:509`, against a human target too); `MissionFailed` fails the other joined humans after the end.
- CRUS-8: in MP the local `DillemaOrIncidentStarted` no longer sets the saved `CRUSADE_END_EVENT_OPEN` (`:540`). It only drives 1212's SP panel code.
- CRUS-9: defence armies are killed queued at the next human turn start (`CRUSADE_DEFENSIVE_PURGE_PENDING`, `:1392`).
- CRUS-10: defence army experience uses Normal in MP (`:1371`).
- CRUS-11: `Crusade_Issue_Owned_Target_Dilemma`: the Cairo settlement (`:1210`) waits for the owner's own turn start in MP (`CRUSADE_OWNED_TARGET_DILEMMA_FACTION`, saved).
- Recruitment caps per faction (PUI-2): `MP_CRUSADE_RECRUITED`, `Crusade_Recruit_Units_Left`, `Crusade_Recruit_MP_Click` unchanged; reset in `Begin_Crusade`.
- PUI-5: `Crusade_Join_MP_Click` now pledges the army as upstream's button does (`original/.../mechanics_pope_ui.lua:459-490`): `Get_Crusade_Army_Bundle_Pope_College()` on that army, `Join_Crusade_Crusades(faction, true)` on its first army (with the excommunication lifted), +1 favour for every army (`CRUSADE_ARMY_JOIN_FAVOUR_GAIN`). `MP_SEND_PROTOCOL` 13. PUI-6 (`CHARACTERS_ON_CRUSADE` wiped at each start and end) stays. The UI side is S-010 (`mechanics_pope_ui.md`: upstream's UI file, with recruiting on `Get_Crusader_Card_Pope_UI`, PUI-7; `MP_SEND_PROTOCOL` 15).

### CRUS-14 HIGH (M1, L1) — Every human is asked to join at once, outside their own turn
- Where: `Offer_Crusade_To_Players_Crusades` (`:1031-1045`) triggers the join dilemma for every Catholic player from `Complete_Crusade_Start_Crusades`, i.e. at the turn start of whichever human begins the crusade.
- Why it breaks MP: the other humans get a dilemma outside their own turn. Their answer is synced (`DilemmaChoiceMadeEvent`, Q6), but a dilemma that is never shown leaves `CRUSADE_PLAYER_INVITATIONS` at 1 for good, and nothing asks again.
- **Status:** FIXED in MP (S-009, 2026-11-27). Confidence: MEDIUM.
- **Fix:** in MP `Offer_Crusade_To_Players_Crusades` and every human turn start call `Crusade_Offer_Join_MP`: a realm that `Is_Offered_Crusade_Crusades` and has no answer gets 1212's own dilemma for the target (`Get_Join_Dilemma_Crusades`) through `MP_Choice_Offer`, which only shows it during that realm's own turn (`FACTION_TURN`). The keys are registered with `MP_Choice_Register_1212` (MPC-3, `notes/common/mk1212_mp_choice.md`) and carry the crusade number. The answer is applied once, by the MP_Choice handler (`Crusade_Join_MP_Choice` → `Answer_Join_Dilemma_Crusades`, upstream's own body), which drops an answer to an earlier crusade; in MP `DilemmaChoiceMadeEvent_Crusades` leaves join dilemmas to it. An offer lost for 10 turns (MPC-2) is asked again. Joining and refusing do what 1212 does (war, peace lock, mission, +2 favour, excommunication lifted; refusing −3).
- **MP difference kept (PUI-1 decision, user 2026-10-30):** without the TWASE click path (`MP_Send_Available()` false) a realm that joins through the dilemma also pledges its leader's army, as the button would (bundle, `CHARACTERS_ON_CRUSADE`, +1 favour), because no army button works then. With the path on, armies are pledged with the button, as in SP.
- **Proof:** `tests/mechanics/pope/mechanics_pope_crusades_test.lua`, "S-009 MP: each human gets 1212's join dilemma at its own turn start…", "…applied once, by MP_Choice…", "…an earlier crusade's offer…", "…not shown again; once lost…", "who is asked", "…pending across a save and load…", "without the click path…", the requester test; `tests/mechanics/pope/crusade_join_mp_send_test.lua` (offered with the path on and off; an answer after a click does nothing more).
- **Confidence reason:** MEDIUM. Model-only and saved, on the MP_Choice pattern that passed in game; 1212's own join dilemmas are not yet seen in MP. Reading `MP_Send_Available()` in the answer is the accepted Limits window of `mk1212_mp_send.md`.
- **In-game:** not yet tested.

### CRUS-15 HIGH (U1) — The crusade's start completes on a UI event
- Where: the first crusade plays the intro movie and completes its start (`Complete_Crusade_Start_Crusades`: start messages, the target's mission, the requester joining, the join offers) when `PanelClosedCampaign` reports `event_movie_panel` (`:950-952`); a save made with the movie open completes on `LoadingScreenDismissed` (`:355-358`).
- Why it desyncs: both are local UI events, at a different moment on each PC (or never, on a PC whose player doesn't close the movie in time).
- **Status:** FIXED in MP (S-009, 2026-11-27). Confidence: MEDIUM.
- **Fix:** in MP `Begin_Crusade` plays the movie and completes the start at once, at the same model point on every PC: the first human turn start of the start turn (or the synced handler that asks for it, S-013). `Complete_Crusade_Start_Crusades_MP` sends the start message to every human `Should_Announce_Crusade_Start_Crusades` names (or the requester), and triggers the defence mission for a human target. A save with the start still pending completes it at the next human turn start. Neither UI listener is registered in MP.
- **Proof:** "S-009 MP: a crusade starts at the first human's turn start on both machines, complete, with no UI event involved", "…a later crusade, with no intro movie…", "…a save made while the start was still pending…".
- **Confidence reason:** MEDIUM: mocks only. The movie plays on every PC at that turn start (as before, user 2026-10-30), and the dilemmas may queue behind it.
- **In-game:** not yet tested.

### CRUS-16 LOW (MP only) — A deferred Cairo question whose owner has lost Cairo
- Where: CRUS-11's deferral sets `FIFTH_CRUSADE_OUTCOME_FACTION` at the end (`:1208`), but asks at the owner's own turn start. If the owner no longer holds Cairo by then, upstream's answer would be refused (`Can_Offer_Fifth_Cairo_Settlement_Crusades`, `:580`) and `Is_Fifth_Crusade_Aftermath_Pending_Crusades` would block every later crusade.
- **Status:** FIXED in MP (S-009). At that turn start the question is asked only if `Can_Offer_Fifth_Cairo_Settlement_Crusades` still holds; otherwise the settlement is released (`FIFTH_CRUSADE_OUTCOME_FACTION = "nil"`) and the realm makes peace with the target, as `End_Crusade_Effects` does for a crusader that can't be offered it. SP asks at once, so it can't happen there. Confidence: MEDIUM (mocks only).
- **Proof:** "S-009 MP: an owner who has lost Cairo by its turn is not asked…", "…a deferred Cairo question survives a save and load…".

**Proof for the whole rebase:** `tests/mechanics/pope/mechanics_pope_crusades_test.lua` (69 tests, the College loaded as `mechanics_pope.lua` requires it): two-machine tests with different local factions and `math.random` seeds compare logs, model draws and saves for the start, the warning, missions, joining, AI armies, a crusade against an excommunicated Catholic (won, and ended by reconciliation), both Cairo choices and the Jerusalem push, every end, battles, ancillaries, defence armies, leaving and reloads; 18 SP scenarios equal `original/` (the start after the movie and after the loading screen, joining and refusing, won, against the player, both timeouts, defence armies, both Cairo choices, the Jerusalem hand-over, both excommunicated endings, a random crusade). `tests/lib/mock_cm.lua` gained `m.set_region_owner` for captures.
**Confidence:** MEDIUM. Everything is proven against mocks; the new flow has not run in an MP game. Still unverified in game: the list under the old status block below (mission events, `create_force` and region transfers at an AI turn, the queued kill with `true, true`), plus 1212's join and Cairo dilemmas in MP and AI crusade bundles applied at AI turn starts.
**In-game:** not yet tested (S-018).

## Findings

### CRUS-1 HIGH — The local faction decides the crusade mission key and who gets the defence mission
- Where: `original/campaigns/main_attila/mechanics/pope/mechanics_pope_crusades.lua:679-693` (`Begin_Crusade`).
- What: `if CURRENT_CRUSADE_TARGET_OWNER == cm:get_local_faction()` picks between the defender and attacker mission key. That key is stored in the saved global `CURRENT_CRUSADE_MISSION_KEY` (`:1027`), and `cm:trigger_mission(CURRENT_CRUSADE_TARGET_OWNER, ...)` is called only in the defender branch.
- Why it desyncs: Host = target owner A, client = B. The host triggers the defence mission for A and stores the defence key. The client does not trigger it and stores the attack key. The mission sets then differ, and every later `MissionFailed_Crusades` (`:534`), `override_mission_succeeded_status` (`:212,476`) and `MissionIssued` cancel (`:522-525`) compares against a different key on each machine.
- Fix direction: branch on `owner:is_human()`, and keep separate saved keys for the attack and defence missions.

### CRUS-2 HIGH — Jerusalem capture uses the local faction for peace and mission success
- Where: `mechanics_pope_crusades.lua:484-495` (`CharacterEntersGarrison_Jerusalem`), lines `:488-489`.
- What: When any Catholic character garrisons Jerusalem, `Make_Peace_Crusades(cm:get_local_faction())` and `cm:override_mission_succeeded_status(cm:get_local_faction(), ...)` run.
- Why it desyncs: The host makes peace for faction A and marks A's mission succeeded. The client does the same for faction B. That is a direct model divergence: different peace treaties. It is also wrong in SP if an AI takes Jerusalem.
- Fix direction: use `context:character():faction():name()` and check that this faction holds the Jerusalem mission.

### CRUS-3 HIGH — Shroud reveal and message events addressed to the local faction
- Where: `:595` `cm:make_region_seen_in_shroud(cm:get_local_faction(), CURRENT_CRUSADE_TARGET)`. `show_message_event(cm:get_local_faction(), ...)` at `:188, :661, :671, :703, :713, :723, :739`.
- What: Each machine reveals the target and posts the event only to its own faction.
- Why it desyncs: Shroud visibility is per-faction model state. The host reveals the region for A and the client for B, so the two models differ. UNVERIFIED whether Attila treats `make_region_seen_in_shroud` and `show_message_event` as synced model commands. If they are, this desyncs. If they are local-only, it is harmless. The author's own SP-only gate on shroud reveal at `mechanics_pope.lua:156` suggests the author found shroud reveal unsafe in MP.
- Fix direction: loop over all human factions (`is_human()`) and address each one explicitly.

### CRUS-4 HIGH — `pairs()` order over string-keyed tables drives `random_percent` draws and the target choice
- Where: `GetCrusadeTarget_Crusades` `:854-905`: `pairs(CRUSADE_REGIONS)` (`:857`), `pairs(valid_targets)` (`:874`, `:878` with `cm:model():random_percent` at `:884`) and the max-weight tie-break (`:893-898`). `CRUSADE_REGIONS` has several equal weights (`mechanics_pope_lists.lua:114-133`: seven at 2500, three at 500, two at 250).
- What: A cumulative-probability walk is done in hash order. Both the number of RNG draws and the returned key depend on iteration order.
- Why it desyncs: Lua 5.1 hash order for string keys depends on the table's allocation and insertion history (e.g. `valid_targets` built incrementally). It is usually identical on identical binaries, but that is not guaranteed after reload or rejoin, where tables are built along different paths. If the order differs, the machines draw a different number of model RNG values, which shifts every later model random number, and they may pick a different crusade target, with different wars and spawned armies. The cumulative algorithm is also not a correct weighted pick.
- Fix direction: iterate over a sorted key array (`ipairs`), and do one weighted draw.

### CRUS-5 HIGH (UNVERIFIED timing) — Region transfer driven by a real-time `TimeTrigger`
- Where: `cm:add_time_trigger("Transfer_Jerusalem_Crusades", 0.5)` at `:272` and `:490`, handled at `:1012-1016` (`Transfer_Region_To_Faction(JERUSALEM_REGION_KEY, JERUSALEM_KEY)`).
- What: The ownership of Jerusalem changes 0.5 s of wall-clock time after the trigger.
- Why it desyncs: The transfer lands at a different model point on each machine, e.g. before or after the next AI action that reads ownership of the region.
- Fix direction: do the transfer synchronously, or defer it to a model event (next `FactionTurnStart` / `FactionTurnEnd`).

### CRUS-6 HIGH (UNVERIFIED) — `cm:random_number` for crusade timing and ancillaries
- Where: `:86`, `:199`, `:824` (`NEXT_CRUSADE_START_TURN`), `:461-462` (ancillary chance and pick in `CharacterTurnStart_Crusades`, `force_add_ancillary` at `:465`).
- Why it would desync: The same open question as PFAV-1: is `cm:random_number` model-synced? If not, start turns and ancillaries differ per machine.
- Fix direction: use `cm:model():random_percent` or a model-RNG wrapper.

### CRUS-7 MEDIUM — Crusade-end checks and messages assume a single human
- Where: `FactionTurnStart_Pope_Crusades` human branch `:147-162` and `:210-226`. End-of-crusade handling in `End_Crusade` `:785-806`.
- What: The preliminary message (`:152`) goes only to the first human whose turn starts, because `NEXT_CRUSADE_MESSAGE_TURN = -1` is set right after (`:161`). Win, abort and timeout are evaluated on the first human's turn, and `override_mission_succeeded_status(faction_name, ...)` (`:212`, `:224`) only marks that human's mission. Other humans who joined are not resolved, except for "aborted" (`:790-792`). `Cutscene_Play` at `:654` plays on every machine during a human's turn. Whether that blocks the other player's input is UNVERIFIED.
- Why it breaks MP: The extra humans' crusade missions are left dangling, or are failed or cancelled inconsistently. Who gets the notice depends on turn order.
- Fix direction: loop over all joined human factions when resolving, and send messages to every human Catholic faction.

### CRUS-8 MEDIUM — `CRUSADE_END_EVENT_OPEN` is set by a model event, cleared by UI, and saved
- Where: set in `DillemaOrIncidentStarted_Crusades` `:282-286`; cleared only in `mechanics_pope_ui.lua:484` (`PanelOpenedCampaign`, local only); saved at `:1024`.
- Why it breaks MP: `DillemaOrIncidentStarted` is itself local (MP session 2026-10-29), so the flag is also only *set* on the crusader's PC. Only the machine that opens the events panel clears the flag, so the saved value differs per machine. Today it only affects UI button state, but per-machine saved state is a reload hazard.
- Fix direction: set it where the dilemma is triggered (a model event) and clear it on `DilemmaChoiceMadeEvent`.

### CRUS-9 LOW (K1) — Unqueued kills of the defensive forces
- Where: `mechanics_pope_crusades.lua:1006` kills the crusade defensive forces with `kill_character(..., true, false)`, not through the command queue. Same kind of kill as POPE-6; only relevant once crusades run in MP (PLAYBOOK K1).

- **Before S-009 (history; the S-009 section above is current):** the fixes below were made on 1212's earlier crusade file.
- **Status (CRUS-1..5, 7..11):** FIXED in MP (2026-10-30). Crusades run in MP: `Add_Crusade_Event_Listeners` is no longer SP-only (`src/.../mechanics/pope/mechanics_pope.lua`). Every change is an MP branch or gives the same calls in SP.
- **Fix:**
  - CRUS-1: in MP, `CURRENT_CRUSADE_MISSION_KEY` is always the attack key, and the new saved `CURRENT_CRUSADE_DEFENSE_MISSION_KEY` is set when the target owner is human. `MissionFailed` only checks the attack key: `End_Crusade` fails the defence mission itself, and a check there could re-enter it. The defence mission runs 21 turns and the timeout 20, so it cannot fail first.
  - CRUS-2: the new saved `MISSION_TAKE_JERUSALEM_FACTION` names who took the mission. Old SP saves fall back to the local faction, who is the only possible holder.
  - CRUS-3: `Crusade_Human_Factions`: messages and the reveal go to every human in MP, to the local faction in SP.
  - CRUS-4: `Crusade_Target_Keys`: sorted in MP, `pairs()` in SP. 1212's walk itself is kept.
  - CRUS-5: in MP the Jerusalem transfer happens at the next `FactionTurnStart` (saved flag), not on a 0.5 s timer.
  - CRUS-6: needs no fix. `cm:random_number` is synced (settled in `notes/STATUS.md`).
  - CRUS-7: `Crusade_Set_Mission_Status` resolves every joined human in MP. Missions run 20 turns from when each human joined, so when the earliest fails, the others are failed right after `End_Crusade`. In MP the timeout also fails attack missions against a human target (a human can join against a non-allied human).
  - CRUS-8: in MP, `DillemaOrIncidentStarted` sets a local UI-only variable, not the saved flag. `PanelOpenedCampaign_Crusades_MP` greys out the impossible choices on the answering PC, as the SP panel code does.
  - CRUS-9: in MP the defence armies are killed at the next human turn start, queued. The kill's second argument stays `true` (`kill_character(x, true, true)`), as TDD's army kills do.
  - CRUS-10: in MP, defence army experience uses Normal.
  - CRUS-11: `Crusade_Issue_Owned_Target_Dilemma`.
  - Old MP saves: crusades never ran, so `NEXT_CRUSADE_START_TURN` is -1, which would start one at once. On load it gets 1212's schedule, or the current turn if that has passed, so the 20-turn timeout (`==`) still works.
- **User decisions (2026-10-30):** the intro cutscene plays in MP and is checked in game. `cm:play_sound` in `Cutscene_Play` carries 1212's own comment that it "can desync". The crusade bundle goes on the leader's army only, and recruitment stays off in MP (`mechanics_pope_ui.md`, PUI-1, PUI-2).
- **Proof:** `tests/mechanics/pope/mechanics_pope_crusades_test.lua`: two-machine determinism tests, with different `math.random` seeds, for every listener and path that runs in MP (turn start, join, battles, ancillaries, defence army spawn, mission events, religion change, region transfers, leaving), a reload-against-continuous comparison, and SP compared against `original/`.
- **Confidence:** MEDIUM. Everything is proven against mocks only. Unverified in game:
  - `MissionFailed`, `MissionIssued`, `CharacterEntersGarrison` and `CharacterParticipatedAsSecondaryGeneralInBattle` as events on both PCs at the same point. `CharacterEntersGarrison` was identical in the 2026-10-30 logs, and it drives `End_Crusade` here.
  - Whether a mission override fires `MissionFailed` at once.
  - `make_region_seen_in_shroud` for both humans.
  - `create_force` at an AI turn start (the defence armies), and `Transfer_Region_To_Faction` at an AI turn.
  - The queued kill with second argument `true` (Q11 proved `false, true`).
  - The cutscene: besides `cm:play_sound`, closing the movie panel runs `cm:override_ui("disable_event_panel_auto_open", false)` from a local event, at a different moment on each PC (`mk1212_campaign_cutscenes.lua:67`). It is probably UI only.
  - `possible_christian_faction ~= owner` (`End_Crusade`) compares faction objects. The mock returns the same object for both, and the engine may not, which decides whether the owned-target dilemma is reached at all.
- **In-game:** not yet tested (test campaign turns 2-3 and 8, `notes/TEST_CAMPAIGN.md`; the crusade's end is not forced).

### CRUS-10 HIGH — Defence army experience follows each player's difficulty
- Where: `original/campaigns/main_attila/mechanics/pope/mechanics_pope_crusades.lua:985-998` (`Crusade_Defense_Force`).
- What: `difficulty_level()` is per player (Q2), so each PC would award a different experience level to the same general.
- Fix: as WW-1, MP always uses Normal. Status block above.

### CRUS-12 LOW — A later religion change re-runs the end of a crusade
- Where: `original/.../mechanics_pope_favour.lua:562-563`: `CURRENT_CRUSADE_TARGET_OWNER` keeps its value after a crusade, so that faction turning Catholic later calls `End_Crusade("aborted")` again: a false message, and `NEXT_CRUSADE_START_TURN` re-rolled. The same on every PC.
- Status: FIXED in MP (`CRUSADE_ACTIVE` required). SP keeps 1212's behaviour.
- **Since S-008 (2026-11-27): fixed upstream, ours retired.** 1212 25.11.26 no longer calls `End_Crusade` from `FactionReligionConverted_Pope` (`original/.../mechanics_pope_favour.lua:1234-1236`); the crusade's own conversion listener ends it, and only while it is active. Proof: `tests/mechanics/pope/mechanics_pope_crusades_test.lua`, "MP: after a crusade, the old target owner turning Catholic does not end it a second time", on upstream's code.

### CRUS-13 LOW — 1212 calls `allied_with` on a character, so the crusade battle trait check fails (the same on every PC)
- **Status:** FIXED (2026-11-28) | Confidence: HIGH. Not a desync. Seen again 2026-11-28 14:04 (2 instances, 1 PC), identical on both PCs: 62 `SERR` from turn 11 (the Fifth Crusade active), `mechanics_pope_crusades.lua:979` in `CharacterCompletedBattle_Crusades` and in `CharacterParticipatedAsSecondaryGeneralInBattle_Crusades`. It is 1212's own bug (`original/.../mechanics_pope_crusades.lua:671`, the same in SP). It is the `character:allied_with` call below, not the rebels.
- **Fix:** `character:faction()` takes the call, through `Allied_With_Crusade_Target_Crusades(faction)` (a faction with no `allied_with`, like the rebels' object, counts as not allied). So that the fix does not hand the mujahid trait to every realm that wins any battle anywhere, the branch now ends with `else return;`: in 1212's code the error stopped the listener for every realm that is neither on the crusade nor the target or its ally, and that is kept. What changes (SP too): an ally of the target owner now gets `mk_trait_crusades_mujahid` for beating a crusader, as the code intends, where before the error stopped it. The same helper guards the two `pending_battle:...:faction():allied_with` lines against a faction object that lacks the method (the rebels' object has no `has_home_region`; whether it has `allied_with` is not known).
- **Proof:** `tests/mechanics/pope/mechanics_pope_crusades_test.lua`, "E1" (the rig's error reproduced at `:979` by a Hungary-vs-Sweden battle; no trait for an unrelated realm from either event; the target's ally gets the trait only against a crusader; a battle against the rebels' object). The test's fake character no longer has an `allied_with` method.
- **In-game:** not yet tested. A rig log from turn 11 should show no `allied_with` `SERR`.
- **Where:** `original/campaigns/main_attila/mechanics/pope/mechanics_pope_crusades.lua:404`, in `CharacterCompletedBattle_Crusades`, also reached from `CharacterParticipatedAsSecondaryGeneralInBattle`. It's unchanged in `src`, line 647 of commit `2ed00e0`.
- **What:** `character:allied_with(...)`. `allied_with` is a faction method, so the call raises "attempt to call method 'allied_with' (a nil value)" whenever a battle reaches that branch: the character isn't the target owner, and none of the earlier branches matched. The listener stops there, so crusade battle traits (`Check_Trait_Crusade_Battle_Victory`) aren't given in those battles. EH-1 keeps the error from stopping other listeners.
- **Fix direction:** `character:faction():allied_with(...)`. This changes gameplay (traits would be awarded, in SP too), so it needs a decision and an SP regression test. Not urgent: the same on every PC.

### CRUS-11 MEDIUM — The owned-target dilemma can fire outside its faction's turn
- Where: `original/.../mechanics_pope_crusades.lua:802` (`End_Crusade`).
- What: the win can be noticed at another human's turn start (`:211-213`). In SP the only human is the one whose turn it is. In MP the dilemma would reach a player outside their turn.
- Fix: in MP it waits for that faction's turn start (saved). Status block above.

## Safe local-only uses
- Since S-009: `Crusade_Join_MP_Click` and `Crusade_Recruit_MP_Click` read `get_local_faction()` only to redraw the sender's own UI. The other `get_local_faction()` calls in `src/` are SP-only branches (`Crusade_Human_Factions`, the mission key, `Complete_Crusade_Start_Crusades`), or upstream's load fallback for an old SP save without the Jerusalem mission holder (`:1457-1464`), which an MP save can't reach: crusades never ran in 1212's MP, and Rebirth's MP saves always named the holder.

## Other (non-MP) bugs seen
Since 1212 25.11.26 all four are fixed upstream (S-009): regions from 0 (`:858`), `FACTION_EXCOMMUNICATED[...]` as a map (`:206`), the target-owner check (`:764`), and `Remove_Faction_From_Crusade` releases the peace lock whatever the faith (`:1331-1336`).
- `:579` iterates `region_list` from 1, so the owner's first region is skipped in `CURRENT_CRUSADE_TARGET_OWNED_REGIONS`.
- `HasValue(FACTION_EXCOMMUNICATED, faction_name)` at `:236`, `:246` (and `mechanics_pope_ui.lua:206`) treats a name-keyed map as a list, so it is always false.
- `:230` compares `faction_name == CURRENT_CRUSADE_TARGET`, which is a region key, so the check never matches.
- A joined faction that leaves Catholicism stays forbidden from peace with the target: `Remove_Faction_From_Crusade` only re-allows peace while it is still Catholic, and `End_Crusade` then skips it. The same in SP and MP, left as is.

## Dependencies
- `mechanics_pope_lists.lua` (`CRUSADE_REGIONS`, `SCRIPTED_CRUSADES_LIST`, unit lists), `mechanics_pope_favour.lua` (`Add/Subtract_Pope_Favour`, `FACTION_EXCOMMUNICATED`), `mechanics_pope_ui.lua` (`PopulateCrusaderRecruitmentPanel` called from `Begin_Crusade` `:592`, a UI call made inside model logic).
- `Transfer_Region_To_Faction`, `SpawnValidSettlement`, `Cutscene_Play`, `FACTIONS_TO_FACTIONS_VASSALIZED` (annex/vassal area), and `Add_Character_Nickname` (nicknames).
- `story/story_sicily.lua`, `story/story_ayyubids.lua` read and write `CRUSADE_ACTIVE` / `CURRENT_CRUSADE_FACTIONS_JOINED`.
