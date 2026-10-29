# story/story_france.lua
**MP status:** ACTIVE — `Story_Initializer` (`original/campaigns/main_attila/story/main.lua:31`) calls `Add_France_Story_Events_Listeners()`. The listeners are only registered if France is human (`story_france.lua:27`), which is model state and the same on every machine.
**Purpose:** Cathar revolt, English invasion mission (when England is AI), pursue-England and English-rebels dilemmas.

## Findings
### FRA-1 MEDIUM (E1) — runtime error in the "make peace" dilemma choice
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** `DilemmaChoiceMadeEvent_France` looks up `england` and `faction_list` from the model before the loop (`src/.../story/story_france.lua`).
- **Proof:** `tests/story/story_france_england_test.lua`. Choosing peace makes peace with England and with England's allies at war with France, and with no one else. Against the previous code it raised at `:191`.
- **SP change (bug fix):** choosing peace now also ends the wars with England's allies, as written.
- **In-game:** not yet tested
- Where: `original/campaigns/main_attila/story/story_france.lua:189-198`. `faction_list` and `england` are not defined in `DilemmaChoiceMadeEvent_France` (they are locals of other functions), so the loop throws after `cm:force_make_peace(FRANCE_KEY, ENGLAND_KEY)`.
- Why it desyncs / breaks MP: deterministic (it errors identically on every machine), but peace with England's allies never happens.
- Fix direction: fetch `faction_list`/`england` from the model inside the function.

### FRA-2 MEDIUM (M1) — conflicting mission override with story_england.lua
- **Status:** FIXED (2026-10-29) with ENG-1: France's script alone decides (user decision). See `notes/story/story_england.md` ENG-1.
- See ENG-1: on France's turn 6 both scripts call `override_mission_succeeded_status` for `mk_mission_story_france_survive_invasion` (`:149-157` here). The order is the same on every machine; this only matters when England and France are both human.

## Dependencies
- `CreateCivilWarArmy`, `Transfer_Region_To_Faction` (common; the latter uses a real-time `cm:callback`, see the common notes), `SetFactionsHostile`/`SetFactionsNeutral`.
