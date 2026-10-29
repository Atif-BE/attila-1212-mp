# story/story_reconquista.lua
**MP status:** ACTIVE — `Story_Initializer` (`original/campaigns/main_attila/story/main.lua:33`) registers the listener while `RECONQUISTA_COMPLETE == false`.
**Purpose:** Gives human Iberian kingdoms a Reconquista mission. The mission fails if they leave Catholicism and succeeds for all once Iberia is Catholic.

## Findings
### RECQ-1 MEDIUM — per-faction religion trackers are not saved
- Where: `original/campaigns/main_attila/story/story_reconquista.lua:16-19` (`ARAGON_RELIGION`, `CASTILE_RELIGION`, `NAVARRE_RELIGION`, `PORTUGAL_RELIGION`); only `RECONQUISTA_COMPLETE` is saved (`:119-129`).
- What: after a save/load the trackers reset to Catholic. Then (a) a faction that already converted re-triggers `override_mission_succeeded_status(..., false)` (`:63-75`), and (b) at completion (`:82-96`) a converted faction gets its mission forced to succeed.
- Why it desyncs / breaks MP: all machines load the same save, so they stay consistent. But behaviour after a reload differs from a continuous session, which is a hazard if one machine ever reloads or rejoins separately.
- Fix direction: save/load the four religion values.

## Dependencies
- `Are_Regions_Religion` (common, deterministic).
