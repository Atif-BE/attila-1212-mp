# mechanics/pope/mechanics_pope_crusades.lua
**MP status:** ENABLED by the fixes pack (2026-10-30), not yet tested in game. 1212 only calls `Add_Crusade_Event_Listeners()` in SP (`original/campaigns/main_attila/mechanics/pope/mechanics_pope.lua:53-54`).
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

### CRUS-9 LOW (K1) — Unqueued kills of the defensive forces
- Where: `mechanics_pope_crusades.lua:1006` kills the crusade defensive forces with `kill_character(..., true, false)`, not through the command queue. Same kind of kill as POPE-6; only relevant once crusades run in MP (PLAYBOOK K1).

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
- **Status:** OPEN, not a desync (seen 2026-11-03 in MP, 2 instances, 1 PC: 6 identical `SERR` lines on each PC on turn 3, for battles of the Golden Horde, the Latin Empire and Trebizond).
- **Where:** `original/campaigns/main_attila/mechanics/pope/mechanics_pope_crusades.lua:404`, in `CharacterCompletedBattle_Crusades`, also reached from `CharacterParticipatedAsSecondaryGeneralInBattle`. It's unchanged in `src`, line 647 of commit `2ed00e0`.
- **What:** `character:allied_with(...)`. `allied_with` is a faction method, so the call raises "attempt to call method 'allied_with' (a nil value)" whenever a battle reaches that branch: the character isn't the target owner, and none of the earlier branches matched. The listener stops there, so crusade battle traits (`Check_Trait_Crusade_Battle_Victory`) aren't given in those battles. EH-1 keeps the error from stopping other listeners.
- **Fix direction:** `character:faction():allied_with(...)`. This changes gameplay (traits would be awarded, in SP too), so it needs a decision and an SP regression test. Not urgent: the same on every PC.

### CRUS-11 MEDIUM — The owned-target dilemma can fire outside its faction's turn
- Where: `original/.../mechanics_pope_crusades.lua:802` (`End_Crusade`).
- What: the win can be noticed at another human's turn start (`:211-213`). In SP the only human is the one whose turn it is. In MP the dilemma would reach a player outside their turn.
- Fix: in MP it waits for that faction's turn start (saved). Status block above.

## Safe local-only uses
- In MP, only `PanelOpenedCampaign_Crusades_MP` (UI). The other `get_local_faction()` calls in `src/` are SP-only branches, or the old-SP-save fallback of `Crusade_Jerusalem_Mission_Faction`, which MP cannot reach.

## Other (non-MP) bugs seen
- `:579` iterates `region_list` from 1, so the owner's first region is skipped in `CURRENT_CRUSADE_TARGET_OWNED_REGIONS`.
- `HasValue(FACTION_EXCOMMUNICATED, faction_name)` at `:236`, `:246` (and `mechanics_pope_ui.lua:206`) treats a name-keyed map as a list, so it is always false.
- `:230` compares `faction_name == CURRENT_CRUSADE_TARGET`, which is a region key, so the check never matches.
- A joined faction that leaves Catholicism stays forbidden from peace with the target: `Remove_Faction_From_Crusade` only re-allows peace while it is still Catholic, and `End_Crusade` then skips it. The same in SP and MP, left as is.

## Dependencies
- `mechanics_pope_lists.lua` (`CRUSADE_REGIONS`, `SCRIPTED_CRUSADES_LIST`, unit lists), `mechanics_pope_favour.lua` (`Add/Subtract_Pope_Favour`, `FACTION_EXCOMMUNICATED`), `mechanics_pope_ui.lua` (`PopulateCrusaderRecruitmentPanel` called from `Begin_Crusade` `:592`, a UI call made inside model logic).
- `Transfer_Region_To_Faction`, `SpawnValidSettlement`, `Cutscene_Play`, `FACTIONS_TO_FACTIONS_VASSALIZED` (annex/vassal area), and `Add_Character_Nickname` (nicknames).
- `story/story_sicily.lua`, `story/story_ayyubids.lua` read and write `CRUSADE_ACTIVE` / `CURRENT_CRUSADE_FACTIONS_JOINED`.
