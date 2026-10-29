# lua_scripts/export_ancillaries.lua
**MP status:** ACTIVE (UNVERIFIED) — a CA-generated vanilla-style ancillary script (header `:1-4`). It appends about 1,100 handlers into `events.<Event>` tables via `events = get_events()` (`:8`), so it loads through the vanilla scripting pipeline, not through `scripting.lua`. Nothing in `original/` `require`s it, so its load path is UNVERIFIED (presumably vanilla `EpisodicScripting`/`all_scripted`).
**Purpose:** Grants ancillaries on character events (`CharacterCompletedBattle` 277, `CharacterRankUp` 267, `CharacterBuildingCompleted` 241, `CharacterCharacterTargetAction` 160, `CharacterFactionCompletesResearch` 67, `CharacterMarriage` 54, ...), each guarded by model-only predicates and `conditions.DateInRange`, then `effect.ancillary(key, chance, context)`.

## Findings

### ANC-1 LOW (UNVERIFIED) — The chance roll is inside vanilla `effect.ancillary`
- Where: e.g. `original/lua_scripts/export_ancillaries.lua:17-26`; the pattern repeats for all handlers.
- What: the logic in this file is deterministic (no `math.random`, `pairs`, local-faction or `is_human` use; checked by grep). The percentage roll happens in vanilla `effect.ancillary`, the same mechanism vanilla Attila uses in MP. That it is MP-safe is assumed from vanilla MP working, but UNVERIFIED.

### ANC-2 LOW (UNVERIFIED) — One handler on `DiplomacyNegotiationStarted`
- Where: `:351-366` (`att_cel_anc_barbarian_companion_ambassador`)
- What: if `DiplomacyNegotiationStarted` fires only on the negotiating player's machine (it is tied to opening diplomacy), the 10% ancillary roll would happen on one machine. The handler also needs `conditions.DateInRange(395, 900, context)`, and 1212 campaign years never fall in that range, so `effect.ancillary` should never be reached in 1212. Whether `DateInRange` uses the in-game year is UNVERIFIED. Vanilla carries the same handler.

## Dependencies
- Vanilla `effect`, `conditions`, `get_events`, `char_is_governor` (not in `original/`).
