# mechanics/islam/mechanics_islam_hajj.lua
**MP status:** DISABLED (not loaded at all) — the `require` and `Add_Islam_Hajj_Listeners()` call are commented out (`original/campaigns/main_attila/mechanics/islam/mechanics_islam.lua:10`, `:14`). Disabled in SP too.
**Purpose:** Hajj dilemma for Muslim human faction leaders, tracked separately for "P1" and "P2".

## Findings
### HAJJ-1 HIGH (if enabled) — Hard-coded two-player model, with a P2 copy-paste bug
- Where: `original/campaigns/main_attila/mechanics/islam/mechanics_islam_hajj.lua:10-13`, `:40-64` (only `HUMAN_FACTIONS[1]`/`[2]`), `:84-98` (P2 branch checks `faction_name_p1` and writes the `_P1` variables), `:107` (sets the undefined global `NEEDS_TO_GO_ON_HAJJ` instead of `_P1`).
- What: Humans #3+ never get the dilemma. P2's dilemma choice is ignored (or applied to P1). A P1 leader change doesn't re-arm the hajj.
- Why: deterministic (all inputs come from the model / `DilemmaChoiceMadeEvent`), so not a desync, but broken with 2+ humans.
- Fix direction: Key the state per faction (table keyed by faction name), saved via a key-pair save.

## Dependencies
- `HUMAN_FACTIONS` (common), `cm:trigger_dilemma`.
