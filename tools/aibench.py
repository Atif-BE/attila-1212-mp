#!/usr/bin/env python3
"""Unattended campaign AI tests for the TWASE campaign AI hooks (attila-strategist roadmap, Phase 0), on the rig's Host copy.

Usage:
  python tools/aibench.py --scenario probe            # ~10 min: launch, load, 2 turns, quit (run this first)
  python tools/aibench.py --scenario all --turns 6    # every test below, one launch per run, ~1-2 h
  python tools/aibench.py --scenario protect          # or: goals, determinism, overhead, freeze

Each run starts C:\\AttilaTest\\Host\\Attila.exe straight into a saved 1212 campaign (game_startup_mode campaign_load),
with the built TWASE (TWASE/build/windows/x86/release) and the rig mod TWASE/tests/rig/twase_aitest installed as a loose
mod. A plan file tells the mod what to do; its autopilot ends the player's turns, presses popups that would wait for the
player (autoresolve and the like), logs goals and wars, and quits after --turns turns. Everything the runner changes is
put back afterwards, also after a crash of the runner (build/aibench/backup/manifest.json is restored on the next start).

Runs (one game launch each, all from the same save):
  base_a, base_b  goal and war handlers set, returning nil (they only log)
  nogoal          the goal handler unset, the war handler set
  protect         base_a's most attacked AI faction protected from AI war goals (generators 1 and 17)
  freeze          the AI faction with the most armies set to DO_NOTHING on the first turn
Tests: probe (launch, load, turns, quit), 0.3 goals (owner and target keys resolve), determinism (base_a == base_b),
0.2 protect (no deal-path war on the protected faction), overhead (nogoal's wars == base_a's, AI turn times), 0.1 freeze.
Results: build/aibench/<stamp>_<scenario>/summary.md (+ per-run logs). Notes: notes/performance/benchmarks.md, BENCH-AI.
"""
import argparse, datetime, glob, json, os, re, shutil, statistics, subprocess, sys, time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bench  # noqa: E402  (rig paths, pack lookup, process checks)

ROOT = bench.ROOT
GAME = bench.GAME
SANDBOX = r"C:\Sandbox\Atif\Attila1"
GAME_SB = os.path.join(SANDBOX, "drive", "C", "AttilaTest", "Host")  # where the sandboxed game's writes land
SAVES_SB = os.path.join(SANDBOX, "user", "current", "AppData", "Roaming", "The Creative Assembly", "Attila", "save_games")
TWASE = os.path.join(os.path.dirname(ROOT), "TWASE")
TWASE_BUILD = os.path.join(TWASE, "build", "windows", "x86", "release")
RIG_MOD = os.path.join(TWASE, "tests", "rig", "twase_aitest", "scripting.lua")
STRATEGIST = os.path.join(os.path.dirname(ROOT), "attila-strategist")
STRATEGIST_MOD = os.path.join(STRATEGIST, "mod", "campaigns", "main_attila", "mods", "attila_strategist", "scripting.lua")
STRATEGIST_BRIDGE = os.path.join(STRATEGIST, "bridge", "strategist_bridge.py")
MODS = os.path.join(GAME, "data", "campaigns", "main_attila", "mods")
PARKED = os.path.join(GAME, "data", "campaigns", "main_attila", "mods_parked_by_aibench")
OUT = os.path.join(ROOT, "build", "aibench")
BACKUP = os.path.join(OUT, "backup")
START_SAVE = "twase_aibench_start.save"
LAUNCH_FORMS = os.path.join(OUT, "launch_form.txt")  # the campaign_load argument form that worked
EXCLUDED_PACKS = ("!!1212ad_mp_tracer.pack", "!!1212ad_mp_testtrigger.pack")  # test packs: the trigger starts its own wars
PLAN = "twase_aitest_plan.txt"
MARKS = "twase_aitest_marks.txt"
LOG = "twase_aitest.log"
STRATEGIST_LOG = "strategist_log.txt"
DEAL_CALLER = "0xC6DD74"  # return address of the deal path's call (CALL at 0xC6DD6F); a command returns to 0xADD2A0

SCENARIOS = {
    "probe": ["probe"],
    "goals": ["base_a"],
    "determinism": ["base_a", "base_b"],
    "overhead": ["base_a", "nogoal"],
    "protect": ["base_a", "protect"],
    "freeze": ["freeze"],
    "all": ["probe", "base_a", "base_b", "nogoal", "protect", "freeze"],
    "dev": ["protect", "freeze"],  # quick development check: one turn each, against the recorded baseline
    "hold": ["hold"],  # load and stay on the player's turn, for live tests through twase_aitest_cmd.lua
    "strategist": ["strategist"],
    "strategist_reload": ["strategist", "strategist_reload"],
    "strategist_wars": ["strategist"],  # the mock's first answers declare a war and make a peace per faction  # then load the autosave it left: is the state restored?  # the attila-strategist mod with its bridge (--mock unless --live), the rig ending turns
}


# ---------- install and restore ----------

def _manifest_path():
    return os.path.join(BACKUP, "manifest.json")


def restore():
    """Puts back everything a previous (possibly crashed) runner changed, from the manifest."""
    path = _manifest_path()
    if not os.path.exists(path):
        return False
    with open(path, encoding="utf-8") as f:
        entries = json.load(f)
    for e in reversed(entries):
        kind, target, saved = e["kind"], e["target"], e.get("saved")
        if kind == "file":
            if saved and os.path.exists(saved):
                os.makedirs(os.path.dirname(target), exist_ok=True)
                shutil.copy2(saved, target)
            elif not saved and os.path.exists(target):
                os.remove(target)
        elif kind == "dir_moved":  # target was moved to saved
            if os.path.exists(saved) and not os.path.exists(target):
                shutil.move(saved, target)
        elif kind == "created_dir":
            if os.path.isdir(target):
                shutil.rmtree(target)
    if os.path.isdir(PARKED) and not os.listdir(PARKED):
        os.rmdir(PARKED)
    os.remove(path)
    for leftover in glob.glob(os.path.join(BACKUP, "*")):  # the saved copies, all put back now
        os.remove(leftover)
    return True


class Changes:
    """Records each change before making it, so restore() can undo it even if the runner dies."""

    def __init__(self):
        os.makedirs(BACKUP, exist_ok=True)
        self.entries = []

    def _save(self):
        with open(_manifest_path(), "w", encoding="utf-8") as f:
            json.dump(self.entries, f, indent=1)

    def put_file(self, src, target):
        """Replaces (or creates) target with src; restore() puts the old file back or removes the new one."""
        saved = None
        if os.path.exists(target):
            saved = os.path.join(BACKUP, f"{len(self.entries):02d}_{os.path.basename(target)}")
            shutil.copy2(target, saved)
        self.entries.append({"kind": "file", "target": target, "saved": saved})
        self._save()
        os.makedirs(os.path.dirname(target), exist_ok=True)
        if src is None:
            if os.path.exists(target):
                os.remove(target)
        else:
            shutil.copy2(src, target)

    def keep(self, target):
        """Records target as it is now, so restore() puts it back after the game has changed it."""
        saved = os.path.join(BACKUP, f"{len(self.entries):02d}_{os.path.basename(target)}")
        shutil.copy2(target, saved)
        self.entries.append({"kind": "file", "target": target, "saved": saved})
        self._save()

    def write_file(self, target, text):
        tmp = os.path.join(BACKUP, "tmp_" + os.path.basename(target))
        with open(tmp, "w", encoding="utf-8", newline="\n") as f:
            f.write(text)
        self.put_file(tmp, target)

    def remove_file(self, target):
        if os.path.exists(target):
            self.put_file(None, target)

    def park_dir(self, target):
        parked = os.path.join(PARKED, os.path.basename(target))
        self.entries.append({"kind": "dir_moved", "target": target, "saved": parked})
        self._save()
        os.makedirs(PARKED, exist_ok=True)
        shutil.move(target, parked)

    def make_dir(self, target):
        if os.path.isdir(target):
            return
        self.entries.append({"kind": "created_dir", "target": target})
        self._save()
        os.makedirs(target)


def pack_lines():
    """The rig's own mod list (used_mods.txt) without the test packs, as command-line statements."""
    lines = []
    with open(os.path.join(GAME, "used_mods.txt"), encoding="utf-8", errors="replace") as f:
        for line in f:
            line = line.strip()
            if not line or any(p in line for p in EXCLUDED_PACKS):
                continue
            lines.append(line if line.endswith(";") else line + ";")
    return lines


def check_build():
    dll = os.path.join(TWASE_BUILD, "TWASE.dll")
    if not os.path.exists(dll):
        raise SystemExit(f"{dll}: not built (C:\\Tools\\xmake\\xmake.exe -y in TWASE)")
    with open(dll, "rb") as f:
        if b"twase_ai_goal_handler" not in f.read():
            raise SystemExit(f"{dll}: has no campaign AI hooks; build the campaign-ai branch")
    return dll


def install(changes, save_source, strategist=False, strategist_pack=None):
    dll = check_build()
    for game_dir in (GAME, GAME_SB):  # the sandbox may hold its own copy, which would shadow the real one
        target = os.path.join(game_dir, "TWASE", "TWASE.dll")
        if game_dir == GAME or os.path.exists(target):
            changes.put_file(dll, target)
    loader = os.path.join(TWASE_BUILD, "winmm.dll")
    if os.path.exists(loader):
        with open(loader, "rb") as a, open(os.path.join(GAME, "winmm.dll"), "rb") as b:
            if a.read() != b.read():
                changes.put_file(loader, os.path.join(GAME, "winmm.dll"))
    for d in sorted(glob.glob(os.path.join(MODS, "*"))):  # other loose mods (API dump, context probe) would run too
        if os.path.isdir(d) and os.path.basename(d) not in ("twase_aitest", "attila_strategist"):
            changes.park_dir(d)
    strategist_dir = os.path.join(MODS, "attila_strategist")
    if strategist and strategist_pack:  # the release's Workshop pack instead of the loose script
        changes.put_file(strategist_pack, os.path.join(GAME, "data", os.path.basename(strategist_pack)))
        if os.path.isdir(strategist_dir):
            changes.park_dir(strategist_dir)
    elif strategist:
        changes.make_dir(strategist_dir)
        changes.put_file(STRATEGIST_MOD, os.path.join(strategist_dir, "scripting.lua"))
    elif os.path.isdir(strategist_dir):
        changes.park_dir(strategist_dir)
    changes.make_dir(os.path.join(MODS, "twase_aitest"))
    changes.put_file(RIG_MOD, os.path.join(MODS, "twase_aitest", "scripting.lua"))
    changes.remove_file(os.path.join(GAME_SB, "data", "campaigns", "main_attila", "mods", "twase_aitest", "scripting.lua"))
    # the start save: a copy, made once and kept; the game's autosave is put back afterwards
    start = os.path.join(SAVES_SB, START_SAVE)
    if not os.path.exists(start):
        if not save_source or not os.path.exists(save_source):
            raise SystemExit(f"no start save: pass --save <an SP 1212 save> (it is copied to {start})")
        os.makedirs(SAVES_SB, exist_ok=True)
        shutil.copy2(save_source, start)
        print(f"start save: {save_source} copied to {start}", flush=True)
    auto = os.path.join(SAVES_SB, "auto_save.save")
    if os.path.exists(auto):
        changes.keep(auto)  # the runs overwrite the autosave; this one comes back afterwards


# ---------- one run ----------

def launch_forms():
    if os.path.exists(LAUNCH_FORMS):
        with open(LAUNCH_FORMS, encoding="utf-8") as f:
            return [f.read().strip()]
    name = START_SAVE
    return [f'"{name}"', f'"{name[:-5]}"', f'"{os.path.join(SAVES_SB, name)}"']


EXTRA_PACKS = []  # e.g. the strategist's release pack (--strategist-pack)
BRIDGE_EXE = None  # the release's bridge .exe instead of the script (--bridge-exe)


def game_args(form):
    return " ".join([*pack_lines(), *(f'mod "{p}";' for p in EXTRA_PACKS), f"game_startup_mode campaign_load {form};"])


def read_marks(seen):
    for d in (GAME_SB, GAME):
        p = os.path.join(d, MARKS)
        if os.path.exists(p):
            with open(p, encoding="utf-8", errors="replace") as f:
                lines = [l.strip() for l in f if l.strip()]
            return lines[seen:], len(lines)
    return [], seen


def clear_run_files():
    for d in (GAME_SB, GAME):
        for name in (MARKS, LOG, "twase_aitest_cmd.lua", STRATEGIST_LOG):  # a leftover live command would run in the new game
            p = os.path.join(d, name)
            if os.path.exists(p):
                os.remove(p)
        for p in glob.glob(os.path.join(d, "strategist_request_*")) + glob.glob(os.path.join(d, "strategist_response_*")):
            os.remove(p)


def run_once(changes, name, plan, run_dir, args, turn_timeout, load_timeout, bridge_args=None):
    os.makedirs(run_dir, exist_ok=True)
    if bench.working_set_mb() or bench.working_set_mb("attila64.exe"):
        raise SystemExit("another Attila is running; close it first")
    clear_run_files()
    plan_text = "".join(f"{k}={v}\n" for k, v in {"run": name, **plan}.items())
    changes.write_file(os.path.join(GAME, PLAN), plan_text)
    changes.remove_file(os.path.join(GAME_SB, PLAN))
    with open(os.path.join(run_dir, "plan.txt"), "w", encoding="utf-8") as f:
        f.write(plan_text)
    with open(os.path.join(run_dir, "args.txt"), "w", encoding="utf-8") as f:
        f.write(args + "\n")
    t0 = time.time()
    bridge = None
    if bridge_args is not None:  # the sandboxed game writes and reads its requests in the sandbox's copy of the folder
        os.makedirs(GAME_SB, exist_ok=True)
        bridge_log = open(os.path.join(run_dir, "bridge.log"), "w", encoding="utf-8")
        command = [BRIDGE_EXE] if BRIDGE_EXE else [sys.executable, "-u", STRATEGIST_BRIDGE]
        bridge = subprocess.Popen([*command, "--game-dir", GAME_SB,
                                   "--data-dir", os.path.join(run_dir, "bridge_data"), *bridge_args],
                                  stdout=bridge_log, stderr=subprocess.STDOUT)
    subprocess.Popen(f'"{os.path.join(GAME, "Attila.exe")}" {args}', cwd=GAME)  # raw line, as bench.py
    marks, seen, last_change, zero_reads, exited, outcome, done_at = [], 0, t0, 0, False, None, None
    next_ws = 0
    time.sleep(5)
    while True:
        now = time.time()
        new, seen = read_marks(seen)
        for m in new:
            marks.append((round(now - t0, 1), m))
            last_change = now
            print(f"  {now - t0:7.0f} s  {m}", flush=True)
            if m == "done":
                done_at = now
        if now >= next_ws:
            ws = bench.working_set_mb()
            zero_reads = zero_reads + 1 if ws == 0 else 0
            if zero_reads >= 3 and now - t0 > 15:
                exited = True
                break
            next_ws = now + 2
        labels = [m for _, m in marks]
        if not any(l.startswith("loaded") for l in labels) and now - t0 > load_timeout:
            outcome = f"no 'loaded' mark after {load_timeout} s: the save or the mod didn't load"
        elif labels and not done_at and now - last_change > turn_timeout:
            outcome = f"no progress for {turn_timeout} s after '{labels[-1]}'"
        elif done_at and now - done_at > 120:
            outcome = "done, but the game didn't quit within 120 s"
        if outcome:
            print(f"  {outcome}: killing the game", flush=True)
            subprocess.run(["taskkill", "/f", "/im", "Attila.exe"], capture_output=True)
            time.sleep(5)
            break
        time.sleep(1)
    if bridge:  # the whole tree: a one-file PyInstaller .exe runs the bridge in a child process
        subprocess.run(["taskkill", "/F", "/T", "/PID", str(bridge.pid)], capture_output=True)
        try:
            bridge.wait(10)
        except subprocess.TimeoutExpired:
            bridge.kill()
    collect(run_dir, t0)
    with open(os.path.join(run_dir, "marks.json"), "w", encoding="utf-8") as f:
        json.dump(marks, f, indent=1)
    return {"name": name, "plan": plan, "marks": marks, "exited_by_itself": exited, "killed": outcome,
            "seconds": round(time.time() - t0)}


def collect(run_dir, t0):
    for d in (GAME_SB, GAME):
        for name in (LOG, MARKS, STRATEGIST_LOG):
            p = os.path.join(d, name)
            if os.path.exists(p) and not os.path.exists(os.path.join(run_dir, name)):
                shutil.copy2(p, run_dir)
    logs = [p for d in (GAME_SB, GAME) for p in glob.glob(os.path.join(d, "TWASE", "logs", "*.log"))
            if os.path.getmtime(p) >= t0 - 5]
    for p in logs:
        shutil.copy2(p, run_dir)


# ---------- analysis (pure; tested in test_aibench.py) ----------

LINE = re.compile(r"^(?:\d\d:\d\d:\d\d )?\[aitest\] (.*)$")
WAR = re.compile(r"^declare_war: turn (-?\d+) (\S*) on (\S*), caller (\S+)")
STATS = re.compile(r"^goalstats: turn (-?\d+) seen (\d+) removed (\d+) empty_owner (\d+) empty_target (\d+) answering (\d+) gens (.*)$")
FREEZE = re.compile(r"^freeze: turn (-?\d+) (\S+) characters (\d+) forces (\d+) units (\d+) moved (\d+)")
PLAYER = re.compile(r"^autopilot: run (\S+), player (\S+), first turn (-?\d+)")


def parse_log(text):
    r = {"wars": [], "stats": [], "freeze": [], "player": None, "first_turn": None, "pressed": [], "stuck": [],
         "errors": [], "twase_errors": [], "goal_handler": False, "war_handler": False, "no_hooks": False, "freeze_dead": False}
    for raw in text.splitlines():
        m = LINE.match(raw.strip())
        if not m:
            continue
        line = m.group(1)
        if (w := WAR.match(line)):
            r["wars"].append((int(w.group(1)), w.group(2), w.group(3), w.group(4)))
        elif (s := STATS.match(line)):
            gens = {}
            for part in filter(None, s.group(7).split(",")):
                g, rest = part.split(":")
                n, empty = rest.split("/")
                gens[int(g)] = (int(n), int(empty))
            r["stats"].append({"turn": int(s.group(1)), "seen": int(s.group(2)), "removed": int(s.group(3)),
                               "empty_owner": int(s.group(4)), "empty_target": int(s.group(5)),
                               "answering": int(s.group(6)), "gens": gens})
        elif (f := FREEZE.match(line)):
            r["freeze"].append({"turn": int(f.group(1)), "faction": f.group(2), "characters": int(f.group(3)),
                                "forces": int(f.group(4)), "units": int(f.group(5)), "moved": int(f.group(6))})
        elif (p := PLAYER.match(line)):
            r["player"], r["first_turn"] = p.group(2), int(p.group(3))
        elif line.startswith("autopilot: pressed "):
            r["pressed"].append(line[len("autopilot: pressed "):])
        elif line.startswith("autopilot: stuck"):
            r["stuck"].append(line)
        elif line == "goal handler set":
            r["goal_handler"] = True
        elif line == "war handler set":
            r["war_handler"] = True
        elif line.startswith("this TWASE has no campaign AI hooks"):
            r["no_hooks"] = True
        elif line.startswith("freeze:") and line.endswith(" dead"):
            r["freeze_dead"] = True
        elif "error" in line and "no error" not in line:
            r["errors"].append(line)
    return r


def turn_times(marks):
    """Seconds from each 'end t' mark to the next 'turn' mark: the AI's part of the end turn."""
    out, pending = [], None
    for t, m in marks:
        if m.startswith("end "):
            pending = t
        elif m.startswith("turn ") and pending is not None:
            out.append(round(t - pending, 1))
            pending = None
    return out


def turns_played(marks):
    return sum(1 for _, m in marks if m.startswith("turn ")) - 1


def verdict_probe(run, log):
    labels = [m for _, m in run["marks"]]
    problems = []
    if not any(l.startswith("loaded") for l in labels):
        problems.append("the mod never wrote 'loaded' (save not loaded, or TWASE didn't load the mod)")
    if log["no_hooks"] or not log["goal_handler"] or not log["war_handler"]:
        problems.append("the campaign AI handlers weren't set (TWASE without the hooks, or attach failed)")
    if turns_played(run["marks"]) < 1:
        problems.append("no end turn completed")
    if "done" not in labels:
        problems.append("the autopilot didn't finish")
    if not run["exited_by_itself"] or run["killed"]:
        problems.append(f"the game didn't quit by itself ({run['killed'] or 'killed'})")
    if log["twase_errors"]:
        problems.append(f"{len(log['twase_errors'])} TWASE error(s), first: {log['twase_errors'][0]}")
    notes = list(problems)
    if log["stuck"]:  # the user unblocks a stuck panel by hand (2026-11-09): noted, not a failure
        notes.append(f"stuck {len(log['stuck'])} time(s) (unblocked by hand or by the 10-minute retry)")
    return ("PASS" if not problems else "FAIL"), notes


def verdict_goals(log):
    seen = sum(s["seen"] for s in log["stats"])
    if not seen:
        return "FAIL", ["no goals reached the handler"]
    empty_owner = sum(s["empty_owner"] for s in log["stats"])
    war = {1: [0, 0], 17: [0, 0]}
    for s in log["stats"]:
        for g in war:
            n, e = s["gens"].get(g, (0, 0))
            war[g][0] += n
            war[g][1] += e
    notes = [f"{seen} goals over {len(log['stats'])} turns, empty owner {empty_owner} ({100 * empty_owner / seen:.1f} %)"]
    notes += [f"generator {g}: {n} goals, empty target {e}" for g, (n, e) in war.items()]
    bad = empty_owner > 0.01 * seen or any(n and e > 0.05 * n for n, e in war.values())
    if not any(n for n, _ in war.values()):
        return "INCONCLUSIVE", notes + ["no goals from generators 1 or 17 in these turns"]
    return ("FAIL" if bad else "PASS"), notes


def verdict_same_wars(a, b, what):
    wa, wb = a["wars"], b["wars"]
    if wa == wb:
        return "PASS", [f"{what}: the same {len(wa)} declare_war calls"]
    first = next((i for i, (x, y) in enumerate(zip(wa, wb)) if x != y), min(len(wa), len(wb)))
    return "FAIL", [f"{what}: {len(wa)} vs {len(wb)} declare_war calls, first difference at #{first}: "
                    f"{wa[first] if first < len(wa) else '-'} vs {wb[first] if first < len(wb) else '-'}"]


def pick_protect_target(log):
    """The faction the AI declared most deal-path wars on in a baseline run, not the player."""
    counts = {}
    for _, attacker, target, caller in log["wars"]:
        if caller == DEAL_CALLER and target and target != log["player"] and attacker != log["player"]:
            counts[target] = counts.get(target, 0) + 1
    if not counts:
        return None
    return max(sorted(counts), key=lambda k: counts[k])


def deal_wars_on(log, target):
    return [w for w in log["wars"] if w[2] == target and w[3] == DEAL_CALLER and w[1] != log["player"]]


def verdict_protect(base, prot, target):
    if not target:
        return "INCONCLUSIVE", ["base_a had no AI deal-path war to protect against; rerun with more --turns"]
    before, after = deal_wars_on(base, target), deal_wars_on(prot, target)
    removed = sum(s["removed"] for s in prot["stats"])
    others_before = len([w for w in base["wars"] if w[2] != target])
    others_after = len([w for w in prot["wars"] if w[2] != target])
    notes = [f"protected {target}: {len(before)} AI deal-path declare_war on it in base_a, {len(after)} with protect",
             f"goals removed: {removed}", f"other declare_war calls: {others_before} in base_a, {others_after} with protect"]
    notes += [f"  still declared: turn {t} {a} on {x}" for t, a, x, _ in after]
    if not removed:
        return "FAIL", notes + ["no goal was removed: the handler never matched"]
    if not after:
        return "PASS", notes
    return ("PARTIAL" if len(after) < len(before) else "FAIL"), notes + [
        "deal-path wars still reach it: allies joining an existing war (generator 4) or another path; see the log"]


def verdict_freeze(log, run):
    rows = log["freeze"]
    if not rows:
        return "FAIL", ["no freeze snapshots (no AI faction picked, or the snapshot failed)"]
    moved = sum(r["moved"] for r in rows[1:])
    units = [r["units"] for r in rows]
    notes = [f"{rows[0]['faction']}: {len(rows)} snapshots, characters moved {moved} in total, units per turn {units}",
             f"end turns completed: {turns_played(run['marks'])}"]
    if log["freeze_dead"]:
        return "INCONCLUSIVE", notes + ["the faction died"]
    if turns_played(run["marks"]) < 1:
        return "FAIL", notes + ["no end turn completed with the faction frozen"]
    if moved == 0 and max(units) <= units[0]:
        return "PASS", notes
    return "FAIL", notes + ["the frozen faction moved or recruited: DO_NOTHING didn't take (or CliExecute is a stub)"]


def verdict_overhead(base_run, nogoal_run, base, nogoal):
    a, b = turn_times(base_run["marks"]), turn_times(nogoal_run["marks"])
    notes = [f"AI turn seconds with the goal handler: {a}", f"without: {b}"]
    if a and b:
        ma, mb = statistics.mean(a), statistics.mean(b)
        notes.append(f"mean {ma:.1f} s vs {mb:.1f} s ({100 * (ma - mb) / mb:+.1f} %; one run each, the PC may be in use)")
    same, why = verdict_same_wars(base, nogoal, "a nil-returning goal handler changes nothing")
    return same, notes + why


# ---------- driver ----------

def plan_for(name, turns, base_log):
    if name == "probe":
        return {"turns": 2}
    if name in ("base_a", "base_b"):
        return {"turns": turns}
    if name == "nogoal":
        return {"turns": turns, "goal_handler": 0}
    if name == "protect":
        target = pick_protect_target(base_log) if base_log else None
        return {"turns": turns, "protect": target or ""}
    if name in ("strategist", "strategist_reload"):
        return {"turns": turns, "handlers": "off"}
    if name == "hold":
        return {"turns": 99, "hold": 1}
    if name == "freeze":
        return {"turns": min(turns, 4), "freeze": "auto"}
    raise ValueError(name)


def twase_errors(text):
    """TWASE's own [error] lines (a failing handler is logged there, not in the rig log)."""
    # "Could not detach the hook ..." is TWASE's own shutdown when the game quits (error 487, every self-quit, not
    # the campaign AI hooks): not a test failure
    return [l.split("] ", 3)[-1].strip() for l in text.splitlines()
            if "] [error] " in l and "Could not detach the hook" not in l]


def latest_baseline(exclude_dir=None):
    """The newest earlier run's log with no protect or freeze in its plan (turn 1 is identical across runs: 16 of
    17 runs on 2026-11-09 gave the same 8 wars), as the baseline for the dev scenario."""
    for plan_path in sorted(glob.glob(os.path.join(OUT, "*", "*", "plan.txt")), reverse=True):
        run_dir = os.path.dirname(plan_path)
        if exclude_dir and run_dir.startswith(exclude_dir):
            continue
        with open(plan_path, encoding="utf-8") as f:
            plan = f.read()
        if "protect=" in plan or "freeze=" in plan or "goal_handler=0" in plan:
            continue
        log = read_log(run_dir)
        if log["wars"]:
            return run_dir, log
    return None, None


def summarize_dev(results, logs, baseline_dir, baseline, turns):
    base = dict(baseline, wars=[w for w in baseline["wars"] if w[0] <= turns],
                stats=[s for s in baseline["stats"] if s["turn"] <= turns])
    rows = []
    if "protect" in results:
        rows.append(("0.2 protect", *verdict_protect(base, logs["protect"], results["protect"]["plan"]["protect"])))
    if "freeze" in results:
        rows.append(("0.1 freeze", *verdict_freeze(logs["freeze"], results["freeze"])))
    out = [f"# Campaign AI dev check, {datetime.datetime.now():%Y-%m-%d %H:%M}", "",
           f"Baseline: {baseline_dir} (turns <= {turns})", "", "| Test | Verdict |", "|---|---|"]
    out += [f"| {t} | {v} |" for t, v, _ in rows] + [""]
    for t, v, notes in rows:
        out.append(f"## {t}: {v}")
        out += [f"- {n}" for n in notes] + [""]
    for name, r in results.items():
        lg = logs[name]
        out.append(f"- **{name}** ({r['seconds']} s): plan {r['plan']}; {len(lg['wars'])} declare_war; "
                   f"errors {len(lg['errors']) + len(lg['twase_errors'])}")
        out += [f"  - {w}" for w in lg["wars"]]
    return "\n".join(out) + "\n", rows


STRAT_LINE = re.compile(r"^\S+ \S+ \[strategist\] (.*)$")
STRAT_RESPONSE = re.compile(r"^(\S+), turn (-?\d+): (.*)$")
STRAT_ACTION = re.compile(r"^  (\S+) (\S*): (done|refused, .*|error .*)$")


def parse_strategist_log(text):
    r = {"started": None, "restored": None, "asked": [], "responses": [], "actions": [], "errors": []}
    for raw in text.splitlines():
        m = STRAT_LINE.match(raw.rstrip())
        if not m:
            continue
        line = m.group(1)
        if line.startswith("v") and " started, campaign " in line:
            r["started"] = line
        elif line.startswith("restored from the save: "):
            r["restored"] = line
        elif line.startswith("turn ") and "asked the bridge" in line:
            r["asked"].append(line)
        elif (a := STRAT_ACTION.match(line)):
            r["actions"].append((a.group(1), a.group(2), a.group(3)))
            if a.group(3).startswith("error"):
                r["errors"].append(line)
        elif (resp := STRAT_RESPONSE.match(line)):
            r["responses"].append((resp.group(1), int(resp.group(2)), resp.group(3)))
        elif "error" in line or "failed" in line or "not started" in line or "unreadable" in line:
            r["errors"].append(line)
    return r


def verdict_strategist(log, run):
    notes = []
    if not log["started"]:
        return "FAIL", ["the strategist didn't start (see strategist_log.txt)"] + log["errors"][:5]
    notes.append(log["started"])
    applied = [a for a in log["actions"] if a[2] == "done"]
    refused = [a for a in log["actions"] if a[2].startswith("refused")]
    notes.append(f"{len(log['asked'])} turns asked, {len(log['responses'])} responses, {len(applied)} actions applied, "
                 f"{len(refused)} refused, {len(log['errors'])} errors")
    notes += [f"  {f} turn {t}: {s}" for f, t, s in log["responses"][:12]]
    notes += [f"  refused: {a[0]} {a[1]}: {a[2]}" for a in refused[:6]]
    notes += [f"  error: {e}" for e in log["errors"][:6]]
    if log["errors"] or not log["responses"] or turns_played(run["marks"]) < 1:
        return "FAIL", notes
    return "PASS", notes


def verdict_reload(first, second):
    """The second run loaded the first one's autosave: the same campaign and its directives must come back."""
    started = lambda log: (log["started"] or "").split("campaign ")[-1].split(",")[0]
    if not second["restored"]:
        return "FAIL", ["nothing was restored from the save (no 'restored from the save' line)"]
    same = started(first) == started(second) and started(first) != ""
    notes = [second["restored"], f"campaign {started(first)} -> {started(second)}"]
    return ("PASS" if same and " 0 directives" not in second["restored"] else "FAIL"), notes


def summarize_strategist(results, out_dir):
    rows = []
    parsed = {}
    for name, r in results.items():
        path = os.path.join(out_dir, name, STRATEGIST_LOG)
        log = parse_strategist_log(open(path, encoding="utf-8", errors="replace").read()) if os.path.exists(path) else parse_strategist_log("")
        parsed[name] = log
        rows.append((f"strategist ({name})", *verdict_strategist(log, r)))
    if "strategist" in parsed and "strategist_reload" in parsed:
        rows.append(("save and reload", *verdict_reload(parsed["strategist"], parsed["strategist_reload"])))
    out = [f"# Strategist run, {datetime.datetime.now():%Y-%m-%d %H:%M}", "", "| Test | Verdict |", "|---|---|"]
    out += [f"| {t} | {v} |" for t, v, _ in rows] + [""]
    for t, v, notes in rows:
        out.append(f"## {t}: {v}")
        out += [f"- {n}" for n in notes] + [""]
    return "\n".join(out) + "\n", rows


def read_log(run_dir):
    p = os.path.join(run_dir, LOG)
    log = parse_log("")
    if os.path.exists(p):
        with open(p, encoding="utf-8", errors="replace") as f:
            log = parse_log(f.read())
    for t in sorted(glob.glob(os.path.join(run_dir, "twase-*.log"))):
        with open(t, encoding="utf-8", errors="replace") as f:
            log["twase_errors"] += twase_errors(f.read())
    return log


def summarize(results, logs, scenario):
    rows = []
    if "protect" in SCENARIOS[scenario] and "base_a" in results and "protect" not in results:
        rows.append(("0.2 protect", *verdict_protect(logs["base_a"], None, None)))
    if "probe" in results:
        rows.append(("probe", *verdict_probe(results["probe"], logs["probe"])))
    if "base_a" in results:
        rows.append(("0.3 goals", *verdict_goals(logs["base_a"])))
    if "base_b" in results:
        rows.append(("determinism", *verdict_same_wars(logs["base_a"], logs["base_b"], "base_a vs base_b")))
    if "nogoal" in results:
        rows.append(("overhead", *verdict_overhead(results["base_a"], results["nogoal"], logs["base_a"], logs["nogoal"])))
    if "protect" in results:
        rows.append(("0.2 protect", *verdict_protect(logs["base_a"], logs["protect"], results["protect"]["plan"]["protect"])))
    if "freeze" in results:
        rows.append(("0.1 freeze", *verdict_freeze(logs["freeze"], results["freeze"])))
    out = [f"# Campaign AI bench: {scenario}, {datetime.datetime.now():%Y-%m-%d %H:%M}", ""]
    out += ["| Test | Verdict |", "|---|---|"] + [f"| {t} | {v} |" for t, v, _ in rows] + [""]
    for t, v, notes in rows:
        out.append(f"## {t}: {v}")
        out += [f"- {n}" for n in notes] + [""]
    out.append("## Runs")
    for name, r in results.items():
        lg = logs[name]
        out.append(f"- **{name}** ({r['seconds']} s, {turns_played(r['marks'])} turns, player {lg['player']}): "
                   f"plan {r['plan']}, quit by itself {r['exited_by_itself']}{', ' + r['killed'] if r['killed'] else ''}; "
                   f"{len(lg['wars'])} declare_war, popups pressed {len(lg['pressed'])}, errors {len(lg['errors'])}, "
                   f"TWASE errors {len(lg['twase_errors'])}, AI turn seconds {turn_times(r['marks'])}")
        out += [f"  - {e}" for e in (lg["errors"] + lg["twase_errors"])[:5]] + [f"  - pressed {p}" for p in lg["pressed"][:5]] + [f"  - {s}" for s in lg["stuck"][:2]]
    return "\n".join(out) + "\n", rows


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--scenario", default="probe", choices=sorted(SCENARIOS))
    ap.add_argument("--turns", type=int, default=6, help="player turns per run (probe: 2, freeze: at most 4)")
    ap.add_argument("--save", default=os.path.join(SAVES_SB, "auto_save.save"),
                    help=f"an SP 1212 save, copied once to {START_SAVE} in the rig's save folder (default: the rig's autosave)")
    ap.add_argument("--turn-timeout", type=int, default=3600, help="seconds without a new mark before a run counts as stuck")
    ap.add_argument("--load-timeout", type=int, default=600)
    ap.add_argument("--strategist-count", type=int, help="strategist scenarios: controlled factions (strategist_config.txt count=)")
    ap.add_argument("--strategist-count-reload", type=int, help="strategist_reload: the count for the reload run")
    ap.add_argument("--strategist-pack", help="strategist scenarios: load the mod from this release pack, not the loose script")
    ap.add_argument("--bridge-exe", help="strategist scenarios: run this release bridge .exe, not the script")
    ap.add_argument("--live", action="store_true", help="strategist scenario: real Claude calls (needs ANTHROPIC_API_KEY) instead of --mock")
    ap.add_argument("--protect", default="mk_fact_nicaea", help="dev scenario: the faction to protect (Venice declares on Nicaea in turn 1)")
    a = ap.parse_args(argv)
    baseline_dir, baseline = (None, None)
    if a.scenario == "dev":
        a.turns = 1 if a.turns == 6 else a.turns
        baseline_dir, baseline = latest_baseline()
        if not baseline:
            raise SystemExit("dev: no earlier baseline run in build/aibench; run --scenario probe first")
        print(f"baseline: {baseline_dir}", flush=True)
    if restore():
        print("put back what an earlier, interrupted run had changed", flush=True)
    if bench.working_set_mb() or bench.working_set_mb("attila64.exe"):
        raise SystemExit("another Attila is running; close it first")
    out_dir = os.path.join(OUT, f"{datetime.datetime.now():%Y%m%d_%H%M%S}_{a.scenario}")
    os.makedirs(out_dir, exist_ok=True)
    changes = Changes()
    results, logs = {}, {}
    try:
        global BRIDGE_EXE
        BRIDGE_EXE = a.bridge_exe
        if a.strategist_pack:
            EXTRA_PACKS.append(os.path.basename(a.strategist_pack))
        install(changes, a.save, strategist=a.scenario.startswith("strategist"), strategist_pack=a.strategist_pack)
        if a.strategist_count:
            changes.write_file(os.path.join(GAME, "strategist_config.txt"), f"factions=auto\ncount={a.strategist_count}\n")
            changes.remove_file(os.path.join(GAME_SB, "strategist_config.txt"))
        for name in SCENARIOS[a.scenario]:
            plan = plan_for(name, a.turns, logs.get("base_a"))
            if a.scenario == "dev":
                plan = {"turns": a.turns, "protect": a.protect} if name == "protect" else {"turns": a.turns, "freeze": "auto"}
            if name == "protect" and not plan["protect"]:
                print("run protect: skipped, base_a had no AI deal-path war to protect against", flush=True)
                continue
            if name == "strategist_reload" and a.strategist_count_reload:  # e.g. count raised mid-campaign
                changes.write_file(os.path.join(GAME, "strategist_config.txt"), f"factions=auto\ncount={a.strategist_count_reload}\n")
                changes.remove_file(os.path.join(GAME_SB, "strategist_config.txt"))
            print(f"run {name}: {plan}", flush=True)
            forms = ['"auto_save.save"'] if name == "strategist_reload" else launch_forms()
            for i, form in enumerate(forms):
                run_dir = os.path.join(out_dir, name if i == 0 else f"{name}_form{i}")
                r = run_once(changes, name, plan, run_dir, game_args(form), a.turn_timeout,
                             a.load_timeout if len(forms) == 1 else min(a.load_timeout, 300),
                             bridge_args=(([] if a.live else ["--mock"] + (["--mock-test"] if a.scenario == "strategist_wars" else []))
                                          if name.startswith("strategist") else None))
                if any(m.startswith("loaded") for _, m in r["marks"]):
                    if not os.path.exists(LAUNCH_FORMS):
                        with open(LAUNCH_FORMS, "w", encoding="utf-8") as f:
                            f.write(form)
                    break
                print(f"  campaign_load {form} didn't load the campaign", flush=True)
            results[name], logs[name] = r, read_log(run_dir)
            if name == "probe" and verdict_probe(r, logs[name])[0] != "PASS":
                print("probe failed: stopping before the long runs", flush=True)
                break
    finally:
        restore()
        if results:
            if a.scenario == "dev":
                text, rows = summarize_dev(results, logs, baseline_dir, baseline, a.turns)
            elif a.scenario.startswith("strategist"):
                text, rows = summarize_strategist(results, out_dir)
            else:
                text, rows = summarize(results, logs, a.scenario)
            with open(os.path.join(out_dir, "summary.md"), "w", encoding="utf-8") as f:
                f.write(text)
            with open(os.path.join(out_dir, "results.json"), "w", encoding="utf-8") as f:
                json.dump({"runs": results, "verdicts": [(t, v, n) for t, v, n in rows]}, f, indent=1)
            print(text, flush=True)
            print(f"results: {out_dir}", flush=True)


if __name__ == "__main__":
    main()
