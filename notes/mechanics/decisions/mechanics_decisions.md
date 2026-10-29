# mechanics/decisions/mechanics_decisions.lua
**MP status:** ENABLED (view-only panel, 2026-10-29; see `mechanics_decisions_ui.md` DEC-UI-3). Originally DISABLED — `Add_Decisions_Listeners()` is only called in the SP branch (`original/campaigns/main_attila/mechanics/main.lua:32`). The API functions (`Add_Decision`, `Register_Decision`, …) and save/load callbacks (`:130-142`) still exist in MP. Callers gate on `cm:is_multiplayer()` (e.g. `mechanics_dynamic_faction_names.lua:44`, `:127`).
**Purpose:** A global list of player "decisions" (key, faction, enabled), used by DFN, kingdoms, byzantium and pope for kingdom-formation style actions.

## Findings
### DEC-1 HIGH — Decisions are global, keyed by decision only (single-human data model)
- **Status:** FIXED (2026-10-29) | Confidence: HIGH (pure data logic; the lists only change from model events and are saved in the old format)
- **Fix:** `src/.../mechanics/decisions/mechanics_decisions.lua`: `Decision_Matches` (key, plus the faction when one is given in MP) used by `Add_Decision` (dedupes on key+faction in MP), `Remove_Decision`, `Enable_Decision`, `Disable_Decision` (new optional `faction_name` argument). `Enable_Decision` highlights the button only for the local faction's decision in MP (UI).
- **Proof:** `tests/mechanics/decisions/mechanics_decisions_test.lua`: two humans hold the same decision, enable/disable/remove touch only the named faction's (available and priority lists); identical saved lists on machines with different local factions, highlight only on the owner's; SP still matches on key alone; save format unchanged.
- **In-game:** not yet tested
- Where: `original/campaigns/main_attila/mechanics/decisions/mechanics_decisions.lua:12-13` (`AVAILABLE_DECISIONS`/`PRIORITY_DECISIONS`), `Add_Decision` dedupes on key alone (`:20-46`), `Remove_Decision`/`Enable_Decision`/`Disable_Decision` match on key only (`:48-125`). The stored `faction_name` (`[2]`) is never consulted.
- What: Two humans can't both hold `found_a_kingdom`. The second `Add_Decision` returns early. Enabling or removing for one human enables or removes it for the other.
- Why it breaks MP: even if the UI path is synced, decisions shown, enabled and executable are wrong with 2+ humans (e.g. P2 sees P1's enabled "Found an Empire" and can click it; see DEC-UI-1).
- Fix direction: Key decisions by (faction, decision_key); filter the panel by the viewing faction.
- Plan (blocker 1, phase 3): in MP, `Add_Decision` dedupes on (key, faction), and `Remove_Decision`/`Enable_Decision`/`Disable_Decision` take an optional faction as a second argument and then only touch that faction's entry. Without a faction, or in SP, they match on key alone as before (SP has one human, so its behaviour is unchanged). `Enable_Decision` only highlights the Decisions button when the decision is the local faction's (UI only). The save format already holds the faction (`key,faction,bool,;`), so saves are unchanged. In MP today nothing adds decisions (every caller is SP-gated), so the lists are empty in existing MP saves.

### DEC-2 MEDIUM — Save format breaks on separators in keys
- Where: `:144-175` (`,` and `;` delimited, `tostring(enabled)`).
- What/Why: Fine for current keys (no commas). Noted only because a per-faction redesign must keep save compatibility (old saves have `key,faction,bool,;`).

## Dependencies
- Registrants: `mechanics_dynamic_faction_names.lua`, `kingdoms/kingdom_*.lua`, `byzantium/byzantium_reconquest.lua`, `mechanics/pope/mechanics_pope_favour.lua`. Each callback is invoked from the UI (see `mechanics_decisions_ui.md`).
