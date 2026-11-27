# mechanics/hre/mechanics_hre_factions.lua
**MP status:** DISABLED — `mkHRE:Add_Faction_Listeners()` is only reached through `Add_HRE_Listeners()` (`mechanics/hre/mechanics_hre.lua:28`), which is SP-only (`mechanics/main.lua:28-34`). Top-level defaults (`:17-33`) and save/load callbacks (`:1097-1126`) run in MP.
**Purpose:** Tracks HRE membership and each member's state (loyal, neutral, and so on), the emperor and the pretender, Imperial Authority, Frankfurt, and liberation. It also replaces the emperor and assigns pretenders.

## Findings

### HREF-1 MEDIUM — MP-active areas read `mkHRE` globals that stay frozen at their defaults in MP
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (every reader runs on saved, synced `mkHRE`)
- **Fix:** HRE is on in MP, so readers see live values and members stop forming kingdoms, as in SP. The MP dilemma paths sit behind the same gates. Known gap: a queued kingdom or Rome dilemma answered after its faction became emperor is not re-checked; see slice C of `MP_PLAN.md`.
- **Proof:** `tests/mechanics/dfn_panel_mp_test.lua`, the `tests/kingdoms/` tests. In-game: not yet.
- Where: defaults at `:17` (`emperor_key = "mk_fact_hre"`) and `:31` (`factions = {}`). `factions` is only filled from `factions_start` inside `Add_Faction_Listeners` (`:107-109`), which never runs in MP. Readers: `mechanics/mechanics_dynamic_faction_names.lua:52,81,164,178,191,229-233,316-320`, `kingdoms/kingdom_*.lua` (for example `kingdom_byzantium.lua:47,115` and `kingdom_italy.lua:51,103`), `byzantium/byzantium_reconquest.lua:63,255`, `mechanics/population/mechanics_population.lua:639`.
- What: in MP, `HasValue(mkHRE.factions, x)` is always false, `mkHRE.emperor_key` is always `mk_fact_hre`, and `active_decree` is always `"nil"`.
- Why it matters in MP: this is deterministic, so it does not desync today. But MP and SP behave differently: HRE members are not blocked from forming kingdoms, and DFN always names `mk_fact_hre` as the emperor. If HRE is enabled later, these readers start seeing values that change at runtime. Every machine then has to hold an identical `mkHRE` state, or DFN and kingdom checks diverge too.
- Fix direction: when enabling HRE, treat `mkHRE.factions` and `mkHRE.emperor_key` as synced model state and test the DFN and kingdom readers with it.

### HREF-2 HIGH — Real-time `TimeTrigger`s drive model changes
- **Status:** FIXED (2026-10-31) | Confidence: MEDIUM (a script region transfer at a human's turn end has not been seen in MP. In-game scenario in slice D)
- **Fix:** In MP both timers become pending state (`liberated_factions_pending`, `frankfurt_transfer_pending`, saved), resolved at the next faction turn start or end, as VAS-1. The liberator is kept with the pending entry. SP keeps the timers.
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_test.lua`, determinism and the SP baseline against `original/`. In-game: not yet (HRE is still off in MP).
- Where: `:300` (`cm:add_time_trigger("hre_liberation_check", 0.5)`), `:806` (`"hre_frankfurt_transfer_delay"`), and the handler at `:408-435`.
- What: half a second after a liberation, or after the emperor changes, the handler edits `mkHRE.factions`, calls `Set_Faction_State`, which runs `Refresh_HRE_Elections` and the AI votes with their RNG, and calls `Transfer_Region_To_Faction(frankfurt, emperor)`.
- Why it desyncs: `TimeTrigger` runs on wall-clock time on each machine. A slow client can process it after a different model event (for example the next faction's `FactionTurnStart` or a battle) than the host does. The Frankfurt transfer and the RNG draws then happen at different points in the model sequence.
- Fix direction: replace the timers with a model event, for example the next `FactionTurnStart` or a synced custom event.

### HREF-3 HIGH — `cm:random_number` in faction state drift
- Where: `:496` (`cm:random_number(10) == 1` moves a neutral faction to "ambitious").
- What: random state changes for every HRE member at the emperor's turn start.
- Why it desyncs: `cm:random_number` is defined in CA's base `campaign_manager` library, which is not in `original/`. If it wraps `math.random` without a synced seed, every machine rolls differently. If it uses the model RNG, it is safe here, but then every UI-side draw breaks the RNG sequence (see HREV-2). UNVERIFIED: confirm by reading `campaign_manager.lua` from the base Attila pack.
- Fix direction: use a known-synced RNG, or derive a value deterministically from turn number and faction key.

### HREF-4 MEDIUM — Per-human checks run once per human turn, so the outcome depends on how many humans there are
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (same helper as COM-2)
- **Fix:** `Check_Factions_In_Empire`, `Destroyed_Check` and `Emperor_Check` use `MP_Once_Per_Round`. `Button_Check` still runs for each human (UI).
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_test.lua`, determinism and the SP baseline against `original/`. In-game: not yet (HRE is still off in MP).
- Where: `:203-209`. `Check_Factions_In_Empire`, `Button_Check`, `Destroyed_Check` and `Emperor_Check` run on every human `FactionTurnStart`. `Emperor_Check` decrements `emperor_replacement_cooldown` at `:586-588`.
- What: the code was written for one player. With N humans these run N times per round, so the cooldown runs N times faster and elections can fire mid-round between human turns.
- Why it breaks MP: the model stays deterministic, but timing depends on how many humans there are.
- Fix direction: run the checks once per round (for example on the emperor's turn, or the first faction's turn) instead of on `is_human()`.

### HREF-5 MEDIUM — Model state kept in Lua but not saved
- Where: `election_in_progress` (`:660-666, :810, :816`), `emperor_replacement_cooldown` (`:586-587, :663, :687`), `liberated_faction` (`:298`, which is pending across the 0.5 s timer), `emperors_names_numbers` (`:887-891`, list default in `mechanics_hre_lists.lua:182`).
- What: none of these appear in the save callback at `:1097-1111`.
- Why it breaks MP: after a reload or rejoin, the cooldown and in-progress flags reset, so election timing differs from a session that kept running. `emperors_names_numbers` is also written by UI code (`mechanics_hre_ui.lua:368, :392`), so its contents can differ between machines (display only).
- Fix direction: save these values, or make them derivable from saved state.

### HREF-6 MEDIUM — Message events addressed to `cm:get_local_faction()`
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (as HRE-1)
- **Fix:** Through `Message_Factions` (HRE-1).
- **Proof:** `tests/mechanics/hre/mechanics_hre_mp_test.lua`, determinism and the SP baseline against `original/`. In-game: not yet (HRE is still off in MP).
- Where: `:273-280` (pretender accepted), `:566-573` (HRE destroyed), `:893-900` (AI pretender).
- What: each machine posts the message to its own local faction.
- Why it matters: the same UNVERIFIED question as HRE-1 (whether event-feed entries are model state).
- Fix direction: post to each relevant human faction explicitly.
- **Rebase on 1212 25.11.26 (S-005, 2026-11-27):** upstream moved the acceptance into `mkHRE:Accept_Pretender`, with its message to `cm:get_local_faction()` again (L1, `original/.../mechanics_hre_factions.lua:289`). It is reached from the nomination dilemma and from `Pope_Names_Pretender` (the Pope a realm raised in Rome names it; `mechanics_pope_favour.lua`, S-011). `src/` sends that message through `Message_Factions`, so both paths tell every human, the same on every machine. Proof: `tests/mechanics/hre/mechanics_hre_mp_test.lua`, "S-005: a pretender dilemma accepted in MP tells every human, and two machines' state logs are equal" (log, draws and saved `mkHRE` state) and "S-005: the Pope naming a pretender in MP tells every human ..." (failed before: no such function). Confidence HIGH.

### HREF-7 LOW — Bugs that fail the same way on every machine
- `:309-312`: `member_faction` is a string, so `emperor_faction:at_war_with(member_faction)` and `member_faction:started_war_this_turn()` throw.
- `:508-514`: the `>= 7` branch can never run.
- Both fail identically on every machine. Listed only so nobody mistakes them for MP bugs.

### HREF-8 MEDIUM — `Emperor_Check` blocks its own election (same on every machine, SP too)
- **Status:** FIXED (2026-11-04, user's go-ahead) | Confidence: HIGH
- **Fix:** `Emperor_Check` no longer sets `election_in_progress` before calling `Process_Election_Result_HRE_Elections`, which sets and clears it itself (`src/.../mechanics_hre_factions.lua`, the `need_election` branch). The election also needed HREL-5 (`mechanics_hre_elections.md`): with the emperor dead, a loyal AI elector's vote errored inside `Refresh_HRE_Elections`, so no election ran even with this flag fixed. The panel no longer errors when the emperor's faction has no leader: `OpenHREPanel` checks `has_faction_leader()` first, shows "Name Not Found" and records no name number for him (`src/.../mechanics_hre_ui.lua`).
- **SP change, deliberate (bug fix):** a dead emperor with no pretender is now replaced by election at the next human turn start (MP: once per round), as 1212 means to do. Before, the empire kept a dead emperor, and the stuck flag also blocked the next leader-death election until a reload.
- **Proof:** `tests/mechanics/hre/mechanics_hre_enable_test.lua`, "HREF-8": a dead emperor is replaced by a living member, the flag ends cleared, the same calls and draws on two machines; the same in SP; an old MP save with a dead emperor now gets a new one; the panel opens, SP and MP, with no leader. Each failed before the change.
- **Confidence reason:** the cause is the flag and the missing function, both removed; the election itself is 1212's own code, already run in game on the rig (forced election, 2026-11-03).
- **In-game:** not yet tested.
- Where: `original/.../mechanics_hre_factions.lua:666`, then `mechanics_hre_elections.lua:137`.
- What: it sets `election_in_progress`, then `Process_Election_Result_HRE_Elections` returns at once because that flag is set. Nothing clears it. So a dead emperor with no pretender gets no successor, and the same flag blocks the next `CharacterBecomesFactionLeader` election until a reload.
- Status: OPEN, not fixed: a gameplay change, for a deliberate decision like POP-6. Not a desync. The panel also errors on a dead emperor (`mechanics_hre_ui.lua:349`, UI only).

### HREF-9 MEDIUM — The pretender nomination repeats and goes out in another faction's turn (MPC-2)
- Where: `original/.../mechanics_hre_factions.lua:147-151`, `:874`, handler `:258`.
- What: under an excommunicated emperor with no pretender, each emperor turn triggers the dilemma for a human, in the emperor's turn. `emperor_pretender_key` stays `"nil"` until the answer, so copies pile up. Each stale "reject" costs 2 favour again, and a stale "accept" overwrites whatever pretender then exists.
- **Status:** FIXED (2026-10-31) | Confidence: HIGH (same pattern as the crusade and annex offers; `MP_Choice` cannot hold 1212's own key)
- **Fix:** In MP one offer (`mp_pretender_offer`, saved) waits for that human's turn start and blocks others until answered or lost (`MP_CHOICE_LOST_TURNS`). A late answer changes nothing. A dead candidate releases it. `Pretender_Offer_Valid` re-checks at the trigger and at the answer: not the emperor's ally, no pretender or cooldown, not a member, not excommunicated, empire not ended. SP unchanged.
- **Proof:** `tests/mechanics/hre/mechanics_hre_enable_test.lua`. In-game: not yet.
- **Rebase (S-005, 2026-11-27):** the MP offer guard stays in `DilemmaChoiceMadeEvent_HRE_Pretender`, in front of upstream's `Accept_Pretender` call, so a stale or invalid answer never reaches it. `Pope_Names_Pretender` bypasses the guard on purpose, as upstream: it is a model call from the Pope's own dilemma, with its own check (`Can_Pope_Name_Pretender`).

### Rebase on 1212 25.11.26 (S-005, 2026-11-27): upstream mechanics taken
- The pretender's mission is 20 turns (`hre_pretender_mission_turns`, the DB's `VAR_MISSION_LENGTH`), for both the pretender and an AI emperor's win turn.
- A pretender also rises when the Pope backs another realm against the Emperor (`Pope_Opposes_Emperor_Pope_College`, guarded by `~= nil`). In `Assign_New_Pretender`, the realm the Pope controls gets +100000 weight. That weight reads only `POPE_CONTROLLING_FACTION`, which is saved and set from model code (`src/.../mechanics_pope.lua:339`, `:364`), so it is the same on every machine. The trigger reads `POPE_CONTROLLING_FACTION` and College state (`mechanics_pope_college.lua:2154`: favour system on, the controlling realm, sede vacante, the emperor's College favour). Our `src/.../mechanics_pope.lua:16` doesn't load the College yet, so in game the function is nil and only excommunication counts, alike on every machine. Since S-012 the College is loaded in MP and this check is live there; HREF-12 (S-016) covers it.
- Ironman achievements in `Replace_Emperor`: they return early in MP (`Unlock_Achievement`, overview "Out of scope").
- Our layer is unchanged: HREF-2's pending liberations and Frankfurt transfer, HREF-4's once-per-round checks, HREF-6's messages, HREF-8, HREF-9's offer, `Region_Owner_Name` (HREG-5).

### HREF-10 LOW — On an old MP save, `Pretender_End_Mission` overrides a mission that was never issued
- Where: `src/.../mechanics_hre_factions.lua`, the `override_mission_succeeded_status` calls. A human Sicily on a save past turn 2 never got its story mission.
- Status: OPEN, accepted: SP does the same for a pretender who came through the nomination dilemma, which has no mission, and it runs alike on every machine.

### HREF-11 MEDIUM — A queued kingdom question ignores the HRE at the answer (MP_PLAN item 16)
- **Status:** FIXED (2026-11-03) | Confidence: HIGH
- Where: the MP answer handlers `Polish_Kingdom_MP_Choice`, `Armenian_Kingdom_MP_Choice`, `Spanish_Kingdom_MP_Choice`, `Italian_Kingdom_MP_Choice`, `Golden_Horde_MP_Choice`, `Ilkhanate_MP_Choice`, `Persian_Empire_MP_Choice`, `Byzantine_Empire_MP_Choice` (`src/.../kingdoms/`) and `Roman_Empire_MP_Choice` (`src/.../byzantium/byzantium_reconquest.lua`).
- What: each offer checks 1212's HRE rule. Poland, Armenia, Spain and Italy require "not the Holy Roman Emperor". The other five require "not an HRE member". The answer re-checked only the regions and whether the title was taken. A question can wait turns in the engine (MPC-2), and the TWASE panel's Accept (DEC-UI-5) calls the same handler, so a faction elected emperor, or one that joined the HRE, meanwhile still formed the title. SP can't reach this: there the decision callback runs at once.
- Not a desync: every PC ran the same handler with the same state. It is a rule break that HRE now being on in MP makes reachable.
- **Fix:** each handler adds its offer's own HRE condition, unchanged (`(not mkHRE or faction_name ~= mkHRE.emperor_key)` or `(not mkHRE or HasValue(mkHRE.factions, faction_name) ~= true)`). `MP_SEND_PROTOCOL` went to 7, because `accept_decision` reaches these handlers.
- **Proof:** one test per handler, "MP: the answer re-checks the HRE: ...", in `tests/kingdoms/kingdom_*_test.lua` (8) and `tests/byzantium/byzantium_reconquest_panel_test.lua`: the faction becomes emperor or a member between the offer and the answer, and nothing forms. All nine failed before the fix.
- **Confidence reason:** the same condition as each offer, moved to the answer, on saved state.
- **Left as is:** the MP panel keeps such a decision enabled until the next check. Clicking it then does nothing.
- **In-game:** not yet tested.

### HREF-12 MEDIUM (M1) — The Pope names a pretender in MP (S-016)
- **Status:** FIXED (2026-11-27) | Confidence: HIGH
- **Where:** the emperor's turn start, `original/.../mechanics_hre_factions.lua:150-156`: `Pope_Opposes_Emperor_Pope_College` (`original/.../mechanics_pope_college.lua:2154`), then `Assign_New_Pretender(context:faction():is_human())` (`:816`), where the realm the Pope backs gets +100000 weight.
- **Live in MP since S-012:** the College is loaded in MP, so the check is no longer nil there. It reads `PAPAL_FAVOUR_SYSTEM_ACTIVE`, `POPE_CONTROLLING_FACTION`, `CONCLAVE_VACANCY_TURN`, `CONCLAVE_PENDING_NAME` and `FACTION_POPE_FAVOUR`. All of them are saved and set only from model code. It runs at the emperor's own turn start, once per round. An AI pick is named at once (HREF-6's messages). A human pick goes through HREF-9's MP offer at that human's turn start. Nothing reads the local faction.
- **M1:** with a human Emperor, `Assign_New_Pretender(true)` skipped every human. In SP that only ever skips the one player, the Emperor, who is a member and skipped anyway. In MP it also skipped a second human the Pope backs, so the Pope's choice went to the strongest AI realm instead.
- **Fix:** `Assign_New_Pretender(exclude_player, excluded_faction)`. At the emperor's turn start it gets the emperor's key, and in MP only that human is skipped (`src/.../mechanics_hre_factions.lua:168`, `:1011`). The refusal path (`:305`) still skips every human, as in SP: a refusal names an AI realm, so two humans can't pass the offer back and forth. SP is unchanged (`cm:is_multiplayer()` heads the new condition).
- **Proof:** `tests/mechanics/hre/mechanics_hre_pope_pretender_mp_test.lua`. The machines load the Pope with its favour and College files and the HRE, and differ in local faction and `pairs` order.
  - AC: the Pope backs human France against an AI Emperor at favour 2. France is offered the claim at its own turn start, accepts and is named. Logs, draws and the HRE state are equal on both machines.
  - An AI realm the Pope backs is named at the emperor's turn, and every human is told.
  - A human Emperor: the other human the Pope backs is offered the claim (red before the fix: Sicily, an AI, was named).
  - A refusal names an AI realm.
  - No pretender at favour 4, with the See vacant, with the Papal States in control, or with the favour system off.
  - SP: a human Emperor still never gets a human pretender.
- **Confidence reason:** every input is saved model state. The offer and the naming are S-005's tested paths. The nomination dilemma's answer (`DilemmaChoiceMadeEvent`) is synced (Q6).
- **In-game:** not yet tested (S-018).

## Safe local-only uses
- `Button_Check()` calls (`:206, :291, :916, :945`): button visibility only.
- `is_human()` branches (`:148, :171, :184-187, :856-874`): `is_human` is model data and returns the same on every machine, so these are deterministic. Note: with 2+ humans, a refusal's `Assign_New_Pretender(true)` excludes every human, not just "the player" (`:856-860`); the emperor's turn start excludes only the emperor in MP (HREF-12).

## Dependencies
- `FACTION_EXCOMMUNICATED` (pope, MP-active), `FACTIONS_DFN_LEVEL`, `DFN_*` (dynamic faction names, MP-active), `FACTIONS_TO_FACTIONS_VASSALIZED` (`common/mk1212_vassal_tracking.lua`), `Transfer_Region_To_Faction`, `SetFactionsHostile`/`SetFactionsNeutral` (`common/mk1212_common.lua:654`), `Subtract_Pope_Favour`, `SaveTable`/`LoadTable`/`SaveKeyPairTable` (`common/mk1212_common.lua:725-830`).
- `SaveKeyPairTable` iterates with `pairs()`, so the order inside the saved string can vary. `LoadKeyPairTable` rebuilds a keyed table, so the loaded state is the same. Harmless.
