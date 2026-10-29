# mechanics/mechanics_silk_road.lua
**MP status:** ACTIVE — `Add_Silk_Road_Listeners()` is called in MP (`original/campaigns/main_attila/mechanics/main.lua:49`).
**Purpose:** On each faction's turn start, applies `mk_bundle_spice_trade_N` for the number of `SPICE_REGIONS` it owns.

## Findings
### SILK-1 LOW — Achievement unlock runs on every machine and uses os.date and local file I/O
- Where: `original/campaigns/main_attila/mechanics/mechanics_silk_road.lua:109-110` → `Unlock_Achievement` (`ironman/ironman_achievements.lua:249-265`: `os.date`, `util.fileExists`, `dev.writeAchievements`/`dev.changeAchievement`, `Display_Achievement_Unlocked_UI`).
- What: When *any* faction (AI included) owns all 5 spice regions, every connected machine unlocks the achievement for its local player and writes its local achievements file.
- Why: no model state changes, so no desync. But it awards the achievement to players who didn't earn it, and the `ACHIEVEMENTS[...]` table differs per machine (it comes from a local file). Anything that later bases model changes on `ACHIEVEMENTS` would desync (nothing here does).
- Fix direction: Only unlock when the faction is the local human faction (a local-only use like that is fine).

## Notes (no finding)
- Bundle logic is deterministic. On a new game only `FACTION_TURN` (= faction_list item 0, `common/mk1212_common.lua:103`) is checked (`:74-80`); other factions update on their first turn start.

## Dependencies
- `HasValue`, `FACTION_TURN` (common), `Unlock_Achievement` (ironman).
