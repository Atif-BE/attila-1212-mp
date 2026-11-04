# common/ui/mk1212_occupation_decisions.lua
**MP status:** ENABLED in MP since 2026-11-04 with TWASE on every PC (OCC-3); without it the gift option never shows in MP. 1212 neither required nor registered it in MP (`original/campaigns/main_attila/common/main.lua:21-23` and `:34-36`, both `if not cm:is_multiplayer()`).
**Purpose:** Adds a "gift region to ally/vassal" option to the settlement-captured panel. After the player picks Occupy, it transfers the region to the chosen faction.

## Findings

### OCC-1 HIGH — Region transfer depends on a UI selection, the local faction and a real-time timer
- Where: `original/campaigns/main_attila/common/ui/mk1212_occupation_decisions.lua:55-67` (`CharacterPerformsOccupationDecisionOccupy`: `if selected_faction_name` and `context:character():faction():name() == cm:get_local_faction()` → `cm:add_time_trigger("Gift_Region_Occupation_Decisions", 0.1)`), `:117-118` (`selected_faction_name` from `ComponentLClickUp` "faction_row_*"), `:238-247` (`cm:transfer_region_to_faction(selected_region_name, selected_faction_name)`)
- What: `selected_faction_name` exists only on the capturing player's machine, and the local-faction check also limits it to that machine. The transfer then runs from a `TimeTrigger`.
- Why it would desync: host captures a city and gifts it to ally Z, and only the host runs `transfer_region_to_faction`. The client still shows the host owning it. This is the textbook UI→state pattern.
- Fix direction: send (region, recipient) through a synced UI-trigger event and transfer in its handler on every machine; drop the local-faction gate and the timer.
- **Status:** FIXED by OCC-3 (2026-11-04) in MP: the pick and Occupy only send `occupation_gift` (region, recipient) from the capturing PC, and every PC transfers in the handler. The local-faction gate and the 0.1 s timer stay on the capturing PC, where they only decide when the message goes. SP unchanged.

### OCC-2 MEDIUM — Gift candidates come from the local faction's vassal list
- Where: `:141-171`
- What: allies and vassals are computed for `cm:get_local_faction()` from `FACTIONS_TO_FACTIONS_VASSALIZED`, whose MP consistency is itself doubtful (notes/common/mk1212_vassal_tracking.md VAS-1). The list is UI-only, but it feeds OCC-1's selection.
- **Status:** ACCEPTED (2026-11-04): the list stays UI only on the capturing PC; OCC-3's handler re-checks the recipient from model state on every PC. Vassal tracking is consistent between PCs since VAS-1/2/4.

### OCC-3 — Gift on capture in MP through TWASE (user, 2026-11-04)
- **Decisions (user, 2026-11-04):** the gift goes through TWASE, as Buffer States (BUFF-4) and Region Trading (RT-3) do. The other human, being an ally, is in the list as in SP, and the gift to them goes through at once, with no accept step. The test-trigger pack sets up a capture (OCC-4, a separate change).
- **Defaults (not asked):** without TWASE on every PC the gift toggle never shows in MP, so Occupy is plain Occupy (the Buffer States and Region Trading pattern). The gift list stays 1212's, built from the local faction (OCC-2): UI only, and the handler re-checks everything.
- **Plan** (`src/campaigns/main_attila/common/ui/mk1212_occupation_decisions.lua`, `src/.../common/main.lua`):
  - `common/main.lua` requires the file and registers its listeners in MP too.
  - The click flow is 1212's on the capturing PC: the toggle, the faction row, Occupy, then the same 0.1 s timer. In MP the timer sends `MP_Send("occupation_gift", {region, faction})` in place of the transfer.
  - `Occupation_Gift_MP(sender, data)` runs on every PC and transfers only if: it is the sender's turn; the sender owns the region; the recipient is another faction that exists and is alive; and it is the sender's ally (`allied_with`) or in the sender's tracked vassals (`FACTIONS_TO_FACTIONS_VASSALIZED`), as 1212's list. Otherwise nothing happens. Then `cm:transfer_region_to_faction`, as in SP.
  - `MP_SEND_PROTOCOL` 11.
  - SP unchanged.
- **Status:** DONE (2026-11-04) | Confidence: MEDIUM. The same click pattern as Buffer States (BUFF-4, passed on the rig) and Region Trading; every check from model state. Not seen in game yet.
- **Proof:** `tests/common/ui/mk1212_occupation_decisions_mp_send_test.lua`, 15 tests: `common/main.lua` loads and registers it in MP; a gift to an AI ally, to the other human and to a tracked vassal moves the region identically on both machines, saves equal; the client's gift on its turn; only the capturing machine sends, once, and only with a pick; eight drops (not the sender's turn, a region it doesn't own, neither ally nor vassal, a dead vassal, a missing recipient, itself, a missing region, missing data); without TWASE the toggle stays hidden and nothing is sent; SP against `original/` (the transfer and the panel's components).
- **Differences from SP, deliberate:** the handler requires the recipient to be alive also for an ally (1212 checks that for vassals only). An ally with no land and no army is still listed, but the gift is dropped and the settlement is simply occupied.
- **Kept as in SP (review, LOW):**
  - The gifted region is the one nearest the capturing character (`FindClosestRegion`; 1212's own comment says it can be wrong at sea or across a strait). The handler accepts any region the sender owns, so a wrong pick gifts another of the sender's regions, the same on every PC. Recording the occupied region on every PC from the Occupy event would need that event to fire on every PC, which is unverified.
  - A tracked vassal that is now at war with the sender is still accepted, as in SP.
- **Seen in review, LOW:** if the send path drops between the panel opening and the timer (the other PC re-announcing, e.g. after a battle rebuilds its Lua state), the pick is lost and the settlement is simply occupied, with no message. Not a desync. On the rig checklist.
- **Review (separate agent):** no desync, no SP or save change. Fixed from it: the SP test also compares the panel side; the notes above.
- **In-game (rig, 2026-11-04 21:16, 2 instances, 1 PC): PASSED for a gift to the other human (user: "worked flawlessly").** On turn 6 the HRE captured Angulus, opened the gift list, picked Bohemia and occupied. `occupation_gift` ran on both PCs, and Angulus is Bohemia's in both logs. Every `D`/`S`/`E` line is identical through turn 5 (the logs were read while the game ran on). Not yet seen: a gift to an AI ally or vassal, a gift right after a fought assault, and two real PCs. The test-trigger pack sets up the capture (`mk1212_mp_testtrigger.md`).

## Dependencies
- `FindClosestRegion`, `FactionIsAlive`, `HasValue` (common), `FACTIONS_TO_FACTIONS_VASSALIZED` (vassal tracking), `Get_DFN_Localisation`, `FACTIONS_WITH_IMAGES`, `UI_LOCALISATION`.
