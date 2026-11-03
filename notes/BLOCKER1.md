# Blocker 1: a synced path from player choice to game state

Status (2026-10-29): Phase 0 test pack built (SP dry run passed; the two-PC check is pending). Phase 1 tooling done. Phase 2 library done (`common/mk1212_mp_choice.lua`, `notes/common/mk1212_mp_choice.md`). Phase 3, Decisions, started: Poland's kingdom formation done end to end (KPOL-2, dilemma `mpfix_form_kingdom_poland`). The MP Decisions panel is on, view only (DEC-1, DEC-UI-1..3). Phase 3 decisions done (every 1212 decision; snooze choices MPC-1). Annex Vassals done (ANNEX-1, 2026-10-30). Next: Pope crusade join.

**Features wanted back in MP (user, 2026-10-29):** Decisions, Annex Vassals, Crusades (join), Population, HRE. Buffer States, Region Trading, Occupation gifting and Change Capital stay SP-only.

**DB tables (explained to the user and approved, 2026-10-29):** our dilemmas are new rows in our own `mpfix_*` table fragments inside our fixes pack. 1212's tables, vanilla's, and anything on the PC stay untouched. Removing the pack removes them.

## The problem

Annex Vassals, Buffer States, Region Trading, Decisions, Occupation gifting, Pope UI/Crusades, Population UI, HRE and Change Capital all change game state straight from a button click (`ComponentLClickUp`). In MP only the clicking PC runs that handler, so the PCs diverge at once. That is why 1212 turns these features off in MP.

## What Attila offers (checked in `empire.retail.dll`, 2026-10-29)

| Channel | Present | Use |
|---|---|---|
| `UITriggerScriptEvent` / `TriggerCampaignScriptEvent` (later games' "send a click") | **No** | — |
| `trigger_dilemma`, `trigger_custom_dilemma`, `DilemmaIssuedEvent`, `DilemmaChoiceMadeEvent` | Yes | A player choice that the game itself sends to every PC (assumed; that is Q6) |
| `RecruitmentItemIssuedByPlayer`, `UnitTrained`, `UnitCreated` | Yes | React to native recruitment (a synced command) instead of the recruit click |
| `BuildingConstructionIssuedByPlayer`, `GovernorAssignedCharacterEvent` | Yes | Other native player actions, if ever useful |
| `UnitDisbanded` | No (1212's is a local custom event) | — |

A dilemma needs DB records in a pack: `dilemmas`, `cdir_events_dilemma_choice_details`, `cdir_events_dilemma_option_junctions`, `cdir_events_dilemma_payloads`, plus `.loc` text. 1212 adds its own as `mkscript_*` table fragments in `1-1212scripts.pack`, and our pack can add `mpfix_*` fragments the same way. RPFM's Attila schema is installed (`%APPDATA%/FrodoWazEre/rpfm/config/schemas/schema_att.ron`), so `packtool.py` can be taught to write DB tables and `.loc` files from text sources in the repo.

**Lead from TDD (2026-10-30, `notes/external/tdd/README.md`):** TDD's Nenya feature issues a dilemma straight from a click (`trigger_custom_dilemma` in the click handler) and applies the effect only in `DilemmaChoiceMadeEvent`, which its comment says runs on every client. If a dilemma issued on one PC shows its choice on both, any panel button could open a synced choice, a much better route than waiting for the next turn start. Untested by TDD in MP; the test pack's turn-13 probe (`u1_click_dilemma`) checks it. Until then the rule below (issue from a model event) stands. TDD's region gifting, which changes state from a click, carries its own "may cause desync" warning, and its comment confirms `cm:trigger_event` from a click never reaches the other player. *(Retired 2026-11-03: the test pack's `u1_click_dilemma` left with the move to TWASE, `TWASE_PLAN.md`.)*

**Lead (2026-10-31), a click through a native command:** `empire.retail.dll` has `SimulateClick` and `SimulateLClick`, and 1212 presses native buttons with them (SP only, e.g. `mechanics_region_trading.lua:271`). If a simulated click on a native button goes out as a normal game command, a script button on one PC could cause a model event on every PC, such as `RecruitmentItemIssuedByPlayer`, and the effect would be applied in that event's handler. The test pack's `sim_click_recruit` checks it (`notes/TEST_CAMPAIGN.md`), and logs the data and accessors of four candidate events.

**Result (2026-10-31, 2 instances, 1 PC): the click reaches every PC.** Both `SimulateClick` and `SimulateLClick` queued a unit. Six simulated clicks and two hand recruitments gave the same `RecruitmentItemIssuedByPlayer` count on both PCs, and all model lines match through turn 3, including the treasury drop. Still to do on two real PCs.

**But the event carries no data.** Its context offers only `string` (empty) and `type` (not yet read): no faction, unit or region. So it can only say "a recruitment happened during this human's turn". `GovernorshipTaxRateChanged` and `ResearchStarted` carry a faction, but they also fire for AI factions and at turn starts. The open questions: how to carry an action and target, and how to undo the signal (a queued unit costs gold).

**`BuildingConstructionIssuedByPlayer` is the best carrier so far (2026-10-31, 2 instances, 1 PC, by hand, turn 1 only).** Its context offers `garrison_residence`, so probably the region and, through it, the sender. Both humans started a building and cancelled it: the event came on both PCs, each faction's hash matched between its turn start and end (Pisa `ee0201fa`, Sicily `ce460305`), and both treasuries were unchanged (6000, 14000). So a build and cancel leaves no trace in what the tracer hashes, and refunds in full. The cancel logged the same component id as the build click, and fired no such event. Still to see: both steps made by simulated clicks, and turns after the signal. The test pack's `building_click` notes log a clicked card's UI path for that.

**The region is shared (2026-10-31, 2 instances, 1 PC, turn 1, by hand).** `context:garrison_residence():region():name()` gave the same value on both PCs: `att_reg_magna_graecia_rhegium` (Sicily, built and cancelled) and `att_reg_thracia_trimontium` (Latin Empire, built and kept, 9,000 gold). All model lines match into turn 2. So the event carries a target, and its owner is the sender.

**A script can build and cancel, but only while a real hover holds the popup open (2026-10-31, SP only, `sim_click_build`, log `..._mk_fact_sicily_20261031_053712.log`).**
- Worked, variant 3: the player's mouse held a slot's popup open (`visible=true`, 17 children). `SimulateClick` on a card fired `ComponentLClickUp` and `BuildingConstructionIssuedByPlayer` (`att_reg_italia_neapolis`), and `SimulateClick` on the card in `building_slot_5` 1.5 seconds later cancelled it. Sicily ended on 13000, as in the runs that built nothing.
- Ignored: a card in the hidden `popup_upgrades` (`visible=false`, 9-10 children), with no hover, with `SimulateMouseOn` on the card, with `SetVisible(true)`, and with `SimulateLClick`. No event, no `ComponentLClickUp`, nothing in a slot.
- `SimulateMouseOn` on a slot and on its contents did not open the popup. `SimulateMouseMove` is in the DLL and is untried.
- Reaching the slots: a walk of the panel by `^building_slot_` found none, for a reason not understood. `main_settlement_panel:Find("building_slot_" .. n)`, as in `mk1212_slots.lua`, works.
- Open: what a real hover sets that the script does not. Until that is known the channel needs the player's mouse on a slot, and the scripted build is unproven in MP. The hand-made build and the simulated recruitment are the MP results.

**Lead (2026-11-03), a queued script command sent from a click (Q14):** the engine's synced commands are named `CCQ_*` in `empire.retail.dll` (199 of them), and a few are script commands: `SCRIPTING_KILL_CHARACTER`, `SCRIPTING_CREATE_FORCE`, `SCRIPTING_CREATE_AGENT`, `SCRIPTING_APPLY_EFFECT_BUNDLE_TO_FORCE`, `SCRIPTED_HIDE_CHARACTER`, `SCRIPTED_UNHIDE_CHARACTER`. The kill results fit one model: a script command counts only on the PC that owns the turn. Unqueued, it runs at once on that PC alone (the client at a client's turn, the host at an AI turn, POPE-6). Queued, it goes through the synced queue and lands on every PC once (Q11). Vanilla's `create_force` waits for `ScriptedForceCreated` because a queued command does not run at once (`lib_campaign_manager.lua:1764-1775`). If the model holds, a queued command sent from a click on the PC that owns the turn reaches every PC: a script-only channel, with no native button and nothing a player can set off by accident. Its data would be what the event or the created force carries (the `create_force` id, the units). Untested: the test pack's `q14_queued_click` checks it (`TEST_CAMPAIGN.md`). *(Retired 2026-11-03 with the move to TWASE: `q14_queued_click` and `q15_relay` left the test pack.)*

**Q14 result (2026-11-03, MP co-op, 2 instances, 1 PC; host Genoa, client Sicily; turn 1): a queued command reaches every PC when the host sends it, and its id comes through as text. The client's sends ran nowhere.**
- Host, at its own turn: one click sent `create_force ... mpfix_q14_mk_fact_genoa_1,true,nil` from the host only. Both logs then show `ScriptedForceCreated` with `string=mpfix_q14_mk_fact_genoa_1` (accessors `string+type`), and the same new army in `D` lines (`force:303`, general 631, at 261,425). All `E`, `D`, `S`, `R` and `X` lines match, so no desync.
- Client, at its own turn: four clicks sent four `create_force` calls. Neither log has a `ScriptedForceCreated` for them, and Sicily's hash is the same at its turn start and end on both PCs (`ce460305`), so no army was made on either PC, not even the sender's. No desync.
- So the model above is wrong in one point: what counts is the host, not the turn's owner. A queued script command sent from the host goes to every PC; one sent from a client is dropped everywhere, which is safe. This fits the kills too: in the Q11 runs both PCs sent the queued kill, and the host's copy was the one that ran.
- `ScriptedForceCreated`'s `context.string` is the `create_force` id, so the host can send any text to every PC, at a moment it chooses.
- Same session, turns 2-3: a host send at the **client's** turn (turn 3, `sent_by=mk_fact_genoa turn_owner=mk_fact_sicily`) also reached both PCs (`ScriptedForceCreated string=mpfix_q14_mk_fact_genoa_3`, `force:319` in both). Client sends at the host's turn (turn 2, 2 clicks) and at its own (turns 2-3, 4 more) ran on no PC. Through turn 3 every `E`, `D`, `S`, `R` and `X` line matches (946, 3739, 555, 140, 356): no desync.
- 1212's own queued spawns (the Mongol armies, the crusade's defence armies) show their ids in `ScriptedForceCreated` on both PCs too, so the id as text is general, not a probe effect.
- So: the host can send at any turn; a client cannot send at all. One PC only: a two-PC session must confirm it.
- `q15_relay` on the rig (2026-11-03): no `multiplayer_chat` component exists in the campaign there, and the players cannot open a chat. **The chat is out as a relay:** the user reports the campaign chat is greyed out in Steam online sessions too. No 1212, vanilla or Sol Invictus script or layout touches it (neither 1212's `ui/campaign ui/layout` nor vanilla's mentions chat). The panel (`ui/common ui/multiplayer_chat`) is CA's chat-room system (rooms, friends, invites), sent through `CW_COPA_OnDemandChatRoom_*`, so the likely cause is that online service, which a mod cannot bring back.
- **No rename route either:** the region, settlement, unit and military-force script interfaces have no custom-name accessor (keys only, from the `empire.retail.dll` strings), so a client's rename is visible only in UI, not to a script.
- **Where this leaves Blocker 1:** the host can send any text to every PC (Q14); a client cannot, by any route found. Host actions can be instant; client choices keep the turn-start dilemmas. One lead for clients: `region:last_building_constructed_key` (region interface), with the building event's region, if it names a building a client has just started; that would be an order the player places by hand, not an invisible channel.
- **Route chosen (user, 2026-11-03): a synced script event in our own fork of TWASE** (Total War: Attila Script Extender, MIT, `rfuzzo/TWASE`; fork `Atif-BE/TWASE`, cloned beside this repo). TWASE loads as a proxy `winmm.dll`, has the game's Lua C functions resolved in `empire.retail.dll`, and hooks engine functions with Detours. The plan, after later games' `UITriggerScriptEvent`: a `twase` function issues an existing text-carrying player command (e.g. `CCQ_SET_UNIT_CUSTOM_NAME` on one of the sender's own units) with a marker prefix; a hook on that command's handler, which runs on every PC in lockstep, skips the rename for marked text and calls a Lua handler with the sender and the text. A client's own commands reach every PC (the recruitment probe), so any human can send. Cost: finding the command's issue and handler functions in the binary. Every MP player must run the same TWASE build; the pack must check `twase` and fall back to turn-start dilemmas. TWASE v1.4.0 is installed on the rig (both instances), not yet started.
- **The TWASE route works (2026-11-03, 2 instances, 1 PC): `twase.send` from the host or a client ran on both PCs, in order, and a handler changed the treasury identically on both** (`TWASE_PLAN.md`, rig tests 1-2). The carrier is `CCQ_SET_UNIT_CUSTOM_NAME` for unit id 0: a player command, so a client's reaches every PC, and a no-op for the engine on any PC. Next: phase 5, `MP_Send` in our pack.
- *(Retired 2026-11-03 with the move to TWASE; was:)* Next probe, `q15_relay` (`TEST_CAMPAIGN.md`): a client's request typed into the MP chat by script, read by every PC's script, and sent on as a queued spawn, which only the host's copy should run; then the marker army (`att_rom_cohors`) killed through the queue at `ScriptedForceCreated`, the same way.
- What it gives: a client's request only has to reach the host, by any route, even a slow one such as chat. The host then sends the queued command and every PC acts at the same point. If the request is lost, nothing happens anywhere, so there is no desync. The open parts: how a client's request reaches the host, a spawn that leaves no army behind (or a clean-up), and what the second accessor, `type`, holds.

Dilemma text is static: it comes from `.loc` files, so it cannot say "Annex Croatia?" at run time. Where the target varies, we generate one dilemma per possible target at build time (e.g. one per faction, named from 1212's own faction names).

## Decisions in MP: decided UX (user, 2026-10-29)

The user confirmed that MP shows a Decisions button but the panel is empty: `CreateDecisionsPanel()` runs from `Add_Decisions_UI_Listeners()`, which only the SP branch of `Mechanic_Initializer` calls, and `Register_Decision` is SP-only everywhere.
- **Panel:** exactly as in SP for viewing (decisions, conditions, maps). In MP the Accept button does not act. It shows "You will be asked at the start of your turn". A panel click cannot reach the other PC.
- **Taking a decision:** when a decision is available to a human, it is offered at that faction's turn start as a dilemma ("Do it now" / "Not yet") through `MP_Choice_Offer`. "Not yet" means it is offered again at the next turn start while still available.
- **Includes** "Ask the Pope for money" (favour 8+), which MP lacks today. **Decided (user, 2026-10-30): ask once when it unlocks;** "Not now" is not asked again until the favour has fallen to 7 or below and risen above 7 again (PFAV-7). Formations, rank-ups and the Byzantine/Roman restorations, automatic in MP today, become choices for humans. AI factions keep the automatic path.

## 1212 already uses this pattern in MP

`Story_Initializer` registers the Aragon, England, France and Hungary story events in SP and MP (`original/campaigns/main_attila/story/main.lua`). Each one calls `cm:trigger_dilemma(faction, key)` at that human faction's `FactionTurnStart` on a set turn. A `DilemmaChoiceMadeEvent` listener then changes state by `context:choice()`:
- Aragon's Albigensian intervention (turn 3, can declare wars), `story_aragon.lua:38-60`;
- England's war with France (turn 2) and Magna Carta, `story_england.lua:98-122`;
- France's pursue-England and barons alliance, `story_france.lua`;
- Hungary's Golden Bull (turn 21) and Cuman refugees, `story_hungary.lua:43-63`.

So 1212 already relies on Q6 in MP, and our plan reuses its own pattern. Playing Aragon (turn 3) or England (turn 2) in a co-op campaign is a natural Q6 check with no test pack: compare both tracer logs' `DilemmaChoiceMadeEvent` lines and the state changes after them.

## Rules for every feature (from PLAYBOOK U1)

- The UI may **show** things but never **change** state.
- A choice is offered as a dilemma **issued from a model event** (usually that human's `FactionTurnStart`), never from the click handler.
- The effect is applied in `DilemmaChoiceMadeEvent`, with explicit keys stored in saved state, never UI globals (`DIPLOMACY_SELECTED_FACTION`, `REGION_SELECTED`, `LAST_CHARACTER_SELECTED`) or `cm:get_local_faction()`.
- Pending offers are saved. Per-faction data replaces 1212's single-human globals (e.g. decisions keyed by faction, DEC-1).

## Proposed route per feature

| Feature | Route | Notes |
|---|---|---|
| Decisions (found kingdom / empire, ask Pope for money, Byzantine restoration, …) | Dilemma per decision key, offered at the human's turn start when it becomes available: "Do it now / Not now" | Fixed, small set of keys. Fixes DEC-1 (per-faction decisions). MP today auto-forms kingdoms; this gives the choice back. |
| Annex Vassals | Dilemma when a vassal becomes annexable: "Begin annexing / Not now" (generated per vassal faction) | Stopping is already automatic on war. Depends on vassal tracking (VAS-1..4, done). |
| Pope: join crusade | **Done (PUI-1, 2026-10-30).** Turn-start dilemma per crusade, with snoozes | Crusade fixes done (CRUS-1..11). Crusader-unit recruitment stays SP-only (PUI-2). |
| Population | Spend manpower on `RecruitmentItemIssuedByPlayer` (native, synced) instead of the click | Disband/dequeue refunds have no native event: needs a turn-start reconciliation, or drop refunds in MP. Population also has POP-1..8. |
| HRE (votes, decrees, reforms) | Dilemmas at election / decree / reform points | Largest. Candidates vary, so generated dilemmas or at most 4 options. Last. |
| Buffer States, Region Trading, Occupation gifting | **Stay SP-only** (recommended) | Free-form multi-region choices don't fit a 4-option dilemma. Region Trading can also take another human's land without consent (RT-2). |
| Change Capital | **Stay SP-only** | Works by editing the save file with an external exe (CAP-1); impossible in MP. |

## Phases

0. **Prove the channel (Q6). Built 2026-10-29:** `src-testtrigger/campaigns/main_attila/mk1212_mp_testtrigger.lua` gives each human `mk_dilemma_story_england_war_with_france` on turn 2 (text-only / dummy-payload choices). The session steps are in the STATUS queue. Strong prior: vanilla Attila co-op uses dilemmas routinely without desyncing. What we confirm is that the script event fires on both PCs with the same choice.
1. **Tooling. Done 2026-10-29.** `tools/attila_db.py` with `packtool.py build` (TSV → binary) and `packtool.py totext` (binary → TSV). Tests in `tools/test_attila_db.py`; 1212's four dilemma tables and `.loc` files round-trip byte for byte. The user approved our own `mpfix_*` fragments in the fixes pack on 2026-10-29.

   **How a 1212 dilemma is built** (from `totext` of `1-1212scripts.pack`). Our dilemmas follow the same pattern:
   - `dilemmas_tables` (v3): `generate`=false, `key`, inline description/title, `ui_icon` (e.g. `rom_event_document.png`), `ui_image`, `prioritized`, `event_category`.
   - `cdir_events_dilemma_choice_details_tables` (v0): one row per choice, `FIRST`/`SECOND`/`THIRD`/`FOURTH` + dilemma key.
   - `cdir_events_dilemma_option_junctions_tables` (v2): `CND_CAMPAIGN main_attila`, `VAR_CHANCE 100`, `GEN_TARGET_NONE` (unique `id`s).
   - `cdir_events_dilemma_payloads_tables` (v2): one payload per choice. Script-handled choices can use `TEXT_DISPLAY` / `att_payload_resolution_dummy DURATION[1];GLOBAL` and do the real work in `DilemmaChoiceMadeEvent`.
   - `.loc` keys: `dilemmas_localised_title_<key>`, `dilemmas_localised_description_<key>`, `cdir_events_dilemma_choice_details_localised_choice_label_<key><CHOICE>`, `..._localised_choice_title_<key><CHOICE>`.
2. **Lua library. Done 2026-10-29:** `src/campaigns/main_attila/common/mk1212_mp_choice.lua`, see its note. Original plan:
   - offer a dilemma to a faction from a model event;
   - remember the pending offer with its explicit keys (saved);
   - dispatch the `DilemmaChoiceMadeEvent` to a handler;
   - plus harness support (mock dilemma issue/choice).
3. **Features, one at a time**, each through the usual workflow (note, red test, fix, review, commit, enable in MP): Decisions → Annex Vassals → Pope crusade join → Population → HRE.

Phase 0 decides whether the dilemma route works at all. Phases 1–2 can be built before it, but nothing gets enabled in MP until Q6 is confirmed.
