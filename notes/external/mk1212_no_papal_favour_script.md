# External mod: `@mk1212_no_papal_favour_script.pack` (Workshop 3573265394)

**Found:** 2026-10-29, in the user's `used_mods.txt`, where it is the **first** (highest-priority) pack.

## What it is

A 343 MB near-complete copy of the 1212 scripts pack: 153 Lua files plus UI and other assets. Attila resolves each file path from the highest pack that contains it. So for every script path it ships, **this pack's version runs, not `1-1212scripts.pack`'s**. Paths it lacks fall through to the 1212 pack.

Compared with our baseline `original/` (extracted from `1-1212scripts.pack`):
- **Missing (still loaded from the 1212 pack):** `mechanics/pope/mechanics_pope_favour.lua`, `mk1212_coord_retriever.lua`, `mongols/mongol_historical_army.lua`, `lua_scripts/export_ancillaries.lua`.
- **Different:** `scripting.lua`, `mk1212_start.lua`, `mongols/main.lua`, `common/mk1212_common.lua`, `mk1212_change_capital.lua`, `mechanics/mechanics_lists.lua`, `mechanics/population/mechanics_population.lua`, `mechanics/population/mechanics_population_unit_lists.lua`.
- **All other files are identical.**

Despite its name, it doesn't remove the favour script: `mechanics_pope.lua` is identical to 1212's and still calls the favour listeners, which load from the 1212 pack. Its differences look like an **older snapshot of the 1212 scripts**: no boot debug wrapper, no historical-army flag, and the old heir-spawning age logic.

## Decision

2026-10-29: the user is removing this pack from their load order for now, by hand. The MP baseline is therefore `1-1212scripts.pack` plus our submod. The findings below stay on record in case the pack comes back.

## Findings

### EXT-NP-1 CRITICAL — heir spawned with `math.random` age (R1)
- Where: the pack's `campaigns/main_attila/common/mk1212_common.lua:219-250`, in `Check_Character_Age`. `cm:spawn_character_into_family_tree(..., math.random(16, 30), ...)` at `:243`.
- When: from `FactionTurnStart_Global` (`:143`) at **every human faction's turn start**, for **every faction leader aged 60 or over** whose faction has no male general with a father. The 1212 pack's current version removed this ("No heir spawning").
- Why it desyncs: each machine picks a different age for the spawned heir, so the family tree differs at once. The "heir found" test looks for a male *general* with a father. A spawned family member may not satisfy that, so the spawn can repeat every human turn.
- Relevance to CASE-001: an AI vassal whose leader is 60 or older would get a differently aged heir on each machine before its own turn. The divergence would surface when that faction acts. That fits "it desyncs on the vassal's turn", and it would repeat after every reload.
- Fix direction: don't run this pack in MP, or ship our own `common/mk1212_common.lua` (the 1212 version, which has no heir spawn) with a higher priority.

### EXT-NP-2 HIGH — `Transfer_Region_To_Faction` differs from the baseline
- The pack's version sets and clears governor immortality synchronously, with no `cm:callback`. That is actually better for MP than 1212's 0.1 s timer (T1). Any fix we make here must remember both variants exist.

### EXT-NP-3 MEDIUM — our audit baseline differs from what this user runs
- Any script path we don't ship in `src/` comes from this pack for anyone who has it enabled. Our submod must either load above it and ship every file we rely on, or the MP setup must exclude it.
