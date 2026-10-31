# mechanics/pope/mechanics_pope.lua
**MP status:** PARTIAL. `Add_Pope_Listeners()` is called in both branches of `Mechanic_Initializer` (`original/campaigns/main_attila/mechanics/main.lua:37,47`). In MP the `else` branch sets `AUTOMATIC_POPE_SELECTION = true`, and nothing reads that value (its only use, at `:135` and `:161`, is commented out). Pope succession (`FactionTurnStart_Pope`, queued kill in MP since 2026-10-31, POPE-6), the faction-leader listener, papal favour (`Add_Pope_Favour_Listeners`, `:50`), crusades and the init-time diplomacy locks (`:61-120`) all run in MP. Only `Add_Pope_UI_Listeners()` stays SP-only.
**Purpose:** The hub for the papacy. It requires the favour, crusade, UI and list files (`:14-19`), blocks diplomacy with the Papal States, replaces Popes on scripted dates or at random, and tracks whether the Papal States are alive.

## Findings

### POPE-1 MEDIUM — `cm:random_number` drawn on every Pope changeover; whether it is synced is UNVERIFIED
- Where: `original/campaigns/main_attila/mechanics/pope/mechanics_pope.lua:198-199` (`Pope_Changeover_Automatic`).
- What: `age` and `name` are rolled with `cm:random_number` on every changeover, before the `POPE_LIST` override at `:201-204`. The rolled values are only used once `POPE_LIST[CURRENT_POPE]` is nil, which means after the 38th Pope (year 1492.5, about turn 562). After that, the name is a forename key passed to `cm:spawn_character_into_family_tree` (`:214`).
- Why it can desync: `cm:random_number` comes from CA's `campaign_manager`, and that library is not in `original/`. If it wraps `math.random`, each machine draws a different number. Before 1492 the result is thrown away, so nothing desyncs. After the list runs out, each machine spawns a Pope with a different name and age, which desyncs. `cm:model():random_percent` at `:173` is the model RNG and is assumed synced. UNVERIFIED: to confirm, extract `campaign_manager.lua` from Attila's own `data` packs and check `random_number`.
- Fix direction: use the model RNG (`cm:model():random_percent` / `random_number` on the model), or confirm that `cm:random_number` already uses it.

### POPE-2 MEDIUM (M1) — Succession logic runs once per human faction per round
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** (until POPE-6, see below) the succession block in `FactionTurnStart_Pope` (`src/.../mechanics/pope/mechanics_pope.lua`) was guarded by `MP_Once_Per_Round` (`src/.../common/mk1212_common.lua`): in MP it runs only at the first human turn start of each round. The guard is saved as `MP_ROUND_CHECKS`; older saves load it empty. SP is unchanged (the guard always passes).
- **Proof:** `tests/m1/once_per_round_test.lua`, "POPE-2 MP". Against the previous code it ran twice per round with two humans.
- **Confidence reason:** `turn_number` is the round count on every machine; the guard only reads model state and its own saved table.
- **In-game:** not yet tested
- **Off and back on in MP:** POPE-6 turned the whole succession block off in MP on 2026-10-30 and brought it back on 2026-10-31, with this guard (`MP_Once_Per_Round("pope_succession")`). `tests/m1/once_per_round_test.lua` expects one roll per round again.
- Where: `mechanics_pope.lua:161-194` (the `context:faction():is_human()` gate in `FactionTurnStart_Pope`).
- What: The changeover check runs at the turn start of every human faction. In SP that is once per round. With N humans it is N times per round.
- Why it breaks MP: It is deterministic, so it does not desync, but the behaviour changes with the number of humans. On the random path (`:165-178`, reached once `NextPope()` is nil), `random_percent(CHANCE)` is rolled N times per round, so Popes are replaced roughly N times as often. On the scripted path, the change happens at the first human's turn start, so it depends on turn order: the second human's turn start in the same round sees the new Pope.
- Fix direction: gate on a single world-level tick, e.g. the Papal States' own `FactionTurnStart`, or a "processed this turn" turn-number guard saved with `cm:save_value`.

### POPE-6 HIGH (L1-like, engine) — Succession kills the Papal States' leader at a human MP turn start; the kill lands on one PC only
- **Status:** FIXED (2026-10-31), succession back on in MP with a queued kill (fix option 2). From 2026-10-30 it was off in MP (fix option 1) | Confidence: MEDIUM
- **Fix:** `src/campaigns/main_attila/mechanics/pope/mechanics_pope.lua`. In MP: the succession block runs once per round (`MP_Once_Per_Round`, POPE-2), at the first human's turn start; `Pope_Changeover` kills the old Pope through the command queue (third argument `cm:is_multiplayer()`) and sets `POPE_TRAIT_PENDING` (saved; old saves load `false`; only when there was a Pope to kill, so a dead Papacy leaves nothing pending), and the trait and hide go to the character of the Papal States' next `CharacterBecomesFactionLeader` (`CharacterBecomesFactionLeader_Pope_Trait`, a listener of its own, because `Deactivate_Papal_Favour_System` removes `CharacterBecomesFactionLeader_Pope` by name, POPE-4). The "new Pope" message still goes out straight after the kill. SP is unchanged: unqueued kill, trait on the leader read back. An MP save from while the succession was off has `CURRENT_POPE` at its start value, so the catch-up branch installs the right Pope once.
- **Proof:** `tests/mechanics/pope/mechanics_pope_test.lua`: in MP with two humans one changeover per round (scheduled, catch-up, random), queued kill, no trait before the event, trait and hide once on the event's character, nothing from another faction's event or with nothing pending, pending survives a save, same log and draws on two machines; in SP the old behaviour.
- **Confidence reason:** this is the method that passed in game (Q11, 2026-10-30): a queued kill reached both PCs at a client's and at the host's turn start, once each, by the test pack's copy of this code. 1212's own path has now passed too, but only with 2 instances on 1 PC, so it stays MEDIUM until two real PCs have run it.
- **In-game:** MP 2026-10-31 (co-op, 2 instances, 1 PC, Hungary first), test turn 5: both logs show `kill_character character_cqi:629,false,true`, the "new Pope" messages to both humans, `CharacterBecomesFactionLeader` on 754, and `cha_trait_pope` and `hide_character` on 754, at the same point. Whether the message showed on screen was not checked separately. Still to do on two PCs: turn 10 of any MP campaign, or turn 5 of the test campaign.
- Where: `Pope_Changeover` (`original/campaigns/main_attila/mechanics/pope/mechanics_pope.lua:210-277`), called from `FactionTurnStart_Pope` (`:144-195`) at a human's turn start, in SP and MP (the `AUTOMATIC_POPE_SELECTION` gate at `:161` is commented out). Every Pope up to Alexander VI (1492.5) has a fixed year (`mechanics_pope_lists.lua:7-44`), so the scheduled branch (`:179-182`) runs at turn 10 of **every** campaign (Honorius III, 1216.5), then turn 31, turn 60 and so on. It spawns the new Pope as heir, then `kill_character`s the old one (`:235`), then reads `faction_leader()` again to give the new Pope `cha_trait_pope` and hide him (`:238-243`).
- **What happened (MP session 2026-10-30, 2 PCs, tracer v7, test-trigger forced the succession at Austria's turn-5 start; Austria was the client):**
  - Both PCs: identical up to `spawn_character_into_family_tree` and `kill_character character_cqi:629`.
  - Client: `CharacterBecomesFactionLeader character=737` straight after the kill, then `cha_trait_pope` and `hide_character` on 737.
  - Host: no leader change before the next read (whether it would have come later is unknown); `cha_trait_pope` and `hide_character` went to 629, the old Pope. From there `mk_trait_old` went to different characters and `cm:random_number` results differed: a desync. The players resynced from the host's state, in which 629 is still alive and Pope (re-hidden on load); turns 5-10 then matched line for line.
  - The 2026-10-29 session showed the same split for Portugal's leader at Austria's turn start, followed by a host crash.
- **Q11 turn-9 probe (MP session 2026-10-30 evening, 2 PCs, tracer v9, `q11_pope_ai_turn`, Lesser Poland host, Ayyubids client; 3 runs: the first play and 2 reloads that replayed the probe):**
  - All 3 runs: the logs are identical up to `kill_character` (137,524 compared lines in the first run, including every `X` and `S` line and RNG draw), and the spawned Pope has the same cqi on both PCs (988, 991, 995).
  - Host: `CharacterBecomesFactionLeader` straight after the kill, then `cha_trait_pope` and `hide_character` on the new Pope.
  - Client: no leader event, then `cha_trait_pope` and `hide_character` on the old Pope (629, 967, 968).
  - The kill never reached the client, rather than arriving late: no Papal States leader event for the rest of any client log, the old Pope still acting at the end of that turn (`PositiveDiplomaticEvent character=967`, run 2), and at turn 10 the client's Papal States have `c=7` against the host's `c=6`.
  - AI diplomacy then differed, and the game's desync popup followed 1,600 lines or fewer after the kill, at a different point on each PC (`desync_report.txt`: ticks 15837, 1567, 1471). No `SERR`, `ERR` or `M` lines on either PC.
  - **Conclusion (unqueued kill):** with the client's-turn result, the kill took effect only on the PC that runs the current turn (2 moments seen, and a kill at the host's own turn was not tested, so a working model, not a rule). Fix option 2 at an AI turn is ruled out. Only the queued kill can still bring the succession back (it passed: see the next block).
- **Q11 queued-kill result (same evening, tracer v9, retest from the host's turn 9 save, 173,664 compared lines identical over turns 9-19):**
  - Client's turn: `q11_pope_queued` at the Ayyubids' turn 9 start. `kill_character character_cqi:967,false,true`; the leader read straight after was still 967 on both PCs; `CharacterBecomesFactionLeader character=968` came later in that turn at the same point in both logs, then `cha_trait_pope` and `hide_character` on 968.
  - Host's turn: `q11_kill_second_human_turn` at Lesser Poland's turn 11 start. Portugal's leader 1 was killed queued; event `character=1058` on both PCs.
  - **Result:** both pass the rule in fix option 2. The trait must come from the event, because the leader does not change straight after a queued kill. Each passed once. A queued kill at an AI turn is not tested.
  - **Unexplained, not a cause:** the Pope's cqi changes after a load, on both PCs alike: the load hides 629 (`mechanics_pope.lua:115-118`) and the leader is 967 at the Papal States' turn, then the next load hides 967 and the leader is 968. `hide_character` may give the character a new cqi. So a cqi read before a load, or before a hide, may not be valid after it.
- Why it breaks MP: the kill takes effect at once on one machine only (at least when made during the client's turn; a `force_make_vassal` at the same moment reached both PCs, so this is specific to kills), so the Papal States' leader, the trait holder and every later roll diverge. The second `faction_leader()` read only makes it visible sooner.
- **Fix options (2026-10-30: option 1 chosen; option 2 stays open for later):**
  1. *Interim, safe:* in MP, skip the automatic Pope change (the first Pope stays). No kill, no desync; the only loss is the historical Pope names and "new Pope" messages in MP. SP unchanged.
  2. *After Q11:* **Done 2026-10-31.** The queued route passed at both humans' turns (above); the unqueued AI-turn route is ruled out (turn-9 probe, above). The change is the three parts in the fix above.
  3. *Without a kill:* only if the engine offers a synced way to replace a faction leader (none known).

### POPE-3 MEDIUM — Reviving the Papal States registers the favour listeners twice
- Where: `mechanics_pope.lua:150-152` calls `Activate_Papal_Favour_System()` without setting `PAPAL_FAVOUR_SYSTEM_ACTIVE`. `mechanics_pope_favour.lua:365-367` then calls `Reactivate_Papal_Favour_System()` → `Activate_Papal_Favour_System()` again on the Papal States' own turn start. `lib_event_handler.lua:60-97` (`add_listener`) does not de-duplicate by name.
- What: After the Papal States die and come back, every favour listener (`mechanics_pope_favour.lua:103-214`) is registered twice. Each excommunication or favour event then runs twice, e.g. a double `Subtract_Pope_Favour` from `MissionFailed`. After a save/load, the listeners are registered once (`mechanics_pope_favour.lua:37-39`).
- Why it breaks MP: Every machine does the same thing, so this is not a cross-machine desync on its own. But a session that kept running and a session that was reloaded behave differently, which breaks rejoin or reload parity, and a determinism test comparing the two would fail.
- Fix direction: make `Activate_Papal_Favour_System` idempotent (remove the listeners before adding them, or keep a flag), and set `PAPAL_FAVOUR_SYSTEM_ACTIVE` at `:151`.

### POPE-4 LOW — Listener name collision with the favour file
- Where: `mechanics_pope.lua:36` and `mechanics_pope_favour.lua:174` both register `"CharacterBecomesFactionLeader_Pope"`. `mechanics_pope_favour.lua:262` removes it by name, and `lib_event_handler.lua:172-187` removes every listener with that name.
- What: `Deactivate_Papal_Favour_System` also removes the POPE_DEAD listener from this file. After a reload with the system inactive, that listener is back, because `Add_Pope_Listeners` always adds it.
- Why it matters: Today it has no effect, because `POPE_DEAD` (`:139`, not saved) is only read by the college script, which is not required. It is the same kind of continued-session vs reloaded-session difference as POPE-3.
- Fix direction: give the listener a unique name.

### POPE-5 LOW — Inconsistent shroud handling between SP and MP (observation)
- Where: `mechanics_pope.lua:156-158` gates `make_region_visible_in_shroud` to SP at turn start. The new-game call at `:108` runs in MP too.
- What: The author apparently treated shroud reveal as unsafe in MP, but the new-game call is not gated. It is keyed on `current_faction:is_human()`, which is model state, so every machine reveals the region to the same factions. It is deterministic. Recorded only so the gate at `:156` is not taken as proof that shroud calls are unsafe.
- Fix direction: none needed. If the turn-start reveal is wanted in MP, it is deterministic as written, because it is keyed on `context:faction()` and not the local faction.

## Safe local-only uses
- `Pope_Button_Check` (`:123-132`) uses `cm:get_local_faction()` only inside a commented-out block. No effect.
- Every `is_human()` check in this file is on a model faction object (`:92`, `:98`, `:155`, `:161`, `:254`, `:296`, `:307`). They are deterministic and not local.

## Other (non-MP) bugs seen
- `Set_Papal_Controller` passes the undefined global `name` (nil) to `show_message_event` (`:300`, `:311`).

## Dependencies
- `mechanics_pope_favour.lua` (`Activate/Deactivate_Papal_Favour_System`, `PAPAL_FAVOUR_SYSTEM_ACTIVE`), `mechanics_pope_lists.lua` (`POPE_LIST`, `GENERIC_POPE_NAMES`), `common/mk1212_common.lua:519` (`GetTurnFromYear`), and `FactionIsAlive` (common).
- CA `campaign_manager` `cm:random_number`: its source is not in the repo, so whether it is synced is UNVERIFIED.
- Save/load callbacks (`:326-344`) are registered at require time on every machine and are consistent.
