# startingbattles/startingbattle_lasnavas.lua
**MP status:** ACTIVE — `Starting_Battles_Initializer` (`original/campaigns/main_attila/startingbattles/main.lua:12-13`, called from `mk1212_start.lua:71`) always calls `Add_Las_Navas_Listeners()`; no MP gate. Advertised as enabled in MP by `lua_scripts/frontend_mp_campaign.lua:12`.
**Purpose:** On a new game, forces the battle of Las Navas de Tolosa (human Almohads/Aragon/Castile/Navarre attack) and gives the winner a 10-turn bundle. If none of them is human, it reinforces AI Navarre.

## Findings
### NAV-1 MEDIUM (M1) — only the first human in the priority list gets the battle setup
- **Status:** FIXED (2026-10-29) | Confidence: MEDIUM (Q10)
- **Decision (user, 2026-10-29):** no forced starting battle between co-op partners; head-to-head keeps it.
- **Fix:** in MP, `Las_Navas_Setup` skips the forced attack (and the retreat-disable UI override) when the Almohads attack Castile, both are human, and they are allied. That is the only *direct* human-vs-human pairing: every other human combination attacks the Almohads from the same side (`src/.../startingbattles/startingbattle_lasnavas.lua`). The game gives scripts no direct co-op flag. The engine has a rule `player_is_mp_co_op_ally_and_cannot_attack`, so co-op partners are expected to show as allied.
- **Skipping closes Las Navas** as `BattleCompleted_Las_Navas` would: `BATTLE_LAS_NAVAS_OCCURED = true` (saved) and both Las Navas listeners removed. Otherwise the next attack by any of the four factions would be taken for Las Navas and award `mk_bundle_las_navas_victory`.
- **Not covered (UNVERIFIED):** reinforcements. With the Almohads and Aragon or Navarre human, the Almohads attack AI Castile where the coalition armies stand. A human Aragon or Navarre army in reinforcement range might join. In co-op that would be a forced battle against the partner's ally.
- **Proof:** `tests/startingbattles/startingbattle_lasnavas_test.lua`: no attack between allied Almohad and Castilian humans, and Las Navas is closed (flag set, listeners gone); head-to-head keeps it; Aragon and Castile both human still attack the AI Almohads; SP is unchanged.
- **Confidence reason:** MEDIUM until Q10 confirms that `allied_with` is true between co-op partners. If it is not, co-op still gets the forced attack, and the engine's co-op rule decides what happens.
- **In-game:** not yet tested
- Where: `original/campaigns/main_attila/startingbattles/startingbattle_lasnavas.lua:44-54` (if/elseif chain Almohads > Aragon > Castile > Navarre) and `Las_Navas_Setup` `:76-126` (`cm:attack(...)` at first tick).
- What: with two humans among these four (e.g. Castile and Almohads), only the Almohads human's general attacks Castile's general. That is a human-vs-human forced battle on the first tick of an MP campaign.
- Why it desyncs / breaks MP: deterministic (model `is_human()`), but it assumes one player. Forcing an MP battle with `cm:attack` during the first tick is UNVERIFIED in MP; it needs an in-game test (MP battle/autoresolve flow, plus both clients executing `cm:attack` in the same tick).
- Fix direction: in MP, skip the forced attack when 2+ of the four factions are human, or test the MP behaviour in game.

### NAV-2 LOW — `override_ui("disable_prebattle_retreat")` is per-machine UI state, not saved
- Where: `:115`, `:137`. Set on new game and cleared after the first qualifying battle. After a reload before the battle, it is not re-applied. UI-only (SAFE for sync), but it changes behaviour after a reload.

### NAV-3 LOW — first battle by any of the four factions consumes the event
- Where: `:128-148`. Any battle whose attacker is one of the four factions (even elsewhere) sets `BATTLE_LAS_NAVAS_OCCURED` and awards the bundle. Deterministic.

## Safe local-only uses
- `ComponentLClickUp` → `CampaignUI.OverrideLoadingScreenText` (`:35-41`, `:150-156`): UI-only, fires only on the clicking machine, changes no model state.

## Dependencies
- `get_closest_commander_to_position_from_faction`, `char_lookup_str` (vanilla cm helpers), `FACTION_TURN` (common).
- `startingbattles/battles/battle_lasnavas/*.lua` are battle-side scripts (battle_manager), not campaign Lua; out of scope for campaign sync.
