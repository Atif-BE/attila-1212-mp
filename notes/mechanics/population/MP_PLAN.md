# Population in MP: plan

Population is the last SP-only feature on the enable list (`STATUS.md`, order of work item 4). The findings are in `mechanics_population.md`, `mechanics_population_ui.md` and `mechanics_population_economy.md`.

## Decisions (user, 2026-11-04)

| Question | Answer |
|---|---|
| What happens to the manpower cost of recruiting without TWASE on every PC? | **Recruits cost no manpower.** Population runs (growth, size bundles, the replenishment block), but a recruit click spends nothing and a dequeue or disband refunds nothing. This matches the HRE panel being view only without TWASE. With TWASE the clicks go through `MP_Send` and cost what they cost in SP. |
| Fix POP-6 (rebellions never cost population because `toupper` is undefined, raiders not cleared at turn end, replenishment cost overwritten per class, disband at sea errors)? | **No. Leave as in SP.** They behave the same on every PC. MP keeps 1212's SP behaviour, bugs included. **Reversed 2026-11-04 (user): fixed in SP and MP, see POP-6 in `mechanics_population.md`.** |

## Defaults (not asked; SP parity or the existing MP pattern)

- **The AI never spends manpower**, as in SP (POP-7). Only human clicks spend.
- **Old MP saves** hold the 9 population keys, saved empty (POP-1), and `is_new_game` is false. As with crusades and HRE, empty tables mean "set up now": the new-game block runs at the first tick of the load. Populations start from 1212's starting values, whatever the turn. This also fixes the "crashes when enabled mid-campaign" item in blocker 6.
- **A click handler only decides when to send.** The message carries explicit keys (character CQI, unit key, queue index), and the handler re-reads the model on every PC (`mk1212_mp_send.md`, design rules). The local selection globals (`LAST_CHARACTER_SELECTED`, `ARMY_SELECTED_*`, blocker 2) are read on the sender only, to build the message.
- **After `MP_Send` returns false the click does nothing.** No local spend, no local queue entry.
- **The tooltips, the faction panel total and the recruit-card cap (POPUI-5) stay as UI** on every PC. They read synced tables, so they show the same numbers everywhere. The cap stays UI only, as in SP.

## What changes on the audit

| ID | Class | What it needs |
|---|---|---|
| POP-1 | S1 / H1 | First-run setup on a load with empty tables (above). Needed before enabling, not skipped under S1: it is a crash, not a reload difference. |
| POP-2, POPUI-1 | U1 | The recruit click goes through `MP_Send` (`pop_recruit`: CQI, unit). The handler spends and fills the queue mirror on every PC. |
| POP-3, POPUI-2 | U1 | The queue mirror is filled only by handlers and model events, so it is the same on every PC. The dequeue click sends `pop_dequeue` (CQI, index) and the handler refunds the entry at that index. |
| POPUI-3 | U1, T1, L1 | Disband: a watch on the clicked army, on the sender, sends `pop_disband` (character, region, refund per class) once the disband has landed there. The handler checks the sender and the data and applies the refund on every PC. See "Slice C done" below. |
| POPUI-4 | U1, T1 | General replacement: once the clicked force has a new general, the sender sends `pop_replace` (force, old, new), and the handler moves the queue entry. 1212's typo (`POPULATION_COMMANDER_TO_REPLACE`) is left as is. |
| POPUI-5 | UI only | No change. |
| POP-4 | S1 | Skipped under the S1 decision: every PC loads the same save. |
| POP-5, POP-9 (`pairs` over `POPULATION_REGIONS_CHARACTERS_RAIDING`, `:234`) | O1 | Sorted keys in MP (`population_pairs`). SP keeps `pairs`, so its float sums don't change. Done in slice A. `:694` only subtracts a constant, so its order can't change the result. It is left as is. |
| POP-6 | — | Fixed in SP and MP (user, 2026-11-04; at first left as in SP). |
| POP-7 | — | Kept (AI doesn't spend). |
| POP-8 | — | All callers are model events or handlers. No change. |
| POPECON-1 | — | No change once the mutators are synced. |
| POPECON-2, HRED-4, and the reform 9 and annex guards | H1 | Our MP guards (`cm:is_multiplayer() == false` at `mechanics_hre_reforms.lua:219` and `mechanics_annex_vassals.lua:325`, and HRED-4's guard around `Refresh_Region_Growths_Population` in `mechanics_hre_decrees.lua`) come off once Population runs in MP, so MP matches SP. |

Other things checked and left alone:
- `Refresh_Region_Growths_Population(false)` reads `FACTION_TURN`. It is set at every `FactionTurnStart` and saved, so it is the same on every PC.
- `CheckArmyReplenishment`, growth, the occupation and battle handlers, and `ResearchCompleted` all run from model events. `BattleCompleted`'s timing on both PCs is still Q7. PFAV-2 relies on it already.
- Mecca's listener reuses the name `CharacterPerformsOccupationDecisionRaze_Population` (`mechanics_islam_mecca.md`). Both are registered in SP too, so MP matches SP.
- `IRONMAN_ENABLED` is off in MP (IRON-1), so the achievement unlock never runs there.
- `cm:trigger_event("UnitDisbanded")` stays local. Its only consumer is the Pope UI.

## Slices

Nothing ships to players until C is done. Population stays off in MP until B.

**A. Deterministic model, Population still off in MP.** Each with a red determinism test first.
1. POP-1: the first-run setup in MP when the loaded tables are empty. SP is unchanged: Population has always run there, so its saves are never empty. The SP baseline test proves it.
2. O1: sorted iteration in MP for the technology and raiding loops (POP-5, POP-9), tested with tables rebuilt in a different order.
3. The scenario harness can load all five population files. The mock gained garrisons, sieges, food shortage, technologies, character types and navies (all checked against TWASE's Attila API dump). The population test world is `tests/lib/population_machine.lua`.

**Slice A done 2026-11-04.**

**B. Enable, clicks spend nothing.**
4. `Add_Population_Listeners` in the MP branch of `Mechanic_Initializer`.
5. In MP the recruit, dequeue, disband and general-replacement clicks change no state (POPUI-1..4). The tooltip and cap code stays.
6. The HRE decree, reform 9 and annex guards come off (H1 row above). The HRE and annex tests are updated for Population running in MP.
7. Determinism tests: two machines through turns with growth, a siege, raiding, a research, a resettle, training and a garrison entry. Logs and draws are equal with the local faction varied. Battles are left out: the mock has no pending-battle cache, and `BattleCompleted` only clears recruitment entries, from the cache every PC shares (Q7).

**Slice B done 2026-11-04** (`tests/mechanics/population/population_enable_test.lua`).

**C. Clicks through TWASE.** `MP_SEND_PROTOCOL` goes up (bump-mp-send-protocol rule).
8. `pop_recruit` and `pop_dequeue`.
9. `pop_disband`, including the retry when the disband hasn't landed yet.
10. `pop_replace`.
11. Tests on the fake TWASE network: host and client clicks identical on both machines, path off means nothing spent anywhere, senders checked, a dequeue after `UnitTrained` removed the entry, and a dequeue and a train in the same tick.

**Slice C done 2026-11-04** (`tests/mechanics/population/population_mp_send_test.lua`, `MP_SEND_PROTOCOL` 9). How it ended up, after review:
- **Disband:** pressing Disband (button or shortcut) on the clicking PC takes a fresh snapshot of the selected army, if it is the local faction's own: its units without the general's (`has_unit_commander`, as SP filters), their strengths, and its region. The accept starts a watch from that snapshot, or adds a pending disband to the army's watch, and starts one timer chain. Every 0.1 s the watch compares the army with the snapshot by unit key, as SP's diff does. Units now missing are refunded by `pop_disband` (character, region, c1..c5), and the snapshot moves on. Because the snapshot is fresh, earlier merges, hires and selection changes don't count. **Deliberate difference from SP:** SP diffs against the selection-time snapshot, so a merge made after selecting the army is refunded as if disbanded (free manpower). MP doesn't refund it. A merge made between pressing Disband and the disband landing can still end a watch early. That is negligible. A failing check is caught (`pcall`), reported locally, and drops only that watch. An army that is gone refunds the whole snapshot to the snapshot's region, as SP does. After 30 empty checks the watch gives up and reports it with a local `script_error` (not a desync). The handler checks the region and that each amount is a whole number from 0 up to 20 times the largest unit cost. It also drops a character that belongs to another faction, but a CQI that no longer exists passes, so against a modified client that check is no real guard (the trust model is honest same-pack PCs). Without the path, no watch starts. SP's own disband code is untouched apart from the POP-6 fix. A partial disband at sea refunds to the faction's closest port, as SP does since POP-6 (2026-11-04).
- **Replacement:** the replace click remembers the army's force CQI and its old general. The accept's timer waits until that force has a different general (`military_force_for_command_queue_index`), then sends `pop_replace` (force, old, new). The handler checks that the new character is the sender's and leads that force. The selection plays no part. This assumes the force keeps its CQI when its general is replaced, which is unverified (slice D).
- **Recruit cap:** after a recruit or dequeue message runs, the sender re-checks its recruit cards (`Unit_Cards`), as crusader recruitment does, so the cap follows the spent manpower. It does this only while the recruitment panel exists, because `Unit_Cards` doesn't check for it.
- **Open (slice D):** 1212's SP disband code compares `force:general_character() == LAST_CHARACTER_SELECTED`. If the engine gives a new interface object on every call, that is never true, and SP refunds the whole selected army on any disband. MP refunds only the units that went, which is what 1212's code means to do. Check in SP: disband one unit of a full army, and see whether the region's manpower goes up by that unit only.
- The mock's unit lists are live, forces have their own CQIs, and units can carry a commander.

**D. In game.** Prepared 2026-11-04: tracer v14 (the region `D` lines below) and the Population steps in `TEST_CAMPAIGN.md`. **Rig run 2026-11-04 (2 instances, 1 PC, turns 1-3): recruit and dequeue passed on both PCs, every `D region:` line identical** (`TEST_CAMPAIGN.md`). Population then left the test campaign (user: it worked). Still unseen: a disband, a general replacement (the force CQI assumption), an old save (POP-1) and the SP disband question. They are optional steps in the next campaign. Also seen: 1212's own errors POP-10 and POPUI-6, the same on both PCs.
- Tracer v14: each region's `D` line ends with `pop=`/`mp=` totals once Population tracks the region. A population split shows as the first differing `D region:` line, before any bundle it causes. (The plan first had an `A pop` line per human faction. `A` lines are dropped by the usual diff, so the totals went into `D` lines instead.)
- Rig steps in `TEST_CAMPAIGN.md`, "Population": recruit, dequeue, disband and replace by hand on both PCs, an old MP save loaded with the new pack, and the SP disband question. The test-trigger pack is unchanged: nothing here needs forcing.
- Population stays MEDIUM at best until seen on two real PCs.

## Not in scope

- POP-4 and the other save/reload items (S1).
- Making the recruit cap a model rule (POPUI-5). SP doesn't have one either.
