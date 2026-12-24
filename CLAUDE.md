@AGENTS.md

# attila-1212-mp

A private submod for the **Medieval Kingdoms 1212 AD** mod for Total War: Attila. It fixes multiplayer desyncs and turns back on the campaign scripts that 1212 switches off in MP.

## Deliverables

Nothing about 1212 itself changes. Its packs are never edited, and `original/` is only our reference copy. The project produces **separate submod packs that anyone can add to their load order** to play 1212 MP with the fixes:

1. **Fixes pack** (working name `!!1212ad_mp_desync_fixes.pack`): the files in `src/` (modified copies of 1212 scripts at their original pack paths). It overrides those files only. It must load **above** `1212scripts-24.11.26-0.0.1.pack`, `1212compbuild-25.11.26.pack`, `1212startpos-25.11.26.pack` and `1212compbuild_v2.pack` (its `!!` name does this), and every MP player must have the same version. This is what gets handed to other players.
2. **Tracer pack** (working name `!!1212ad_mp_tracer.pack`, optional): the read-only MP desync logger. It is only for test sessions and never needs to go to ordinary players. The fixes pack starts it only if it's installed (`pcall(require, ...)`), so having it on one machine and not the other is safe: it never changes game state.
3. **Test-trigger pack** (working name `!!1212ad_mp_testtrigger.pack`, optional): forces what is still unseen in game early in a throwaway test campaign (`src-testtrigger/`). A scenario leaves it once its result is recorded. Unlike the tracer it **changes the game**, so in an MP test every player must have the same version, or none. Never give it to ordinary players. The fixes pack starts it only if it's installed.

Since 2026-11-07 the fixes pack also carries lower LODs for 128 of 1212's 133 `mk_` battle-map buildings (BLOD-1, `notes/performance/building_lods.md`), generated from `Custom cities beta.pack` into `src-building-lods/` and merged at build time. They override Custom Cities' models, so the fixes pack must also load above `Custom cities beta.pack`. Re-run `tools/gen_building_lods.py` when 1212 updates Custom Cities. The LODs are tuned for Sol Invictus' `warscape_rigid_lod_range` table.

Because the fixes pack overrides whole 1212 files, each release is tied to the 1212 scripts version it was built from. If 1212 updates a file we override, our copy would undo their change. So re-extract `original/`, review the diff, and update `src/` before releasing for a new 1212 version. The same goes for the start position: re-run `tools/gen_mp_victory.py` against the pack that ships 1212's newest `startpos.esf` (since 1212 25.11.26, `1212startpos-25.11.26.pack`). The baseline is 1212 25.11.26: `original/` is extracted from `1212scripts-24.11.26-0.0.1.pack` (plus `lua_scripts/export_ancillaries.lua` from `1212compbuild_v2.pack`); see `notes/1212_releases.md`.

## Goal

1. **No desyncs in MP campaigns.** Every script that runs in MP must give the same result on every machine.
2. **Turn MP-disabled scripts back on**, one at a time, each made deterministic first.

A script is "done" only when it has a passing determinism test, has been reviewed, and has been checked in game (see Testing).

## What 1212 disables in MP (baseline)

`original/campaigns/main_attila/mechanics/main.lua` (`Mechanic_Initializer`) only registers these in SP:

- Annex Vassals, Buffer States, Decisions, HRE, Population, Region Trading

These are already on in MP (and may already desync): Dynamic Faction Names, Islam, Plague, Pope, Settle Upkeep, Silk Road, War Weariness.

Other gates to track:

- `common/main.lua`: occupation decisions (`mk1212_occupation_decisions`) are SP-only.
- `kingdoms/*.lua`, `byzantium/byzantium_reconquest.lua`: kingdom-formation events branch on `cm:is_multiplayer()`.
- `mechanics_dynamic_faction_names.lua`, `common/ui/mk1212_global_ui.lua`: mixed SP/MP branches.

Keep a status table in `notes/STATUS.md` (script, MP state, test status, in-game verified).

## Common desync causes to look for

- **`math.random` without a synced seed.** Each machine rolls its own number.
- **Local-player checks that change state.** `cm:get_local_faction()`, `is_local`, or `is_human()` used to decide anything other than UI. In MP there is more than one human, and the local faction differs per machine.
- **UI events driving state.** `ComponentLClickUp`, panel-open events and similar fire only on the clicking machine. In MP, state changes from UI must go through a synced path (e.g. a `UITriggerScriptEvent` / `cm:trigger_custom_ui_event`-style mechanism), never directly.
- **Iteration order.** `pairs()` over a table, when the loop changes state or uses random numbers. Use sorted keys or `ipairs`.
- **Local file I/O and clocks.** `io.*`, `os.time`, `os.clock` feeding into logic.
- **Save/load differences.** Values kept in Lua globals but not saved with `cm:save_value`/`cm:load_value`, so a reloaded or rejoining client differs.
- **Listener registration that differs per machine** (e.g. registered only for the local faction).
- **Script kills and leader changes** (PLAYBOOK K1). An unqueued `cm:kill_character` reached one PC only, at a client's turn start (POPE-6) and at an AI turn start. In MP a script kill must be queued (third argument `true`, as in The Dawnless Days) and made at a human turn start, the one moment proven on two PCs (Q11). A queued kill at a human's turn end and at an AI turn start also stayed in sync, but only on 2 instances, 1 PC, and they landed late, so keep to human turn starts until two real PCs confirm them. Never re-read `faction_leader()` after a kill in the same handler: act on the `CharacterBecomesFactionLeader` event's character, and on spawned armies in the `create_force` callback.
- **Events not yet known to be synced.** `DillemaOrIncidentStarted` is local (confirmed); `IncidentOccuredEvent` and `DilemmaIssuedEvent` are unverified (Q12). Never let them drive state.

## Repo layout

- `original/`: extracted 1212 scripts. **Never edit.** Baseline for diffs.
- `src/`: modified copies, at the same internal pack path as in `original/`. Only files we change live here.
- `tests/`: Lua test suite and game-API mocks.
- `notes/`: findings, one file per script, at the script's path relative to `original/campaigns/main_attila/` (or `original/` for other folders), e.g. `notes/mechanics/pope/mechanics_pope_favour.md`. `notes/STATUS.md` is the overview: settled questions, live MP issues, open in-game questions, shared blockers and the order of work.
- `reference/1212loc/`: 1212's own DB tables and `.loc` text dumped as TSV (`packtool.py totext` of `1212scripts-24.11.26-0.0.1.pack`), for copying wording and checking IDs. Git-ignored.
- `reference/1212base/`: 1212's faction names (`text/db/factions.loc` from `1212compbuild_v2.pack`, via `totext`), the input of `tools/gen_annex_dilemmas.py`. Git-ignored.
- `reference/vanilla/`: vanilla Attila scripts extracted from the game's `data.pack`, for reading CA library behaviour (e.g. `lib_campaign_manager.lua`). Git-ignored. Re-extract with `python tools/packtool.py extract "<Attila>/data/data.pack" reference/vanilla script/_lib/`.
- `reference/1212ad_*/`: readable parts of Sol Invictus' MP-fix and LOD packs. Git-ignored, because their credits forbid copying or redistribution. The packs contain no scripts.
- `src-building-lods/`: generated building models with lower LODs (`tools/gen_building_lods.py`; git-ignored). `src-unit-lods/`: the same for unit models (`tools/gen_unit_lods.py`; git-ignored). `src-bench/`: generated benchmark battles (`tools/gen_bench.py`; git-ignored). Findings and status in `notes/performance/`.
- `build/`: built `.pack` files (git-ignored).
- `source-packs/`: original 1212 packs (git-ignored, about 38 GB; never modify).
- `tools/packtool.py`: PFH4 lister, extractor and pack builder (see Tooling).

## Tooling

- **Building packs.** RPFM has no CLI release, so packs are built with our own PFH4 writer, which matches the layout RPFM writes (Mod type 3, no flags, sorted backslash index, timestamp 0):
  - Fixes pack: first `python tools/gen_mp_victory.py [path to 1212startpos-25.11.26.pack]` and `python tools/gen_building_lods.py [path to "Custom cities beta.pack"]`, then `python tools/packtool.py build src "build/!!1212ad_mp_desync_fixes.pack" --with src-building-lods`. The first generator writes `src/campaigns/main_attila/startpos.esf`, 1212's start position with MP victory missions added (VICT-1); the second writes the building LODs to `src-building-lods/` (BLOD-1). Both outputs are generated and git-ignored, and `build` refuses to make the fixes pack without either.
  - Tracer pack: `python tools/packtool.py build src-tracer "build/!!1212ad_mp_tracer.pack"`
  - Test-trigger pack: `python tools/packtool.py build src-testtrigger "build/!!1212ad_mp_testtrigger.pack"`
  - Every pack built into `build/` is also copied to `C:\AttilaTest\Host\data` and `C:\AttilaTest\Player2\data`, so the one-PC test rig always has the latest packs. A PC without the rig skips this. The copy is all-or-nothing: if a folder can't take the pack (usually a game is still running), both copies keep their old pack and the command exits with an error naming the folder and reason. Close the games and build again. Manual equivalent: `foreach ($name in 'Host','Player2') { Copy-Item 'build\*.pack' "C:\AttilaTest\$name\data\" -Force }`. Real Steam sessions still need the packs copied to the main install's `data` folder by hand.
  - Standalone building-LOD pack, for tests only (players get the LODs inside the fixes pack): `python tools/packtool.py build src-building-lods "build/!!1212ad_mp_building_lods.pack"`. Don't load it next to the fixes pack.
  - Unit-LOD pack (ULOD-1, `notes/performance/unit_lods.md`): `python tools/gen_unit_lods.py [source packs folder]`, then `python tools/packtool.py build src-unit-lods "build/!!1212ad_mp_unit_lods.pack"`. It is always built on its own, and goes into the fixes pack too (`--with src-unit-lods`) once it passes in game (user, 2026-11-07); until then the fixes pack is built without it.
  - Writer tests: `python -m unittest discover -s tools -p "test_*.py"`
- **Battle benchmarks** (BENCH-1, `notes/performance/benchmarks.md`): `python tools/gen_bench.py` writes the scripted battles to `src-bench/` (git-ignored), then `python tools/bench.py --bench prag_siege --config base --config rebirth --runs 3` runs them unattended on the Host rig copy at maximum graphics settings and writes per-segment FPS tables to `build/bench/`. Close every Attila first; the runner refuses to start otherwise and restores the rig's own graphics settings after each run.
- **Campaign AI tests** (BENCH-AI, `notes/performance/benchmarks.md`): `python tools/aibench.py --scenario probe`, then `--scenario all --turns 6`, test the TWASE campaign AI hooks unattended on the Host rig copy (a saved 1212 campaign, an autopilot in the rig mod `TWASE/tests/rig/twase_aitest`), with PASS/FAIL per test in `build/aibench/`. Close every Attila first; everything the runner changes is put back, also after an interrupted run.
- **64-bit code patches** (BENCH-3, `notes/performance/benchmarks.md`; engine details in attila-atlas `engine/attila64.md`): `python tools/attila64_patch.py status|apply|revert` patches the Attila 64-bit beta's game file (`attila64\Attila`) so its parallel effects updater is safe (`VFX_PARALLEL_UPDATER true;` in the startup script turns it on). Each patch checks the exact original bytes and refuses any other build. The patch bytes ship pre-built; `keystone-engine` is only needed to check them against the assembly source, and tests use `capstone`. Never distribute the patched game file, only the patcher. Players get `Attila64 Effects Patch.exe` (one click, no Python): `python tools/build_effects_patcher.py` runs the tests and builds it into `build/patcher/`.
- **DB tables and `.loc` text** live in the source trees as editable TSV and are converted at build time by `tools/attila_db.py`: `db/<table>_tables/<name>.tsv` becomes the binary table `db/<table>_tables/<name>`, and `text/db/<name>.loc.tsv` becomes `text/db/<name>.loc`. Only tables in `tools/attila_db_schema.json` are supported (an MIT-licensed extract of RPFM's Attila schema; add tables there as needed). Our own rows use `mpfix_` keys and `mpfix_` fragment names and never edit or override 1212's. `python tools/packtool.py totext <pack> <out_dir> [prefix]` dumps a pack's tables and `.loc` files as TSV, e.g. to copy 1212's working rows as templates. The tests round-trip 1212's own dilemma tables byte for byte when `source-packs/` is present.
- **ESF files (start positions)** are read and written by `tools/attila_esf.py`: a record is parsed only when something needs its contents, and anything untouched writes back byte-identical. Tests on 1212's real file use `source-packs/`, or `MPFIX_1212_PACK` where that folder is missing (git worktrees); without either they skip.
- **Models (`.rigid_model_v2`)** are read and written by `tools/attila_rmv2.py` (RMV2 version 6; material blocks and vertex records kept as bytes, so untouched models write back byte-identical). `tools/rmv2_lod.py` adds lower LODs to single-LOD static models. Tests on 1212's real models use `source-packs/`, or `MPFIX_CC_PACK` (path to `Custom cities beta.pack`); without either they skip.
- **RPFM 5.3.3** (UI only, `C:\Tools\rpfm_ui.exe`) is for opening and inspecting packs, e.g. to check a built pack.
- **Lua runtime:** Attila uses Lua 5.1. A portable Lua 5.1.5 (LuaBinaries Win64, with the VC80 CRT DLLs it needs) is committed at `tools/lua51/`. Nothing is installed system-wide.
- **Run tests** (from the repo root, in bash or PowerShell): `tools/lua51/lua5.1.exe tests/run.lua [filter]`, or the same through `npm test [-- filter]` (`npm run test:tools` runs the Python tests, `npm run test:all` both; for sandboxes that only allow package scripts). It finds `tests/**/*_test.lua`, and the optional filter matches on path. The framework is in `tests/lib/t.lua` (`test`, `eq`, `ok`, `raises`). The run fails if a file registers no tests or the whole run has zero tests.
- **Test-writing rules:**
  - Each test file runs in its own environment. Game scripts are loaded with `Scenario.load(mock, paths, opts)` (`tests/lib/scenario.lua`) into a fresh sandbox per scenario: `src/` is used over `original/`, only a stdlib whitelist is visible, and `os`/`io` calls are logged instead of executed. Options cover `math_seed`, `registry`, `files` and `modules` stubs. Use a fresh `Mock.new(opts)` (`tests/lib/mock_cm.lua`) per simulated machine. It provides the ordered state log `m.log`, model RNG draws `m.draws`, `m.fire(event, ctx)`, `m.save()`/`m.load()` and factions. Unknown API calls fail loudly; extend the mock when a script needs more.
  - Determinism tests run the same scenario as two or more "machines" that differ only in the class's input (PLAYBOOK fix recipe), then `eq_log` both `m.log` and `m.draws`.
  - Compare logs with `eq` (exact), never by comparing `serialize()` strings.
  - Log entries hold names and keys, never functions or object references.
  - Give `raises` a pattern.
  - Never assert inside a game callback that might run under `pcall`. Record into the log during the scenario and assert afterwards.
- `python tools/packtool.py list|extract <pack> ...` to pull more baseline files into `original/`.

## How to resolve issues

`notes/PLAYBOOK.md` holds the issue classes (R1 RNG, R2 draw order, L1 local faction, U1 UI-driven state, T1 timers, C1 per-machine config, O1 iteration order, S1 save/load, M1 multi-human, E1 errors, H1 coupling, K1 kills and leader changes). For each class it gives the fix to use, the test that proves it, and the definitions of FIXED, VERIFIED, MP-READY and ENABLED. Classify every finding before fixing it.

## Workflow (TDD, always)

For every change:

1. **Note it.** Write down the desync cause or MP gate in `notes/<script>.md`, with file:line references into `original/`.
2. **Red.** Write a failing test in `tests/` that shows the problem, then run it and confirm it fails for the expected reason.
3. **Green.** Copy the file from `original/` to `src/` (if it isn't there yet) and make the smallest change that passes.
4. **Full suite.** Run all tests. Everything must pass. There is no skip mechanism, so never comment out a test to get to green.
5. **Review.** Before committing, a separate reviewer subagent checks the diff (`src/` against `original/`, plus the tests). It isn't given my conclusions, only the code, the notes and this file. It checks for remaining desync risks, SP behaviour changes, and save-compatibility issues. Fix what it finds, re-run the tests, and review again if the fixes were not trivial.
6. **Commit**, only after tests pass and the review is clean.
7. **Record it**, in the same commit. Add a status block under the finding in its note: status, fix, proof (tests), **confidence (HIGH/MEDIUM/LOW) with the reason**, and the in-game result. Update its row in `notes/STATUS.md`. The format and the confidence levels are in `notes/PLAYBOOK.md`, "Recording a fix".

### Test harness design

- `tests/mocks/` provides a fake game API (`cm`, `model`, `world`, factions, regions, characters, `core`/event system) good enough to load scripts from `src/` and fire events into their listeners.
- The mocks **record every state-changing call** (`cm:apply_effect_bundle`, `cm:transfer_region_to_faction`, `cm:treasury_mod`, `cm:save_value`, and so on) into an ordered log.
- **Determinism test (the core MP test):** run the same scenario two or more times, varying only what can differ between machines (the local faction, the order listeners were added, the `pairs` iteration order where it can be perturbed, an unseeded RNG). Assert that the state-change logs are identical. This simulates host and client on a single machine.
- **SP regression test:** for any script that already works in SP, assert that SP behaviour after our change matches `original/` for the same scenario, unless the notes record a deliberate difference.
- Tests run from the repo root with the single command in Tooling.

## Releases (Steam Workshop)

The fixes pack is published as **1212 AD Submod: MP Rebirth** (Workshop item 3833820718). The user uploads updates from the Attila launcher, which reads the pack from the main install's `D:\SteamLibrary\steamapps\common\Total War Attila\data\`.

- **Changelog:** `notes/workshop/changelog.txt` (Steam BBCode, newest first). Every commit that changes what players get (`src/`, the start position, loc text) adds a line under "Unreleased" in the same commit, in player terms. Say when every MP player must update (e.g. `MP_SEND_PROTOCOL` changed).
- **"Let's deploy"** means:
  1. Suite green and the tree committed.
  2. Build the fixes pack (Tooling).
  3. Copy `build/!!1212ad_mp_desync_fixes.pack` to the main install's `data\` (Attila must be closed). Never the tracer or test-trigger packs. Make sure `notes/workshop/preview.png` is next to it as `!!1212ad_mp_desync_fixes.png`: the launcher shows that image and uploads it as the Workshop preview.
  4. Rename "Unreleased" in the changelog to the next version and today's date (minor for features, patch for fixes only) and commit it.
  5. Give the user the entry, ready to paste into the launcher's change notes.
- `notes/workshop/description.txt` is the Workshop description. Update it when a release changes what it says.

## Load order (MP)

Every player must run the same packs in the same order. Sol Invictus' fixes load first: `!1212ad_mp_fixes`, `!1212ad_performance_lods_1`, `!1212ad_performance_lods_2`. Then the 1212 packs (Scripts `1212scripts-24.11.26-0.0.1.pack`, Custom Cities, the 25.11.26 add-ons `1212compbuild-25.11.26.pack` and `1212startpos-25.11.26.pack`, Base `1212compbuild_v2.pack`, Models 1-9, Music). The add-ons override Base: the new compbuild replaces some DB, loc and skill-icon files, and the startpos pack replaces Base's `startpos.esf`. Our submod's script files override the 1212 Scripts pack, its start position overrides the 1212 startpos pack and its building models override Custom Cities, so it must load above all of them.

**Every MP player must be in the same slots-patch state.** The simplest choice, and the one this project's sessions use, is that nobody applies it. The patch (`MK1212_10slots.exe`, run from the slots disclaimer in an SP campaign's settlement panel; the main-menu disclaimer is not loaded) raises the game's hard-coded building-slot limits on that PC only. If one player has it and another doesn't, settlements with 6+ slots diverge. The in-campaign slots button works in MP as in SP (SLOT-2), so each player who wants it clicks it on their own PC. The tracer header logs `slots_patch` per machine, so a mismatch shows up in the logs. Whether the patch persists across game launches is UNVERIFIED.

## Testing in game

- The usual setup is **one environment**. Use it for SP regression, and for MP via a hotseat-style or single-client check where possible, with `mp_debug.txt`/logs (git-ignored).
- **Two environments sometimes.** True host+client MP campaigns are the only real desync check, so batch the scripts that need it. Mark in `notes/STATUS.md` which scripts are verified in 2-environment MP.
- **One-PC rig.** Two game copies under `C:\AttilaTest\` run in separate Sandboxie boxes with the Goldberg Steam emulator. Always host from `Host` and join from `Player2`: Player2's `empire.retail.dll` is patched to use LAN port 27018, because only one process on a PC can hold 27017. A desync found here is real. A clean run counts for less than two PCs, and is recorded as "2 instances, 1 PC".
- Unit and determinism tests are the gate for every commit, and for calling a script done or enabled. In-game MP sessions happen occasionally, in batches, and **never block** work. They raise or lower confidence, and they reopen a script if they find a desync.
- The open in-game questions (Q1–Q6 in `notes/STATUS.md`) are minor. Work proceeds on the working assumptions in `notes/PLAYBOOK.md`.

## Rules

- Never edit `original/` or `source-packs/`.
- Never commit `.pack` files or logs.
- Keep changes small and in the original code style (1212 uses tabs, `PascalCase` functions and trailing `;`).
- **No explanatory comments in scripts** (`src/`, `src-tracer/`, `src-testtrigger/`). A credits banner at the top of a file is fine. Otherwise comment only code that is genuinely obscure, and keep it to a few words (e.g. `-- pairs order is per machine`). The why, the finding IDs and the proof go in `notes/`. Leave 1212's own comments as they are.
- Keep SP behaviour unchanged unless it is a bug fix recorded in notes.
- Keep save compatibility. If a saved key changes, handle the old key on load.
- **Git:** never add Claude as a co-author or add any AI attribution to commits or PRs. Commit as the repo's configured user only.
