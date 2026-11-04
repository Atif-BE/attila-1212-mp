# mechanics/mechanics_buffer_states.lua
**MP status:** ENABLED in MP since 2026-11-04 with TWASE on every PC (BUFF-4); without it the button never shows in MP. 1212 only called `Add_Buffer_States_Listeners()` in the SP branch (`original/campaigns/main_attila/mechanics/main.lua:31`).
**Purpose:** "Release buffer state" button on an owned settlement: spawns the liberation faction's army, makes it a vassal, and transfers the region to it.

## Findings
### BUFF-1 HIGH — Spawn/vassalise/transfer executed directly from a UI click
- **Status:** FIXED by BUFF-4 (2026-11-04) | Confidence: MEDIUM (see BUFF-4)
- Where: `original/campaigns/main_attila/mechanics/mechanics_buffer_states.lua:88-131` (`button_buffer_confirm` in a `ComponentLClickUp` listener, `:11-17`): `cm:create_force` (`:110-121`), `cm:force_make_vassal` (`:123`), `Faction_Vassalized` (`:127`, common vassal tracking), `Transfer_Region_To_Faction` (`:130`).
- What: All model changes happen only on the machine whose player clicked.
- Why it would desync: host releases Croatia from a Hungarian region → the host spawns the army, vassalises it and transfers the region. The client has none of this → immediate desync.
- Fix direction: Send (owner faction, region) through a synced UI→model event, and do the spawn/vassal/transfer in its handler.

### BUFF-2 HIGH — Region transfer delayed by a real-time TimeTrigger, reading a UI global
- **Status:** FIXED by BUFF-4 (2026-11-04) in MP: the region key travels in the message, and the transfer comes from a second synced message 0.1 s later (or at the next turn boundary). SP keeps 1212's trigger.
- Where: `:124` `cm:add_time_trigger("region_transfer", 0.1)` → `:200-203` `Transfer_Region_To_Faction(REGION_SELECTED, ...)`.
- What: The transfer happens 0.1 s of wall-clock time later, using `REGION_SELECTED` as it is *then* (set by the local SettlementSelected handler in common).
- Why: wall-clock timing and selection state differ per machine. Even inside a synced handler, the transfer would land at different model points on each machine, and could target a different region if the player selects another settlement within 0.1 s.
- Fix direction: Capture the region key at click time and do the transfer on a model event/callback, not a TimeTrigger.

### BUFF-3 MEDIUM — Acting faction taken from `FACTION_TURN` (assumes one human acting at a time)
- **Status:** FIXED by BUFF-4 (2026-11-04) in MP: the acting faction is the message's sender, and it must be the faction whose turn it is (MP turns are sequential, as the Annex button relies on). SP unchanged.
- Where: `:91`, `:156`, `:177` (`cm:get_local_faction() == FACTION_TURN` gate for showing the button).
- What/Why: The releasing faction is whoever's FactionTurnStart fired last, not the clicking player. With several humans (or if MP turns are simultaneous; UNVERIFIED), this is wrong and differs from the clicker's faction.
- Fix direction: Use the clicking player's faction, passed explicitly in the synced event.

## Safe local-only uses
- `CreateBufferStateUI` (`:43-53`), `OnSettlementSelected_Buffer`/`OnSettlementDeselected_Buffer` (`:153-198`), `BufferPanelClosed` (`:206-218`): UI only.

## Dependencies
- `REGION_SELECTED` (common UI global), `REGIONS_LIBERATION_FACTIONS` / `BUFFER_STATE_SPEAR_UNITS` (`mechanics_lists.lua:198`, `:387`), `Transfer_Region_To_Faction` (`src/campaigns/main_attila/common/mk1212_common.lua`, which clears the governor's temporary immortality per COM-6), `Faction_Vassalized` (`common/mk1212_vassal_tracking.lua:219`), `mkHRE.factions_start/current_reform` (HRE).

### BUFF-4 — the release button acts in MP through TWASE (user, 2026-11-04)
- **Decisions (user, 2026-11-04):** Buffer States on in MP. Same rules as SP. Without TWASE on every PC: off in MP (no dilemma fallback).
- **Status:** DONE (2026-11-04) | Confidence: MEDIUM. The same proven click pattern as the Decisions panel and the Annex button, every check from model state. Script `create_force` (Mongol spawns) and `force_make_vassal` (test pack) have been seen in MP; a region transfer from a TWASE message has not. Not seen in game yet.
- **Fix** (`src/campaigns/main_attila/mechanics/mechanics_buffer_states.lua`, `src/campaigns/main_attila/mechanics/main.lua`):
  - `mechanics/main.lua` calls `Add_Buffer_States_Listeners()` in MP too.
  - The button shows on the local player's own settlement on its turn, as in SP, and in MP only when `MP_Send_Available()`.
  - In MP, `button_buffer_confirm` sends `MP_Send("buffer_release", {region = REGION_SELECTED})` and changes nothing itself.
  - `Buffer_State_MP_Release(sender, data)` runs on every PC and drops the message unless:
    - it is the sender's turn (`FACTION_TURN`);
    - the region has a liberation faction, in the world and not alive;
    - the sender owns the region;
    - 1212's HRE rule allows it;
    - no release of that region is pending.
  - Then it does SP's steps in SP's order: `create_force` (SP's units and id), `force_make_vassal`, `Faction_Vassalized`.
  - The transfer. SP: a 0.1 s real-time trigger reading `REGION_SELECTED`. MP: the releasing PC alone sets a 0.1 s trigger, as SP does, and when it fires sends a second message, `buffer_transfer {region}`. That message runs on every PC at the same point, so the region moves about as soon as in SP.
    - `Buffer_State_MP_Transfer_Click` moves it only if that region is pending for that sender, and only while the sender still owns the region.
    - If the follow-up never comes (the sender's PC left, or its send failed), the region moves at the next faction turn start or end, on every PC.
    - Not the `create_force` callback (first version, changed in review): vanilla `force_created` calls it only when the new general stands exactly on the settlement's tile, which a faction with no regions most likely never does, so it would almost never fire. The callback stays empty, as in SP.
    - Left as in SP: vanilla's `campaign_manager_create_force_<id>` listener is never removed when `force_created` finds no match, and runs again at each later `ScriptedForceCreated`. Harmless, and the same on every PC.
  - The pending transfers are saved (`BUFFER_MP_PENDING`, MP only, sorted).
  - In MP the click listener ignores clicks from the region trade offer pop-up (RT-2), which reuses this prompt's layout and button names.
  - `MP_SEND_PROTOCOL` 10 (two new actions; 9 on its branch, renumbered at the merge after Population took 9, `buffer_release` and `buffer_transfer`).
- **SP:** unchanged (baseline test against `original/`). SP saves gain no key.
- **Proof:** `tests/mechanics/mechanics_buffer_states_mp_send_test.lua`, 17 tests:
  - the host's and the client's releases, identical logs, draws and saves on both machines;
  - drops: not the sender's turn, not the sender's settlement, a living liberation faction, no liberation faction, a liberation faction not in the world, an HRE member before reform 9, a second release of a pending region;
  - only the releasing machine sends the follow-up; a follow-up from another faction or for a region not pending moves nothing; a region the sender no longer owns stays;
  - the fallback at the turn boundary, once only, and across a save and reload;
  - the button only with the path on; nothing sent or changed with it off;
  - SP against `original/`.
  The mock now holds `create_force` callbacks until the test creates the forces (`queue_forces`), as vanilla's command queue does, so the order is SP's.
- **In-game (rig, 2026-11-04 20:36, 2 instances, 1 PC, test-trigger `buffer_ready`): PASSED.** On turn 2 the HRE released Angulus (given by the pack from Denmark, liberation faction Granada). `buffer_release` and, 0.1 s later, `buffer_transfer` ran on both PCs: Granada's army (`create_force`, four `mk_gran_t1_andalusian_jund`), `force_make_vassal` HRE→Granada and the region to Granada, in the same order in both logs. Every `D`/`S`/`E` line is identical through turn 4 (`TEST_CAMPAIGN.md`). Not yet two real PCs.
- **Review (separate agent):** no desync, no SP or save change. Fixed from it: the transfer no longer waits for the spawn callback (MEDIUM, above); more drop tests (LOW). Recorded: the leftover vanilla listener (LOW).
