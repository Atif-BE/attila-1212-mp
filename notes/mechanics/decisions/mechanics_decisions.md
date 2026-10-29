# mechanics/decisions/mechanics_decisions.lua
**MP status:** DISABLED — `Add_Decisions_Listeners()` is only called in the SP branch (`original/campaigns/main_attila/mechanics/main.lua:32`). The API functions (`Add_Decision`, `Register_Decision`, …) and save/load callbacks (`:130-142`) still exist in MP. Callers gate on `cm:is_multiplayer()` (e.g. `mechanics_dynamic_faction_names.lua:44`, `:127`).
**Purpose:** A global list of player "decisions" (key, faction, enabled), used by DFN, kingdoms, byzantium and pope for kingdom-formation style actions.

## Findings
### DEC-1 HIGH — Decisions are global, keyed by decision only (single-human data model)
- Where: `original/campaigns/main_attila/mechanics/decisions/mechanics_decisions.lua:12-13` (`AVAILABLE_DECISIONS`/`PRIORITY_DECISIONS`), `Add_Decision` dedupes on key alone (`:20-46`), `Remove_Decision`/`Enable_Decision`/`Disable_Decision` match on key only (`:48-125`). The stored `faction_name` (`[2]`) is never consulted.
- What: Two humans can't both hold `found_a_kingdom`. The second `Add_Decision` returns early. Enabling or removing for one human enables or removes it for the other.
- Why it breaks MP: even if the UI path is synced, decisions shown, enabled and executable are wrong with 2+ humans (e.g. P2 sees P1's enabled "Found an Empire" and can click it; see DEC-UI-1).
- Fix direction: Key decisions by (faction, decision_key); filter the panel by the viewing faction.

### DEC-2 MEDIUM — Save format breaks on separators in keys
- Where: `:144-175` (`,` and `;` delimited, `tostring(enabled)`).
- What/Why: Fine for current keys (no commas). Noted only because a per-faction redesign must keep save compatibility (old saves have `key,faction,bool,;`).

## Dependencies
- Registrants: `mechanics_dynamic_faction_names.lua`, `kingdoms/kingdom_*.lua`, `byzantium/byzantium_reconquest.lua`, `mechanics/pope/mechanics_pope_favour.lua`. Each callback is invoked from the UI (see `mechanics_decisions_ui.md`).
