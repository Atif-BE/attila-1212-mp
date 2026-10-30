# The Dawnless Days (TDD) v1.1.0: what it teaches us about MP

TDD is a large Attila overhaul (LOTR) said to handle MP campaigns well. Its six packs are in `source-packs/external/`; the scripts (all in pack 1) are extracted, read-only and git-ignored, at `reference/tdd/`. **TDD has no licence or permission text**, so it is treated as all rights reserved: we study its techniques and describe them in our own words, and copy no code.

Detailed notes, one per part (2026-10-30, four separate analysers):
- `core_and_framework.md`: its `lib_campaign_manager.lua` (vanilla apart from a battle-strength cache), start scripts, utilities, frontend scripts.
- `ui_mechanics.md`: player-driven mechanics (gift/request region, plunder, liberation, Nenya, beacons, scouts).
- `story_and_factions.md`: story mechanics, faction and event scripts (kills, spawns, leader changes).
- `packs_and_data.md`: packs 2-6 (art only) and pack 1's data (DB, start position, dilemmas).

**Caveat:** nothing in TDD shows its MP techniques were tested on two PCs. Each idea below is a lead for our own test, not a proven fix.

## Findings for our open problems

### POPE-6 / Q11: script kills in MP
- **Every TDD kill passes `true` as the third argument of `cm:kill_character`**: `(lookup, true, true)`, or `(lookup, false, true)` for a faction leader (`story_and_factions.md`). Every 1212 kill passes `false` there: the Pope (`original/.../mechanics/pope/mechanics_pope.lua:235`, `false, false`), crusades (`mechanics_pope_crusades.lua:1006`), the pretender stopgap (`pretender_crash_stopgap.lua:76`). Vanilla Attila's libs never call it. In Rome II / Warhammer the third argument means "go through the command queue"; the engine has a `CCQ_SCRIPTING_KILL_CHARACTER` command next to `CREATE_FORCE`, and TDD comments its matching `create_force` argument as "go through the command queue". **Lead (MEDIUM):** our MP kill landed on one PC only because it skipped the synced command queue. Unverified in game.
- **TDD never reads `faction_leader()` straight after a kill.** It gives a new leader's traits from the `CharacterBecomesFactionLeader` event's own character (Gundabad fame, Return of the King). That is POPE-6 fix option 2's second half.
- **Follow-up after a spawn** runs in the `create_force` callback (after the synced force-created event), or at a named faction's turn end, never straight after the call.
- To take a leader out without a succession, TDD makes the character immortal, "kills" it (it only wounds), and hides it.

### Blocker 1: a click changing synced state
- **TDD has no general fix either.** Its own comment (`trade_region/gift_region.lua:355-359`) says a click-driven `cm:trigger_event` never reaches the other player; gifting in co-op is allowed only with a "may cause desync" warning. A second big mod hit the same wall.
- What it does instead:
  - **Plunder:** the cost is charged on model events (`BuildingCompleted`, `ResearchCompleted`), not on the click; the UI only displays. The same idea as our "make it automatic" route.
  - **Beacons:** a dilemma issued from a model event, the choice applied in `DilemmaChoiceMadeEvent`. This is our current route (KPOL-2).
  - **Nenya:** a dilemma issued **straight from the click**, the choice applied in `DilemmaChoiceMadeEvent`. If a click-issued dilemma's choice reaches both PCs, Blocker 1 gets a far better route (any panel button could open a synced choice). Untested by TDD in MP and by us.
- Its pooled-resource framework changes state only from model events and builds UI only on the owner's PC.

### MP detection and gating
- `cm:is_multiplayer()`, with separate SP and MP start lists (`tdd_start.lua:10-101`). Off in MP: debug, settlement lore, tales of the east, rival bonus, liberation.
- `cm:model():campaign_type()` tells co-op from head-to-head (TDD's reading: 0 SP, 2 head-to-head, 4 co-op). The function is in the engine; the values are unconfirmed.

### VICT-1: no MP objectives
TDD's start position still has vanilla's `att_victory_mp_coop` / `att_victory_mp_versus` missions; 1212's lacks them. Supports the start-position fix options in `notes/victory_objectives.md`.

## TDD's own MP risks (what not to copy)
- State driven by `DillemaOrIncidentStarted` (local to one PC, our 2026-10-29 finding), by `IncidentOccuredEvent` / `DilemmaIssuedEvent` (untested), by difficulty (per player, Q2), or by real-time callbacks; unsaved turn-end callbacks; the click-driven gift region drawing model RNG on one PC.
- A likely desync in Kingship of Rhovanion: a UI call that throws on the other PC comes before a unit grant in the same listener (MEDIUM, not run).

## Ideas for us, ranked
1. **Q11 probe with a queued kill** (`kill_character(..., true)`) and the trait given in `CharacterBecomesFactionLeader`. If both PCs agree, POPE-6 can come back in MP with a two-line change, and every other script kill gets the same rule.
2. **Probe a click-issued dilemma** (Nenya's pattern) on 2 PCs: does the dilemma show and does its `DilemmaChoiceMadeEvent` reach both PCs? Could unlock Blocker 1 for every disabled panel.
3. Tracer: log `campaign_type()` in the header, and `IncidentOccuredEvent` / `DilemmaIssuedEvent` per machine.
4. Use Plunder's "charge on completion" as the template when re-enabling mechanics with costs.
5. Grey out dilemma choices a player can't afford (local UI only; the handler still checks).
