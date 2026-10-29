# mechanics/pope/mechanics_pope_favour.lua
**MP status:** PARTIAL. `Add_Pope_Favour_Listeners()` is called unconditionally from `Add_Pope_Listeners` (`original/campaigns/main_attila/mechanics/pope/mechanics_pope.lua:50`), which runs in MP (`mechanics/main.lua:47`). The "ask pope for money" decision is SP-only (`mechanics_pope_favour.lua:41-75`, plus the `is_multiplayer()==false` guards at `:91,233,280,360,577,683,699,704,762,768,821,865`). Everything else is ACTIVE in MP: the favour turn tick, excommunication, war, sack and post-battle hooks, and missions.
**Purpose:** Papal favour (0-10) per Catholic faction, shown as `mk_bundle_pope_favour_N` effect bundles, plus excommunication and the reaction to Rome being sacked or taken.

## Findings

### PFAV-1 LOW (was CRITICAL; RNG question resolved) — Per-turn favour drift uses `cm:random_number`
- **Resolved 2026-10-29:** `cm:random_number` is built on `cm:model():random_percent` (`reference/vanilla/script/_lib/lib_campaign_manager.lua:1868-1924`), so it uses the synced model RNG. This is MP-safe as long as nothing else on only one machine draws from the model RNG. The text below is the original analysis, kept for the record.
- Where: `original/campaigns/main_attila/mechanics/pope/mechanics_pope_favour.lua:318-344` (in `FactionTurnStart_Check_Catholic_Nations`, registered at `:29-35`).
- What: At every Catholic faction's turn start, AI and human alike, when the stance to the Papacy is <= -2 or >= 2, it rolls `cm:random_number(3)` or `cm:random_number(6)`. A roll of 1 calls `Add_/Subtract_Pope_Favour`, which reapplies the `mk_bundle_pope_favour_N` bundles (`:656-690`). At 0 it can excommunicate (`:692-746`, which applies `mk_bundle_pope_excommunication`).
- Why it desyncs: This runs dozens of times per round in MP today. If `cm:random_number` is `math.random`-based, the host and the client roll differently for, say, France. The host drops France to favour 4, the client keeps 5. Different effect bundles on France mean a model desync, which compounds over turns. `cm:model():random_percent` is used elsewhere in the same system (`mechanics_pope.lua:173`, `mechanics_pope_crusades.lua:884`), so the author mixed the two RNGs. UNVERIFIED: CA's `campaign_manager.lua` is not in `original/`. To confirm, extract it from Attila's base data pack and read `campaign_manager:random_number`. This is the single most important item to check in the Pope area.
- Fix direction: replace with `cm:model():random_percent(33)` / `random_percent(17)`, or confirm that `cm:random_number` uses the model RNG.

### PFAV-2 CRITICAL (UNVERIFIED timing semantics) (T1) — A real-time `TimeTrigger` gates a favour change
- **Status:** FIXED (2026-10-29) | Confidence: HIGH (relies on Q7)
- **Fix:** in MP, `CharacterPostBattle_Favour` no longer starts the `Postbattle_Decision_Pope` timer. A `PendingBattle_Pope_Favour` listener, registered in MP only by `Activate_Papal_Favour_System` and removed by `Deactivate_Papal_Favour_System`, clears `POSTBATTLE_DECISION_MADE_RECENTLY` and `POSTBATTLE_DECISION_ENEMY_CATHOLIC` at the next battle. So there is one favour change per battle (`src/.../mechanics/pope/mechanics_pope_favour.lua`). SP keeps the 1 s timer.
- **Proof:** `tests/mechanics/pope/mechanics_pope_favour_test.lua`. Two battles, each with a captive decision and a duplicate post-battle event, give identical logs whether timers fire early or late. Against `original/`, the fast machine applies 4 favour changes and the slow one applies 1. The tests also check one change per battle with no time trigger in MP, and that the SP log matches the original. A machine that saves and reloads between the two battles gives the same log as one that kept running. Activating the system twice (PFAV-6) gives the same log as once.
- **Confidence reason:** no timer is left in the MP path. It relies on Q7: `PendingBattle` fires in step on every machine, in the order `PendingBattle` → `CharacterCompletedBattle` → `CharacterPostBattle*`. Neither post-battle flag is saved. A reloaded machine starts with both cleared, but every captive decision follows a battle, and that battle's `PendingBattle` clears both on every machine first, so reload parity holds.
- **Deliberate MP-only difference:** a duplicate post-battle event for the same battle never counts. In SP it counted if it came more than 1 s after the first. If some battle type ever skipped `PendingBattle`, that battle's captive decision would change no favour. That would be the same on every machine.
- **In-game:** not yet tested
- Where: `mechanics_pope_favour.lua:513-533` (`CharacterPostBattle_Favour`) sets `POSTBATTLE_DECISION_MADE_RECENTLY = true` and calls `cm:add_time_trigger("Postbattle_Decision_Pope", 1)` (`:529`). The flag is cleared only in `TimeTrigger_Pope` (`:965-969`, listener `:208-214`). The flag is not saved.
- What: For 1 second of wall-clock time after a human Catholic's post-battle captive decision against a Catholic enemy, any further release or slaughter decision changes no favour.
- Why it desyncs: `add_time_trigger` is driven by real time on each machine, not by model ticks. Whether the trigger has fired by the time the next `CharacterPostBattle*` event is processed depends on each machine's frame rate and lag. Example: human A resolves two battles against Catholic factions in quick succession. On the host, the second event arrives after the timer has fired, so favour +1 is applied. On a lagging client, it arrives within 1s, so no change is applied. The `mk_bundle_pope_favour_N` bundles then differ between machines. UNVERIFIED: whether Attila's `TimeTrigger` is synced in MP. It is very likely not, since it is the UI-timer mechanism.
- Fix direction: replace the real-time debounce with model-state dedup, e.g. key on battle or turn number and the character cqi, or clear the flag on the next model event such as `CharacterCompletedBattle` or `FactionTurnStart`.

### PFAV-3 MEDIUM (E1) — Lifting excommunication errors whenever another human faction exists (always the case in MP)
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** `Remove_Excommunication` and `Remove_Excommunication_Manual` build the faction name string the way the excommunication message already does (`:745`): the `_lvlN` string if `FACTIONS_DFN_LEVEL[faction] > 1`, otherwise `factions_screen_name_<faction>` (`src/.../mechanics/pope/mechanics_pope_favour.lua`). `Remove_Excommunication` (on `CharacterBecomesFactionLeader`) also read `context:faction()`, which that event's context may not have (UNVERIFIED). Every other 1212 handler of this event uses only `context:character()`, so it now reads `context:character():faction()` throughout. Otherwise the handler could still error at the first message, before reaching the fix.
- **Proof:** `tests/mechanics/pope/mechanics_pope_favour_test.lua`, with two humans and both lift paths (the new-leader context provides only `character()`): no error, the other human gets the message with the right name string (a level-3 name, or the screen name at level 1), favour resets to 2, and the manual path still ends with `Update_Pope_Favour`. Against the previous code, both paths raised "attempt to call global 'FACTIONS_DFN_LEVEL'".
- **Confidence reason:** the cause is fully understood. The fix copies the working pattern from the same file.
- **MP changes (newly reached code, all on synced events):**
  - a lifted excommunication now informs the other humans;
  - the manual path ends with `Update_Pope_Favour`;
  - the callers' code after `Remove_Excommunication_Manual` now runs. The puppet-pope dilemma (`:541`) sets favour 10 and updates the bundles, where the faction used to be left at favour 2, and `story_sicily.lua:199` (SP-only today) would run its favour change.
- **SP change (bug fix, small):** when an AI faction's excommunication lifts on a leader change, the human is now told. The manual path practically never errored in SP: it needs a second human, or an active favour system while the faction is still Catholic.
- **In-game:** 2026-10-29, 1 environment (SP, Flanders, tracer v5 + test-trigger): both lift paths ran with no tracer `ERR`.
  - **Manual:** Hungary was excommunicated, then lifted. The excommunication bundle was removed and `mk_bundle_pope_favour_2` applied.
  - **New leader:** killing Portugal's leader fired `CharacterBecomesFactionLeader` straight away, inside the same command. `Remove_Excommunication`, reading `context:character()`, then removed Portugal's excommunication bundle. That confirms the event's context works as the fix assumes.
  - **Messages:** the user saw the "excommunication lifted" messages on turns 4 and 5.
  - **Not covered:** script errors, because 1212's logging is off. Tracer v6 will log them.
- **In-game (MP):** 2026-10-29, 2 environments (co-op, host Lesser Poland + Austria, tracer v6 + test-trigger): the manual path (Hungary, turn 4) gave identical lines on both PCs: the excommunication and lifted messages went to Hungary and to both humans with the `_lvl2` name string, then `mk_bundle_pope_favour_2`. No `SERR` on either PC. The new-leader path (Portugal, turn 5) was followed by a host crash (POPE-6, Q11); it now runs in SP only, since SP already verified it.
- Where: `mechanics_pope_favour.lua:840` and `:884` call `FACTIONS_DFN_LEVEL(...)` as a function. `FACTIONS_DFN_LEVEL` is a table (`mechanics/mechanics_dynamic_faction_names.lua:12`; indexed correctly at `:727,793`). The code runs inside `for ... if current_faction:is_human() and name ~= faction`.
- What: The call raises "attempt to call a table value" whenever there is at least one other human faction. In SP that only happens when an AI faction's excommunication is lifted. In MP it happens every time, including when a human's excommunication is lifted. In `Remove_Excommunication_Manual` the error aborts before `Update_Pope_Favour` (`:897`), so the faction keeps `mk_bundle_pope_favour_0` until its next turn start, even though `FACTION_POPE_FAVOUR` is 2.
- Why it breaks MP: The error happens on every machine, so it is deterministic. But it is a guaranteed script error in MP with 2+ humans, and it leaves inconsistent state. It also aborts the rest of the calling listener chain where the call is nested, e.g. joining a crusade (`mechanics_pope_ui.lua:334`, SP-only) or `story_sicily.lua:199`.
- Fix direction: index the table the way `:727-729` does.

### PFAV-4 MEDIUM — Global post-battle flags are shared by all factions
- **Status:** RESOLVED by PFAV-2 (2026-10-29), no change. In MP both flags are cleared at every `PendingBattle`, and Attila resolves campaign battles one at a time. So a captive decision only ever sees the flags of the battle it follows. In a human-vs-human Catholic battle only the winner gets a captive decision. Relies on Q7 like PFAV-2.
- Where: `POSTBATTLE_DECISION_ENEMY_CATHOLIC` / `POSTBATTLE_DECISION_MADE_RECENTLY` (`:24-25`), set at `:501-509` and consumed at `:514`. Also read by UI tooltips at `mechanics_pope_ui.lua:243` (SP-only).
- What: A single global holds "the last battle was Catholic vs Catholic". It is written by `CharacterCompletedBattle` and `CharacterParticipatedAsSecondaryGeneralInBattle` for any human Catholic character.
- Why it breaks MP: This assumes one human. When two humans fight each other, or a human battle's post-battle event is interleaved with another human's battle, the flag value belongs to whichever battle ran last. It is deterministic, but the outcome can be wrong for one of the players. Combined with PFAV-2, which human gets the favour change depends on timing.
- Fix direction: key the flags by faction name, or by the pending battle's attacker and defender.

### PFAV-5 MEDIUM — `AT_WAR_WITH_POPE` is not saved and is rebuilt from the model on load
- Where: rebuilt on every load at `:77-84`. Updated during play only for Catholic factions (`:304`) and on war declaration (`:453`). Not in the save callbacks (`:974-994`).
- What: For non-Catholic factions, an entry stays `true` after peace, so a later war declaration against the Pope skips the "enemy of Christendom" bundle (`:446`, `:467`). After a reload, the entry is rebuilt from the model as `false`.
- Why it matters: The behaviour of a continued session differs from a reloaded one (rejoin or reload parity). It is not a host vs client desync while all machines run continuously.
- Fix direction: update the entry for every faction on turn start, or save the table.

### PFAV-6 MEDIUM — Favour listeners can be registered twice, and the listener name collides with the UI file
- Where: `Activate_Papal_Favour_System` (`:102-215`) has no idempotency guard. The double call path is described in `notes/mechanics/pope/mechanics_pope.md` POPE-3. The name `"FactionReligionConverted_Pope"` (`:188`) is also used by `mechanics_pope_ui.lua:25`, and `"CharacterBecomesFactionLeader_Pope"` (`:174`) is also used by `mechanics_pope.lua:36`. `remove_listener` (`:252-267`) removes every listener with that name.
- Why it matters: Each favour event is processed twice in a continued session after the Papal States revive, and once after a reload. That breaks reload parity.
- Fix direction: guard with a flag, and use unique listener names.

## Safe local-only uses
- `:47` `cm:get_local_faction()` is used to build the condition tooltip text for the "ask_pope_for_money" decision. That is UI-only, and the decision is registered in SP only (`:41`).
- All other `is_human()` checks (`:91,233,280,308,360,391,415,476,514,576,683,699,724,762,790,821,839,865,883`) are on model faction objects. They are deterministic.
- `show_message_event` calls are all addressed to explicit model factions, never the local faction.

## Other (non-MP) bugs seen
- `:429` uses an undefined `faction_list` (nil) in the non-Christian-sacks-Rome branch. It errors before `Deactivate_Papal_Favour_System()` (`:437`). Deterministic.
- When the Pope is deposed (`:544-551`), the system deactivates, but `:365-367` reactivates it at the Papal States' next turn start.
- `:308-311` applies `mk_bundle_pope_favour_5` to every human Catholic at every turn start, which `Update_Pope_Favour` (`:348`) immediately strips and reapplies. Wasteful but deterministic.

## Dependencies
- `FindClosestRegion`, `SackExploitCheck_Pope`, `HasValue`, `SaveKeyPairTable` / `LoadKeyPairTableNumbers` / `SaveBooleanPairTable` (common helpers).
- `cm:pending_battle_cache_get_defender` (CA lib; assumed to be filled from model events).
- `FACTIONS_DFN_LEVEL` (`mechanics_dynamic_faction_names.lua`, active in MP), `Increase_Character_Nickname_Stat` (nicknames area), `Unlock_Achievement` (ironman; gated SP).
- Crusade globals (`CURRENT_CRUSADE_TARGET_OWNER`, `CURRENT_CRUSADE_FACTIONS_JOINED`, `MISSION_TAKE_JERUSALEM_ACTIVE`, `End_Crusade`) are referenced at `:562-591`. In MP they stay at their defaults because the crusade listeners are SP-only, so these branches are inert.
- External callers that change favour: `story/story_aragon.lua:81-195`, `story/story_sicily.lua:87-206`, `mechanics/hre/mechanics_hre_factions.lua:287` (HRE is SP-only), `challenges/challenge_this_is_total_war.lua:36` (`Force_Stop_Papal_Favour_System`). Check their MP status in those areas' notes.
