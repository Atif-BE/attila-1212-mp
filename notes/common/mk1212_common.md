# common/mk1212_common.lua
**MP status:** ACTIVE — `Common_Initializer()` (common/main.lua:25-37) calls `Add_MK1212_Common_Listeners()` unconditionally; the save/load callbacks (`:699-719`) register at require time on every machine.
**Purpose:** Shared globals, the global turn/garrison/selection listeners, and the shared helper library (save/load serializers, region/faction queries, `Transfer_Region_To_Faction`, CAI stance helpers) that most other areas call.

## Rebase onto 1212 25.11.26 (S-004, 2026-11-27)
1212's new release rewrote this file's old-age and immortality code (`original/.../common/mk1212_common.lua`). Our copy takes upstream's mechanics and keeps only the MP layer:
- **Old age (COM-1/COM-2):** upstream's `Check_All_Character_Ages` (`:253-267`, every character of every faction, no longer just faction leaders) and refactored `Check_Character_Age` (`:269-297`) are taken verbatim, including the `pcall` at the turn start (`:165-174`). The refactor draws only when a level is due, and never with `random=false` (new game), so the draw count drops. Upstream's own once-per-round guard `LAST_AGE_CHECK_TURN` (`:166-167`, saved `:749`/`:762`) is replaced by our `MP_Once_Per_Round("faction_leader_age")`; the key keeps its old name so a mid-round save from older Rebirth does not check twice. A plain 1212 save's `LAST_AGE_CHECK_TURN` seeds that guard on load when our key is missing. SP is unchanged against `original/` (one human, so both guards pass once per turn).
- **Immortality (COM-6):** upstream's `TEMP_IMMORTAL_CHARACTERS` list, `Clear_Temp_Immortality` (`:594-603`), `TimeTrigger_Global` (`:205-209`) and the turn-start safety net (`:148-151`) are taken verbatim; our `__PENDING_IMMORTALITY_CLEAR` and its cqi lookup are retired. In MP `Transfer_Region_To_Faction` skips upstream's `cm:add_time_trigger(..., 0.5)` (`:588`, T1) and `FactionTurnEnd_Global` also clears, so the clear lands at the next turn start or end on every machine. SP keeps upstream's 0.5 s trigger and safety net exactly.
- **Saves:** upstream's `TEMP_IMMORTAL_CHARACTERS` key is now ours too (`:748`/`:761`). Older Rebirth saves' `PENDING_IMMORTALITY_CLEAR` is merged into it on load, without duplicates.
- **`Log_Immortality`** (`:30-41`) is taken; `IMMORTALITY_LOG_ENABLED` stays `false`. It only writes a file and never feeds state.
- COM-5 (`REGION_TO_TRANSFER` saved), COM-7 (`cm:random_number` in `Generate_Unit_List`) and DIFF-1 (MP difficulty 0) are re-applied unchanged.

## Findings

### COM-1 MEDIUM (was CRITICAL; RNG question resolved) — Old-age traits rolled with `cm:random_number`
- **Resolved 2026-10-29:** vanilla `campaign_manager:random_number` builds its result from `cm:model():random_percent(50)` draws (`reference/vanilla/script/_lib/lib_campaign_manager.lua:1868-1924`), so it uses the synced model RNG. The roll is MP-safe as long as every machine makes the same draws in the same order. What remains is that the roll runs once per human turn start (COM-2), so it happens N times per round with N humans. That is deterministic, but it changes the odds compared with SP.
- Where: `original/campaigns/main_attila/common/mk1212_common.lua:229-270` (`Check_Character_Age`; draws at `:242`, `:251`, `:262`; `cm:force_add_trait` at `:244`, `:254`, `:265`). It is called from `FactionTurnStart_Global` (`:145-156`) for every faction leader whenever a human faction starts its turn, and on a new game for every character (`:113-117`, `random=false`, which still draws).
- What: a 1-in-6 roll decides whether `mk_trait_old` is force-added.
- Why it desyncs: it is safe only if Attila's `campaign_manager:random_number` draws from the synced model RNG. If it wraps `math.random` (unseeded or seeded per machine), the host adds the trait to leader X while the client does not, which changes character stats and death timing. The vanilla `lib_campaign_manager.lua` is not in `original/` or the 1212 packs. CONFIRM by extracting it from Attila's `data.pack` and reading `campaign_manager:random_number`. This one check decides the severity of every `cm:random_number` use across the mod.
- Fix direction: if it is not model-backed, replace it with a deterministic, saved, seeded RNG shared by all machines.

### COM-2 MEDIUM (M1) — Age roll frequency scales with the number of humans
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** the faction-leader age check in `FactionTurnStart_Global` is guarded by `MP_Once_Per_Round` (`src/.../common/mk1212_common.lua`): in MP it runs only at the first human turn start of each round. The guard is saved as `MP_ROUND_CHECKS`; older saves load it empty. SP is unchanged (the guard always passes).
- **Proof:** `tests/m1/once_per_round_test.lua`, "COM-2 MP". Against the previous code it ran twice per round with two humans. A save and load inside a round keeps the guard.
- **Confidence reason:** `turn_number` is the round count on every machine; the guard only reads model state and its own saved table.
- **Rebased 2026-11-27 (S-004):** the guard now wraps upstream's `Check_All_Character_Ages` (every character). Proof: `tests/m1/once_per_round_test.lua`: two humans give the same log and draws on both machines and the same as one human starting (against the pre-rebase code nothing was checked, since it read only faction leaders); the next round checks again; SP log and draws equal `original/` on a new game and two rounds; the guard survives a reload, and a plain 1212 save's `LAST_AGE_CHECK_TURN` stops a second check in the same round. Confidence: HIGH (same guard, upstream's code otherwise verbatim).
- **In-game:** not yet tested
- Where: `:145-156` (pre-25.11.26 baseline)
- What: the all-faction-leaders age check runs once per human `FactionTurnStart`. With N humans it runs N times per round.
- Why it breaks MP: it is deterministic, but older leaders gain `mk_trait_old` (and die) noticeably faster in a 2+ human MP game than in SP. It is a "one player" assumption.
- Fix direction: run once per round (e.g. on the first faction's turn start, or a round-start event) instead of per human turn.

### COM-3 MEDIUM — UI-selection globals are per machine (cross-cutting hazard)
- Where: `:193-196` (`CharacterSelected_Global` → `LAST_CHARACTER_SELECTED`, `Check_Last_Character_Force` `:272-289` → `ARMY_SELECTED_REGION`, `ARMY_SELECTED_TABLE`, `ARMY_SELECTED_STRENGTHS_TABLE`), `:223-227` (`OnSettlementSelected_Global` → `REGION_SELECTED`)
- What: `CharacterSelected`/`SettlementSelected` are UI selection events. They fire on the machine whose player clicked, and the values never match across machines. (That they are local-only is standard CA behaviour but UNVERIFIED for Attila MP.)
- Why it breaks MP: these globals are harmless in themselves. Any consumer that feeds them into a state change desyncs, e.g. `mechanics/pope/mechanics_pope_ui.lua:379` `cm:add_unit_to_force(..., LAST_CHARACTER_SELECTED:military_force()...)` (SP-only: Pope UI listeners are registered only when `cm:is_multiplayer() == false`, `mechanics_pope.lua:53-59`; verified 2026-10-29), `mechanics/mechanics_buffer_states.lua:130,202` `Transfer_Region_To_Faction(REGION_SELECTED, ...)` (SP-only), `mechanics/population/mechanics_population_ui.lua:395,430` `Change_Manpower_Region(...)` (SP-only). Other areas' notes should cite this ID.
- Fix direction: state changes must take their target from a synced payload (e.g. a CQI or region key carried by a UI-trigger event), never from these globals.

### COM-4 MEDIUM — `SACKED_SETTLEMENTS`/`SACKED_SETTLEMENTS2` are saved with the wrong serializer and always round-trip empty
- Where: written as string-keyed maps at `:625-645` (`SACKED_SETTLEMENTS[region_key] = "sacked"`); saved at `:715-716` via `SaveTable` (`:725-733`, iterates `1..#tab`, so the result is `""`); loaded at `:704-705` via `LoadTable`.
- What: after any load, both tables are empty. `SACKED_SETTLEMENTS` is reset every `FactionTurnStart` (`:131`), so only a mid-turn save/reload loses it. `SACKED_SETTLEMENTS2` (Population, SP-only) is never reset and never persists.
- Why it breaks MP: `SackExploitCheck_Pope` (used by mechanics_pope_favour.lua:390 and mechanics_islam_mecca.lua:214, both active in MP) returns true again after a reload for a settlement already sacked this turn, which grants favour twice. Machines diverge only if some reloaded and others did not (e.g. a drop-in rejoin, if Attila supports it: UNVERIFIED). Otherwise it is a reload-vs-continuous difference.
- Fix direction: save with `SaveKeyPairTable` / load with `LoadKeyPairTable`.

### COM-5 MEDIUM (S1) — Deferred region transfer `REGION_TO_TRANSFER` is not saved and holds only one entry
- **Status:** FIXED, save part only (2026-10-29) | Confidence: HIGH
- **Fix:** `REGION_TO_TRANSFER` is saved as `"faction,region,"` and loaded back; a missing key (older saves) means nothing pending (`src/.../common/mk1212_common.lua` save/load callbacks).
- **Proof:** `tests/common/mk1212_common_test.lua`, "a transfer deferred from the owner's own turn survives a save" (MP and SP): a reload between the deferral and the next turn start gives the same log as a continuous run. Against the previous code the transfer was lost.
- **Confidence reason:** the test runs the real deferral, save/load callbacks and `FactionTurnStart_Global`.
- **Not changed (decided 2026-10-29: keep as 1212 plays):** the single slot still keeps only the last deferred transfer of a turn. It is deterministic. In MP today, the only callers are the England/France stories, with one transfer each. A queue would change SP crusade results (`mechanics_pope_crusades.lua:309,775` would hand over every region, not just the last one).
- **In-game:** not yet tested
- Where: `:20`, `:133-143`, `:539-547`
- What: an AI-turn transfer is parked in a single global until the next `FactionTurnStart` of another faction. It is not in the save callbacks (`:699-719`). A second deferral in the same turn overwrites the first.
- Why it breaks MP: a save/reload between deferral and execution loses the transfer, which matters for rejoin and reload consistency. The single slot is deterministic but drops transfers (pope crusades `:309`/`:775` transfer several regions in a loop).
- Fix direction: make it a saved queue.

### COM-6 MEDIUM (T1, S1) — Governor immortality is cleared on a real-time timer
- **Found while fixing:** the original callback calls `cm:get_character_by_cqi`. Attila has no such function: it is absent from vanilla `lib_campaign_manager.lua` and from the strings in `empire.retail.dll`, while `character_for_command_queue_index` is present. The block is marked "From AoC Kingdoms". So the callback always errored, in SP and MP alike, and governors handed over this way **stayed immortal for good**. The timer therefore never actually desynced. It only raised the same error on every machine.
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:**
  - The governor lookup uses `cm:model():character_for_command_queue_index` (the lookup the rest of 1212 uses). The pending entry is removed *before* the engine call, so a failure can never leave it pending to error at every turn.
  - In MP, `Transfer_Region_To_Faction` no longer calls `cm:callback(..., 0.1)`, which is a time trigger (vanilla `lib_misc_campaign.lua` `add_callback`).
  - `__clear_all_pending_immortality` clears the pending governors in sorted cqi order at the start of `FactionTurnStart_Global`/`FactionTurnEnd_Global`. It runs first, so a transfer made in that same event waits for the next boundary.
  - `__PENDING_IMMORTALITY_CLEAR` is saved as `"cqi,cqi,"`. Loaded entries are marked `"loaded"` and are cleared at the next boundary in SP too, because their callback died with the session.
  - In SP the callback otherwise stays in charge, and it now does nothing if its entry was already cleared.
- **Proof:** `tests/common/mk1212_common_test.lua`:
  - MP: identical logs whether timers fire early or late (against `original/`, the clear lands before or after the turn end);
  - MP: no callback, and the clear happens at the next turn boundary;
  - a save made before the clear still clears after the reload, in MP and SP (the previous code left the governor immortal);
  - SP: the 0.1 s callback now really removes the immortality, including on a fast AI turn where the turn end comes before the callback. Against `original/` it errors (`timer_error`);
  - a governor who dies before the clear is skipped, and nothing stays pending or saved.
- **SP change (decided 2026-10-29: fix to the intent):** governors handed over by `Transfer_Region_To_Faction` become mortal again 0.1 s after the handover, instead of staying immortal forever.
- **Confidence reason:** no timer is left in the MP path. The only assumptions are the one 1212 already made (the transfer has been processed by the next model event) and that `character_for_command_queue_index` behaves as in 1212's Pope college code. The clear runs first in `FactionTurnStart_Global`/`FactionTurnEnd_Global`. A listener registered before common that transferred during those events would be cleared in the same event; none does today.
- **Rebased 2026-11-27 (S-004):** 1212 25.11.26 fixed the same bug its own way: a saved `TEMP_IMMORTAL_CHARACTERS` list, cleared by a 0.5 s `TimeTrigger` and a turn-start safety net, with no character lookup (see the rebase section above). We take that and keep only the MP part: no time trigger in MP, and a clear at turn end as well as turn start. Upstream clears a governor who already left the game too (the command targets a cqi with no character); it is the same command on every machine, and the one SP now issues after every handover. **Status:** FIXED | Confidence: HIGH.
  - **Proof:** `tests/common/mk1212_common_test.lua`: MP machines whose timers fire early or late issue the same clear at the same boundary, with no time trigger; SP logs equal `original/` with the timer firing at once, late, or lost to a save; a plain 1212 save's `TEMP_IMMORTAL_CHARACTERS` is cleared at the next boundary (turn end in MP, turn start in SP as upstream); an older Rebirth save's `PENDING_IMMORTALITY_CLEAR` is merged without clearing anyone twice; nothing stays saved once cleared.
  - The points below about the 0.1 s callback and the cqi lookup describe the pre-25.11.26 code.
- **Deliberate MP-only difference:** the governor stays immortal until the next turn boundary instead of for 0.5 s. When England is human, the Magna Carta handover happens at England's turn start, so that governor is immortal for England's whole turn, battles included.
- **In-game:** 2026-10-29, 1 environment (SP, Flanders, tracer v5 + test-trigger): London had no governor, so `Transfer_Region_To_Faction` took the no-governor branch. The transfer itself worked (`transfer_region_to_faction ...,mk_fact_scotland`). The immortality path and `character_for_command_queue_index` are still unexercised; the test-trigger scenario should pick an AI region with a governor.
  - 2026-10-29, 2 environments (MP co-op, tracer v6): Dyrrhachium (Epirus, governor cqi 230) went to Scotland with `set_character_immortality ... true` then the transfer, identical on both PCs. No `false` followed on either PC. Dyrrhachium was Epirus's only region, and the next snapshot shows Epirus one character and one army short, so the governor apparently left the game with it and the lookup found nothing to clear (consistent on both PCs). The scenario now only picks a region whose owner keeps another one.
  - MP session 2026-10-30 (2 PCs, co-op, host Lesser Poland, tracer v7): Cyzicus (Latin Empire, which kept 2 regions; governor cqi 247, also its faction leader) went to Scotland, `true` then the transfer, identical on both PCs. Again no `false` on either PC, and 247 never appears in the logs again. **Explained 2026-11-03:** the governor leaves the game with the transfer (cqi 12, Brigantium, was `gone` at the next snapshot while Castile kept other regions), so the clear has no character to act on and nothing stays immortal. Before that it was unexplained: either the governor leaves the game with the transfer, or `character_for_command_queue_index` finds nothing. Consistent on both PCs, so no desync either way. A tracer probe of the lookup at the clear would settle it.
- Where: `:549-558` (`cm:set_character_immortality(..., true)`, `cm:transfer_region_to_faction`, then `cm:callback(__clear_temp_immortality, 0.1)`), `:25-33`
- What: a model change (immortality off) runs 0.1 s of wall-clock time later. `__PENDING_IMMORTALITY_CLEAR` is not saved.
- Why it breaks MP: a wall-clock callback lands at whatever model point each machine has reached. If the governor can die in that window (e.g. AI-turn processing continues), one machine has them immortal and another does not. A save inside the window leaves the governor permanently immortal after load. Whether `cm:callback` is real-time in Attila MP (vs. model-ticked) is UNVERIFIED.
- Fix direction: clear immortality on a model event (next `FactionTurnStart` / `RegionChangesOwnership`) and persist the pending set.

### DIFF-1 MEDIUM (C1) — Story rebel army composition depends on each machine's difficulty
- Where: `original/campaigns/main_attila/common/mk1212_common.lua:315` (`CreateCivilWarArmy` picks the unit list from `cm:model():difficulty_level()`). Callers that run in MP: `story/story_england.lua:128-129` (Magna Carta refusal) and `story/story_france.lua:87-88,245-246` (Cathar revolt, English barons).
- Why it can desync: if `difficulty_level()` reports each player's own difficulty in MP (Q2), each machine spawns a different army for the same rebel faction. Found by the WW-1 review. The other difficulty readers are not live in MP: crusade defence forces (`mechanics_pope_crusades.lua:985`, reached only from the SP-only crusade listeners) and Ironman (forced off in MP).
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** in MP, `CreateCivilWarArmy` uses the Normal composition (`difficulty = 0`), following the user's WW-1 decision. SP is unchanged.
- **Proof:** `tests/common/mk1212_common_test.lua`. MP machines on Legendary and Easy create identical armies, equal to the SP Normal army; SP still varies with difficulty. Against the previous code, the MP armies differ.
- **Confidence reason:** difficulty no longer reaches state in this path in MP, whatever the answer to Q2.
- **In-game:** not yet tested

### COM-9 LOW — `RegionRebels_Global` is registered but never defined (1212 bug, the same on every PC)
- **Status:** FIXED (2026-11-28) | Confidence: HIGH. Not a desync. Seen 2026-11-03 (4 `SERR` on turns 6-7) and 2026-11-28 14:04 (27, from turn 5, identical on both PCs). 1212's own bug, the same in SP.
- **Fix:** the `RegionRebels_Global` listener registration is removed from `src/.../mk1212_common.lua` (it could only ever raise). **Proof:** `tests/common/mk1212_common_test.lua`, "E1: a region revolt reaches no listener..." (SP and MP; `original/` raises). **In-game:** not yet tested.
- **Where:** `original/campaigns/main_attila/common/mk1212_common.lua:86-89` registers the `RegionRebels` listener `function(context) RegionRebels_Global(context) end`. No 1212 file defines `RegionRebels_Global`.
- **Effect:** every `RegionRebels` event raises "attempt to call global 'RegionRebels_Global' (a nil value)", and EH-1 catches it. No state changes. Removing the listener, or defining a no-op, would only silence the error, so it's left as is unless the noise matters.

### COM-10 LOW � `FactionIsAlive("rebels")` fails: the rebels' faction object has no `has_home_region` (1212's own bug)
- **Where:** `FactionIsAlive` (`mk1212_common.lua:407`, redefined identically in `civil_war_fix.lua:85`, which loads last and wins; see CWF-1, CWF-3).
- **Seen:** rig 2026-11-28 14:04 (2 instances, 1 PC), 15 `SERR` on each PC, one per `rebels` turn start: `FactionTurnStart_Pope_College` -> `Update_Friends_Bundle_Pope_College` (`mechanics_pope_college.lua:743`) -> `FactionIsAlive("rebels")`: `attempt to call method 'has_home_region' (a nil value)`. The `rebels` faction gets turn starts and owns regions (four desert regions) but is not in `world:faction_list()`, and `faction_by_key("rebels")` gives an object with a name and little else.
- **Status:** FIXED (2026-11-28) | Confidence: MEDIUM
- **Fix:** both copies of `FactionIsAlive` answer `false` for a faction object that has no `has_home_region` (a rebels or otherwise unusable object), before calling it. That skips the Friends bundle for the rebels, which is what the error did (it stopped the rest of that listener for them, and nothing else in it applies to the rebels). Every real faction answers as before. SP: the same code ran there, so the same error went with it; recorded as a bug fix.
- **Proof:** `tests/civil_war_fix_test.lua` (the copy in force), `tests/common/mk1212_common_test.lua` (the other copy), `tests/mechanics/pope/mechanics_pope_college_test.lua` "E1" (the rebels' turn start). The mock has `opts.rebels_object` for this: `faction_by_key("rebels")` answers with an object that has `name`, `is_human`, `state_religion` and `is_null_interface` and nothing else.
- **Confidence reason:** whether the rig's object has `is_null_interface` is not known; the guard does not use it.
- **In-game:** not yet tested.

### COM-7 LOW — `math.random` in `Generate_Unit_List`
- **Status:** FIXED (2026-11-03) | Confidence: HIGH (latent: still no caller in `original/`, `src/` or the test packs)
- **Fix:** `Generate_Unit_List` picks each unit with `cm:random_number(#available_units)` (synced model RNG) instead of `math.random` (`src/campaigns/main_attila/common/mk1212_common.lua`, `Generate_Unit_List`). No gameplay change today, since nothing calls it. An empty unit list used to raise in `math.random(0)`; now `cm:random_number` reports a script error and the list comes back empty (no 1212 list is empty).
- **Proof:** `tests/common/mk1212_common_test.lua`, "COM-7": machines with different `math.random` streams give the same lists and the same model draws (against the old code the lists differed); a one-unit list needs no draw.
- **Confidence reason:** `cm:random_number` is confirmed synced; the function has no other input.
- **In-game:** n/a (no caller)
- Where: `:471-482` (`math.random(#available_units)` at `:477`)
- What: no callers in `original/` (grep), so it is dead today. It is non-deterministic if anyone uses it.
- Fix direction: do not use it; switch it to the synced RNG if revived.

### COM-8 LOW — Serializers iterate with `pairs()`, and `LoadKeyPairTables` drops empty lists
- Where: `SaveKeyPairTable` `:763-771`, `SaveBooleanPairTable` `:773-781`, `SaveKeyPairTables` `:783-797` use `pairs`. `LoadKeyPairTables` `:871-873` only restores keys whose list is non-empty.
- What: the saved string's order differs per machine, but the rebuilt table is identical, so no state divergence. The empty-list drop means `t[k]` is `{}` before a save and `nil` after a load. That breaks callers that do `#t[k]` or `table.insert(t[k], ...)` without a nil check (see notes/common/mk1212_vassal_tracking.md VAS-2). Values containing `,` or `;` corrupt the format (region display names after renaming, see notes/common/mk1212_update_region_loc.md).
- Fix direction: when testing, compare tables, not saved strings; keep empty entries or nil-guard consumers.

## Shared helpers (for other areas' notes)
| Helper | Lines | Deterministic? | Notes |
|---|---|---|---|
| `Check_Character_Age(char, random)` | 269-297 (25.11.26) | yes (`cm:random_number`, COM-1); draws only when a level is due and `random` | state-changing (`force_add_trait`) |
| `Check_All_Character_Ages` | 253-267 (25.11.26) | yes (index-ordered lists) | every character; once per round in MP (COM-2) |
| `Generate_Unit_List` | 471-482 | **NO** (`math.random`) | unused |
| `Transfer_Region_To_Faction(region, faction)` | 566-591 (25.11.26) | yes in our copy (saved deferral; MP clear at the next turn boundary) | COM-5, COM-6; upstream clears on a 0.5 s `TimeTrigger` |
| `FindClosestRegion` / `FindClosestPort(x,y,faction|"none")` | 369-453 | yes (index-ordered lists, strict `<` tie → first) | if nothing is found and `faction=="none"`, `faction:home_region()` is called on a string and errors |
| `FactionIsAlive` | 357-367 | yes | returns nil (not false) for nil/"nil"; overridden by civil_war_fix.lua:85 |
| `Get_Strongest_Faction` | 484-517 | yes (array order; ties → first) | |
| `Religion_Check(faction)` | 526-537 | yes | fires custom `FactionReligionConverted`; the UI call path is SP-only (global_ui.lua:62) |
| `Check_Razed_Regions` | 291-312 | yes | fires custom `RegionResettled` |
| `SackExploitCheck_Pope/_Population` | 625-645 | yes, but state lost on load | COM-4 |
| `CreateCivilWarArmy` | 314-355 | yes | `create_force` |
| `SetFactionsHostile/Neutral/Friendly`, `Rename_Faction`, `Are_Regions_Religion`, `Has_Required_Regions`, `Does_Faction_Border_Faction`, `GetTurnFromYear` | 519-693 | yes | |
| `SaveTable/LoadTable/LoadTableNumbers/SaveKeyPairTable(s)/Load*` | 725-878 | yes (see COM-8) | `pairs` order only affects the string |
| `SplitString`, `HasValue` (ipairs), `DeepCopy` (`next`) | 880-922 | yes | DeepCopy's `next` order does not matter for copying |
| UI-derived globals `REGION_SELECTED`, `LAST_CHARACTER_SELECTED`, `ARMY_SELECTED_*` | 16-22 | **per machine** | COM-3 |
| `HUMAN_FACTIONS` | 15, 122-126 | yes (faction_list order, rebuilt each session) | consumers index only `[1]`/`[2]` (plague, mongols, timurids, islam_hajj) and so assume ≤2 humans |

## Safe local-only uses
- `:123`, `:145`: `is_human()` is model state (same on all machines).

## Dependencies
- Event custom-trigger plumbing in `script/_lib/lib_event_handler.lua` (`cm:trigger_event`), `SEPARATIST_FACTION_REBELLION_UNITS`.
