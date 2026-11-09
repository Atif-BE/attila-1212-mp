#!/usr/bin/env python3
"""Names the hot spots in the Attila 64-bit loader's CPU profiles (ATTILA_PROFILE=1).

Usage: python tools/profile64.py <run folder with attila64_profile_*.txt> [--top 40] [--windows 3,4]

The loader samples every thread and writes one file per 30 s window: "T <tid> <MAIN|other> cpu <s>" per thread and
"H <M|O> G <address> 0 <samples>" for samples in game code (M = main thread, O = all others). The 64-bit game is
Feral's Linux build, which ships its full symbol table, so addresses resolve to engine function names.
Findings: notes/performance/benchmarks.md.
"""
import argparse, bisect, collections, glob, os, shutil, struct, subprocess, sys

GAME_ELF = r"D:\SteamLibrary\steamapps\common\Total War Attila\attila64\Attila"


def load_symbols(path):
    with open(path, "rb") as f:
        head = f.read(64)
        shoff = struct.unpack_from("<Q", head, 0x28)[0]
        shentsize, shnum, _ = struct.unpack_from("<HHH", head, 0x3A)
        f.seek(shoff)
        raw = f.read(shentsize * shnum)
        secs = [struct.unpack_from("<IIQQQQIIQQ", raw, i * shentsize) for i in range(shnum)]
        symtab = next(s for s in secs if s[1] == 2)
        strtab = secs[symtab[6]]
        f.seek(symtab[4])
        syms = f.read(symtab[5])
        f.seek(strtab[4])
        strs = f.read(strtab[5])
    out = []
    for i in range(0, len(syms), 24):
        name, info, _, _, value, size = struct.unpack_from("<IBBHQQ", syms, i)
        if info & 0xF == 2 and value:
            end = strs.index(b"\0", name)
            out.append((value, size, strs[name:end].decode("utf-8", "replace")))
    out.sort()
    return out


def demangle(names):
    tool = shutil.which("c++filt")
    if not tool or not names:
        return {n: n for n in names}
    res = subprocess.run([tool, "-n"], input="\n".join(names), capture_output=True, text=True).stdout.splitlines()
    return dict(zip(names, res)) if len(res) == len(names) else {n: n for n in names}


def crash_stack(run):
    log = os.path.join(run, "attila64_log.txt") if os.path.isdir(run) else run
    lines = open(log, encoding="utf-8", errors="replace").read().splitlines()
    at = next((i for i, l in enumerate(lines) if l.startswith("CRASH")), None)
    if at is None:
        print("no CRASH line")
        return
    syms = load_symbols(GAME_ELF)
    starts = [s[0] for s in syms]
    rows = []
    for l in lines[at:at + 60]:
        if "Attila+" in l:
            addr = int(l.rsplit("Attila+", 1)[1].split()[0], 16)
            i = bisect.bisect_right(starts, addr) - 1
            rows.append((l.split(":")[0].strip(), addr, syms[i][2] if i >= 0 else "?"))
        elif l.strip().startswith(("CRASH", "rax", "in ", "stack-exe")):
            rows.append((l.strip(), None, None))
    names = demangle(sorted({r[2] for r in rows if r[2]}))
    for label, addr, name in rows:
        print(label if addr is None else f"  {label}: {addr:#x}  {names.get(name, name)[:150]}")


def collect(run, windows, syms, starts):
    """Samples per (thread kind, function) and CPU seconds per thread kind, for the chosen windows of one run."""
    files = sorted(glob.glob(os.path.join(run, "attila64_profile_*.txt")), key=lambda p: int(p.rsplit("_", 1)[1].split(".")[0]))
    if windows:
        files = [p for p in files if int(p.rsplit("_", 1)[1].split(".")[0]) in windows]
    hits = {"M": collections.Counter(), "O": collections.Counter()}
    cpu = collections.Counter()
    for p in files:
        for line in open(p, encoding="utf-8", errors="replace"):
            parts = line.split()
            if line.startswith("T "):
                cpu["M" if parts[2] == "MAIN" else "O"] += float(parts[4])
            elif len(parts) == 6 and parts[0] == "H" and parts[2] == "G":
                addr = int(parts[3], 16)
                i = bisect.bisect_right(starts, addr) - 1
                name = syms[i][2] if i >= 0 and addr < syms[i][0] + max(syms[i][1], 1) else f"?{addr:x}"
                hits[parts[1]][name] += int(parts[5])
            elif len(parts) >= 5 and parts[0] == "H" and parts[2] == "X" and not parts[3].startswith("BLOCKED"):
                hits[parts[1]]["[dll] " + parts[3].split("@")[0].split("!")[0]] += int(parts[-1])
    return hits, cpu, len(files)


def diff(run_a, run_b, windows, top):
    syms = load_symbols(GAME_ELF)
    starts = [s[0] for s in syms]
    ha, ca, na = collect(run_a, windows, syms, starts)
    hb, cb, nb = collect(run_b, windows, syms, starts)
    print(f"windows: {na} vs {nb}")
    for who, label in (("M", "main thread"), ("O", "other threads")):
        print(f"\n## {label}: cpu {ca[who]:.1f} s -> {cb[who]:.1f} s; samples {sum(ha[who].values())} -> {sum(hb[who].values())}")
        delta = collections.Counter({k: ha[who][k] - hb[who][k] for k in set(ha[who]) | set(hb[who])})
        names = demangle(sorted(k for k, _ in delta.most_common(top) if not k.startswith("[dll]")))
        for name, d in delta.most_common(top):
            print(f"{d:+7d}  {ha[who][name]:6d} -> {hb[who][name]:6d}  {names.get(name, name)[:140]}")


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("run")
    ap.add_argument("--top", type=int, default=40)
    ap.add_argument("--windows", help="comma list of window numbers to include (default: all)")
    ap.add_argument("--crash", action="store_true", help="name the crash stack in <run>/attila64_log.txt instead")
    ap.add_argument("--diff", metavar="RUN_B", help="rank the functions whose samples fall most from <run> to RUN_B")
    a = ap.parse_args(argv)
    if a.crash:
        crash_stack(a.run)
        return
    if a.diff:
        diff(a.run, a.diff, {int(w) for w in a.windows.split(",")} if a.windows else None, a.top)
        return
    files = sorted(glob.glob(os.path.join(a.run, "attila64_profile_*.txt")), key=lambda p: int(p.rsplit("_", 1)[1].split(".")[0]))
    if a.windows:
        keep = {int(w) for w in a.windows.split(",")}
        files = [p for p in files if int(p.rsplit("_", 1)[1].split(".")[0]) in keep]
    syms = load_symbols(GAME_ELF)
    starts = [s[0] for s in syms]
    hits = {"M": collections.Counter(), "O": collections.Counter()}
    for p in files:
        for line in open(p, encoding="utf-8", errors="replace"):
            parts = line.split()
            if line.startswith("T "):
                if float(parts[4]) > 3:
                    print(f"{os.path.basename(p)}: thread {parts[1]} {parts[2]} cpu {parts[4]} s")
            elif len(parts) == 6 and parts[0] == "H" and parts[2] == "G":
                addr = int(parts[3], 16)
                i = bisect.bisect_right(starts, addr) - 1
                name = syms[i][2] if i >= 0 and addr < syms[i][0] + max(syms[i][1], 1) else f"?{addr:x}"
                hits[parts[1]][name] += int(parts[5])
    names = demangle(sorted({n for c in hits.values() for n in c}))
    for who, label in (("M", "main thread"), ("O", "other threads")):
        total = sum(hits[who].values()) or 1
        print(f"\n## {label}: {total} samples in game code")
        for name, n in hits[who].most_common(a.top):
            print(f"{100 * n / total:5.1f} %  {n:6d}  {names.get(name, name)[:160]}")


if __name__ == "__main__":
    main()
