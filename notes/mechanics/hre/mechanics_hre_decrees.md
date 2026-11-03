# mechanics/hre/mechanics_hre_decrees.lua
**MP status:** DISABLED — `mkHRE:Add_Decree_Listeners()` is only called from `Add_HRE_Listeners()` (`mechanics/hre/mechanics_hre.lua:29`), which is SP-only (`mechanics/main.lua:28-34`). Save/load callbacks (`:212-224`) run in MP and keep `active_decree = "nil"`, which `mechanics_population.lua:639` reads.
**Purpose:** The emperor issues 15-turn decrees that apply effect bundles to the emperor and every HRE member.

## Findings

### HRED-1 HIGH — A human emperor's decree is activated from a UI click
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (as HREU-1)
- **Fix:** In MP the panel's vote, back-candidate, decree and reform clicks change nothing, and their tooltips say the player will be asked at turn start. The dilemmas that replace them are slice C of `MP_PLAN.md`; until then a human has no say here.
- **Proof:** `tests/mechanics/hre/mechanics_hre_enable_test.lua`. In-game: not yet.
- Where: `mkHRE:Activate_Decree` (`:108-134`) is called from `ComponentLClickUp` at `mechanics_hre_ui.lua:231-236`.
- What: it applies effect bundles to every HRE faction (`:170-180`), deducts Imperial Authority (`:113`), sets `active_decree` and the turns left, and calls `Refresh_Region_Growths_Population(true)`.
- Why it desyncs: only the clicking machine applies the bundles and deducts authority. Every other machine's model is missing them.
- Fix direction: send the click through a synced UI event and run `Activate_Decree` in its handler.

### HRED-2 HIGH — `cm:random_number` picks the AI decree
- Where: `:98`.
- Why it desyncs: the same UNVERIFIED RNG question as HREF-3.
- Fix direction: use a synced RNG, or a deterministic choice such as turn number modulo the decree count.

### HRED-3 MEDIUM — Decree message sent to the local faction
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (as HRE-1)
- **Fix:** Through `Message_Factions` (HRE-1).
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_test.lua`, determinism and the SP baseline against `original/`. In-game: not yet (HRE is still off in MP).
- Where: `:117-126`.
- What: `show_message_event(cm:get_local_faction(), ...)` runs only if the local faction is an HRE member. This is the same UNVERIFIED event-feed question as HRE-1.

### HRED-4 MEDIUM — Calls into the SP-only population system
- **Status:** RESOLVED (2026-11-04) | Confidence: HIGH
- **Fix:** from 2026-10-31, `Refresh_Region_Growths_Population` and reform 9's population block ran in SP only. Since Population slice B (2026-11-04) Population runs in MP, so both guards are gone and HRE calls Population as in SP (1212's own code again).
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_test.lua`, "HRED-4": the decree refresh and reform 9's bundles run in MP. In-game: not yet.
- Where: `:133`, `:159` call `Refresh_Region_Growths_Population(true)` (`mechanics/population/mechanics_population.lua:869`).
- Why it mattered (before Population ran in MP): population was SP-only (`mechanics/main.lua:37`). Enabling HRE in MP without population would run this on uninitialised population tables. UNVERIFIED whether that throws or silently does nothing.
- Fix direction (taken): enable population first.

### HRED-5 LOW — `Deactivate_Decree` removes the wrong bundle from the emperor
- Where: `:139-140`. It checks `emperor_effect_bundle_key` but removes `member_effect_bundle_key` from the emperor. Deterministic bug, not MP-specific. The emperor bundle expires after its duration anyway.

## Dependencies
- `Refresh_Region_Growths_Population` (population, SP-only), `mkHRE.factions`, `Get_Faction_State`.
