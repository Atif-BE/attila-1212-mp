# luckynations/lucky_nations.lua
**MP status:** ACTIVE (conditionally) — `Lucky_Nations_Initializer` (`original/campaigns/main_attila/luckynations/main.lua:29-30`, called from `mk1212_start.lua:67`) always runs. The listeners register only if `LUCKY_NATIONS_ENABLED`, which on a new game is read from the per-machine ScriptedValueRegistry (`lucky_nations.lua:13-17`). There is no `is_multiplayer()` gate.
**Purpose:** AI-only buffs for a fixed list of "lucky" factions: an effect bundle, +2500 treasury every turn, and better autoresolve odds in AI-vs-AI battles.

## Findings
### LUCK-1 CRITICAL — enable flag comes from a per-machine local registry
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** `src/campaigns/main_attila/luckynations/lucky_nations.lua:13-17`. In MP, `Add_Lucky_Nations_Listeners` sets `LUCKY_NATIONS_ENABLED = false` and returns before any registry read, listener or bundle. This also overrides a `true` loaded from an old MP save, and the next save writes `false`.
- **Proof:** `tests/frontend_flags_test.lua`:
  - MP new game with the registry on: nothing is registered or applied;
  - MP loaded save with the flag on, through the real load callback: stays off;
  - SP on and off: behaviour unchanged (passes on both `original/` and `src/`).
- **Confidence reason:** `cm:is_multiplayer()` is the same on every machine. Nothing else enables the feature.
- **SP change:** none.
- **In-game:** not yet tested.
- Where: `original/campaigns/main_attila/luckynations/lucky_nations.lua:13-17` (`svr:LoadBool("SBOOL_LUCKY_NATIONS_ENABLED")`), then `:19-51`. The value is written by the frontend: `original/lua_scripts/frontend_scripted.lua:107-108` (reset to false at frontend UI creation), `:135-136` (ironman checkbox forces it true), `:140-148` (lucky nations checkbox).
- What: if the flag is true, the script registers `FactionTurnStart` (`apply_effect_bundle` + `cm:treasury_mod(faction, 2500)`, `:54-63`) and `PendingBattle` (`cm:modify_next_autoresolve_battle`, `:65-97`) listeners, and applies bundles on new game (`:35-50`).
- Why it desyncs / breaks MP: the ScriptedValueRegistry is local to each machine. Example: the host ticks "Lucky Nations" (or "Ironman") in the SP campaign menu, backs out and hosts an MP campaign. The host's registry is still true (it is only reset when the frontend UI is created), while the client's is false. Every AI turn, the host gives Venice +2500 gold and the client doesn't → treasury desync on turn 1. The flag is then saved per machine (`:102-112`), so the split persists.
- Fix direction: force `LUCKY_NATIONS_ENABLED = false` in MP (or sync the host's setting through a model-visible channel) before any listener registration.

### LUCK-2 SAFE — "human" determination
- `is_human()` (`:42`, `:57`, `:72`) is model state, the same on all machines, and correct with 2+ humans.

## Dependencies
- `svr` global (`original/campaigns/main_attila/scripting.lua:26`), `LUCKY_NATIONS` list (luckynations/main.lua:12-27), `FactionIsAlive`/`HasValue` (common).
