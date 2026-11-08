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
import argparse, csv, datetime, glob, json, os, statistics, subprocess, sys, threading, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GAME = r"C:\AttilaTest\Host"
WORKSHOP = r"D:\SteamLibrary\steamapps\workshop\content\325610"
PRESENTMON = r"C:\Tools\PresentMon\PresentMon-2.6.0-x64.exe"
MARKS = (r"C:\Sandbox\Atif\Attila1\drive\C\AttilaTest\Host\bench_marks.txt", os.path.join(GAME, "bench_marks.txt"))  # Host runs in Sandboxie box Attila1
PREFS = r"C:\Sandbox\Atif\Attila1\user\current\AppData\Roaming\The Creative Assembly\Attila\scripts\preferences.script.txt"  # the Host's own (sandboxed) graphics settings
PROFILES = os.path.join(ROOT, "tools", "bench_profiles")  # <name>.script.txt: max = every graphics setting at maximum, 3440x1440 (default, user 2026-11-08); player = main install; rig_low = the rig's 1280x720
BENCH_PACK = "!!1212ad_bench.pack"
PACKS_1212 = ["!1212ad_mp_fixes.pack", "!1212ad_performance_lods_1.pack", "!1212ad_performance_lods_2.pack",
              "1-1212scripts.pack", "Custom cities beta.pack", "1212compbuild_v2.pack", "1212models1_v2.pack",
              "1212models2.pack", "1212models3.pack", "1212models4.pack", "1212models5.pack", "1212models6.pack",
              "1212models7.pack", "1212models8.pack", "1212models9.pack"]
CONFIGS = {  # packs loaded above 1212 and Sol's packs; each must be in the Host data folder or a workshop folder
    "base": [],
    "rebirth": ["!!1212ad_mp_desync_fixes.pack"],
    "building_lods": ["!!1212ad_mp_building_lods.pack"],
    "unit_lods": ["!!1212ad_mp_unit_lods.pack"],
}


def find_pack(name):
    if os.path.exists(os.path.join(GAME, "data", name)):
        return None
    hits = glob.glob(os.path.join(WORKSHOP, "*", name))
    if not hits:
        raise SystemExit(f"{name}: not in {GAME}\\data or any workshop folder")
    return os.path.dirname(hits[0]).replace("\\", "/")


def game_args(config, bench):
    packs = [BENCH_PACK, *CONFIGS[config], *PACKS_1212]
    dirs = []
    for p in packs:
        d = find_pack(p)
        if d and d not in dirs:
            dirs.append(d)
    city = bench.split("_")[0]
    return " ".join([*(f'add_working_directory "{d}";' for d in dirs), *(f'mod "{p}";' for p in packs),
                     f'game_startup_mode battle "script/benchmarks/mk1212_{city}/{bench}.xml";', "exit_after_battle true;"])


def working_set_mb():
    out = subprocess.run(["tasklist", "/fi", "imagename eq Attila.exe", "/fo", "csv", "/nh"], capture_output=True, text=True).stdout
    total = 0
    for row in csv.reader(out.splitlines()):
        if len(row) >= 5 and row[0].lower() == "attila.exe":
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


def run_once(config, bench, out_dir, timeout, shots, profile):
    with open(PREFS, "rb") as f:
        rig_prefs = f.read()
    with open(os.path.join(PROFILES, f"{profile}.script.txt"), "rb") as f:
        wanted = f.read()
    with open(PREFS, "wb") as f:
        f.write(wanted)
    try:
        result = _run_once(config, bench, out_dir, timeout, shots)
    finally:
        with open(PREFS, "wb") as f:  # the game rewrites its preferences at exit; the rig keeps its own
            f.write(rig_prefs)
    result["profile"] = profile
    with open(os.path.join(out_dir, "result.json"), "w", encoding="utf-8") as f:
        json.dump(result, f, indent=1)
    return result


def _run_once(config, bench, out_dir, timeout, shots):
    os.makedirs(out_dir, exist_ok=True)
    if working_set_mb():
        raise SystemExit("another Attila.exe is running; close it first")
    for m in MARKS:
        if os.path.exists(m):
            os.remove(m)
    csv_path = os.path.join(out_dir, "presentmon.csv")
    pm = subprocess.Popen([PRESENTMON, "--no_console_stats", "--qpc_time_ms", "--session_name", "bench",
                           "--stop_existing_session", "--process_name", "Attila.exe", "--output_file", csv_path],
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    time.sleep(2)
    t_launch = time.perf_counter() * 1000
    subprocess.Popen(f'"{os.path.join(GAME, "Attila.exe")}" {game_args(config, bench)}', cwd=GAME)  # raw line: list form would quote it
    marks, seen, peak, next_ws, exited = [], 0, 0, 0, False
    time.sleep(3)
    while True:
        now = time.perf_counter() * 1000
        el = (now - t_launch) / 1000
        for m in MARKS:
            if os.path.exists(m):
                with open(m, encoding="utf-8", errors="replace") as f:
                    lines = [l.rstrip("\n").split("\t")[-1] for l in f if l.strip()]
                for label in lines[seen:]:
                    marks.append((label, now))
                    if shots and label not in ("start", "end"):
                        shot = os.path.join(out_dir, f"{len(marks):02d}_{label}.png")
                        threading.Timer(shots, screenshot, (shot,)).start()  # off the polling loop, so mark times stay exact
                seen = len(lines)
        if el >= next_ws:
            ws = working_set_mb()
            if ws == 0 and el > 10:
                exited = True
                break
            peak, next_ws = max(peak, ws), el + 2
        if el > timeout or (not marks and el > 300):
            print("  battle never started (menu or crash?)" if not marks else "  timeout", flush=True)
            subprocess.run(["taskkill", "/f", "/im", "Attila.exe"], capture_output=True)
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
              "segments": segment_stats(csv_path, marks)}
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


def segment_stats(csv_path, marks):
    if not os.path.exists(csv_path) or not marks:
        return {}
    with open(csv_path, encoding="utf-8-sig") as f:
        rows = list(csv.DictReader(f))
    tcol = next((c for c in rows[0] if "QPC" in c or c == "TimeInMs"), None) if rows else None
    frames = [{"t": num(r[tcol]), "ft": num(r["MsBetweenPresents"]), "gpu": num(r.get("MsGPUBusy")), "cpu": num(r.get("MsCPUBusy"))}
              for r in rows if r.get("Application") == "Attila.exe" and num(r.get(tcol)) is not None]
    bounds = [(l, t) for l, t in marks if l not in ("start",)]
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
    lines.append("\n| run | config | load s | peak MB | exited by itself |\n|---|---|---|---|---|")
    for i, r in enumerate(results, 1):
        lines.append(f"| {i} | {r['config']} | {r['load_s']} | {r['peak_working_set_mb']} | {r['exited_by_itself']} |")
    return "\n".join(lines)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--bench", default="prag_siege")
    ap.add_argument("--config", action="append", choices=sorted(CONFIGS))
    ap.add_argument("--runs", type=int, default=1)
    ap.add_argument("--profile", default="max", choices=sorted(f[:-len(".script.txt")] for f in os.listdir(PROFILES) if f.endswith(".script.txt")),
                    help="graphics settings for the run (tools/bench_profiles); the rig's own are put back afterwards")
    ap.add_argument("--timeout", type=int, default=480)
    ap.add_argument("--shots", type=int, default=0, help="screenshot N s after each segment starts (visual check of the camera path; perturbs timing)")
    a = ap.parse_args(argv)
    configs = a.config or ["base"]
    for exe, what in ((PRESENTMON, "PresentMon"), (os.path.join(GAME, "data", BENCH_PACK), "the bench pack (gen_bench.py, packtool build)")):
        if not os.path.exists(exe):
            raise SystemExit(f"missing {what}: {exe}")
    if working_set_mb():
        raise SystemExit("another Attila.exe is running; close it first (it shares the GPU and PresentMon would see it)")
    stamp = datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
    base = os.path.join(ROOT, "build", "bench", f"{stamp}_{a.bench}_{a.profile}")
    results = []
    for run in range(a.runs):
        for cfg in configs:
            n = len(results) + 1
            print(f"run {n}: {cfg} / {a.bench}", flush=True)
            r = run_once(cfg, a.bench, os.path.join(base, f"{n:02d}_{cfg}"), a.timeout, a.shots, a.profile)
            print(f"  load {r['load_s']} s, peak {r['peak_working_set_mb']} MB, exited by itself: {r['exited_by_itself']}, "
                  f"all: {r['segments'].get('ALL')}", flush=True)
            results.append(r)
    text = f"# {a.bench}, profile {a.profile}, {stamp}\n" + summary(results)
    with open(os.path.join(base, "summary.md"), "w", encoding="utf-8") as f:
        f.write(text + "\n")
    print(text)
    print(f"\nresults: {base}")


if __name__ == "__main__":
    main()
