# Blocker 1: a synced path from player choice to game state

Status: DESIGN (2026-10-29). Phase 0 test pack built; waiting for a session.

**Features wanted back in MP (user, 2026-10-29):** Decisions, Annex Vassals, Crusades (join), Population, HRE. Buffer States, Region Trading, Occupation gifting and Change Capital stay SP-only.

**DB tables (explained to the user, 2026-10-29):** our dilemmas would be new rows in our own `mpfix_*` table fragments inside our fixes pack. 1212's tables, vanilla's, and anything on the PC stay untouched. Removing the pack removes them. Still to confirm with the user before Phase 1.

## The problem

Annex Vassals, Buffer States, Region Trading, Decisions, Occupation gifting, Pope UI/Crusades, Population UI, HRE and Change Capital all change game state straight from a button click (`ComponentLClickUp`). In MP only the clicking PC runs that handler, so the PCs diverge at once. That is why 1212 turns these features off in MP.

## What Attila offers (checked in `empire.retail.dll`, 2026-10-29)

| Channel | Present | Use |
|---|---|---|
| `UITriggerScriptEvent` / `TriggerCampaignScriptEvent` (later games' "send a click") | **No** | — |
| `trigger_dilemma`, `trigger_custom_dilemma`, `DilemmaIssuedEvent`, `DilemmaChoiceMadeEvent` | Yes | A player choice that the game itself sends to every PC (assumed; that is Q6) |
| `RecruitmentItemIssuedByPlayer`, `UnitTrained`, `UnitCreated` | Yes | React to native recruitment (a synced command) instead of the recruit click |
| `BuildingConstructionIssuedByPlayer`, `GovernorAssignedCharacterEvent` | Yes | Other native player actions, if ever useful |
| `UnitDisbanded` | No (1212's is a local custom event) | — |

A dilemma needs DB records in a pack: `dilemmas`, `cdir_events_dilemma_choice_details`, `cdir_events_dilemma_option_junctions`, `cdir_events_dilemma_payloads`, plus `.loc` text. 1212 adds its own as `mkscript_*` table fragments in `1-1212scripts.pack`, and our pack can add `mpfix_*` fragments the same way. RPFM's Attila schema is installed (`%APPDATA%/FrodoWazEre/rpfm/config/schemas/schema_att.ron`), so `packtool.py` can be taught to write DB tables and `.loc` files from text sources in the repo.

Dilemma text is static: it comes from `.loc` files, so it cannot say "Annex Croatia?" at run time. Where the target varies, we generate one dilemma per possible target at build time (e.g. one per faction, named from 1212's own faction names).

## 1212 already uses this pattern in MP

`Story_Initializer` registers the Aragon, England, France and Hungary story events in SP and MP (`original/campaigns/main_attila/story/main.lua`). Each one calls `cm:trigger_dilemma(faction, key)` at that human faction's `FactionTurnStart` on a set turn. A `DilemmaChoiceMadeEvent` listener then changes state by `context:choice()`:
- Aragon's Albigensian intervention (turn 3, can declare wars), `story_aragon.lua:38-60`;
- England's war with France (turn 2) and Magna Carta, `story_england.lua:98-122`;
- France's pursue-England and barons alliance, `story_france.lua`;
- Hungary's Golden Bull (turn 21) and Cuman refugees, `story_hungary.lua:43-63`.

So 1212 already relies on Q6 in MP, and our plan reuses its own pattern. Playing Aragon (turn 3) or England (turn 2) in a co-op campaign is a natural Q6 check with no test pack: compare both tracer logs' `DilemmaChoiceMadeEvent` lines and the state changes after them.

## Rules for every feature (from PLAYBOOK U1)

- The UI may **show** things but never **change** state.
- A choice is offered as a dilemma **issued from a model event** (usually that human's `FactionTurnStart`), never from the click handler.
- The effect is applied in `DilemmaChoiceMadeEvent`, with explicit keys stored in saved state, never UI globals (`DIPLOMACY_SELECTED_FACTION`, `REGION_SELECTED`, `LAST_CHARACTER_SELECTED`) or `cm:get_local_faction()`.
- Pending offers are saved. Per-faction data replaces 1212's single-human globals (e.g. decisions keyed by faction, DEC-1).

## Proposed route per feature

| Feature | Route | Notes |
|---|---|---|
| Decisions (found kingdom / empire, ask Pope for money, Byzantine restoration, …) | Dilemma per decision key, offered at the human's turn start when it becomes available: "Do it now / Not now" | Fixed, small set of keys. Fixes DEC-1 (per-faction decisions). MP today auto-forms kingdoms; this gives the choice back. |
| Annex Vassals | Dilemma when a vassal becomes annexable: "Begin annexing / Not now" (generated per vassal faction) | Stopping is already automatic on war. Depends on vassal tracking (VAS-1..4, done). |
| Pope: join crusade | Dilemma when a crusade is called: "Join / Decline" | Crusades also need CRUS-1..8 fixed (local faction, `pairs` RNG, timers). The crusader-unit recruitment panel needs its own decision. |
| Population | Spend manpower on `RecruitmentItemIssuedByPlayer` (native, synced) instead of the click | Disband/dequeue refunds have no native event: needs a turn-start reconciliation, or drop refunds in MP. Population also has POP-1..8. |
| HRE (votes, decrees, reforms) | Dilemmas at election / decree / reform points | Largest. Candidates vary, so generated dilemmas or at most 4 options. Last. |
| Buffer States, Region Trading, Occupation gifting | **Stay SP-only** (recommended) | Free-form multi-region choices don't fit a 4-option dilemma. Region Trading can also take another human's land without consent (RT-2). |
| Change Capital | **Stay SP-only** | Works by editing the save file with an external exe (CAP-1); impossible in MP. |

## Phases

0. **Prove the channel (Q6). Built 2026-10-29:** `src-testtrigger/campaigns/main_attila/mk1212_mp_testtrigger.lua` gives each human `mk_dilemma_story_england_war_with_france` on turn 2 (text-only / dummy-payload choices). The session steps are in the STATUS queue. Strong prior: vanilla Attila co-op uses dilemmas routinely without desyncing. What we confirm is that the script event fires on both PCs with the same choice.
1. **Tooling.** `packtool.py` writes Attila DB tables and `.loc` from repo text files using RPFM's schema. Tests: round-trip 1212's own `mkscript_dilemmas` tables byte for byte.
2. **Lua library.** A small `mp_choice` module:
   - offer a dilemma to a faction from a model event;
   - remember the pending offer with its explicit keys (saved);
   - dispatch the `DilemmaChoiceMadeEvent` to a handler;
   - plus harness support (mock dilemma issue/choice).
3. **Features, one at a time**, each through the usual workflow (note, red test, fix, review, commit, enable in MP): Decisions → Annex Vassals → Pope crusade join → Population → HRE.

Phase 0 decides whether the dilemma route works at all. Phases 1–2 can be built before it, but nothing gets enabled in MP until Q6 is confirmed.
