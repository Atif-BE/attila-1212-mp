# TDD pack 1: story/world mechanics, faction scripts, faction events

Source: `reference/tdd/campaigns/main_attila_map/` (read-only, TDD is all rights reserved: techniques are described here in our own words, no code copied). Paths below are relative to that folder unless they start with `reference/`.

## What this part is

- `mechanics/`: the lore mechanics (Hunt for the One Ring, Treacherous Influence, Return of the King, Fading of the Elves + Eye + Nenya, Cleansing of Mirkwood, Ents' Last March, Southron Nomads, Unification of Harad/Rhun, Kingship of Rhovanion, Lorien Refugees, Minor Easterlings, Dwarven Reclamation, Tales of the East, Woodland Realm missions). Most of them kill, hide, spawn or re-lead characters, and most run in MP.
- `factions/`: 11 near-identical CA-style `faction_start` boilerplates plus intro cutscenes. They are loaded per **local** faction, but in MP they do nothing (see problem 3).
- `events/`: per-faction listeners on `DillemaOrIncidentStarted`, `IncidentOccuredEvent`, `Mission*` and `DilemmaChoiceMadeEvent` that call into the mechanics. They are registered only when that faction is human.

Which mechanics run in MP is decided in `tdd_start.lua:16-102` (see problem 4).

## MP handling found

### Problem 1: killing, replacing and spawning characters / faction leaders (POPE-6, Q11)

**A. Every TDD script kill passes `true` as the third argument of `cm:kill_character`, and 1212 passes `false`.** This is the most useful finding in this part.
- TDD: `mechanics/hunt_for_the_one_ring.lua:155`, `rohan_treacherous_influence.lua:69`, `ents_last_march.lua:174,195`, `southron_nomads.lua:197,210`, `cleansing_of_mirkwood.lua:875,878`, `fading_of_the_elves_eye.lua:341`, `scouts_of_rohan.lua:206,210,226` all use `(lookup, true, true)`. `return_of_the_king.lua:144` (the faction-leader kill) uses `(lookup, false, true)`.
- 1212: the Pope succession kill is `(lookup, false, false)` (`original/campaigns/main_attila/mechanics/pope/mechanics_pope.lua:235`), and so are the college and plague kills (`mechanics_pope_college.lua:297`, `mechanics_plague.lua:52`). Crusades and the pretender stopgap use `(lookup, true, false)`.
- `cm:kill_character` is not wrapped by the campaign manager. It goes straight to the engine through `campaign_manager:__index` (`reference/vanilla/script/_lib/lib_campaign_manager.lua:86`). The engine binary `empire.retail.dll` has a `CCQ_SCRIPTING_KILL_CHARACTER` string, and the only other `CCQ_SCRIPTING_*` commands are `CREATE_FORCE`, `CREATE_AGENT`, `CREATE_UNIT_AT_SETTLEMENT` and `APPLY_EFFECT_BUNDLE_TO_FORCE`. So a scripted kill has a command-queue variant, as `create_force` does. TDD's `create_force` calls pass `true` as the matching argument, with the comment "Go through the command queue" (`ents_last_march.lua:113`, `southron_nomads.lua:151`). In Rome II/Warhammer the third `kill_character` argument is "use command queue".
- **Confidence:** HIGH that the argument differs. MEDIUM that the third argument means "use command queue" in Attila (strong circumstantial evidence, not documented in any Attila file we have). **Unknown** whether the queued kill reaches every machine, which is what POPE-6 needs. A guess worth testing: the direct (unqueued) kill is what took effect on the client only.

**B. TDD never reads `faction_leader()` again in the same handler after a kill.**
- Return of the King (`return_of_the_king.lua:123-167, 239`) has the same shape as 1212's Pope succession: it spawns Aragorn as heir with `spawn_character_into_family_tree(..., spawn_as_heir, true)`, kills the current leader (Denethor) through the queue, and then only shows a message. Nothing after the kill depends on who leads now. For the human it runs from `DilemmaChoiceMadeEvent` (`:40-46`), which we know is synced (Q6), not at turn start. For AI Gondor it runs at Gondor's own `FactionTurnStart` with synced RNG (`:70-92`). Whether this works in TDD MP is not known (no MP evidence in the pack).
- Ents (`ents_last_march.lua:161-182`) needs Treebeard as faction leader. The comment there says no script call sets the faction leader, so it kills every other character without an army and lets the heir succeed. It reads `is_faction_leader()` afterwards only for a log line.
- Gundabad Fame (`mechanics/gundabad_fame.lua:205-224`, outside this part) gives the leader's trait in a `CharacterBecomesFactionLeader` listener, using `context:character()`, never `faction_leader()`. This is the one use of that event in the whole pack.
- Confidence HIGH (read directly).

**C. "Immortal + kill + hide" takes a leader off the map without changing the leader.**
- New game only: Sauron (`hunt_for_the_one_ring.lua:149-156`) and Théoden (`rohan_treacherous_influence.lua:66-70`) are made immortal, then killed through the queue. Being immortal, they are wounded rather than killed, so they stay faction leader. A `FactionTurnStart` listener then calls `cm:hide_character(leader, true)` every turn for that faction (`events/mordor_events.lua:38-51`, `rohan_treacherous_influence.lua:72-84`). Later `unhide_character(cqi, x, y, true)` brings them back, and `join_garrison` is called after a 1 s `add_callback` (`hunt_for_the_one_ring.lua:496-503`, `rohan_treacherous_influence.lua:96-120`).
- This runs on the first tick in MP too (`tdd_start.lua:82, 89`). Théoden is Rohan's starting leader in every campaign, so if this desynced, TDD's MP players would probably have reported it. That is weak evidence that a queued kill on the first tick is fine in MP (a guess).
- 1212's Pope already uses `hide_character`, so no new API is needed to take this up.

**D. Spawns go through the command queue, and follow-up work runs in the `create_force` success callback.**
- `cm:create_force(..., true, function(cqi) ... end)` (`southron_nomads.lua:145-153`, `ents_last_march.lua:107-134`, `cleansing_of_mirkwood.lua:835-863`, `fading_of_the_elves_eye.lua:406-438`). With the queue flag set, the library waits for the model event `ScriptedForceCreated` before calling the callback (`reference/tdd/script/_lib/lib_campaign_manager.lua:1784-1796`). War declarations, effect bundles, appointing a general and recording the force cqi all happen there, never straight after the call. Confidence HIGH.

**E. Kills and spawns are deferred to a faction's turn end.**
- Ents and Scouts move the spawn out of the incident handler into `cm:add_turn_end_callback_for_faction(name, ISENGARD_KEY, fn, false)` (`ents_last_march.lua:81-89`, `events/isengard_events.lua:141-148`). This runs at the next `FactionTurnEnd` of that faction (vanilla turn manager, `reference/tdd/script/_lib/lib_campaign_manager.lua:1341-1382`). It is the same idea as our VAS-1/COM-6 deferral. The callback list is not saved (see the risks section).

**F. Faction-leader-only state is marked by a saved cqi, not by "the leader".** Scouts keep `ROHAN_SCOUT_ARMY_HOSTAGE_CQI` (`scouts_of_rohan.lua:114,132`), the Eye keeps `eye.host_cqi` / `host_turn` (`fading_of_the_elves_eye.lua:299-345`), and Southron Nomads compares each character to the leader's cqi before killing (`southron_nomads.lua:186-200`).

### Problem 2: UI click to synced state

- **Nenya (Lothlorien) is TDD's one click-to-state path in this part** (`mechanics/fading_of_the_elves_nenya.lua:156-191, 299-310, 317-363`). In SP the ability button applies the ability directly. In MP the click handler calls `cm:trigger_custom_dilemma(LOTHLORIEN_KEY, "rom_dilemma_fact_lor_nenya_ability_<x>", payload, "")` instead (the comment says this is for MP compatibility). The real effect (cooldown, Eye, Fading points, bundles) runs in a `DilemmaChoiceMadeEvent` listener on every machine for choice 0. UI work afterwards is skipped on machines without the panel (`has_nenya_ui()`, `:87-89`).
  - Difference from our route (BLOCKER1): we issue the dilemma from a model event on every PC. TDD issues it from the click, on **one** PC. That only works if a dilemma triggered on one machine is shown and its choice reaches the other machines. We have not tested that. Confidence that this works in MP: **unknown**. TDD's own MP text for the panel is a separate UI state (`"multiplayer_version"`, `:229-231`), so the authors at least ran it in MP.
- Kingship of Rhovanion: the panel and its province map are view only (`kingship_of_rhovanion.lua:247-286`). No state comes from clicks.
- The other click mechanics (gift/restore region, liberate, plunder) are in other parts of this survey.

### Problem 3: local faction, timers, RNG, `pairs`, save/load, two humans, errors

- **Local faction.** The faction scripts are loaded only for `cm:get_local_faction()` (`scripting.lua:109-139`). This is CA's own pattern. In MP the faction's callbacks are empty (`factions/rom_fact_*.lua:114-140`), and the only state call, `trigger_custom_mission` in `start_faction`, runs only after the intro cutscene, which `faction_start` plays only in SP (`reference/vanilla/script/_lib/lib_campaign_faction_start.lua:224-243`). The intros only scroll the camera, show advice and call `make_region_visible_in_shroud`. So they are harmless in MP. `local_faction` is otherwise used only to build the Kingship and Nenya UI (`kingship_of_rhovanion.lua:131-145`, `fading_of_the_elves_nenya.lua:63-80`). Confidence HIGH.
- **Real-time timers deciding state, in MP:**
  - A 1.0 s `add_callback` after `PositiveDiplomaticEvent` or `FactionLeaderDeclaresWar` changes Fading points, which can apply bundles (`fading_of_the_elves.lua:448-451, 464`), and reapplies the Kingship bundles and unit locks (`kingship_of_rhovanion.lua:210`).
  - A 1.0 s `add_callback` calls `join_garrison` after an unhide (`hunt_for_the_one_ring.lua:500-502`, `rohan_treacherous_influence.lua:109-111`).
  - A 0.2 s `add_time_trigger` sets the Isengard mission success (`hunt_for_the_one_ring.lua:378`, `hunt_for_the_one_ring_isengard.lua:321`).
  - No MP guard on any of these. They are T1 in our terms, and their safety depends on our open Q1.
- **RNG.** Everything uses `cm:random_number` or `model():random_percent` (synced). The one `math.random` in the pack is the achievements campaign ID (`mechanics/achievements/achievements.lua:32`). Achievements are off in MP (`:724`), but the ID is generated and saved on every machine anyway, so it differs per machine but only in the save. There are no state effects.
  - **Difficulty feeds the RNG ranges in MP:** `hunt_for_the_one_ring.lua:44-66` (the AI Sauron turn), `southron_nomads.lua:81-108,142`, `cleansing_of_mirkwood.lua:808-809`, and Fading's start value and passive stages (`fading_of_the_elves.lua:370-371, 513-528`). `get_campaign_difficulty()` (`util/campaign_common.lua:260-278`) reads `cm:model():difficulty_level()`, which our Q2 showed is per player. A different range is a different value, and also a different number of `random_percent` draws (R2), so every later draw diverges as well.
- **`pairs()` order.** TDD knows the issue: `unification_of_rhun.lua:128` keeps a fixed `CLAN_ORDER` list "(pairs() order is not deterministic)", and the Mirkwood region candidates are built in list order on purpose (`cleansing_of_mirkwood.lua:913-930`). Other places still use `pairs` with state changes: Kingship bundles (`kingship_of_rhovanion.lua:456`), Dwarven realm locks (`reclamation_of_dwarven_realms.lua:182`), Nenya cooldowns (`fading_of_the_elves_nenya.lua:111`), and the weights in the Mirkwood spawn template (`cleansing_of_mirkwood.lua:769`, which sets the order of the unit pool that the RNG indexes into). All of these build their tables identically on every machine, so the risk is low.
- **Save/load.** Story flags are saved per file (for example `hunt_for_the_one_ring.lua:528-548`, `return_of_the_king.lua:243-253`, `rohan_events.lua:191-201`). The pooled-resource framework saves value, factors, active missions and focuses (`util/pooled_resource_manager.lua:737-800`). Not saved: turn-end callbacks (Ents, Scouts), `forced_regions` in Unification of Rhun (`unification_of_rhun.lua:132-134`, cleared at the next turn start), and pending `add_callback`s.
- **Two humans.** Listeners are keyed to a named faction's own `FactionTurnStart` (`context:faction():name() == X`), not to "a human's turn start". So nothing runs twice per round. Confidence HIGH for this part.
- **Errors.** There is no `pcall` around listeners in this part, and TDD ships no `lib_event_handler` override (`reference/tdd/script/_lib/` has only the campaign manager and battles). There are local defences: `find_ui` returns false instead of throwing (`fading_of_the_elves_eye.lua:105-122`, whose comment says a missing component would otherwise kill the calling handler), `GetFactionSafe` (`unification_of_rhun.lua:160`), and the `has_nenya_ui()` guards. `load_faction_script` uses `pcall` (`scripting.lua:142-155`), but the faction file then calls `require(intro)` once unprotected before the protected retry (`factions/rom_fact_gondor.lua:26-30`).

### Problem 4: how TDD detects MP and what it changes

- Detection is `cm:is_multiplayer()` only. `calculate_human_factions()` (`calculate_human_factions.lua:4-15`) builds a list of human cqis on the first tick (`tdd_start.lua:13`), but its helper `is_human_playing` is never called anywhere in the pack.
- **Two explicit start lists** (`tdd_start.lua:16-102`). MP leaves out `CampaignDebug_Start`, `SettlementsLore_Start`, `TalesoftheEast_start`, `RivalFactionBonus_Start` and `Setup_Liberation_System`. Everything else in this part runs in MP. This is the same idea as 1212's `Mechanic_Initializer`, but in TDD the MP list is long.
- Per-feature MP branches in this part:
  - Mirkwood (`cleansing_of_mirkwood.lua:887-930`): SP reads the event's target region from the event panel's subtitle text (`util/campaign_common.lua:389-418`, documented as never to be used for MP state). MP instead picks the region from model state with `cm:random_number` over a list-ordered candidate list. To kill an event's creatures, MP clears every candidate region.
  - Nenya: the dilemma gateway above. The shroud reveal is SP only (`fading_of_the_elves_nenya.lua:35-41, 112`).
  - Isengard ring (`hunt_for_the_one_ring_isengard.lua:89-98`): in MP, if Mordor is human, the ring is put where Mordor's ring is.
  - Rhûn events (`events/rhurim_events.lua:76-141`): the Tales of the East outcomes are SP only.
  - The achievements system is disabled in MP (`achievements.lua:724`).

### Problem 5: reusable techniques

See "Ideas for us".

## Desync risks TDD itself still has (what not to copy)

1. **State driven by `DillemaOrIncidentStarted` in MP.** Our session of 2026-10-29 showed that this event is local to the PC showing the dilemma. TDD uses it to:
   - heal Théoden, unhide him and declare war (`events/rohan_events.lua:68-78`);
   - spawn or remove the Southron Nomads (`events/haradrim_events.lua:36-43`);
   - unlock Corsair/Mahud units (`haradrim_events.lua:45-51`) and Lorien units (`events/woodland_realm_events.lua:43-50`);
   - force Rhûn clan ownership and declare the Empire of Rhûn, which renames the faction and gives the leader a trait (`events/rhurim_events.lua:51-74`).

   All of these are registered in MP (`tdd_start.lua:66-76`). If they are incidents rather than dilemmas, this may differ: incidents are untested for us.
2. **State driven by `IncidentOccuredEvent` and `DilemmaIssuedEvent`.** The Fading and Mirkwood points, unit grants and spawns (`util/pooled_resource_manager.lua:509-534`), the Ents and Uruk spawns (`ents_last_march.lua:52-67`), Scouts (`isengard_events.lua:31-37`), and the Mirkwood spawn at the moment the dilemma is issued (`cleansing_of_mirkwood.lua:531-552`). We have not tested whether these fire on every PC.
3. **A UI error aborts state on non-owner PCs: Kingship.** The Dale `FactionTurnStart` listener first calls `UIComponent(scripting.m_root:Find("button_kingship")):SetInteractive(true)` and only then grants garrison units (`kingship_of_rhovanion.lua:167-184`). The button exists only on Dale's own PC (`:131-145`). On the other PC the UI call should throw (TDD's own `find_ui` comment says a missing component throws), so the garrison units are added on Dale's PC only. Confidence MEDIUM (not run). Nenya and the pooled-resource bar guard this; Kingship doesn't. This is a textbook H1/E1 case.
4. **Difficulty in MP state and RNG ranges** (problem 3, RNG). This is our Q2/WW-1/DIFF-1 issue.
5. **Real-time `add_callback` / `add_time_trigger` changing state in MP** (problem 3, timers).
6. **Turn-end callbacks aren't saved.** A save or reload (or an MP rejoin) between the incident and Isengard's turn end silently drops the Ents or Scouts spawn.
7. **A kill made from a human's turn, in MP** (`fading_of_the_elves_eye.lua:322-345`, the AI Eye host killed at Lothlorien's turn start). This is the same situation as POPE-6, except that it is queued and nothing is re-read afterwards.
8. **Not MP, but a bug:** `tdd_transfer_region_to_faction` (`util/campaign_common.lua:209-229`) makes **every** character of the source faction mortal afterwards. This would undo Sauron's or Théoden's protective immortality if Mordor or Rohan ever gives a region away. Also, `return_of_the_king.lua:128-137` tests `is_human()` inside an `is_null_interface()` branch, which is dead code.

## Ideas for us (ranked)

1. **Q11 / POPE-6: try the queued kill.** Add a test-trigger variant that kills with `cm:kill_character(lookup, false, true)` (third argument `true`) at the same client turn start, and compare `CharacterBecomesFactionLeader` and `leader_after_*` in both logs. If the queued kill reaches both PCs, POPE-6 option 2 (Pope succession back in MP) becomes possible. Cost: a one-line variant in `src-testtrigger/`. Value: highest. It could also apply to every other script kill (plague, college, crusades).
2. **POPE-6: don't read the new leader in the same handler.** Copy the RotK/Gundabad shape. Spawn the heir, make the queued kill, and give `cha_trait_pope` plus `hide_character` from a `CharacterBecomesFactionLeader` listener (faction = Papal States, using `context:character()`), or at the next model event. This removes the read straight after the kill that caused the divergence. Combine it with idea 1. A determinism test can model the deferred read.
3. **Q11 alternative: the "immortal + kill + hide" pattern.** Where 1212 only needs a character off the map rather than dead, wound an immortal character and keep it hidden on its own `FactionTurnStart`. The faction leader never changes, so there is no leader-change timing to sync. Probably not enough for the Pope (a new Pope has to lead), but useful for story leaders.
4. **Blocker 1: a click-issued dilemma.** Test whether a `trigger_custom_dilemma` made by a script on **one** PC (from a click) is shown, and its `DilemmaChoiceMadeEvent` seen, on both PCs. If it works, MP choices could be offered right when the player clicks (DEC-1 Accept, gift region and so on) instead of "you will be asked at the start of your turn". The test: a test-trigger click on the host, then read both tracer logs. Until then, keep our model-event route.
5. **Tracer: log `IncidentOccuredEvent` and `DilemmaIssuedEvent` per machine**, and classify them as we did `DillemaOrIncidentStarted`. TDD relies on both. Several 1212 scripts may too (the 1212 Mongol/Timurid precursor incidents).
6. **Region targets in MP.** Where 1212 reads anything from the event panel or other UI to pick a target, use TDD's Mirkwood approach: a list-ordered candidate set from model state plus `cm:random_number`, with only the UI-read path kept for SP. This fits our R1/U1 fixes.
7. **Spawn follow-ups in the `create_force` success callback with the command-queue flag** (`ScriptedForceCreated`), never straight after the call. Check whether the 1212 Mongol/Timurid spawns already do this (MONG-1/TIM-1 cover position only).
8. **Guard UI before state in shared listeners** (the Kingship lesson). Add a reviewer checklist item: in any listener that runs on every PC, all UI calls come after the state changes, or behind a "this PC owns the UI" check. Our EH-1 already keeps one throwing listener from stopping the others, but it can't save the rest of the same listener.
9. **Fixed-order lists instead of `pairs`** for state loops: TDD's `CLAN_ORDER` is the same idea as our O1/VAS-4 recipe. No new work, only confirmation.
