# story/story_england.lua
**MP status:** ACTIVE — `Story_Initializer` (`original/campaigns/main_attila/story/main.lua:26-33`, called from `mk1212_start.lua:72`) calls `Add_England_Story_Events_Listeners()` whenever `STORY_EVENTS_ENABLED` (saved, `main.lua:48-58`). One MP branch at `story_england.lua:112-117`.
**Purpose:** England–France war dilemma and Normandy mission, Magna Carta dilemmas, barons' civil war, and notification to an allied human HRE.

## Findings
### ENG-1 MEDIUM — two humans (England + France) both drive the France invasion mission
- Where: England's dilemma choice issues France's mission (`original/campaigns/main_attila/story/story_england.lua:211-222`). At France's turn 6 England's listener forces it succeeded (`:162-165`), while story_france.lua:149-157 overrides it to true/false depending on who holds Rouen.
- What: both listeners run on France's FactionTurnStart. The result depends on listener registration order (England's listeners are added first, `story/main.lua:30-31`).
- Why it desyncs / breaks MP: deterministic (same order on every machine), but the outcome is inconsistent: the mission is first forced to succeed, then possibly failed. This only matters with England and France both human.
- Fix direction: own the France mission in one script only.

### ENG-2 LOW — MP "co-op" heuristic for the war dilemma
- Where: `:112-117`. In MP the war dilemma is only issued if England is not allied with France. Deterministic (model state).

### ENG-3 LOW (E1) — `MissionSucceeded_England` uses an undefined `mission_name`
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** `mission_name` is read from `context:mission():mission_record_key()`, as everywhere else in 1212 (`src/.../story/story_england.lua`).
- **Proof:** `tests/story/story_france_england_test.lua`. Taking Normandy ends the English mission and neutralises England and France; other missions change nothing. Against the previous code the branch never ran.
- **Gameplay change, SP and MP (decided 2026-10-29: fix to the intent):** once England takes Normandy, `SetFactionsNeutral` clears the forced England↔France AI stances that `SetFactionsHostile` set when the war began (`:209`). France's AI then goes back to normal diplomacy with England. Before, it stayed forced-hostile forever, because nothing else clears it; the turn check at `:143-150` only re-confirms the mission. `ENGLISH_MISSION_ACTIVE` now clears, so the Normandy garrison listener is no longer re-registered on every load (`:64-71`). The test runs the real `SetFactionsNeutral`.
- **In-game:** not yet tested
- Where: `:311-319` (`mission_name` is a nil global), so the branch never runs and `ENGLISH_MISSION_ACTIVE` stays true until the turn check at `:143-150`. Bug in both SP and MP; deterministic.

## Safe local-only uses
- None. All human checks use model `is_human()`. Listener registration gated on `england:is_human()` (`:34`) is the same on every machine.

## Dependencies
- `CreateCivilWarArmy` (common/mk1212_common.lua:314, difficulty-based; per-machine difficulty in MP was DIFF-1, fixed: MP uses Normal). `Transfer_Region_To_Faction` (common/mk1212_common.lua:539-562): the 0.1 s immortality clear is COM-6, fixed. `SetFactionsHostile`/`SetFactionsNeutral` (common). `FRANCE_MISSION_ACTIVE`/`FRANCE_MISSION_WIN_TURN` globals from story_france.lua.
