# story/story_hre.lua
**MP status:** DISABLED — required only if `mkHRE` exists (`original/campaigns/main_attila/story/main.lua:21-24`; it does, from `mechanics/hre/mechanics_hre.lua:10`), but `Add_HRE_Story_Events_Listeners()` is only called when `cm:is_multiplayer() == false` (`main.lua:35-37`).
**Purpose:** Temporary realm peace between HRE members and the HRE faction at start; excommunication message for a human HRE.

## Findings
### SHRE-1 MEDIUM — blocked by its dependency on the SP-only HRE system
- Where: `original/campaigns/main_attila/story/story_hre.lua:26-32`, `:47-60` (iterates `mkHRE.factions_start`).
- What: the script itself is deterministic (no RNG, no local-faction checks; `is_human()` is model state). It relies on `mkHRE` data, and the HRE mechanic is SP-only (`mechanics/main.lua`).
- Why it desyncs / breaks MP: no direct desync. Enabling it before the HRE mechanic only makes sense if `mkHRE.factions_start` is identical on every machine (it is static data; UNVERIFIED that the MP-disabled HRE system never mutates it).
- Fix direction: enable together with (or after) the HRE mechanic; add a test that `HRE_PEACE_COUNTDOWN` is saved/loaded (`:66-76`).

## Dependencies
- `mkHRE` (mechanics/hre/*).
