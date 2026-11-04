# mk1212_mp_testtrigger.lua (new, test-trigger pack `src-testtrigger/`)

Forces what is still unseen in game early in a throwaway test campaign. Unlike the tracer, this **changes** the game: every player in an MP test must have the same version installed, or none. Never give it to ordinary players. The order and what each player does: `notes/TEST_CAMPAIGN.md`.

Each scenario runs once per campaign, at the first human turn start of its turn. The pack's listener is registered before 1212's (`scripting.lua` requires it right after the tracer), so a scenario runs before 1212's own turn-start code for that faction. With the tracer installed, each writes `A scenario <name> ...` lines; the game's own effects show as the tracer's usual `C`/`E` lines.

**Safety:** everything only runs in a campaign that had this pack from its first turn (saved flag `MK1212_TESTTRIGGER_ACTIVE`, set on turn 1). Added to an existing campaign by mistake, the pack does nothing.

## Since 2026-11-04: the Buffer States campaign (BUFF-4)

The HRE scenarios left the pack on 2026-11-04: their results are recorded (`TEST_CAMPAIGN.md` session log, 2026-11-03 23:24). Their code is in git history (`git log -- src-testtrigger`). The campaign is co-op, **host the HRE, client Bohemia**, TWASE on both PCs.

**Why a scenario is needed.** 1212's release button shows only on a player's own settlement whose liberation faction (`REGIONS_LIBERATION_FACTIONS`, 186 regions) is not alive, and never for an HRE starting member before reform 9. At turn 1 every one of those liberation factions holds a region (checked against the 2026-11-04 tracer log), and every faction with a single region also has an army. So the button appears only after a player destroys a faction, and forcing that would need a script kill (K1).

- **Turn 2, `buffer_ready`, at the first human turn start, for every human** (sorted by key):
  - A dead faction is chosen from Bosnia, Granada and León, in that order: it exists in the start position, isn't human, isn't alive (`FactionIsAlive`), isn't an HRE starting member before reform 9, and isn't used for another human. 1212 has spear units for all three (`BUFFER_STATE_SPEAR_UNITS`), so the released army is theirs. The order is ours. Florence also has a spear unit, but is not in the start position. A faction absent at the start can be given an army: the Mongol and Timurid invasions do this (seen in MP, MONG-1).
  - A region is chosen: owned by an AI, not its owner's capital (so no AI dies), not under siege, not already given. A region next to one of the human's own comes first; otherwise the first in key order. Keys are sorted, so the pick is the same on every PC.
  - The region goes to the human with 1212's `Transfer_Region_To_Faction` (at a human's turn start, so 1212's deferral for an AI's own turn never applies), and its liberation entry is pointed at the dead faction.
  - The changed entries are saved (`MK1212_TESTTRIGGER_BUFFER`) and set again at load, because `REGIONS_LIBERATION_FACTIONS` is a Lua list that isn't saved.
  - Each human gets one note: `human=`, `region=`, `from=`, `liberation=`, `adjacent=`. Or `skipped` with `no_dead_faction` or `no_region`.
- **A side effect that helps RT-2:** the region isn't a capital, so each player now has one to trade with the other.

The listener runs under `pcall`. The pack's listener comes before 1212's, so an error in it would otherwise skip 1212's turn-start code for that faction.

**Proof:** `tests/testtrigger_test.lua`, 11 tests: nothing happens in a campaign without the pack from turn 1; the HRE scenarios are gone; the pick rules (adjacent first, never a capital, siege, fallback anywhere, missing, alive and HRE-member factions skipped); the release button then shows on that settlement, for its owner on its turn and with TWASE only (`OnSettlementSelected_Buffer`); an unowned region is never picked, and a human with no region still gets one; the release passes BUFF-4's own handler (`Buffer_State_MP_Release`: the dead faction's army spawned and made the human's vassal) after a save and load; save and load; the same log and draws with either local faction and either human moving first.
