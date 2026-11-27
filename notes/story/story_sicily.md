# story/story_sicily.lua
**MP status:** ENABLED with HRE (STORY-HRE, `notes/mechanics/hre/MP_PLAN.md`). Originally DISABLED — `Add_Sicily_Story_Events_Listeners()` is only called when `cm:is_multiplayer() == false` (`original/campaigns/main_attila/story/main.lua:35-38`).
**Purpose:** Sicily vs the HRE emperor at turn 2 and the "Pretender takes Frankfurt" mission. Since 1212 25.11.26, no Sicily/crusade dilemma.

## Findings
### SSIC-1 MEDIUM — depends on SP-only HRE and Crusade state
- Where: `original/campaigns/main_attila/story/story_sicily.lua:63-129` reads `mkHRE.emperor_key`, `CRUSADE_ACTIVE`, `CURRENT_CRUSADE_FACTIONS_JOINED`, and calls `Force_Excommunication`.
- What: the logic itself is deterministic (model `is_human()` only, no RNG, no local faction).
- Why it desyncs / breaks MP: it can't run correctly until the HRE system (SP-only) and Crusades (listed as disabled in MP by `lua_scripts/frontend_mp_campaign.lua:13`) run deterministically in MP.
- Fix direction: enable after HRE/Crusades are MP-safe.
- **1212 25.11.26:** the crusade reads (`CRUSADE_ACTIVE`, `CURRENT_CRUSADE_FACTIONS_JOINED`, `Force_Excommunication`) are gone from the turn start (SSIC-2).

### SSIC-2 — removed crusade dilemma no longer fired (1212 25.11.26)
- **Status:** FIXED (2026-11-27, S-003: adopted from 1212 25.11.26) | Confidence: HIGH
- **Fix:** upstream deleted `mk_dilemma_story_sicily_join_crusade` from its DB and removed both crusade branches from `FactionTurnStart_Sicily` (the human emperor's dilemma and the AI emperor's excommunication, `original/.../story/story_sicily.lua:85-99`). Every Catholic player is now asked by the crusade's own join dilemma. Our only hunk in this file was an MP gate on that dilemma (STORY-HRE), so `src/campaigns/main_attila/story/story_sicily.lua` is deleted and 1212's file loads unchanged. The choice handler for the old dilemma stays, so one issued by an older build is still answered.
- **Proof:** `tests/story/story_hre_mp_test.lua`, "SSIC-2": with Sicily emperor and a crusade under way, three Sicily turn starts trigger neither removed dilemma key (`mk_dilemma_story_sicily_join_crusade`, `mk_dilemma_crusades_join_fifth_crusade`) and excommunicate nobody, for a human or AI Sicily, in SP and MP. Against the previous code SP triggered the removed dilemma.
- **SP change (upstream's):** a human Sicily emperor is no longer asked separately, and an AI one is no longer excommunicated.
- **Confidence reason:** the code path is gone.
- **In-game:** not yet tested

## Dependencies
- `mkHRE` (`mechanics/hre/*`).
