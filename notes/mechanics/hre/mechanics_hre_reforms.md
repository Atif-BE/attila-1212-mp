# mechanics/hre/mechanics_hre_reforms.lua
**MP status:** DISABLED — `mkHRE:Add_Reform_Listeners()` is only called from `Add_HRE_Listeners()` (`mechanics/hre/mechanics_hre.lua:32`), which is SP-only (`mechanics/main.lua:28-34`). Save/load callbacks (`:296-308`) run in MP. `mkHRE.current_reform` stays 0, which `mechanics_buffer_states.lua:171` reads, but buffer states is SP-only too.
**Purpose:** Nine reforms passed with Imperial Authority and member votes. Reform 5 forces peace between members, and reform 9 annexes all members into the emperor.

## Findings

### HRER-1 HIGH — A human emperor passes reforms from a UI click
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (as HREU-1)
- **Fix:** In MP the panel's vote, back-candidate, decree and reform clicks change nothing, and their tooltips say the player will be asked at turn start. The dilemmas that replace them are slice C of `MP_PLAN.md`; until then a human has no say here.
- **Proof:** `tests/mechanics/hre/mechanics_hre_enable_test.lua`. In-game: not yet.
- Where: `mechanics_hre_ui.lua:239-246` calls `Pass_Reform` (`:153-244`).
- What: `Pass_Reform` removes and applies effect bundles, rebuilds the electors, sets `force_diplomacy` and `force_make_peace` between all members (reform 5), runs `grant_faction_handover` to annex every member plus region bundles (reform 9), and deducts authority.
- Why it desyncs: only the clicking machine runs any of this. Wars, peace and whole factions then differ between machines.
- Fix direction: send it through a synced UI event and run it in the handler.

### HRER-2 HIGH — Human reform votes are cast and retracted from UI clicks
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (as HREU-1)
- **Fix:** In MP the panel's vote, back-candidate, decree and reform clicks change nothing, and their tooltips say the player will be asked at turn start. The dilemmas that replace them are slice C of `MP_PLAN.md`; until then a human has no say here.
- **Proof:** `tests/mechanics/hre/mechanics_hre_enable_test.lua`. In-game: not yet.
- Where: `mechanics_hre_ui.lua:247-256` calls `Cast_Vote_Reform` and `Remove_Vote_Reform` (`:246-256`). `Calculate_Reform_Votes` (`:101-121`) keeps a human's vote only if it is already in `reforms_votes` (`:113-116`).
- Why it desyncs: `reforms_votes` differs between machines, so the AI emperor's pass condition (`:91`) differs and an AI reform passes on one machine only.
- Fix direction: route through a synced UI event.

### HRER-3 MEDIUM — Reform votes recalculated on every human turn start
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (same helper as COM-2)
- **Fix:** `Calculate_Reform_Votes` uses `MP_Once_Per_Round`.
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_test.lua`, determinism and the SP baseline against `original/`. In-game: not yet (HRE is still off in MP).
- Where: `:95-97`.
- What: runs once per human per round. It is deterministic, but the code assumes one player.

### HRER-4 MEDIUM — Reform message sent to the local faction
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (as HRE-1)
- **Fix:** Through `Message_Factions` (HRE-1).
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_test.lua`, determinism and the SP baseline against `original/`. In-game: not yet (HRE is still off in MP).
- Where: `:231-239`. This is the same UNVERIFIED event-feed question as HRE-1.

### HRER-5 LOW — Uses an undefined global `context` in a model call
- Where: `:196-197`, `cm:grant_faction_handover(..., turn_number-1, turn_number-1, context)`. `context` is not defined in `Pass_Reform`, so it is nil unless a global named `context` exists. It behaves the same on every machine. UNVERIFIED whether the engine accepts nil there.
- `Remove_Vote_Reform` (`:250-256`) removes from the table while iterating forward. That is harmless for a single entry.

## Safe local-only uses
- `CloseHREPanel(false)` and `Button_Check()` at `:217, :227`: UI only.

## Dependencies
- `POPULATION_REGIONS_POPULATIONS`, `Apply_Region_Economy_Factionwide` (population, SP-only), `Unlock_Achievement`/`IRONMAN_ENABLED` (ironman), `BuildPrinceElectors` uses `mkHRE.historical_electors` (lists).
