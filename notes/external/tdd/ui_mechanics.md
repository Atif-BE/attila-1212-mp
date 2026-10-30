# TDD (The Dawnless Days): player-driven / UI mechanics

Source: TDD pack 1, extracted read-only at `reference/tdd/`. Paths below are relative to
`reference/tdd/campaigns/main_attila_map/` unless they start with `lua_scripts/` or `script/`.
TDD has no licence text, so this note describes techniques in our own words and quotes only identifiers.

## What this part is

The TDD mechanics a player drives from the UI or from their own actions: region gift/request/restore
(`mechanics/trade_region/`), faction liberation, Gundabad's Plunder resource, Scouts of Rohan, achievements,
strongholds, Beacons of Gondor, settlement lore, rival-faction bonus and Gundabad fame. It also covers
a repo-wide grep for `ComponentLClickUp`, `get_local_faction`, `is_multiplayer`, `trigger_dilemma`,
`DilemmaChoiceMadeEvent`, `UITrigger` and `trigger_custom`, and the `util/` helpers those mechanics call
(`campaign_common.lua`, `message_box.lua`, `pooled_resource_manager.lua`).

Which of these run in MP is decided in one place, `tdd_start.lua:10-101`. It has separate SP and MP start
lists. The MP list leaves out `SettlementsLore_Start`, `TalesoftheEast_start`, `RivalFactionBonus_Start`
(commented out), `Setup_Liberation_System` and `CampaignDebug_Start`. **So liberation, rival-faction bonus
and settlement lore are SP-only in TDD.** The trade-region files register their listeners when the file is
loaded (`scripting.lua:225-226`), so they are always active, MP included.

## MP handling found

### Problem 1: kills, replacements and spawns (POPE-6 / Q11)

- **New faction leader taken from the event context, not by re-reading the faction.**
  `mechanics/gundabad_fame.lua:205-225`: a `CharacterBecomesFactionLeader` listener (filtered to Gundabad
  generals) swaps the "general fame" trait for the "leader fame" trait on `context:character()`, using
  `effect.remove_trait` / `effect.trait` with the event context. It never calls `faction_leader()` after a
  change. This runs in MP (`tdd_start.lua:96`). This is the shape of our POPE-6 option 2: give the trait in
  `CharacterBecomesFactionLeader`. TDD gives no evidence that this was checked in a 2-PC session.
  Confidence that the pattern is right: MEDIUM. That it is MP-proven: unknown.
- **Spawns go through the command queue, and follow-up work runs in the confirmation event.** Both
  `liberate_faction.lua:693-749` and `scouts_of_rohan.lua:181-190` call `cm:create_force(..., true, callback)`.
  With `command_queue = true`, the CA library (`script/_lib/lib_campaign_manager.lua:1787-1795`) waits for
  the model event `ScriptedForceCreated` before it runs the callback. Liberation puts everything that
  depends on the spawn in that callback: the region transfer, peace, vassal or alliance, and treasury
  (comment at `liberate_faction.lua:706`). Scouts' callback (`scouts_of_rohan.lua:362-378`) reads the new
  character by cqi from the callback argument, not by searching the faction. Liberation is SP-only;
  scouts runs in MP (`tdd_start.lua:78`).
- **Kills.** `scouts_of_rohan.lua:204-233` kills by cqi (`kill_character(..., true, true)`), from three
  places: post-battle events (`CharacterPostBattleRelease/Enslave/Slaughter`, `:62-102`), `MissionFailed`
  (`:104-110` → `DeclareWarOnRohan` → `TerminateScript`), and **Isengard's own `FactionTurnStart`**
  (`:283-294`, when Rohan is dead or at war). The last one kills the scout faction's *faction leader* (the
  "hostage" kept to hold the faction alive) at a human's turn start in MP. That is the same situation as
  POPE-6, but TDD never reads the faction or its leader after the kill, so a kill that lands late on one PC
  would have nothing downstream to diverge. Nothing in TDD delays or defers kills specially for MP.
- **Governor-safe region transfer.** `util/campaign_common.lua:209-229` (`tdd_transfer_region_to_faction`)
  makes a region's governor immortal before `transfer_region_to_faction`, because the transfer can kill
  him. It then clears immortality on *every* character of the old owner (`make_all_characters_mortal`),
  which would also wipe any other immortality flag that faction has. This is relevant only if 1212's
  transfers kill governors.

### Problem 2: UI click to synced state (blocker 1)

TDD uses four approaches, and only some of them are sound.

1. **Move the cost to a model event that every PC sees** (Plunder). In SP, ordering a Plunder building
   is charged on the click (`mechanics/plunder.lua:621-651`, with a 0.35 s `add_callback`). In MP the click
   listener is not registered (`:622-624`). Instead the cost is charged on `BuildingCompleted` for
   Gundabad (`:287-302`), and tech costs on `ResearchCompleted` (`:382-388`, `track_focuses` `:401-413`).
   The *gate* is model state, not UI: `update_building_restrictions` / `update_focus_restrictions`
   (`:720-735`, `:792-808`) call `add/remove_event_restricted_building_record_for_faction` and
   `lock/unlock_technology` whenever the resource changes (`on_value_change`, `:139-142`). The tech-panel
   and building-card overlays are only drawn on Gundabad's PC (`:276-282`; comment at `:810`). This is our
   U1 option 3 (a native synced action, reacting to the model event it causes), done cleanly.
   Confidence: HIGH that it is deterministic as written. Its trade-off is that MP charges later than SP,
   and a cancelled build is never charged in MP (correct, since nothing was taken).
2. **Click issues a dilemma, and the effect is applied in `DilemmaChoiceMadeEvent`** (Nenya). In
   `mechanics/fading_of_the_elves_nenya.lua:155-189`, clicking a Nenya ability button in MP calls
   `trigger_nenya_ability_dilemma` (`:298-308`), which calls `cm:trigger_custom_dilemma(LOTHLORIEN_KEY, ...)`
   straight from the `ComponentLClickUp` handler. The effect is applied in the `DilemmaChoiceMadeEvent`
   handler (`confirm_nenya_ability`, `:317-358`). Its comment says it "runs on every client". SP applies
   the effect directly on click. The UI (button, panel, camera) exists only on Lothlorien's PC
   (`:59-76`, `has_nenya_ui` `:84-89`, early return `:344-347`).
   **This is exactly what our PLAYBOOK U1 lists as a mistake** (issuing `trigger_dilemma` from the click
   handler). TDD clearly built it for MP on purpose: it has a separate "multiplayer_version" text state
   at `:247-249`. But nothing in the pack shows it was verified on 2 PCs. Whether a dilemma triggered by
   script on one PC reaches the other PC (or whether the choice is replayed on a PC that never issued the
   dilemma) is **UNVERIFIED** in both projects. Confidence that it works: LOW to MEDIUM (a guess based on
   the deliberate MP design).
3. **Dilemma issued from a model event** (our current U1 option 2). `mechanics/beacons_of_gondor.lua:155-182`
   calls `cm:trigger_dilemma(FACTION_GONDOR_KEY, ...)` from `CharacterLootedSettlement`. Outcomes arrive as
   follow-up incidents handled on `IncidentOccuredEvent` (`:80-86`, `:99-158`), with counters kept in
   `cm:set_saved_value` (`:39-53`). Liberation (SP-only) does the same from a human's `FactionTurnStart`
   (`liberate_faction.lua:466-482`, `:553-585`), with saved "pending" and "refused" flags so the dilemma
   isn't re-issued while open or after a refusal.
4. **Not synced at all: a Lua-only event** (Gift/Request Region). In `mechanics/trade_region/gift_region.lua`,
   the diplomacy-panel button (`:279-300`) opens a script message box (`util/message_box.lua`). Accept
   calls `cm:trigger_event(TDD_GIFT_REGION_EVENT / TDD_TAKE_REGION_EVENT, ...)` (`:360-407`), and the
   listeners (`:421-476`) transfer the region, apply bundles and move treasury. `cm:trigger_event` is the
   script event handler's local dispatch (`reference/vanilla/script/_lib/lib_event_handler.lua:222-236`).
   It never leaves the PC. TDD's own comment at `:356-359` admits this ("doesn't actually flow to other MP
   player"). In MP the feature is still enabled in **co-op when the partner is the human target**, with a
   "Caution: May cause desync! Possibly recoverable" warning (`:118-132`, `:182-198`;
   `util/localisation_strings.lua:45-48`). It is blocked for AI targets and in head-to-head. The request
   path also draws `cm:random_number` from the click (`:387`), so even a failed request moves the model RNG
   on one PC only. Restore Region is turned off everywhere (`restore_region.lua:1`, `ALLOW_RESTORE = false`)
   and its button is hidden in MP (`:35`).

There is no other click-to-state path in pack 1. The rest of the `ComponentLClickUp` hits are UI only:
`achievements_ui.lua`, `kingship_of_rhovanion.lua:247-279` (panel and map), `lua_scripts/tdd_ui_changes.lua:235-567`
(panels, loyalty hiding), `lua_scripts/logging_callbacks.lua` (camera log), the frontend files, and
`custom_intrigues.lua` (all commented out). No `UITriggerScriptEvent` or other network trick exists anywhere.

A UI detail worth noting: `lua_scripts/tdd_ui_changes.lua:440-490` greys out a dilemma's choice buttons on
the chooser's PC when a choice costs more Plunder or treasury than the faction has. This is a local UI gate
on a synced choice, and it's safe because only the chooser can click.

### Problem 3: local faction, timers, RNG, `pairs`, save/load, two humans, errors

- **Local faction.** `local_faction` is a global set in the UI-created callback (`scripting.lua:108-112`).
  - Used for UI only (good): Plunder overlays (`plunder.lua:278`), the pooled-resource bar
    (`util/pooled_resource_manager.lua:310-314`; `start()` gates on the synced `faction:is_human()`,
    `:677-683`), and Nenya.
  - Used for state:
    - `strongholds_system.lua:39-52` gates *listener registration* on `get_faction(local_faction):is_human()`.
      This is always true on a player's PC, so registration matches in practice, but it is a fragile L1
      pattern. The handler itself uses `context:faction()`.
    - `rival_faction_bonus.lua:52-61` applies bundles based on `local_faction`. It is SP-only (MP call
      commented out at `tdd_start.lua:99`).
    - `liberate_faction.lua:616,671` reads `cm:get_local_faction()` inside the synced
      `DilemmaChoiceMadeEvent` handler. In MP it would make peace or vassals with, and bundle, the wrong
      faction on the other PC. It is SP-only.
- **Real-time timers.** `add_callback` re-runs the liberation check and can issue the next dilemma 1-2 s
  after a choice (`liberate_faction.lua:630-636`, `:742-748`; SP-only). The SP-only Plunder click path
  charges after 0.35 s. `achievements_ui.lua:96-98` uses `add_time_trigger` for UI animation only.
- **RNG.** These mechanics use `cm:random_number` (model RNG): liberation general model,
  `random_army.lua:73`, `cleansing_of_mirkwood.lua:927`. The one `math.random` is
  `achievements.lua:32` (`CAMPAIGN_ID`). It is saved, differs per PC, and feeds only the local
  achievements file; it also runs in MP. The click-time `cm:random_number` in Request Region is covered above.
- **`pairs`.** `liberate_faction.lua:499` picks the *first* eligible dead faction in `pairs` order and
  issues its dilemma, which is O1 (SP-only). Plunder's `pairs` loops either sum costs or set per-key locks,
  so order doesn't matter.
- **Save/load.** Most state is saved: the Plunder/pooled-resource value, factors and focuses; scouts' cqis
  (`scouts_of_rohan.lua:381-399`); beacons and liberation via `set_saved_value`; `BOUGHT_REGIONS_COUNT`.
  Not saved: gift_region's `likelihood_cooldown` / `cost_cooldown` (`gift_region.lua:17-18`), which feed
  the request odds and price, and scouts' `ROHAN_SCOUT_ARMY_DEFEATED`, which only lives between
  `BattleCompleted` and the post-battle event.
- **Two humans.** Liberation's turn-start check runs for every human, but its "pending" flag is keyed by
  target faction, not by player (`liberate_faction.lua:492-497`, `:568`). A second human would be blocked
  while the first has a liberation dilemma open (SP-only, so latent).
- **Errors.** No `pcall` in these mechanics. The only one is around faction-script `require`
  (`scripting.lua:142-154`).

### Problem 4: how TDD detects MP and what it changes

- `cm:is_multiplayer()` everywhere, plus `cm:model():campaign_type()` to tell **co-op (4)** from
  **head-to-head (2)** and SP (0) (`gift_region.lua:23-26`, `:97`). We have never used `campaign_type()`.
  It isn't in vanilla's libs or 1212's scripts, so it is an engine model call; verify it in
  `empire.retail.dll` before relying on it.
- SP/MP start lists in `tdd_start.lua` (see above). MP-specific changes in this area:
  - achievements off (`achievements.lua:724`);
  - Plunder charges on completion;
  - Nenya goes through a dilemma, and the SP-only "singleplayer_only_effect" is skipped;
  - Gift/Request Region is limited to human co-op partners;
  - Restore Region is hidden;
  - scouts' scripted escape move on the scout faction's turn is skipped (`scouts_of_rohan.lua:266-281`);
  - Rhûn tales-of-the-east trait/mission follow-ups are skipped (`events/rhurim_events.lua:77-140`);
  - Mirkwood picks event target regions from game state with the model RNG instead of reading the event
    panel (`cleansing_of_mirkwood.lua:246-250`, `:888-930`).

### Problem 5: reusable techniques

These are covered in "Ideas for us" below. The pooled-resource framework (`util/pooled_resource_manager.lua`)
is a tidy pattern:
- it creates its UI only on the owning PC;
- it starts only if the owner is human (synced check);
- all value changes come from model events (incidents, dilemma choices, missions, research, turn start/end);
- it saves value and factors as delimited strings.

## Desync risks TDD itself still has (do not copy)

- **Gift/Request Region in MP co-op**: state changes from a click through a Lua-only event, plus a model RNG
  draw on one PC (`gift_region.lua:356-407`). TDD knows this and only warns the player.
- **Nenya in MP**: a dilemma triggered from a click (`fading_of_the_elves_nenya.lua:155-170`). If
  script-triggered dilemmas don't reach other PCs, Lothlorien's bundles and the fading/eye values diverge.
  Also, `confirm_nenya_ability` applies `factionwide_effect_bundle` itself (`:330-332`) while the dilemma
  payload already carries the same bundle (`:302-307`). This may double-apply, or it may be harmless
  (same bundle refreshed); unverified.
- **Scouts' hostage kill at Isengard's turn start** (`scouts_of_rohan.lua:283-294` → `:204-206`). This is a
  POPE-6-shaped kill at a human's turn start. TDD reads nothing afterwards, but if the kill itself lands on
  one PC only (Q11), the scout faction's survival diverges.
- **`strongholds_system.lua:39-41`**: listener registration gated on the local faction (latent L1).
- **SP-only today, broken if switched on in MP**: liberation (`get_local_faction` in a synced handler,
  `pairs` choice order, timers, per-target pending flag) and rival-faction bonus (`local_faction`).
- **Unsaved Lua state feeding a choice**: gift_region cooldowns.

## Ideas for us (ranked)

1. **Run a 2-PC probe of "click → `trigger_custom_dilemma` → `DilemmaChoiceMadeEvent`" (blocker 1, Q6
   follow-up).** TDD's Nenya ships this as its MP path. If the client clicks a test-trigger button that
   issues a dilemma for its own faction, and both PCs log `DilemmaIssuedEvent` and the same
   `DilemmaChoiceMadeEvent`, then U1 gains a much better route: keep 1212's buttons and just confirm through
   a dilemma, with no need to wait for the next turn start. If it doesn't sync, our PLAYBOOK's "mistake"
   entry gets a concrete citation. This is cheap to add to the tracer/test-trigger pack and has the highest
   value of anything here.
2. **POPE-6 option 2: give the Pope trait in `CharacterBecomesFactionLeader` from `context:character()`**,
   as `gundabad_fame.lua:205-225` does, never by reading `faction_leader()` after `kill_character`. Keep a
   saved "pending Pope trait" flag so the listener only acts on the succession we caused. This supports
   what `notes/mechanics/pope/mechanics_pope.md` (POPE-6 option 2) already plans. It still depends on Q11
   for *when* the kill lands.
3. **Spawns: always `create_force(..., true, callback)` and do the dependent work in the callback**
   (`ScriptedForceCreated`, a model event), passing keys or cqis explicitly (liberation, scouts). Use this
   for any 1212 spawn-then-act code (e.g. the Pope heir spawn) instead of searching the faction straight
   after the call. This is a guess that it helps with POPE-6-style timing; it fits T1's "defer to the next
   model event".
4. **U1 option 3 template (Plunder)**: where a 1212 UI action is really a native action (construction,
   recruitment, research), charge or apply in the completion event (`BuildingCompleted`,
   `ResearchCompleted`) and keep the gate in model state with `add_event_restricted_building_record_for_faction`
   / `lock_technology`, updated whenever the resource changes. The UI only displays. This may fit parts of
   Population UI or HRE costs; check case by case.
5. **Use the UI to grey out unaffordable dilemma choices** (`tdd_ui_changes.lua:440-490`) for our
   blocker-1 dilemmas (e.g. a paid Decision). Only the chooser's PC needs the gate, so it's MP-safe.
6. **`cm:model():campaign_type()` for co-op vs head-to-head (C1/M1)**, after confirming the method exists in
   the engine. This only matters if we ever want different behaviour in head-to-head.
7. **Region Trading (blocker 1)**: TDD has *no* working MP solution. Its co-op-only "may desync" approach
   is not acceptable for us, so keep Region Trading SP-only or route it through a dilemma (idea 1 or our
   current option 2).
