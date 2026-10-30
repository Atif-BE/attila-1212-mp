# mechanics/pope/mechanics_pope_crusades.lua
**MP status:** DISABLED. `Add_Crusade_Event_Listeners()` is only called in SP (`original/campaigns/main_attila/mechanics/pope/mechanics_pope.lua:53-54`). The file is still `require`d unconditionally (`mechanics_pope.lua:17`), so its globals and save/load callbacks (`:1021-1061`) are registered in MP. They save the defaults and are inert: `CRUSADE_ACTIVE` stays false. The favour code refers to crusade globals (`mechanics_pope_favour.lua:562-591`), but those branches never fire in MP because the globals keep their defaults.
**Purpose:** Periodic crusades. Picks a target (scripted or weighted-random), declares wars for AI Catholics, spawns defensive armies, issues missions and handles the end-of-crusade dilemma and region transfers.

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

### CRUS-9 LOW (K1, latent: crusades are SP-only) — Unqueued kills of the defensive forces
- Where: `mechanics_pope_crusades.lua:1006` kills the crusade defensive forces with `kill_character(..., true, false)`, not through the command queue. Same kind of kill as POPE-6; only relevant once crusades run in MP (PLAYBOOK K1).

## Safe local-only uses
- None in this file. Every `get_local_faction()` use feeds a model call (see CRUS-1 to CRUS-3).

## Other (non-MP) bugs seen
- `:579` iterates `region_list` from 1, so the owner's first region is skipped in `CURRENT_CRUSADE_TARGET_OWNED_REGIONS`.
- `HasValue(FACTION_EXCOMMUNICATED, faction_name)` at `:236`, `:246` (and `mechanics_pope_ui.lua:206`) treats a name-keyed map as a list, so it is always false.
- `:230` compares `faction_name == CURRENT_CRUSADE_TARGET`, which is a region key, so the check never matches.

## Dependencies
- `mechanics_pope_lists.lua` (`CRUSADE_REGIONS`, `SCRIPTED_CRUSADES_LIST`, unit lists), `mechanics_pope_favour.lua` (`Add/Subtract_Pope_Favour`, `FACTION_EXCOMMUNICATED`), `mechanics_pope_ui.lua` (`PopulateCrusaderRecruitmentPanel` called from `Begin_Crusade` `:592`, a UI call made inside model logic).
- `Transfer_Region_To_Faction`, `SpawnValidSettlement`, `Cutscene_Play`, `FACTIONS_TO_FACTIONS_VASSALIZED` (annex/vassal area), and `Add_Character_Nickname` (nicknames).
- `story/story_sicily.lua`, `story/story_ayyubids.lua` read and write `CRUSADE_ACTIVE` / `CURRENT_CRUSADE_FACTIONS_JOINED`.
