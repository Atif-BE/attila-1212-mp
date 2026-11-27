# Desync playbook

How we classify, fix and verify MP issues. `STATUS.md` says *what* is broken. This file says *how* to resolve each kind of problem and *when it counts as done*.

## Tracking

Every fix or feature has an entry in `component.toml` at the repo root, created when work starts (status `dev`) and moved to `testing` or `shipped` only with the evidence this playbook asks for. `shipped` means a two-PC MP session, not the one-PC rig. The hub repo `../attila-1212-integration` checks the entries against TWASE and any other contributor (`python ../attila-1212-integration/tools/hub.py --live check`). Its `AGENTS.md` has the rules.

## The one rule

In an MP campaign every machine runs the same Lua against its own copy of the game model. The model stays in sync only if **every machine issues the same state-changing commands, with the same arguments, in the same order, at the same point in the model's timeline**. Every desync is a break of that rule. Each one comes from one of four places:

- **A different input.** Each machine reads something only it has: its local faction, its UI selection, a registry value, a file, its clock.
- **A different trigger.** The code runs on one machine but not the others: a UI event, or a real-time timer.
- **A different order.** `pairs()`, timer interleaving, or listener order.
- **A different number of synced RNG draws.** The model RNG is shared, so one extra draw on one machine shifts every later roll.

## Model events vs. local events

| Fires on every machine, in step (**model events**) | Fires on one machine, or on each machine's own clock (**local**) |
|---|---|
| `FactionTurnStart/End`, `RegionTurnStart`, `CharacterTurnStart`, `CharacterCompletedBattle`, `PendingBattle`, `BattleCompleted` *(Q7)*, `SettlementOccupied`, `CharacterBecomesFactionLeader`, `FactionReligionConverted`, `DilemmaChoiceMadeEvent` *(confirmed in MP 2026-10-29)*, `MissionSucceeded/Failed`, … *(`IncidentOccuredEvent` and `DilemmaIssuedEvent` are unverified, Q12: TDD drives state from them, the tracer logs both from v9)* | `DillemaOrIncidentStarted` *(confirmed local in MP 2026-10-29: fires only on the PC that shows the dilemma)*, `ComponentLClickUp`, `ComponentMouseOn`, `PanelOpenedCampaign/Closed`, `ShortcutTriggered`, `CharacterSelected`, `SettlementSelected`, `TimeTrigger`, `cm:callback` *(Q1: unconfirmed until tested in game)* |

State changes may only happen inside model events. Local events may only touch UI, or read and display state.

**Exception: the first tick.** Initializers run on every machine at the first tick, and are deterministic as long as they only read model state and saved values.

## Issue classes

Each class lists its symptom, why it desyncs, the fix to use, how to test it, and the usual mistakes.

---

### R1. Unsynced RNG (`math.random`, `math.randomseed`, `os.time` seeds)

- **Looks like:** `math.random(...)` feeding a `cm:` call, a saved value or a branch. Known cases: MONG-1, TIM-1, greek fire.
- **Why:** each Lua state has its own `math.random` generator.
- **Fix:** replace it with `cm:random_number(max, min)`, which is built on the synced `cm:model():random_percent`, or call `random_percent` directly. Mind the argument order: `cm:random_number(max, min)` is *max first*, unlike `math.random(min, max)`. Swapped or negative ranges need care (e.g. `y2, y1`).
- **Test:** the mock `math.random` returns different streams per run. The determinism test runs each scenario under two different `math.random` seeds and asserts that the state logs are identical. A remaining `math.random` call fails it.
- **Mistakes:** replacing it with `cm:random_number` inside a local-only path (that becomes R2). Changing how many draws happen in SP (an accepted SP behaviour change, which must be noted).

### R2. Different number or order of synced RNG draws

- **Looks like:** `cm:random_number` / `random_percent` inside:
  - a UI handler (HREV `hre_events.lua:277`),
  - a `TimeTrigger` / `cm:callback`,
  - a `get_local_faction()` branch,
  - a `pairs()` loop (CRUS-4, NICK).

  Also a draw that depends on unsynced state.
- **Why:** the RNG is shared, so its sequence must be consumed identically everywhere. One extra draw on one machine shifts every later roll for the rest of the game.
- **Fix:** move the draw into the model event that causes it. Make the number of draws independent of local state. Sort keys before looping (see O1).
- **Test:** the mock model RNG is a shared deterministic stream that **records every draw**. The determinism test asserts identical state logs *and* an identical draw count and sequence across runs that vary the local faction and table order.
- **Mistakes:** "it's only UI, so it's harmless". A draw is never harmless.

### L1. Local faction, or "the player", deciding state

- **Looks like:** `cm:get_local_faction()`, `is_local`, `local_faction` used to pick a target, a key, a branch, an `end_turn`, or a mission/dilemma recipient. Known cases: HRE electors, crusade missions, decisions, Ironman. It is fine inside UI code.
- **Why:** the local faction is different on every machine.
- **Fix:** derive the faction from the event context (`context:faction()`, `context:character():faction()`), or loop over all human factions from the model (`faction:is_human()` is model state and safe). If a feature is really per-player, run it for *each* human.
- **Test:** run the scenario once per possible local faction (host A / client B / client C) and assert identical logs.
- **Mistakes:** replacing it with `HUMAN_FACTIONS[1]` (that becomes M1).

### U1. UI clicks changing state (blocker 1)

- **Looks like:** `cm:` state calls reachable from `ComponentLClickUp` and similar events, directly or through a timer. Known cases: Annex, Buffer, Region Trading, Decisions, Occupation, HRE, Population UI, Pope UI, Change Capital.
- **Why:** only the clicking machine runs the handler.
- **Attila has no general way to sync a click.** We checked `empire.retail.dll`: no `UITriggerScriptEvent` or `TriggerCampaignScriptEvent` exists. The only synced player-choice channel is **dilemmas**: `trigger_custom_dilemma` / `trigger_dilemma`, and `DilemmaChoiceMadeEvent`, which is a model event. Missions and the game's own diplomacy and recruitment actions are also synced. The 1212 chat hack (`mk1212_networking.lua`) was an attempt at this and was never finished.
- **A simulated click on a native button does sync (2026-10-31, 2 instances, 1 PC):** `SimulateClick` on a unit card recruits on every PC, with `RecruitmentItemIssuedByPlayer` on both. That event carries no data, so this is not yet a usable channel. `BuildingConstructionIssuedByPlayer` names a region on both PCs when built by hand. In SP only, a scripted click can raise it and cancel it, but only while the player's own hover holds the popup open (`notes/BLOCKER1.md`).
- **A queued script command sent by the host reaches every PC (2026-11-03, Q14, 2 instances, 1 PC):** `cm:create_force(..., true, ...)` called on the host alone gave `ScriptedForceCreated` on both PCs, with the call's id in `context.string`. The same call from a client ran on no PC. The host's send also worked at the client's turn. This is a script-only channel from the host, at any turn (`notes/BLOCKER1.md`).
- **Fix, in order of preference:**
  1. **Make it automatic.** Remove the player choice and decide it in a model event. This is how kingdoms already work in MP.
  2. **Offer the choice as a dilemma**, issued from a model event (e.g. `FactionTurnStart` for that human), and apply the effect in the `DilemmaChoiceMadeEvent` handler. The UI may *show* information, but must not *act*. Requires the dilemma DB records, and up to 4 choices per dilemma.
  3. **Use a native game action** that is already synced (diplomacy, recruitment) and react to the model event it causes.
  4. **Keep the feature SP-only.** This is a valid decision; record it in `STATUS.md`.
- **Test:** the scenario log must contain no state change caused by a UI event. The mock tags each log entry with the event that caused it, and the test asserts that UI-caused entries are empty. The dilemma path is tested by firing the model events.
- **Mistakes:**
  - Issuing `trigger_dilemma` *from the click handler*. That is still a command from one machine only.
  - Assuming `DilemmaChoiceMadeEvent` is synced without the in-game check (Q6).
- **Confirmed (MP session 2026-10-29):** a human's dilemma choice fires `DilemmaChoiceMadeEvent` on every machine with the same choice index (Q6; a non-zero index across machines is still to be seen once). Act on the choice there, never on `DillemaOrIncidentStarted`, which is local.
- **Also from TDD** (`notes/external/tdd/ui_mechanics.md`):
  - *Charge on completion:* where a cost is paid for a native player action (build, research), take it in the completion event (`BuildingCompleted`, `ResearchCompleted`), never in the click. TDD's Plunder does this in MP. Both events are **unverified** as model events in MP (not in the events table; TDD's use is no proof): confirm with the tracer before relying on them.
  - *The UI may preview, the handler decides:* greying out a dilemma choice the player can't afford is fine as a local UI touch; the `DilemmaChoiceMadeEvent` handler still re-checks the cost from model state.
  - *A dilemma issued straight from a click* (TDD's Nenya) is unproven; test-campaign turn 13 checks it. Until then, issue dilemmas from a model event.
  - TDD's comment confirms that `cm:trigger_event` from a click never reaches the other player, and its click-driven region gifting carries a "may cause desync" warning: a second big mod hit the same wall.

### T1. Real-time timers deciding state

- **Looks like:** `cm:add_time_trigger` / `TimeTrigger`, or `cm:callback(fn, seconds)`, where `fn` changes state. Often combined with "stash in a global, act later". Known cases: VAS, PFAV-2, `Transfer_Region_To_Faction`, the HRE Frankfurt transfer, Buffer States.
- **Why:** these are probably driven by each machine's clock (Q1). Even if every machine fires eventually, the command lands at a different point in the model's command stream. Stashed globals can also be overwritten in between.
- **Fix:** do the work directly in the model event. If the engine really needs a delay (e.g. an action not allowed in the middle of an event), defer to the *next model event* (e.g. the next `FactionTurnStart`, or a queue drained by a model event) and pass explicit keys, not stashed globals.
- **Test:** the mock timer queue is drained in different interleavings between model events across runs, and the logs must match. A state change inside a timer callback is flagged.
- **Mistakes:** shortening the delay to 0. It is still a timer.

### C1. Per-machine configuration and environment

- **Looks like:**
  - `ScriptedValueRegistry` / `svr:LoadBool` (LUCK-1, IRON, CHAL),
  - `dev.settings`, `io.open`, `fileExists`, `os.date`, `os.time`,
  - `os.execute`, external exes (SLOT-1, CAP).
- **Why:** each PC has its own registry, files and clock.
- **Fix:**
  - If `cm:is_multiplayer()`, force these features off, or use a fixed MP default.
  - Never let file or registry contents reach state.
  - Block the external exes in MP.
  - Logging to a file is fine, as long as nothing reads it back into logic.
- **Test:** the mock `svr` and `io` return different values per run, and the logs must match.

### O1. Iteration order

- **Looks like:** `for k, v in pairs(t)` where the loop body changes state, draws RNG, breaks early, or picks "the first/best" with ties. Also `next()`.
- **Why:** `pairs` order depends on how the table was built and on the hashing of table addresses. It is often the same across machines, but nothing guarantees it, and it can differ after a save/load.
- **Fix:** iterate over sorted keys (`table.sort` on string/number keys), or over an array with `ipairs`. Break ties explicitly (e.g. by key).
- **Test:** the mock can rebuild tables in reversed insertion order between runs, and the logs must match.
- **Mistakes:** "it's fine because Lua is deterministic". Not across a save/load or between different table constructions.

### S1. Save/load and persisted state

- **Looks like:**
  - Lua globals that affect later decisions but are not saved.
  - The array `SaveTable` used for keyed tables (SACKED_SETTLEMENTS).
  - Floats saved with `tostring`.
  - Save callbacks registered conditionally.
  - Systems that crash when enabled on an existing save.
- **Why:** a reloaded or rejoined machine rebuilds a different Lua state from the one that stayed running. This shows up in MP after any drop/rejoin.
- **Fix:**
  - Save everything that affects a future decision.
  - Save integers, or scaled integers, rather than floats.
  - Use one deterministic serialisation (sorted keys).
  - Register save/load callbacks unconditionally.
  - Make loaders tolerate missing keys, which keeps old saves working.
- **Test:** for each scenario, run *continuous* versus *save at turn N → fresh Lua state → load → continue*, and assert identical logs. Old-save fixtures load without error.

### M1. Single-human or two-human assumptions

- **Looks like:**
  - `HUMAN_FACTIONS[1]` / `[2]`.
  - Logic that runs "at the human's turn start" (so N times per round with N humans).
  - Global flags shared by all factions (post-battle flags).
  - Decisions stored once per key, not per faction.
  - `FACTION_TURN` used as the acting faction.
- **Why:** often deterministic, so not a desync, but wrong with 2+ humans: double rolls, the wrong recipient, one player's choice overwriting another's.
- **Fix:** loop over all humans from the model, key state per faction, and run per-round logic once per round (e.g. on the first faction's turn start, or a round-start event).
- **Test:** scenarios with 1, 2 and 3 human factions, asserting expected per-faction results. Determinism must also hold.

### E1. Errors and silent listener loss

- **Looks like:**
  - Nil globals and typos (`faction_name`, `BYZ_ANATOLA`, `toupper`).
  - Calls to undefined functions.
  - Callbacks that error part-way through.
- **Why:** listener callbacks run without `pcall` (EH-1), so an error stops later listeners for that event. If the error happens on only one machine (because of a local input), the machines diverge. Even a deterministic error silently disables features.
- **Fix:** fix the actual bug. Do *not* wrap callbacks in a blanket `pcall` that hides errors. A `pcall` with logging is acceptable as a separate decision.
- **Test:** the scenario runs without errors, with the mocks failing loudly on unknown API calls.

### H1. Hidden coupling to disabled systems

- **Looks like:** checks on globals from SP-only systems (`if POPULATION_REGIONS_POPULATIONS then`, `mkHRE.factions`), shared tokens between systems, and listener name collisions.
- **Fix:** add an explicit "is system X active" flag, set by the system's initializer, and give listeners unique names.
- **Test:** run scenarios with the coupled system on and off.

---

### K1. Script kills, spawns and leader changes
- **Looks like:** a script kills a character (often a faction leader) and then acts on the result straight away: reads `faction_leader()` again, gives the new leader a trait, hides him. In MP the kill took effect at once on the client but not on the host at a client's turn (POPE-6, sessions 2026-10-29/30), and on the host only at an AI turn, where it never reached the client (Q11 turn 9, 2026-10-30). So the follow-up hit different characters, and an AI turn is not a safe moment for a kill.
- **What TDD does** (`notes/external/tdd/README.md`; not proven in MP by TDD):
  - every kill passes `true` as `kill_character`'s **third argument**, most likely "through the command queue" (the engine has `CCQ_SCRIPTING_KILL_CHARACTER`; 1212 always passes `false`);
  - a new leader's traits are given from the **`CharacterBecomesFactionLeader` event's own character**, never from a `faction_leader()` read after the kill;
  - work that depends on a spawned army runs in the **`create_force` callback** (1212 already does this) or at a later turn event.
- **Fix (rule from now on):** no follow-up reads after a kill in the same handler; act on the leader event's character. That alone does not fix a kill that lands on one PC only. In MP use `kill_character(lookup, x, true)`, at a human turn start: the queued kill reached both PCs at a client's and at the host's turn start (Q11, 2026-10-30, once each), and the leader changes later in that turn, not straight after the call. A queued kill at a human's turn end and at an AI turn start also stayed in sync (test-trigger turns 7 and 9, 2026-10-31), but only on 2 instances, 1 PC, and they landed late, so no kill there until two real PCs confirm them. At load it is not probed: nothing needs it.
- **Test:** the mock records the kill's arguments; assert the third argument and that the trait comes from the event's character (`tests/mechanics/pope/mechanics_pope_test.lua`).
- **Findings:** POPE-6 (queued, trait from the event), STOP-1 (queued, human turn starts only), CRUS-9 (defence armies: queued, at the next human turn start in MP). Latent until their scripts run in MP: the conclave's kill of an elected priest (`mechanics_pope_college.lua:2768`, SP-only until S-014; the rest of the College runs in MP since S-012) and HIST-4 (Hülegü's spawn, disabled).

---

## Fix recipe (every finding)

1. **Classify** the finding with one or more class IDs above, and add the class tag to its note entry.
2. **Write the failing test first.** Use the scenario that triggers the code path, plus the perturbation for its class:

   | Class | Perturbation |
   |---|---|
   | R1 | `math.random` seed |
   | R2 / L1 | local faction |
   | O1 | table order |
   | T1 | timer interleaving |
   | C1 | registry and file values |
   | S1 | reload |
   | M1 | human count |

   Run it and confirm it fails *for that reason*.
3. **Make the smallest fix** in `src/`, matching the original style.
4. **Run the SP regression check.** The same scenario in SP mode behaves as in `original/`, or the difference is written down in the note with the reason.
5. **Run the full suite.**
6. **Get a review**, as `CLAUDE.md` describes.
7. **Commit.**
8. **Record it.** In the same commit, update the finding in its note file and its row in `STATUS.md` (see "Recording a fix" below).

## Recording a fix

Every resolved finding gets a status block directly under its heading in the note file:

```
- **Status:** FIXED (YYYY-MM-DD) | Confidence: HIGH | MEDIUM | LOW   (the block is written in the fix commit itself; `git log -- <note>` finds it)
- **Fix:** one or two lines on what changed (file:line in src/).
- **Proof:** the test(s) that cover it, e.g. `tests/mongols/mongol_invasion_test.lua`, with "spawn coords identical under different math.random seeds".
- **Confidence reason:** why that level, and what (if anything) would raise it.
- **In-game:** not yet tested | <date>, 1 or 2 environments, what was observed.
```

Then update the matching row in `STATUS.md` (live table or per-area table): change the status, link the note, and move the item out of "Live in MP today" once it is FIXED.

Confidence levels:
- **HIGH:**
  - the cause is fully understood;
  - the fix removes the cause, not just the symptom;
  - the test exercises the real code path under the right perturbation;
  - the fix doesn't rest on an unconfirmed engine assumption.
- **MEDIUM:** the fix is sound, but it relies on a working assumption about engine behaviour (Q1–Q6), or the test only covers part of the path (e.g. a mock stands in for engine behaviour we haven't confirmed).
- **LOW:** a best-effort mitigation. The cause is only partly understood, or the fix only narrows the window (e.g. it reduces a timing dependency without removing it).

When an in-game session later confirms or contradicts a fix, update the **In-game** line and adjust the confidence.

## Definition of done

In-game MP testing happens occasionally, in batches. **It is never a blocker** for marking something FIXED, MP-READY or ENABLED. It raises confidence, and it can reopen an item if it shows a problem.

**A finding is FIXED when:**
- a test exists that failed before the change and passes after, using the perturbation for its class;
- the SP regression test passes, or the SP change is documented;
- the review is clean;
- it is committed, with the note and `STATUS.md` updated as described in "Recording a fix" above.

**A finding is VERIFIED when** it is FIXED *and* a later in-game session exercised it without problems. This is logged on the finding's **In-game** line.

**A script is MP-READY when:**
- all its CRITICAL and HIGH findings are FIXED, and its MEDIUM ones are FIXED or accepted with a written reason;
- its determinism test covers *all* of its listeners under every perturbation that applies to it;
- the save/reload test passes;
- the 2-human scenario passes.

**A disabled script is ENABLED when** it is MP-READY, the MP gate is removed in `src/`, and that change has passed the workflow (tests, review, commit). It goes on the list for the next in-game session in `STATUS.md`. If that session finds a desync, the script is reopened, and the finding gets a new test that reproduces it.

## Working assumptions for open questions

The in-game questions are minor and don't block work. Until a session answers them, fixes assume the **safer** answer, and the finding's confidence notes the dependency:

| Q | Working assumption | Effect on fixes |
|---|---|---|
| Q1 timers | Local, real-time, and not in step | Never change state from timers. Fixes remove them, which is correct either way. |
| Q2 `difficulty_level()` | May differ per machine | Don't let it drive state in MP: use Normal. Once Q2 shows it is one shared, host-chosen value, read it directly (user wants host's difficulty to drive MP scaling). There is no way to send the host's value to other machines if it is per-player. |
| Q3 `show_message_event` to local faction | UI only (no model effect) | Leave these alone. Revisit only if a session shows otherwise. |
| Q4 Las Navas first-tick attack | Deterministic | No change unless a session shows a problem. |
| Q5 name overrides / rejoin initializer | Not saved / may rerun | Re-apply names from saved Lua state at load. Make initializers safe to run twice. |
| Q6 dilemma choice | Synced (standard engine command path) | The dilemma route for U1 is allowed. Those fixes are MEDIUM confidence until confirmed. |
| Q9 liberation alliance timing | Not yet set when the event fires | Resolve liberation checks at the next turn boundary, not inside the event (VAS-1). |
| Q7 battle events | `PendingBattle` / `BattleCompleted` fire in step on every machine | Script work in battle events is treated as model-side. Fixes that depend on it name Q7 in their confidence reason. |

## What usually goes wrong

1. **Treating "it's only UI" as safe.** It isn't, once it draws RNG, writes a global that state code later reads, or calls a `cm:` command.
2. **Fixing the symptom.** `math.random` gets replaced but the draw stays in a local path. A timer gets shortened rather than removed.
3. **Testing on one machine only.** That cannot show a desync. Only the determinism test (or two environments) can.
4. **Forgetting reloads.** The same machine after a reload is effectively another machine.
5. **Changing SP behaviour by accident.** Always run the SP regression check.
6. **Breaking old saves.** Renamed or removed save keys need a fallback on load.

## Harness capabilities needed (build them as each class is first tackled)

| Capability | Classes |
|---|---|
| Fresh mock world per run, with the scenario's game scripts loaded through a `load_script(path, env)` helper (see review N1) | all |
| Ordered state-change log, each entry tagged with the event that caused it | all, U1 |
| Shared recorded model RNG; switchable `math.random` stream | R1, R2 |
| Configurable local faction and human list | L1, M1 |
| Timer queue with controllable interleaving | T1 |
| Fake `svr`, `io` and `os` | C1 |
| Table-order perturbation | O1 |
| Save → fresh state → load cycle | S1 |
| `eq_log` helper that reports the first differing entry | all |

## MP desync tracer (optional test pack)

`src-tracer/campaigns/main_attila/mk1212_mp_tracer.lua`, started from the fixes pack's `scripting.lua` hook when its pack is installed. It is read-only and logs, per machine, to `MK1212_mptrace_<local faction>_<time>.log` in the Attila folder. The line format is in the file header.

- **Diffing two machines' logs:** drop `H`, `MOD`, `L`, `A` and `ERR` lines (`A` lines are probes and test notes), the `C add_time_trigger`/`remove_time_trigger` lines (1212's nickname UI starts timers from clicks, so their number differs per PC), and the `SERR` "Tried to load faction script" line (it names each PC's own faction). Before v7, also drop `E DillemaOrIncidentStarted` (it is local). Keep other `SERR` lines (a game script called `script_error`; they never worked up to v10, TRC-1): one that appears on one machine only is a desync lead. The first differing `E`, `C`, `R`, `X` or `D` line is where the machines diverged, and a `D` line says what differs.
  - Any `M` line (`math.random`) in an MP log is a lead in its own right (R1).
  - A `world_after_load` snapshot marks the first turn after a reload or rejoin. Compare from the next turn.
- **Blind spots:**
  - Direct `cm:model():random_percent` draws aren't traced. They show up only through later diverging lines.
  - The fingerprint covers treasury, region and character counts, the faction leader, armies (position and size) and region owners. `D` lines add diplomacy, characters, each unit's strength, governors and public order. Effect bundles and buildings are still not covered.
- **Timing caveat (T1):** the tracer adds CPU work at faction turn start on the machine running it, which shifts that machine's real-time timers relative to the model. A desync that only shows up with the tracer is a lead on a T1 timer race, not a tracer bug.
- **Crash watch (v7):** after a test-pack `A` note, every line is written at once until the next round's first turn start, so a crash right after a forced scenario, or later in that round, keeps its lines. Otherwise lines are written every 500, and a crash loses the last ones.
- **Engine facts confirmed in MP (2026-10-29, co-op, 2 PCs, tracer v6):** `DilemmaChoiceMadeEvent` is shared and `DillemaOrIncidentStarted` is local (see the events table); co-op partners are `allied_with` each other (Q10); AI battles fire in the same order on both PCs. A test-trigger `kill_character` of an AI faction leader at a human's turn start fired `CharacterBecomesFactionLeader` at once on the client but not on the host, and the host crashed soon after (Q11, POPE-6).
- **Tracer v9 (2026-10-30):** header `campaign_type` (TDD reads 0 SP, 2 head-to-head, 4 co-op; unconfirmed); `IncidentOccuredEvent` and `DilemmaIssuedEvent` logged as `E` lines (Q12: if one shows on one PC only, it is local).
- **Tracer v10 (2026-10-31):** `set_region_abandoned` logged as a `C` line (STOP-1).
- **Tracer v11 (2026-10-31):** each faction's leader in the `S` lines and the hash (`l=`); `character_faction=` on every event with a character, so `CharacterBecomesFactionLeader` names its faction. **`D` lines:** at each faction's turn end, one line per faction, character, force or region that changed since it was last logged, `gone` once it no longer exists. Identical machines log identical lines, so the first `D` line that differs names what split and its field; the turn it first appears is the turn it changed. The first turn end logs everything. A wrong guess at an accessor shows as `?` in that field, and an error costs that entity, or that faction's characters and forces if it comes before they are read (an `ERR` line, and a false `gone` for what was skipped). Size, from the 2026-10-31 logs (184 factions, 84 alive, 655 characters, 307 forces, 3,173 units, 186 regions, 85 turn ends per round): about 7,000 relation calls and 15,000 field reads per turn end, some 2 million engine calls per round. Not measured in game, so the timing caveat above applies more than before; if a timer-related desync comes or goes with v11, suspect this.
- **Tracer v14 (2026-11-04, Population slice D):** a region's `D` line ends with `pop=<total>|mp=<total>` (its five classes summed from `POPULATION_REGIONS_POPULATIONS` and `POPULATION_REGIONS_MANPOWER`) once Population tracks the region, and `?` if an entry can't be summed. A population split between PCs then shows as the first differing `D region:` line, before any bundle it causes. Regions with growth change every round, so expect about one line per region per round.
- **TRC-1 (tracer):** see below.
- **Engine facts confirmed in MP (2026-10-30, co-op, 2 PCs, tracer v7):** `difficulty_level()` is per player (Q2). `kill_character` made by a script at the client's turn start took effect at once on the client but had not taken effect on the host when the next line read the faction leader (POPE-6, Q11). A non-zero `DilemmaChoiceMadeEvent` index is the same on both PCs (Q6). `force_make_vassal` made at the client's turn start reached both PCs; `FactionSubjugatesOtherFaction` followed later in that turn, at the same point on both. So the client-turn problem is specific to `kill_character`, not every script command. 1212's own `cm:trigger_event` events can return nil from context accessors (tracer v8 handles it).
- **Engine facts confirmed in MP (2026-10-30 evening, co-op, 2 PCs, tracer v9):** a script `kill_character` at an AI faction's turn start took effect on the host only and never reached the client, 3 runs out of 3, and the game reported a desync soon after (POPE-6, Q11). `spawn_character_into_family_tree` at the same moment reached both PCs with the same cqi. A reload from a save after both human turns replays that AI turn on both PCs. A desync popup can appear at different points on each PC. `desync_report.txt` (`%APPDATA%\The Creative Assembly\Attila\logs\`) gives the tick and the player names only, and is overwritten by each new desync.
- **Engine facts confirmed in MP (2026-10-30 late evening, co-op, 2 PCs, tracer v9, turns 9-19 identical line for line):** `kill_character(..., true)` at a human's turn start reached both PCs, client's and host's turn alike: `faction_leader()` read straight after still gives the old leader, and `CharacterBecomesFactionLeader` comes later in that turn at the same point on both PCs. `DilemmaIssuedEvent` is shared. The tracer writes at every faction turn end, so a log that stops after a faction's `X end` lost at most the next faction's turn.
- **Engine facts confirmed in game (2026-10-29, SP new campaign, tracer v3):**
  - The player's first `FactionTurnStart` fires *before* first-tick callbacks, so header lines come after the first turn-1 snapshot.
  - `cm:is_new_game()` already returns true at that first `FactionTurnStart`.
  - Lua numbers appear to be single precision, so keep integer arithmetic below 2^24.
- **Session routine:** both players always run the tracer.
  1. Each machine writes `MK1212_mptrace_<faction>_<date>.log`, with a new file per campaign start or load, into the `MK1212_mptrace\` subfolder of its Attila install folder. Each player creates that folder once; if it's missing, the log goes into the install folder itself.
  2. After a session, the friend sends their log file(s).
  3. The user puts them in `sessions/<date>/friend/` (git-ignored).
  4. The host's logs are read directly from `D:\SteamLibrary\steamapps\common\Total War Attila\MK1212_mptrace\`.
- **Privacy:** `MOD` lines copy `used_mods.txt`, which can contain local folder paths. Check logs before sharing them publicly.

### TRC-1 HIGH: the `SERR` line never worked, so a clean error count proved nothing
- **Status:** FIX CANDIDATE (2026-10-31), cause unknown | Confidence: LOW
- **Proven:** scripts called `script_error` and no log has a `SERR` line. 1212's packs hold faction scripts for 3 factions only, so `load_faction_script` (`src/campaigns/main_attila/scripting.lua:100`) called it at every campaign start for any other faction, after the tracer loaded, and MPC-2's 7 answers with no pending offer called it too. The wrap in v6-v10 returned silently when it found nothing to wrap. No log could show which case applied.
- **Not known: why.** Candidates: (a) `_G` is not the table the scripts' globals live in, so `rawget(_G, "script_error")` found nothing. In stock Lua 5.1 a `require`d chunk shares `_G`, and `scripting.lua` passes `_G.script_env` between chunks, so this needs the engine to differ from stock. (b) `script_error` was nil when the tracer loaded. `Campaign_Script_Header` loads `Lib_Common` before `cm` exists, so this looks unlikely. (c) Something replaced it after the wrap; nothing in 1212's or vanilla's scripts was found doing so. (d) Something not thought of.
- **Fix:** `wrap_script_error` (`src-tracer/campaigns/main_attila/mk1212_mp_tracer.lua`) wraps the plain global and `_G`'s entry, without wrapping twice, and checks again at UI-created (before `load_faction_script`), first tick and each round, writing `A script_error_rewrapped <moment>`. Header: `load_script_error`, `load_script_error_in_G` (what load found), `cm_in_G`, `env_is_G`, `script_error_wrapped`.
- **Proof:** `tests/tracer_test.lua`, TRC-1 tests, one per candidate. They show the wrap copes with each case, not that any of them is what happened in game: all globals are one Lua table there unless a test splits them.
- **Confidence reason:** LOW, because the cause is unknown. The next log says whether it worked: a `SERR` "Tried to load faction script ..." on each PC. `script_error_wrapped true` alone proves little: only the `SERR` line does. If `SERR` is still missing, (d) is the live case, and "no `SERR`" still proves nothing.
- **In-game:** not yet tested. Reading the next log: both `load_script_error*` lines `nil` is (b); one `function` and the other `nil` or `unknown` is (a), the scripts and `_G` being separate tables; a `rewrapped` line at `ui_created` or later is (b) or (c).

## In-game questions (extends `STATUS.md` Q1–Q5)

- **Q6:** does a human player's dilemma choice fire `DilemmaChoiceMadeEvent` on every machine, with the same choice index? This decides whether the dilemma route for U1 works. Test: trigger a custom dilemma for the client's faction at its turn start, choose option 2, and log the event on both machines.
