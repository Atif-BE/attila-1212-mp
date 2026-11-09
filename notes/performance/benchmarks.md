# Unattended battle benchmarks (BENCH)

Started 2026-11-08 (user: test performance changes automatically, without launching both rigs and clicking through). For any render or load change, not just LODs: fewer city decorations (about 70 % of a city map's buildings are vines, crates, fences and pillars), effects (dust, smoke, fire, blood, arrow trails), before/after on a siege or a specific city. Prague is the reference siege (user). Benchmarks run at maximum graphics settings (user: "go with MAX Quality and everything at the max basically settings wise").

## BENCH-1: a scripted siege that loads, flies a fixed camera path, measures and quits by itself

- **Status:** WORKING (one city, one run per config so far) | Confidence: MEDIUM
- **How:** `tools/gen_bench.py` writes a battle XML and Lua per city into `src-bench/script/benchmarks/mk1212_<city>/` (git-ignored). `tools/bench.py` builds them into `!!1212ad_bench.pack`, starts the Host rig copy straight into the battle, records every frame with PresentMon and writes per-segment tables to `build/bench/<stamp>_<bench>_<profile>/summary.md`.
- **Run:** `python tools/bench.py --bench prag_siege --config base --config rebirth --runs 3`. Configs alternate run by run. `--profile max|player|rig_low` (default `max`), `--shots N` takes a screenshot N s into each camera segment (visual check only; it disturbs timing), `--timeout` in seconds.
- **Confidence reason:** load, camera path, timing, auto-quit and settings restore work and were checked. Only one run per profile, so run-to-run spread is unknown; the siege's fires and defender sally are not visible yet.

### How the game is driven (retail `empire.retail.dll`, 2026-11-08)

- The command line goes through the same parser as `user.script.txt`, so `add_working_directory "<dir>"; mod "<pack>"; game_startup_mode battle "<xml>"; exit_after_battle true;` works. Quoted paths with spaces work. The game has no `used_mods.txt`, so the runner passes every workshop folder and pack itself.
- `game_startup_mode` modes found in the DLL: battle, replay, benchmark, benchmark_loop, battle_autotest and others. `battle` with our own XML works. `benchmark` crashes, and `benchmark true` kills the game at start-up.
- The command line must reach the game as one raw string. Passed as a list item, it was quoted and the game opened in the menu.
- The battle XML is the vanilla benchmark format (`script/benchmarks/siegeoflondinium/siegeoflondinium.xml`): `<battle_script>`, `<skip_deployment>`, `<playable_area dimension>`, `<battle_map_definition><name>`. `packtool.py` now packs `.xml` files for this.
- Battle Lua that works: `cutscene:new`, `cam:move_to(v(x, height, y), v(...), secs, true, 40)`, `cam:position()`/`cam:target()`, `get_building_near(x, y)` (`:name()`, `:position()`), `script_unit:new`, `io.open`, `CliExecute("quit")`. `os.time()` is frozen in battle, so the script only writes segment names to `bench_marks.txt` and the runner timestamps them as they appear.
- The Host rig copy always runs in Sandboxie box `Attila1`: its files land in `C:\Sandbox\Atif\Attila1\drive\C\AttilaTest\Host\` and its preferences in the sandboxed AppData. The runner swaps the chosen graphics profile (`tools/bench_profiles/`) into the sandboxed `preferences.script.txt` and always puts the rig's own back afterwards.
- PresentMon 2.6.0 (`C:\Tools\PresentMon`) works on the sandboxed game without admin. `--qpc_time_ms` gives frame times on the same clock as Python's `time.perf_counter()`, which the marks use; the date-time column was an hour off. Each segment skips its first 500 ms (camera cut).

### Battle-map coordinates (measured, 2026-11-08)

- Battle x = 2 × tile x − 1024, battle y = 1024 − 2 × tile z, where tile x/z are the `lf_relative` building positions in the map's `bmd` XML (`terrain/tiles/battle/assembly_kit/prag large/`). All 24 probes on rare buildings, read back in game with `get_building_near`, matched exactly. It should hold for every Custom Cities map of this size.
- Prague's ground inside the walls is at 24 m. Camera heights are given above that.
- Guessing coordinates cost most of the first evening. For a new city: pick points in tile coordinates from its building list, add them to `CITIES` in `gen_bench.py`, run once with `--shots` to check the views.

### Prague siege (`prag_siege`)

- Map `prag large` (Custom Cities beta): 24,564 buildings, of which vines_pillar 7,200, lowfence 6,311, vines 2,792.
- Bohemia defends with 14 units, the HRE attacks with 17 (4 trebuchets) under script control; orders at 0, 10 and 25 s.
- Camera segments: wide_orbit 20 s (height 110), gate_wall 15 s, low_pass_a 10 s and low_pass_b 10 s (over the rooftops toward the cathedral), melee_gate 15 s, overview 12 s (height 120).
- `prag_empty` (the city with a few units, for decoration cost without battle load) is generated but not run yet.

### Results, base config (vanilla 1212 plus Sol's packs), 2026-11-08, one run each

| Profile | Avg FPS | 1 % low FPS | GPU busy ms | CPU busy ms | Load s | Peak MB |
|---|---|---|---|---|---|---|
| `rig_low` (1280×720, low) | about 205–221 | | about 3.3 | about 4.2 | | |
| `player` (3440×1440, the main install's settings) | 193.6 | 98.5 | 4.62 | 4.76 | 158 | 1,776 |
| `max` (3440×1440, every setting at maximum) | 51.6 | 35.9 | 19.35 | 9.48 | 161 | 2,088 |

Per segment at `max`: wide_orbit 52.5, gate_wall 51.8, low_pass_a 47.1 (the slowest: 21.2 ms GPU), low_pass_b 54.8, melee_gate 51.8, overview 51.5 FPS.

- At `max` the GPU is the limit (19 ms per frame against 9.5 ms of CPU). At low settings the CPU is the limit and FPS stays above 200. Render-side changes (decorations, LODs, effects) only show at `max`, which is probably why ULOD-1 showed no difference on the dev PC (`unit_lods.md`).
- 2.1 GB peak is a large share of what the 32-bit game can address, so decoration thinning should also show in memory.

### Open

1. Several runs per config (`--runs 3` or more) to learn the run-to-run spread before trusting a difference of a few per cent.
2. Make the siege fires (`change_on_fire` through `get_building_near`) and the defenders' sally visible, so an effects change has something to act on.
3. Run `prag_empty`.
4. Screenshots at 3440×1440 crop to the top-left of the game window (frame data unaffected).
5. First comparison: `base` against `rebirth`, `building_lods`, `unit_lods`.
6. Optional: record a camera path by logging `cam:position()` while flying the camera by hand; a quicker calibration mode loading only Custom Cities.

## BENCH-2: 64-bit Attila, 4v4 land battle (8 armies of 20 units) at maximum settings

- **Status:** BASELINE MEASURED; 60 FPS not reached yet | Confidence: MEDIUM
- **Goal (user, 2026-11-08):** baseline for 8 armies of 20 units on a land battle at maximum settings on the Attila 64-bit beta, then get it to a stable 60 FPS.
- **Run:** `python tools/gen_bench.py`, `python tools/packtool.py build src-bench "build/!!1212ad_bench.pack"`, then `python tools/bench.py --build 64 --bench probe --profile max64` (1-minute check: launch, battle, markers, self-quit) and `python tools/bench.py --build 64 --bench field_4v4 --profile max64 --config base --config <other> --runs 2`.

### The 64-bit build (Sol Invictus' "Attila 64-bit" beta 0.1, test 14)

- Feral's 64-bit Linux game file (Steam depot 325624) run on Windows by `attila64.exe`, a loader with its own libc/SDL/OpenGL shims and patches (8v8 lobbies, 4 GB budget lifted, sprite step, ...). OpenGL renderer through the AMD driver. Installed in `<Attila>\attila64\`, settings in `%USERPROFILE%\attila64_home\.Creative Assembly\Attila\`. Needs Steam running.
- **The game file ships its full symbol table and DWARF**, so profiles and crash stacks resolve to engine function names (`tools/profile64.py`).
- Loader variables used by `bench.py`: `ATTILA_NO_PICKER=1`, `ATTILA_NO_MODS=1`, `ATTILA_ARGS=<script file>;`. **The game opens every word of `ATTILA_ARGS` as a script file**, so the commands (`add_working_directory`, `mod`, `game_startup_mode battle`, `exit_after_battle`) go in `build/bench_args_64.txt` (path without spaces). Passing the commands themselves left the game in the menu (2026-11-08, two wasted runs before the log was read with `ATTILA_DEBUG=1`).
- Other loader variables: `ATTILA_DEBUG=1` logs file opens; `ATTILA_PROFILE=1` samples all threads into `attila64_profile_<n>.txt` per 30 s window; `ATTILA_COUNT_VFX=1` counts effects created; `ATTILA_POKE=<hex address>:<byte>[,...]` sets bytes in the game's data area (0x4c00000-0x527ffff) after its static initialisers; `ATTILA_FPS_CAP`.
- Lua `io.open("bench_marks.txt")` writes to the main install folder (`D:\SteamLibrary\steamapps\common\Total War Attila\`); absolute paths work too. `CliExecute("quit")` quits.
- **Settings the 64-bit build always lowers** (checked from the settings it writes, 2026-11-08): shader model 3 → 1, MSAA 8x → MLAA, 16x anisotropic → trilinear, unlimited video memory off, alpha blend 1 → 0, screen-space reflections 3 → 0. `tools/bench_profiles/max64.script.txt` is `max` with those six values, so a run that drifts from it is flagged.
- Desktop screenshots don't capture the OpenGL window (they show what is behind it); judge runs from markers, the loader log and PresentMon, not screenshots. PresentMon 2.6 sees the game's presents (DXGI, independent flip).

### Checks in bench.py (each tested 2026-11-08)

1. Probe battle (`--bench probe`, vanilla only, about a minute): proves launch, battle start, markers and self-quit before any long run.
2. Launch check: the loader log must not show the game failing to open the command file.
3. Markers: the run records which marker file arrived; with no marker after 300 s it warns but does not kill (a slow load is not a failure).
4. Exit: three empty process reads in a row (one empty tasklist read under load ended a run early once).
5. Crash: a `CRASH` line in the loader log, or no `end` marker, marks the run as crashed in the summary.
6. Settings drift: every settings file the game writes during a run is kept, and changes from the requested profile are listed.

### Battle

- `field_4v4`: vanilla Catalaunian Plains (open plain, ground at 434 m, read from a unit at the start; camera heights are relative to it). Bohemia, Hungary, Lesser and Greater Poland against HRE, England, Silesia, HRE; 20 units each (general, 4 cavalry, 9 infantry, 6 missile), 160 units at ultra unit size. All 8 armies under script control: advance, then each unit attacks its counterpart. Camera: overview 15 s, advance 15 s, clash_wide 20 s, melee_close 20 s, overview_end 15 s.

### Results (main PC: Ryzen 7 5800X3D, RX 6800 XT, 3440x1440; the user was using the PC during the runs, so treat as provisional)

| Segment | base FPS (4 runs) | CPU busy | GPU busy |
|---|---|---|---|
| overview | 56-61 | 18 ms | 12 ms |
| advance | 35-39 | 27 ms | 17 ms |
| clash_wide | 30-34 | 30 ms | 20 ms |
| melee_close | 28-32 | 33 ms | 23 ms |
| overview_end | 62-65 | 15 ms | 11 ms |
| whole run | 41-47 | 22 ms | 15 ms |

Load about 90 s, peak working set 5.1-6.0 GB (more than the 32-bit game can address).

- **CPU-bound on one thread.** Profile (30 s windows in the melee): main thread 27 of 30 s busy, battle model thread 21-23 s, 14 TBB workers about 7 s each. On the main thread the largest game-code cost is effects: `VFX_INSTANCE_IMPL::update` 9 %, `EMITTER_INSTANCE::update_emitter_data` 8 %, `VFX_GROUP_INSTANCE_IMPL::needs_destroy` 5 %, `get_position_offset` 5 %, `total_drawn_particles` 4 %, about 37 % in all; OpenGL shader resource binding about 10 %.
- **The GPU is over budget too in the melee** (23 ms against 16.7 ms for 60 FPS), so the CPU alone cannot reach 60 there.
- **Effects:** `burning_flora` (grass and plants set alight) is created 31,922 times per battle (blood effects under 1,000 each); the battle is deterministic, the counts are identical every run.

### Experiments

| Config | What | Result (2 runs each, alternating with base) |
|---|---|---|
| `noflora` | `vfx/burning_flora.xml` with its 6 emitters disabled (test pack `src-exp-noflora`) | whole run 42.6 → 45.5 FPS, mostly in the overviews; melee +0.6 (noise). The effect instances still exist and are still updated. |
| `vfxpar` | `ATTILA_POKE=526f272:1`: tweaker `VFX_PARALLEL_UPDATER` (bool at +0x62 of 0x526f210), which makes `VFX_IMPL::update` run effect instances on TBB workers instead of the main thread | overview 61 → 70 FPS, advance 37 → 51.6 FPS, clash 32 → 38.5, **then crashes every time** (2 of 2, heap corruption c0000374) |
| `unit_lods` | ULOD-1 unit LOD pack (`!!1212ad_mp_unit_lods.pack`) | whole run 44.8 → 45.8 FPS; advance 34.9 → 38.6 (+11 %), melee 30.6 → 32.3 (+6 %), GPU busy in the melee 22.6 → 20.8 ms; overviews unchanged. First measured gain for ULOD-1 (the 32-bit test on the dev PC showed none). |

- **Why `vfxpar` crashes:** `CONTINUOUS_MESH_EMITTER_INSTANCE::update` → `VFX_EMITTER_INSTANCE_POOL::add_to_instance_dead_list` pushes onto a shared `CA_STD::VECTOR<unsigned short>` without a lock; two workers growing it at once corrupt the heap. Needs a code fix (a lock around the pool's dead list and its matching allocation), which only the loader can apply (`ATTILA_POKE` writes data, not code). Worth passing to Sol Invictus: the gain is large and effects are visual only (no MP desync risk).
- Other threading tweakers in the game file: only `VFX_SIMULATION_PARALLEL_UPDATE_PARTICLE_TEXTURE` and TBB grain sizes.

### Open

1. GPU side: trees and grass (unit LODs done: +6 % in the melee).
2. Fewer effect instances, not just fewer particles (`burning_flora` spawn rate or spread).
3. Report the `VFX_PARALLEL_UPDATER` race to Sol Invictus.
4. Repeat the deciding comparisons with the PC idle.

## BENCH-3: effects updated on the worker threads (64-bit, code patch)

- **Status:** FIXED (crash-free in 6 of 6 4v4 runs) | Confidence: MEDIUM
- **What:** the engine already has a parallel effects updater (tweaker `VFX_PARALLEL_UPDATER`, off by default) that crashed because two pieces of shared effects state have no lock. `tools/attila64_patch.py` patches the 64-bit game file (`attila64\Attila`), checking the exact original bytes:
  - `emitter_pool_lock`: the shared emitter instance pool's free list is locked inside its two functions, rewritten in place;
  - `burst_rigid_lock`: burst rigid emitters, whose scratch vectors are function-local statics, update one at a time, through a stub in dead code and their vtable slot.

  Then `VFX_PARALLEL_UPDATER true;` in the startup script switches the updater on. Engine details: attila-atlas `engine/attila64.md`.
- **Run:**
  - `python tools/attila64_patch.py status | apply | revert`. The unpatched file's SHA-256 is in `build/attila64_original.sha256` (`217e1435…fd8784`).
  - Benchmark configs: `vfxpar` (`ATTILA_POKE`) and `vfxline` (script line), both with the patched file.
- **Proof:**
  - `tools/test_attila64_patch.py`: both pool functions keep their entry points and take and release the lock on every path (shown to fail with the release or the lock removed); the stub calls the original, uses its own lock and leaves the argument registers alone; the vtable slot points at it; apply then revert restores the file; a different file is refused; the installed file is in a known state.
  - In game: before the patches 4 of 4 runs crashed, with heap corruption c0000374 in the pool's dead list. With the pool lock only, 2 of 2 crashed later, in the burst emitters' static vectors. With both, 6 of 6 ran clean.
- **Confidence reason:** stable in one battle type (land, 160 units, fire). Sieges (Prague: buildings, fire, siege engines) and MP not run yet. No visual check of the effects yet (desktop screenshots don't capture the OpenGL window).

| Segment | updater off | updater on | change |
|---|---|---|---|
| overview | 62.9 | 69.2 | +10 % |
| advance | 37.4 | 49.3 | +32 % |
| clash_wide | 31.9 | 34.1 | +7 % |
| melee_close | 30.8 | 33.2 | +8 % |
| whole run | 45.0 | 48.7 | +8 % |

Medians of 3 runs each, alternating, same patched file (2026-11-08, PC in use).

- **Where the melee is limited now:** the battle model thread, OpenGL draw submission on the main thread, and the GPU (about 21 ms). Unit LODs add about 6 % in the melee (BENCH-2).
- **Effects code with function-local statics** (callers of the static guard): no other mutable scratch on the per-instance path, so no further races are expected from that pattern.

### Open

1. Prague siege with the updater on (buildings on fire, siege engines): a stability check.
2. Visual check by the user: watch one run for missing or flickering effects.
3. Combined: patch plus unit LODs.
4. Done: how players get it (one-click patcher, below).

### One-click patcher (2026-11-08)

- **`Attila64 Effects Patch.exe`**: build with `python tools/build_effects_patcher.py`, which runs the tests first; output in `build/patcher/` (git-ignored). Source: `tools/attila64_effects_patcher.py`. The exe is 12.8 MB, needs no Python, and has a window with Install, Undo, Choose folder and Close. The same exe takes `--status`, `--install` and `--undo` (`--game`, `--script`) for support.
- **Install:**
  - finds Total War: ATTILA through Steam (registry, then `libraryfolders.vdf`);
  - refuses while `attila64.exe` runs, or when `attila64\Attila` isn't the known version (then nothing is changed);
  - writes both patches;
  - adds `VFX_PARALLEL_UPDATER true;` to `%USERPROFILE%\attila64_home\.Creative Assembly\Attila\scripts\user.script.txt`, keeping the player's own lines.

  **Undo** writes the original bytes back and removes only that line (and the file, if it held nothing else).
- The patch bytes ship pre-built in `attila64_patch.py`, so players need no assembler; a test checks they equal the assembly source (shown to fail with one byte changed).
- **Proof:**
  - `tools/test_attila64_effects_patcher.py`: Steam library discovery, the startup line (added once, player's lines kept byte for byte, file removed when empty), install then undo restoring the file, an unknown version refused with nothing changed, and refusal while the game runs.
  - The built exe, run on a test file: install patched both regions and wrote the line; undo left the file byte-identical and removed the script.
  - **The `user.script.txt` route works in game** (`--config vfxuser`, one profiled 4v4): `VFX_INSTANCE_IMPL::update` and `update_emitter_data` ran on the worker threads, with no crash (7 of 7 clean 4v4 runs with the updater on).
- If Steam or the 64-bit installer replaces the game file, the patcher reports an unknown version, and a new patch version (new original bytes and addresses) is needed.

## BENCH-4: main-thread work after BENCH-3 (features 1-4, user 2026-11-08)

Plan (user): 1. the loader's GL switches; 2. fewer effect instances; 3. cheaper effects bookkeeping; 4. skip redundant texture binds. Each starts from a measured baseline, then records the improvement or regression.

- **Baseline for all four:** patched game file + `VFX_PARALLEL_UPDATER true;` in `user.script.txt` (config `vfxuser`), `field_4v4`, `max64`. Medians from BENCH-3: whole run 48.7, advance 49.3, clash 34.1, melee 33.2, overview 69.2.
- **Main thread with the baseline** (profile, melee windows):
  - effects bookkeeping about 27 % of game code: `VFX_GROUP_INSTANCE_IMPL::needs_destroy` 10.5 %, `VFX_IMPL::total_drawn_particles` 6.4 %, `CONTINUOUS_MESH_EMITTER_INSTANCE::calculate_estimated_alive_particles` 4.0 %, `EMITTER_INSTANCE::get_num_visible_particles` 2.9 %;
  - OpenGL submission about 27 %: `OPENGL_SHADER::set_shader_resources` 8.0 %, `SHADER_RESOURCE::operator=(TEXTURE)` 4.8 %, `set_constants` 2.3 %, plus the AMD GL driver (`atio6axx.dll`) at 10.7 % of all main-thread samples.
- **Measuring rule** (learned 2026-11-08): no heavy analysis (binary scans) on the PC while a benchmark runs. It takes a core from a CPU-bound game. Runs that overlapped a scan are re-run.

### Feature 1: the loader's GL switches (done 2026-11-08): no gain, keep the defaults

- **What they are** (read from the game file):
  - `ATTILA_UBM` sets Feral's `WARSCAPE::gl_uniform_buffer_mode`, read only in `OPENGL_CONSTANT_BUFFER::update` (`0x33dc770`) on every constant upload to `GL_UNIFORM_BUFFER`. 2 = `glBufferSubData` (loader default), 0 = map, `memcpy`, unmap, 1 = `glBufferData(GL_STATIC_DRAW)`, which re-specifies (orphans) the buffer.
  - `ATTILA_VAB` sets `enable_vertex_attrib_binding`, read once in `OPENGL_RENDER_DEVICE::create_device`.
- **Screening, 1 run each:** UBM 0 31.5 FPS whole run (−30 %, **regression**); VAB 0 44.5 (no gain, worse 1 % lows); UBM 1 47.9 against a baseline of 45.1. That baseline overlapped binary scans on the PC, so it was low.
- **Clean confirmation, 2 runs each, alternating:**

  | Segment | baseline (UBM 2) | UBM 1 |
  |---|---|---|
  | whole run | 49.2 (49.0–49.4) | 48.5 (48.4–48.5), −1.4 % |
  | advance | 51.4 | 47.0 |
  | clash | 35.2 | 36.4 |
  | melee | 34.1 | 33.0 |
  | 1 % low, whole run | 21.3 | 22.9 |

- **Verdict:** keep the loader's defaults (UBM 2, VAB 1). On the AMD driver, map/unmap is much slower and orphaning gains nothing. Configs `gl_ubm0`, `gl_ubm1` and `gl_vab0` stay in `bench.py` for other GPUs (for example NVIDIA, whose GL driver behaves differently).
- **New baseline for features 2–4** (`vfxuser`, same clean session): whole run **49.2**, advance 51.4, clash 35.2, melee 34.1, overview 68.5.

### Feature 3: cheaper effects bookkeeping (done 2026-11-08): no measurable gain, not shipped

- **Analysis** (main thread, baseline profile):
  - `VFX_GROUP_INSTANCE_IMPL::needs_destroy` (`0x34b20e0`, 10.5 % of game code) runs once per group per frame from `VFX_GROUP_IMPL::update`. It answers "group finished (`+8`) and every child finished (child `+0x8a`)", but copies each child's shared pointer (two `lock xadd`) to read one byte, and keeps looping after the answer is known.
  - `VFX_SCENE_NODE::total_drawn_particles` (`0x32fba50`; 6.4 % plus `calculate_estimated_alive_particles` 4.0 % and `get_num_visible_particles` 2.9 % under it) walks every effect and emitter twice per frame (`add_view_instances`, `render`), unless `VFX_DEBUG_FORCE_CPU_SIMULATION` (debug, moves particle simulation to the CPU) is set. Its result sizes the particle draw, so it was not changed. Caching it between the two calls could hand `render` a stale count for views `add_view_instances` skipped; not done.
- **Patch `group_needs_destroy`** (`tools/attila64_patch.py`): same answer in 45 bytes, in place, with no atomics, stopping at the first unfinished child. Tests: no `lock` (the original has it), reads the same fields, one loop with early exits, no calls; shipped bytes match the source; apply/revert. The benchmark runner toggles it per config (`vfxnd`, `CONFIG_FILE_PATCHES`).
- **Result** (`vfxuser` against `vfxnd`, 2 pairs, PC idle):

  | | baseline | patch |
  |---|---|---|
  | whole run | 49.6, 51.1 | 50.0, 51.2 (+0.5 %) |
  | 1 % low | 18.4, 24.4 | 22.6, 24.5 |
  | melee | 34.1, 34.3 | 32.8, 35.1 |

- **Verdict:** within noise. Removing this main-thread work doesn't move the frame rate, because other limits (battle model thread, draw submission, GPU about 20 ms) sit right behind it. The patch stays in the tool but is **not shipped**: `attila64_patch.SHIPPED` lists what the one-click patcher installs (tested: it leaves unshipped patches original), and the game file was reverted to the shipped state.

### Feature 4: skip redundant texture binds (done 2026-11-08): already done by the engine, nothing to change

- `OPENGL_SHADER::set_shader_resources` (`0x33ddd50`) already keeps a cache and skips redundant GL calls:
  - the active texture unit (`+0xf4`), checked before `glActiveTexture`;
  - the texture bound per unit and target (`+0xf8 + unit*36 + target*4`), checked before `glBindTexture`;
  - the sampler uniform (`+0x14`), checked before it is set;
  - each texture's sampler state (`texture+0x58`), checked before `set_sampler_state`.
- Its 8 % is the checks and the walk over the resource lists, not repeated driver calls. No patch made, so no measurement.

### Feature 2: fewer burning-tree effects (done 2026-11-08): no gain, not shipped

- **The burning-tree effect:**
  - `burning_flora` is created only in `TREE_DISPLAY::set_instance_on_fire` (`0xa30fa0`), from the template at `TREE_DISPLAY+0x58` (virtual `+0x18`, arguments 1, 1);
  - it is called from `TREE_DISPLAY::notify(VEGETATION_SET_ON_FIRE_MESSAGE)` (`0xa30dc0`), the display's reaction to the simulation setting a tree on fire;
  - `notify` writes the tree's burn time (`INSTANCE+0x9c`) before the call, and a `false` return is a normal path (it also skips a per-tree fire light at radius 15).
  - Dead ends: `particle_effects` has only a key column, and the tweaker `enable_tree_burn` is never read.
- **Patch `tree_fire_thinning`:** a 23-byte stub in the dead-code cave (`0x50b0c0`) and the call at `0xa30f02` pointed at it. Every second call returns `false`, the others tail-jump to the original. Tests: the call targets the stub, kept trees reach the original, skipped ones return false, the counter is a spare dword, and the stub doesn't overlap the burst stub.
- **Result** (one pair, effect counter on): whole run 53.1 → 52.5, melee 36.0 → 36.4, within noise. The `burning_flora` count stayed at 31,922.
- **Why:** `ATTILA_COUNT_VFX` reports all 36,660 effect instances (31,922 `burning_flora`, 814 `blood_neck_v1`, …) in one burst **during loading**, then 0 during the battle. **The engine pre-allocates an instance pool per effect at load**, sized for the map (`burning_flora`: one per tree), and `set_instance_on_fire` takes from that pool. Thinning reduces pool use, which is small in this battle, not pool size.
- **Verdict:** not shipped, and the game file is reverted. If pool size ever matters (memory), the place to look is where the pool is sized at load, not the fire path.

### BENCH-4 review

| Feature | Baseline | Result | Shipped |
|---|---|---|---|
| 1. GL switches | 49.2 | UBM 0 −30 %, UBM 1 −1.4 %, VAB 0 ±0 | no (defaults are best) |
| 2. Tree-fire thinning | 53.1 | 52.5 (noise); effect pool unchanged | no |
| 3. `needs_destroy` without atomics | 49.6, 51.1 | 50.0, 51.2 (+0.5 %) | no |
| 4. Redundant texture binds | – | already filtered by the engine | nothing to change |

- With the parallel effects updater on (BENCH-3), main-thread effect bookkeeping is no longer what sets the frame rate. Removing pieces of it (feature 3) or reducing effect use (feature 2) doesn't move FPS.
- **The limits now:** the battle model thread (single, about 75 % busy, must stay deterministic for MP), OpenGL draw submission on the main thread, and the GPU (about 20 ms in the melee at 3440x1440, max64).
- **Next real levers:** GPU work (unit LODs, measured +6 % in the melee; grass and trees), or the battle model thread, which is MP-risky.
- Baseline drift over the evening: 49.2 → 51.1 → 53.1 FPS on the same config, as other load on the PC fell. That's why every comparison here is paired in the same session.

## BENCH-5: particle amounts against effect-system overhead (2026-11-09)

Question (user): which particles run, in what amounts, and does reducing them raise FPS? Baseline `vfxuser` (patched file + parallel effects), `field_4v4`, `max64`. One pair per step, same session.

| Config | What | Whole run | Change | Melee |
|---|---|---|---|---|
| `vfxuser` | baseline | 47.7 / 47.6 / 50.0 | | 31.6 / 32.1 / 33.4 |
| `vfxoff` | `VFX_ENABLE false;`: no effect system at all | 58.7 | **+23 %** (advance +40 %, clash +38 %) | 36.1 |
| `fx_blood` | 60 emitters in 14 blood files off | 47.2 | −1 % | 32.3 |
| `fx_fire` | 323 emitters in 69 fire/burn/flame/ember files off | 49.0 | +3 % | 31.7 |
| `fx_smoke` | 125 emitters in 36 smoke files off | 49.2 | +3 % | 31.0 |
| `fx_dust` | 298 emitters in 62 dust/footstep/impact files off | 49.2 | +3 % | 32.0 |
| `fx_all` | **all 1,004 emitters in all 311 effect files off** | 50.6 | **+1 % (noise)** | 35.9 |

- **Particles themselves are nearly free.** With every emitter off, nothing spawns or draws, and FPS is within noise of the baseline. The single-category results are noise too. Reducing particle counts or density won't raise FPS.
- **The cost is the effect system's instance overhead:** `VFX_ENABLE false` gains 23 % while emitters-off gains nothing. `ATTILA_COUNT_VFX` shows 36,660 instances pre-allocated during loading (31,922 `burning_flora`, about 87 %), and the per-frame passes run over them whether or not they emit.
- **The lever is the number of instances,** above all the `burning_flora` pool. It is not created in `TREE_DISPLAY::set_instance_on_fire` (thinning that path changed nothing, BENCH-4) nor in the constructor's per-tree loop `$_11` (`0xa95830`, terrain and scene registration only). **The pool's creator is not located yet.**
- **Effects tweakers found** (settable by name in `user.script.txt`): `VFX_ENABLE`, `VFX_RENDER_PARTICLES`, `VFX_FAR_DISTANCE_CULLING_BIAS` (float at `+0x64`, added to each emitter's far-cull distance in the 5 emitter `update` functions), `VFX_SORT_PARTICLES`, `VFX_DEBUG_SHOW_PARTICLE_COUNT` (on-screen counter), and `VFX_AREA_SCALE_FACTOR` / `VFX_VOLUME_SCALE_FACTOR` (no direct reader found).
- Test packs `src-exp-<blood|fire|smoke|dust|all>` (git-ignored) are built from the vanilla `vfx/*.xml` files with `enable="true"` changed to `enable="false"`.

### BENCH-5 correction: where the effect pools are created (reverse engineering, 2026-11-09)

- **The loader's effect counter counts name registrations, not instances.** `ATTILA_COUNT_VFX` hooks `VFX_SCENE_NODE::register_vfx_internal(name)` (`0x32fdb50`; the loader writes a `jmp` there). That function looks the name up (`get_parsed_vfx_data`, then `get_vfx_by_name_template`), returns the existing template if there is one, and only otherwise registers a new template, capped at 512 (`0x200`).
  - So "31,922 `burning_flora`" means 31,922 lookups of one template, not 31,922 instances. **The earlier reading (one pre-allocated instance per tree) was wrong**, and so was the claim of 36,660 idle instances.
  - The measurements stand: `VFX_ENABLE false` +23 %, every emitter off +1 %. The cause of the 23 % is open again.
- **Callers of `register_vfx_internal`:** `spawn_vfx_instance_internal(name, bool)` (`0x32fdf70`), called from `VFX_IMPL_BASE::notify_particle_spawned` / `notify_particle_died` / `notify_rigidparticle_spawned` / `notify_rigidparticle_died` (child effects spawned by particle events), plus two save paths. No vtable points at it.
- **The real pools, created once per battle scene:**
  1. `VFX_SCENE_NODE::pf_on_post_create` (`0x32feae0`) calls the simulation pipeline at `VFX_SCENE_NODE+0x228` (virtual `+0x18`; `VFX_GPU_SIMULATION_PIPELINE` or `VFX_CPU_SIMULATION_PIPELINE`).
  2. The pipeline's `init(unsigned, unsigned)` calls `VFX_EMITTER_INSTANCE_POOL::init` (`0x34dff40`). That is the shared emitter pool locked by `emitter_pool_lock`, at `node+0x228` → `+8`.
  3. `VFX_SCENE_NODE::scene_created` → `set_quality_level` switches every emitter controller (`update_emitter_controllers_quality_level`) and template (`update_from_quality_variant`) to the quality variant.
- **Sizes are fixed by effects quality, not by the map:**

  | Pool | Level 0 or 1 | Level 2 | Other |
  |---|---|---|---|
  | emitter slots (`max_num_emitter_instances`, `0x32ff8d0`, inlined) | 65,536 | 16,384 | 0 |
  | particles (`max_num_particles`, `0x32ff8f0`) | up to 262,144, or 65,536 | 16,384 or 65,536 (device check) | |

  The pool tracks the lowest and highest slot in use (written by `get_free_instance` at `+0x70` / `+0x74` of its buffer), so slots that are never used are presumably not visited. No evidence that pool size drives per-frame cost.
- **Open:** what the 23 % actually is. Candidates: the work on live effect instances created by game events (hits, missiles, fire, child effects, which exist even with emitters off), `VFX_GROUP_IMPL` updates and render setup. `VFX_SCENE_NODE::total_vfx_instances` / `total_active_vfx_instances` would give live counts, but reading them needs a hook.

## BENCH-6: what in the effect system costs FPS (differential profiles, 2026-11-09)

Method: `python tools/profile64.py <run A> --diff <run B> --windows 3,4,5` ranks the functions whose profile samples fall most between two profiled runs (`ATTILA_PROFILE=1`, the same 30 s windows, a fixed sampling rate).

- **`vfxuser` against `vfxoff`** (`VFX_ENABLE false`), `field_4v4`, `max64`: 48.1 → 57.2 FPS whole run.
  - **The main thread is saturated in both** (77.9 s and 78.9 s of CPU over the three 30 s windows), so FPS follows per-frame main-thread work.
  - **Effect work on the main thread, gone without effects:** `VFX_GROUP_INSTANCE_IMPL::needs_destroy` 438 samples, `VFX_IMPL::total_drawn_particles` 260, `CONTINUOUS_MESH_EMITTER_INSTANCE::calculate_estimated_alive_particles` 175, `EMITTER_INSTANCE::get_num_visible_particles` 162, `VFX_IMPL::update` 83, `VFX_GROUP_IMPL::update` 14, `EFFECTS_DISPLAY::draw` 16. About **1,120 of 8,322 main-thread samples (13.5 %)**, roughly the FPS gap. All of it is per-frame bookkeeping over live effect instances: the clean-up check, plus the particle count walked twice per frame (`add_view_instances`, `render`).
  - **On the workers (not limiting):** effect updates (`update_emitter_data` 223, `VFX_INSTANCE_IMPL::update` 192, `get_position_offset` 71, mesh emitters 77), an effect-driven sound grid (`SOUND_GRID::calculate_city_environments` 184 plus about 110 in grid helpers, `EMITTER_INSTANCE::update_sound` 21), and 111 samples spinning in the `burst_rigid_lock` stub (lock contention among the burst emitters).
  - GPU busy 14.5 → 12.5 ms.
- **Every emitter off (`fx_all`, profiled):** the effect bookkeeping functions don't drop at all, and FPS is unchanged (46.9). Instances still exist and are walked every frame when they emit nothing. **The cost scales with the number of live effect instances, not with particles.**
- **The `needs_destroy` rewrite (`vfxnd`, profiled):** 438 → 242 samples (−45 %). The rest is walking memory over many live instances.
- **Footstep effects off** (`FOOTSTEP_VFX_DISTANCE 0;`, profiled): no change in the bookkeeping or FPS (48.3). Not the source.
- **Effect-spawning data tables** (test packs; `battle_entity_effects_tables` and `projectile_impacts_tables` added to `tools/attila_db_schema.json` from RPFM's schema):
  - `battle_entity_effects` names per-ground terrain effects: `terr_entity_grass_walk`, `_run`, `_impact` per soldier, and `terr_unit_grass_walk`, `_run` per unit, with an `effect_frequency` in v2.
  - `projectile_impacts` (1212's v5, 14 rows) names an effect per surface hit.
  - Missile impacts blanked (`noimpactfx`, profiled): `needs_destroy` 497 → 380 (−24 %), FPS 44.1 against 46.3 (noise). One source among several.
  - Entity effects blanked with empty strings (`noentityfx`): the probe passed, the 4v4 crashed with `c0000005` inside the loader's audio mixing (`attila64.exe+0x17ab0`, under Wwise `Fixed_I16_NChan`), probably unrelated. Not measured yet.
- **Conclusion so far:** no single effect type dominates. The main-thread cost is the per-frame bookkeeping over all live instances from many sources. The fix therefore goes into the bookkeeping, not into one effect type:
  - `needs_destroy` without atomics and with an early exit (`group_needs_destroy`);
  - **`particle_count_cache`:** `render_particles(ctx, view, count, bool)` needs the particle total, so its value can't change. But the total only changes when the simulation steps, and it is walked twice per frame. The patch caches it per effect node, clears it in a stub on `update_simulation_internal`'s only call (`0x32fc70a`), and recomputes on the first call after (`total_drawn_particles` calls at `0x32fd01c` and `0x32fd0ac`). Stubs at `0x50b0e0` in the dead-code cave; data at `0x527cb0c`–`0x527cb1f`.
- **Both bookkeeping fixes together (`vfxfix`: `group_needs_destroy` + `particle_count_cache`), unprofiled:**

  | Segment | baseline | `vfxfix` |
  |---|---|---|
  | whole run | 51.3 | **54.9 (+7 %)** |
  | advance | 51.6 | 59.8 (+16 %) |
  | clash | 38.0 | 40.6 |
  | melee | 32.8 | 35.5 (+8 %) |
  | overview | 71.9 | 76.8 |

  CPU busy 19.4 → 18.1 ms, GPU 13.8 → 13.1 ms. A second `vfxfix` run reached 53.8. Its paired baseline run was stopped when Claude Code ran short of memory, so the confirmation is incomplete. Cache alone (`vfxpc`): 51.4, one run. **Not shipped until confirmed.**
- **Crashes with the loader's profiler on:** three runs (`noentityfx` in battle, `vfxfix` twice during loading) crashed with `c0000005` at `attila64.exe+0x17ab0`, the loader's audio code under the Wwise mixer (`Fixed_I16_NChan`, a 1,024-sample buffer read past a mapped block). All three had `ATTILA_PROFILE=1`. Without the profiler, `vfxfix` and `vfxpc` ran clean (3 runs). Probably a loader race between its thread-sampling profiler and the audio thread, not caused by the patches. The loader references nothing in the cache's data range (`0x527cb0c`–`0x527cb1f`).
- **Confirmation (second pair, unprofiled):** baseline 52.3 → `vfxfix` 55.0 whole run (+5 %); advance 51.9 → 58.8 (+13 %), clash 36.7 → 41.3 (+13 %), melee 36.4 → 36.5, overview 73.3 → 75.9. Two pairs: **about +6 % whole run, +13–16 % in the advance.** All four unprofiled `vfxfix` runs completed without a crash.
- **Shipped (2026-11-09):** `group_needs_destroy` and `particle_count_cache` are in `attila64_patch.SHIPPED` with the two locks, so the one-click patcher installs all four. This replaces the BENCH-4 verdict on `group_needs_destroy` (no gain on its own; it shows up together with the cache). The `.exe` is rebuilt and the installed game file updated.
- **What remains of the effects cost:** `needs_destroy` at about half its cost and one particle walk per frame. Both scale with the number of live effect instances; making them O(active) needs engine data-structure changes. GPU busy fell about 0.5–0.7 ms with the fix.

## BENCH-AI: unattended campaign AI tests (TWASE campaign AI hooks, 2026-11-09)

- **Status:** PROBE PASSES unattended (2026-11-09 17:08, after the panel handling below); full set running | Confidence: MEDIUM
- **Goal (user, 2026-11-09):** run every in-game test of the TWASE campaign AI hooks (attila-strategist `notes/roadmap.md`, Phase 0) without anyone at the PC.
- **Run:** `python tools/aibench.py --scenario probe` first (about 10 minutes: launch, load, 2 turns, quit), then `python tools/aibench.py --scenario all --turns 6` (six launches, about 1–2 h). Single tests: `goals`, `determinism`, `overhead`, `protect`, `freeze`. Results: `build/aibench/<stamp>_<scenario>/summary.md`, with each run's `twase_aitest.log`, marks and TWASE log. Analysis tests: `python -m unittest tools/test_aibench.py`.
- **How:** `aibench.py` reuses `bench.py`'s rig paths, process checks and raw command line. It installs the built TWASE (`TWASE/build/windows/x86/release`, refused without the hooks) and the rig mod `TWASE/tests/rig/twase_aitest` as a loose mod (TWASE `auto_load_mods`), parks the other loose mods (`zz_apidump`, `zz_ctxprobe`), writes a plan file (`twase_aitest_plan.txt`), and starts Host with the rig's `used_mods.txt` minus the tracer and test-trigger packs plus `game_startup_mode campaign_load "<save>"` (the form Runcher uses; if it fails the runner tries the name without `.save`, then the full path, and remembers what worked in `build/aibench/launch_form.txt`). Every change is recorded in `build/aibench/backup/manifest.json` before it's made and put back afterwards, also on the next start after a crash of the runner. The rig's autosave is restored too.
- **Start save:** `twase_aibench_start.save` in the rig's sandboxed save folder, copied once from `--save` (default: the rig's SP `auto_save.save`). All runs load the same save, so they can be compared.
- **Autopilot (in the rig mod, only with the plan file):** starts on the first tick (a loaded save fires no `FactionTurnStart`), ends the player's turn 2 s after each turn start with `cm:end_turn(true)` (1212's ironman call) or `game_interface:end_turn()`, presses `button_autoresolve`, `button_dismiss`, `button_continue`, `button_close`, `button_ok` when visible (every 3 s, each press logged), and after 4 minutes without the turn coming back logs the visible UI tree once and asks again. It quits with `CliExecute("quit")` after the planned turns. The runner kills the game after 15 minutes without progress, or 2 minutes after `done`.
- **Runs and tests:** `base_a`, `base_b` (handlers set, returning nil), `nogoal` (goal handler unset), `protect` (`base_a`'s most attacked AI faction, by AI deal-path wars, protected), `freeze` (the AI faction with the most armies set to `DO_NOTHING`). Verdicts: probe; 0.3 goals (owner key empty < 1 %, generator 1 and 17 targets empty < 5 %); determinism (`base_a` and `base_b` give the same `declare_war` list); overhead (`nogoal` gives the same wars as `base_a`, so a nil-returning handler changes nothing, plus AI turn seconds); 0.2 protect (PASS: no AI deal-path war on the protected faction; PARTIAL: fewer); 0.1 freeze (no frozen character moved, no units gained).
- **Probe findings (2026-11-09, start save: Sicily, turn 1):** `campaign_load "twase_aibench_start.save"` works (first form tried); the rig's autosave loads with its packs; `cm:end_turn(true)` from a timer ends the turn; `CliExecute("quit")` quits. Turn 1's AI phase takes about 18 s, turn 2's 60–240 s (1212's turn-2 events). Each turn opens event messages that wait for the player (`events` panel, red triangle in the feed); the autopilot presses `events/button_accept`. 2,497 goals reach the handler on turn 1, none with an empty owner or target key.
- **Panels that wait for the player (rig, 2026-11-09), and what the autopilot presses:** War Declared and other event messages: `events/button_set/accept/button_accept`; dilemmas (1212's "Wrath of the Innocent", "Defamation"): `events/event_dilemma/.../choice_button`, the first one; AI deal offers: `diplomacy_dropdown/offers_panel/button_set2/button_cancel` (declined); diplomacy notices: `.../button_set3/button_accept`; unread messages that require a response (the events tab's `notification` in state `requires_response`): opened one at a time from `events_dropdown/.../list_box`. Press by exact path with `SimulateLClick`: a plain `Find("button_accept")` on the events panel returns the hidden dilemma layout's button, and `SimulateClick` on the right one did nothing. The end turn is asked for again every 15 s while no panel is open: after a panel the game can sit idle with `ai_turns` showing.
- **Mistakes made on the way (don't repeat):** vanilla `add_callback` reuses numeric timer ids, so another script's trigger fires your callback early; use your own `add_time_trigger` ids (strings). Don't drop "duplicate" timer calls without rescheduling: that killed the autopilot's heartbeat. The runner's verdicts ignore TWASE's "Could not detach the hook" error, logged on every self-quit. `scripting.m_root` is already a `UIComponent`; wrapping it again (`UIComponent(scripting.m_root)`) gives a bad pointer and crashes the game in `UIComponent::Visible` (RVA `0x13A8B50`). `os.clock()` is CPU time and runs slow while the game idles; use `os.time()`. During the AI's turn `cm:model():turn_number()` can return a non-number. A long AI turn is not a hang: the autopilot now tells them apart by `whose_turn_is_it()` 30 s after asking. The war handler's caller is the return address: `0xC6DD74` for a deal (call at `0xC6DD6F`), `0xADD2A0` for a command.
