# TDD pack 1: core and framework

Source: `source-packs/external/tdd_pack1_main_v1.1.0.pack`, extracted read-only at `reference/tdd/`. TDD ships no licence, so this note describes techniques in our own words and quotes no code. Paths below are relative to `reference/tdd/` unless stated otherwise.

## What this part is

TDD's campaign bootstrap (`campaigns/main_attila_map/scripting.lua`, `tdd_start.lua`), its small top-level scripts, its shared helpers in `util/` (notably `pooled_resource_manager.lua`, the framework behind Plunder, Fading and Cleansing of Mirkwood), the frontend and `lua_scripts/` glue (slot-limit patch, pack check, submod loader, logging), and TDD's copy of `script/_lib/lib_campaign_manager.lua`.

## lib_campaign_manager.lua vs vanilla

The diff (`diff reference/vanilla/script/_lib/lib_campaign_manager.lua script/_lib/lib_campaign_manager.lua`, 214 lines) has **one functional change**: the vanilla *pending battle cache* is extended.

- New fields per side: unit count, average unit health, and a "strength" that is unit count weighted by health (`lib_campaign_manager.lua:79-90`).
- Computed in `cache_pending_battle` from the attacker's and defender's own military force (`:2329-2406`, helper `pending_battle_force_stats` `:2334-2350`, using vanilla `military_force_average_casualties` from `lib_misc_campaign.lua:1706`).
- Saved and loaded with the rest of the cache (`:526-531`, `:603-612`), so a reload between `PendingBattle` and `BattleCompleted` keeps the values.
- Six getters at the end of the file (`:2680-2718`).
- Consumers: `mechanics/cleansing_of_mirkwood.lua:707-708` and `mechanics/fading_of_the_elves.lua:726-727`, both from `BattleCompleted` listeners (`:482`, `:481`), both mechanics started in MP.

**Nothing else changed.** Event and callback handling (`add_listener`, `callback`, `add_time_trigger`), the save/load framework, `random_number`, `is_multiplayer`, `get_local_faction` and the faction-start flow are byte-identical to vanilla apart from whitespace. TDD did not patch the engine library for MP at all. Confidence HIGH (mechanical diff).

MP note: the new values are read from the model at `PendingBattle`, so they agree across machines exactly when `PendingBattle` fires at the same model point on both, which is our open Q7. TDD relies on that assumption in MP; it does not prove it.

## MP handling found, per problem

### 1. POPE-6 / Q11: script kills

Nothing found in this part. The core never kills, replaces or spawns faction leaders. The only related helper is `tdd_transfer_region_to_faction` (`util/campaign_common.lua:209-229`): it makes the region's governor immortal before `cm:transfer_region_to_faction` so the engine does not kill him, then makes every character of the old owner mortal again (`:231-237`). It is about avoiding an engine kill, not timing one, and has no MP branch.

### 2. Blocker 1: UI click to synced state

TDD has **no trick to sync a click**, and its own code says so.

- `util/message_box.lua:34-58`: the shared confirm dialog runs its accept/cancel callbacks from a `ComponentLClickUp` listener, i.e. on the clicking PC only.
- Region gifting (outside this part, cited for context) calls that dialog and then `cm:trigger_event(...)`. The comment above it (`mechanics/trade_region/gift_region.lua:355-359`) says they tried to send a Lua event to all instances and it does not reach the other MP player. This independently confirms our finding that `cm:trigger_event` is local (PLAYBOOK, BLOCKER1).
- Their response is policy, not a fix: in MP, gifting is refused in head-to-head and to AI factions, and allowed only to the human co-op partner with a "May cause desync! Possibly recoverable" warning (`gift_region.lua:118-131`, `:182-196`; strings `util/localisation_strings.lua:44-48`). Restore Region is SP-only (`restore_region.lua:35`). `request_region` also draws `cm:random_number` inside the click callback (`gift_region.lua:387`), which is an R2 draw on one PC only.
- The custom intrigue buttons (`custom_intrigues.lua`) were going to set flags from clicks; the listeners are commented out (`:7-28`) and the start call is commented out in both branches (`tdd_start.lua:60`, `:101`).
- What they do well: **`pooled_resource_manager.lua` changes state only from model events.** `register_listeners` (`:497-618`) reacts to `IncidentOccuredEvent`, `DilemmaChoiceMadeEvent` (choice index mapped to a points delta through a data table, `:536-553`), `MissionIssued/Succeeded/Failed` and `ResearchCompleted`, each filtered on `context:faction():name() == self.faction_key`. The only UI listener is a tooltip refresh (`ComponentMouseOn`, `:500-506`). So player choice goes through dilemmas, the same route we chose.
- `lua_scripts/tdd_ui_changes.lua:440-485`: when a dilemma panel is open, TDD reads each choice's payload text and, if the local faction cannot afford it (treasury or plunder points), greys out and disables that choice button. This is pure UI on the deciding PC; the choice itself still travels by `DilemmaChoiceMadeEvent`. It parses English payload text ("Treasury: -", "Plunder: -").

Confidence HIGH for what the code does; the claim that `trigger_event` doesn't cross machines rests on their comment plus our own evidence.

### 3. Local faction, timers, random, `pairs`, save/load, two humans, errors

- **Local faction.** `local_faction` is a global set in the UI-created callback (`scripting.lua:109-139`) and used to `require` a per-faction script (`:119`, `:142-155`). That is L1-shaped, but the faction scripts only change state from `start_faction()` (e.g. `factions/rom_fact_dale.lua:148-153`, a custom mission), which is reached only from the intro cutscene callback (`:71-79`), and vanilla `faction_start` never runs the cutscene in MP (`reference/vanilla/script/_lib/lib_campaign_faction_start.lua:231-246`). Their `faction_*_mp_game_startup` hooks are empty. So it is safe, partly by accident. Other local-faction uses are UI only: the pooled-resource bar is built only where `local_faction == faction_key` (`pooled_resource_manager.lua:310-314`), and `tdd_ui_changes.lua` uses `cm:get_local_faction()` for tooltips and hiding UI (`:165-197`, `:554-556`). `configure_ai_factions` (keys AI personality on the local faction) is disabled (`tdd_start.lua:14`, `configure_ai_factions.lua:20-23`). `Disable_Migration` (`disable_ui_buttons.lua`) uses `faction_is_local` for `ui_state` only and is never called.
- **Timers.** None drive state in this part. `add_callback`/`tm:callback` appear only for UI layout (`tdd_ui_changes.lua`, `frontend_pack_check.lua:102-125`).
- **Random.** Core code uses `cm:random_number` only (`random_army.lua:73`, `util/campaign_common.lua:59,70,80`). No `math.random` in this part. (Elsewhere, `mechanics/achievements/achievements.lua:32` uses `math.random()` for a campaign id; achievements are off in MP, `:724`.)
- **`pairs`.** `pooled_resource_manager` iterates its config tables with `pairs` while changing state: `track_missions` (`:626`, `override_mission_succeeded_status`) and `track_focuses` (`:651`, `add_points`). `add_points` clamps to bounds (`:211`), so the order of a positive and a negative add can matter at a bound. Lua 5.1 string hashing is not randomised, so with the same code and insertion order both PCs iterate the same way. Low risk. Save strings are built with `pairs` (`:747`, `:754`, `:764`), harmless.
- **Save/load.** `pooled_resource_manager` saves value, per-turn factors, active missions and completed focuses as delimited strings with a key prefix (`:737-813`), and its `new()` registers save/load and UI callbacks at module load, with a comment explaining why the UI callback cannot wait for `start()` (`:148-154`). `local_faction` and `human_factions` are recomputed every load. `campaign_debug.lua:678-703` saves Lua tables with `save_value` (SP-only debug).
- **Two humans.** Each pooled resource is one instance per faction; `start()` returns early unless that faction is human (`:677-690`), and every listener filters on its own faction key, so per-faction logic runs once on that faction's own turn, on every PC. `calculate_human_factions()` builds a list of human CQIs (`calculate_human_factions.lua`, called at `tdd_start.lua:13`) but nothing reads it.
- **Errors.** No `pcall` around listeners. The only `pcall` wraps the per-faction `require` (`scripting.lua:143`). `pooled_resource_manager` validates arguments with `script_error` and returns (`:79-89`, `:196-205`).

### 4. How TDD detects MP and what it switches off

- `cm:is_multiplayer()` splits `start_game_all_factions` into an SP list and an MP list (`tdd_start.lua:15-102`). **SP-only:** `CampaignDebug_Start`, `SettlementsLore_Start`, `TalesoftheEast_start`, `RivalFactionBonus_Start`, `Setup_Liberation_System` (Liberate Faction). Everything else runs in MP, including Plunder, Fading, Cleansing, Hunt for the Ring, Kingship and all event scripts. Trade-region files are always loaded but gate their UI on MP (above).
- `cm:model():campaign_type()` distinguishes co-op from head-to-head; TDD's constants are 0 = SP, 2 = MP head-to-head, 4 = MP co-op (`gift_region.lua:23-26`, used `:97`, `:119`). The name is present in `empire.retail.dll` (checked 2026-10-30); the values are TDD's claim, UNVERIFIED by us.
- `pooled_resource_manager:set_bar_visible` hides the bar between the local faction's turn end and start in MP only (`:342-362`), UI only.

### 5. Reusable techniques

- **Submod loader hook.** `scripting.lua:245` requires `lua_scripts.Submod_Script_Loader` last; the shipped file only logs. A submod overrides that one small file to `require` its own init scripts instead of replacing `scripting.lua`.
- **Pack/load-order check** (`lua_scripts/frontend_pack_check.lua`): in the frontend it reads the game's `used_mods.txt`, checks that each required pack is present and in order, counts non-TDD packs, and shows a warning that wrong order or extra mods "make multiplayer impossible". A `ScriptedValueRegistry` flag shows it once per run. **It is switched off in v1.1.0** (`frontend_scripted.lua:59` is commented out).
- **Automatic slot-limit patch** (`lua_scripts/extend_slots.lua:17-58`): on campaign UI creation (`scripting.lua:137`) it writes an embedded exe from a hex table (`slots_binaries.lua`) next to the game if missing, deletes an older exe, runs it with `os.execute`, and sets a `ScriptedValueRegistry` flag so it runs once per game launch. Unlike 1212's manual `MK1212_10slots.exe`, every TDD player gets the patch without doing anything, so slot state is uniform as long as the exe runs.
- **Logging.** `scripting.lua:25-47` replaces `output` and `print` with an appender to `tdd.log.txt` (timestamped, cleared each campaign load).
- **Per-machine settings file** `tdd.cfg` (`scripting.lua:57-99`, read at `:127`): `key=value` lines with `#` comments.
- **Snapshot-at-one-event, consume-at-a-later-event**, with the snapshot saved: the extended pending battle cache (above).

## Desync risks TDD itself still has (in this part; don't copy)

- `tdd.cfg` is per machine and is read in MP: `hideFOW` calls `cm:show_shroud(false)` (`scripting.lua:130-132`, `disable_fog_of_war.lua:27-29`). Probably view only (guess), but it is C1-shaped.
- The slot patch runs per machine; if it fails on one PC (antivirus, permissions), settlements with extra slots diverge, exactly our SLOT-1. Nothing logs or checks it across machines.
- Region gifting in co-op is knowingly unsynced (above), and Request Region's `cm:random_number` runs on one PC.
- `get_event_target_region` (`campaign_common.lua:389-418`) reads the local event panel's subtitle and maps the display name back to a region key; its comment says it must never drive MP state.
- `treasury_mod` for negative amounts relies on integer wraparound and is "not exact" by their own comment (`campaign_common.lua:118-135`). Same on every PC, so a bug, not a desync. Likewise `tdd_transfer_region_to_faction` makes the whole old faction mortal (`:224`).
- The pooled-resource `pairs` order at value bounds (low).
- Battle-driven mechanics depend on `PendingBattle` and `BattleCompleted` timing being the same on both PCs (our Q7), unproven.

## Ideas for us, ranked

1. **Grey out unaffordable dilemma choices locally** (`tdd_ui_changes.lua:440-485`). Ties to Blocker 1 phase 3 / DEC (e.g. Pope money, decisions with a cost through `MP_Choice_Offer`). Keep it UI only, and still check affordability in the `DilemmaChoiceMadeEvent` handler, because a stale or missing grey-out must not change state. Match on our own `mpfix_` dilemma and choice keys, not English payload text.
2. **Independent confirmation for Blocker 1.** A second large mod hit the same wall, found `cm:trigger_event` stays local, and fell back to dilemmas (pooled resources) or to shipping knowingly unsynced co-op features. That supports our dilemma route and our decision to keep Region Trading SP-only. Worth one line in `notes/BLOCKER1.md`.
3. **Add `campaign_type()` to the tracer header** and confirm the values (0/2/4) in our next session. If confirmed, it gives a model-level co-op vs head-to-head switch for problem 4 (e.g. any feature that only makes sense between co-op partners). Verify before mocking (memory rule); the name is in the DLL.
4. **Model/view split as a template** for re-enabled mechanics (pooled_resource_manager): one instance per faction; start only if that faction is human; all state changes in model-event listeners filtered on the faction key; UI built only where the faction is local; everything saved with a prefix. Ties to L1, M1, S1 and Population UI, which we want back. Most of this is what PLAYBOOK already prescribes; the useful extra is the "register save/load and UI callbacks at module load, not from `start()`" ordering note.
5. **POPE-6 (our idea, prompted by the pending battle cache):** snapshot what the second step needs at the first step instead of re-reading the model mid-handler. For the Pope succession, record the spawned heir's CQI when it is created and give the trait by CQI, or give it in `CharacterBecomesFactionLeader`, rather than reading `faction_leader()` right after `kill_character`. TDD itself offers no evidence on kill timing, so this does not settle Q11.
6. **SLOT-1, an auto-applied patch** like `ExtendSlotLimits` would make slot state uniform, but it would mean our pack writing and running 1212's exe on players' PCs. Not recommended; our tracer `slots_patch` header already detects a mismatch.
7. **Frontend load-order warning** (frontend_pack_check pattern) for our fixes pack being missing or below `1-1212scripts.pack`. Low value: the tracer already logs `used_mods.txt`, and TDD itself has its check switched off.
8. **Submod loader hook:** not applicable while we override whole 1212 files; noted in case 1212 ever adds one.
