# story/story_sicily.lua
**MP status:** DISABLED — `Add_Sicily_Story_Events_Listeners()` is only called when `cm:is_multiplayer() == false` (`original/campaigns/main_attila/story/main.lua:35-38`).
**Purpose:** Sicily vs the HRE emperor at turn 2, the "Pretender takes Frankfurt" mission, and the Sicily/crusade dilemma.

## Findings
### SSIC-1 MEDIUM — depends on SP-only HRE and Crusade state
- Where: `original/campaigns/main_attila/story/story_sicily.lua:63-129` reads `mkHRE.emperor_key`, `CRUSADE_ACTIVE`, `CURRENT_CRUSADE_FACTIONS_JOINED`, and calls `Force_Excommunication`.
- What: the logic itself is deterministic (model `is_human()` only, no RNG, no local faction).
- Why it desyncs / breaks MP: it can't run correctly until the HRE system (SP-only) and Crusades (listed as disabled in MP by `lua_scripts/frontend_mp_campaign.lua:13`) run deterministically in MP.
- Fix direction: enable after HRE/Crusades are MP-safe.

## Dependencies
- `mkHRE`, pope/crusade globals (`mechanics/pope/*`).
