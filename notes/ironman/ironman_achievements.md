# ironman/ironman_achievements.lua
**MP status:** PARTIAL — `Add_Ironman_Achievement_Listeners()` (`original/campaigns/main_attila/ironman/main.lua:15`) always does achievement file I/O and registers the achievement UI listeners. The turn-start achievement check registers only if `IRONMAN_ENABLED` (`ironman_achievements.lua:43-51`), which is a per-machine flag (see notes/ironman/ironman.md).
**Purpose:** Loads/saves the 26 achievement definitions (ironman/achievements/*.lua, data only) and unlock state in a local file, checks conditions each human turn, and shows an unlock popup.

## Findings
### ACH-1 MEDIUM — local file I/O at campaign start in MP
- **Status:** RESOLVED by START-1 (2026-11-03 review), no change | Confidence: HIGH
- **Reason:** each area initializer now runs protected (START-1), so a file error here stops only the ironman area on that PC, not later initializers. The achievement table itself only feeds UI and the local file (ACH-2, SILK-1), never model state.
- Where: `original/campaigns/main_attila/ironman/ironman_achievements.lua:53-82` (`util.fileExists`, `dev.writeAchievements`, `dev.readAchievements`, `dev.changeAchievement` on "MK1212_achievements") runs on every machine, every load, with no flag or MP gate. `Unlock_Achievement` `:249-266` writes `os.date("%c")`.
- Why it desyncs / breaks MP: `ACHIEVEMENTS[*].unlocked` differs per machine (each player's local file), but no model-changing code reads it (only the UI file and `Unlock_Achievement` use it), so this is not a desync. Risk: file errors at startup on one machine would abort `Ironman_Initializer` there before `Add_Ironman_Achievement_UI_Listeners`. Note that `Ironman_Initializer` runs before `Kingdom_Initializer` etc. in `mk1212_start.lua:65`, so an error here could stop later initializers on one machine only (UNVERIFIED whether the first-tick handler is pcall-protected).
- Fix direction: skip achievement loading in MP, or wrap it in pcall.

### ACH-2 MEDIUM — achievements unlocked for whichever human qualifies, on every machine
- **Status:** ACCEPTED, no change (2026-10-29). `Unlock_Achievement` only writes a local file and shows a UI pop-up, so a wrong unlock on the other player's machine is cosmetic and never reaches game state.
- Where: `:87-243` (`FactionTurnStart_Achievement_Check` for any `is_human()` faction) and external callers (kingdom_persia.lua:108, byzantium_reconquest.lua:270, challenge_this_is_total_war.lua:58, and pope/silk road/population scripts).
- Why it desyncs / breaks MP: with 2+ humans, player B's machine unlocks an achievement that player A earned. This assumes one player. It is local-only, not a desync.
- Fix direction: check `faction_name == cm:get_local_faction()` before unlocking (a local-only effect, so that is safe), or disable in MP.

## Safe local-only uses
- ironman_achievements_ui.lua: `ComponentLClickUp`/`TimeTrigger` listeners and `add_time_trigger` only animate UI components (`ironman_achievements_ui.lua:16-27`, `:95-97`); no model calls.

## Dependencies
- `dev`/`util` (lua_scripts), `SACKED_SETTLEMENTS_TOTAL`, `FACTIONS_TO_FACTIONS_VASSALIZED`, `MAX_TECHS`, `Has_Required_Regions`, `FactionIsAlive` (common/mechanics).
