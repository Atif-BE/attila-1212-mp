#!/usr/bin/env python3
"""Unattended battle benchmarks on the one-PC rig's Host copy, with PresentMon frame capture.

Usage:
  python tools/bench.py [--bench prag_siege] [--config base --config rebirth ...] [--runs 3] [--profile max] [--shots 3]

Each run starts C:\\AttilaTest\\Host\\Attila.exe straight into a benchmark battle from gen_bench.py
(game_startup_mode battle <xml>), with the config's packs given as mod lines on the command line. The battle
script flies a fixed camera path and quits the game. PresentMon records every frame; the script's segment
markers (bench_marks.txt) are timestamped on the same performance counter. Configs alternate run by run.
Results: build/bench/<timestamp>/ (per-run JSON, PresentMon CSV, summary.md). Findings: notes/performance/benchmarks.md.
Needs: build/!!1212ad_bench.pack (gen_bench.py + packtool build), PresentMon in C:\\Tools\\PresentMon.
"""
import argparse, csv, datetime, glob, json, os, shutil, statistics, subprocess, sys, threading, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GAME = r"C:\AttilaTest\Host"
MAIN = r"D:\SteamLibrary\steamapps\common\Total War Attila"
G64 = os.path.join(MAIN, "attila64")  # Sol Invictus' Attila 64-bit beta: Feral's 64-bit Linux game run on Windows (OpenGL); needs Steam running
BUILDS = {  # exe, working folder, process name, marker files, preferences file
    "32": (os.path.join(GAME, "Attila.exe"), GAME, "Attila.exe",
           (r"C:\Sandbox\Atif\Attila1\drive\C\AttilaTest\Host\bench_marks.txt", os.path.join(GAME, "bench_marks.txt")),  # Host runs in Sandboxie box Attila1
           r"C:\Sandbox\Atif\Attila1\user\current\AppData\Roaming\The Creative Assembly\Attila\scripts\preferences.script.txt"),
    "64": (os.path.join(G64, "attila64.exe"), G64, "attila64.exe",
           (os.path.join(G64, "bench_marks.txt"), os.path.join(MAIN, "bench_marks.txt"), os.path.join(G64, "Attila", "bench_marks.txt")),
           os.path.join(os.path.expanduser("~"), "attila64_home", ".Creative Assembly", "Attila", "scripts", "preferences.script.txt")),
}
WORKSHOP = r"D:\SteamLibrary\steamapps\workshop\content\325610"
PRESENTMON = r"C:\Tools\PresentMon\PresentMon-2.6.0-x64.exe"
PROFILES = os.path.join(ROOT, "tools", "bench_profiles")  # <name>.script.txt: max = every graphics setting at maximum, 3440x1440 (default, user 2026-11-08); player = main install; rig_low = the rig's 1280x720
BENCH_PACK = "!!1212ad_bench.pack"
PACKS_1212 = ["!1212ad_mp_fixes.pack", "!1212ad_performance_lods_1.pack", "!1212ad_performance_lods_2.pack",
              "1212scripts-24.11.26-0.0.1.pack", "Custom cities beta.pack", "1212compbuild-25.11.26.pack",
              "1212startpos-25.11.26.pack", "1212compbuild_v2.pack", "1212models1_v2.pack",
              "1212models2.pack", "1212models3.pack", "1212models4.pack", "1212models5.pack", "1212models6.pack",
              "1212models7.pack", "1212models8.pack", "1212models9.pack"]
CONFIGS = {  # packs loaded above 1212 and Sol's packs; each must be in the Host data folder or a workshop folder
    "base": [],
    "rebirth": ["!!1212ad_mp_desync_fixes.pack"],
    "building_lods": ["!!1212ad_mp_building_lods.pack"],
    "unit_lods": ["!!1212ad_mp_unit_lods.pack"],
    "noflora": ["!!1212ad_exp_noflora.pack"],  # experiment: burning_flora emitters off (src-exp-noflora, git-ignored)
    "vfxpar": [],  # experiment: parallel VFX instance update, see CONFIG_ENV
    "vfxline": [],  # the same, switched on by name in the startup script (CONFIG_LINES) instead of ATTILA_POKE
    "vfxuser": [],  # the same, switched on in the 64-bit user.script.txt, the way players get it (CONFIG_USER_LINES)
    "gl_ubm0": [],  # vfxuser + shader constants uploaded by map/memcpy/unmap (ATTILA_UBM=0; loader default 2 = glBufferSubData)
    "gl_ubm1": [],  # vfxuser + shader constants re-specified with glBufferData (ATTILA_UBM=1)
    "gl_vab0": [],  # vfxuser + no GL_ARB_vertex_attrib_binding (ATTILA_VAB=0; loader default 1)
    "vfxnd": [],  # vfxuser + game-file patch group_needs_destroy (CONFIG_FILE_PATCHES)
    "vfxtree": [],  # vfxuser + game-file patch tree_fire_thinning
    "vfxoff": [],  # vfxuser + VFX_ENABLE false: no effects at all (ceiling for particle reductions)
    "fx_blood": ["!!1212ad_exp_blood.pack"],  # vfxuser + every blood effect emitter off (test pack src-exp-blood, git-ignored)
    "fx_fire": ["!!1212ad_exp_fire.pack"],  # vfxuser + every fire effect emitter off (test pack src-exp-fire, git-ignored)
    "fx_smoke": ["!!1212ad_exp_smoke.pack"],  # vfxuser + every smoke effect emitter off (test pack src-exp-smoke, git-ignored)
    "fx_dust": ["!!1212ad_exp_dust.pack"],  # vfxuser + every dust effect emitter off (test pack src-exp-dust, git-ignored)
    "fx_all": ["!!1212ad_exp_all.pack"],  # vfxuser + every emitter in every effect file off (effect instances still exist)
    "nofoot": [],  # vfxuser + FOOTSTEP_VFX_DISTANCE 0: no footstep effects
    "vfxfix": [],  # vfxuser + group_needs_destroy + particle_count_cache (main-thread effect bookkeeping)
    "vfxpc": [],  # vfxuser + particle_count_cache only
    "noentityfx": ["!!1212ad_exp_noentityfx.pack"],  # vfxuser + battle_entity_effects with every terrain effect name blank
    "noimpactfx": ["!!1212ad_exp_noimpactfx.pack"],  # vfxuser + projectile_impacts with every effect name blank
}
PARALLEL = ["VFX_PARALLEL_UPDATER true;"]
CONFIG_USER_LINES = {  # 64-bit only: lines written to user.script.txt for the run (the file is put back afterwards)
    "vfxuser": PARALLEL, "gl_ubm0": PARALLEL, "gl_ubm1": PARALLEL, "gl_vab0": PARALLEL, "vfxnd": PARALLEL, "vfxtree": PARALLEL,
    "vfxoff": PARALLEL + ["VFX_ENABLE false;"],
    "fx_blood": PARALLEL, "fx_fire": PARALLEL, "fx_smoke": PARALLEL, "fx_dust": PARALLEL, "fx_all": PARALLEL,
    "nofoot": PARALLEL + ["FOOTSTEP_VFX_DISTANCE 0;"],
    "noentityfx": PARALLEL, "noimpactfx": PARALLEL, "vfxfix": PARALLEL, "vfxpc": PARALLEL,
}
OPTIONAL_FILE_PATCHES = ["group_needs_destroy", "tree_fire_thinning", "particle_count_cache"]  # 64-bit only: applied for the configs that list them, reverted for all others
CONFIG_FILE_PATCHES = {
    "vfxnd": ["group_needs_destroy"],
    "vfxtree": ["tree_fire_thinning"],
    "vfxfix": ["group_needs_destroy", "particle_count_cache"],
    "vfxpc": ["particle_count_cache"],
}


def set_file_patches(config):
    import attila64_patch
    wanted = CONFIG_FILE_PATCHES.get(config, [])
    attila64_patch.apply(attila64_patch.GAME_ELF, [p for p in OPTIONAL_FILE_PATCHES if p in wanted])
    attila64_patch.revert(attila64_patch.GAME_ELF, [p for p in OPTIONAL_FILE_PATCHES if p not in wanted])
    return {n: s for n, s in attila64_patch.status(attila64_patch.GAME_ELF).items()}
CONFIG_LINES = {  # script commands added before game_startup_mode (tweakers can be set by name)
    "vfxline": ["VFX_PARALLEL_UPDATER true"],
}
CONFIG_ENV = {  # 64-bit only: loader variables per config (ATTILA_POKE=<hex address>:<byte>, in the game's data area 0x4c00000-0x527ffff)
    "vfxpar": {"ATTILA_POKE": "526f272:1"},  # tweaker VFX_PARALLEL_UPDATER (bool at +0x62 of 0x526f210): VFX_IMPL::update runs instances on TBB workers
    "gl_ubm0": {"ATTILA_UBM": "0"}, "gl_ubm1": {"ATTILA_UBM": "1"}, "gl_vab0": {"ATTILA_VAB": "0"},  # Feral's GL settings gl_uniform_buffer_mode / enable_vertex_attrib_binding
}


def find_pack(name, build):
    data = os.path.join(GAME if build == "32" else MAIN, "data")
    if os.path.exists(os.path.join(data, name)):
        return None
    if build == "64" and os.path.exists(os.path.join(ROOT, "build", name)):
        return os.path.join(ROOT, "build").replace("\\", "/")
    hits = glob.glob(os.path.join(WORKSHOP, "*", name))
    if not hits:
        raise SystemExit(f"{name}: not in {data} or any workshop folder")
    return os.path.dirname(hits[0]).replace("\\", "/")


EXTRA_MARKS = (r"C:\Users\Public\bench_marks_abs.txt", r"C:\Users\Public\bench_marks_win.txt")  # absolute paths the probe also tries


def game_args(config, bench, build):
    packs = [BENCH_PACK] if bench == "probe" else [BENCH_PACK, *CONFIGS[config], *PACKS_1212]
    dirs = []
    for p in packs:
        d = find_pack(p, build)
        if d and d not in dirs:
            dirs.append(d)
    city = bench.split("_")[0]
    extra = [f"{c};" for c in CONFIG_LINES.get(config, [])]
    if build == "64":
        dirs.insert(0, os.path.join(G64, "packs").replace("\\", "/"))
        packs = [*packs, "attila_8player_lobby.pack", "attila_8v8_battle.pack"]
    return " ".join([*(f'add_working_directory "{d}";' for d in dirs), *(f'mod "{p}";' for p in packs), *extra,
                     f'game_startup_mode battle "script/benchmarks/mk1212_{city}/{bench}.xml";', "exit_after_battle true;"])


def working_set_mb(proc="Attila.exe"):
    out = subprocess.run(["tasklist", "/fi", f"imagename eq {proc}", "/fo", "csv", "/nh"], capture_output=True, text=True).stdout
    total = 0
    for row in csv.reader(out.splitlines()):
        if len(row) >= 5 and row[0].lower() == proc.lower():
            total += int(row[4].replace("K", "").replace(".", "").replace(",", "").replace("\xa0", "").strip() or 0)
    return total // 1024


def screenshot(path):
    ps = ("Add-Type -AssemblyName System.Windows.Forms,System.Drawing;"
          "$b=[System.Windows.Forms.SystemInformation]::VirtualScreen;"
          "$m=[System.Drawing.Bitmap]::new($b.Width,$b.Height);$g=[System.Drawing.Graphics]::FromImage($m);"
          "$g.CopyFromScreen($b.Left,$b.Top,0,0,$m.Size);"
          "$s=[System.Drawing.Bitmap]::new($m,[int]($b.Width/3),[int]($b.Height/3));"
          f"$s.Save('{path}',[System.Drawing.Imaging.ImageFormat]::Png)")
    subprocess.run(["powershell", "-NoProfile", "-Command", ps], capture_output=True)


def parse_prefs(data):
    out = {}
    for part in data.decode("utf-8", "replace").replace("#", "\n").splitlines():
        bits = part.strip().rstrip(";").split(None, 1)
        if len(bits) == 2 and (bits[0].startswith("gfx_") or bits[0] in ("x_res", "y_res")) and not bits[1].startswith("<"):
            out[bits[0]] = bits[1].strip().rstrip(";").strip()
    return out


def settings_drift(wanted, written):
    w, g = parse_prefs(wanted), parse_prefs(written)
    return {k: [w[k], g.get(k)] for k in w if k not in ("gfx_first_run", "gfx_gpu") and g.get(k) != w[k]}


def run_once(config, bench, out_dir, timeout, shots, profile, build="32", env=None):
    file_patches = set_file_patches(config) if build == "64" else None
    if file_patches:
        print(f"  game file patches: {file_patches}", flush=True)
    user_script = os.path.join(os.path.dirname(BUILDS[build][4]), "user.script.txt")
    user_own = open(user_script, "rb").read() if os.path.exists(user_script) else None
    if CONFIG_USER_LINES.get(config):
        with open(user_script, "ab") as f:
            f.write(("\r\n" + "\r\n".join(CONFIG_USER_LINES[config]) + "\r\n").encode())
    try:
        return _run_once_prefs(config, bench, out_dir, timeout, shots, profile, build, env)
    finally:
        if user_own is None:
            if os.path.exists(user_script):
                os.remove(user_script)
        else:
            with open(user_script, "wb") as f:
                f.write(user_own)


def _run_once_prefs(config, bench, out_dir, timeout, shots, profile, build="32", env=None):
    prefs = BUILDS[build][4]
    own = None
    if os.path.exists(prefs):
        with open(prefs, "rb") as f:
            own = f.read()
    with open(os.path.join(PROFILES, f"{profile}.script.txt"), "rb") as f:
        wanted = f.read()
    os.makedirs(os.path.dirname(prefs), exist_ok=True)
    with open(prefs, "wb") as f:
        f.write(wanted)
    try:
        result = _run_once(config, bench, out_dir, timeout, shots, build, env or {})
        written = sorted(glob.glob(os.path.join(out_dir, "preferences_written_*.script.txt")))
        result["settings_written_by_game"] = len(written)
        result["settings_drift"] = settings_drift(wanted, open(written[-1], "rb").read()) if written else {}
    finally:
        os.makedirs(out_dir, exist_ok=True)
        if os.path.exists(prefs):
            shutil.copy(prefs, os.path.join(out_dir, "preferences_after.script.txt"))
        if own is None:  # the game rewrites its preferences at exit; the install keeps its own
            os.remove(prefs)
        else:
            with open(prefs, "wb") as f:
                f.write(own)
    result["profile"] = profile
    result["build"] = build
    with open(os.path.join(out_dir, "result.json"), "w", encoding="utf-8") as f:
        json.dump(result, f, indent=1)
    return result


def _run_once(config, bench, out_dir, timeout, shots, build, extra_env):
    exe, cwd, proc, marks_files, prefs = BUILDS[build]
    prefs_stamp = os.stat(prefs).st_mtime_ns if os.path.exists(prefs) else None
    zero_reads = 0
    os.makedirs(out_dir, exist_ok=True)
    if working_set_mb() or working_set_mb("attila64.exe"):
        raise SystemExit("another Attila is running; close it first")
    marks_files = (*marks_files, *EXTRA_MARKS)
    for m in marks_files:
        if os.path.exists(m):
            os.remove(m)
    csv_path = os.path.join(out_dir, "presentmon.csv")
    pm = subprocess.Popen([PRESENTMON, "--no_console_stats", "--qpc_time_ms", "--session_name", "bench",
                           "--stop_existing_session", "--process_name", proc, "--output_file", csv_path],
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    time.sleep(2)
    t_launch = time.perf_counter() * 1000
    args = game_args(config, bench, build)
    if build == "32":
        subprocess.Popen(f'"{exe}" {args}', cwd=cwd)  # raw line: list form would quote it
    else:
        script = os.path.join(ROOT, "build", "bench_args_64.txt")  # the game opens each word of ATTILA_ARGS as a script file, so the commands go in one (path without spaces)
        if " " in script:
            raise SystemExit(f"{script}: the 64-bit game splits ATTILA_ARGS on spaces; move the repo to a path without spaces")
        with open(script, "w", encoding="utf-8") as f:
            f.write("\n".join(c.strip() + ";" for c in args.split(";") if c.strip()) + "\n")
        env = dict(os.environ, ATTILA_ARGS=script.replace("\\", "/") + ";", ATTILA_NO_PICKER="1", ATTILA_NO_MODS="1", **{**CONFIG_ENV.get(config, {}), **extra_env})
        subprocess.Popen([exe], cwd=cwd, env=env)
    with open(os.path.join(out_dir, "args.txt"), "w", encoding="utf-8") as f:
        f.write(args + "\n" + json.dumps(extra_env) + "\n")
    marks, seen, peak, next_ws, exited, source, warned = [], 0, 0, 0, False, None, False
    time.sleep(3)
    while True:
        now = time.perf_counter() * 1000
        el = (now - t_launch) / 1000
        for m in marks_files:
            if os.path.exists(m) and source in (None, m):
                source = m
                with open(m, encoding="utf-8", errors="replace") as f:
                    lines = [l.rstrip("\n").split("\t")[-1] for l in f if l.strip()]
                for label in lines[seen:]:
                    marks.append((label, now))
                    if shots and label not in ("start", "end"):
                        shot = os.path.join(out_dir, f"{len(marks):02d}_{label}.png")
                        threading.Timer(shots, screenshot, (shot,)).start()  # off the polling loop, so mark times stay exact
                seen = len(lines)
        if el >= next_ws:
            ws = working_set_mb(proc)
            stamp = os.stat(prefs).st_mtime_ns if os.path.exists(prefs) else None
            if stamp != prefs_stamp and stamp is not None:  # the game writes the settings it actually uses
                prefs_stamp = stamp
                n_written = len(glob.glob(os.path.join(out_dir, "preferences_written_*.script.txt"))) + 1
                shutil.copy(prefs, os.path.join(out_dir, f"preferences_written_{n_written:02d}.script.txt"))
                print(f"  game wrote its settings at {el:.0f} s", flush=True)
            zero_reads = zero_reads + 1 if ws == 0 else 0
            if zero_reads >= 3 and el > 10:  # one empty tasklist read under load is not an exit
                exited = True
                break
            peak, next_ws = max(peak, ws), el + 2
        if not marks and el > 300 and not warned:
            print("  no marker after 300 s: the battle may not have started, or the marker file is not reaching us; waiting for --timeout", flush=True)
            warned = True
        if el > timeout:
            print("  timeout, killing the game", flush=True)
            subprocess.run(["taskkill", "/f", "/im", proc], capture_output=True)
            break
        time.sleep(0.05)
    time.sleep(2)
    subprocess.run([PRESENTMON, "--session_name", "bench", "--terminate_existing_session"], capture_output=True)
    try:
        pm.wait(10)
    except subprocess.TimeoutExpired:
        pm.kill()
    result = {"config": config, "bench": bench, "exited_by_itself": exited, "peak_working_set_mb": peak,
              "marks": [(l, round(t - t_launch)) for l, t in marks],
              "load_s": round((marks[0][1] - t_launch) / 1000, 1) if marks else None,
              "notes": [l for l, _ in marks if l.startswith("#")],
              "marker_file": source, "marker_files_written": [m for m in marks_files if os.path.exists(m)],
              "segments": segment_stats(csv_path, marks, proc)}
    if build == "64" and os.path.exists(os.path.join(cwd, "attila64_log.txt")):
        shutil.copy(os.path.join(cwd, "attila64_log.txt"), out_dir)
        for prof in glob.glob(os.path.join(cwd, "attila64_profile_*.txt")) + glob.glob(os.path.join(MAIN, "attila64_profile_*.txt")):
            shutil.move(prof, os.path.join(out_dir, os.path.basename(prof)))
        with open(os.path.join(cwd, "attila64_log.txt"), encoding="utf-8", errors="replace") as f:
            log = f.read().splitlines()
        bad = [l.strip() for l in log if l.startswith("fopen failed:") and ("bench_args_64" in l or "game_startup_mode" in l)]
        if bad:
            result["launch_error"] = bad
            print(f"  LAUNCH ERROR: the game could not read the benchmark commands: {bad}", flush=True)
        crash = [l.strip() for l in log if l.startswith("CRASH")]
        if crash:
            result["crash"] = crash
    labels = [l for l, _ in marks]
    if marks and "end" not in labels:
        result.setdefault("crash", []).append(f"no end marker; last segment {labels[-1]}")
    if result.get("crash"):
        print(f"  CRASHED: {result['crash']}", flush=True)
    with open(os.path.join(out_dir, "result.json"), "w", encoding="utf-8") as f:
        json.dump(result, f, indent=1)
    return result


def num(v):
    try:
        return float(v)
    except (TypeError, ValueError):
        return None


def frame_stats(frames):
    ft = [f["ft"] for f in frames if f["ft"]]
    if len(ft) < 10:
        return None
    s = sorted(ft)
    p99 = s[int(len(s) * 0.99) - 1]
    worst = s[int(len(s) * 0.99):] or s[-1:]
    gpu = [f["gpu"] for f in frames if f["gpu"] is not None]
    cpu = [f["cpu"] for f in frames if f["cpu"] is not None]
    return {"frames": len(ft), "avg_fps": round(1000 * len(ft) / sum(ft), 1), "low1_fps": round(1000 / statistics.mean(worst), 1),
            "p99_ms": round(p99, 2), "gpu_busy_ms": round(statistics.mean(gpu), 2) if gpu else None,
            "cpu_busy_ms": round(statistics.mean(cpu), 2) if cpu else None}


def segment_stats(csv_path, marks, proc="Attila.exe"):
    if not os.path.exists(csv_path) or not marks:
        return {}
    with open(csv_path, encoding="utf-8-sig") as f:
        rows = list(csv.DictReader(f))
    tcol = next((c for c in rows[0] if "QPC" in c or c == "TimeInMs"), None) if rows else None
    frames = [{"t": num(r[tcol]), "ft": num(r["MsBetweenPresents"]), "gpu": num(r.get("MsGPUBusy")), "cpu": num(r.get("MsCPUBusy"))}
              for r in rows if (r.get("Application") or "").lower() == proc.lower() and num(r.get(tcol)) is not None]
    bounds = [(l, t) for l, t in marks if l != "start" and not l.startswith("#")]
    out = {}
    for i, (label, t0) in enumerate(bounds):
        if label == "end":
            break
        t1 = bounds[i + 1][1] if i + 1 < len(bounds) else t0 + 60000
        st = frame_stats([f for f in frames if t0 + 500 <= f["t"] < t1])  # skip the camera cut
        if st:
            out[label] = st
    start = next((t for l, t in marks if l == "start"), None)
    end = next((t for l, t in marks if l == "end"), None)
    if start and end:
        out["ALL"] = frame_stats([f for f in frames if start <= f["t"] < end])
    return out


def summary(results):
    lines = []
    segs = []
    for r in results:
        for s in r["segments"]:
            if s not in segs:
                segs.append(s)
    for seg in segs:
        lines.append(f"\n### {seg}\n\n| config | runs | avg FPS | 1 % low FPS | p99 ms | GPU busy ms | CPU busy ms |\n|---|---|---|---|---|---|---|")
        for cfg in dict.fromkeys(r["config"] for r in results):
            vals = [r["segments"][seg] for r in results if r["config"] == cfg and r["segments"].get(seg)]
            if not vals:
                continue
            med = lambda k: statistics.median(v[k] for v in vals if v[k] is not None) if any(v[k] is not None for v in vals) else float("nan")
            spread = lambda k: f" ({min(v[k] for v in vals)}–{max(v[k] for v in vals)})" if len(vals) > 1 else ""
            lines.append(f"| {cfg} | {len(vals)} | {med('avg_fps'):.1f}{spread('avg_fps')} | {med('low1_fps'):.1f} | {med('p99_ms'):.2f} | {med('gpu_busy_ms'):.2f} | {med('cpu_busy_ms'):.2f} |")
    lines.append("\n| run | config | load s | peak MB | exited by itself | crashed |\n|---|---|---|---|---|---|")
    for i, r in enumerate(results, 1):
        lines.append(f"| {i} | {r['config']} | {r['load_s']} | {r['peak_working_set_mb']} | {r['exited_by_itself']} | {'; '.join(r.get('crash') or []) or 'no'} |")
    return "\n".join(lines)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--bench", default="prag_siege")
    ap.add_argument("--config", action="append", choices=sorted(CONFIGS))
    ap.add_argument("--runs", type=int, default=1)
    ap.add_argument("--profile", default="max", choices=sorted(f[:-len(".script.txt")] for f in os.listdir(PROFILES) if f.endswith(".script.txt")),
                    help="graphics settings for the run (tools/bench_profiles); the rig's own are put back afterwards")
    ap.add_argument("--timeout", type=int, default=480)
    ap.add_argument("--build", default="32", choices=sorted(BUILDS), help="32: the rig's Host copy (default); 64: the Attila 64-bit beta on the main install")
    ap.add_argument("--env", action="append", default=[], metavar="NAME=VALUE", help="64-bit only: extra loader variables, e.g. ATTILA_FPS_CAP=0")
    ap.add_argument("--shots", type=int, default=0, help="screenshot N s after each segment starts (visual check of the camera path; perturbs timing)")
    a = ap.parse_args(argv)
    configs = a.config or ["base"]
    pack = os.path.join(GAME, "data", BENCH_PACK) if a.build == "32" else os.path.join(ROOT, "build", BENCH_PACK)
    env = dict(e.split("=", 1) for e in a.env)
    for exe, what in ((PRESENTMON, "PresentMon"), (pack, "the bench pack (gen_bench.py, packtool build)"), (BUILDS[a.build][0], "the game")):
        if not os.path.exists(exe):
            raise SystemExit(f"missing {what}: {exe}")
    if working_set_mb() or working_set_mb("attila64.exe"):
        raise SystemExit("another Attila is running; close it first (it shares the GPU and PresentMon would see it)")
    stamp = datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
    base = os.path.join(ROOT, "build", "bench", f"{stamp}_{a.bench}_{a.profile}" + ("_64" if a.build == "64" else ""))
    results = []
    for run in range(a.runs):
        for cfg in configs:
            n = len(results) + 1
            print(f"run {n}: {cfg} / {a.bench}", flush=True)
            r = run_once(cfg, a.bench, os.path.join(base, f"{n:02d}_{cfg}"), a.timeout, a.shots, a.profile, a.build, env)
            print(f"  marker file {r.get('marker_file')}, notes {r.get('notes')}, settings the game changed: {r.get('settings_drift')}", flush=True)
            print(f"  load {r['load_s']} s, peak {r['peak_working_set_mb']} MB, exited by itself: {r['exited_by_itself']}, "
                  f"all: {r['segments'].get('ALL')}", flush=True)
            results.append(r)
    text = f"# {a.bench}, profile {a.profile}, {a.build}-bit, {stamp}\n" + (f"loader variables: {env}\n" if env else "") + summary(results)
    with open(os.path.join(base, "summary.md"), "w", encoding="utf-8") as f:
        f.write(text + "\n")
    print(text)
    print(f"\nresults: {base}")


if __name__ == "__main__":
    main()
