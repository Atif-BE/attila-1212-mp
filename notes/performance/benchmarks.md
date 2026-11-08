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
